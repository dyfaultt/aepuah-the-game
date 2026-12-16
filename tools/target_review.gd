extends SceneTree
## Run Godot Movie Maker at 30 fps. The match simulation stays at 60 Hz.
func _initialize():call_deferred("run")

func run():
	seed(345123)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	var p=g.player
	var foe=g.actor_pool[3]
	for a in g.fighters:
		if a!=p and a!=foe:a.spawn_delay=90.
	foe.spawn_delay=0.
	foe.position=p.position+Vector3(.51,0.,-3.08)
	foe.facing=Vector3.BACK
	foe.rotation.y=PI
	foe.next_think=90.
	g.pitch=-.205
	g.survey_step(12)
	g.update_hud()
	var movie="movie" in OS.get_cmdline_user_args()
	for i in 399:
		if movie:await physics_frame
		if i==36:p.gear.equip("leia")
		if i==89:p.strike()
		if i==170:p.walk=Vector3.FORWARD*.48
		if i==204:p.walk=Vector3.ZERO
		if i==235:p.jump()
		if i==249:p.strike()
		if i==267:p.buffer_follow()
		g.survey_step(1)
		g.update_hud()
		if not movie and i in [24,70,95,108,118,226,246,254,271,302]:
			await g.snap("targets"+str(i))
	# Keep the last rendered frame until the capture has finished.
	if movie:RenderingServer.frame_post_draw.connect(g.free,CONNECT_ONE_SHOT)
	else:g.queue_free()
	if not movie:await process_frame
	if not movie:await process_frame
	quit()
