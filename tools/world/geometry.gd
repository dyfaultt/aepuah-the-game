extends SceneTree
## Single-view rendering workload. Compare total submission counts by hiding
## one mesh family at a time, with no camera movement or gameplay updates.
var g
func _initialize():call_deferred("run")
func draw():
	for i in 5:await process_frame
	return Vector2i(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func run():
	seed(71351)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.kind=2
	g.start()
	g.stage_survey()
	g.player.position=g.campus.position+Vector3(0,.1,24)
	g.pitch=-.21
	g.survey_step(3)
	var batches:={}
	for child in g.campus.get_children():
		if not child is MultiMeshInstance3D or not child.visible:continue
		var key:=str(child.name).get_slice("_",0)
		if key.match("home??") or key in g.campus.rooms.sites:key="interior"
		elif key.begins_with("auto"):key="car"
		elif key.begins_with("@"):key="unnamed"
		if not key in batches:batches[key]=[]
		batches[key].append(child)
	for sweep in ["Mall","Dodge","Court"]:
		if sweep=="Dodge":
			g.cam.position=Vector3(-74.,1.71,-147.)
			g.cam.look_at(Vector3(-50.,5.,-165.))
		if sweep=="Court":
			var tr:Transform3D=g.campus.rooms.sites.court.frame
			g.cam.position=tr*Vector3(5.,1.71,15.)
			g.cam.look_at(tr*Vector3(0.,4.,0.))
		var base:Vector2i=await draw()
		print("VIEW ",sweep," ",base)
		for k in batches:
			for n in batches[k]:n.hide()
			var diff:Vector2i=base-await draw()
			for n in batches[k]:n.show()
			if diff.x>15 or diff.y>22000:print("COST ",sweep," ",k," ",diff)
	quit()
