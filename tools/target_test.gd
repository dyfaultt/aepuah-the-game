extends SceneTree
## Collision contract for opening reads, locked areas, true/false pet hits and vertical reach.
const MOVES=preload("res://melee.gd")
var g
var p
var t
var readout
var checks:=0
var errors:=[]

func _initialize():call_deferred("run")

func check(ok:bool,description:String):
	checks+=1
	if not ok:
		errors.append(description)
		push_error(description)

func setup(k:int):
	g.kind=k
	g.start()
	g.stage_survey()
	p=g.player
	t=g.actor_pool[4]
	for a in g.fighters:
		if a!=p:a.spawn_delay=99.
	t.spawn_delay=0.
	t.position=p.position+Vector3(.27,0.,-1.76)
	t.facing=Vector3.BACK
	t.rotation.y=PI

func hint()->String:
	return readout.read(p,t,p.footprint,p.attack_dir,p.combo)

func dylan_basics():
	setup(3)
	t.position=p.position+Vector3.FORWARD*4.4
	g.survey_step(2)
	check(p.vibe.free_agents()==2 and readout.used==1 and not readout.laptop_only and readout.marks[0].melee==readout.CLEAR,"both free, ranged opener")
	for i in 4:
		p.begin_beat(i)
		check(p.attack_range==[4.55,4.96,6.2,6.55][i] and p.attack_width==[.58,2.03,.81,2.92][i] and p.attack_damage==[10.,11.,15.,22.][i],"assisted beat %d reach and damage"%i)
		check(p.covers(p.position+p.attack_dir*1.05),"assisted beat %d also hits at close range"%i)
		p.cancel_chain()
	p.vibe.damage(1,25.)
	p.begin_beat(0)
	check(p.vibe.free_agents()==1 and p.attack_range==4.55 and is_equal_approx(p.attack_damage,7.),"one agent, same reach and 70 percent damage")
	p.vibe.damage(0,25.)
	g.survey_step(1)
	check(not readout.laptop_only and p.attack_damage==7.,"a knockout cannot change an attack in progress")
	p.cancel_chain()
	p.hit_cool=0.
	g.survey_step(1)
	check(p.vibe.free_agents()==0 and readout.laptop_only and readout.used==1 and readout.marks[0].melee=="OUT OF RANGE","laptop warning at former opener range")
	t.position=p.position+Vector3.FORWARD*1.5
	p.begin_beat(0)
	p.vibe.respawn[0]=.001
	g.survey_step(1)
	check(p.vibe.free_agents()==1 and readout.laptop_only and readout.marks[0].melee==readout.CLEAR and p.attack_damage==6.,"reboot during swing preserves laptop reach and warning")
	p.cancel_chain()
	p.hit_cool=0.
	p.vibe.respawn[1]=.001
	g.survey_step(2)
	check(p.vibe.free_agents()==2 and not readout.laptop_only and p.opener_range()==4.55,"both back, ranged basics restored")

func run():
	seed(34682)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	readout=g.fx.action_fx.readout
	await physics_frame
	for k in 4:
		setup(k)
		g.survey_step(2)
		check(readout.used==1 and readout.marks[0].melee==readout.CLEAR,"live before attacking "+str(k))
		for i in 4:
			p.stamina=100.
			p.begin_beat(i)
			var edge:Vector3=p.position+p.attack_dir*(p.attack_range+MOVES.BODY_RADIUS)
			t.position=edge-p.attack_dir*.01
			check(hint()==readout.CLEAR,"body just touching %d/%d"%[k,i])
			t.position=edge+p.attack_dir*.01
			check(hint()=="OUT OF RANGE","clear of edge %d/%d"%[k,i])
			p.cancel_chain()
	dylan_basics()
	setup(0)
	p.strike()
	t.position=p.position+p.attack_dir
	t.position.y=p.position.y+MOVES.UP+.02
	check(hint()=="JUMP HIGHER","target above reach")
	t.position.y=p.position.y
	t.invul=.14
	check(hint()=="IMMUNE","invulnerability")
	t.invul=0.
	t.guard=true
	check(hint()=="PARRY","parry")
	t.guard_age=.28
	check(hint()=="GUARD","guard")
	t.guard=false
	t.dodge=.27
	check(hint()=="DODGE","dodge")
	t.dodge=0.
	var wall:=StaticBody3D.new()
	var solid:=CollisionShape3D.new()
	solid.shape=BoxShape3D.new()
	solid.shape.size=Vector3(4.,3.,.09)
	wall.add_child(solid)
	wall.position=p.position+Vector3.UP+p.attack_dir*.52
	g.add_child(wall)
	await physics_frame
	check(hint()=="BLOCKED","solid scenery")
	wall.queue_free()
	await physics_frame
	p.cancel_chain()
	p.jump()
	g.survey_step(6)
	p.position.y=3.2
	p.begin_beat(0)
	t.position=p.position+p.attack_dir
	t.position.y=p.position.y-MOVES.AIR_DOWN+.02
	check(hint()==readout.CLEAR,"inside airborne reach")
	t.position.y-=.04
	check(hint()=="TOO HIGH","outside airborne reach")
	for id in ["leia","shark","kiara"]:
		setup(0)
		p.gear.equip(id)
		var pet=p.gear.buddy
		g.survey_step(3)
		check(pet.previewing and pet.marker.visible,id+" live preview")
		var spot:Vector3=pet.center
		p.strike()
		check(pet.center.is_equal_approx(spot),id+" no reroll on strike")
		t.position=pet.center
		check(readout.read_pet(pet,t)==readout.CLEAR,id+" covered")
		t.position.y+=MOVES.UP+.01
		check(readout.read_pet(pet,t)=="JUMP HIGHER",id+" above pet")
		t.position=pet.center
		t.dodge=.1
		pet.attack()
		var before:int=readout.slot
		pet._contact()
		check(readout.slot==before and t.hp==100.,id+" no false confirmation")
		t.dodge=0.
		pet._contact()
		check(readout.slot!=before and t.hp<100. and readout.hits[before].words.begins_with("PET HIT"),id+" confirmed only on loss")
		g.fx.action_fx.reset()
		check(readout.hits[before].age>=readout.DURATION and not readout.visible,id+" retry clears marks")
	g.queue_free()
	await process_frame
	print("TARGET CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
