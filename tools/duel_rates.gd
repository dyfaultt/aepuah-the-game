extends SceneTree
## Drive real physics ticks, including mid-grapple changes to physics tick rate.
## Use --fixed-fps 60 --quit-after 1450 with this stand-alone scene test.
var g
var p
var t
var checks:=0
var errors:Array[String]=[]
func _initialize():call_deferred("run")
func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func duel_start():
	g.end_web_hold()
	g.creature_cd=999.
	g.dylan_view.reset()
	g.mouse_attack=false
	g.trigger_r=false
	p._reset_state()
	t._reset_state()
	p.next_think=999.
	t.next_think=999.
	p.position=g.campus.position+Vector3(0,.05,24.)
	t.position=p.position+Vector3(.96,0.,-16.)
	p.facing=Vector3.FORWARD
	p.rotation.y=0.
	t.facing=Vector3.BACK
	t.rotation.y=PI
	g.yaw=0.
	g.pitch=-.01
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.camera_step(0.)

func tap(code:int,down:bool):
	var key:=InputEventKey.new()
	key.physical_keycode=code
	key.pressed=down
	g.survey=false
	g._input(key)
	g.survey=true

func held(down:bool):
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=down
	g.survey=false
	g._input(click)
	g.survey=true

func sample(dt:float):
	g.drive(dt)
	g.local_clock+=dt
	g.tick(dt)
	g.fx._physics_process(dt)
	g.fx.action_fx._physics_process(dt)
	g.fx.afterimages._physics_process(dt)

func scenario(rate:int,attack:bool):
	Engine.physics_ticks_per_second=rate if rate>0 else 30
	duel_start()
	var at:=-.29
	var pressed:=false
	var pulled:=false
	var action:=false
	var jumped:=false
	var stomped:=false
	var arrived:=-1.
	var contact:=-1.
	var apex:=0.
	var min_gap:=INF
	var fastest:=0.
	var label:="%s Hz %s "%[str(rate) if rate>0 else "30→120→30→60","hold" if attack else "launch"]
	while at<2.36:
		await physics_frame
		var dt:float=p.get_physics_process_delta_time()
		if at>=-.07 and not pressed:
			tap(KEY_Q,true)
			pressed=true
		if at>=0. and not pulled:
			tap(KEY_Q,false)
			check(p.duel.active,label+"tap")
			pulled=true
		if rate==0:
			Engine.physics_ticks_per_second=120 if at>=.21 and at<.68 else 30 if at<1.3 else 60
		if pulled and not action and (attack or p.position.distance_to(t.position)<6.):
			action=true
			if attack:held(true)
			else:tap(KEY_F,true);tap(KEY_F,false)
		if contact>=0. and not attack and not jumped:
			tap(KEY_SPACE,true)
			tap(KEY_SPACE,false)
			jumped=true
		if jumped and at-contact>.82 and not stomped:
			tap(KEY_F,true)
			tap(KEY_F,false)
			stomped=true
		sample(dt)
		if pulled and not p.duel.active and arrived<0.:arrived=at
		if t.hp<100. and contact<0.:contact=at
		min_gap=minf(min_gap,p.position.distance_to(t.position))
		fastest=maxf(fastest,p.velocity.length())
		apex=maxf(apex,t.position.y)
		at+=dt
	if attack:held(false)
	print(label,"arrival %.3f hit %.3f minimum gap %.2f peak %.2f speed %.1f enemy hp %.1f"%[arrived,contact,min_gap,apex,fastest,t.hp])
	check(arrived>=.50 and arrived<=.73,label+"arrival")
	check(min_gap>.75 and min_gap<1.6,label+"melee standoff")
	check(fastest>33. and fastest<39.,label+"peak speed")
	check(contact>.61 and contact<=.95,label+"buffered contact")
	if attack:
		check(t.hp<=75.,label+"held attack weaves on arrival")
	else:
		check(apex>4.1 and apex<4.8,label+"launch height")
		check(p.is_on_floor() and t.is_on_floor() and t.hp==53.5,label+"pursuit landing")
		check(p.duel.pursuit==0. and p.cds[1]>9.,label+"one follow-up")

func timing():
	Engine.physics_ticks_per_second=60
	await physics_frame
	for delay in [14,22,30,38,42,46,50,54,60,64]:
		duel_start()
		t.position=p.position+Vector3.FORWARD*1.42
		for i in 12:sample(1./60.)
		p.cast(1)
		for i in 14:sample(1./60.)
		p.jump()
		for i in delay:sample(1./60.)
		p.cast(1)
		var capture:=false
		for i in 90:
			sample(1./60.)
			if not capture and not p.landing:
				print("Stomp pressed +",delay,"f. Rival height on impact ",snappedf(t.position.y,.01))
				capture=true
		print("Stomp outcome +",delay,"f HP ",t.hp)
		check(t.hp==(70. if delay<30 else 53.5),"wave expires or connects once +%d"%delay)

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	t=g.actor_pool[1]
	for b in g.fighters:
		if b!=p and b!=t:b.spawn_delay=999.
	for rate in [30,60,120,0]:
		await scenario(rate,false)
		await scenario(rate,true)
	await timing()
	print("DUEL RATE CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
