extends SceneTree
## Limits, projection, hit-stop, live upgrades, fade-out and pool reuse.
const MOVES = preload("res://melee.gd")
var game
var errors := []
var checks := 0
var photos := false

func _initialize():call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func run():
	seed(2729)
	photos="--photos" in OS.get_cmdline_user_args()
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	for channel in game.fx.pool:channel.stop()
	await physics_frame
	var fx=game.fx
	var action=fx.action_fx
	for k in 4:
		game.kind=k
		game.start()
		game.stage_survey()
		var p=game.player
		for rival in game.fighters:
			if rival!=p:rival.spawn_delay=99.
		p.gear.equip("stick")
		p.jump()
		game.survey_step(11)
		var beat:int=[0,0,3,1][k]
		p.begin_beat(beat)
		game.survey_step(6)
		var cue=p.cue
		var mat=cue.material_override
		var limits:Vector4=mat.get_shader_parameter("air")
		check(cue.mesh==action.air_grid and is_equal_approx(cue.position.y,.12),"projection "+str(k))
		check(is_equal_approx(limits.y+.12,p.position.y+MOVES.UP),"upper bracket "+str(k))
		check(is_equal_approx(limits.x+.12,p.position.y-MOVES.AIR_DOWN),"lower bracket "+str(k))
		check(is_equal_approx(mat.get_shader_parameter("radius"),p.attack_range),"effective range "+str(k))
		if photos:await game.snap("air-aim"+str(k))
		game.mode="upgrade"
		var time:float=action.clock
		action._physics_process(1./60.)
		check(action.clock>time and cue.visible,"live cues during upgrades "+str(k))
		game.mode="game"
		p.impact_pause=.05
		game.survey_step(3)
		check(p.cue==cue and cue.visible,"hit-stop retains cue "+str(k))
		for tick in 30:
			if p.contact_done:break
			game.survey_step(1)
		check(p.contact_done and p.cue==null,"cue retired at contact "+str(k))
		check(action.waves.any(func(s):return s.mesh==action.air_grid),"suspended impact "+str(k))
		if photos:await game.snap("air-contact"+str(k))
		p.cancel_chain()
		action.reset()
		var next=fx.tell(game.START,Vector3.FORWARD,3.,.56,Color.YELLOW,.19)
		check(next.mesh==action.curved_grid,"grounded reuse "+str(k))
		if k==0:
			p.position.y=4.2
			p.begin_beat(3)
			var arc:Vector4=p.cue.material_override.get_shader_parameter("toss")
			check(is_equal_approx(arc.y+.12,MOVES.toss_end(p.position.y)) and is_equal_approx(arc.z,MOVES.TOSS_ARC),"projectile arc")
			if photos:
				game.survey_step(6)
				await game.snap("air-toss")
		action.reset()
		await physics_frame
	var halo=fx.ring(game.player.position,5.2,fx.LIME,0.,true)
	action._physics_process(.3)
	if photos:await game.snap("air-halo")
	fx.release(halo)
	action._physics_process(.19)
	check(halo.visible and halo.life<1.,"halo fades on release")
	if photos:await game.snap("air-halo-out")
	action._physics_process(.17)
	check(not halo.visible and action.waves.is_empty(),"halo returns to pool")
	fx.ring(game.player.position,5.2,fx.LIME,0.,true)
	action.reset()
	check(action.waves.is_empty(),"retry clears persistent rings")
	game.menu()
	await process_frame
	print("AIR FX CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
