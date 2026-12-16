extends SceneTree
## Real physics body on a repeatable ledge at the quad, plus real input events.
var g
var p
var errors:=[]
var checks:=0
var base:Vector3
var shelf:StaticBody3D
var lid:StaticBody3D

func expect(ok,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func _initialize():call_deferred("run")
func block(size:Vector3)->StaticBody3D:
	var b:=StaticBody3D.new()
	var shape:=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=size
	b.add_child(shape)
	g.add_child(b)
	return b

func ledge(height:float,ceiling:=false):
	shelf.global_position=base+Vector3(0.,height-2.,-2.)
	lid.global_position=base+Vector3(0.,height+(1.65 if ceiling else 19.),0.)

	shelf.force_update_transform()
	lid.force_update_transform()

func place(height:=2.40,gap:=.40):
	ledge(height)
	p.mantle.reset()
	p.global_position=base+Vector3(0.,.056,gap)
	p.velocity=Vector3.ZERO
	p.walk=Vector3.ZERO
	p.facing=Vector3.FORWARD
	p.rotation.y=0.
	p.stamina=100.
	g.survey_step(8)

func press(k,down:=true,repeat:=false):
	var e:=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=down
	e.echo=repeat
	g.survey=false
	g._input(e)
	g.survey=true

func test_keys():
	place(2.,8.)
	press(KEY_C)
	expect(p.dodge<=0.,"C retired")
	press(KEY_SHIFT)
	press(KEY_SHIFT,true,true)
	press(KEY_SHIFT)
	expect(p.dodge<=0.,"one held key and echo")
	press(KEY_SHIFT,false)
	g.last_shift-=301
	press(KEY_SHIFT)
	expect(p.dodge<=0.,"expired second tap")
	press(KEY_SHIFT,false)
	g.set_mode("pause")
	g.set_mode("game")
	press(KEY_SHIFT)
	expect(p.dodge<=0.,"no carry across menus")
	press(KEY_SHIFT,false)
	var a:Vector3=p.position
	press(KEY_SHIFT)
	press(KEY_SHIFT,false)
	expect(p.dodge>0. and not p.air_dash and p.stamina==78.,"double tap ground")
	g.survey_step(3)
	expect(a.distance_to(p.position)>.86,"launch speed")
	g.survey_step(35)
	var travel:=a.distance_to(p.position)
	expect(travel>4.1 and travel<5.5,"controlled exit "+str(travel))
	place(2.,8.)
	g.yaw=PI*.5
	p.jump()
	g.survey_step(7)
	press(KEY_SHIFT)
	press(KEY_SHIFT,false)
	press(KEY_SHIFT)
	press(KEY_SHIFT,false)
	expect(p.dodge>0. and p.air_dash and p.dodge_dir.x<-.99,"midair uses current yaw")
	p.jump()
	g.survey_step(18)
	expect(not p.spent_jump and p.velocity.y<0.,"jump during dash stays blocked after recovery")
	p.stamina=0.
	p.jump()
	g.survey_step(1)
	expect(p.velocity.y>10.9 and p.spent_jump and p.spent_dash,"free jump after air dash with empty stamina")
	p.stamina=100.
	p.request_dash(Vector3.RIGHT)
	expect(p.dodge<=0. and p.spent_dash,"double jump cannot refill the air dash")
	g.survey_step(74)
	expect(p.is_on_floor() and not p.spent_jump and not p.spent_dash,"landing restores both charges")
	g.yaw=0.
	p.stamina=5.
	p.request_dash(Vector3.RIGHT)
	expect(p.dodge<=0. and p.dash_buffer<=0.,"no deferred stamina bypass")
	place()
	p.casting=.065
	p.request_dash(Vector3.BACK)
	expect(p.dodge<=0. and p.dash_buffer>0.,"buffer through last frames")
	g.survey_step(7)
	expect(p.dodge>0. and p.dodge_dir==Vector3.BACK,"launch on recovery")
	g.survey_step(35)

func test_double_jump(k:int):
	place(2.,8.)
	p.walk=Vector3.FORWARD
	g.survey_step(8)
	press(KEY_SPACE)
	expect(p.stamina==91.,"ordinary jump cost hero "+str(k))
	p.mantle.held=true
	g.survey_step(15)
	press(KEY_SPACE,true,true)
	g.survey_step(10)
	press(KEY_SPACE,false)
	p.mantle.held=false
	expect(not p.is_on_floor() and p.velocity.y<0.,"hold and key echo cannot jump again hero "+str(k))
	var height:float=p.position.y
	var travel:Vector3=p.flat(p.velocity)
	press(KEY_SPACE)
	press(KEY_SPACE,false)
	g.survey_step(1)
	if k!=0:
		expect(p.velocity.y<0. and p.position.y<height,"single jump only hero "+str(k))
		return
	expect(is_equal_approx(p.velocity.y,11.4-23./60.) and p.position.y>height,"second press reverses the fall")
	expect(travel.length()>5. and p.flat(p.velocity).is_equal_approx(travel),"retain horizontal speed")
	expect(p.spent_jump and p.gainer_time>0. and not p.spent_dash,"flip starts with the air dash still available")
	g.survey_step(29)
	expect(absf(p.position.y-height-2.73)<.02 and absf(p.velocity.y)<.2,"second jump adds 2.73 m at the apex")
	p.jump()
	g.survey_step(1)
	expect(p.velocity.y<0.,"no third jump")
	p.request_dash(Vector3.RIGHT)
	expect(p.air_dash,"air dash after double jump")
	g.survey_step(60)

	# A shelf above single-jump reach exercises the mantle's own landing path.
	place(5.1)
	p.jump()
	g.survey_step(21)
	p.jump()
	g.survey_step(28)
	p.jump()
	g.survey_step(1)
	expect(p.spent_jump and p.mantle.active,"a spent jump can still catch the lip")
	g.survey_step(36)
	expect(p.is_on_floor() and p.position.y>base.y+5.05 and not p.spent_jump,"mantle landing restores the jump")

func test_airborne_starts():
	# Walk off the shelf without jumping. A rejected press must not fire later.
	place()
	p.global_position=base+Vector3(0.,2.056,-.5)
	g.survey_step(8)
	expect(p.is_on_floor() and p.position.y>base.y+1.9,"standing on the shelf")
	p.walk=Vector3.BACK
	g.survey_step(16)
	expect(not p.is_on_floor() and p.velocity.y<0.,"falling off the shelf")
	p.stun=.06
	p.jump()
	g.survey_step(6)
	expect(not p.spent_jump and p.velocity.y<0.,"stun blocks the jump without spending it")
	var button:=InputEventJoypadButton.new()
	button.button_index=JOY_BUTTON_A
	g.survey=false
	for down in [true,false]:
		button.pressed=down
		g._input(button)
	g.survey=true
	g.survey_step(1)
	expect(p.spent_jump and p.velocity.y>10.9,"controller A recovers a ledge drop")
	g.survey_step(74)

	place(2.,8.)
	p.anchor=p.position+Vector3(0.,8.,-10.)
	p.web.fire(p)
	g.survey_step(16)
	p.jump()
	g.survey_step(1)
	expect(p.swing>0. and p.web.caught and not p.spent_jump,"no jump while tethered")
	p.release_web()
	p.jump()
	g.survey_step(1)
	expect(p.spent_jump and p.velocity.y>10.9,"jump on web release")
	p._reset_state()
	expect(not p.spent_jump and p.gainer_time<=0.,"retry clears the spent jump and flip")
	place(2.,8.)
	p.gear.equip("sky")
	p.gear.use_active()
	g.survey_step(20)
	p.jump()
	g.survey_step(1)
	expect(p.gear.flight.on and not p.spent_jump,"no jump during cape flight")
	p.gear.flight.reset()

func test_climb(k:int):
	var label:=" hero "+str(k)
	place()
	p.jump()
	p.walk=Vector3.FORWARD
	p.mantle.held=true
	g.survey_step(22)
	expect(p.mantle.active and p.model.prior=="mantle","climbing"+label)
	p.strike()
	p.evade(Vector3.LEFT)
	p.defend(true)
	expect(p.hitting<=0. and p.dodge<=0. and not p.guard,"hands busy"+label)
	g.survey_step(38)
	expect(p.is_on_floor() and absf(p.position.y-base.y-2.4)<.05 and p.position.z<base.z,"on top "+str(p.position-base)+label)
	expect(not p.mantle.active and not p.spent_dash,"recovered"+label)
	place()
	p.jump()
	g.survey_step(20)
	expect(not p.mantle.active,"no involuntary catch"+label)
	p.jump()
	g.survey_step(3)
	expect(p.mantle.active and not p.spent_jump,"tap prioritizes mantle over air jump"+label)
	p.stun=.18
	g.survey_step(2)
	expect(not p.mantle.active and p.position.z>base.z,"interrupted"+label)
	g.survey_step(48)
	place(3.46)
	p.jump()
	p.mantle.held=true
	g.survey_step(34)
	expect(not p.mantle.active and p.position.y<base.y+1.55,"no wall climb"+label)
	place()
	ledge(2.4,true)
	p.jump()
	p.mantle.held=true
	g.survey_step(24)
	expect(not p.mantle.active,"blocked ceiling"+label)
	if k==0:
		p.jump()
		for i in 5:
			g.survey_step(1)
			if p.is_on_ceiling():break
		expect(p.is_on_ceiling() and p.spent_jump and p.velocity.y<=0.,"low ceiling stops the boost without refilling it")
	place()
	p.jump()
	g.survey_step(19)
	p.walk=Vector3.BACK
	p.mantle.held=true
	g.survey_step(3)
	expect(not p.mantle.active,"steering away"+label)

func run():
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	shelf=block(Vector3(6.,4.,4.))
	lid=block(Vector3(6.,.19,4.))
	for k in 4:
		base=Vector3.UP*250.
		ledge(2.)
		g.kind=k
		g.start()
		g.stage_survey()
		p=g.player
		for a in g.fighters:
			if a!=p:a.spawn_delay=90.
		base=g.campus.global_position+Vector3(0.,0.,30.)
		if k==0:test_keys()
		test_double_jump(k)
		test_climb(k)
		if k==0:test_airborne_starts()
	print("TRAVERSAL CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if errors.is_empty() else 1)
