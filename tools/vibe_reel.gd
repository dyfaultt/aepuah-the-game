extends SceneTree
## Rehearse the Vibe Coder with the real Lab fighter. Use --fixed-fps 30
## --write-movie /path/to/reel.avi or -- --stills /path/to/frames.
var g
var player
var rival
var frames:=""
var photos={8:"roster",60:"prompt",95:"shield",123:"access",176:"swap",223:"blink",231:"tunnel",307:"quit",366:"title",383:"release",392:"swivel",402:"night",418:"turn",438:"chair",502:"back",511:"intercept",624:"done"}
func _initialize():call_deferred("run")

func key(code:int,down:=true):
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

func run():
	var args:=OS.get_cmdline_user_args()
	if "--stills" in args:
		frames=args[args.find("--stills")+1]
		DirAccess.make_dir_recursive_absolute(frames)
	seed(614)
	AudioServer.set_bus_volume_db(0,-5.)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	for node in [g.fx,g.fx.action_fx,g.fx.afterimages]:node.set_physics_process(false)
	g.select_hero(3)
	g.update_hud()
	await process_frame
	for frame in 648:
		# Rehearse the second F branch on a fresh opponent before Night Shift.
		var n:int=frame if frame<257 else frame-84 if frame>=341 else 256
		if n<36:
			g.preview.pose(1./30.,0.,true,"show",0.)
			g.preview.rotation.y=PI-.31+.38*n/36.
		elif n==36:
			press(KEY_C)
			g.combo_practice.response=3
			g.combo_practice.distant=true
			press(KEY_P)
			player=g.player
			rival=g.fighters[1]
			rival.position=player.position+Vector3(1.55,0.,-6.)
			g.pitch=-.09
		if n>=36:
			if frame==257:
				press(KEY_P)
				rival.position=player.position+Vector3(1.35,0.,-4.)
				g.pitch=-.08
			if frame in [262,300]:press(KEY_F)
			if n==41:press(KEY_X)
			if n in [48,53,58,63,68,73]:press([KEY_S,KEY_H,KEY_I,KEY_E,KEY_L,KEY_D][(n-48)/5])
			if n==83:press(KEY_ENTER)
			if n==106:press(KEY_F)
			if n==159:key(KEY_F)
			if n==173:key(KEY_F,false)
			if n==185:player.strike()
			if n==220:
				player.walk=-player.facing
				player.cast(0)
				player.walk=Vector3.ZERO
			if n==257:
				press(KEY_P)
				player=g.player
				rival=g.fighters[1]
				rival.position=player.position+Vector3(1.7,0.,-5.)
				g.pitch=-.12
			if n==268:press(KEY_R)
			if n==305:press(KEY_E)
			if n>=352 and n<391:
				player.walk=Vector3.RIGHT*.24
				g.yaw=.21*smoothstep(352.,391.,n)
			elif n>=391:player.walk=Vector3.ZERO
			if n==426:
				player.walk=Vector3.LEFT
				player.cast(0)
				player.walk=Vector3.ZERO
			g.survey_step(2)
			if n>353 and n<423:
				var theta:=sin(PI*(n-353)/70.)*1.15
				var arm:=Vector3(1.05,1.77,3.74).rotated(Vector3.UP,g.yaw+theta)
				var focus:Vector3=player.position+Vector3.UP*1.36
				var test=g.ray(focus,player.position+arm)
				var pan:=smoothstep(353.,368.,n)*(1.-smoothstep(407.,423.,n))
				var end:Vector3=test.position+test.normal*.3 if test else player.position+arm
				g.cam.global_transform=g.cam.global_transform.interpolate_with(Transform3D(Basis.IDENTITY,end).looking_at(focus),pan)
				player.vibe.visuals.update(player.vibe,0.)
			g.update_hud()
		if frames.is_empty():await process_frame
		elif frame in photos:
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(frames.path_join(photos[frame]+".png"))
			print("Captured ",photos[frame])
		if n in [159,210,245,320,467,525]:print("Frame ",n," hp=",rival.hp," R=",player.ult," shield=",player.vibe.shield," F=",player.vibe.p.remaining," Q=",player.cds[0])
		if n>535:g.fx.music.volume_db=lerpf(-21.,-55.,smoothstep(535.,554.,n))
	g.fx.music.stop()
	g.queue_free()
	await process_frame
	quit()
