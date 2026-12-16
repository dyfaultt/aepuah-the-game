extends SceneTree
## Three new storefronts. Render from their real frames in the fixed map.
var g
var out:String

func _initialize():call_deferred("run")

func shot(name:String,frame:Transform3D,at:Vector3,look:Vector3,lens:=69.):
	g.cam.position=frame*at
	g.cam.look_at(frame*look)
	g.cam.fov=lens
	g.campus.rooms.focus(g.cam.position,true)
	for i in 4:await process_frame
	RenderingServer.force_draw(false)
	var dest:=out+name+".jpg"
	assert(root.get_texture().get_image().save_jpg(dest,.966)==OK)
	print("SHOT ",dest)

func run():
	seed(714)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.fx.music.stop()
	g.start(true)
	g.hud.hide()
	g.player.model.hide()
	out=ProjectSettings.globalize_path("res://../previews/fixed/shops/")
	DirAccess.make_dir_recursive_absolute(out)
	var sites:Dictionary=g.campus.rooms.sites
	var block:Transform3D=sites.bakery.frame
	for dusk in [false,true]:
		g.campus.set_dusk(1. if dusk else 0.)
		g.fx.lighting(1. if dusk else 0.)
		var tag:="dusk" if dusk else "day"
		await shot("chapman-"+tag,block,Vector3(-16.,2.33,30.184),Vector3(-5.581,3.38,11.),62.)
		await shot("row-"+tag,block,Vector3(-.45,2.377,28.314),Vector3(0.,3.366,11.),76.)
		await shot("sidewalk-"+tag,block,Vector3(-18.776,1.658,16.121),Vector3(-8.276,2.89,11.09),67.)
		await shot("mural-"+tag,block,Vector3(-36.,1.678,2.883),Vector3(-22.,3.68,0.),50.)
		await shot("circle-"+tag,block,Vector3(-36.,2.072,20.84),Vector3(-21.009,3.109,8.916),64.)
		if dusk:break
		for id in ["books","bakery","records"]:
			var f:Transform3D=sites[id].frame
			await shot(id+"-outside",f,Vector3(-1.153,1.69,20.111),Vector3(0.,3.233,10.95),60.)
			await shot(id+"-interior",f,Vector3(-.714,1.66,8.172),Vector3(2.038,1.371,1.386),76.)
			await shot(id+"-service",f,Vector3(.686,1.695,-2.419),Vector3(-3.13,1.307,-5.475),71.)
			await shot(id+"-display",f,Vector3(1.395,1.683,12.861),Vector3(4.021,1.28,9.916),65.)
			await shot(id+"-rear",f,Vector3(3.338,1.555,-16.932),Vector3(-.63,2.119,-10.),71.)
	await shot("blade",block,Vector3(16.,1.61,18.847),Vector3(2.691,3.09,10.873),73.)
	g.queue_free()
	await process_frame
	quit()
