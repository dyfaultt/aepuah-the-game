extends SceneTree
## Reproducible views of the live rigs, under the same neutral studio lights.
## --resolution 1920x1080 --fixed-fps 60 --script ../tools/cast_review.gd -- label
const Rig=preload("res://avatar.gd")
var camera:Camera3D
var backdrop:MeshInstance3D
var actors:Array[Rig]=[]
var folder:=ProjectSettings.globalize_path("res://../previews/portraits/")
var label:="current"

func _initialize():call_deferred("review")

func light(color:Color,power:float,angle:Vector3,shadows:=false):
	var sun:=DirectionalLight3D.new()
	root.add_child(sun)
	sun.light_color=color
	sun.light_energy=power
	sun.rotation_degrees=angle
	sun.shadow_enabled=shadows
	sun.directional_shadow_max_distance=11.
	sun.shadow_bias=.018

func shot(look:Vector3,distance:float,fov:float):
	camera.position=look+Vector3.BACK*distance
	camera.fov=fov
	camera.look_at(look)

func snap(key):
	for j in 4:await process_frame
	await RenderingServer.frame_post_draw
	var out:=folder+label+"-"+str(key)+".jpg"
	print("VIEW ",out," ",root.get_texture().get_image().save_jpg(out,.984))

func studio():
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("212d4e")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c9d8ff")
	env.ambient_light_energy=.37
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=5.
	env.ssao_enabled=true
	env.ssao_radius=.16
	env.ssao_intensity=1.65
	env.ssao_detail=1.
	env.ssao_light_affect=.35
	camera=Camera3D.new()
	root.add_child(camera)
	camera.environment=env
	camera.current=true
	camera.near=.04
	light("ffebd4",2.04,Vector3(-32,47,0),true)
	light("bcd7ff",.62,Vector3(-18,-47,0))
	light("8cbfff",2.65,Vector3(-24,143,0))
	light("ffd3a6",2.11,Vector3(-32,-145,0))
	backdrop=MeshInstance3D.new()
	var mesh:=PlaneMesh.new()
	mesh.size=Vector2(50.,50.)
	mesh.subdivide_depth=220
	backdrop.mesh=mesh
	# Include the curved wall above the floor in portrait camera culling.
	backdrop.custom_aabb=AABB(Vector3(-25.,-.1,-25.),Vector3(50.,12.,50.))
	var paint:=ShaderMaterial.new()
	paint.shader=Shader.new()
	paint.shader.code="""shader_type spatial;
	void vertex(){
		float y=max(-VERTEX.z-1.,0.);
		VERTEX.y+=y*y*.54;
		NORMAL=normalize(vec3(0.,1.,y*1.08));
	}
	void fragment(){
		vec2 p=SCREEN_UV-.5;
		float hot=max(0.,1.-dot(p,p)*2.);
		ALBEDO=vec3(.004,.015,.053)*(1.+.38*hot);
		EMISSION=vec3(.013,.117,.366)*hot*hot;
		ROUGHNESS=1.;
	}"""
	backdrop.material_override=paint
	backdrop.position.y=-.006
	root.add_child(backdrop)

func arrange(a:Rig,index:int,angle:float,x:float,action:String):
	a.visible=true
	a.rotation.y=angle
	a.position=Vector3(x,0.,0.)
	a.breath=.28+index*1.87
	a.pose(0.,0.,true,action,0.)

func portrait(a:Rig,i:int):
	arrange(a,i,PI+[-.24,.37,-.32,.18][i],0.,"idle")
	if i==3:a._bones[Rig.HEAD].rotation.x=-.04

# With "movie <output directory>", wait for an actual render before
# advancing. On an occluded macOS window movie mode can repeat old frames.
var frame_dir:=""
var frame_number:=0

func capture():
	await RenderingServer.frame_post_draw
	var path:=frame_dir.path_join("round%08d.png"%frame_number)
	if root.get_texture().get_image().save_png(path)!=OK:
		push_error("Could not save "+path)
		quit(1)
	frame_number+=1
	await process_frame

func turntable():
	for a in actors:a.hide()
	for i in 4:
		var a:=actors[i]
		arrange(a,i,PI,0.,"idle")
		a._blink_time=1.38+.15*i
		if i==3:a.breath=1.2
		for f in 78:
			var t:=smoothstep(0.,1.,f/77.)
			a.rotation.y=PI+lerpf(-.63,.57,t)*(1 if i%2==0 else -1)
			a.pose(1./30.,0.,true,"idle",0.)
			shot(Vector3(0,lerpf(1.678,1.421,t)*a._height,0.),lerpf(1.66,3.19,t)*a._height,23.9)
			await capture()
		a.hide()
	for i in 4:
		arrange(actors[i],i,PI,(i-1.5)*1.158,"idle")
	for f in 180:
		var t:=smoothstep(0.,147.,f)
		for i in 4:
			var a:=actors[i]
			a.rotation.y=PI+t*TAU+[-.12,-.05,.105,-.13][i]
			a.pose(1./30.,0.,true,"show" if f>=132 else "idle",0.)
		shot(Vector3(0.,1.063,0.),7.03+.32*sin(t*PI),22.6)
		await capture()

func review():
	var args:=OS.get_cmdline_user_args()
	if args.size()>0:label=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.msaa_3d=Viewport.MSAA_4X
	root.mesh_lod_threshold=.52
	studio()
	for i in 4:
		var a:=Rig.new()
		root.add_child(a)
		a.setup(i)
		actors.append(a)
		arrange(a,i,PI+[-.12,-.05,.105,-.13][i],(i-1.5)*1.16,"show")
	if label=="movie":
		if args.size()<2:
			push_error("Use -- movie <output directory> at 30 fps")
			quit(1)
			return
		frame_dir=args[1]
		DirAccess.make_dir_recursive_absolute(frame_dir)
		await turntable()
		print("Captured ",frame_number," frames")
		quit()
		return
	shot(Vector3(0,1.062,0),6.97,22.6)
	await snap("lineup")
	for i in 4:arrange(actors[i],i,[.23,-.22,.17,-.21][i],(i-1.5)*1.015,"idle")
	shot(Vector3(0,1.067,0),5.8,23.9)
	await snap("backs")
	for a in actors:a.hide()
	for kind in ["heads","hands","profile","front"]:
		await compare_views(kind)
	quit()

# Separate camera exposures keep neighbouring props out of the portraits.
func compare_views(kind:String):
	var strip:=Image.create_empty(root.size.x,root.size.y,false,Image.FORMAT_RGBA8)
	var width:=root.size.x/4
	for i in 4:
		var a:=actors[i]
		match kind:
			"heads":
				portrait(a,i)
				shot(Vector3(0.,1.65*a._height,0.),1.82,24.4)
				await snap("portrait"+str(i))
				shot(Vector3(-.019 if i==2 else 0.,1.606*a._height,0.),2.7*a._height,19.6)
			"hands":
				arrange(a,i,PI,0.,"show" if i!=3 else "idle")
				var side:=0 if i==2 else 1
				var fore:=a._bones[Rig.FORE+side]
				var loc:Vector3=fore.to_global(Vector3(0,-.365,-.04))
				# Look past the microphone and over the edge of the laptop.
				var offset:Vector3=[Vector3(-.68,.15,.23),Vector3(-.14,.15,.73),
					Vector3(.25,.15,.73),Vector3(-.51,.54,.05)][i]
				camera.position=loc+offset
				camera.look_at(loc)
				camera.fov=28.
			_:
				arrange(a,i,PI+(1.25 if kind=="profile" else 0.),0.,"idle")
				a._bones[Rig.HEAD].rotation=Vector3.ZERO
				shot(Vector3(.02 if kind=="profile" else 0.,1.635*a._height,0.),2.86*a._height,20.1)
		for j in 5:await process_frame
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		frame.convert(Image.FORMAT_RGBA8)
		strip.blit_rect(frame,Rect2i((root.size.x-width)/2,0,width,root.size.y),Vector2i(i*width,0))
		a.hide()
	print("VIEW ",label," ",kind," ",strip.save_jpg(folder+label+"-"+kind+".jpg",.984))
