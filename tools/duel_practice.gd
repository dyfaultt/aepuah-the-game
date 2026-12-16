extends SceneTree
## Entirely in the running campus scene. Defaults to a short regression.
## -- --long repeats 120 ten-second rooftop runs at 60 Hz.
## -- --hold keeps one strand for 20 simulated minutes, toggling V.
## -- --layouts repeats the combo on seven additional map rolls.
## Also check the engine log for physics errors, including near-zero speeds.
var g
var p
var t
var practice
var checks:=0
var errors:Array[String]=[]
var pad:=false

func _initialize():call_deferred("run")
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		errors.append(msg)
		push_error(msg)

func press(code:int,down:=true,gamepad:=false):
	var e
	if gamepad:
		e=InputEventJoypadButton.new()
		e.button_index=code
	else:
		e=InputEventKey.new()
		e.physical_keycode=code
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true

func action(key:int,controller:int,down:=true):
	press(controller if pad else key,down,pad)

func step(count:=1):
	g.survey_step(count)

func reset():
	action(KEY_P,JOY_BUTTON_X)
	step(12)
	check(p.position.distance_to(practice.roof*practice.SPAWN)<.15 and p.is_on_floor(),"reset at roof")
	check(p.hp==100. and t.hp==100. and t.alive and not p.landing and p.swing==0. and not p.duel.active,"reset state")
	check(g.web_buttons==0 and not g.tap_target and not p.duel.queued_leg and p.cds==[0.,0.],"reset input and cooldowns")
	check(g.fighters.size()==2 and g.fighters[1]==t and g.player==p,"actors reused")

func aim():
	for i in 3:
		var d:Vector3=p.duel.point(t)-g.cam.position
		g.yaw+=wrapf(atan2(-d.x,-d.z)-g.cam.rotation.y,-PI,PI)
		g.pitch=g.look_pitch(g.pitch+atan2(d.y,p.flat(d).length())-g.cam.rotation.x)
		p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
		g.camera_step(0.)

func approach():
	# Run off the roof, drop toward the road, then pitch down and tap Q/LB.
	p.want_run=true
	p.walk=practice.roof.basis.z
	step(64)
	aim()
	for i in 50:
		if g.grapple_mark==t:break
		step()
		aim()
	p.want_run=false
	p.walk=Vector3.ZERO
	if g.grapple_mark!=t:
		print("NO TARGET p=",practice.roof.affine_inverse()*p.position," t=",practice.roof.affine_inverse()*t.position," facing ",p.facing," cam ",g.cam.position)
		check(false,"acquire partner from real roof approach")
		return false
	action(KEY_Q,JOY_BUTTON_LEFT_SHOULDER)
	step(3)
	action(KEY_Q,JOY_BUTTON_LEFT_SHOULDER,false)
	check(p.duel.active and p.duel.target==t,"tap on partner")
	return p.duel.active

func combo():
	if not approach():return
	for i in 85:
		if p.position.distance_to(t.position)<5. or not p.duel.active:break
		step()
	action(KEY_F,JOY_BUTTON_RIGHT_SHOULDER)
	action(KEY_F,JOY_BUTTON_RIGHT_SHOULDER,false)
	check(p.duel.queued_leg>0.,"input buffered")
	for i in 50:
		if t.duel.launched>0.:break
		step()
	check(t.hp==70. and t.duel.launched>0. and p.duel.pursuit>0.,"practice launch")
	action(KEY_SPACE,JOY_BUTTON_A)
	step(47)
	check(p.position.y>2. and t.position.y>3.,"pursuit into air")
	action(KEY_F,JOY_BUTTON_RIGHT_SHOULDER)
	action(KEY_F,JOY_BUTTON_RIGHT_SHOULDER,false)
	step(4)
	check(p.landing and p.duel.pursuit<=0.,"bonus stomp")
	step(49)
	check(t.hp==53.5 and p.is_on_floor() and t.is_on_floor(),"training slam connects once")
	print("PRACTICE COMBO pad=",pad," eye=",g.first_person," hp=",t.hp," casts=",p.stats.casts)

func launch():
	action(KEY_SPACE,JOY_BUTTON_A)
	p.walk=p.facing
	step(22)
	action(KEY_Q,JOY_BUTTON_LEFT_SHOULDER)
	for i in 36:
		g.yaw+=.022
		g.pitch=.02
		step()
		if p.web.caught and p.swing>0.:break
	p.walk=Vector3.ZERO
	return p.swing>0. and p.web.caught

func nodes()->int:
	return p.get_child_count()+t.get_child_count()+g.stage.get_child_count()

func sustained():
	reset()
	check(launch(),"uninterrupted web launch")
	var from:float=g.elapsed
	var start_nodes:=nodes()
	var start_props:int=g.fx.props.get_child_count()
	var source:Vector3=p.anchor
	for minute in 20:
		for i in 6:
			if i==0:press(KEY_V)
			g.yaw+=.28
			step(600)
			check(p.swing>0. and p.web.caught and p.anchor==source,"fixed anchor minute "+str(minute))
			check(g.mode=="game" and g.time==g.LENGTH[0] and g.radius==1000. and g.phase==0 and not g.challenge,"training-only flow")
			check(p.stats.taken==0. and p.hp==100. and p.alive and t.hp==100. and t.active(),"no storm damage")
			check(p.position.is_finite() and p.velocity.is_finite() and p.velocity.length()<40.,"finite motion")
			check(g.fighters.size()==2 and nodes()==start_nodes and g.fx.props.get_child_count()==start_props,"no actor or FX growth")
		if minute%4==3:
			print("PRACTICE CONTINUOUS mins=",minute+1," swing=",p.swing," actors=",g.fighters.size()," props=",g.fx.props.get_child_count())
			await physics_frame
	check(absf(g.elapsed-from-1200.)<.001 and p.stats.casts==1,"one uninterrupted twenty-minute hold")
	action(KEY_Q,JOY_BUTTON_LEFT_SHOULDER,false)
	check(p.swing==0. and not p.web_committed(),"manual release after twenty minutes")

func layouts():
	for i in 7:
		press(KEY_ESCAPE)
		press(KEY_M)
		pad=i%2==0
		action(KEY_P,JOY_BUTTON_X)
		practice=g.swing_practice
		p=g.player
		t=g.fighters[1]
		step(12)
		if pad:press(KEY_V)
		print("PRACTICE MAP ",g.campus.layout_id," from ",p.position," toward ",t.position)
		combo()

func soak():
	var start:float=g.elapsed
	var count:=72000 if "--long" in OS.get_cmdline_user_args() else 1800
	var start_nodes:=nodes()
	var extra:int=g.fx.props.get_child_count()
	var wins:=0
	var next:=0
	while next<count:
		pad=(next/600)%2==1
		if next%1800==0:press(KEY_V)
		var frame:int=g.frame_index
		reset()
		if launch():
			wins+=1
			step(155)
		action(KEY_Q,JOY_BUTTON_LEFT_SHOULDER,false)
		step(72)
		if next%1200==0:t.fined(130.)
		step(maxi(0,600-(g.frame_index-frame)))
		next+=600
		g.update_hud()
		check(t.alive and p.hp==100. and p.stats.taken==0. and p.alive,"healthy at "+str(next))
		check(g.time==g.LENGTH[0] and g.phase==0 and g.radius==1000. and g.outside==0. and g.mode=="game","no storm or timer "+str(next))
		check(g.pickups.is_empty() and g.eliminations.is_empty() and not g.challenge and t.stats.casts==0,"no loot or hazards "+str(next))
		check(g.hud.data.get("practice",false) and g.hud.data.event=="CHAPMAN GRAND","practice HUD")
		check(g.fighters.size()==2 and p==g.fighters[0] and t==g.fighters[1] and nodes()==start_nodes,"bounded actors "+str(next))
		if next%12000==0:
			print("PRACTICE TICKS ",next," elapsed ",g.elapsed-start," actors ",g.fighters.size()," nodes ",nodes()," props ",g.fx.props.get_child_count())
			await physics_frame
	check(wins>0,"at least one real swing")
	check(absf(g.elapsed-start-count/60.)<.01,"elapsed simulation time")
	print("PRACTICE SOAK ticks=",count," swings=",wins," nodes ",start_nodes," -> ",nodes()," fx ",extra," -> ",g.fx.props.get_child_count()," map ",g.campus.layout_id)

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	await physics_frame
	press(KEY_P)
	practice=g.swing_practice
	p=g.player
	t=g.fighters[1]
	step(12)
	check(practice!=null and g.mode=="game" and g.fighters.size()==2,"P from roster")
	combo()
	pad=true
	reset()
	press(KEY_V)
	check(g.first_person and not p.model.visible,"first person")
	combo()
	reset()
	if approach():
		step(11)
		reset()
		check(g.grapple_mark==null and not p.duel.active,"interrupt active zip")
	if g.first_person:press(KEY_V)
	reset()
	check(launch(),"real swing")
	reset()
	check(not p.web_chain and p.webs==1 and not p.web_coast,"interrupt swing")
	if "--hold" in OS.get_cmdline_user_args():await sustained()
	elif "--layouts" in OS.get_cmdline_user_args():layouts()
	else:await soak()
	press(KEY_ESCAPE)
	press(KEY_M)
	check(g.mode=="menu" and not g.swing_practice and not g.first_person,"exit after practice")
	action(KEY_P,JOY_BUTTON_X)
	step(14)
	check(g.mode=="game" and g.swing_practice and g.fighters.size()==2,"X from roster")
	press(KEY_ESCAPE)
	press(KEY_M)
	g.start()
	g.finish_intro()
	var original_time:float=g.time
	step(30)
	check(g.swing_practice==null and not g.first_person and not g.exploring,"no practice flags")
	check(g.fighters.size()==24 and g.pickups.size()>0 and g.radius<300. and g.time<original_time,"full match active")
	check(g.player.webs==1 and not g.player.duel.active and not g.player.web_chain and g.player.stats.casts==0,"no carried abilities")
	print("DUEL PRACTICE CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
