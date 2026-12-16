extends SceneTree
## --trace logs motion and tension, --capture saves snapshots, --grand
## surveys reachable roofs and poles on the street facing Chapman Grand.
var g
var p
var offset:Vector3
var checks:=0
var errors:=[]
var trace:=false

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	errors.append(label)
	push_error(label)

func _initialize():call_deferred('run')

func press(down:=true):
	var e:=InputEventKey.new()
	e.physical_keycode=KEY_Q
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true

func setup_spot(at:Vector3,yaw:float,pitch:float):
	g.end_web_hold()
	p._reset_state()
	p.position=at
	p.rotation.y=yaw
	p.facing=-p.basis.z
	g.yaw=yaw
	g.pitch=pitch
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.dylan_view.reset()
	g.web_aim.reset()
	g.survey_step(5)
	g.camera_step(0.)
	g.update_hud()

func shot(label:String,at:Vector3,yaw:float,pitch:float,entry:=Vector3.ZERO,n:=180,release:=-1):
	setup_spot(at,yaw,pitch)
	p.velocity=entry
	if label in ["sprint","hop"]:
		p.walk=p.facing
		p.want_run=true
		g.survey_step(11)
		check(p.velocity.length()>8.,"running approach "+label)
		if label=="hop":p.jump()
		p.walk=Vector3.ZERO
	g.camera_step(0.)
	press()
	var origin:Vector3=p.position
	var goal:Vector3=p.anchor
	var line:Vector3=p.flat(goal-origin).normalized()
	var side:=line.cross(Vector3.UP)
	check(p.swing>0. and goal.is_finite(),"valid aim "+label)
	if trace:
		print(label," from ",origin-offset," to ",goal-offset," launch=",p.velocity," height=",goal.y," span=",p.flat(goal-origin).length())
		print("frame   forward   side   feetY   speed   vForward  vY   length  radius  tension  clearance")
	var pass_speed:=0.
	var peak_y:=-INF
	var dive:=0.
	var climb:=0.
	var loaded:=0.
	var side_gap:=0.
	var speed:=0.
	var max_error:=0.
	for i in range(1,n+1):
		g.survey_step(1)
		if trace and (i%6==0 or i in [3,7,8,9,10,11,17,36,51,79,103]):
			var d:Vector3=p.position-origin
			print("%4d %7.2f %7.2f %7.2f %7.2f %7.2f %7.2f %7.2f %7.2f %7.2f %7.2f"%[i,d.dot(line),d.dot(side),p.position.y,p.velocity.length(),p.velocity.dot(line),p.velocity.y,p.rope_length,(p.position+p.web.CHEST-goal).length(),p.web.tension,p.web.clearance])
		if p.web.caught and p.swing>0.:
			speed=maxf(speed,p.velocity.length())
			dive=minf(dive,p.velocity.y)
			loaded=maxf(loaded,p.web.tension)
			if dive< -1.:
				climb=maxf(climb,p.velocity.y)
				peak_y=maxf(peak_y,p.position.y)
			side_gap=maxf(side_gap,absf(side.dot(p.position-origin)))
			pass_speed=maxf(pass_speed,p.velocity.dot(line))
			max_error=maxf(max_error,p.anchor.distance_to(p.position+p.web.CHEST)-p.rope_length)
		if "--capture" in OS.get_cmdline_user_args() and i in [6,12,24,48,60,72,84,96,104,112,121,139]:
			await g.snap("pendulum-"+label+str(i))
		if i==release:press(false)
	press(false)
	print(label," peak speed ",speed," dive ",dive," rise ",climb," crest ",peak_y," lateral ",side_gap," load ",loaded," max stretch ",max_error)
	check(loaded>.5 and max_error<.09,"loaded line remains bounded "+label)
	check(speed<28.1 and pass_speed>6.,"useful speed "+label)
	check(dive< -1. and climb>2.,"dive and rise "+label)
	if label=="wall":check(side_gap>3.,"bank across wall")
	if label=="roof":check(peak_y>7. and speed>20.,"use incoming drop speed")

func run():
	trace="--trace" in OS.get_cmdline_user_args()
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	offset=g.campus.position
	for fighter in g.fighters:
		if fighter!=p:fighter.spawn_delay=100.
	await physics_frame
	print("LAYOUT ",g.campus.layout_id," offset ",offset," grand ",g.campus.neighborhood.chosen[4]," avenues ",g.campus.neighborhood.avenues)
	if "--grand" in OS.get_cmdline_user_args():
		var grand:Transform3D=g.campus.neighborhood.chosen[4]
		var edge:=grand*Vector3(0,13.12,3.65)
		var points:Array[Vector3]=g.campus.swing_points
		print("ROADS ",g.campus.neighborhood.roads)
		for candidate in points:
			if candidate.y>=5. and absf(candidate.z-30.)<18.:
				print("POTENTIAL ",candidate)
		setup_spot(edge,PI,.06)
		p.walk=p.facing
		p.want_run=true
		g.survey_step(12)
		print("roof start ",p.position," F ",p.facing," floor ",p.is_on_floor())
		p.jump()
		for frame in 185:
			g.yaw=lerpf(PI,1.68,smoothstep(0.,94.,frame))
			g.pitch=.05
			p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
			p.walk=p.facing
			if frame==40:press(true)
			g.survey_step(1)
			if frame%6==0:
				print("FRAME ",frame," at ",p.position," target ",g.web_target," v ",p.velocity)
		g.queue_free()
		await process_frame
		quit()
		return
	await shot("palm",offset+Vector3(0,.06,24),-.33,.48,Vector3.ZERO,165,104)
	await shot("left",offset+Vector3(0,.06,24),.4,.48)
	await shot("wall",offset+Vector3(0,.06,-10),.0,.39)
	await shot("lamp",offset+Vector3(0,.06,24),.0,-.024)
	await shot("jump",offset+Vector3(0,2.,24),-.33,.48,Vector3(3,4,-7))
	await shot("roof",offset+Vector3(0,8.,24),-.33,.4,Vector3(4,-5,-15))
	await shot("sprint",offset+Vector3(0,.06,24),-.33,.48)
	await shot("hop",offset+Vector3(0,.06,24),-.33,.48)
	print("SWING PROBE CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
