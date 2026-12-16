extends SceneTree
## Rendered real-game milestones, including the actual arrival/command cameras.
## --path game --resolution 1600x900 --fixed-fps 60 --audio-driver Dummy --script ../tools/braeden_apocalypse_review.gd
var game
var p
var apoc
var low
var high
var output:String
var captures:Array[String]=[]

func _initialize():call_deferred("run")
func step(frames:int):game.survey_step(frames)

func place(actor,point:Vector3):
	actor.setup(game,actor.number,actor.kind,point)
	actor.next_think=999.
	actor.opening=true
	actor.facing=Vector3.BACK
	actor.rotation.y=PI
	actor.hp=150.

func photo(label:String,center:=Vector3.INF,offset:=Vector3(8.,6.,10.)):
	game.camera_step(0.)
	if center.is_finite():
		game.cam.position=center+offset
		game.cam.look_at(center+Vector3.UP)
		game.cam.fov=49.
	game.update_hud()
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var path:=output.path_join(label+".png")
	var error:=root.get_texture().get_image().save_png(path)
	if error!=OK:
		push_error("Cannot save apocalypse capture: "+path)
		quit(1)
		return
	captures.append(path)
	print("APOCALYPSE CAPTURE ",path)

func run():
	if DisplayServer.get_name()=="headless":
		push_error("Apocalypse review needs a rendered display driver")
		quit(1)
		return
	seed(720113)
	output=ProjectSettings.globalize_path("res://../build/braeden-apocalypse-review")
	DirAccess.make_dir_recursive_absolute(output)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	game.kind=2
	game.start()
	game.stage_survey()
	p=game.player
	apoc=game.apocalypse
	for actor in game.fighters:actor.spawn_delay=999.
	p.setup(game,0,2,game.campus.position+Vector3(0.,.05,24.))
	p.next_think=999.
	p.opening=true
	p.facing=Vector3.FORWARD
	p.rotation.y=0.
	game.elapsed=0.
	game.creature_cd=999.
	game.fine_time=999.
	game.arrived=true
	game.yaw=0.
	game.pitch=-.19
	low=game.fighters[4]
	high=game.fighters[5]
	var platform:=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(4.,3.,4.)
	collision.shape=box
	platform.add_child(collision)
	var mesh:=MeshInstance3D.new()
	var block:=BoxMesh.new()
	block.size=box.size
	mesh.mesh=block
	var paint:=StandardMaterial3D.new()
	paint.albedo_color=Color("8c8075")
	mesh.material_override=paint
	platform.add_child(mesh)
	game.add_child(platform)
	platform.position=p.position+Vector3(-7.,1.45,-4.)
	platform.force_update_transform()
	place(low,p.position+Vector3.FORWARD*6.)
	place(high,platform.position+Vector3.UP*1.56)
	await physics_frame
	step(6)
	p.charge=100.
	p.cast(2)
	step(65)
	await photo("01-reaper-arrival")
	step(76)
	await photo("02-giant-arrival")
	step(80)
	await photo("03-reaper-form",p.position,Vector3(4.,2.7,-5.2))
	p.cast(2)
	step(60)
	await photo("04-flood-warning")
	step(65)
	await photo("05-flood-command")
	step(360)
	await photo("06-flood-high-ground",apoc.origin+Vector3(-4.,0.,-4.),Vector3(-10.,8.,12.))
	var point:Vector3=low.position
	apoc.command_strike(point)
	step(29)
	await photo("07-strike-telegraph")
	step(27)
	await photo("08-giant-grab",point,Vector3(9.,7.,11.))
	step(75)
	await photo("09-fly-echo",point,Vector3(7.,5.,9.))
	p.ult=.01
	step(6)
	await photo("10-cleanup")
	print("BRAEDEN APOCALYPSE REVIEW COMPLETE ",captures.size()," captures in ",output)
	game.queue_free()
	await process_frame
	quit()
