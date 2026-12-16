extends SceneTree
## Exercise deployment and pursuit using the live arena and the rookie AI.
var game
var checks := 0
var failures := []

func check(ok:bool, detail:String):
	checks += 1
	if not ok:
		failures.append(detail)
		push_error(detail)

func _initialize():call_deferred("run")

func run():
	seed(42771)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey = true
	await physics_frame
	game.start()
	game.stage_survey()
	var power = game.summons
	var p = game.player
	var mark = game.fighters[4]
	for other in game.fighters:
		if other!=p and other!=mark:other.spawn_delay = 100.
	p.gear.equip("drive")
	mark.position = p.position+Vector3.BACK*2.
	p.gear.use_active()
	check(power.target(p)==null and p.gear.police_cd==0.,"miss does not consume cooldown")
	mark.position = p.position+Vector3(.68,0,-6)
	game.pitch = -.064
	game.camera_step(0.)
	check(power.target(p)==mark,"reticle selects visible fighter")
	game.update_hud()
	check(game.hud.data.has("lock") and game.hud.data.mark=="ROOKIE 05","HUD identifies marked rival")
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3,4,.4)
	collider.shape = box
	wall.add_child(collider)
	game.stage.add_child(wall)
	wall.position = p.position+Vector3(0,1,-3)
	await physics_frame
	check(power.target(p)==null,"wall blocks target lock")
	wall.queue_free()
	await physics_frame
	mark.position = p.position+Vector3(.68,0,-44)
	check(power.target(p)==null,"lock has limited range")
	mark.position = p.position+Vector3(.68,0,-6)
	game.fx.silenced = false
	p.gear.use_active()
	game.fx.silenced = true
	p.gear.use_active()
	check(power.pending.size()==2 and game.fighters.size()==game.ROSTER,"defer registration during iteration")
	check(p.gear.police_cd==120.,"two minute cooldown")
	game.update_hud()
	check(not game.hud.data.has("lock"),"cooldown removes lock")
	power.advance(0.)
	check(game.fighters.size()==game.ROSTER+2,"two officers")
	var lead = power.members[0].actor
	var second = power.members[1].actor
	var sound = power.members[0].audio
	check(sound.stream.get_length()>2.,"siren on dispatch")
	await physics_frame
	game.set_mode("pause")
	check(sound.stream_paused,"pause siren")
	game.set_mode("game")
	for cop in [lead,second]:
		check(cop.style==4 and cop.hp==100. and cop.quarry==mark,"rookie stats and target")
		check(cop.can_hit(mark) and not cop.can_hit(p) and not cop.can_hit(second),"quarry only")
		check(cop.model._skin.get_child_count()>=3,"animated uniform and cap")
		check(cop.position.distance_to(mark.position)<7.,"spawn nearby")
	var initial:float = lead.position.distance_to(mark.position)
	game.survey_step(25)
	check(lead.position.distance_to(mark.position)<initial,"chase marked rival")
	game.survey_step(80)
	check(mark.hp<100. and p.hp==100. and game.alive==game.ROSTER,"officers attack without entering standings")
	var before:int = game.kills
	var boxes:int = game.crates.size()
	second.take(mark,500.,0.)
	power.advance(0.)
	check(power.members.size()==1 and lead.alive and not second.alive,"officer can be defeated")
	check(game.crates.size()==boxes and game.kills==before,"no score or loot for defeating an officer")
	mark.hp = 1.
	mark.invul = 0.
	mark.take(lead,12.,0.)
	power.advance(0.)
	check(game.kills==before+1,"summoner receives elimination")
	check(power.members.is_empty() and game.fighters.size()==game.ROSTER,"surviving officer retires with quarry")
	await physics_frame
	check(not is_instance_valid(lead) and not is_instance_valid(second),"officer cleanup")
	# Match each of the four lead rigs and every rookie jersey style.
	for i in [0,1,2,3,8,9,10,11]:
		var actor = game.fighters[i]
		actor.spawn_delay = 0.
		var dark = power.shadow(actor)
		check(dark.model._model_index==actor.kind and dark.model.default_extra,"copied model "+str(i))
		check(dark.style==4 and dark.kind==4 and dark.can_hit(actor) and actor.can_hit(dark),"rookie controller "+str(i))
		dark.begin_beat(3)
		check(dark.move_title=="BOOT" and dark.attack_damage==18.,"rookie finisher "+str(i))
		dark.model.pose(.05,2.,true,"hit",.5)
		check(dark.model.hand_global().is_finite(),"articulated double "+str(i))
	power.advance(power.DURATION-1.)
	check(power.members.size()==8 and power.members[0].shade.get_shader_parameter("decay")>.1,"dissolve near timeout")
	power.advance(1.01)
	check(game.fighters.size()==game.ROSTER and power.members.is_empty(),"timed removal")
	for other in game.fighters:
		if other!=p:other.spawn_delay = 100.
	p.gear.resolve_trip(.09)
	p.hp = 1.
	for i in 180:
		if not p.alive:break
		game.survey_step(1)
	check(not p.alive and game.mode=="result" and game.ego_death,"double causes ego death")
	game.start()
	check(not game.ego_death and game.fighters.size()==game.ROSTER and power.members.is_empty(),"clean retry")
	await physics_frame
	print("SUMMON CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
