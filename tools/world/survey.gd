extends SceneTree
## Keep every town survey on the same street corners and seed for iteration.
var g
var out:String
func _initialize():call_deferred("run")
func snap(title:String):
	for i in 3:await process_frame
	RenderingServer.force_draw(false)
	var shot:=root.get_texture().get_image()
	shot.save_jpg(out+title+".jpg",.96)
	print("SURVEY ",title)

func run():
	seed(345123)
	var args:=OS.get_cmdline_user_args()
	out=ProjectSettings.globalize_path("res://../previews/world/"+("before" if not args else args[0])+"/")
	DirAccess.make_dir_recursive_absolute(out)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.command("tour")
	g.hud.hide()
	var c=g.campus
	var n=c.neighborhood
	print("INVENTORY seed=",c.layout_id," lots=",n.lots.size()," parcels=",n.blocks.size()," roads=",n.roads.size()," gardens=",n.yards.size()," campus=",c.position," bodies=",c.solids.get_child_count())
	for i in n.lots.size():
		var lot:Transform3D=n.lots[i]
		print("COTTAGE ",i," at ",lot.origin," front ",lot.basis.z)
	for i in g.tour.STOPS.size():
		var stop=g.tour.STOPS[i]
		for j in [0,1,2]:
			g.tour.select(g.cam,i,j)
			await snap(stop[1]+"-"+str(j+1))
	for i in [0,1,2,3,4,5]:
		var lot:Transform3D=n.lots[i]
		g.cam.position=lot*Vector3(4.8,2.4,20.)
		g.cam.look_at(lot*Vector3(0,1.89,4.7))
		g.cam.fov=50.
		await snap("bungalow-"+str(i))
	g.cam.position=Vector3(28,292,225)
	g.cam.far=900.
	g.fx.env.fog_density=.0003
	for node in c.get_children():
		if node is GeometryInstance3D:node.visibility_range_end=0.
	g.cam.look_at(Vector3.ZERO)
	g.cam.fov=76.
	await snap("aerial")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
