extends SceneTree
var g
func _initialize():call_deferred("run")

func snap(label:String,expanded:=false):
	g.update_hud()
	if expanded:
		g.hud.data.big_map=true
		g.hud.radar.sync(g.hud.data)
		g.hud.queue_redraw()
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var path=ProjectSettings.globalize_path("res://../previews/neighborhood/")
	DirAccess.make_dir_recursive_absolute(path)
	root.get_texture().get_image().save_jpg(path+label+".jpg",.95)
	print("SHOT ",label)

func run():
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.kind=1
	g.start()
	g.finish_intro()
	g.fx.set_physics_process(false)
	g.fx.action_fx.set_physics_process(false)
	g.fx.afterimages.set_physics_process(false)
	for i in 88:
		await physics_frame
		g.survey_step(1)
		if i==18:await snap("opening")
	await snap("quad")
	await snap("map",true)
	g.hud.visible=false
	for i in 3:
		var lot=g.campus.neighborhood.chosen[i]
		g.cam.position=lot*Vector3(-16.,2.48,19.7)
		g.cam.look_at(lot*Vector3(2.,2.04,9.8))
		g.cam.fov=63.
		await snap("street"+str(i))
	g.cam.position=Vector3(38,224,183)
	g.cam.far=760.
	g.fx.env.fog_density=.00045
	g.fx.sheets.hide()
	g.fx.wall.hide()
	for node in g.campus.get_children():
		if node is GeometryInstance3D:node.visibility_range_end=0.
	g.cam.look_at(Vector3.ZERO)
	g.cam.fov=74.
	await snap("aerial")
	g.fx.env.fog_density=.0024
	g.cam.far=410.
	g.hud.visible=true
	g.start()
	g.finish_intro()
	g.survey_step(2)
	await snap("reroll",true)
	g.queue_free()
	await process_frame
	quit()
