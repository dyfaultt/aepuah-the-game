extends SceneTree
## Run on Metal with --path game --fixed-fps 60 --script ../tools/world/picture_test.gd
const CENTER:=Vector3(-49.,0.,169.)
var g
var checks:=0
var failures:=[]
var out:=ProjectSettings.globalize_path("res://../previews/fixed/picture/")

func _initialize():call_deferred("run")

func check(ok:bool,tag:String):
	checks+=1
	if not ok:
		failures.append(tag)
		push_error(tag)

func shot(key:String,at:Vector3,target:Vector3,fov:=57.):
	g.cam.position=at
	g.cam.look_at(target)
	g.cam.fov=fov
	g.campus.rooms.focus(g.cam.position,true)
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	check(img.save_jpg(out+key+".jpg",.976)==OK,"save "+key)
	return img

func run():
	seed(345123)
	DirAccess.make_dir_recursive_absolute(out)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.command("tour")
	g.hud.hide()
	await physics_frame
	check(g.campus.has_node("OrangeOrbit"),"built into town")
	check(g.ray(Vector3(-49.,1.,156.),Vector3(-49.,1.,176.)).is_empty(),"open center aisle")
	check(g.ray(Vector3(-75.,1.,176.),Vector3(-24.,1.,176.)).is_empty(),"open front aisle")
	for p in [Vector3(-49.,13.,177.8),Vector3(-28.39,6.,170.73),Vector3(-69.73,8.,162.27),Vector3(-49.,7.,159.82),Vector3(-52.31,2.,172.02)]:
		check(not g.ray(p,p-Vector3.UP*(p.y-.15)).is_empty(),"solid "+str(p))
	if DisplayServer.get_name()!="headless":
		var screen:=Vector3(-49,5.05,177.5)
		await shot("tour",Vector3(-42,2.55,157),screen)
		await shot("tour2",Vector3(-76,5.,154),Vector3(-50,4,172),59.)
		await shot("entry",Vector3(-58,2.42,157),Vector3(-50,4.06,175),56.)
		await shot("aerial",Vector3(-60,21.,132),Vector3(-49,2,168),57.)
		await shot("marquee",Vector3(-62.,1.68,150.),Vector3(-68.,4.21,162.27),53.)
		await shot("snacks",Vector3(-35.,1.68,158.),Vector3(-28.39,1.94,170.73),54.)
		await shot("aisle",Vector3(-47.64,1.79,163.4),screen,53.)
		await shot("movie",Vector3(-52.28,2.26,166.1),Vector3(-49.,5.83,177.5),56.)
		g.campus.set_dusk(1.)
		g.fx.lighting(1.)
		await shot("dusk",Vector3(-42,2.55,157),screen)
		await shot("sunset",Vector3(-61.44,3.,156.71),Vector3(-50.89,5.,176.6),51.)
		await shot("cinema",Vector3(-48.55,2.29,163.4),screen,56.)
		var a:Image=await shot("frame",Vector3(-49.,6.25,167.),Vector3(-49.,6.25,177.5),46.)
		for j in 60:await RenderingServer.frame_post_draw
		var b:Image=root.get_texture().get_image()
		var big_changes:=0
		for x in range(690,1100,4):
			for y in range(150,450,4):
				if absf(a.get_pixel(x,y).g-b.get_pixel(x,y).g)>.18:big_changes+=1
		print("MOVING ",big_changes)
		check(big_changes>58,"animated saucer traverses the screen")
	print("PICTURE CHECKS ",checks," failed ",failures)
	g.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
