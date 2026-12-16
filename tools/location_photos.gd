extends SceneTree
# Rebuild the architecture gallery directly from the same cameras used by the tour.
func _initialize():
	call_deferred("capture")

func capture():
	seed(345123)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.music.stop()
	game.fx.silenced=true
	for sound in game.fx.pool:sound.stop()
	game.command("tour")
	var out:=ProjectSettings.globalize_path("res://../previews/locations/")
	DirAccess.make_dir_recursive_absolute(out)
	for i in game.tour.STOPS.size():
		var stop=game.tour.STOPS[i]
		for j in stop[2].size():
			game.tour.select(game.cam,i,j)
			game.hud.visible=false
			for frame in 4:await process_frame
			await RenderingServer.frame_post_draw
			var shot:=root.get_texture().get_image()
			if shot.save_jpg(out+stop[1]+"-%d.jpg"%(j+1),.95)!=OK:
				quit(1)
				return
			print("Photographed ",stop[0]," ",j+1)
	# Also check how the menu and tour controls frame the game.
	game.tour.select(game.cam,0,0)
	game.hud.visible=true
	for key in ["tour","menu"]:
		game.command(key)
		game.update_hud()
		for frame in 4:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(out+key+".jpg",.95)
	game.queue_free()
	await process_frame
	await process_frame
	quit()
