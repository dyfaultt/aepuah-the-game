extends SceneTree
## Render one laptop's view in a real four-peer LAN match. The other three
## processes run without graphics. Run through benchmark-lan.sh, without --fixed-fps.
const POS:=[Vector2(-2.8,11),Vector2(0,10),Vector2(0,16),Vector2(2.9,11)]
const VIEWER:=2
var g
var role:String
var hero:int
var host:int
var stage:=0
var snapshots:=0
var output:String
var args:=OS.get_cmdline_user_args()

func _initialize():call_deferred("run")

func timeout():
	print("BENCH TIMEOUT ",role," hero=",hero," mode=",g.mode," elapsed=",g.elapsed," state=",g.lan.state," reason=",g.lan.message)
	quit(1)

func key(code:int,down:bool):
	var e:=InputEventKey.new()
	e.physical_keycode=code
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code:int):
	key(code,true)
	key(code,false)

func rehearse():
	# Window managers can move focus when the four players launch. Resume
	# scripted input without capturing the operator's mouse in the background.
	if g.mode=="pause":
		g.set_mode("game")
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if g.lan_match and g.lan_match.menu_open:
		g.lan_match.command("lan_resume")
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if g.mode!="game" or not g.player:return
	# Keep every run looking at the same fighters, regardless of mouse motion.
	g.yaw=hero*PI*.5 if "--city" in args else (0. if hero==VIEWER else PI)
	g.pitch=-.105
	if g.elapsed<=0.:return
	# Keep all four in shot. Script the same sidesteps, casts and attacks.
	if role=="solo" or hero==host:
		for a in g.fighters:
			if a.kind<4:a.hp=100.
	var beat:=int((g.elapsed-(14. if "--all-active" in args else 0.))*2.)
	if beat<=stage:return
	stage=beat
	match beat%12:
		1,7:key(KEY_A,true)
		2,8:key(KEY_A,false)
		3,9:key(KEY_D,true)
		4,10:key(KEY_D,false)
		5:tap(KEY_SPACE)
		6,11:
			var e:=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=true
			g._input(e)
			e.pressed=false
			g._input(e)
	if beat==8:tap(KEY_F if hero<2 else KEY_Q)
	if beat==15:tap(KEY_Q if hero==1 else KEY_F)

func line_up():
	for a in g.fighters:
		if a.kind>=4:continue
		a.position=g.ground(POS[a.kind])
		a.rotation.y=0. if a.kind==VIEWER else PI
		a.facing=-a.basis.z
		a.spawn_delay=0.
		if role=="solo":a.next_think=100.

func capture(label:String):
	await RenderingServer.frame_post_draw
	var shot:=root.get_texture().get_image()
	if shot.save_png(output+"/"+label+".png")!=OK:push_error("Couldn't save "+label)
	print("BENCH ",label," image=",shot.get_size()," dusk=",g.fx.last_dusk)

func run():
	seed(71351)
	role=args[0]
	hero=int(args[1])
	output=args[2]
	host=1 if role=="guest" else VIEWER
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.fx.silenced=true
	if g.fx.music:g.fx.music.stop()
	create_timer(70.).timeout.connect(timeout)
	if g.mode=="lan_lobby":g.leave_lan()
	g.lan_lobby.discovery.loopback_only=true
	if hero==VIEWER and "--uncapped" in args:
		Engine.max_fps=0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if role=="solo":
		g.kind=hero
		g.start()
		g.finish_intro()
		line_up()
	else:
		g.open_lan()
		if role=="host" and hero==VIEWER:await capture("lobby")
		if hero==host:g.lan.host(hero)
		else:
			while g.lan_lobby.discovery.rooms.is_empty():await process_frame
			g.lan.join_host("127.0.0.1",hero)
		while g.lan.players.size()!=4:await process_frame
		g.lan.toggle_ready()
		while not g.lan_match:await physics_frame
		if hero==host and not "--city" in args:line_up()
		if hero==VIEWER and "--performance" in args:tap(KEY_F4)
		if hero==VIEWER and "--stats" in args:tap(KEY_F3)
		g.lan.snapshot_received.connect(func(_packet):snapshots+=1)
	g.yaw=0. if hero==VIEWER else PI
	g.pitch=-.105
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	physics_frame.connect(rehearse)
	if hero!=VIEWER:
		while g.lan_match:await process_frame
		if hero==host:await create_timer(.5).timeout
		g.leave_lan()
		quit()
		return
	while g.elapsed<(17. if "--all-active" in args else 3.):
		await process_frame
		if role!="solo" and not g.lan_match:
			timeout()
			return
	if not RenderingServer.get_rendering_device() or root.disable_3d or not g.hud.visible or g.fighters.size()!=(24 if role=="solo" else 4):
		push_error("The benchmark needs a rendered game, full roster and visible HUD")
		quit(1)
		return
	print("BENCH ",role," window=",DisplayServer.window_get_size()," viewport=",root.get_texture().get_size()," scale=",root.scaling_3d_scale," msaa=",root.msaa_3d," cap=",Engine.max_fps," vsync=",DisplayServer.window_get_vsync_mode()," players=",g.fighters.size())
	print("BENCH ",role," shadows=",g.fx.sun.shadow_enabled," ssao=",g.fx.env.ssao_enabled," glow=",g.fx.env.glow_enabled," fxaa=",root.screen_space_aa)
	var frames:Array[float]=[]
	var calls:=0
	var prims:=0
	var slow:=0
	var first:=Time.get_ticks_usec()
	var last:=first
	var start_updates:=snapshots
	var start_time:float=g.elapsed
	while last-first<8000000:
		await process_frame
		if g.mode not in ["game","pause"]:
			push_error("Match interrupted before sample completed")
			quit(1)
			return
		var now:=Time.get_ticks_usec()
		frames.append((now-last)*.001)
		if now-last>33333:slow+=1
		last=now
		calls+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		prims+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	frames.sort()
	var n:=frames.size()
	var duration:=(last-first)*.000001
	var casts:=0
	for a in g.fighters:
		if a.kind<4:casts+=int(a.stats.casts)
	print("BENCH %s FPS=%.1f p95=%.2fms p99=%.2fms max=%.2fms >33ms=%d/%d draws=%d primitives=%d casts=%d updates/s=%.1f"%[role,n/duration,frames[ceili(.95*n)-1],frames[ceili(.99*n)-1],frames.back(),slow,n,calls/n,prims/n,casts,(snapshots-start_updates)/duration])
	if g.elapsed<=start_time or (role=="guest" and snapshots==start_updates):
		push_error("No match progress during sample")
	print("BENCH ",role," game seconds=",g.elapsed-start_time," final scale=",root.scaling_3d_scale," shadow range=",g.fx.sun.directional_shadow_max_distance)
	await capture(role)
	if role!="solo" and "--map" in args:
		key(KEY_TAB,true)
		for i in 5:await process_frame
		await capture("city-map")
		key(KEY_TAB,false)
		physics_frame.disconnect(rehearse)
		tap(KEY_ESCAPE)
		for i in 5:await process_frame
		await capture("options")
		tap(KEY_ESCAPE)
	if role=="host" and "--sunset" in args:
		# Stage a late ring only after the measured frames and daylight image.
		g.elapsed=211.
		for i in 20:await process_frame
		await capture("sunset")
	if role!="solo":g.leave_lan()
	quit()
