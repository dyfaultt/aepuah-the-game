extends RefCounted
## One simulation on the host. Hero kind identifies the player's kit and
## spawn. Actor number indexes the selected fighters in the same order on
## every machine, including rooms with gaps in their hero choices.
const Controls=preload("res://lan_input.gd")
const ROUND_SECONDS:=270.
const COUNTDOWN:=3.
const HACK_RANK_SECONDS:=50.
const OPEN_RADIUS:=274.
const SPAWNS:=[Vector2(0,56),Vector2(56,0),Vector2(0,-56),Vector2(-56,0)]
const RING_TIMES:=[40.,100.,165.,215.,ROUND_SECONDS]
const RADII:=[OPEN_RADIUS,156.,82.,32.,.35]
const FINISH:=Vector2(0,7)
var g
var net
var replica:=preload("res://lan_replica.gd").new()
var pickups:=preload("res://lan_pickups.gd").new()
var overlay:=preload("res://lan_overlay.gd").new()
var local:=Controls.new()
var by_hero:Dictionary={}
var practice:=false
var drivers:=[]
var cameras:=[]
var age:=0.
var waiting:=true
var _first_frame:=-1
var countdown:=COUNTDOWN
var stall
var _push_key:=0
var finished:=false
var menu_open:=false
var watching:=0
var order:=PackedInt32Array()
var _suit_online:=false
var _passenger
var _hack_menu:=false
var _web_down:=false
var _web_time:=0.
var _web_mark
var _web_seeking:=false

func begin(game):
	g=game
	net=g.lan
	if DisplayServer.get_name()!="headless":_first_frame=Engine.get_frames_drawn()
	g.layout=preload("res://round_layout.gd").new()
	var heroes:Array[int]=[]
	for peer in net.players.values():heroes.append(peer.hero)
	heroes.sort()
	practice=heroes.size()==1
	g.alive=heroes.size()
	g.place=g.alive
	g.time=ROUND_SECONDS
	g.radius=1000. if practice else OPEN_RADIUS
	g.zone=Vector2.ZERO
	g.pitch=-.07
	g.autoplay=false
	if g.actor_pool.is_empty():g.actor_pool.resize(g.ROSTER)
	for i in heroes:
		g.layout.entries.append(SPAWNS[i])
		if not g.actor_pool[i]:
			g.actor_pool[i]=g.ACTOR.new()
			g.stage.add_child(g.actor_pool[i])
		var a=g.actor_pool[i]
		a.setup(g,g.fighters.size(),i,g.ground(SPAWNS[i]),true)
		by_hero[i]=a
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
	g.player=by_hero[g.kind]
	pickups.begin(g)
	g.player.model.ink()
	g.yaw=g.player.rotation.y
	watching=g.player.number
	g.set_mode("game")
	g.camera_step(0.)
	g.fx.storm(g.zone,g.radius)
	if by_hero.has(0):
		g.intro.begin(g,true)
		stall=g.intro.stall
		g.intro.present_lan(countdown,COUNTDOWN,0.)
	g.update_hud()

func occupied()->bool:
	return stall!=null

func _leave_stall():
	if not occupied():return
	g.intro.finish()
	stall=null
	_push_key=0
	drivers[by_hero[0].number].stop()
	if g.kind==0:
		local.reset()
		g.mouse_ready=false

func close():
	_leave_stall()
	pickups.clear()
	if by_hero.has(3):by_hero[3].vibe.suit.lift.reset()
	replica.clear()
	for camera in cameras:
		if camera!=g.cam:camera.queue_free()
	g.hud.targets.clear()
	g.campus.rooms.reset_doors()

func command(key:String):
	match key:
		"lan_stats":g.lan_video.show_stats=not g.lan_video.show_stats
		"lan_graphics":
			g.lan_video.cycle()
			g.scale_world()
		"leave_lan":g.leave_lan()
		"lan_resume":_menu(false)
		"lan_again":
			if finished:net.toggle_ready()
		"lan_change":
			if net.hosting and (finished or practice):net.return_lobby()

func _menu(value:bool):
	menu_open=value
	local.reset()
	if value and g.kind==3:local.cancel_hack()
	if occupied() and g.kind==0:
		_push_key=0
		local.pressed=Controls.PUSH_CANCEL
		g.intro.visible=not value
	g.mouse_ready=false
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func release_controls():
	if not finished:_menu(true)

func input(e):
	var k:int=e.physical_keycode if e is InputEventKey else -1
	var b:int=e.button_index if e is InputEventJoypadButton else -1
	if not finished and not menu_open and countdown<=0. and g.player.active():
		if local.hack_event(g.player.vibe,e) or local.prompt_event(g,e):return
	if e.is_pressed() and not e.is_echo():
		var back:=k==KEY_ESCAPE or b==JOY_BUTTON_START
		var accept:=k in [KEY_ENTER,KEY_KP_ENTER] or b==JOY_BUTTON_A
		if k==KEY_N:
			g.musicon=not g.musicon
			if g.fx.music:g.fx.music.stream_paused=not g.musicon
		if k==KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		if k==KEY_F3:command("lan_stats")
		if k==KEY_F4:command("lan_graphics")
		if finished:
			if accept or k==KEY_SPACE:command("lan_again")
			elif k==KEY_C:command("lan_change")
			elif back or k==KEY_M:command("leave_lan")
			return
		if back or (menu_open and accept):
			_menu(not menu_open)
			return
		if menu_open and practice and k==KEY_C:
			command("lan_change")
			return
		if menu_open and k==KEY_M:
			command("leave_lan")
			return
		if not menu_open and not g.player.alive and (k==KEY_SPACE or b==JOY_BUTTON_A):
			_next_view()
	if menu_open or finished:return
	if g.kind==0 and occupied():
		# During the ride and exit, movement and combat never get queued.
		# A guest sends button edges, never a score or a release time.
		if countdown>0.:return
		var button:int=stall.pressure_button(e)
		if button==0:return
		if e.is_pressed() and _push_key==0:
			_push_key=button
			local.pressed|=Controls.PUSH_DOWN
		elif not e.is_pressed() and button==_push_key:
			_push_key=0
			local.pressed|=Controls.PUSH_UP
		return
	if e is InputEventMouseMotion:
		local.event(g,e)
	elif g.player.alive and countdown<=0.:local.event(g,e)

func controls(hero:int,packet:PackedFloat32Array):
	if not net.hosting or finished or not by_hero.has(hero):return
	var driver=drivers[by_hero[hero].number]
	driver.accept(packet,age)
	if countdown>0.:
		driver.stop()
	elif hero==0 and occupied():
		var actions:int=driver.pressed
		driver.stop()
		if actions&Controls.PUSH_CANCEL:
			stall.held=0
			return
		var sound=g.fx if g.kind==0 else null
		if actions&Controls.PUSH_DOWN:stall.push(1,true,sound)
		if actions&Controls.PUSH_UP:stall.push(1,false,sound)

func tick(dt:float):
	# A network-ready vote starts loading. The first input acknowledges that
	# this laptop has actually presented the loaded match, including shaders.
	if Engine.get_frames_drawn()==_first_frame:return
	if finished:
		g.hud.queue_redraw()
		return
	age+=dt
	g.frame_index+=1
	var playable:bool=not menu_open and countdown<=0. and g.player.active()
	var mine:=local.sample(g,dt,playable)
	if net.hosting:
		controls(g.kind,mine)
		_host_step(dt)
		if g.lan_match!=self:return
	else:
		# A reliable first packet signals that this laptop finished loading.
		var reliable:=mine.size()==Controls.ACTION_SIZE or local.serial==1
		net.send_controls(mine,reliable)
		replica.local_input(g.player,mine,playable)
		for a in g.fighters:
			if a.kind!=0 or not occupied():replica.render(a,dt)
	if not finished:_view(dt)
	g.update_hud()

func _host_step(dt:float):
	var previous_alive:int=g.alive
	var counting:bool=countdown>0.
	var was_occupied:=occupied()
	if waiting:
		waiting=drivers.any(func(d):return d.sequence<0)
		if waiting and age>45.:
			net.return_lobby("A player couldn't load in time. Ready up to retry.")
			return
	if countdown>0.:
		if not waiting:countdown=maxf(0.,countdown-dt)
		# Settle the selected fighters on the ground before accepting the first jump.
		for a in g.fighters:
			a.velocity=Vector3.DOWN
			a.move_and_slide()
			a.model.pose(dt,0.,true,"idle",0.)
	else:
		g.elapsed+=dt
		_ring()
		_rank_hacks()
		if occupied() and stall.advance(dt,g.fx if g.kind==0 else null):_leave_stall()
		for a in g.fighters:
			if a.active():_drive(a,drivers[a.number],dt)
		for a in g.fighters:
			if a.active():a.advance(dt)
		pickups.host_step()
		_echoes(dt)
		# The last survivor can be any peer, including a client who outlives
		# the host's character. Simultaneous storm eliminations allow a draw.
		while order.size()<g.eliminations.size():
			order.append(g.eliminations[order.size()].kind)
		g.alive=g.fighters.size()-order.size()
		if g.alive==0 or (g.alive==1 and not practice):_finish()
	if practice:
		if finished:net.finish_round()
		return
	var vibe=by_hero[3].vibe if by_hero.has(3) else null
	var suited:bool=vibe!=null and vibe.suit.active
	var passenger=vibe.suit.lift.target if suited else null
	var choosing:bool=vibe!=null and vibe.hacks.selecting
	var important:bool=finished or g.alive!=previous_alive or g.frame_index==1 or (counting and countdown<=0.)
	important=important or (was_occupied and not occupied())
	important=important or suited!=_suit_online or passenger!=_passenger or choosing!=_hack_menu
	if important or g.frame_index%2==0:
		_suit_online=suited
		_passenger=passenger
		_hack_menu=choosing
		var fighters:=[]
		var ack:=PackedInt32Array()
		for a in g.fighters:
			# The booth has its own snapshot until Dylan J can move. Keep
			# his slot, but omit the idle pose and web data so a full room
			# with Overdrive and supplies fits in one unreliable packet.
			fighters.append(null if a.kind==0 and occupied() else replica.capture(a))
			ack.append(drivers[a.number].sequence)
		var packet:={"fighters":fighters,"elapsed":g.elapsed,"waiting":waiting,
			"countdown":countdown,"order":order,"ack":ack,"pickups":pickups.capture()}
		if occupied():packet.stall=stall.snapshot()
		net.broadcast_snapshot(packet,important)
		if finished:net.finish_round()

func receive(snapshot:Dictionary):
	if net.hosting or finished:return
	waiting=snapshot.waiting
	countdown=snapshot.countdown
	g.elapsed=snapshot.elapsed
	_ring()
	order=snapshot.order
	g.alive=g.fighters.size()-order.size()
	if occupied():
		if snapshot.has("stall"):stall.sync(snapshot.stall,g.fx if g.kind==0 else null)
		else:_leave_stall()
	for a in g.fighters:
		if a.kind==0 and occupied():continue
		replica.receive(a,snapshot.fighters[a.number],g.elapsed,snapshot.ack[a.number])
	pickups.receive(snapshot.pickups)
	if g.alive<=1:
		_finish()
		net.finish_round()
		g.update_hud()

func _ring():
	if practice:return
	g.time=ROUND_SECONDS-g.elapsed
	# All four corners are safe during the opening. The last two circles
	# converge on open pavement just south of the fountain.
	var phase:=0
	while phase<3 and g.elapsed>=RING_TIMES[phase+1]:phase+=1
	g.phase=phase
	g.match_lighting(smoothstep(RING_TIMES[1],RING_TIMES[3],g.elapsed))
	g.zone=Vector2.ZERO.lerp(FINISH,smoothstep(RING_TIMES[2],RING_TIMES[3],g.elapsed))
	var t:=smoothstep(RING_TIMES[phase],RING_TIMES[phase+1],g.elapsed)
	g.radius=lerpf(RADII[phase],RADII[phase+1],t)

# LAN has no upgrade cards. Timed upgrades affect Quick Hacks. Flight stays independent.
func _rank_hacks():
	if not by_hero.has(3):return
	var a=by_hero[3]
	var rank:=clampi(1+floori(g.elapsed/HACK_RANK_SECONDS),1,3)
	if a.alive and rank>a.levels[1]:a.levels[1]=rank

func _drive(a,d,dt:float):
	if age-d.last_seen>.4:
		d.stop()
		if a.vibe:
			a.vibe.hacks.cancel()
			a.vibe.suit.lift.interrupt()
	if a.carried_by:
		# Discard input edges while suspended, including a pending web release.
		d.stop()
		if a.kind==0 and _web_down:cancel_web()
		a.walk=Vector3.ZERO
		a.want_run=false
		a.mantle.held=false
		return
	a.suit_down=false
	if d.drive_prompt(a):return
	a.facing=Vector3.FORWARD.rotated(Vector3.UP,d.yaw)
	a.walk=d.walk
	a.want_run=bool(d.held&Controls.RUN)
	a.mantle.held=bool(d.held&Controls.CLIMB)
	var suited:bool=a.vibe!=null and a.vibe.suit.active
	if a.vibe:a.vibe.suit.pitch=d.pitch
	a.suit_down=suited and bool(d.held&Controls.DESCEND)
	a.defend(bool(d.held&Controls.GUARD) or bool(d.pressed&Controls.GUARD_DOWN))
	if a!=g.player:
		var cam:Camera3D=cameras[a.number]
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
	if not suited and p&Controls.JUMP:a.jump()
	if not suited and p&Controls.DASH:a.request_dash(a.walk if a.walk.length_squared()>.01 else a.facing)
	if p&Controls.STRIKE:a.strike()
	if d.held&Controls.ATTACK and (a.combo>0 or a.walk_age>=.25):a.buffer_follow()
	if a.kind==0:_web(a,p,bool(d.held&Controls.WEB),dt)
	elif p&Controls.FIRST:d.cast_q(a)
	if a.vibe and a.vibe.hacks.selecting:return
	if suited and p&Controls.GRAB:a.vibe.suit.lift.toggle()
	if p&Controls.SECOND:a.cast(1)
	if p&Controls.ULTIMATE:a.cast(2)

func cancel_web():
	_web_down=false
	_web_seeking=false
	_web_mark=null
	if by_hero.has(0):by_hero[0].stop_web()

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
	for i in g.fighters.size():
		watching=(watching+1)%g.fighters.size()
		if g.fighters[watching].alive:
			g.yaw=g.fighters[watching].rotation.y
			g.pitch=-.18
			break

func _view(dt:float):
	if not g.fighters[watching].alive:_next_view()
	var viewed=g.fighters[watching]
	g.campus.rooms.update_group(g.fighters,viewed,dt)
	g.flash=maxf(0.,g.flash-dt*2.4)
	if occupied():g.intro.present_lan(countdown,COUNTDOWN,dt)
	if g.player.alive:
		if g.kind!=0 or not occupied():g.camera_step(dt)
	else:
		var pivot:Vector3=viewed.position+Vector3.UP*1.5
		g.cam.rotation=Vector3(g.pitch,g.yaw,0.)
		var end:Vector3=pivot+g.cam.basis.z*5.
		var hit:Dictionary=g.ray(pivot,end)
		g.cam.position=hit.position+hit.normal*.25 if hit else end
		g.cam.fov=60.
	g.outside=maxf(0.,viewed.xz().distance_to(g.zone)-g.radius)
	g.fx.storm(g.zone,g.radius,g.outside)
	pickups.view()

func _finish():
	_leave_stall()
	finished=true
	menu_open=false
	g.won=g.player.alive
	g.place=1 if g.won else g.fighters.size()-order.find(g.kind)
	g.set_mode("lan_result")
	g.fx.audio("win" if g.won else "defeat")

func stats_text()->String:
	var video=g.lan_video
	if not video.show_stats and Time.get_ticks_msec()>=video.notice_until:return ""
	var source:="HOST" if net.hosting else "%d ms"%net.round_trip_ms()
	return "%d FPS   /   %s   /   %s %d%%"%[Engine.get_frames_per_second(),source,video.label(),roundi(100.*g.get_viewport().scaling_3d_scale)]

func hud(data:Dictionary):
	overlay.game=g
	data.lan=overlay
	data.total=g.fighters.size()
	data.big_map=data.get("big_map",false) and countdown<=0.
	data.goal=g.zone
	var cast=by_hero[1].heel_cast if by_hero.has(1) else null
	data.banner="TWISTER!   DODGE ON LANDING" if cast and cast.target==g.player else pickups.banner()
	if g.player.carried_by:data.banner="AIRLIFT   /   CARRIED BY DYLAN M"
	if not data.banner and g.kind==3 and g.player.levels[1]>1:
		var rank:int=g.player.levels[1]
		if g.elapsed-(rank-1)*HACK_RANK_SECONDS<2.:data.banner="QUICK HACKS   /   LEVEL %d"%rank
	data.fine=""
	data.kills=g.player.stats.kills
	if not g.player.alive:
		data.pos=g.fighters[watching].xz()
		data.ult_age=99.
	if menu_open or finished or (g.kind==0 and occupied()):
		data.mode="lan_overlay"
		data.big_map=false
