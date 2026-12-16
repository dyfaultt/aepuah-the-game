extends SceneTree
## Render the actual articulated game cast under consistent studio lights.
## godot --path game --resolution 1536x950 --fixed-fps 60 --script ../tools/sculpt_studio.gd
var output_dir=ProjectSettings.globalize_path("res://../previews/sculpt/")

const CAST = preload("res://avatar.gd")
var actors=[]
var cam
func _initialize():call_deferred("record")
func light(color,power,rot,shadows=false):
	var sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.light_color=Color(color)
	sun.light_energy=power
	sun.rotation_degrees=rot
	sun.shadow_enabled=shadows
	sun.directional_shadow_max_distance=15
	sun.shadow_bias=.03
func snap(name):
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(output_dir+name+".jpg",.98)
func record():
	seed(331)
	DirAccess.make_dir_recursive_absolute(output_dir)
	root.msaa_3d=Viewport.MSAA_4X
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("333b60")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy=.50
	env.ambient_light_color=Color("c9d2ff")
	env.ssao_enabled=true
	env.ssao_radius=.22
	env.ssao_intensity=1.95
	env.ssao_detail=1.
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.05
	env.tonemap_white=4.5
	cam=Camera3D.new()
	root.add_child(cam)
	cam.environment=env
	cam.fov=30.
	cam.current=true
	cam.position=Vector3(0,1.07,5.05)
	cam.look_at(Vector3(0,1.11,0))
	light("ffd7aa",2.11,Vector3(-28,-32,0),true)
	light("ffa44d",3.3,Vector3(-22,-137,0))
	light("909cff",2.45,Vector3(-31,118,0))
	var floor_model=MeshInstance3D.new()
	floor_model.mesh=PlaneMesh.new()
	floor_model.mesh.size=Vector2(32,32)
	floor_model.position.y=-.001
	var ground=StandardMaterial3D.new()
	ground.albedo_color=Color("5f6185")
	floor_model.material_override=ground
	root.add_child(floor_model)
	for i in 4:
		var avatar=CAST.new()
		root.add_child(avatar)
		avatar.setup(i)
		avatar.position=Vector3((i-1.5)*1.048-.094,0,0)
		avatar.rotation.y=PI+[-.23,-.11,.20,-.16][i]
		avatar.pose(0.,0.,true,"show",0.)
		actors.append(avatar)
	await snap("front")
	for i in 4:
		actors[i].rotation.y=[.21,-.25,-.19,.23][i]
		actors[i].pose(0.,0.,true,"idle",0.)
	await snap("back")
	for i in 4:
		actors[i].visible=i==0
		actors[i].rotation.y=0.
		actors[i].position.x=0
	cam.position=Vector3(.47,1.36,1.51)
	cam.look_at(Vector3(.15,1.30,0))
	cam.fov=54.
	actors[0].pose(0.,0.,true,"swing",.5)
	await snap("shoulder")
	for i in 4:
		actors[i].visible=true
		actors[i].position.x=(i-1.5)*.56
		actors[i].position.y=1.78*(1.-actors[i]._height)
		actors[i].rotation.y=PI+[-.11,-.17,.36,.16][i]
		actors[i].pose(0.,0.,true,"idle",0.)
	cam.position=Vector3(0,1.7,3.)
	cam.look_at(Vector3(0,1.57,0))
	cam.fov=25.5
	await snap("heads")
	quit()
