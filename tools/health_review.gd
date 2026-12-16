extends SceneTree
## Show two complete exchanges, staggered heals, and recovery after a hit.
## Godot Movie Maker at 30 FPS dispatches two 60 Hz physics ticks per frame.
func _initialize():call_deferred("run")

func run():
	seed(345123)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=1
	g.start()
	g.stage_survey()
	var p=g.player
	var foe=g.actor_pool[3]
	for a in g.fighters:
		if a!=p and a!=foe:a.spawn_delay=90.
	foe.spawn_delay=0.
	foe.position=p.position+Vector3(.62,0.,-2.31)
	foe.facing=Vector3.BACK
	foe.rotation.y=PI
	foe.next_think=90.
	g.pitch=-.127
	p.gear.store_heal("protein")
	p.gear.store_heal("joint")
	p.gear.store_heal("joint")
	p.gear.store_heal("pupperonies")
	foe.gear.store_heal("pupperonies")
	foe.gear.store_heal("protein")
	g.survey_step(12)
	for i in 426:
		await physics_frame
		if i in [18,204]:
			p.strike()
			foe.strike()
		if i==220:
			p.buffer_follow()
			foe.buffer_follow()
		if i in [99,149,171,373]:p.gear.use_heal()
		if i in [113,348]:foe.gear.use_heal()
		if i>=200 and i<290:
			p.walk=p.flat(foe.position-p.position).normalized()*.55 if p.position.distance_to(foe.position)>2.24 else Vector3.ZERO
		else:p.walk=Vector3.ZERO
		g.survey_step(1)
		g.update_hud()
		if i%24==0:print("METER ",i," | ",p.hp," ",foe.hp," ",p.gear.selected_heal," ",p.gear.joints.size()," d ",p.position.distance_to(foe.position))
	g.queue_free()
	await process_frame
	await process_frame
	quit()
