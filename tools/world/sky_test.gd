extends SceneTree
## Render the same atmospheric study in the live town at both ends of the light cycle.
## --path game --fixed-fps 60 --script ../tools/world/sky_test.gd -- latest
## For the optional timing check, append --benchmark and disable vsync.
var g
var out:String
var checks:=0
var failures:=[]
func _initialize():call_deferred("run")

func check(ok:bool,tag:String):
	checks+=1
	if not ok:
		push_error(tag)
		failures.append(tag)

func shot(key:String,at:Vector3,dir:Vector3,fov:=64.):
	g.cam.position=at
	g.cam.look_at(at+dir)
	g.cam.fov=fov
	g.campus.rooms.focus(at,true)
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var path:=out.path_join(key+".jpg")
	check(image.save_jpg(path,.975)==OK,"render "+key)
	var values:={}
	for j in range(4,roundi(.24*image.get_height()),5):
		for i in range(4,image.get_width()-4,7):
			values[image.get_pixel(i,j).to_html(false)]=true
	check(values.size()>90,"visible detail "+key)
	print("SKY ",key," count=",values.size()," loc=",at," view=",dir)

func drift_check():
	# Sample a sky-only part of the frame above the tallest rooftop. Keep
	# the camera still so differences come from the moving cloud deck.
	g.cam.position=Vector3(0.,118.,0.)
	g.cam.look_at(g.cam.position+Vector3(0.,.45,-1.))
	g.cam.fov=46.
	for i in 8:await RenderingServer.frame_post_draw
	var before:=root.get_texture().get_image()
	for i in 62:await RenderingServer.frame_post_draw
	var after:=root.get_texture().get_image()
	var light_count:=0
	var blue_count:=0
	var changed:=0
	for y in range(5,before.get_height()/2,4):
		for x in range(5,before.get_width(),4):
			var a:=before.get_pixel(x,y)
			var b:=after.get_pixel(x,y)
			if a.r>.88 and a.g>.85:light_count+=1
			if a.b>.72 and a.r<.53:blue_count+=1
			if absf(a.r-b.r)+absf(a.b-b.b)>.005:changed+=1
	check(light_count>64 and blue_count>64,"daylight clouds with open blue sky")
	check(changed>36,"moving sky in locked view")
	print("SKY MOTION lit=",light_count," blue=",blue_count," changed=",changed)

func benchmark():
	# Optional in the live project. Compare the two sky materials in the same
	# scene, at the same camera position and with identical geometry.
	var original=ProjectSettings.globalize_path("res://../versions/0.15.0/game/cali.gdshader")
	if not FileAccess.file_exists(original):
		push_warning("Version 0.15.0 comparison shader unavailable")
		return
	var previous:=ShaderMaterial.new()
	previous.shader=Shader.new()
	previous.shader.code=FileAccess.get_file_as_string(original)
	previous.set_shader_parameter("horizon",Color("ffdfbf"))
	previous.set_shader_parameter("zenith",Color("087ffd"))
	previous.set_shader_parameter("cloudcolor",Color("fffaff"))
	var vp:=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,true)
	g.cam.position=g.campus.position+Vector3(-1.5,1.68,8.)
	g.cam.look_at(g.cam.position+Vector3(0.,.36,-1.))
	g.cam.fov=62.
	g.campus.rooms.focus(g.cam.position,true)
	for material in [previous,g.fx.sky_material,g.fx.sky_material,previous]:
		g.fx.env.sky.sky_material=material
		for n in 24:await RenderingServer.frame_post_draw
		var wall:Array[float]=[]
		var last:=Time.get_ticks_usec()
		var gpu:Array[float]=[]
		var cpu:Array[float]=[]
		for n in 65:
			await RenderingServer.frame_post_draw
			var now:=Time.get_ticks_usec()
			wall.append((now-last)*.001)
			last=now
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
		wall.sort()
		gpu.sort()
		cpu.sort()
		var label:="0.15.0" if material==previous else "0.16.0"
		print("SKY BENCHMARK ",label," frame median ",wall[32]," p90 ",wall[58]," GPU median ",gpu[32] if gpu[32]>0. else "unavailable"," CPU median ",cpu[32]," ms")
	g.fx.env.sky.sky_material=g.fx.sky_material
	RenderingServer.viewport_set_measure_render_time(vp,false)

func run():
	seed(345123)
	var args:=OS.get_cmdline_user_args()
	out=ProjectSettings.globalize_path("res://../previews/fixed/sky/"+("latest" if not args else args[0])+"/")
	DirAccess.make_dir_recursive_absolute(out)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.command("tour")
	g.hud.hide()
	await physics_frame
	if args.has("--benchmark"):await benchmark()
	await drift_check()
	var sites:Dictionary=g.campus.rooms.sites
	print("SKY seed ",g.campus.layout_id)
	for id in ["memorial","dodge","villa","soda","market","depot"]:
		if sites.has(id):print("SKY site ",id," at ",sites[id].frame)
	for i in 2:
		var tint:=float(i)
		g.campus.set_dusk(tint)
		g.fx.lighting(tint)
		var tag:="dusk-" if i else "day-"
		var quad:Vector3=g.campus.position+Vector3(-1.5,1.68,8.)
		await shot(tag+"quad",quad,Vector3(0.,.235,-1.),58.)
		var vila:Transform3D=sites.villa.frame
		await shot(tag+"villa",vila*Vector3(-3.,1.64,22.),vila.basis*Vector3(.14,.17,-1.),60.)
		await shot(tag+"plaza",Vector3(-.8,1.68,-10.6),Vector3(.078,.129,1.),61.)
		await shot(tag+"panorama",quad+Vector3(0,25.,0.),Vector3(.55,.29,-1.),71.)
		await shot(tag+"sun",quad+Vector3(0,25.,0.),Vector3(.96,.25,.34),71.)
		await shot(tag+"overhead",quad+Vector3(4.,0.,3.),Vector3(.09,1.,-.21),71.)
		var studio:Transform3D=sites.dodge.frame
		await shot(tag+"dodge",studio*Vector3(-15.5,1.66,28.),studio.basis*Vector3(.06,.249,-1.),62.)
		if sites.has("bakery"):
			var bakery:Transform3D=sites.bakery.frame
			await shot(tag+"shops",bakery*Vector3(0.,1.66,32.5),bakery.basis*Vector3(.012,.147,-1.),67.)
	g.queue_free()
	await process_frame
	print("SKY CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
