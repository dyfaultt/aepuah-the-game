extends SceneTree
## Run two processes: -- --host and -- --client (isolated loopback port38686).
## Add --render to either process for actual-peer arrival/flood screenshots.
const Controls=preload("res://lan_input.gd")
var game
var hosting:=false
var render_images:=false
var camera_review:=false
var checks:=0
var failures:Array=[]

func _initialize():call_deferred("run")

func expect(ok:bool,why:String):
	checks+=1
	if not ok:failures.append(why);push_error(why)

func key(code:int):
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=true
	game._input(event)
	event.pressed=false
	game._input(event)

func click():
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=game.get_viewport().get_visible_rect().size*.5
	event.pressed=true
	game._input(event)
	event.pressed=false
	game._input(event)

func photo(label:String):
	if not render_images:return
	if camera_review and label not in ["arrival","flood"]:return
	var directory:=ProjectSettings.globalize_path("res://../build/lan-apocalypse-review")
	DirAccess.make_dir_recursive_absolute(directory)
	await RenderingServer.frame_post_draw
	var path:=directory+"/"+("host-" if hosting else "guest-")+label+".png"
	game.get_viewport().get_texture().get_image().save_png(path)
	print("LAN_CAPTURE ",path)

func timeout():
	print("LAN APOCALYPSE TIMEOUT host=",hosting," checks=",checks," mode=",game.mode," network=",game.lan.state," message=",game.lan.message," phase=",game.apocalypse.phase," age=",game.apocalypse.age)
	quit(1)

func run():
	hosting="--host" in OS.get_cmdline_user_args()
	render_images="--render" in OS.get_cmdline_user_args()
	camera_review="--camera-review" in OS.get_cmdline_user_args()
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.test=false
	create_timer(70.).timeout.connect(timeout)
	await physics_frame
	game.open_lan()
	game.lan._port=38686
	if hosting:
		game.lan.host(1)
		print("APOCALYPSE_HOST_LISTENING")
	else:game.lan.join_host("127.0.0.1",2)
	while game.lan.players.size()<2:await process_frame
	print("LAN_APOC_JOINED host=",hosting)
	game.lan.toggle_ready()
	while not game.lan_match or game.lan_match.countdown>0.:await physics_frame
	print("LAN_APOC_GO host=",hosting)
	var match_state=game.lan_match
	var actor=match_state.by_hero[2]
	var enemy=match_state.by_hero[1]
	expect(actor.number==1 and enemy.number==0,"partial roster uses actor index independent of hero")
	if hosting:
		actor.position=Vector3(20.,.12,15.)
		enemy.position=Vector3(23.,.12,15.)
		actor.charge=100.
		for fighter in game.fighters:
			fighter.velocity=Vector3.ZERO
			fighter.invul=0.
	else:
		while actor.charge<99.9:await physics_frame
		key(KEY_R)
	while game.apocalypse.phase!="arrival":await physics_frame
	print("LAN_APOC_ARRIVAL host=",hosting)
	var frozen_clock:float=game.elapsed
	var frozen_hp:float=enemy.hp
	var held_clock:=true
	var arrival_ult:float=actor.ult
	await photo("arrival")
	while game.apocalypse.phase=="arrival":
		if absf(game.elapsed-frozen_clock)>.035 or enemy.hp!=frozen_hp:held_clock=false
		await physics_frame
	expect(held_clock,"shared arrival freezes round clock and damage")
	expect(arrival_ult>=19.95 and actor.ult>19.85,"shared arrival preserves20s swarm")
	expect(game.apocalypse.phase=="swarm","both peers enter same swarm phase")
	if not hosting:
		while actor.casting>0. or game.apocalypse.age<.8:await physics_frame
		key(KEY_R)
	while game.apocalypse.phase!="warning":await physics_frame
	expect(actor.ult<20. and actor.ult>17.5,"recast uses remaining ultimate clock")
	await photo("warning")
	while game.apocalypse.phase!="flood":await physics_frame
	print("LAN_APOC_FLOOD host=",hosting)
	expect(is_equal_approx(game.apocalypse.water_height,1.1),"same waist-high flood on each peer")
	expect(actor.position.y>63. and game.apocalypse.caster==actor,"same airborne caster identity")
	await photo("flood")
	if camera_review:
		print("LAN CAMERA REVIEW host=",hosting," checks=",checks," failed ",failures)
		await create_timer(2. if hosting else .3).timeout
		game.lan.leave()
		quit(0 if failures.is_empty() else 1)
		return
	if not hosting:
		game.apocalypse_view.focus=Vector3(enemy.position.x,0.,enemy.position.z)
		game.apocalypse_view.cursor=Vector2(.5,.5)
		game.apocalypse_view.altitude=165.
		game.apocalypse_view.camera_step(0.)
		click()
		expect(game.apocalypse.strikes.is_empty(),"client click does not create local strike")
	while game.apocalypse.strikes.is_empty():await physics_frame
	var strike_id:int=game.apocalypse.strikes[0].id
	var struck_at:float=game.apocalypse.age
	expect(game.apocalypse.strikes[0].point.distance_to(enemy.position)<.3,"server projects client cursor onto target ground")
	var replay:=PackedFloat32Array()
	if not hosting:
		replay=match_state.local.sample(game,0.,false)
		if replay.size()==Controls.ACTION_SIZE:replay[Controls.MOTION_SIZE]=Controls.APOCALYPSE_STRIKE
		else:replay.append(Controls.APOCALYPSE_STRIKE)
		game.lan.send_controls(replay,true)
		game.lan.send_controls(replay,true)
	var saw_capture:=false
	while game.apocalypse.age<struck_at+1.35:
		if not game.apocalypse.captures.is_empty():saw_capture=true
		await physics_frame
	expect(saw_capture,"brief grab is shared")
	expect(game.apocalypse.army.size()==1 and enemy.alive,"strike creates one echo while player keeps character")
	expect(enemy.hp<=68.1 and enemy.hp>=60.,"bounded strike/crush damage replicated")
	expect(game.apocalypse.strikes.size()==1 and game.apocalypse.strikes[0].id==strike_id,"burst clicks respect host cooldown")
	if not hosting:
		game.lan.send_controls(replay,true)
		var hp:float=enemy.hp
		game.apocalypse.advance(4.)
		expect(enemy.hp==hp,"client controller cannot apply flood or damage")
		key(KEY_ESCAPE)
		var elapsed:float=game.elapsed
		await create_timer(.25).timeout
		expect(match_state.menu_open and game.mode=="game" and game.elapsed>elapsed+.1,"client menu does not pause host")
		key(KEY_ESCAPE)
	await photo("echo")
	while game.apocalypse.age<struck_at+2.5:await physics_frame
	expect(game.apocalypse.strikes.is_empty(),"old reliable click cannot replay after cooldown")
	while game.apocalypse.age<struck_at+9.5:await physics_frame
	expect(game.apocalypse.army.is_empty() and enemy.alive,"weak echo expires after8s without eliminating player")
	expect(enemy.hp>35.,"flood and weak army keep damage bounded")
	while game.apocalypse.phase!="idle":await physics_frame
	expect(game.apocalypse.army.is_empty() and game.apocalypse.captures.is_empty() and game.apocalypse.water_height==0.,"authoritative end clears flood/grabs/army")
	expect(actor.position.y<1.,"caster returns to ground on both peers")
	expect(not game.apocalypse_view.input_locked(),"normal controls resume on both peers")
	await photo("cleanup")
	print("LAN APOCALYPSE PEER host=",hosting," checks=",checks," hp=",enemy.hp," elapsed=",game.elapsed," failed ",failures)
	await create_timer(.6 if hosting else .2).timeout
	game.lan.leave()
	quit(0 if failures.is_empty() else 1)
