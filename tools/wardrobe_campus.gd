extends SceneTree
## Photograph the four playable characters with the live campus camera.
var g
var folder:String

func _initialize():call_deferred("shoot")

func take(label:String):
	for frame in 5:await process_frame
	await RenderingServer.frame_post_draw
	var dest:=folder.path_join(label+".jpg")
	if root.get_texture().get_image().save_jpg(dest,.96)!=OK:push_error(dest)
	print("CAMPUS ",dest)

func shoot():
	var args:=OS.get_cmdline_user_args()
	folder=args[0] if args.size() else ProjectSettings.globalize_path("res://../previews/wardrobe/")
	DirAccess.make_dir_recursive_absolute(folder)
	seed(71367)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.fx.music.stop()
	g.start()
	g.stage_survey()
	g.menu()
	g.hud.hide()
	g.preview.hide()
	g.fx.props.hide()
	for actor in g.actor_pool:actor.hide()
	for loot in g.pickups:loot.node.hide()
	var mark:Vector3=g.campus.position+Vector3(0.,.06,23.97)
	for i in 4:
		var actor=g.actor_pool[i]
		actor.show()
		actor.backing.hide()
		actor.position=mark+Vector3((i-1.5)*1.14,0.,0.)
		actor.rotation.y=PI+[.21,.08,-.12,-.25][i]
		actor.model.position=Vector3.ZERO
		actor.model.setup(i)
		actor.model.ink()
		actor.model.breath=i*.93+.64
		actor.model._blink_time=2.
		actor.model.pose(0.,0.,true,"show",0.)
	g.cam.position=mark+Vector3(0,1.19,5.28)
	g.cam.look_at(mark+Vector3(0,1.056,0))
	g.cam.fov=30.
	await take("campus0")
	for i in 4:g.actor_pool[i].rotation.y=[.23,.06,-.08,-.29][i]
	await take("campus-back")
	for i in 4:
		g.actor_pool[i].rotation.y=PI
		g.actor_pool[i].model.phase=.89+i*2.37
	for side in 2:
		g.cam.position=mark+Vector3(.85,1.65,8.6 if side==0 else -8.6)
		g.cam.look_at(mark+Vector3(0,1.17,0))
		g.cam.fov=32.
		for n in 36:
			for i in 4:
				var model=g.actor_pool[i].model
				model.set_distance(8.6*8.6)
				model.step_vec=Vector3.FORWARD*7.
				model.pose(1./60.,7.,true,"run",0.)
		await take("field0-%d"%side)
	for i in 4:g.actor_pool[i].hide()
	for i in 4:
		var actor=g.actor_pool[i]
		actor.show()
		actor.position=mark
		actor.rotation.y=PI+.28
		actor.model.set_distance(0.)
		actor.model.pose(0.,0.,true,"show",0.)
		g.cam.position=mark+Vector3(.07,1.43,2.46)
		g.cam.look_at(mark+Vector3(0,1.39,0))
		g.cam.fov=30.
		await take("day%d"%i)
		# The same lighting change used in the last phase of a match.
		g.campus.set_dusk(1.)
		g.fx.lighting(1.)
		await take("dusk%d"%i)
		g.campus.set_dusk(0.)
		g.fx.lighting(0.)
		actor.hide()
	g.queue_free()
	await process_frame
	quit()
