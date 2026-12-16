extends SceneTree
## Same camera and lighting for a side-on stride study and the tracking reel.
## For each speed, sample the live rig throughout one half of a complete cycle.
const AVATAR=preload("res://avatar.gd")
const DT:=1./60.
var g
var label:String
var out:=ProjectSettings.globalize_path("res://../previews/weight/")
var actors=[]
func _initialize():call_deferred("capture")
func setup():
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.fx.music.stop()
	for s in g.fx.pool:s.stop()
	g.kind=0
	g.start()
	g.stage_survey()
	g.menu()
	g.hud.hide()
	g.preview.hide()
	for i in 6:
		var n=Node3D.new()
		g.add_child(n)
		var avatar:=AVATAR.new()
		n.add_child(avatar)
		actors.append(avatar)

func pose(a,speed,steps):
	for j in steps:
		a.step_vec=Vector3.FORWARD*speed
		a.pose(DT,speed,true,"run" if speed>.05 else "idle",0.)
func snap(scene):
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out+label+"-"+scene+".jpg",.97)
	print("SHOT ",scene)
func stills():
	var mid=g.campus.position+Vector3(0,.065,23.)
	g.cam.position=mid+Vector3(.04,1.33,16.)
	g.cam.look_at(mid+Vector3(0,1.02,0))
	g.cam.fov=19.4
	for pace in [1.66,5.65,8.85]:
		for i in 6:
			var a=actors[i]
			var n=a.get_parent()
			n.rotation.y=-PI*.5
			n.position=mid+Vector3((i-2.5)*1.572,0,0)
			a.setup(0)
			a.ink()
			a.breath=0.
			pose(a,pace,86)
			a.phase=TAU*(i*.1)
			a.pose(0.,pace,true,"run",0.)
		await snap("pace-%.2f"%pace)
	for i in 6:
		var a=actors[i]
		var n=a.get_parent()
		n.rotation.y=-.33
		a.setup(i%4)
		a.ink()
		pose(a,5.65,62+i*3)
	await snap("rear")
func capture():
	var args:=OS.get_cmdline_user_args()
	label=args[0] if args.size() else "gait"
	setup()
	await stills()
	g.queue_free()
	await process_frame
	await process_frame
	quit()
