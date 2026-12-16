extends SceneTree
# Deterministic flight, camera aiming and impact checks on the campus.
var game
var fighter
var target
var issues:=[]
var checks:=0
var capture:=false

func _initialize():call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		issues.append(why)
		push_error(why)

func step(n:int):game.survey_step(n)

func photo(label:String):
	if not capture:return
	await game.snap("flight-"+label)

func run():
	seed(46363)
	capture="--photos" in OS.get_cmdline_user_args()
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	game.kind=0
	game.start()
	game.stage_survey()
	fighter=game.player
	target=game.fighters[4]
	for a in game.fighters:
		if a!=fighter:a.spawn_delay=99.
	var flight=fighter.gear.flight
	var base:Vector3=fighter.position
	var normal_track=game.fx.music.stream
	fighter.gear.equip("sky")
	fighter.gear.use_active()
	step(34)
	check(flight.on and fighter.position.y>2. and fighter.model.prior=="cape","airborne hover")
	if not game.fx.silenced:check(game.fx.music.stream==flight.SKY_MUSIC,"updraft theme")
	await photo("hover")
	fighter.walk=Vector3.FORWARD
	step(23)
	check(fighter.position.z<base.z-2.5,"forward flight")
	await photo("rush")
	var level:float=fighter.position.y
	game.pitch=.49
	step(24)
	check(fighter.position.y>level+1.5,"climb by looking up and moving")
	level=fighter.position.y
	fighter.walk=Vector3.ZERO
	step(16)
	check(absf(fighter.position.y-level)<1.,"hover without directional input")
	target.spawn_delay=0.
	target.position=fighter.position+Vector3.RIGHT*3.
	target.position.y=base.y
	fighter.gear.use_active()
	step(4)
	check(flight.slamming and fighter.model.prior=="dive" and fighter.velocity.y<0.,"same button dives")
	step(15)
	check(game.pitch<0. and game.pitch>=-.23,"manual dive eases camera toward landing")
	await photo("slam")
	var cape=flight._cape
	check(not flight.on and is_instance_valid(cape) and cape.material_override.get_shader_parameter("opacity")<1.,"cape fades after impact")
	step(22)
	check(flight._cape==null and cape.is_queued_for_deletion(),"cape retired after fade")
	check(fighter.is_on_floor() and not flight.on and not flight.slamming,"impact ends flight")
	check(target.hp==58.,"slam damage")
	fighter.gear.use_active()
	check(not flight.on and flight.cooldown>8.,"cannot re-launch on cooldown")
	flight.cooldown=.05
	step(4)
	check(flight.cooldown==0.,"cooldown reaches zero")
	fighter.position=base
	fighter.velocity=Vector3.ZERO
	fighter.gear.use_active()
	step(32)
	fighter.gear.frozen=.4
	fighter.gear.use_active()
	step(10)
	check(flight.on and not flight.slamming and fighter.velocity==Vector3.ZERO,"freeze blocks manual dive")
	step(18)
	fighter.walk=Vector3.FORWARD
	fighter.gear.equip("stick")
	target.position=base+Vector3.RIGHT*9.
	game.pitch=-1.28
	step(55)
	check(fighter.is_on_floor() and not flight.on and flight.cooldown>0.,"steered touchdown auto-slams")
	check(is_equal_approx(target.hp,16.),"natural touchdown gets stick reach and deals one hit")
	fighter.walk=Vector3.ZERO
	fighter.gear.equip("flag")
	check(not flight.on and flight._cape==null and flight.cooldown==0.,"switch to other cape")
	fighter.position=base
	fighter.velocity=Vector3.ZERO
	target.position=base+Vector3(.68,0.,-9.)
	target.velocity=Vector3.ZERO
	target.shove=Vector3.ZERO
	target.hp=100.
	game.pitch=-.22
	fighter.gear.use_active()
	step(22)
	if not game.fx.silenced:check(game.fx.music.stream==flight.FLAG_MUSIC,"redline theme")
	await photo("trail")
	check(flight._trail.visible and fighter.position.y>2. and flight.laser==0.,"flag rises before volley")
	fighter.gear.use_active()
	step(38)
	check(flight.laser>2. and target.hp<100. and flight._beams[0].visible,"automatic eye beam connects")
	step(8)
	check(not flight._trail.visible,"short flag trail clears aim")
	await photo("laser")
	if capture:
		game.cam.position=fighter.position+Vector3(3.,2.85,-2.36)
		game.cam.look_at(fighter.position+Vector3.UP*1.38)
		await photo("eyes")
		game.camera_step(0.)
	step(109)
	var strength:float=flight._beams[0].material_override.get_shader_parameter("opacity")
	check(strength>0. and strength<1.,"laser shader fades after final damage tick")
	step(13)
	check(is_equal_approx(target.hp,55.),"six laser ticks")
	check(flight.on and flight.laser<=0. and not flight._beams[0].visible,"beam expires before landing")
	step(40)
	check(not flight.on and fighter.is_on_floor() and flight.cooldown>8.,"automatic landing and cooldown")
	check(flight._cape==null and flight._beams.is_empty(),"cape and beam nodes retired")
	if not game.fx.silenced:check(game.fx.music.stream==normal_track,"resumes campus theme")
	flight.cooldown=0.
	game.yaw=PI
	fighter.gear.use_active()
	step(63)
	check(is_equal_approx(target.hp,55.),"laser ignores rivals behind camera")
	game.yaw=0.
	step(12)
	check(target.hp<55.,"aim can change during volley")
	fighter.gear.frozen=.72
	fighter.walk=Vector3.FORWARD
	var at:Vector3=fighter.position
	step(17)
	check(fighter.position.distance_to(at)<.01 and flight.laser<=0.,"freeze interrupts laser")
	fighter.walk=Vector3.ZERO
	step(64)
	check(not flight.on and fighter.is_on_floor(),"interrupted volley lands after thaw")
	fighter.position=base
	target.hp=55.
	var wall:=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(4.,8.,.3)
	collision.shape=shape
	wall.add_child(collision)
	game.stage.add_child(wall)
	wall.position=base+Vector3(0.,2.,-4.)
	await physics_frame
	flight.cooldown=0.
	fighter.gear.use_active()
	target.position=base+Vector3(.68,0.,-9.)
	step(74)
	check(is_equal_approx(target.hp,55.),"wall blocks eye beams")
	flight.reset()
	wall.queue_free()
	await physics_frame
	step(58)
	target.gear.equip("flag")
	var rival_flight=target.gear.flight
	rival_flight.bot(fighter)
	step(21)
	check(rival_flight.on and rival_flight._cape.is_visible_in_tree(),"visible rookie cape")
	step(39)
	check(fighter.hp<100.,"bot laser follows rival")
	step(190)
	check(not rival_flight.on and not target.model.beaming,"bot lands after volley")
	if not game.fx.silenced:
		# Simulated steps advance much faster than the audio mixer. Let
		# it release the last sound buffers before shutting down Godot.
		game.fx.music.stop()
		for source in game.fx.pool:source.stop()
		await create_timer(.35).timeout
	await physics_frame
	print("FLIGHT CHECKS ",checks," failed ",issues)
	quit(0 if issues.is_empty() else 1)
