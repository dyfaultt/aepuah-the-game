extends SceneTree
## Cast each ultimate on the real campus and verify the HUD handoff.
## The rendered run also writes /private/tmp/aepuah-ultimate-0.png etc.
var failures := []
var checks := 0

func _initialize():call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures.append(label)
		push_error(label)

func run():
	seed(9261)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	for channel in game.fx.pool:channel.stop()
	await physics_frame
	var photo:=DisplayServer.get_name()!="headless"
	var hud=game.hud
	var card=hud.cut_in
	card.sync({})
	check(not card.visible,"no portrait without match data")
	for k in 4:
		game.kind=k
		game.start()
		game.stage_survey()
		game.update_hud()
		check(hud.radar.visible and not card.visible,"initial radar "+str(k))
		game.player.charge=100.
		if k==1:
			var target=game.fighters[4]
			target.spawn_delay=0.
			target.position=game.player.position+Vector3.FORWARD*7.
			game.update_hud()
			check(hud.data.has("twister_lock"),"target marker before heel clicks")
		game.player.cast(2)
		game.survey_step(18)
		game.update_hud()
		check(card.visible and not hud.radar.visible and card.hero==k,"active portrait "+str(k))
		check(is_equal_approx(card.material.get_shader_parameter("age"),.30),"simulation clock "+str(k))
		if photo:await game.snap("ultimate-"+str(k))
		var map=hud.data.duplicate()
		map.big_map=true
		hud.data=map
		check(not card.visible and hud.radar.visible,"expanded map "+str(k))
		game.set_mode("pause")
		game.update_hud()
		check(not card.visible,"pause "+str(k))
		game.set_mode("game")
		game.survey_step(35)
		game.update_hud()
		check(card.visible,"exit animation "+str(k))
		game.survey_step(8)
		game.update_hud()
		check(not card.visible and hud.radar.visible,"return to radar "+str(k))
		await physics_frame
	game.menu()
	await process_frame
	print("ULTIMATE CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
