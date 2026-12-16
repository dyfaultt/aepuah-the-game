extends SceneTree
## Inspect the Circle using the normal game camera, lighting and clip distances.
var g
var p
var out:String
const U:=Vector3.UP
const CENTER:=Vector3.ZERO
var failures:=0
var steps:=0

func _initialize():call_deferred("run")
func photo(key:String,eye:Vector3,look:Vector3,fov:=62.):
	g.cam.position=CENTER+eye
	g.cam.look_at(CENTER+look,U)
	g.cam.fov=fov
	for _i in 5:await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_jpg(out+key+".jpg",.974)!=OK:failures+=1
	print("PHOTO ",key," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func tick(direction:Vector3):
	p.walk=direction
	if direction.length()>.001:p.facing=direction.normalized()
	g.tick(1./60.)
	steps+=1

func follow(target:Vector3):
	var remain:=INF
	var stuck:=0
	for i in 400:
		var delta:Vector3=(target-p.position).slide(U)
		var d:=delta.length()
		if d<.11:return
		if d<remain-.01:
			stuck=0
			remain=d
		stuck+=1
		if stuck>35:break
		tick(delta.normalized()*clampf(d*1.48,.18,.95))
	print("BLOCKED ",p.position," -> ",target)
	failures+=1

# A clear walk alone would also pass if the park had failed to load.
# Check the actual street-level body, the upper bowl and the clear lane.
func expect_height(at:Vector3,height:float):
	var ray:=PhysicsRayQueryParameters3D.create(CENTER+at+U*4.,CENTER+at-U*.2,1)
	var hit:Dictionary=p.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or absf(hit.position.y-height)>.035:
		print("PLAZA HEIGHT mismatch at=",at," wanted=",height," hit=",hit.get("position"))
		failures+=1

func run():
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	if not g.get("campus") or not g.campus.get("rooms"):
		push_error("The city did not load. Check the first project error above.")
		quit(1)
		return
	g.survey=true
	g.fx.silenced=true
	g.fx.music.stop()
	g.start(true)
	g.hud.hide()
	p=g.player
	p.model.hide()
	out=ProjectSettings.globalize_path("res://../previews/fixed/center/")
	DirAccess.make_dir_recursive_absolute(out)
	await physics_frame
	expect_height(Vector3.ZERO,2.5225)
	for i in 4:
		var axis:=Vector3.FORWARD.rotated(U,i*PI*.5)
		expect_height(axis*3.35,.937)
		expect_height(axis*5.47,.0)
	print("PLAZA HEIGHT center=",CENTER," probes=9 failures=",failures)
	for _i in 8:tick(Vector3.ZERO)
	# Use the character controller around the fountain. Enter and leave
	# through all four approaches without jumping.
	follow(CENTER+Vector3.BACK*18.7)
	for k in range(2,6):
		var a:=TAU*k/4.
		var dir:=Vector3.FORWARD.rotated(U,a)
		follow(CENTER+dir*5.47)
		for i in range(1,11):follow(CENTER+dir.rotated(U,i*PI/20.)*5.47)
		follow(CENTER+dir.rotated(U,PI*.5)*18.7)
		await physics_frame
	# Repeat the east-west leg used by the wider city survey.
	follow(CENTER+Vector3.BACK*5.47)
	for i in range(1,11):follow(CENTER+Vector3.BACK.rotated(U,i*PI/20.)*5.47)
	follow(CENTER+Vector3(19.33,0,0.))
	for pair in [[5.47,.0],[5.054,-2.093],[3.868,-3.868],[2.093,-5.054],[.0,-5.47],[-2.093,-5.054],[-3.868,-3.868],[-5.054,-2.093],[-5.47,.0]]:
		follow(CENTER+Vector3(pair[0],0,pair[1]))
	follow(CENTER+Vector3(-19.33,0,0.))
	print("CIRCLE CHECK four approaches and east-west leg, ",steps," steps, failures ",failures)
	if DisplayServer.get_name()!="headless":
		await photo("approach",Vector3(.2,1.65,-12.8),U*2.35,56.)
		await photo("fountain",Vector3(.0,1.65,-7.),U*1.41,63.)
		await photo("tile",Vector3(3.94,1.32,-3.38),Vector3(.47,1.34,-2.61),69.)
		await photo("overview",Vector3(1.85,29.85,-11.63),U*.91,74.)
		await photo("all-approaches",Vector3(-.175,63.,1.8),U*.071,61.)
		await photo("shops",Vector3(.3,47.,-50.),Vector3(0.,1.31,6.2),63.)
		await photo("glassell",Vector3(12.27,1.66,-.12),Vector3(-.72,1.83,1.61),55.)
		await photo("mural",Vector3(10.63,1.625,19.08),Vector3(23.6,2.29,20.19),52.)
		g.fx.lighting(1.)
		g.campus.set_dusk(1.)
		await photo("dusk",Vector3(-.33,1.61,7.74),U*1.74,61.)
		await photo("evening",Vector3(.225,1.66,-10.21),Vector3(0.,2.09,.282),54.)
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
