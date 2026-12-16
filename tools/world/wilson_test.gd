extends SceneTree
## Run on Metal with --path game --fixed-fps 60 --script ../tools/world/wilson_test.gd
const CENTER:=Vector3(-52.,0.,-168.5)
var g
var checks:=0
var failures:=[]
var out:=ProjectSettings.globalize_path("res://../previews/fixed/wilson/")

func _initialize():call_deferred("run")

func check(ok:bool,tag:String):
	checks+=1
	if not ok:
		failures.append(tag)
		push_error(tag)

func shot(key:String,at:Vector3,target:Vector3,fov:=64.):
	g.cam.position=CENTER+at
	g.cam.look_at(CENTER+target)
	g.cam.fov=fov
	g.campus.rooms.focus(g.cam.position,true)
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	check(img.save_jpg(out+key+".jpg",.976)==OK,"save "+key)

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
	check(g.campus.has_node("WilsonTurf"),"built into town")
	for j in [-8.,0.,8.]:
		check(g.ray(CENTER+Vector3(-28.,1.,j),CENTER+Vector3(28.,1.,j)).is_empty(),"open field "+str(j))
	for i in [-30.,-17.,0.,17.,30.]:
		check(g.ray(CENTER+Vector3(i,1.,-10.),CENTER+Vector3(i,1.,10.)).is_empty(),"open crossing "+str(i))
	for p in [Vector3(-8.,2.,-10.7),Vector3(17.,2.,-11.9),Vector3(0.,9.,-11.83),Vector3(-29.49,4.,0.),Vector3(29.49,4.,0.),Vector3(-25.,15.,11.46),Vector3(11.7,3.,11.68)]:
		check(not g.ray(CENTER+p,CENTER+p-Vector3.UP*(p.y-.15)).is_empty(),"solid "+str(p))
	if DisplayServer.get_name()!="headless":
		await shot("aerial",Vector3(-17.,31.,29.),Vector3(-3.,0.,-1.),59.)
		await shot("wide",Vector3(-5.7,23.,32.),Vector3(-.7,1.4,0.),56.)
		await shot("track",Vector3(-10.1,1.64,9.98),Vector3(.4,1.62,-10.),54.)
		await shot("sideline",Vector3(13.6,1.74,12.3),Vector3(1.24,1.69,-10.),56.)
		await shot("goal",Vector3(-14.,1.71,-2.1),Vector3(-28.,2.74,0.),57.)
		await shot("stands",Vector3(14.,2.96,-11.95),Vector3(-5.,1.42,1.1),62.)
		await shot("midfield",Vector3(-6.97,4.75,9.72),Vector3(-.62,.81,-4.6),60.)
		await shot("score",Vector3(.9,1.71,-4.4),Vector3(0.,2.77,-11.67),59.)
		g.campus.set_dusk(1.)
		g.fx.lighting(1.)
		await shot("dusk",Vector3(-18.,2.28,7.26),Vector3(-1.77,2.34,-8.72),55.)
	print("WILSON CHECKS ",checks," failed ",failures)
	g.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
