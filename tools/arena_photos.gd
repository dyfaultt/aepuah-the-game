extends SceneTree
# --script ../tools/arena_photos.gd [-- <fighter>]. Real gameplay and camera.
var g
func _initialize():call_deferred("run")

func snap(label):
	for j in 4:await process_frame
	await RenderingServer.frame_post_draw
	var path=ProjectSettings.globalize_path("res://../previews/arena/")
	DirAccess.make_dir_recursive_absolute(path)
	root.get_texture().get_image().save_jpg(path+label+".jpg",.965)
	print("CAPTURE ",label)

func run():
	seed(31337)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	var args=OS.get_cmdline_user_args()
	g.kind=1 if args.is_empty() else int(args[0])
	g.start()
	print("Starting at ",g.START," facing ",g.layout.caches.front()," yards ",g.layout.caches.size())
	var shots={1.39:"shaft",3.33:"rise",4.26:"hero",6.27:"overhead",7.55:"surface",8.25:"five",10.4:"three",12.6:"one",13.:"go"}
	for at in shots:
		while g.intro.elapsed<at-.00001:
			if g.intro.advance(1./60.):break
		if at==13.:g.finish_intro()
		await snap(shots[at])
	g.survey_step(42)
	g.update_hud()
	for i in 45:await process_frame
	await snap("play")
	g.menu()
	for i in 4:
		g.select_hero(i)
		g.update_hud()
		await snap("brother"+str(i))
	g.queue_free()
	await process_frame
	quit()
