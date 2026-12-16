extends SceneTree
## Staged gameplay previews, using the same camera, controls and overlays as a match.
var g
func _initialize():call_deferred("run")
func run():
	seed(9457)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	await physics_frame
	g.kind=2
	g.start()
	g.stage_survey()
	var p=g.player
	var gear=p.gear
	g.pitch=-.20
	g.survey_step(11)
	await g.snap("loot-start")
	g.set_mode("pause")
	g.command("guide")
	await g.snap("loot-guide")
	g.set_mode("game")
	p.position=g.crates[0].at+Vector3(-.93,0,1.6)
	g.survey_step(8)
	await g.snap("loot-chest")
	g.collect(p,g.nearby(p))
	g.survey_step(16)
	await g.snap("loot-open")
	g.collect(p,g.nearby(p))
	await g.snap("loot-choice")
	g.choose(0)
	g.survey_step(15)
	await g.snap("loot-level")
	p.position=g.START
	g.survey_step(84)
	g.banner_time=0.
	var foe=g.fighters[4]
	foe.position=p.position+Vector3.FORWARD*2.2
	foe.spawn_delay=0.
	p.facing=Vector3.FORWARD
	p.defend(true)
	g.survey_step(23)
	await g.snap("loot-block")
	p.take(foe,51.,0.)
	g.survey_step(13)
	await g.snap("loot-cracks")
	p.take(foe,35.,0.)
	g.survey_step(8)
	await g.snap("loot-break")
	g.survey_step(66)
	p.hp=100.
	p.stamina=100.
	gear.equip("leia")
	p.jump()
	g.survey_step(13)
	p.strike()
	g.survey_step(6)
	await g.snap("loot-air")
	g.survey_step(50)
	var pad=g.med_pads[g.med_pads.find_custom(func(c):return c.id=="shrooms")]
	p.position=pad.at+Vector3(-1.,0.,1.73)
	g.survey_step(8)
	g.banner_time=0.
	await g.snap("loot-heal")
	g.collect(p,g.nearby(p))
	gear.equip("kiara")
	gear.equip("pizza")
	gear.equip("jersey")
	gear.equip("drive")
	p.position=g.START
	g.fighters[4].position=g.START+Vector3(.68,0.,-6.)
	g.pitch=-.09
	g.survey_step(15)
	g.banner_time=0.
	await g.snap("loot-lock")
	gear.use_active()
	g.survey_step(25)
	g.banner_time=0.
	await g.snap("loot-cops")
	gear.equip("sky")
	gear.use_active()
	p.walk=Vector3.FORWARD
	g.pitch=-.26
	g.survey_step(45)
	await g.snap("loot-sky")
	gear.equip("flag")
	gear.use_active()
	g.survey_step(57)
	await g.snap("loot-beams")
	p.walk=Vector3.ZERO
	gear.flight.reset()
	gear.equip("stick")
	p.position=g.START
	p.velocity=Vector3.ZERO
	g.pitch=-.21
	gear.use_heal()
	g.survey_step(106)
	await g.snap("loot-trip")
	gear.resolve_trip(.08)
	g.survey_step(30)
	await g.snap("loot-fear")
	gear.nightmare=0.
	gear.double_hit=false
	gear.cheese=.91
	g.banner_time=0.
	await g.snap("loot-pizza")
	var shade=g.summons.members.back().actor
	p.take(shade,1000.,0.)
	g.survey_step(1)
	await g.snap("loot-death")
	g.menu()
	g.fx.music.stop()
	for sound in g.fx.pool:sound.stop()
	await create_timer(.4).timeout
	await process_frame
	quit()
