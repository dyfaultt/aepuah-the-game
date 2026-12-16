extends SceneTree
## A real airborne chain from Chapman Grand along the center of the avenue.
## Placement happens once on the roof, then only aim, jump, stick and Q change.
## --rapid releases early, --corner stays on one line, --trace logs movement.
## --finish turns down the side street and lands, --capture runs in
## real time for the Godot movie writer at 30 fps.
var g
var p
var errors:=[]
var checks:=0
var trace:=false
var recording:=false
const CORNERS:=[Vector3(98,8.7,38.6),Vector3(79,8.2,42),Vector3(62,7.6,21.4),Vector3(36.6,9.3,38.6),Vector3(15.4,12.5,15.4),Vector3(-1.4,12.5,14.5),Vector3(-31,8.2,42),Vector3(-52.5,7.1,38.6),Vector3(-64,8.2,18),Vector3(-94,8.2,42),Vector3(-115,8.6,21)]

func _initialize():call_deferred("run")

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		errors.append(message)
		push_error(message)

func press(down:bool):
	var e:=InputEventKey.new()
	e.physical_keycode=KEY_Q
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true

func run():
	trace="--trace" in OS.get_cmdline_user_args()
	recording="--capture" in OS.get_cmdline_user_args()
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	for rival in g.fighters:
		if rival!=p:rival.spawn_delay=100.
	await physics_frame
	var grand:Transform3D=g.campus.neighborhood.chosen[4]
	p.position=grand*Vector3(0,13.12,3.65)
	p.rotation.y=PI
	g.yaw=PI
	g.pitch=-.08
	p.want_run=true
	p.facing=grand.basis.z
	g.survey_step(3)
	for j in 18:
		if recording:await physics_frame
		g.survey_step(1)
		if recording:g.update_hud()
	p.walk=p.facing
	for j in 12:
		if recording:await physics_frame
		g.survey_step(1)
		if recording:g.update_hud()
	check(p.is_on_floor() and p.position.y>13.,"started on Grand")
	p.jump()
	var anchors:Array[Vector3]=[]
	var next:=38
	var descending:=false
	var min_y:=50.
	var max_speed:=0.
	var total:=0.
	var last:Vector3=p.position
	var shots:=0
	var passed:=0
	var obstructed:=0
	var crest:float=p.position.y
	var trough:=crest
	var low_speed:=0.
	var high:bool="--rapid" not in OS.get_cmdline_user_args()
	var corner:bool="--corner" in OS.get_cmdline_user_args()
	var finish:bool="--finish" in OS.get_cmdline_user_args()
	var fastest_turn:=0.
	var peak_turn:=0.
	for frame in 1200:
		if recording:await physics_frame
		var center:float=(30.-p.position.z)*.58-p.velocity.z*.65
		p.walk=Vector3(-1.,0.,clampf(center*.66,-2.5,2.5)).normalized()
		var index:=shots
		while index<CORNERS.size()-1 and CORNERS[index].x>p.position.x-8.:index+=1
		var aim:Vector3=CORNERS[index]-p.position
		var toward:=atan2(-aim.x,-aim.z)
		var tilt:=atan2(aim.y-1.22,p.flat(aim).length())+.125
		if high:
			toward=clampf(toward,PI*.5-.64,PI*.5+.64)
			if index==4:toward-=.17
			tilt=clampf(tilt,-.19,.36)
		g.yaw=lerpf(PI,2.23,smoothstep(0.,38.,frame)) if frame<42 else lerp_angle(g.yaw,toward,.093 if high else .24)
		g.pitch=.04 if frame<65 else lerpf(g.pitch,tilt,.086 if high else .24)
		if corner and frame>85:
			g.yaw=lerpf(2.23,PI,smoothstep(85.,154.,frame))
			g.pitch=.16
			p.walk=Vector3.LEFT.lerp(Vector3.BACK,smoothstep(96.,147.,frame)).normalized()
		if finish and shots==9 and p.swing>0.:
			g.yaw=lerpf(g.yaw,-.15,smoothstep(698.,765.,frame))
			g.pitch=lerpf(g.pitch,-.045,smoothstep(702.,754.,frame))
			p.walk=p.walk.lerp(Vector3.FORWARD,smoothstep(698.,751.,frame))
		p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
		var target:Vector3=g.web_target
		if frame>=next and p.swing<=0. and target.is_finite() and target not in anchors:
			press(true)
			if p.swing>0.:
				print("FIRE #",shots+1," f",frame," at ",p.position," grip ",p.anchor," v ",p.velocity)
				anchors.append(p.anchor)
				descending=false
				crest=p.position.y
				trough=crest
				low_speed=p.velocity.length()
			else:press(false)
		g.survey_step(1)
		if recording:g.update_hud()
		crest=maxf(crest,p.position.y)
		if p.position.y<trough:
			trough=p.position.y
			low_speed=p.velocity.length()
		if trace and frame%10==0:print(frame," p ",p.position," v ",p.velocity," target ",g.web_target," load ",snappedf(p.web.tension,.01))
		total+=last.distance_to(p.position)
		last=p.position
		min_y=minf(min_y,p.position.y)
		max_speed=maxf(max_speed,p.velocity.length())
		if p.is_on_floor() or p.position.x< -183.:
			print("ENDED at ",p.position," frame ",frame)
			break
		if p.swing>0. and p.web.caught:
			if not g.web_aim._clear(g,p.model.hand_global(),p.anchor):
				if trace and obstructed==0:print("BLOCKED ",frame," at ",p.model.hand_global()," hit ",g.ray(p.model.hand_global(),p.anchor))
				obstructed+=1
			descending=descending or p.velocity.y<1.
			var gap:Vector3=p.flat(p.anchor-p.position)
			var reach:float=gap.dot(p.flat(p.velocity))/maxf(1.,p.flat(p.velocity).length())
			var rise:bool=p.velocity.y>5. or (p.velocity.y>2.5 and p.position.x<p.anchor.x-3.)
			if corner:
				fastest_turn=maxf(fastest_turn,p.velocity.z)
				peak_turn=maxf(peak_turn,p.position.y if frame>120 else 0.)
				if frame>=220:break
				continue
			if high:rise=p.velocity.y>10.5 or (p.velocity.y>4. and (p.position.x<p.anchor.x-4. or absf(p.velocity.z)>8.))
			var release_now:bool=(descending and rise and reach<.5) or p.swing>1.9
			if finish and shots==9:release_now=p.velocity.z< -16. and p.velocity.x>5. or p.swing>2.4
			if release_now:
				var before:Vector3=p.velocity
				if reach<.5:passed+=1
				press(false)
				shots+=1
				print("EXIT #",shots," f",frame," at ",p.position," v ",p.velocity," gap ",reach," crest ",crest," trough ",trough," low speed ",low_speed)
				crest=p.position.y
				trough=crest
				check(p.velocity.is_equal_approx(before),"release velocity "+str(shots))
				next=frame+(8 if high else 5)
				if shots>=10:break
	if finish and shots==10:
		for j in 84:
			if recording:await physics_frame
			g.yaw=lerp_angle(g.yaw,-.2,.055)
			g.pitch=lerpf(g.pitch,-.18,.06)
			p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
			p.walk=p.facing if j<55 else Vector3.ZERO
			g.survey_step(1)
			if recording:g.update_hud()
			if trace and j%8==0:print("COAST ",j," ",p.position," ",p.velocity)
		check(p.is_on_floor(),"landed after the turn")
	print("CHAIN ",shots," distinct ",anchors.size()," passed ",passed," travel ",total," min_y ",min_y," max_speed ",max_speed," obstructed ",obstructed)
	if corner:
		print("CORNER ",p.position," peak ",peak_turn," speed ",fastest_turn)
		check(fastest_turn>13.,"turns down the side street")
		check(peak_turn>5.,"turn carries upward")
		press(false)
	else:
		check(shots>=10,"ten consecutive shots")
		check(passed>=8,"crossed the nadir at least eight times")
	check(obstructed==0,"unobstructed line from hand on every frame")
	check(max_speed<28.1,"speed bounded")
	check(min_y>.05,"never touched down")
	print("PENDULUM CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
