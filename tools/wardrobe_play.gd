extends SceneTree
## Run each player through the live match update with the normal follow
## camera and HUD. Keep the opponents on their start pads during the shot.
const FRAMES:=240

func _initialize():call_deferred("record")

func record():
	var out:=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	seed(345123)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	for slot in 4:
		game.kind=slot
		game.start()
		game.stage_survey()
		# Keep the runway clear so a randomly placed loot prompt cannot
		# cover the idle or the runner's legs.
		for item in game.pickups:
			item.used=true
			item.node.hide()
		var runner=game.player
		for actor in game.fighters:
			if actor!=runner:actor.spawn_delay=60.
		game.pitch=-.133
		game.yaw=0.
		runner.position=game.campus.position+Vector3(0.,.063,31.)
		game.survey_step(9)
		var jumped:=false
		var landed:=false
		for frame in FRAMES:
			# Long idle, roll into a walk, accelerate through the bend,
			# jump, recover the planted foot, then stop.
			for sub in 2:
				var f:=2*frame+sub
				var az:=.29*smoothstep(302.,360.,f)-.59*smoothstep(360.,448.,f)
				game.yaw=az
				var pace:=smoothstep(249.,272.,f)*(.32+.68*smoothstep(304.,326.,f))*(1.-smoothstep(436.,455.,f))
				runner.walk=Vector3.FORWARD.rotated(Vector3.UP,az)*pace
				runner.want_run=f>=340 and f<441
				if f==379:runner.jump()
				game.survey_step(1)
				if f>=379 and not runner.is_on_floor():jumped=true
				if jumped and runner.is_on_floor():landed=true
			game.update_hud()
			await process_frame
			await RenderingServer.frame_post_draw
			var path:=out.path_join("play%d-%04d.jpg"%[slot,frame])
			if root.get_texture().get_image().save_jpg(path,.97)!=OK:
				push_error("Cannot save "+path)
				quit(1)
				return
		print("PLAY ",slot," jump ",jumped," landed ",landed," end ",runner.position-game.campus.position)
		if not jumped or not landed:push_error("Check jump and recovery on player "+str(slot))
	game.queue_free()
	await process_frame
	quit()
