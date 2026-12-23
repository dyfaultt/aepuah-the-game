extends SceneTree
## Godot --headless --path game --script ../tools/lan_input_test.gd
## Exercise the host's control path against the real scene, without sockets.
const Match=preload("res://lan_match.gd")
const Controls=preload("res://lan_input.gd")
const Replica=preload("res://lan_replica.gd")
var failures:=[]
var checks:=0

func expect(ok:bool,what:String):
	checks+=1
	if not ok:failures.append(what)

func _initialize():call_deferred("run")

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.open_lan()
	expect(root.disable_3d and g.lan_lobby.visible,"skip the hidden campus in the browser")
	g.leave_lan()
	expect(not root.disable_3d,"restore 3D for the solo roster")
	g.lan.hosting=true
	for i in 4:g.lan.players[i+1]={"hero":i,"ready":true}
	g.kind=0
	var m:=Match.new()
	g.lan_match=m
	g.start()
	expect(not root.disable_3d and g.fx.last_dusk==0.,"daylight and 3D at match start")
	expect(g.radius>=Vector2(g.LIMIT,g.LIMIT).length(),"safe corners through opening")
	for i in m.SPAWNS.size():
		var at:Vector2=m.SPAWNS[i]
		expect(at.length()>46. and not g.grid.is_point_solid(Vector2i(at)),"open street spawn %d"%i)
		expect(not g.grid.get_id_path(Vector2i(at),Vector2i(m.FINISH)).is_empty(),"path from spawn %d"%i)
	var previous_radius:=INF
	for second in range(int(m.ROUND_SECONDS)+2):
		g.elapsed=float(second)
		m._ring()
		if g.radius>previous_radius or g.radius<.34:failures.append("invalid ring at %d s"%second)
		if second<=40 and g.radius!=m.OPEN_RADIUS:failures.append("early storm")
		previous_radius=g.radius
	expect(is_equal_approx(g.radius,.35) and g.zone==m.FINISH and g.phase==3,"stable overtime on south path")
	g.elapsed=157.5
	m._ring()
	expect(is_equal_approx(g.fx.last_dusk,.5),"shared clock lights the match")
	g.elapsed=215.
	m._ring()
	expect(is_equal_approx(g.fx.last_dusk,1.),"sunset in the final ring")
	g.elapsed=0.
	m._ring()
	expect(g.fx.last_dusk==0.,"daylight on reset")
	# These snapshots exercise combat after docking. At startup Dylan's
	# underground camera intentionally hides the three surface actors.
	m.countdown=0.
	g.intro.present_lan(0.,m.COUNTDOWN,1./60.)
	expect(not g.player.active() and g.fighters[2].visible,"dock before handoff")
	m._leave_stall()
	expect(g.player.active() and not g.intro.visible,"return to the combat view")
	var remote=g.fighters[2]
	var d=m.drivers[2]
	for a in g.fighters:a.position=Vector3(a.kind*.6,80,0)
	var wall:=StaticBody3D.new()
	var box:=CollisionShape3D.new()
	box.shape=BoxShape3D.new()
	wall.add_child(box)
	root.add_child(wall)
	wall.position=remote.position+Vector3(0,1.2,3.)
	await physics_frame
	await physics_frame
	var cam:Camera3D=m.cameras[2]
	var offset:=Vector3(1.,2.,1.4)
	g.cam.position=g.player.position+offset
	g.cam.rotation=Vector3(-.42,.23,0)
	g.cam.fov=63.
	var packet:=m.local.sample(g,1./60.,false)
	expect(packet.size()==Controls.MOTION_SIZE,"ordinary sample")
	d.accept(packet,0.)
	m._drive(remote,d,1./60.)
	expect(cam.rotation.is_equal_approx(g.cam.rotation) and cam.fov==g.cam.fov,"camera orientation and lens")
	expect(cam.position.is_equal_approx(remote.position+offset),"camera anchored to remote actor")
	g.cam.position=g.player.position+Vector3(0.,1.2,90.)
	d.accept(m.local.sample(g,1./60.,false),0.)
	m._drive(remote,d,1./60.)
	expect(cam.position.z>2. and cam.position.z<2.5,"camera blocked by host wall")
	var tap:=InputEventMouseButton.new()
	tap.button_index=MOUSE_BUTTON_RIGHT
	tap.pressed=true
	m.local.event(g,tap)
	tap.pressed=false
	m.local.event(g,tap)
	packet=m.local.sample(g,1./60.,true)
	expect(packet.size()==Controls.ACTION_SIZE,"reliable short guard")
	d.accept(packet,0.)
	m.local.last_guard=true
	var release:=m.local.sample(g,1./60.,false)
	expect(release.size()==Controls.ACTION_SIZE,"reliable guard release")
	d.accept(release,0.)
	m._drive(remote,d,1./60.)
	expect(remote.guard,"tap survives two packets in one poll")
	m._drive(remote,d,1./60.)
	expect(not remote.guard,"guard released")
	remote.confirm_hit()
	expect(g.kick==0. and remote.impact_pause>0.,"remote hit does not shake host")
	var data:={}
	g.fighters[1].heel_cast={"target":g.player}
	m.hud(data)
	expect(data.banner.contains("TWISTER"),"warn target")
	g.fighters[1].heel_cast={"target":remote}
	m.hud(data)
	expect(data.banner.is_empty(),"only warn target")
	g.cam.position=Vector3(1.,81.,6.)
	g.cam.rotation=Vector3.ZERO
	for a in g.fighters:
		a.dodge=.34
		g.fx.afterimages.sample(a,1./60.)
	expect(g.fx.afterimages.trails.size()==4,"independent trails for simultaneous dodges")
	guest_effects(g,m.replica)
	guest_air_moves(g,m.replica)
	shared_doors(g)
	print("LAN INPUT CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)

func shared_doors(g):
	var rooms=g.campus.rooms
	var door=rooms.doors.front()
	var visitor=g.fighters[2]
	var away:Vector3=visitor.position
	rooms.update_group(g.fighters,g.player,.25)
	expect(rooms.close_doors.is_empty(),"skip distant doors")
	visitor.position=door.at
	rooms.update_group(g.fighters,g.player,.25)
	expect(door.open==1. and door.node.disabled,"remote fighter opens a door")
	visitor.position=away
	rooms.update_group(g.fighters,g.player,.2)
	rooms.update_group(g.fighters,g.player,.2)
	expect(door.open==0. and not door.node.disabled,"abandoned doors finish closing")
	rooms.reset_doors()
	expect(rooms.close_doors.is_empty() and rooms.group_focus.is_empty(),"forget positions on restart")

func guest_effects(g,replica):
	var a=g.fighters[3]
	a.human=false
	a.dodge=0.
	var fx=g.fx.action_fx
	fx.reset()
	var packet:PackedFloat32Array=replica.capture(a)
	packet[Replica.POSE]=Replica.POSES.find("hit")
	packet[Replica.FRACTION]=.32
	packet[Replica.HITTING]=.31
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.FLOOR
	packet[Replica.COMBO]=2
	replica.receive(a,packet)
	replica.render(a,1./60.)
	expect(a.cue!=null and a.assistants.size()==2,"guest sees both melee spirits and warning")
	var target=g.fighters[1]
	target.position=a.position+Vector3(0.,-2.,-2.)
	expect(fx.readout.read(a,target,a.footprint,Vector3.FORWARD,2)=="TOO HIGH","guest warning uses host floor contact")
	expect(a.previous_limb!=Vector3.ZERO,"guest samples the moving hand")
	var strokes:int=fx.trail_index
	a.position.x+=.5
	a.pose_effects(0.,true,36.)
	expect(fx.trail_index!=strokes,"guest draws a limb trail")
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.FLOOR | Replica.CONTACT
	packet[Replica.FRACTION]=.55
	packet[Replica.HITTING]=.21
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(a.cue==null and a.assistants.size()==2,"spirits outlast the warning on contact")
	packet[Replica.HITTING]=0.
	packet[Replica.POSE]=Replica.POSES.find("run")
	packet[Replica.FRACTION]=0.
	replica.receive(a,packet)
	expect(a.assistants.is_empty() and g.fx.ghosts.all(func(n):return not n.visible),"guest releases melee spirits")
	a.model.gait.plant=0
	a.model._landing=0.
	a.velocity=Vector3.FORWARD*5.
	var particles:int=fx.particles_left
	a.pose_effects(5.,false,36.)
	expect(fx.particles_left==particles,"no guest footstep in midair")
	a.pose_effects(5.,replica.grounded(a),36.)
	expect(fx.particles_left<particles,"guest footstep uses host grounding")
	packet[Replica.VX]=5.
	packet[Replica.FLAGS]=Replica.ALIVE
	replica.receive(a,packet)
	expect(not a.visual_grounded(),"guest switches to aerial reach")
	for i in 12:replica.render(a,1./60.)
	expect(a.model.step_vec==Vector3.ZERO and a.velocity.x==5.,"stalled guest pauses the gait without changing host state")
	replica.receive(a,packet)
	replica.render(a,1./60.)
	expect(a.model.step_vec.length()>4.9,"fresh snapshot resumes the gait")

func guest_air_moves(g,replica):
	var a=g.fighters[0]
	var motion=a.model._dylan
	var fx=g.fx
	var silent:bool=fx.silenced
	# Exercise the actual voice channel on the headless dummy audio driver.
	fx.silenced=false
	fx.afterimages.reset()
	a.dodge=0.
	a.pose_action="gainer"
	a.pose_fraction=.12
	var packet:PackedFloat32Array=replica.capture(a)
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.CONTACT
	a.pose_action="idle"
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(a.model._motion.key=="gainer" and is_equal_approx(a.gainer_time,.88*a.GAINER_DURATION),"guest plays the host gainer")
	expect(fx.afterimages.slots[0].count==1,"local gainer leaves an air trail")
	packet[Replica.FRACTION]=.46
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(motion.peace>.9 and motion.wink>.9,"guest sees the V and wink at the apex")
	expect(fx.voice.stream==fx.sounds.booyah,"guest crossing the cue hears the gainer")
	fx.voice.stream=null
	replica.receive(a,packet)
	expect(fx.voice.stream==null,"repeated gainer packet stays quiet")

	# Start in the middle of each release without an earlier swing frame.
	# Local clearance and the local trick cycle cannot choose these poses.
	for i in [3,1,0,2]:
		a.pose_action="run"
		a.web_coast=true
		motion.trick=i
		motion.trick_progress=.5
		packet=replica.capture(a)
		packet[Replica.FLAGS]=int(packet[Replica.FLAGS]) & ~Replica.FLOOR
		motion.trick=-1
		motion.trick_progress=0.
		replica.receive(a,packet)
		replica.render(a,Replica.INTERVAL)
		expect(motion.trick==i and motion.trick_progress==.5 and a.gainer_time==0.,"host trick and phase %d"%i)
		expect(a.model._cube.visible==(i==3),"guest puzzle prop %d"%i)
		expect(fx.voice.stream==fx.sounds[fx.RELEASE_LINES[i]],"guest quip %d"%i)
		fx.voice.stream=null
		replica.receive(a,packet)
		expect(fx.voice.stream==null,"repeated trick packet stays quiet %d"%i)
	packet[Replica.FLAGS]=Replica.ALIVE | Replica.FLOOR | Replica.CONTACT
	replica.receive(a,packet)
	replica.render(a,Replica.INTERVAL)
	expect(motion.trick<0 and not a.model._cube.visible,"landing clears guest tricks")
	fx.silenced=silent
