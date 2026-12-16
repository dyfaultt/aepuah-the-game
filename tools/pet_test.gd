extends SceneTree
## Deterministic combat checks with the actual gear, combo clock and arena rays.
var game
var fighter
var target
var errors:=[]
var checks:=0

func _initialize():call_deferred("run")

func expect(ok,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func setup(id:String,offset:Vector3):
	game.kind=0
	game.start()
	game.stage_survey()
	fighter=game.player
	target=game.fighters[4]
	for a in game.fighters:
		if a!=fighter and a!=target:a.spawn_delay=99.
	target.position=fighter.position+offset
	target.facing=Vector3.BACK
	fighter.gear.equip(id)
	return fighter.gear.buddy

func shape_checks(pet,id:String):
	fighter.strike()
	expect(pet.winding and pet.marker.visible,id+" telegraph on windup")
	expect(pet.square==(id=="leia") and pet.ink.get_shader_parameter("square")==pet.square,id+" correct decal")
	var heading=pet.zone_angle
	var center=pet.center
	game.survey_step(5)
	expect(heading==pet.zone_angle,id+" stable aim during windup")
	expect(pet.marker.global_position.distance_to(pet.center)<.23,id+" decal tracks center")
	var side=pet.marker.global_basis.x
	var front=pet.marker.global_basis.z
	expect(pet.covers(pet.center+side*.999) and not pet.covers(pet.center+side*1.001),id+" boundary")
	expect(pet.covers(pet.center+.92*(side+front))==pet.square,id+" corner shape")
	expect(not pet.covers(pet.center+Vector3.UP*2.11),id+" height limit")
	fighter.cancel_chain()
	expect(not pet.marker.visible and not pet.winding,id+" cancel")
	game.survey_step(3)
	var alpha=pet.remnant.material_override.get_shader_parameter("opacity")
	expect(pet.remnant.visible and alpha>0. and alpha<1.,id+" shader fades cancelled area")
	game.survey_step(13)
	expect(target.hp==100. and not pet.remnant.visible,id+" cancelled attack retires without damage")
	fighter.stamina=100.
	fighter.begin_beat(0)
	expect(pet.zone_angle!=heading and pet.center!=center,id+" different direction")
	game.survey_step(12)
	expect(not pet.winding and pet.marker.visible,id+" release holds marker")
	# Three rivals now stand near the marked edge, clear of the original
	# strike. Two touch it and the last misses by one centimeter.
	side=pet.marker.global_basis.x.normalized()
	center=pet.center
	var edge=pet.half_size+fighter.MOVES.BODY_RADIUS
	var second=game.fighters[5]
	var miss=game.fighters[6]
	for a in [second,miss]:a.spawn_delay=0.
	target.position=center
	second.position=center-side*(edge-.01)
	miss.position=center+side*(edge+.01)
	game.survey_step(8)
	expect(pet.landed and pet.center==center,id+" locked impact point")
	expect(target.hp==96. and second.hp==96. and miss.hp==100.,id+" two inside, one outside")
	fighter.cancel_chain()

func run():
	seed(4373)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	for id in ["kiara","leia","shark"]:
		shape_checks(setup(id,Vector3.FORWARD*2.8),id)
		await physics_frame
		var pet=setup(id,Vector3.FORWARD*1.55)
		fighter.strike()
		game.survey_step(13)
		expect(target.hp==89.,id+" fighter contact before pet")
		game.survey_step(8)
		expect(pet.position.y>fighter.position.y+.36,id+" leap")
		expect(target.hp==85.,id+" separate pet contact")
		game.survey_step(10)
		expect(target.hp==85.,id+" once per leap")
		expect(pet.winding,id+" second combo marker")
		game.survey_step(20)
		expect(target.hp==67.,id+" second combo beat")
		await physics_frame
		pet=setup(id,Vector3(1.17,0,-2.42))
		fighter.strike()
		game.survey_step(23)
		expect(target.hp==96.,id+" can connect outside fighter range")
		fighter.cancel_chain()
		game.survey_step(14)
		fighter.walk=Vector3.LEFT
		fighter.jump()
		game.survey_step(18)
		expect(pet.position.y>1.,id+" follows jump")
		game.survey_step(46)
		expect(pet.position.distance_to(fighter.position)<2.1,id+" returns to heel")
		await physics_frame
	var pet=setup("kiara",Vector3.FORWARD*4.1)
	fighter.gear.equip("sky")
	fighter.strike()
	game.survey_step(22)
	expect(pet.mantle.visible and pet.spray.visible,"equipped cape activates frost")
	var before=pet.spray_time
	game.mode="pause"
	pet.advance(.2)
	expect(pet.spray_time==before,"pause freezes frost effect")
	game.mode="upgrade"
	pet.advance(.01)
	expect(pet.spray_time>before,"frost continues during upgrade")
	game.mode="game"
	expect(target.hp==95. and target.gear.frozen>0.,"breath reaches distant target")
	expect(is_instance_valid(target.gear.ice) and target.gear.ice.visible,"ice visible")
	target.strike()
	expect(target.hitting<=0.,"freeze locks attacks")
	fighter.cancel_chain()
	fighter.gear.equip("flag")
	game.survey_step(3)
	expect(pet.spray.visible and pet.spray_time>before,"released breath fades across cancellation")
	game.survey_step(60)
	expect(not pet.mantle.visible and not pet.spray.visible,"mantle and spray retire")
	expect(not target.gear.ice.visible and target.gear.frozen<=0.,"thaw")
	fighter.gear.equip("leia")
	expect(fighter.gear.pet=="leia" and not pet.visible,"one pet at a time")
	await physics_frame
	expect(not is_instance_valid(pet),"old pet freed")
	for active in ["flag","stick"]:
		pet=setup("kiara",Vector3(1.05,0,-3.65))
		fighter.gear.equip(active)
		fighter.strike()
		game.survey_step(25)
		expect(not pet.mantle.visible and target.gear.frozen<=0.,"only the slam cape grants frost")
		expect(target.hp==(96. if active=="stick" else 100.),"stick extends the pounce "+active)
		await physics_frame
	for id in ["leia","shark"]:
		pet=setup(id,Vector3.FORWARD*1.55)
		fighter.gear.equip("sky")
		fighter.strike()
		game.survey_step(23)
		expect(target.hp==85. and target.gear.frozen<=0.,id+" keeps normal attacks with cape")
		await physics_frame
	pet=setup("kiara",Vector3.FORWARD*1.55)
	fighter.gear.equip("sky")
	target.gear.trip=2.
	fighter.strike()
	game.survey_step(25)
	expect(target.hp==100. and target.gear.frozen<=0.,"Shrooms immunity prevents pet damage and freeze")
	await physics_frame
	pet=setup("kiara",Vector3.FORWARD*1.55)
	fighter.gear.equip("sky")
	fighter.strike()
	target.dodge=.51
	target.dodge_dir=Vector3.ZERO
	game.survey_step(22)
	expect(target.hp==100. and target.gear.frozen<=0.,"dodge prevents both contact and freeze")
	await physics_frame
	pet=setup("shark",Vector3.FORWARD*2.55)
	fighter.jump()
	game.survey_step(11)
	fighter.strike()
	expect(pet.marker.visible and pet.marker.global_position.y>1.,"airborne zone at fighter height")
	expect(pet.covers(pet.center+Vector3.DOWN*2.84) and not pet.covers(pet.center+Vector3.DOWN*2.86),"airborne height limits")
	game.survey_step(22)
	expect(target.hp==96.,"airborne attack reaches grounded target")
	await physics_frame
	for frost in [false,true]:
		pet=setup("kiara",Vector3(1.05,0,-2.35))
		if frost:fighter.gear.equip("sky")
		var wall:=StaticBody3D.new()
		var collider:=CollisionShape3D.new()
		collider.shape=BoxShape3D.new()
		collider.shape.size=Vector3(4.,4.,.25)
		wall.add_child(collider)
		game.stage.add_child(wall)
		wall.position=fighter.position+Vector3(1.05,1.,-1.)
		await physics_frame
		fighter.strike()
		game.survey_step(25)
		expect(target.hp==100.,"wall stops "+("breath" if frost else "pounce"))
		wall.queue_free()
		await physics_frame
	print("PET CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
