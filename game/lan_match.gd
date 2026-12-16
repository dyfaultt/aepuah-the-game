extends RefCounted
## One physics simulation on the host. Hero index is stable across machines
## and independent of the order in which peers joined the room.
const Net=preload("res://service_net.gd")
const Service=preload("res://service_match.gd")
var service_serial:=0
var next_service:=randi_range(0,1)
var last_duel:=-1
const Controls=preload("res://lan_input.gd")
const ROUND_SECONDS:=150.
const OPEN_RADIUS:=46.
const SPAWNS:=[Vector2(0,17),Vector2(17,0),Vector2(0,-17),Vector2(-17,0)]
const FINISH:=Vector2(0,7)
var g
var net
var replica:=preload("res://lan_replica.gd").new()
var overlay:=preload("res://lan_overlay.gd").new()
var local:=Controls.new()
var drivers:=[]
var cameras:=[]
var age:=0.
var waiting:=true
var countdown:=3.
var finished:=false
var menu_open:=false
var watching:=0
var order:=PackedInt32Array()
var _last_alive:=4
var _web_down:=false
var _web_time:=0.
var _web_mark
var _web_seeking:=false

func begin(game):
	g=game
	net=g.lan
	g.layout=preload("res://round_layout.gd").new()
	g.layout.entries.assign(SPAWNS)
	g.alive=4
	g.place=4
	g.time=ROUND_SECONDS
	g.radius=OPEN_RADIUS
	g.zone=Vector2.ZERO
	g.pitch=-.07
	g.autoplay=false
	if g.actor_pool.is_empty():g.actor_pool.resize(g.ROSTER)
	for i in 4:
		if not g.actor_pool[i]:
			g.actor_pool[i]=g.ACTOR.new()
			g.stage.add_child(g.actor_pool[i])
		var a=g.actor_pool[i]
		a.setup(g,i,i,g.ground(SPAWNS[i]),true)
		a.human=net.hosting or i==g.kind
		a.rotation.y=i*PI*.5
		a.facing=-a.basis.z
		g.fighters.append(a)
		var driver:=Controls.Driver.new()
		driver.yaw=a.rotation.y
		drivers.append(driver)
		# The host needs independent projection for remote grapple locks,
		# swing anchors and Twister. Only the local camera renders a view.
		if net.hosting and i!=g.kind:
			var camera:=Camera3D.new()
			g.add_child(camera)
			cameras.append(camera)
		else:cameras.append(g.cam)
	g.player=g.fighters[g.kind]
	g.player.model.ink()
	g.yaw=g.player.rotation.y
	watching=g.kind
	g.set_mode("game")
	g.camera_step(0.)
	g.fx.storm(g.zone,g.radius)
	g.update_hud()

func close():
	for a in g.fighters:
		if a.service:a.service.cancel()
	replica.clear()
	for camera in cameras:
		if camera!=g.cam:camera.queue_free()
	g.hud.targets.clear()
	g.campus.rooms.reset_doors()

func command(key:String):
	match key:
		"leave_lan":g.leave_lan()
		"lan_resume":_menu(false)
		"lan_again":
			if finished:net.toggle_ready()
		"lan_change":
			if finished and net.hosting:net.return_lobby()

func _menu(value:bool):
	if value and g.player.service:_send_service(Net.release(g.player.service.duel))
	menu_open=value
	local.reset()
	g.mouse_ready=false
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func release_controls():
	if not finished:_menu(true)

func _duel():
	var link=g.fighters[3].service
	return link.duel if link else null

func service_input(hero:int,packet:PackedInt32Array):
	if net.hosting and not finished:Net.accept(_duel(),hero,packet)

func _send_service(packet:PackedInt32Array):
	if packet.is_empty():return
	if net.hosting:service_input(g.kind,packet)
	else:net.send_service(packet)

func input(e):
	var k:int=e.physical_keycode if e is InputEventKey else -1
	var b:int=e.button_index if e is InputEventJoypadButton else -1
	if not finished and not menu_open and countdown<=0. and g.player.alive:
		if g.player.service:
			if e.is_pressed() and not e.is_echo() and (k==KEY_ESCAPE or b==JOY_BUTTON_START):_menu(true)
			else:_send_service(Net.encode(g.player.service.duel,e))
			return
		if local.prompt_event(g,e):return
	if e.is_pressed() and not e.is_echo():
		var back:=k==KEY_ESCAPE or b==JOY_BUTTON_START
		var accept:=k in [KEY_ENTER,KEY_KP_ENTER] or b==JOY_BUTTON_A
		if k==KEY_N:
			g.musicon=not g.musicon
			if g.fx.music:g.fx.music.stream_paused=not g.musicon
		if k==KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		if finished:
			if accept or k==KEY_SPACE:command("lan_again")
			elif k==KEY_C:command("lan_change")
			elif back or k==KEY_M:command("leave_lan")
			return
		if back or (menu_open and accept):
			_menu(not menu_open)
			return
		if menu_open and k==KEY_M:
			command("leave_lan")
			return
		if not menu_open and not g.player.alive and (k in [KEY_SPACE,KEY_TAB] or b==JOY_BUTTON_A):
			_next_view()
	if menu_open or finished:return
	if e is InputEventMouseMotion:
		local.event(g,e)
	elif g.player.alive and countdown<=0.:local.event(g,e)

func controls(hero:int,packet:PackedFloat32Array):
	if not net.hosting or finished or hero<0 or hero>=4:return
	drivers[hero].accept(packet,age)
	if countdown>0. or g.fighters[hero].service:drivers[hero].stop()

func tick(dt:float):
	if finished:
		g.hud.queue_redraw()
		return
	age+=dt
	g.frame_index+=1
	var mine:=local.sample(g,dt,not menu_open and countdown<=0. and g.player.alive and not g.player.service)
	if net.hosting:
		controls(g.kind,mine)
		_host_step(dt)
		if g.lan_match!=self:return
	else:
		# A reliable first packet signals that this laptop finished loading.
		var reliable:=mine.size()==Controls.ACTION_SIZE or local.serial==1
		if reliable or g.frame_index%2==0:net.send_controls(mine,reliable)
		for a in g.fighters:replica.render(a,dt)
		if g.fighters[3].service:g.fighters[3].service.refresh(dt)
	if not finished:_view(dt)
	g.update_hud()

func _host_step(dt:float):
	var counting:bool=countdown>0.
	if waiting:
		waiting=drivers.any(func(d):return d.sequence<0)
		if waiting and age>18.:
			net.return_lobby("A player couldn't load in time. Ready up to retry.")
			return
	if countdown>0.:
		if not waiting:countdown=maxf(0.,countdown-dt)
		# Settle all four on the ground before accepting the first jump.
		for a in g.fighters:
			a.velocity=Vector3.DOWN
			a.move_and_slide()
			a.model.pose(dt,0.,true,"idle",0.)
	else:
		g.elapsed+=dt
		_ring()
		for a in g.fighters:
			if a.alive:_drive(a,drivers[a.kind],dt)
		for a in g.fighters:
			if a.alive:a.advance(dt)
		_echoes(dt)
		# The last survivor can be any peer, including a client who outlives
		# the host's character. Simultaneous storm eliminations allow a draw.
		while order.size()<g.eliminations.size():
			order.append(g.eliminations[order.size()].kind)
		g.alive=4-order.size()
		if g.alive<=1:_finish()
	var duel=_duel()
	var serial:int=duel.serial if duel else 0
	var important:bool=serial!=last_duel or finished or g.alive!=_last_alive or g.frame_index==1 or (counting and countdown<=0.)
	if important or g.frame_index%2==0:
		last_duel=serial
		var fighters:=[]
		var hacked:=PackedFloat32Array()
		for a in g.fighters:
			fighters.append(replica.capture(a))
			hacked.append(a.hacked)
		net.broadcast_snapshot({"fighters":fighters,"elapsed":g.elapsed,"waiting":waiting,
			"countdown":countdown,"order":order,"service":Net.capture(duel),"hacked":hacked},important)
		if finished:net.finish_round()
	_last_alive=g.alive

func receive(snapshot:Dictionary):
	if net.hosting or finished:return
	waiting=snapshot.waiting
	countdown=snapshot.countdown
	g.elapsed=snapshot.elapsed
	_ring()
	order=snapshot.order
	g.alive=4-order.size()
	var old=_duel()
	var duel=Net.receive(old,snapshot.service,g.kind)
	if old and duel!=old:g.fighters[3].service.cancel()
	for a in g.fighters:
		replica.receive(a,snapshot.fighters[a.kind])
		a.hacked=snapshot.hacked[a.kind]
	if duel and duel!=old:Service.new(g.fighters[3],g.fighters[duel.defender],duel)
	if g.alive<=1:
		_finish()
		net.finish_round()
		g.update_hud()

func _ring():
	g.time=ROUND_SECONDS-g.elapsed
	g.phase=clampi(int(g.elapsed/40.),0,3)
	# The shorter LAN round reaches the solo sunset as the ring settles.
	g.match_lighting(smoothstep(40.,120.,g.elapsed))
	# End on the south path, away from the fountain's solid center.
	g.zone=Vector2.ZERO.lerp(FINISH,smoothstep(35.,120.,g.elapsed))
	g.radius=lerpf(OPEN_RADIUS,.35,smoothstep(10.,ROUND_SECONDS,g.elapsed))

func _drive(a,d,dt:float):
	if a.service:
		d.stop()
		return
	if age-d.last_seen>.4:d.stop()
	if d.drive_prompt(a):return
	a.facing=Vector3.FORWARD.rotated(Vector3.UP,d.yaw)
	a.walk=d.walk
	a.want_run=bool(d.held&Controls.RUN)
	a.mantle.held=bool(d.held&Controls.CLIMB)
	a.defend(bool(d.held&Controls.GUARD) or bool(d.pressed&Controls.GUARD_DOWN))
	if a!=g.player:
		var cam:Camera3D=cameras[a.kind]
		cam.rotation=Vector3(d.pitch,d.view_yaw,0.)
		cam.fov=d.fov
		# Keep the guest's reticle aligned while the host owns the fighter's
		# position and checks the camera path against current world geometry.
		var pivot:Vector3=a.position+Vector3.UP*(g.CAMERA_HEIGHT+.64*(a.model._height-1.))
		var end:Vector3=pivot+(a.position+d.view_offset-pivot).limit_length(8.)
		end.y=maxf(.4,end.y)
		var hit:Dictionary=g.ray(pivot,end)
		cam.position=hit.position+hit.normal*.24 if hit else end
		cam.position.y=maxf(.4,cam.position.y)
	var p:int=d.pressed
	d.pressed=0
	if p&Controls.JUMP:a.jump()
	if p&Controls.DASH:a.request_dash(a.walk if a.walk.length_squared()>.01 else a.facing)
	if p&Controls.STRIKE:a.strike()
	if d.held&Controls.ATTACK and (a.combo>0 or a.walk_age>=.25):a.buffer_follow()
	if a.kind==0:_web(a,p,bool(d.held&Controls.WEB),dt)
	elif p&Controls.FIRST:d.cast_q(a)
	if p&Controls.SECOND:a.cast(1)
	if p&Controls.ULTIMATE:a.cast(2)

func cancel_web():
	_web_down=false
	_web_seeking=false
	_web_mark=null
	if g and not g.fighters.is_empty():g.fighters[0].stop_web()

func _web(a,p:int,held:bool,dt:float):
	if p&Controls.FIRST:
		_web_down=true
		_web_time=0.
		_web_mark=a.duel.acquire(a)
		_web_seeking=true
	if not _web_down:return
	_web_time+=dt
	if _web_seeking and (not _web_mark or _web_time>=g.GRAPPLE_TAP):
		if a.can_aim_web():
			g.web_target=g.web_aim.target(g,a)
			if g.web_target.is_finite():
				a.cast(0)
				_web_seeking=false
	if p&Controls.RELEASE or not held:
		var target=_web_mark
		cancel_web()
		if target and _web_time<g.GRAPPLE_TAP:a.duel.begin(a,target)

func _echoes(dt:float):
	for i in range(g.echoes.size()-1,-1,-1):
		var echo=g.echoes[i]
		if g.elapsed>=echo.until:
			g.fx.release(echo.node)
			g.echoes.remove_at(i)
		else:echo.node.pose(dt,0.,true,"cast",.6)

func _next_view():
	for i in 4:
		watching=(watching+1)%4
		if g.fighters[watching].alive:
			g.yaw=g.fighters[watching].rotation.y
			g.pitch=-.18
			break

func _view(dt:float):
	if not g.fighters[watching].alive:_next_view()
	var viewed=g.fighters[watching]
	g.campus.rooms.update_group(g.fighters,viewed,dt)
	g.flash=maxf(0.,g.flash-dt*2.4)
	if g.player.alive:g.camera_step(dt)
	else:
		var pivot:Vector3=viewed.position+Vector3.UP*1.5
		g.cam.rotation=Vector3(g.pitch,g.yaw,0.)
		var end:Vector3=pivot+g.cam.basis.z*5.
		var hit:Dictionary=g.ray(pivot,end)
		g.cam.position=hit.position+hit.normal*.25 if hit else end
		g.cam.fov=60.
	g.outside=maxf(0.,viewed.xz().distance_to(g.zone)-g.radius)
	g.fx.storm(g.zone,g.radius,g.outside)

func _finish():
	finished=true
	menu_open=false
	g.won=g.player.alive
	g.place=1 if g.won else 4-order.find(g.kind)
	g.set_mode("lan_result")
	g.fx.audio("win" if g.won else "defeat")

func hud(data:Dictionary):
	overlay.game=g
	data.lan=overlay
	data.total=4
	data.big_map=false
	data.goal=g.zone
	var cast=g.fighters[1].heel_cast
	data.banner="TWISTER!   DODGE ON LANDING" if cast and cast.target==g.player else ""
	var service=g.fighters[3].vibe.p
	if service.flight>0. and service._mark==g.player:data.banner="DENIAL OF SERVICE   /   DODGE"
	data.fine=""
	data.kills=g.player.stats.kills
	if not g.player.alive or menu_open or finished:data.mode="lan_overlay"
