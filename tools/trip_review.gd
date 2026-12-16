extends SceneTree
## Still captures with live inventory use, gameplay camera and opponent status.
var game
func _initialize():call_deferred("record")

func snap(label:String):
	game.banner_time=0.
	game.update_hud()
	for j in 5:await process_frame
	await RenderingServer.frame_post_draw
	var out:=ProjectSettings.globalize_path("res://../previews/weight/")
	DirAccess.make_dir_recursive_absolute(out)
	root.get_texture().get_image().save_jpg(out+"shrooms-"+label+".jpg",.97)
	print("SHOT ",label)

func record():
	seed(78019)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	for sound in game.fx.pool:sound.stop()
	game.kind=1
	game.start()
	game.stage_survey()
	var p=game.player
	var rival=game.fighters[2]
	for actor in game.fighters:
		if actor!=p and actor!=rival:actor.spawn_delay=90.
	p.position=game.campus.position+Vector3(.0,.064,23.)
	rival.position=p.position+Vector3(1.74,0.,-2.4)
	rival.rotation.y=PI
	rival.spawn_delay=0.
	game.pitch=-.113
	game.yaw=0.
	game.survey_step(10)
	for actor in [rival,p]:
		actor.gear.store_heal("shrooms")
		actor.gear.use_heal()
		if actor==rival:
			game.survey_step(28)
			await snap("rival")
	game.survey_step(76)
	await snap("active")
	game.survey_step(26)
	p.gear.resolve_trip(.16)
	rival.gear.resolve_trip(.03)
	# Keep the summoned double out of the detail shot.
	for entry in game.summons.members:
		entry.actor.position=game.campus.position+Vector3(8.,.062,6.)
	game.survey_step(22)
	await snap("outcome")
	p.gear.resolve_trip(.01)
	game.survey_step(36)
	await snap("bad")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
