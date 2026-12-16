extends SceneTree
## Real Denial of Service inputs in Dylan M's Combo Lab. At the project root,
## use --path game --fixed-fps 60 --write-movie /tmp/service.avi --script
## ../tools/vibe_reel.gd or substitute -- --stills /tmp/service-frames.
const FPS := 60
var g
var player
var rival
var frames := ""
var captured := {}
var typing_end := -1
var won_typing := false
var rally_end := -1
var typed_at := 1.43
var axis := 0
var active := -1
var rally_seed := 7

func _initialize(): call_deferred("run")

func key(code:int, down:=true):
	var e:=InputEventKey.new()
	e.physical_keycode=code
	e.keycode=code
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true

func press(code:int):
	key(code)
	key(code,false)

func _play(d):
	if d.winner>=0:return
	if d.kind==d.TYPING:
		if d.age>=typed_at:
			press(d.words[0].unicode_at(d.score[0]))
			typed_at+=.29+.052*sin(float(d.score[0])*2.68)
		return
	if d.intro>0.:return
	# Track the incoming core with the same two keys as a keyboard player.
	# Return the opening shot, then commit to the wrong side on the next.
	var target:=.5
	if d.velocity.x<0.:
		var left:float=maxf(0.,(d.CONTACT-d.ball.x)/d.velocity.x)
		var meet:float=d.ball.y+d.velocity.y*minf(left,.4)
		var edge:=clampf(meet,d.BALL_RADIUS.y,1.-d.BALL_RADIUS.y)
		target=2.*edge-meet
		if d.score[0]>=1 and left<.52:target=.84 if target<.5 else .16
	var travel:float=target-d.paddles[0]
	var direction:=0 if absf(travel)<.028 else KEY_S if travel>0. else KEY_W
	if direction!=axis:
		if axis:key(axis,false)
		axis=direction
		if axis:key(axis)

func _action(n:int):
	# Use the real walk, melee and Q inputs once Dylan regains control.
	var t:=float(n)/FPS
	g.yaw=.08*smoothstep(.17,1.53,t)-.14*smoothstep(1.57,2.73,t)+.055*smoothstep(2.73,4.03,t)
	player.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	player.walk=Vector3.ZERO
	var gap:float=player.position.z-rival.position.z
	player.want_run=t<1. and gap>5.1
	if t<1.08:player.walk=Vector3.FORWARD*clampf((gap-3.65)*.8,0.,1.)
	elif t<1.5:player.walk=Vector3.RIGHT*.24
	elif t<2.2:player.walk=Vector3.LEFT*.21
	elif t<2.83:player.walk=Vector3.BACK*.26
	elif t<3.57:player.walk=Vector3.FORWARD*.34
	elif t>4.2:player.walk=Vector3.FORWARD*clampf((gap-6.4)*.28,0.,1.)
	if n in [70,112]:player.strike()
	# No movement when Q is pressed sends Dylan backward along the path.
	if n==222:press(KEY_Q)

func _state() -> String:
	if player.service:
		var d=player.service.duel
		var tag:="typing" if d.kind==0 else "rally"
		if d.result_age>.35:return "win" if d.winner==0 else "loss"
		if d.age>=.24 and d.age<.35:return tag+"_quarter"
		if d.age>=.37 and d.age<.44:return tag+"_link"
		if d.age>=.49 and d.age<.61:return tag+"_half"
		if d.age>=.85 and d.age<.96:return tag+"_intro"
		if d.age>1.99 and d.winner<0:return tag
		if d.age>1.48:return tag+"_start"
		if d.age>.11 and d.age<.25:return tag+"_cube"
	return ""

func run():
	var args:=OS.get_cmdline_user_args()
	if "--stills" in args:
		frames=args[args.find("--stills")+1]
		DirAccess.make_dir_recursive_absolute(frames)
	if "--seed" in args:rally_seed=int(args[args.find("--seed")+1])
	seed(614)
	AudioServer.set_bus_volume_db(0,-5.)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	for node in [g.fx,g.fx.action_fx,g.fx.afterimages]:node.set_physics_process(false)
	g.select_hero(3)
	press(KEY_C)
	g.combo_practice.response=g.combo_practice.Response.STAND
	g.combo_practice.distant=true
	press(KEY_P)
	player=g.player
	rival=g.fighters[1]
	g.survey_step(12)
	g.update_hud()
	var end:=23*FPS
	var n:=0
	while n<end:
		if n<=52:g.yaw=.072*(1.-smoothstep(.0,52.,n))
		if n==44:press(KEY_F)
		if typing_end>=0 and n==typing_end+50:press(KEY_K)
		if typing_end>=0 and n==typing_end+78:press(KEY_F)
		if player.service:
			var d=player.service.duel
			if active!=d.kind:
				active=d.kind
				print("Duel ",active," frame ",n," serve ",d.velocity," word ",d.words[0])
			_play(d)
		elif typing_end>=0 and rally_end<0 and player.vibe.p.flight>0.:
			# Repeatable serve without touching the CPU, scores or outcome.
			seed(rally_seed)
		if rally_end>=0:_action(n-rally_end)
		g.survey_step(1)
		g.update_hud()
		if active>=0 and not player.service:
			print("Settled at ",n," HP ",player.hp," / ",rival.hp)
			if active==0:
				won_typing=rival.hp==50. and player.hp==100.
				typing_end=n
			else:
				rally_end=n
				end=rally_end+368
			active=-1
		var label:=_state()
		if n==28:label="before"
		if rally_end>=0:
			var after:=n-rally_end
			if after==22:label="hacked"
			if after==110:label="fight"
			if after==188:label="center"
			if after==228:label="fade"
			if after==308:label="after"
			if after>310:g.fx.music.volume_db=lerpf(-13.,-54.,smoothstep(310.,367.,after))
		if frames.is_empty():await process_frame
		elif label and not captured.has(label):
			captured[label]=n
			if DisplayServer.get_name()!="headless":
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(frames.path_join(label+".png"))
		n+=1
	print("Captured ",n," frames ",captured)
	var valid:bool=won_typing and rally_end>typing_end and player.hp==50. and n>=16*FPS and n<=23*FPS
	g.fx.music.stop()
	g.queue_free()
	await process_frame
	quit(0 if valid else 1)
