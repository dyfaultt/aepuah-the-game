extends SceneTree
# Capture at 30 fps with Godot --write-movie, using the usual 60 Hz game loop.
var g
var p
func _initialize():
	call_deferred("record")
func play(n):
	for j in n:
		g.survey_step(2)
		g.update_hud()
		await process_frame
func stage_actor():
	g.stage_survey()
	p=g.player
	g.pitch=-.28
	var rival=g.fighters[4]
	rival.position=p.position+Vector3(.62,0,-1.78)
	rival.rotation.y=PI
	rival.facing=Vector3.BACK
func record():
	seed(31337)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.start()
	while not g.intro.advance(1./30.):await process_frame
	stage_actor()
	await play(7)
	p.strike()
	await play(10)
	p.buffer_follow()
	await play(65)
	p.evade(Vector3.LEFT)
	await play(23)
	g.autoplay=true
	p.walk=Vector3.FORWARD
	p.want_run=true
	g.pitch=-.15
	await play(9)
	p.jump()
	await play(27)
	p.cast(1)
	await play(43)
	g.autoplay=false
	for k in [1,2,3]:
		g.kind=k
		g.start()
		stage_actor()
		await play(7)
		p.strike()
		await play(11)
		p.buffer_follow()
		await play(67)
		p.cast(0)
		await play(19)
		if k>=2:p.cast(1)
		elif k==1:p.evade(Vector3.RIGHT)
		await play(30)
	g.yaw=0.
	g.elapsed=57.
	g.time=8.
	g.pitch=-.12
	p.position=g.campus.position+Vector3(15,.18,-5)
	p.velocity=Vector3.ZERO
	g.autoplay=true
	p.want_run=true
	p.walk=Vector3.FORWARD
	await play(70)
	quit()
