extends SceneTree
## Exercise the real capsule, skeletal heel contacts, moving lock and landing.
## Godot --headless --path game --fixed-fps 60 --script ../tools/twister_test.gd
var g
var iggy
var rival
var other
var checks:=0
var errors:=[]

func _initialize():call_deferred("run")

func check(ok,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func stage(kind:=1):
	g.kind=kind
	g.start()
	g.stage_survey()
	iggy=g.actor_pool[1]
	rival=g.actor_pool[0]
	other=g.fighters[4]
	for a in g.fighters:
		if a not in [iggy,rival]:a.spawn_delay=99.
	iggy.position=g.START
	iggy.facing=Vector3.FORWARD
	iggy.rotation.y=0.
	rival.position=iggy.position+Vector3(.95,0.,-6.)
	rival.facing=Vector3.BACK
	rival.rotation.y=PI
	g.survey_step(6)
	iggy.charge=100.

func journey():
	stage()
	other.spawn_delay=0.
	other.position=iggy.position+Vector3(-.4,0.,-3.)
	g.update_hud()
	check(g.hud.data.has("twister_lock"),"ready aim marker")
	iggy.cast(2)
	var cast=iggy.heel_cast
	check(cast and cast.target==rival,"reticle beats the closer off-axis rival")
	if not cast:return
	var feet:=0
	var together:=false
	var starts:=0
	var on_floor:=true
	var locked:=false
	var initial:Vector3=rival.position
	rival.walk=Vector3.RIGHT*.28
	for frame in range(1,71):
		g.survey_step(1)
		if on_floor and not iggy.is_on_floor():starts+=1
		on_floor=iggy.is_on_floor()
		var rig=iggy.model
		var left:Vector3=rig._bones[rig.FOOT].to_global(Vector3(.067,-.085,.058))
		var right:Vector3=rig._bones[rig.FOOT_R].to_global(Vector3(-.067,-.085,.058))
		var contact:bool=left.distance_to(right)<.06
		if contact and not together:
			feet+=1
			check(not on_floor and iggy.position.y>.8,"airborne heel contact "+str(feet))
		together=contact
		if frame==32:
			g.yaw=.36
			other.position=iggy.position+Vector3(.99,0.,-4.)
		if rival.twister and not locked:
			locked=true
			check(on_floor and cast.clicks==3 and feet==3,"three clicks precede grounded pickup")
			check(cast.entry.distance_to(initial)>1. and cast.funnel.visible,"funnel follows moving target")
	check(locked and starts==1 and feet==3,"one jump and three separated contacts")
	if not locked:return
	var first:Vector3=rival.position
	var angle:float=rival.rotation.y
	g.survey_step(38)
	check(rival.position.y>first.y+1. and not rival.is_on_floor(),"rival lifts off")
	check(absf(rival.rotation.y-angle)>TAU and rival.position.distance_to(first)>1.5,"rival spins and orbits")
	check(iggy.ready_to_act() and not rival.ready_to_act(),"only the captured rival loses control")
	check(not other.twister and other.hp==100. and iggy.waves.is_empty(),"no repeated waves or second victim")
	rival.jump()
	rival.strike()
	rival.evade(Vector3.LEFT)
	rival.defend(true)
	check(not rival.guard and rival.dodge<=0. and rival.hitting<=0.,"no escape through inputs after capture")
	g.survey_step(50)
	check(cast.flight_time>0. and cast.launch.y>3.9 and rival.hp==100.,"launch from the lip before damage")
	var altitude:=0.
	for frame in 180:
		g.survey_step(1)
		altitude=maxf(altitude,rival.position.y)
		if not rival.twister:break
	check(altitude>25. and not cast.funnel and not rival.twister,"high arc and funnel cleanup")
	check(rival.position.distance_to(first)>120. and rival.xz().dot(Vector2(first.x,first.z))<0.,"opposite side of the opening map")
	check(rival.position.distance_to(cast.landing)<.15 and not g.auto_outside(rival),"lands at a safe destination")
	check(rival.hp==62. and iggy.stats.hits==1,"one landing hit")
	g.survey_step(2)
	check(rival.is_on_floor() and rival.ready_to_act(),"returns control on solid ground")

func misses():
	stage()
	rival.spawn_delay=99.
	iggy.cast(2)
	check(iggy.charge==100. and not iggy.heel_cast,"no opponent costs no charge")
	rival.spawn_delay=0.
	iggy.cast(2)
	g.survey_step(61)
	rival.evade(Vector3.RIGHT)
	g.survey_step(14)
	check(not rival.twister and rival.stats.dodges==1 and not iggy.heel_cast,"a timed dodge beats the pickup")
	stage()
	iggy.cast(2)
	g.survey_step(32)
	rival.die(null)
	other.spawn_delay=0.
	other.position=iggy.position+Vector3.FORWARD*3.
	g.survey_step(42)
	check(not other.twister and not iggy.heel_cast and other.hp==100.,"no retarget after knockout")

func cleanup():
	stage(0)
	iggy.cast(2)
	g.survey_step(80)
	check(rival.twister and rival.human,"bot Iggy can capture the player")
	if not rival.twister:return
	var cast=rival.twister
	var at:Vector3=rival.position
	g.set_mode("pause")
	g._physics_process(.5)
	check(rival.position==at and cast.funnel.visible,"pause holds the vortex")
	g.set_mode("game")
	rival.die(null)
	check(not rival.twister and not cast.funnel,"death releases the effect")
	stage()
	iggy.cast(2)
	g.survey_step(80)
	var active=rival.twister
	g.menu()
	check(active and not active.funnel and not rival.twister,"round reset clears a live funnel")

func run():
	seed(31337)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	await physics_frame
	journey()
	await physics_frame
	misses()
	await physics_frame
	cleanup()
	await process_frame
	print("TWISTER CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
