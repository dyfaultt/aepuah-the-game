extends SceneTree
## Director's continuity test. After setup only camera, stick and ability
## inputs change. --capture records the same path, --trace prints the HUD data.
var g
var p
var rival
var errors:=[]
var checks:=0
var capture:=false
var trace:=false

func _initialize():call_deferred("run")

func check(ok:bool,text:String):
	checks+=1
	if not ok:
		errors.append(text)
		push_error(text)

func key(code,pressed:=true):
	var e:=InputEventKey.new()
	e.physical_keycode=code
	e.pressed=pressed
	g.survey=false
	g._input(e)
	g.survey=true

func tap(code):
	key(code)
	key(code,false)

func run():
	capture="--capture" in OS.get_cmdline_user_args()
	trace="--trace" in OS.get_cmdline_user_args()
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	rival=g.actor_pool[1]
	for opponent in g.fighters:
		if opponent!=p and opponent!=rival:opponent.spawn_delay=100.
	await physics_frame
	var grand:Transform3D=g.campus.neighborhood.chosen[4]
	# Follow the facade on the current block. Start the partner far enough
	# along the avenue to keep him in front through the four-frame Q tap.
	var street:float=g.campus.neighborhood.SETBACK
	var yaw:=atan2(-grand.basis.z.x,-grand.basis.z.z)
	p.position=grand*Vector3(0.,13.12,3.65)
	p.rotation.y=yaw
	p.facing=grand.basis.z
	rival.position=grand*Vector3(-53.,.09,street)
	rival.facing=grand.basis.x
	rival.rotation.y=yaw+PI*.5
	rival.invul=0.
	g.yaw=yaw
	g.pitch=-.19
	g.survey_step(15)
	var start:Vector3=p.position
	var low:=INF
	var top:=0.
	var exited:=-1
	var tapped:=-1
	var queued:=-1
	var launched:=-1
	var punched:=false
	var pursuit:=false
	var slammed:=false
	var max_height:=0.
	var saw_tension:=false
	var air_chain:=false
	var delta_fov:=0.
	var last_lens:float=g.cam.fov
	var original:Vector3=rival.position
	check(p.is_on_floor() and start.y>12.,"start on Chapman Grand")
	for tick in range(-54,370):
		if capture:await physics_frame
		if tick<0:
			p.want_run=tick>=-12
			p.walk=p.facing if p.want_run else Vector3.ZERO
			g.pitch=lerpf(-.19,-.08,smoothstep(-54.,-12.,tick))
		elif exited<0:
			if tick==0:tap(KEY_SPACE)
			var center:float=(street-grand.basis.z.dot(p.position-grand.origin))*.58-grand.basis.z.dot(p.velocity)*.65
			p.walk=grand.basis*Vector3(-1.,0.,clampf(center*.66,-2.5,2.5)).normalized()
			g.yaw=yaw+lerpf(0.,2.23-PI,smoothstep(0.,38.,tick))-.73*smoothstep(45.,113.,tick)
			g.pitch=.04-.24*smoothstep(40.,81.,tick)+.17*smoothstep(85.,117.,tick)
			if tick==38:
				key(KEY_Q)
				check(p.swing>0. and not p.duel.active,"fire at the far side of the avenue")
				print("MARK first web ",tick," ",p.position," → ",p.anchor)
			if p.swing>0. and p.web.caught:
				saw_tension=saw_tension or p.web.tension>.4
				low=minf(low,p.position.y)
				top=maxf(top,p.velocity.length())
				if tick>93 and p.velocity.y>8.:
					exited=tick
					var before:Vector3=p.velocity
					key(KEY_Q,false)
					print("MARK release ",tick," ",p.position," v=",before)
					check(p.velocity.is_equal_approx(before) and p.web_chain,"leave on the rising tangent")
			if tick>170:
				check(false,"no release")
				break
		elif tapped<0:
			p.walk=Vector3.ZERO
			p.want_run=false
			var target:Vector3=p.duel.point(rival)-g.cam.position
			var turn:=wrapf(atan2(-target.x,-target.z)-g.cam.rotation.y,-PI,PI)
			var pitch:float=atan2(target.y,p.flat(target).length())-g.cam.rotation.x
			g.yaw+=clampf(turn*.29,-.055,.055)
			g.pitch+=clampf(pitch*.32,-.047,.047)
			if tick-exited>=10 and g.grapple_mark==rival:
				air_chain=not p.is_on_floor() and p.position.y>1.
				tapped=tick
				key(KEY_Q)
			if tick-exited>45:
				check(false,"rival lock")
				break
		elif launched<0:
			if tick-tapped==4:
				key(KEY_Q,false)
				print("MARK grapple ",tick," ",p.position," → ",rival.position)
				check(p.duel.active and air_chain,"tap rival in midair")
			if p.duel.active and p.position.distance_to(rival.position)<6. and queued<0:
				queued=tick
				tap(KEY_F)
				check(p.duel.queued_leg>0.,"explicit buffered uppercut")
			if p.duel.uppercut>0. and not punched:
				punched=true
				var gap:float=p.position.distance_to(rival.position)
				print("MARK uppercut ",tick," distance ",gap)
				check(gap>.85 and gap<1.7 and rival.position.distance_to(original)<.14,"arrival at melee range without pulling opponent")
			if p.duel.pursuit>0.:
				launched=tick
				check(rival.hp==70. and rival.velocity.y>10.,"uppercut launches once")
			g.pitch=lerpf(g.pitch,-.02,.13)
			if tick-tapped>110:
				check(false,"grapple → uppercut")
				break
		else:
			var age:=tick-launched
			if age==3:tap(KEY_SPACE)
			if age==47:tap(KEY_F)
			g.pitch=-.02+.32*smoothstep(0.,20.,age)-.47*smoothstep(30.,65.,age)+.14*smoothstep(80.,119.,age)
			pursuit=pursuit or p.position.y>2.1
			slammed=slammed or p.landing
			max_height=maxf(max_height,rival.position.y)
			if age>133:break
		p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
		g.survey_step(1)
		g.update_hud()
		delta_fov=maxf(delta_fov,absf(g.cam.fov-last_lens))
		last_lens=g.cam.fov
		if trace and tick%5==0:
			print(tick," ",p.model.prior," ",p.position," v ",p.velocity," m ",g.grapple_mark==rival," hp ",rival.hp," t ",p.web.tension," view ",g.cam.fov)
	check(saw_tension and low<5. and top>20.,"deepening arc")
	check(pursuit and slammed and p.is_on_floor(),"jump pursuit into stomp")
	check(max_height>3. and rival.hp<70. and rival.hp>=53.,"one reduced follow-up impact")
	check(delta_fov<2.1,"smooth lens change")
	print("ROUTE ",start," trough ",low," fastest ",top," peak ",max_height," damage ",100.-rival.hp," max lens change ",delta_fov)
	print("ROUTE CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
