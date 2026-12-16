extends SceneTree
## Real-time 60 Hz gameplay input sampled at 30 fps. Side-on view first,
## followed by the standard gameplay camera on the quad.
var game
func _initialize():call_deferred("capture")

func prepare(kind:int):
	game.kind=kind
	game.start()
	game.stage_survey()
	for rival in game.fighters:
		if rival!=game.player:rival.spawn_delay=60.
	game.pitch=-.093
	game.yaw=0.

func capture():
	seed(345123)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	prepare(0)
	game.hud.hide()
	var athlete=game.player
	var lot:Transform3D=game.campus.neighborhood.chosen[0]
	var along:=lot.basis.x
	athlete.position=lot*Vector3(-14.,.02,18.)
	athlete.rotation.y=atan2(-along.x,-along.z)
	athlete.facing=along
	game.yaw=athlete.rotation.y
	game.survey_step(9)
	for f in 433:
		await physics_frame
		var strength:=.294 if f<160 else 1.
		if f<14 or f>=388:strength=0.
		athlete.walk=along*strength
		athlete.want_run=f>=282 and f<388
		game.survey_step(1)
		var sweep:=smoothstep(0.,410.,f)
		var aim:Vector3=athlete.position+Vector3.UP*1.03+along*(.25+.24*sweep)
		var camera:Camera3D=game.cam
		camera.position=aim+lot.basis.z*(4.48+.26*sweep)+along*(1.35-2.12*sweep)+Vector3.UP*(.47-.37*sweep)
		camera.look_at(aim)
		camera.fov=33.5
		if f in [30,142,192,273,323,385,420]:print("PACE ",f," ",athlete.velocity.length()," ",lot.affine_inverse()*athlete.position)
	prepare(1)
	var runner=game.player
	runner.position=game.campus.position+Vector3(0.,.063,30.)
	game.hud.show()
	game.survey_step(8)
	for f in 258:
		await physics_frame
		runner.walk=Vector3.FORWARD*(.294 if f<60 else 1.) if f<229 else Vector3.ZERO
		runner.want_run=f>144
		game.survey_step(1)
		game.update_hud()
		if f in [15,100,201,251]:print("PACE ",f," ",runner.velocity.length()," ",runner.position-game.campus.position)
	game.queue_free()
	await process_frame
	await process_frame
	quit()
