extends SceneTree
## Check idle eligibility, default chase camera and attack interruption through
## the actual fighter update, with a full roster held at the starting pads.
func _initialize():call_deferred("check")

func check():
	seed(71351)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	for s in game.fx.pool:s.stop()
	for kind in [0,2]:
		game.kind=kind
		game.start()
		game.stage_survey()
		var p=game.player
		for fighter in game.fighters:
			if fighter!=p:fighter.spawn_delay=20.
		game.survey_step(276)
		game.update_hud()
		print("LIVE ",kind," ",p.model._motion.key," ",p.model.flip)
		if p.model.flip<.99:push_error("Idle did not trigger")
		for j in 6:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../previews/motion/match-%d.jpg"%kind),.96)
		p.strike()
		game.survey_step(9)
		if p.model.flip>0. or p.model.prior!="hit":push_error("Attack did not interrupt idle")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
