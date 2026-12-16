extends SceneTree
## Exercise the game input handlers, fighter clocks and attack/ability effects
## together, with a repeatable 60 Hz simulation and no running bot decisions.
var game
var p
var errors:=[]
var checks:=0

func _initialize():call_deferred("run")

func expect(ok:bool,message:String):
	checks+=1
	if not ok:
		errors.append(message)
		push_error(message)

func start(kind:int):
	game.kind=kind
	game.start()
	game.stage_survey()
	p=game.player
	for actor in game.fighters:
		if actor!=p:actor.spawn_delay=90.
	p.charge=100.
	if kind==0:
		# Look up at Memorial Hall from the center walk.
		p.position=game.campus.position+Vector3(0,.05,-10.)
		game.pitch=.34
		game.camera_step(0.)

func step(n:=1):
	for i in n:
		game.drive(1./60.)
		game.survey_step(1)

func send(event):
	game.survey=false
	game._input(event)
	game.survey=true

func trigger(axis,down:bool):
	var event:=InputEventJoypadMotion.new()
	event.axis=axis
	event.axis_value=1. if down else 0.
	send(event)

func attack(pad:bool,down:bool):
	if pad:
		trigger(JOY_AXIS_TRIGGER_RIGHT,down)
		return
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=down
	send(click)

func power(pad:bool,slot:int,down:=true):
	if not pad:
		var key:=InputEventKey.new()
		key.physical_keycode=[KEY_Q,KEY_F,KEY_R][slot]
		key.pressed=down
		send(key)
	elif slot<2:
		var button:=InputEventJoypadButton.new()
		button.button_index=[JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER][slot]
		button.pressed=down
		send(button)
	else:
		trigger(JOY_AXIS_TRIGGER_LEFT,true)
		trigger(JOY_AXIS_TRIGGER_LEFT,false)

func wait_cast():
	for i in 60:
		if p.casting>0.:return
		step()
	expect(false,"missing power %s / beat %s"%[p.kind,p.combo])

func full_string(kind:int,slot:int,pad:bool):
	start(kind)
	var twister:=kind==1 and slot==2
	if twister or (kind==3 and slot==1):
		var target=game.fighters[4]
		target.spawn_delay=0.
		target.position=p.position+Vector3.FORWARD*7.
	var label:="%s / %s / %s"%[kind,slot,"pad" if pad else "mouse"]
	attack(pad,true)
	step(4)
	power(pad,slot)
	step(4)
	expect(p.sequence==0 and p.stats.casts==0 and p.charge==100. and p.cds==[0.,0.],label+" no early spend")
	wait_cast()
	expect(p.sequence==1 and p.hitting==0. and p.combo==0,label+" resolve opener before cast")
	expect(p.cue==null and p.contact_done,label+" retire attack effects")
	expect(p.model.skill==slot and p.stats.casts==1,label+" activation")
	var pose:String=["swing","uppercut","cast"][slot] if kind==0 else "cast"
	if twister:pose="heels"

	expect(p.model.prior==pose,label+" ability pose")
	if kind==3 and slot==1:
		expect(p.vibe.p.flight>0. and p.cds[1]==0.,label+" Codex in flight before duel")
		step(28)
		attack(pad,false)
		expect(p.service!=null and not p.queued and p.hitting<=0.,label+" duel consumes the queued follow-up")
		if p.service:p.service.duel.forfeit(1)
		step(68)
		expect(not p.service and p.cds[1]>44. and p.stats.casts==1 and p.hitting<=0.,label+" no attack leaks through result")
		return
	else:
		expect(p.charge==0. and p.stats.ultimates==1 if slot==2 else p.cds[slot]>0.,label+" charge or cooldown")
	if kind==3 and slot==2:
		step(75)
		attack(pad,false)
		expect(p.model.prior=="command" and p.model.vibe_chair and p.model.position.y>.2,label+" hovering chair after prompt")
		expect(not p.queued and p.hitting<=0. and p.sequence==1 and p.ult>0.,label+" hand off to agents")
		return
	if kind==0 and slot==0:
		step(12)
		expect(p.swing>0. and p.web.caught and not p.is_on_floor(),label+" hold through takeoff")
		power(pad,slot,false)
		expect(p.swing==0.,label+" release before continuing combo")
	var seen=[]
	for i in 240:
		step()
		if p.hitting>0. and p.combo not in seen:
			seen.append(p.combo)
			expect(p.casting<=0. and p.swing<=0. and not p.landing and p.model.prior=="hit",label+" clean return")
		if p.sequence==4 and p.hitting<=0.:break
	step(26)
	attack(pad,false)
	expect(seen==[1,2,3] and p.sequence==4 and p.hitting<=0.,label+" four beats per hold")
	expect(p.stats.casts==1,label+" exactly one cast")

func second_beat():
	start(3)
	p.strike()
	step(26)
	expect(p.combo==1 and not p.queued,"tap gives the ordinary automatic second strike")
	p.cast(0)
	wait_cast()

func follow_window():
	for delay in [7,29,45]:
		second_beat()
		step(delay)
		p.strike()
		step(16)
		expect(p.combo==(2 if delay<40 else 0),"resume during cast, in grace or restart after grace "+str(delay))
	second_beat()
	step(23)
	p.defend(true)
	p.strike()
	game.survey_step(1)
	expect(p.guard and p.hitting<=0. and not p.queued,"guard cancels grace")
	second_beat()
	p.gear.frozen=.12
	step(42)
	p.strike()
	expect(p.combo==0 and p.hitting>0.,"frozen interrupts continuation")

func late_power():
	for gap in [3,14]:
		start(3)
		p.strike()
		step(50)
		expect(p.hitting<=0. and p.sequence==2,"automatic cross completed")
		step(gap)
		p.cast(0)
		step(6)
		p.strike()
		step(16)
		if gap==3:expect(p.hitting>0. and p.combo==2,"late input during short recovery restores beat three")
		else:expect(p.hitting<=0. and p.sequence==2,"expired chain stays closed")

func interruptions():
	start(1)
	p.strike()
	p.cast(0)
	p.parried(Vector3.BACK)
	step(70)
	expect(p.stats.casts==0 and p.cds[0]==0. and p.hitting==0.,"parry clears pending power")
	p.strike()
	p.cast(1)
	p.jump()
	step(3)
	p.evade(Vector3.LEFT)
	step(45)
	expect(p.stats.casts==0 and p.cds[1]==0.,"air dodge cancels intent")
	start(2)
	p.strike()
	p.cast(0)
	p.fined(120.)
	expect(not p.alive and p._pending_power<0,"death clears input")
	start(2)
	p.strike()
	step(60)
	expect(p.stats.casts==0 and p.sequence==2,"pool reuse does not repeat a cast")

func availability():
	start(2)
	p.cds[0]=8.
	p.strike()
	p.cast(1)
	p.cast(0)
	wait_cast()
	expect(p.model.skill==1 and p.cds[0]>7. and p.cds[1]>9.,"unavailable replacement leaves first request intact")
	start(2)
	p.strike()
	p.cast(1)
	p.cds[1]=7.
	step(55)
	expect(p.sequence==2 and p.stats.casts==0,"failed recheck keeps normal melee")
	start(1)
	p.cds[0]=.32
	p.strike()
	p.cast(0)
	step(16)
	expect(p.stats.casts==0,"wait for recharge")
	step(5)
	expect(p.stats.casts==1 and p.cds[0]>7.,"recharge during recovery")
	start(0)
	p.strike()
	p.cast(0)
	wait_cast()
	p.cds[1]=4.
	p.cast(1)
	expect(p.swing>0. and p.webs==0,"unavailable slam leaves web attached")
	p.release_web()
	step(1)
	expect(p.swing==0. and p.combo==1 and p.hitting>0. and p.webs==0,"manual release returns to combo")
	start(0)
	p.jump()
	step(3)
	p.strike()
	p.cast(1)
	wait_cast()
	expect(p.landing and p.model.prior=="stomp","airborne strike weaves into Leg Day")
	for i in 90:
		if not p.landing:break
		step()
	step(5)
	expect(p.hitting==0. and p._slam_recovery>0.,"slam gets a readable contact pose")
	step(2)
	expect(p.combo==1 and p.hitting>0.,"resume after landing")
	start(1)
	var bot=game.fighters[1]
	bot.spawn_delay=0.
	bot.strike()
	bot.cast(0)
	step(22)
	expect(bot.stats.casts==0 and bot._pending_power<0,"no change to bot inputs")

func successive():
	start(3)
	var target=game.fighters[4]
	target.spawn_delay=0.
	target.position=p.position+Vector3.FORWARD*2.
	p.strike()
	for slot in 2:
		step(3)
		p.cast(slot)
		wait_cast()
		expect(p.sequence==slot+1 and p.stats.casts==slot+1,"power on successive beats "+str(slot))
		if slot==0:expect(p.landed==1 and target.hp<100.,"contact survives hit stop")
		if slot==1:break
		p.strike()
		for i in 40:
			if p.hitting>0.:break
			step()
		expect(p.combo==slot+1 and p.hitting>0.,"resume successive beats "+str(slot))
	step(32)
	expect(p.service!=null and p.hitting<=0. and not p.queued,"Denial of Service interrupts the second beat")
	p.cast(2)
	expect(p.ult==0. and p.stats.casts==2,"Night Shift cannot interrupt a duel")
	if p.service:p.service.duel.forfeit(1)
	step(68)
	p.cast(2)
	expect(p.stats.casts==3 and p.ult>0. and p.hitting<=0.,"Night Shift can start after the result")
	start(0)
	p.begin_beat(3)
	p.cast(2)
	step(29)
	expect(p.projectile!=null and p.stats.casts==0,"barbell releases before finisher recovery")
	wait_cast()
	step(64)
	expect(p.stats.casts==1 and p.sequence==4 and p.hitting==0.,"post-finisher power has no fifth beat")

func run():
	seed(29892)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	for pad in [false,true]:
		for kind in 4:
			for slot in 3:full_string(kind,slot,pad)
			# A normal round advances the scene tree between retries.
			# Flush deferred frees before building another batch of maps.
			await process_frame
	follow_window()
	late_power()
	interruptions()
	await process_frame
	availability()
	successive()
	print("WEAVE CHECKS ",checks," failed ",errors)
	game.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
