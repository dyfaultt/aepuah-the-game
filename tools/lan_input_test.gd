extends SceneTree
## Godot --headless --path game --script ../tools/lan_input_test.gd
## Exercise the host's control path against the real scene, without sockets.
const Match=preload("res://lan_match.gd")
const Controls=preload("res://lan_input.gd")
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
	g.lan.hosting=true
	g.kind=0
	var m:=Match.new()
	g.lan_match=m
	g.start()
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
	print("LAN INPUT CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
