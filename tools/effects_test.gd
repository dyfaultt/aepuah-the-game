extends SceneTree
# Exercise pooled rendering resources with deterministic physics steps.
# This is an allocation regression test. Use the Metal benchmark for FPS.
var game
var fx
var action
var checks:=0
var failures:=[]

func _initialize():call_deferred("run")

func expect(ok,description:String):
	checks+=1
	if not ok:
		failures.append(description)
		push_error(description)

func cycle_effects():
	var origin:Vector3=game.START
	var web=null
	var warmed_nodes:=0
	var first_chest=null
	for cycle in 4:
		fx.reset()
		expect(action.waves.is_empty() and fx.opening.is_empty(),"round returns active effects")
		expect(action.sprites.multimesh.visible_instance_count==0,"round clears GPU streams")
		var chest=fx.chest(origin,cycle%2==0)
		if first_chest==null:first_chest=chest
		expect(chest==first_chest,"reuse loot body")
		expect(chest.visible and chest.beacon.visible and chest.glow.visible and chest.lid.rotation.x==0.,"reset loot")
		expect(chest.mesh.get_surface_count()==1 and chest.lid.mesh.get_surface_count()==1,"batch loot")
		for i in 60:fx.chest(origin+Vector3.RIGHT*i,i%3==0)
		fx.opened(chest)
		for tick in 24:fx._physics_process(1./60.)
		expect(absf(chest.lid.rotation.x+1.94)<.01 and not chest.beacon.visible and not chest.glow.visible,"open loot")
		var halo=fx.ring(origin,5.2,Color.RED,0.,true)
		var assistant=fx.ghost(fx.props,Color.GREEN)
		fx.release(assistant)
		expect(assistant==fx.ghost(fx.props,Color.RED),"reuse assistant with new tint")
		# Oversubscribe every short-lived pool, preserving persistent effects.
		for tick in 120:
			web=fx.beam(origin,origin+Vector3(1,4,2),Color.WHITE,0.,.036,web)
			for i in 4:
				fx.beam(origin,origin+Vector3.UP,Color.RED)
				fx.tag(origin,"123",Color.WHITE)
				fx.ring(origin,9.5,Color.GREEN,.55)
				fx.slash(origin,Vector3.FORWARD,4.,PI,Color.RED,i,i,"line",.8)
				fx.dust(origin,Vector3.ZERO,"dodge")
				fx.burst(origin,Color.RED,12)
			action._physics_process(1./60.)
			fx._physics_process(1./60.)
		for family in action.LIMITS.size():
			expect(action.allocated[family]<=action.LIMITS[family],"respect shader pool cap")
		expect(halo.visible,"preserve persistent aura under pressure")
		if warmed_nodes:expect(warmed_nodes==get_node_count(),"stable node count after warmup")
		warmed_nodes=get_node_count()
		fx.release(halo)
		web.hide()
		for tick in 120:
			action._physics_process(1./60.)
			fx._physics_process(1./60.)
		expect(action.waves.is_empty(),"return all wave slots")
		expect(action.sprites.multimesh.visible_instance_count==0 and action.strokes.multimesh.visible_instance_count==0,"idle GPU streams")
		expect(fx.tell(origin+Vector3.RIGHT*110.,Vector3.FORWARD,2.,PI,Color.RED,.2)==null,"cull distant tell")
		expect(fx.scores.all(func(n):return not n.visible) and fx.beams.all(func(n):return not n.visible),"retire labels and beams")

func actor_effects():
	game.kind=3
	game.start()
	game.stage_survey()
	var lead=game.player
	lead.begin_beat(2)
	var cue=lead.cue
	expect(cue!=null and lead.vibe.hp==[25.,25.],"active cue and helper pair")
	lead.cancel_chain()
	expect(not cue.visible and fx.ghosts.all(func(n):return not n.visible),"cancel returns cue and helpers")
	lead.begin_beat(2)
	expect(lead.cue==cue,"reclaim returned cue")
	game.set_mode("pause")
	action._physics_process(1.)
	expect(cue.visible and lead.cue==cue,"keep cue while paused")
	game.set_mode("game")
	action._physics_process(1.)
	expect(lead.cue==null and not cue.visible,"clear actor reference before recycling")
	var borrowed=fx.tell(lead.position,lead.facing,2.,0.,Color.RED,.3,null,"line",.7)
	lead.cancel_chain()
	expect(borrowed.visible,"old cancellation leaves fresh cue intact")
	# Crowd the camera with five simultaneous rolls, then dash as the player.
	var trails=fx.afterimages
	for i in range(4,9):
		var bot=game.fighters[i]
		bot.position=game.cam.global_transform*Vector3(0,-1.,-6.)
		bot.show()
		bot.dodge=.4
		trails.sample(bot,.016)
	lead.dodge=.4
	trails.sample(lead,.016)
	expect(trails.trails.size()==trails.BOT_TRAILS+1,"reserve player afterimage slot")
	expect(trails.trails.has(lead.get_instance_id()),"preserve local-player silhouette")
	var light=fx.stage_light(lead)
	game.kind=2
	game.start()
	game.stage_survey()
	expect(not light.visible and not borrowed.visible,"clear live effects across restart")
	expect(trails.trails.is_empty() and action.waves.is_empty(),"no previous-round silhouettes or waves")
	expect(lead in game.fighters and lead.vibe.available(1) and not lead.vibe.suit.active and lead.vibe.suit.missiles.is_empty(),"preserve idle helper")
	var iggy=game.actor_pool[1]
	var decoy=game.echo_pool[0]
	var lights=fx.party_lights(game.campus.transforms[2])
	game.echo(iggy,iggy.position)
	expect(game.echoes[0].node==decoy and decoy.visible,"use reserved decoy")
	game.start()
	game.stage_survey()
	expect(not decoy.visible and game.echoes.is_empty(),"clear active decoy")
	expect(not lights.visible and lights==fx.party_lights(game.campus.transforms[2]),"recycle party lights")
	game.echo(iggy,iggy.position)
	expect(game.echoes[0].node==decoy and game.echo_pool.size()==2,"reuse decoy")

func hero_fades():
	var dylan=game.actor_pool[0]
	var iggy=game.actor_pool[1]
	var coder=game.actor_pool[3]
	var decoy=game.echoes[0].node
	var center:Vector3=game.START+Vector3.FORWARD*4.
	dylan.position=center+Vector3.LEFT*3.
	iggy.position=center+Vector3.RIGHT*3.
	coder.position=center+Vector3.RIGHT
	decoy.position=center+Vector3.LEFT
	var photo:=OS.get_cmdline_user_args().has("--photos")
	if photo:
		for actor in game.fighters:
			actor.visible=actor in [dylan,iggy,coder]
			actor.backing.hide()
			actor.rotation.y=PI
		decoy.rotation.y=PI
		for box in game.pickups:box.node.hide()
		game.hud.hide()
		game.cam.position=center+Vector3(0.,1.64,6.)
		game.cam.look_at(center+Vector3.UP*1.3)
	dylan.rope=fx.beam(dylan.model.hand_global(),dylan.position+Vector3(-1.,4.,0.),Color.WHITE,0.,.036,dylan.rope)
	# Exercise the shared fade pool directly. Gameplay agents use their
	# own damage and reboot animation rather than these temporary ghosts.
	var guide=fx.ghost(coder,Color("ffab25"))
	var projection=fx.ghost(fx.props,fx.MINT,false)
	fx.present(guide,true)
	fx.present(projection,true)
	var lamp=fx.stage_light(iggy)
	var energy:float=lamp.get_child(0).light_energy
	var shell=guide.get_child(0).material_override
	var group=[dylan.rope,guide,projection,lamp,decoy]
	expect(group.all(func(n):return n.visible),"all hero visuals active")
	if photo:await game.snap("hero-live")
	dylan.release_web()
	fx.release(guide)
	fx.release(projection)
	fx.release(lamp)
	game.echoes[0].until=game.elapsed-.1
	game.events(0.)
	expect(game.echoes.is_empty() and decoy.visible,"decoy gameplay ends before visual")
	fx._physics_process(.115)
	for node in group:
		var strength=fx.finishing.bound[node].ink.get_shader_parameter("opacity")
		expect(node.visible and strength!=null and strength>0. and strength<1.,"shader fade for "+node.name)
	expect(shell.get_shader_parameter("opacity")==guide.material_override.get_shader_parameter("opacity"),"shield and guide fade together")
	var dimmed:float=lamp.get_child(0).light_energy
	expect(dimmed>0. and dimmed<energy,"spotlight power follows cone")
	if photo:await game.snap("hero-fade")
	game.set_mode("pause")
	fx._physics_process(2.)
	expect(group.all(func(n):return n.visible) and dimmed==lamp.get_child(0).light_energy,"stop fades during pause")
	game.set_mode("upgrade")
	fx._physics_process(.04)
	expect(group.all(func(n):return n.visible) and dimmed>lamp.get_child(0).light_energy,"fades continue during upgrades")
	game.set_mode("game")
	game.echo(iggy,iggy.position)
	expect(game.echoes[0].node!=decoy,"a decoy finishing its fade keeps its slot")
	expect(game.echoes[0].node._meshes[0].material_override!=decoy._meshes[0].material_override,"independent decoy opacity")
	fx.present(guide,true)
	expect(shell.get_shader_parameter("opacity")==1.,"recasting restores full shield")
	fx._physics_process(.4)
	expect(guide.visible and not decoy.visible and not projection.visible and not dylan.rope.visible and not lamp.visible,"only the recast remains active")
	fx.release(guide)
	fx._physics_process(.1)
	fx.reset()
	expect(not guide.visible and fx.finishing.bound[guide].left==0.,"reset clears pending fades")

func run():
	seed(7503)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	fx=game.fx
	action=fx.action_fx
	await physics_frame
	cycle_effects()
	actor_effects()
	await hero_fades()
	if not fx.silenced:
		fx.music.stop()
		for player in fx.pool:player.stop()
		await create_timer(.35).timeout
	await physics_frame
	print("EFFECT POOLS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
