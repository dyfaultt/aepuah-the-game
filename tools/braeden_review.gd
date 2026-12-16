extends SceneTree
## Deterministic rendered milestones for the new kit. Images stay in ignored build/.
## Run --path game --resolution 1600x900 --fixed-fps 60 --audio-driver Dummy
## --script ../tools/braeden_review.gd. Use a graphics driver, not --headless.
var game
var p
var target
var output:String
var captures:Array[String]=[]
var wall:StaticBody3D

func _initialize():call_deferred("run")

func step(frames:int):game.survey_step(frames)

func reset():
	game.set_mode("game")
	game.fx.reset()
	game.elapsed=0.
	game.creature_cd=999.
	if wall:
		wall.position=Vector3.UP*250.
		wall.force_update_transform()
	for a in game.fighters:a.spawn_delay=999.
	p.setup(game,0,2,game.campus.position+Vector3(0.,.05,24.))
	p.facing=Vector3.FORWARD
	p.rotation.y=0.
	p.next_think=999.
	p.opening=true
	step(6)

func enemy(distance:float):
	target.setup(game,target.number,target.kind,p.position+Vector3.FORWARD*distance)
	target.next_think=999.
	target.facing=Vector3.BACK
	target.rotation.y=PI
	target.opening=true
	target.hp=300.

func photo(label:String,center:Vector3,offset:=Vector3(4.3,2.7,-5.4)):
	game.banner_time=0.
	if offset.is_finite():
		game.cam.global_position=center+offset
		game.cam.look_at(center+Vector3.UP*.95)
		game.cam.fov=43.
	else:
		game.camera_step(0.)
	game.update_hud()
	game.fx.action_fx.readout.teleport.reset()
	game.fx.action_fx.readout.advance(game.fx.action_fx,0.)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var path:=output.path_join(label+".png")
	var error:=root.get_texture().get_image().save_png(path)
	if error!=OK:
		push_error("Cannot save Braeden capture: "+path)
		quit(1)
		return
	captures.append(path)
	print("BRAEDEN CAPTURE ",path)

func swarm():
	p.charge=100.
	p.cast(2)
	step(65)

func reticle_photos():
	reset()
	var preview:Dictionary=p.braeden.teleport_preview()
	await photo("09-reticle-place",p.position.lerp(preview.point,.5),Vector3(-8.,5.,6.))
	p.cast(1)
	step(26)
	await photo("10-reticle-swap",p.position.lerp(p.last_can,.5),Vector3(-8.,5.,6.))
	p.position+=Vector3.BACK*3.
	p.velocity=Vector3.ZERO
	await photo("11-reticle-out-of-range",p.position.lerp(p.last_can,.5),Vector3(-9.,6.,7.))
	reset()
	swarm()
	preview=p.braeden.teleport_preview()
	await photo("12-reticle-blink",p.position.lerp(preview.point,.5),Vector3(8.,7.,7.))
	p.cds[1]=3.4
	await photo("13-reticle-cooldown",p.position.lerp(preview.point,.5),Vector3(8.,7.,7.))
	p.cds[1]=0.
	wall.position=p.position+Vector3(0.,1.2,-.48)
	wall.force_update_transform()
	await photo("14-reticle-blocked",p.position,Vector3(5.,4.,5.))
	reset()
	await photo("15-reticle-game-camera",p.position,Vector3.INF)
	p.cast(1)
	step(26)
	game.yaw=PI
	p.facing=Vector3.BACK
	await photo("17-reticle-anchor-behind",p.position,Vector3.INF)
	game.yaw=0.
	p.facing=Vector3.FORWARD
	swarm()
	await photo("16-reticle-swarm-game-camera",p.position,Vector3.INF)

func run():
	if DisplayServer.get_name()=="headless":
		push_error("braeden_review.gd needs a rendered display driver")
		quit(1)
		return
	seed(80217)
	output=ProjectSettings.globalize_path("res://../build/braeden-review")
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
	target=game.fighters[4]
	wall=StaticBody3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(4.,2.4,.3)
	var collision:=CollisionShape3D.new()
	collision.shape=shape
	wall.add_child(collision)
	var visible_wall:=MeshInstance3D.new()
	var box:=BoxMesh.new()
	box.size=shape.size
	visible_wall.mesh=box
	var paint:=StandardMaterial3D.new()
	paint.albedo_color=Color("a95b43")
	visible_wall.material_override=paint
	wall.add_child(visible_wall)
	game.add_child(wall)
	await physics_frame
	await reticle_photos()
	if "--reticle-only" in OS.get_cmdline_user_args():
		print("BRAEDEN RETICLE REVIEW COMPLETE ",captures.size()," captures in ",output)
		game.queue_free()
		await process_frame
		quit()
		return
	reset()
	await photo("01-normal",p.position)
	p.cast(1)
	step(24)
	p.cast(0)
	step(24)
	await photo("02-two-clouds",p.position.lerp(p.last_can,.5),Vector3(8.,6.,5.))
	reset()
	enemy(2.)
	p.cast(0)
	step(175)
	await photo("03-funk-stacks",p.position.lerp(target.position,.5),Vector3(5.,2.8,-5.))
	reset()
	swarm()
	await photo("04-swarm-form",p.position,Vector3(3.5,2.4,-4.3))
	enemy(7.)
	p.cast(0)
	step(15)
	await photo("05-hive-spear",p.position+Vector3.FORWARD*3.,Vector3(7.,4.,2.))
	reset()
	swarm()
	var before:Vector3=p.position
	enemy(8.)
	p.cast(1)
	step(18)
	await photo("06-cyclone-shift",before.lerp(p.position,.5),Vector3(8.,5.,4.))
	reset()
	swarm()
	p.evade(Vector3.RIGHT)
	step(10)
	await photo("07-swarm-dodge",p.position)
	for i in 4:
		reset()
		swarm()
		p.stamina=100.
		p.begin_beat(i)
		step(maxi(1,int(p.hit_length*60.*.43)))
		await photo("08-basic-"+str(i+1),p.position,Vector3(4.5,2.7,-5.))
	print("BRAEDEN REVIEW COMPLETE ",captures.size()," captures in ",output)
	game.queue_free()
	await process_frame
	quit()
