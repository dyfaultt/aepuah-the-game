extends SceneTree
## Sample a deterministic sequence on the live game rigs. For video use a
## 30-fps movie writer and the second argument "movie".
var g
var label:String
var movie:bool
var origin:Vector3
var out:=ProjectSettings.globalize_path("res://../previews/motion/")
const DT=1./60.
func _initialize():call_deferred("capture")

func snap(name):
	for j in 5:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out+label+"-"+name+".jpg",.97)
	print("SHOT ",name)

func shot(at:Vector3,aim:Vector3,fov:float):
	g.cam.position=origin+at
	g.cam.look_at(origin+aim)
	g.cam.fov=fov

func capture():
	var args=OS.get_cmdline_user_args()
	label="current" if args.is_empty() else args[0]
	movie="movie" in args
	DirAccess.make_dir_recursive_absolute(out)
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	if not movie:
		g.fx.music.stop()
		g.fx.silenced=true
	g.kind=0
	g.start()
	g.stage_survey()
	g.menu()
	g.hud.hide()
	g.preview.hide()
	origin=g.campus.position+Vector3(0,.068,24)
	var rigs=[]
	for i in 4:
		var a=g.actor_pool[i]
		a.position=origin
		a.rotation=Vector3.ZERO
		a.hide()
		a.backing.hide()
		a.model.setup(i)
		a.model.ink()
		a.model.breath=.742
		rigs.append(a)
	var gym=rigs[0]
	var pad=rigs[2]
	gym.position=origin+Vector3(-.79,0,0)
	pad.position=origin+Vector3(.827,0,0)
	gym.show()
	shot(Vector3(0,1.21,3.89),Vector3(0,1.05,0),35.)
	pad.show()
	for f in 383:
		for rig in [gym,pad]:rig.model.pose(DT,0.,true,"idle",0.)
		if f==180 and not movie:await snap("ready")
		if movie and f>90 and f%2==0:
			var t:=smoothstep(125.,375.,f)
			shot(Vector3(.61-t*.74,1.04+.26*t,4.17-.34*t),Vector3(0,1.05,0),35.)
			await process_frame
		elif not movie and f==196:
			shot(Vector3(0,1.23,3.94),Vector3(0,1.06,0),35.)
			await snap("takeoff")
		if f==317 and not movie:
			shot(Vector3(.16,1.14,3.49),Vector3(0,1.061,0),36.7)
			if not movie:await snap("idle")
			print("HANG ",gym.model.flip," ",gym.model.hand_global()-gym.position," ",gym.model.body.position)
			print("PAD ",pad.model.flip," ",pad.model._pad.position)
	if not movie:
		shot(Vector3(.88,1.74,1.44),Vector3(1.003,1.241,.31),35.)
		await snap("controller")
		shot(Vector3(-.238,1.125,2.11),Vector3(-.79,1.12,0),51.)
		await snap("web")
		shot(Vector3(0,1.14,3.85),Vector3(0,1.061,0),36.)
	for f in 47:
		for rig in [gym,pad]:rig.model.pose(DT,5.6,true,"run",0.)
		if movie and f%2==0:
			gym.position.z-=.085
			pad.position.z-=.085
			shot(Vector3(-.13,1.3,3.83-.045*f),Vector3(0,1.05,-.045*f),35.)
			await process_frame
		if not movie and f==7:await snap("exit")
	gym.hide()
	pad.hide()
	var m=rigs[3]
	m.rotation.y=PI-.15
	m.show()
	for i in 120:
		m.model.pose(DT,0.,true,"show",0.)
		shot(Vector3(.32*cos(i*.02),1.372,1.894),Vector3(0,1.31,0),36.)
		if movie and i%2==0:await process_frame
	if not movie:await snap("spirits")
	m.hide()
	g.queue_free()
	await process_frame
	quit()
