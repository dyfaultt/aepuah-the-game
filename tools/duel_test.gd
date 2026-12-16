extends SceneTree
## Exercise the same combat, camera, collision and animation clocks as a match.
## Run with Godot --headless --path game --fixed-fps 60 --script ../tools/duel_test.gd
var g
var p
var t
var checks:=0
var errors:Array[String]=[]
var wall:StaticBody3D

func _initialize():call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		errors.append(msg)
		push_error(msg)

func step(n:=1):g.survey_step(n)

func place(actor,offset:Vector3):
	actor._reset_state()
	actor.next_think=999.
	actor.position=g.campus.position+offset
	actor.rotation.y=0. if actor==p else PI
	actor.facing=-actor.basis.z
	actor.visible=true

func setup(distance:=15.,index:=1,at:=Vector3(0.,.05,24.)):
	g.set_mode("game")
	g.dylan_view.reset()
	g.creature_cd=999.
	g.end_web_hold()
	for b in g.fighters:
		if b!=p:b.spawn_delay=999.
	wall.position=Vector3.UP*250.
	wall.force_update_transform()
	t=g.actor_pool[index]
	place(p,at)
	place(t,at+Vector3(.92 if distance>=4. else 0.,0.,-distance))
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.yaw=0.
	g.pitch=-.015
	step(8)
	g.camera_step(0.)

func aim():
	var d:Vector3=p.duel.point(t)-g.cam.position
	g.yaw+=wrapf(atan2(-d.x,-d.z)-g.cam.rotation.y,-PI,PI)
	g.pitch+=atan2(d.y,p.flat(d).length())-g.cam.rotation.x
	p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	g.camera_step(0.)

func grab()->bool:
	aim()
	aim()
	var mark=p.duel.acquire(p)
	var ok:bool=mark==t and p.duel.begin(p,mark)
	check(ok,"target acquisition at "+str(t.position-p.position))
	return ok

func arrive(action:=""):
	var least:=INF
	var pressed:=false
	for i in 99:
		if not p.duel.active:break
		if not pressed and t.position.distance_to(p.position)<5.8:
			if action=="leg":p.cast(1)
			if action=="attack":p.strike()
			pressed=true
		step()
		least=minf(least,p.position.distance_to(t.position))
	check(not p.duel.active and p.duel.age<1.32,"arrival deadline")
	check(least>.84,"no interpenetration "+str(least))

func target_tests():
	setup()
	var before:Vector3=t.position
	check(p.duel.acquire(p)==t,"default shoulder camera finds centered opponent")
	if grab():
		var stock:int=p.webs
		step(2)
		check(p.model.prior=="grapple" and p.duel.tip(p,p.model.hand_global()).distance_to(p.duel.point(t))>.3,"outbound combat web")
		step(5)
		check(p.duel.tip(p,p.model.hand_global()).distance_to(p.duel.point(t))<.01,"combat attachment on chest")
		arrive()
		check(p.position.distance_to(t.position)<1.5,"arm's length")
		check(before.distance_to(t.position)<.015 and t.hp==100.,"dash leaves opponent alone")
		check(p.duel.uppercut==0. and p.cds[1]<=0. and p.ready_to_act(),"no automatic attack or recovery")
		check(p.webs==stock and p.duel.cooldown>0. and p.stats.casts==1,"independent charge and cooldown")
		check(not p.duel.begin(p,t),"repeat shot gated")
	setup()
	var other=g.actor_pool[2]
	place(other,t.position-g.campus.position+Vector3(1.,0.,1.))
	aim()
	check(p.duel.acquire(p)==t,"nearest to reticle within crowd")
	t.spawn_delay=999.
	check(p.duel.acquire(p)==other,"reacquire live neighbor")
	t.spawn_delay=0.
	wall.position=p.position+Vector3(.5,1.2,-5.)
	wall.force_update_transform()
	check(p.duel.acquire(p)==null and not p.duel.begin(p,t),"wall blocks both aim and cast")
	setup()
	p.duel.acquire(p)
	t.position+=Vector3.FORWARD*24.
	check(not p.duel.begin(p,t) and p.duel.cooldown==0.,"out of reach on release")
	setup()
	t.position=p.position+Vector3.BACK*8.
	check(p.duel.acquire(p)==null,"reject behind camera")
	setup()
	t.position=p.position+Vector3.RIGHT*7.+Vector3.FORWARD*4.
	check(p.duel.acquire(p)==null,"reject off reticle")
	for invalid in ["gone","hidden","range","wall","freeze","death"]:
		setup()
		if not grab():continue
		step(13)
		p.cast(1)
		match invalid:
			"gone":t.spawn_delay=999.
			"hidden":t.hide()
			"range":t.position+=Vector3.FORWARD*32.
			"wall":
				wall.position=p.position+Vector3(.25,1.2,-3.)
				wall.force_update_transform()
			"freeze":p.gear.frozen=.12
			"death":p.fined(150.)
		if p.alive:step(2)
		check(not p.duel.active and not p.duel.target and p.duel.queued_leg==0. and p.duel.uppercut==0.,invalid+" cancels intent")
		check(p.position.is_finite() and p.velocity.length()<13.,invalid+" bounded exit")
		if p.alive:step(12)
		check(p.cds[1]<=0.,invalid+" no phantom cast")
	setup()
	check(p.alive and p.duel.cooldown==0. and p.duel.launched==0.,"clean reuse")

func motion_tests():
	setup()
	t.walk=Vector3.RIGHT
	t.want_run=true
	if grab():
		arrive("leg")
		check(p.duel.uppercut>0. and p.is_on_floor(),"running target buffered uppercut")
		step(14)
		check(t.velocity.y>10.,"running target launched")
	setup(12.)
	t.jump()
	if grab():
		arrive()
		check(p.position.y>.7 and p.position.distance_to(t.position)<1.8,"track jumping opponent")
		p.cast(1)
		check(p.landing and p.duel.uppercut==0.,"genuinely airborne arrival stomps")
		step(22)
		check(not p.landing and p.is_on_floor(),"aerial arrival recovery")
	setup(10.)
	p.position.y+=6.
	t.position.y+=8.
	step(2)
	if grab():
		arrive("attack")
		check(p.position.y>3. and p.hitting>0.,"midair pursuit and melee")
	setup()
	p.position.y+=7.
	p.velocity=Vector3(4.,2.,-9.)
	step(3)
	if grab():
		arrive("leg")
		check(p.duel.uppercut>0. and not p.landing,"falling approach to grounded opponent gives uppercut")
		step(22)
		check(t.position.y>1.,"air to ground launch")
	setup()
	wall.position=t.position+Vector3(0.,1.2,-.57)
	wall.force_update_transform()
	if grab():
		arrive("leg")
		step(16)
		check(t.velocity.y>9. and t.position.z>wall.position.z,"uppercut by wall")
	setup()
	if grab():
		p.cast(1)
		arrive()
		check(p.duel.uppercut<=0. and p.cds[1]<=0.,"old grapple input expires")
	setup()
	if grab():
		arrive("attack")
		check(p.hitting>0. and p.combo==0,"buffered jab on arrival")
		step(14)
		check(t.hp<100.,"jab connects")
	setup()
	if grab():
		arrive("leg")
		check(p.duel.uppercut>0.,"committed uppercut before dodge")
		t.evade(Vector3.LEFT)
		step(20)
		check(t.hp==100. and t.duel.launched==0. and p.duel.pursuit==0.,"late dodge escapes buffered uppercut")
	setup()
	wall.position=p.position+Vector3(.5,-.65,-5.)
	wall.force_update_transform()
	if grab():
		step(12)
		p.cast(1)
		step(20)
		check(not p.duel.active and p.position.z>wall.position.z and t.hp==100.,"capsule stops at low wall")
		check(p.duel.queued_leg==0. and p.cds[1]<=0.,"failed crossing discards leg input")
	setup()
	t.walk=Vector3.BACK
	t.want_run=true
	if grab():
		arrive("leg")
		step(18)
		check(t.duel.launched>0.,"opponent running toward Dylan")
	setup()
	t.walk=Vector3.FORWARD
	t.want_run=true
	if grab():
		arrive("leg")
		step(18)
		check(t.duel.launched>0.,"opponent running away")
	setup()
	p.webs=0
	p.cds[0]=5.
	if grab():
		arrive()
		check(p.webs==0 and p.cds[0]>0.,"combat grapple available without swing stock")

func press(slot:int,down:bool,pad:bool):
	var event
	if pad:
		event=InputEventJoypadButton.new()
		event.button_index=JOY_BUTTON_LEFT_SHOULDER if slot==0 else JOY_BUTTON_RIGHT_SHOULDER
	else:
		event=InputEventKey.new()
		event.physical_keycode=KEY_Q if slot==0 else KEY_F
	event.pressed=down
	g.survey=false
	g._input(event)
	g.survey=true

func input_tests():
	for pad in [false,true]:
		setup()
		aim()
		press(0,true,pad)
		step(4)
		check(not p.duel.active and p.swing==0. and g.tap_target==t,"uncommitted tap")
		press(0,false,pad)
		check(p.duel.active and p.duel.target==t,"tap fires at rival")
		step(8)
		check(p.rope.visible and p.model.prior=="grapple","attached line and pose")
		for i in 70:
			if not p.duel.active or p.position.distance_to(t.position)<5.:break
			step()
		press(1,true,pad)
		press(1,false,pad)
		check(p.duel.queued_leg>0.,"F or RB buffered while closing")
		step(26)
		check(t.duel.launched>0. and p.duel.uppercut>0.,"complete tap to launch on both controls")
		setup()
		aim()
		press(0,true,pad)
		step(14)
		check(g.tap_left==0. and not p.duel.active and (p.swing>0. or g.web_seeking),"held input over target becomes swing")
		press(0,false,pad)
		check(not p.duel.active and p.swing==0.,"hold never converts on release")
		setup()
		aim()
		press(0,true,pad)
		g.set_mode("pause")
		press(0,false,pad)
		g.set_mode("game")
		check(not p.duel.active and g.web_buttons==0,"pause cancels pending tap")
		setup()
		t.spawn_delay=999.
		g.yaw=-.33
		g.pitch=.48
		g.camera_step(0.)
		press(0,true,pad)
		check(p.swing>0. and not p.duel.active,"immediate unambiguous swing")
		step(24)
		var release:Vector3=p.position
		place(t,release-g.campus.position+Vector3(1.,.04-release.y,-13.))
		aim()
		aim()
		press(0,false,pad)
		press(0,true,pad)
		press(0,false,pad)
		check(p.swing==0. and p.duel.active and p.duel.target==t,"same-tick swing release and enemy grapple")
		if p.duel.active:
			arrive("leg")
			check(p.duel.uppercut>0. and not p.landing,"swing to grounded grapple chain")
			step(22)
			check(t.duel.launched>0.,"swing release, grapple, launch")
		setup()
		t.spawn_delay=999.
		g.yaw=-.33
		g.pitch=.48
		g.camera_step(0.)
		press(0,true,pad)
		step(30)
		press(1,true,pad)
		press(1,false,pad)
		press(0,false,pad)
		check(p.landing and p.swing==0.,"swing to stomp")
		step(41)
		check(p.is_on_floor() and not p.landing,"lands after swing to stomp")

func leg_tests():
	for index in range(1,8):
		setup(1.47,index)
		p.cast(1)
		step(8)
		check(p.model.prior=="uppercut" and t.hp==100.,"wind-up "+str(index))
		step(6)
		check(t.hp==70. and t.velocity.y>12. and t.duel.launched>0.,"launch "+str(index))
		check(p.duel.pursuit>0. and p.cds[1]>11.,"pursuit opportunity "+str(index))
		step(36)
		check(t.position.y>3.7 and t.hp==70.,"apex and single hit "+str(index))
	setup(1.25)
	t.defend(true)
	t.guard_age=.34
	p.cast(1)
	step(16)
	check(t.hp>95. and t.duel.launched==0. and p.duel.pursuit==0.,"guard reduces damage and resists launch")
	setup(1.25)
	t.defend(true)
	p.cast(1)
	step(14)
	check(t.hp==100. and p.parry_time>0. and p.duel.uppercut<=0.,"parry interrupts uppercut")
	setup(1.25)
	t.evade(Vector3.BACK)
	p.cast(1)
	step(18)
	check(t.hp==100. and t.duel.launched==0.,"dodge avoids launch")
	setup(1.3)
	wall.position=p.position+Vector3(0.,1.2,-.68)
	wall.force_update_transform()
	p.cast(1)
	step(20)
	check(t.hp==100.,"wall blocks punch")
	setup(1.3)
	p.cast(1)
	step(7)
	p.gear.frozen=.25
	step(20)
	check(t.hp==100. and p.duel.uppercut==0.,"frozen wind-up cannot connect")
	setup(1.28)
	p.cast(1)
	step(13)
	p.jump()
	step(17)
	check(not p.is_on_floor() and p.velocity.y>7.,"jump queued in launch")
	step(24)
	check(p.position.y>2.8 and absf(p.position.y-t.position.y)<1.4,"aerial pursuit height")
	var cd:float=p.cds[1]
	p.cast(1)
	step(5)
	check(p.landing and p.model.prior=="stomp" and p.duel.pursuit<=0.,"bonus stomp prep")
	step(11)
	check(p.velocity.y< -10.,"downward acceleration")
	step(15)
	check(p.is_on_floor() and not p.landing and p.cds[1]<cd,"no cooldown restart")
	p.cast(1)
	check(p.duel.uppercut==0.,"one bonus only")
	for delay in [0,2,12,29]:
		setup(3.)
		p.jump()
		step(delay)
		p.cast(1)
		check(p.landing and p.duel.uppercut==0.,"jump to stomp "+str(delay))
		step(42)
		check(p.is_on_floor() and t.hp==70. and not p.landing,"one stomp hit "+str(delay))
	setup(1.5,3,Vector3(0.,.04,-23.2))
	p.walk=Vector3.FORWARD
	for i in 48:step()
	p.walk=Vector3.ZERO
	p.cast(1)
	check(p.duel.uppercut>0. and p.position.y>.35,"uppercut on campus portico")
	setup(1.2,3,Vector3(16.,13.42,-40.))
	step(14)
	p.cast(1)
	check(p.duel.uppercut>0. and p.position.y>12.,"uppercut on pitched roof")

func tap():
	press(0,true,false)
	step(3)
	press(0,false,false)

func busy(label:String):
	var casts:int=p.stats.casts
	tap()
	press(1,true,false)
	press(1,false,false)
	check(p.stats.casts==casts and p.swing==0. and not p.duel.active and g.web_buttons==0,label+" blocks conflicting casts")

func state_tests():
	setup()
	p.cds[1]=.11
	p.jump()
	step(6)
	p.cast(1)
	check(p.landing,"stomp at natural cooldown boundary")
	step(27)
	setup()
	aim()
	g.first_person=true
	g.camera_step(0.)
	aim()
	tap()
	check(p.duel.active and not p.model.visible,"eye camera grapple")
	g.first_person=false
	g.camera_step(0.)
	arrive("leg")
	step(21)
	check(p.model.visible and t.duel.launched>0.,"switch camera mid-grapple without losing target")
	setup()
	tap()
	arrive()
	p.jump()
	p.cast(1)
	check(p.landing and p.duel.uppercut==0.,"jump and stomp together after arrival")
	setup()
	tap()
	arrive()
	p.position.y+=.12
	p.velocity.y=-.12
	step(1)
	p.cast(1)
	check(p.duel.uppercut>0. and not p.landing,"near-ground step across uneven arrival")
	setup()
	press(0,true,false)
	press(0,true,true)
	step(3)
	press(0,false,false)
	check(not p.duel.active and g.web_buttons!=0,"partial key-up keeps dual hold")
	press(0,false,true)
	check(p.duel.active and p.stats.casts==1 and g.web_buttons==0,"dual button press makes exactly one grapple")
	p.gear.frozen=.22
	step(3)
	check(not p.duel.active and p.duel.queued_leg==0.,"freeze clears mixed input")
	step(16)
	setup()
	tap()
	step(20)
	p.stun=.44
	step(1)
	check(not p.duel.active and p.casting<=0.,"heavy stagger interrupts zip")
	setup()
	p.jump()
	step(9)
	p.evade(Vector3.RIGHT)
	busy("air dash")
	step(16)
	aim()
	aim()
	tap()
	check(p.duel.active,"grapple directly after air dash")
	step(12)
	p.gear.equip("flag")
	p.gear.use_active()
	check(not p.gear.flight.on,"volley cloak cannot steal grapple")
	t.spawn_delay=999.
	step(3)
	p.gear.use_active()
	check(p.gear.flight.on,"volley cloak works after invalid target")
	busy("volley")
	p.gear.flight.reset()
	p.gear.active=""
	setup()
	p.defend(true)
	busy("guard")
	p.defend(false)
	tap()
	check(p.duel.active,"grapple immediately after guard")
	p.defend(true)
	check(not p.guard,"no guard during grapple")
	p.gear.equip("sky")
	p.gear.use_active()
	check(not p.gear.flight.on,"cape blocked during grapple")
	g.yaw=PI
	g.pitch=.43
	p.facing=Vector3.BACK
	step(12)
	check(p.duel.active and p.duel.target==t,"sweeping camera cannot redirect attached dash")
	arrive("leg")
	step(17)
	check(t.duel.launched>0.,"buffer aimed at grapple despite camera")
	p.gear.active=""
	setup()
	p.evade(Vector3.RIGHT)
	busy("dodge")
	step(30)
	aim()
	aim()
	tap()
	check(p.duel.active,"retarget immediately after dodge")
	p.parried(Vector3.BACK)
	step()
	check(not p.duel.active and p.duel.queued_leg<=0. and not p.rope.visible,"parry releases combat web")
	setup()
	p.jump()
	step(13)
	p.cast(1)
	busy("stomp")
	step(22)
	check(p.is_on_floor() and p.cds[1]>0.,"impact cooldown")
	aim()
	aim()
	tap()
	check(p.duel.active,"grapple immediately after stomp")
	arrive("leg")
	check(p.duel.uppercut<=0. and p.cds[1]>0.,"no buffered cooldown bypass")
	setup()
	p.jump()
	step(14)
	p.cast(1)
	t.spawn_delay=999.
	g.yaw=-.33
	g.pitch=.48
	g.camera_step(0.)
	press(0,true,false)
	step(29)
	check(p.swing<=0. and p.is_on_floor(),"held Q in stomp cannot auto-fire after landing")
	press(0,false,false)
	press(0,true,false)
	check(p.swing>0.,"fresh hold after landing")
	step(20)
	p.gear.equip("sky")
	p.gear.use_active()
	check(not p.gear.flight.on and p.swing>0.,"cape blocked during swing")
	press(0,false,false)
	p.gear.use_active()
	check(p.gear.flight.on,"cape after release")
	busy("cape")
	p.gear.flight.reset()
	p.gear.active=""
	setup()
	t.spawn_delay=999.
	var base:Vector3=p.position
	var box:BoxShape3D=wall.get_child(0).shape
	box.size=Vector3(6.,2.4,4.)
	wall.position=base+Vector3(0.,1.2,-2.4)
	wall.force_update_transform()
	p.jump()
	p.walk=Vector3.FORWARD
	p.mantle.held=true
	step(22)
	check(p.mantle.active,"real ledge catch")
	busy("mantle")
	step(40)
	p.mantle.held=false
	p.walk=Vector3.ZERO
	check(not p.mantle.active and p.is_on_floor(),"mantle finishes with conflicting inputs")
	p.cast(1)
	check(p.duel.uppercut>0.,"uppercut just after climb")
	box.size=Vector3(5.,3.,.1)
	setup()
	var alternate=g.actor_pool[2]
	place(alternate,t.position-g.campus.position+Vector3(5.,0.,0.))
	aim()
	check(g.grapple_mark==t,"initial manual target")
	press(0,true,false)
	var first=t
	t=alternate
	aim()
	aim()
	check(g.grapple_mark==t,"switch reticle to new opponent")
	press(0,false,false)
	check(not p.duel.active and p.duel.cooldown==0.,"no silent redirection during tap")
	tap()
	check(p.duel.active and p.duel.target==t,"new press confirms manual switch")
	arrive("leg")
	step(16)
	check(first.hp==100. and t.hp<100.,"only selected opponent launched")
	for companion in ["kiara","leia","shark"]:
		setup()
		p.gear.equip(companion)
		tap()
		arrive("attack")
		check(p.gear.buddy.winding and p.hitting>0.,companion+" winds on buffered jab")
		step(26)
		check(t.hp<89. and p.gear.buddy.visible,companion+" pet follow-up")
		p.cancel_chain()
		p.gear.clear_pet()

func restart_tests():
	setup()
	tap()
	step(15)
	p.cast(1)
	var event:=InputEventJoypadMotion.new()
	event.axis=JOY_AXIS_TRIGGER_RIGHT
	event.axis_value=1.
	g.survey=false
	g._input(event)
	g.survey=true
	p.fined(120.)
	step()
	check(g.mode=="result" and not p.alive and not p.duel.active and g.tap_target==null,"death closes pending tap")
	event.axis_value=0.
	g.survey=false
	g._input(event)
	g.survey=true
	check(not g.trigger_r,"trigger release on result screen")
	var dylan=p
	for choice in [1,2,3,0]:
		if choice==1:
			# Trigger held through a result screen, released while the
			# next intro owns input. No held attack should carry over.
			event.axis_value=1.
			g.survey=false
			g._input(event)
			g.survey=true
		g.kind=choice
		g.start()
		if choice==1:
			event.axis_value=0.
			g.survey=false
			g._input(event)
			g.survey=true
			check(not g.trigger_r,"right trigger released during intro")
		g.stage_survey()
		p=g.player
		check(p.kind==choice and p.human and p.alive and p.stats.casts==0,"new round "+str(choice))
		check(g.web_buttons==0 and not g.web_seeking and not dylan.duel.active and dylan.duel.queued_leg==0. and dylan.duel.cooldown==0.,"clean input and state "+str(choice))
		if choice!=0:
			press(0,true,false)
			press(0,false,false)
			check(p.stats.casts==1 and p.cds[0]>0. and p.swing<=0. and not p.duel.active,"other actor retains power "+str(choice))
		if choice==1:
			place(dylan,Vector3(0.,.05,24.))
			place(p,Vector3(0.,.05,19.3))
			step(8)
			check(not dylan.duel.in_bot_range(dylan,p),"bot declines 4.7m uppercut")
			dylan.charge=0.
			for i in 64:g.duel(dylan,p,4.7)
			check(dylan.cds[1]<=0.,"actual bot preserves Leg Day against distant target")
			p.position=dylan.position+Vector3.FORWARD*1.55
			check(dylan.duel.in_bot_range(dylan,p),"bot can uppercut at 1.55m")
			p.position=dylan.position+Vector3.FORWARD*4.7
			dylan.jump()
			step(9)
			check(dylan.duel.in_bot_range(dylan,p),"bot can stomp at 4.7m")
			for i in 64:g.duel(dylan,p,4.7)
			check(dylan.landing and dylan.cds[1]>0.,"actual bot switches to aerial stomp")
	setup()
	tap()
	check(p==dylan and p.duel.active and p.duel.target==t,"Dylan restored after all opponents")

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	wall=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	collision.shape=BoxShape3D.new()
	collision.shape.size=Vector3(5.,3.,.1)
	wall.add_child(collision)
	g.add_child(wall)
	await physics_frame
	target_tests()
	motion_tests()
	input_tests()
	leg_tests()
	state_tests()
	restart_tests()
	print("DUEL CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
