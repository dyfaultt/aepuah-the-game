extends SceneTree
## Ensure active trips read on rivals, fade with the simulation, and leave
## no stray world effect after a death, early trip end or actor reuse.
var checks:=0
var errors:=[]
func _initialize():call_deferred("run")

func expect(ok:bool,message:String):
	checks+=1
	if not ok and message not in errors:
		errors.append(message)
		push_error(message)

func run():
	seed(90087)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.kind=1
	g.start()
	g.stage_survey()
	var effects:=[]
	for actor in g.fighters:
		var s=actor.gear.spores
		effects.append(s)
		expect(not s.visible and s.get_parent()==actor,"inactive "+str(actor.number))
		expect(s.mesh==effects[0].mesh and s.mesh.get_surface_count()==1,"shared mesh")
	var p=g.player
	var r=g.fighters[2]
	r.spawn_delay=0.
	for fighter in [p,r]:
		fighter.gear.store_heal("shrooms")
		fighter.gear.use_heal()
		fighter.gear.advance(.43)
		var s=fighter.gear.spores
		expect(fighter.gear.trip>0. and s.is_visible_in_tree(),"active "+str(fighter.number))
		expect(is_equal_approx(s._age,.43),"time integration")
		fighter.position+=Vector3(1.,0.,1.)
		expect(s.global_position.is_equal_approx(fighter.position),"disconnected from actor")
		expect(s._outcome==0.,"unexpected outcome")
	# Check that time comes from gear.advance and never from frame callbacks.
	var age:float=p.gear.spores._age
	await process_frame
	await process_frame
	expect(p.gear.spores._age==age,"clock continued without simulation")
	p.gear.resolve_trip(.13)
	r.gear.resolve_trip(.04)
	expect(p.gear.spores.visible and p.gear.spores._outcome==1.,"bonus glow")
	expect(r.gear.spores.visible and r.gear.spores._outcome==-1.,"nightmare tint")
	expect(p.gear.spores.mesh==r.gear.spores.mesh,"per-instance phases on shared material")
	p.gear.advance(1.16)
	expect(not p.gear.spores.visible and p.gear.stats>1.,"bonus expires visually only")
	r.gear.advance(9.97)
	expect(r.gear.spores.visible,"nightmare faded early")
	r.gear.advance(.04)
	expect(not r.gear.spores.visible,"nightmare left effects")
	p.gear.store_heal("shrooms")
	p.gear.use_heal()
	expect(p.gear.spores.visible and p.gear.spores._outcome==0.,"repeat use")
	p.gear.resolve_trip(.6)
	expect(not p.gear.spores.visible,"ordinary trip did not stop")
	r.gear.store_heal("shrooms")
	r.gear.use_heal()
	expect(r.gear.spores.visible,"rival reuse")
	r.die(null)
	expect(not r.gear.spores.visible,"leaked effect after death")
	g.start()
	g.stage_survey()
	for i in effects.size():
		var actor=g.fighters[i]
		expect(effects.has(actor.gear.spores) and not actor.gear.spores.visible,"reused fighter wake")
	g.queue_free()
	await process_frame
	await process_frame
	print("TRIP CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
