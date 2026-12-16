extends SceneTree
## Standalone visual/lifecycle review; no match scene or combat state required.
## godot --path game --script ../tools/braeden_visual_review.gd -- OUTPUT_DIR
const AVATAR=preload("res://avatar.gd")
var world:=Node3D.new()
var actor:AVATAR
var camera:=Camera3D.new()

class PauseHarness extends Node3D:
	var mode:="pause"
	func set_mode(value:String):mode=value
	func tick(_dt:float):pass

func _initialize():call_deferred("review")

func review():
	root.add_child(world)
	var environment:=WorldEnvironment.new()
	var settings:=Environment.new()
	settings.background_mode=Environment.BG_COLOR
	settings.background_color=Color("28333e")
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color=Color("a7c7df")
	settings.ambient_light_energy=.85
	settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	environment.environment=settings
	world.add_child(environment)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-38,-29,0)
	sun.light_energy=2.0
	sun.shadow_enabled=true
	world.add_child(sun)
	var floor_mesh:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(30,30)
	floor_mesh.mesh=plane
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("52636b")
	material.roughness=.9
	floor_mesh.material_override=material
	world.add_child(floor_mesh)
	actor=AVATAR.new()
	world.add_child(actor)
	actor.setup(2)
	actor.allow_idle=false
	world.add_child(camera)
	camera.position=Vector3(3.1,2.1,-4.7)
	camera.look_at(Vector3(0,1.0,0))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=3.1
	camera.current=true
	var output:=OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "../braeden-visual-review"
	DirAccess.make_dir_recursive_absolute(output)
	for mode in ["normal","swarm","transform","claw-windup","claw","wings","rush","devour-open","devour","devour-recover","spear","cyclone","left_dodge","back_dodge","airdash","trail"]:
		actor.setup(2)
		actor.allow_idle=false
		actor.local_player=true
		actor.swarm_form=mode!="normal"
		var action:="idle"
		var progress:=.46
		var grounded:=true
		actor.dodge_vec=Vector3.FORWARD
		var move_name:String=mode.split("-")[0]
		if move_name in ["claw","wings","rush","devour"]:
			action="hit"
			actor.combo_stage=["claw","wings","rush","devour"].find(move_name)
			if mode.ends_with("open") or mode.ends_with("windup"):progress=.24
			elif mode.ends_with("recover"):progress=.82
		elif mode in ["spear","cyclone"]:
			action="cast"
			actor.skill=0 if mode=="spear" else 1
		elif mode in ["left_dodge","back_dodge","airdash"]:
			action="airdash" if mode=="airdash" else "dodge"
			grounded=mode!="airdash"
			actor.dodge_vec=Vector3.LEFT if mode=="left_dodge" else Vector3.BACK if mode=="back_dodge" else Vector3.FORWARD
		if mode=="trail":
			actor.swarm_form=false
			actor.funk_stacks=3
			camera.size=5.1
		for tick in (12 if mode=="transform" else 48):
			if mode=="trail":actor.position.x=-1.2+float(tick)*.05
			actor.pose(1./60.,0.,grounded,action,progress)
			await process_frame
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			var result:=root.get_texture().get_image().save_png(output.path_join(mode+".png"))
			assert(result==OK)
		if mode=="swarm":
			assert(actor._swarm_body.visible)
			assert(not actor.joints.Torso.visible)
		if mode=="devour-open":
			assert(actor._swarm_body._presence._groups.upper_jaw.visible)
			assert(actor._swarm_body._presence._groups.lower_jaw.visible)
		if mode=="trail":
			assert(actor._funk_trail._history.size()>5)
			actor.funk_stacks=0
			actor.pose(1./60.,0.,true,"idle",0.)
			assert(actor._funk_trail._history.is_empty())
	actor.position=Vector3.ZERO
	actor.swarm_form=true
	actor.skill=0
	for tick in 48:
		actor.pose(1./60.,0.,true,"cast",.46)
		await process_frame
	var spear:=preload("res://braeden_spell_fx.gd").spear(world,actor.hand_global(),Vector3.FORWARD)
	spear.global_position+=Vector3.FORWARD*1.7
	for tick in 12:
		spear.advance(1./60.)
		await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output.path_join("spear-flies.png"))
	spear.queue_free()
	var shell:=preload("res://braeden_spell_fx.gd").shell(world,actor,Vector3(1.2,0.,0.))
	actor.position.x=-1.2
	actor.pose(1./60.,0.,true,"idle",0.)
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output.path_join("shell-body.png"))
	for tick in 30:
		shell.advance(1./60.)
		await process_frame
	assert(shell._settled)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output.path_join("shell-collapsed.png"))
	shell.queue_free()
	for arriving in [false,true]:
		var blink:=preload("res://braeden_spell_fx.gd").blink(world,Vector3(1.25,0.,0.),arriving)
		blink.set_process(false)
		blink.advance(.13)
		await process_frame
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(output.path_join("blink-arrival.png" if arriving else "blink-departure.png"))
		blink.advance(1.)
		await process_frame
		assert(not is_instance_valid(blink))
	var pause_host:=PauseHarness.new()
	world.add_child(pause_host)
	var paused_blink:=preload("res://braeden_spell_fx.gd").blink(pause_host,Vector3.ZERO,true)
	paused_blink.set_process(false)
	paused_blink._process(.20)
	assert(is_zero_approx(paused_blink._age))
	pause_host.set_mode("game")
	paused_blink._process(.10)
	assert(is_equal_approx(paused_blink._age,.10))
	paused_blink.hide()
	paused_blink._process(.01)
	assert(paused_blink.is_queued_for_deletion())
	pause_host.queue_free()
	actor.setup(2)
	assert(not actor.swarm_form and not actor._swarm_body.visible)
	assert(actor.joints.Torso.visible)
	actor.setup(0)
	actor.pose(1./60.,0.,true,"idle",0.)
	assert(actor.kind==0 and actor._swarm_body==null)
	print("BRAEDEN VISUAL REVIEW: form, poses, trail consumption, blink pause/cleanup, retry and roster switch passed")
	world.queue_free()
	await process_frame
	quit()
