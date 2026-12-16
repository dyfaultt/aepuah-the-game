extends SceneTree
## Exercise the actual input path at the two timing boundaries:
## pressing attack and F before a zip ends, and dashing out of hit stun.
## Godot --headless --path game --fixed-fps 60 --script ../tools/combo_escape_test.gd
var g
var lab
var p
var t
var hz:=60
var pad:=false
var checks:=0
var errors:Array[String]=[]

func _initialize():call_deferred("run")

func check(ok:bool,message:String):
	checks+=1
	if ok:return
	var detail:="%d Hz %s %s"%[hz,"pad" if pad else "mouse",message]
	errors.append(detail)
	push_error(detail)

func send(e:InputEvent):
	g.survey=false
	g._input(e)
	g.survey=true

func key(code:int,down:bool):
	if pad:
		var button:=InputEventJoypadButton.new()
		button.button_index={KEY_Q:JOY_BUTTON_LEFT_SHOULDER,KEY_F:JOY_BUTTON_RIGHT_SHOULDER,KEY_CTRL:JOY_BUTTON_B}[code]
		button.pressed=down
		send(button)
	else:
		var event:=InputEventKey.new()
		event.physical_keycode=code
		event.pressed=down
		send(event)

func attack(down:bool):
	if pad:
		var trigger:=InputEventJoypadMotion.new()
		trigger.axis=JOY_AXIS_TRIGGER_RIGHT
		trigger.axis_value=1. if down else 0.
		send(trigger)
	else:
		var mouse:=InputEventMouseButton.new()
		mouse.button_index=MOUSE_BUTTON_LEFT
		mouse.pressed=down
		send(mouse)

func step():
	var dt:=1./hz
	g.local_clock+=dt
	g.drive(dt)
	g.tick(dt)

func restart(far:bool):
	g.combo_preset=1
	lab.distant=far
	lab.response=lab.Response.COUNTER if far else lab.Response.STAND
	lab.input(g,KEY_P,-1)
	for n in ceili(.2*hz):step()
	check(Engine.is_in_physics_frame() and absf(g.get_physics_process_delta_time()-1./hz)<.00001,"physics clock")

func zip(held:bool,delay_ms:int=-1,extra_tap:bool=false):
	restart(true)
	key(KEY_Q,true)
	step()
	key(KEY_Q,false)
	check(p.duel.active,"tap latched")
	if delay_ms<0:
		for i in hz:
			if p.position.distance_to(t.position)<5.5:break
			step()
	else:
		for i in roundi(delay_ms*hz/1000.):step()
	check(p.duel.active,"attack pressed on approach")
	attack(true)
	if not held:attack(false)
	for i in (2 if delay_ms>=0 else 1):step()
	check(p.duel.active,"leg pressed on approach")
	key(KEY_F,true)
	key(KEY_F,false)
	check(p.duel.queued_leg>0. and p.duel._attack>0.,"both actions pending")
	if extra_tap:
		step()
		check(p.duel.active,"extra tap before landing")
		attack(true)
		attack(false)
		check(p.duel.queued_leg>0. and p.duel._attack>0.,"extra attack preserves queued uppercut")
	var jab:=-1
	var launch:=-1
	var gap:=false
	for i in ceili(1.5*hz):
		step()
		if t.duel.launched>0.:
			launch=i
			break
		if t.stats.taken>0. and jab<0:
			jab=i
			check(p.combo==0 and p.hitting>0. and p.contact_done,"jab before the launcher")
		if jab>=0 and t.hit_chain.left<=0.:gap=true
	attack(false)
	check(jab>=0 and launch>jab,"jab followed by launch")
	check(not gap and not lab.replied and p.hp==100.,"no retaliation between moves")
	check(t.hit_chain.hits==2 and t.hit_chain.refreshes==1 and t.hit_chain.airborne,"power extends this chain once")
	check(p.duel.queued_leg<=0. and p.duel._attack<=0. and p.stats.casts==2,"each queued input consumed once")
	print("ZIP hz=",hz," pad=",pad," held=",held," delay_ms=",delay_ms," extra=",extra_tap," gap_ms=",roundi(1000.*(launch-jab)/hz)," hits=",t.hit_chain.hits," extensions=",t.hit_chain.refreshes)

func escape():
	restart(false)
	t.strike()
	for i in roundi(.10*hz):step()
	attack(true)
	attack(false)
	key(KEY_F,true)
	key(KEY_F,false)
	check(p.hitting>0. and p._pending_power==1,"later player jab and ability are pending")
	var first:=-1
	var second:=-1
	var free:=-1
	var tried:=false
	for i in hz*2:
		step()
		if p.hit_chain.hits==1 and first<0:
			first=i
			check(p.hitting<=0. and p._pending_power<0,"interrupt slower startup and buffered cast")
		if p.hit_chain.hits==2 and second<0:second=i
		if second>=0 and p.hit_chain.left>0. and p.hit_chain.left<=1./hz+.00001:
			tried=true
			key(KEY_CTRL,true)
			key(KEY_CTRL,false)
			check(p.dodge<=0. and p.dash_buffer<=0.,"last locked tick rejects dodge")
		if first>=0 and p.hit_chain.left<=0.:
			free=i
			break
	check(first>=0 and second>first and free>second and tried,"standard jab and cross form one window")
	check(p.hit_chain.escape>0. and p.ready_to_act() and p.dodge<=0. and t.hp==100.,"first free tick is actionable")
	var before:Vector3=p.position
	var hp:float=p.hp
	key(KEY_CTRL,true)
	key(KEY_CTRL,false)
	check(p.dodge>0. and not p.air_dash,"fresh input dodges immediately")
	p.take(t,10.,2.,false,null,t.CHAIN.MELEE)
	check(p.hp==hp and p.hit_chain.left==0.,"contact on dodge frame deals no damage")
	for n in ceili(.12*hz):step()
	check(p.position.distance_to(before)>.6 and p.dodge>0.,"physical dash displacement")
	print("ESCAPE hz=",hz," pad=",pad," first=",first," second=",second," free=",free," stun_ms=",roundi(1000.*(free-second)/hz))

func run():
	seed(31337)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.fx.set_physics_process(false)
	g.fx.action_fx.set_physics_process(false)
	g.fx.afterimages.set_physics_process(false)
	g.kind=0
	g.start(false,false,true)
	p=g.player
	t=g.fighters[1]
	lab=g.combo_practice
	for rate in [30,60,120]:
		hz=rate
		Engine.physics_ticks_per_second=hz
		await process_frame
		await physics_frame
		for controller in [false,true]:
			pad=controller
			zip(false)
			zip(true)
			escape()
			await physics_frame
			# Attack as early as Q release and again mid-flight. Repeating
			# attack after F must not convert the pair to two normal punches.
			var delays:=[0,50,100,150,200,250,300] if hz==60 else [0,200]
			for delay in delays:
				zip(false,delay)
				zip(false,delay,true)
				await physics_frame
	Engine.physics_ticks_per_second=60
	print("COMBO ESCAPE CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
