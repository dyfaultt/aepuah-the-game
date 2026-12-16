extends SceneTree
## Capture the pooled mesh, atlas icon and live quick slot from one camera.
var game
var out:=ProjectSettings.globalize_path("res://../previews/healing/")
func _initialize():call_deferred("run")

func photograph(label:String):
	game.update_hud()
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out+label+".jpg",.97)
	print("HEALING ",label)

func run():
	var stacks:="stacks" in OS.get_cmdline_user_args()
	if stacks:out=ProjectSettings.globalize_path("res://../previews/traversal/")
	DirAccess.make_dir_recursive_absolute(out)
	seed(31971)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	for s in game.fx.pool:s.stop()
	game.kind=1
	game.start()
	game.stage_survey()
	var p=game.player
	if stacks:
		# From the player's actual lift, facing its nearest unmodified pad.
		p.position=game.ground(game.layout.entries[0])
		var near=game.med_pads.front()
		for c in game.med_pads:
			if c.at.distance_to(p.position)<near.at.distance_to(p.position):near=c
		p.facing=p.position.direction_to(near.at)
		game.yaw=atan2(-p.facing.x,-p.facing.z)+.18
		p.rotation.y=game.yaw
		game.pitch=-.08
		game.survey_step(24)
		game.camera_step(0.)
		await photograph("supply-street")
		game.yaw=0.
		p.rotation.y=0.
		p.facing=Vector3.FORWARD
	var origin=game.campus.position+Vector3(0,.105,19)
	p.position=origin+Vector3(-1.38,0,1.41)
	game.cam.position=origin+Vector3(-.42,1.52,4.76)
	game.cam.look_at(origin+Vector3(-.46,.92,0))
	game.cam.fov=38.
	p.model.pose(0.,0.,true,"idle",0.)
	var gear=p.gear
	p.hp=61.
	gear.equip("sky")
	for id in ["pupperonies","joint","protein","shrooms"]:
		var pick=game.med_pads[game.med_pads.find_custom(func(c):return c.id==id)]
		pick.at=origin
		pick.node.position=origin
		pick.node.rotation.y=-.40
		game.pad=id=="protein"
		game.banner_time=0.
		if stacks:
			await photograph("supply-pair")
			gear.store_heal(id,3)
			await photograph("supply-take-one")
			game.collect(p,pick)
			gear.use_heal()
			game.banner_time=0.
			await photograph("supply-remainder")
			break
		await photograph(id)
		game.collect(p,pick)
		if id=="joint":
			gear.store_heal(id)
			gear.use_heal()
			gear.use_heal()
			gear.store_heal(id)
	if not stacks:
		game.set_mode("pause")
		game.hud.guide=true
		await photograph("guide")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
