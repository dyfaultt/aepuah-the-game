extends SceneTree
## Script only the aim, movement and Q input. Use 30 fps with --write-movie
## or pass -- --probe to check the same route without rendering.
var g

func _initialize():call_deferred("record")

func hold(down:bool):
	var event:=InputEventKey.new()
	event.physical_keycode=KEY_Q
	event.pressed=down
	g.survey=false
	g._input(event)
	g.survey=true

func record():
	var probe:bool="--probe" in OS.get_cmdline_user_args()
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	var p=g.player
	for rival in g.fighters:
		if rival!=p:rival.spawn_delay=99.
	g.survey_step(6)
	for frame in 360:
		# move_and_slide must run on a physics tick even when the recorder
		# writes half as many frames as the 60 Hz simulation.
		await physics_frame
		var aim:=smoothstep(24.,81.,frame)
		var arc:=smoothstep(116.,192.,frame)
		var exit:=smoothstep(173.,239.,frame)
		g.yaw=-.33*aim-.44*exit
		g.pitch=-.024+.49*aim-.393*arc-.195*exit
		p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
		if frame==104:hold(true)
		if frame==208:
			assert(p.swing>1.5 and p.web.caught and p.velocity.y>2.)
			hold(false)
			p.walk=p.facing
		if frame==294:p.walk=Vector3.ZERO
		g.survey_step(1)
		if probe:
			if frame%20==0 or p.position.distance_to(g.cam.position)<2.:
				print(frame," ",p.position-g.campus.position," ",g.web_target-g.campus.position," ",p.swing," ",p.position.distance_to(g.cam.position))
		else:g.update_hud()
	g.queue_free()
	await process_frame
	quit()
