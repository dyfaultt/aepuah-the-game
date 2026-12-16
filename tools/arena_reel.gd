extends SceneTree
## Optionally pass a match log containing FINALISTS. The default uses a new
## random draw, three moving tour shots and a real match ledger for the podium.
func _initialize():call_deferred("record")
var game
var rows
func roster(path):
	var file=FileAccess.open(path,FileAccess.READ)
	if not file:return []
	var best=[]
	while file.get_position()<file.get_length():
		var line=file.get_line()
		if not line.begins_with("FINALISTS "):continue
		var rank=JSON.parse_string(line.trim_prefix("FINALISTS "))
		if rank.size()==3:
			best=rank
			if int(rank.front().kind)<4:break
	return best

func record():
	var args=OS.get_cmdline_user_args()
	if args.is_empty() or args[0].begins_with("--"):
		rows=JSON.parse_string(FileAccess.get_file_as_string("res://../previews/arena/finalists.json"))
	else:rows=roster(args[0])
	if rows.size()!=3:
		push_error("No recorded finalists")
		quit(1)
		return
	seed(345123)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	if "--stills" in args:
		game.fx.silenced=true
		game.fx.music.stop()
		for player in game.fx.pool:player.stop()
	game.kind=int(rows[0].kind) if int(rows[0].kind)<4 else 1
	game.start()
	if "--stills" not in args:
		for i in 390:
			game.intro.advance(1./30.)
			await process_frame
		game.finish_intro()
		for i in 70:
			game.player.walk=game.player.facing
			game.player.want_run=true
			for j in 2:
				await physics_frame
				game.tick(1./60.)
			game.update_hud()
		game.menu()
		game.command("tour")
		game.hud.hide()
		for site in [0,6,4]:
			var light:float=1. if site==4 else .0
			game.campus.set_dusk(light)
			game.fx.lighting(light)
			game.tour.select(game.cam,site,0)
			var start=game.cam.transform
			for j in 47:
				game.cam.transform=start.translated_local(Vector3((float(j)/46.-.5)*3.,.75-float(j)/46.,-float(j)/24.))
				await process_frame
	else:game.finish_intro()
	game.set_mode("result")
	game.elapsed=rows[0].survived
	game.fx.audio("win")
	game.hud.hide()
	game.podium.begin(game,rows)
	for i in 212:
		if i==134:game.podium._page()
		game.podium.advance(1./30.)
		if "--stills" in args:
			if i in [26,93,177]:
				for j in 4:await process_frame
				await RenderingServer.frame_post_draw
				var label="cup" if i<40 else "podium" if i<134 else "stats"
				root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../previews/arena/"+label+".jpg"),.97)
		else:await process_frame
	print("REEL ",rows[0].name," ",rows[0].survived)
	game.podium.finish()
	game.queue_free()
	await process_frame
	await process_frame
	quit()
