extends SceneTree
## Capture with --fixed-fps 30 --write-movie <empty-directory>/round.png.
## Use the player view through release, then track the rival over the roofs.
func _initialize():call_deferred("record")

func record():
	seed(31337)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	for channel in g.fx.pool:channel.stop()
	g.kind=1
	g.start()
	g.stage_survey()
	var p=g.player
	var b=g.actor_pool[2]
	for a in g.fighters:
		if a!=p and a!=b:a.spawn_delay=99.
	b.position=p.position+Vector3(.95,0.,-6.)
	b.facing=Vector3.BACK
	b.rotation.y=PI
	p.charge=100.
	g.survey_step(6)
	var cast
	var landed:=0
	for frame in 440:
		await physics_frame
		if frame==38:
			p.cast(2)
			cast=p.heel_cast
			if not cast:
				push_error("No rival in position")
				quit(1)
				return
		g.survey_step(1)
		g.update_hud()
		if cast and cast.age>cast.SPIN+.34:
			g.hud.hide()
			g.fx.action_fx.readout.hide()
			var forward:Vector3=p.flat(cast.landing-cast.launch).normalized()
			var shoulder:=forward.cross(Vector3.UP)
			var focus:Vector3=b.position+Vector3.UP*1.15
			var height:=smoothstep(0.,25.,b.position.y)
			var camera:Vector3=focus-forward*(4.3+height*1.6)+shoulder*2.8+Vector3.UP*(1.02+height*2.39)
			var wall:Dictionary=g.ray(focus,camera)
			g.cam.position=wall.position+wall.normal*.24 if wall else camera
			g.cam.fov=57.
			g.cam.look_at(focus+forward*1.1-Vector3.UP*height*.56)
			if not b.twister:
				landed+=1
				b.next_think=99.
				if landed==1:
					g.fx.audio("street_land",-3.)
					print("TWISTER REEL ",cast.clicks," clicks, ",roundi(p.xz().distance_to(b.xz()))," m, damage ",p.stats.damage)
				if landed>=70:break
	g.fx.music.stop()
	g.queue_free()
	await process_frame
	quit(0 if landed>0 else 1)
