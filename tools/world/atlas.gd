extends SceneTree
## Registered overhead view for the offline photo index. This camera and
## the review hotspots are never installed in the game.
func _initialize():call_deferred("run")
func run():
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size=Vector2i(1360,1360)
	seed(345123)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start(true)
	g.hud.hide()
	g.fx.music.stop()
	g.fx.silenced=true
	g.cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	g.cam.size=396.
	g.cam.position=Vector3(0,270.,0.)
	g.cam.rotation=Vector3(-PI/2.,0.,0.)
	g.cam.far=590.
	g.fx.env.fog_enabled=false
	g.fx.sun.directional_shadow_max_distance=339.
	g.fx.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	for node in g.campus.get_children():
		if node is GeometryInstance3D:node.visibility_range_end=0.
	var output:=ProjectSettings.globalize_path("res://../previews/fixed/")
	DirAccess.make_dir_recursive_absolute(output)
	var data:={}
	for site in g.campus.rooms.sites.values():
		var at:Vector3=site.aabb.get_center()
		var tags:=[]
		for q in site.rooms:tags.append(q.name)
		data[site.id]={"x":at.x,"z":at.z,"views":tags,"stairs":site.stairs.size(),"doors":site.doors.size()}
	for i in 5:await process_frame
	RenderingServer.force_draw(false)
	var frame:=root.get_texture().get_image()
	frame.save_jpg(output+"blocks.jpg",.972)
	var f:=FileAccess.open(output+"blocks.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(data,"\t"))
	f.close()
	print("ATLAS ",g.campus.layout_id," ",frame.get_size()," ",data.size())
	g.queue_free()
	await process_frame
	quit()
