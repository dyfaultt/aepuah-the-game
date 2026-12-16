extends SceneTree
## Replay R, E, aimed flight, a drop, Quick Hacks and volleys in Combo Lab.
## --path game --fixed-fps 60 --write-movie /tmp/flight.avi --script
## ../tools/vibe_reel.gd or substitute -- --stills /tmp/flight-frames.
## Add --hacks after the argument separator for three Quick Hacks trials.
const FPS := 60
var g
var player
var rival
var frames := ""
var captured := {}
const IGNITION := 40
const STILLS := {18:"before",62:"assembly",88:"armor",105:"visor",117:"ignition",141:"hover",
	181:"grip",244:"flight",305:"carry",346:"release",372:"drop",424:"lock",462:"hack",
	500:"salvo",621:"boost",715:"bank",824:"land",895:"off",940:"after"}
var carried := false
var dropped := false
var hacked := false

const HACK_STILLS:={15:"ready",74:"select",149:"drain",167:"heal",198:"after",291:"target",318:"corrupt",371:"pulse",493:"stack",659:"late",688:"done",785:"lock",805:"hit",812:"crash",840:"shatter",879:"finish"}
var results:=[]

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

func _action(n:int):
	if n==IGNITION:press(KEY_R)
	if n<IGNITION:return
	var suit=player.vibe.suit
	if n==159:press(KEY_E)
	if n==339:press(KEY_E)
	if suit.lift.target:carried=true
	elif carried and n>=339 and rival.position.y>2.:dropped=true
	var dir:Vector3=player.flat(rival.position-player.position)
	var pitch:=.49 if n<261 else -.06
	var heading:=0.
	if n>=261 and n<344:
		heading=.48
		pitch=-.68
	if n>=344:
		heading=atan2(-dir.x,-dir.z)+.12
		pitch=-atan2(player.position.y-rival.position.y,dir.length()+2.5)
	g.yaw=lerp_angle(g.yaw,heading,.057)
	g.pitch=lerpf(g.pitch,pitch if n>=182 else -.08,.067)
	player.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	suit.pitch=g.pitch
	player.walk=Vector3.ZERO
	player.want_run=n>=214 and n<251 or n>=571 and n<617
	if n>=183 and n<255:player.walk=player.facing
	if n>=274 and n<313:player.walk=player.facing.cross(Vector3.UP)*.56
	if n==385:press(KEY_F)
	if n==451:press(KEY_3)
	if player.vibe.hacks.effect==3:hacked=true
	if n in [487,606,738]:press(KEY_R)
	if n>=521 and n<620:player.walk=player.facing.cross(Vector3.UP)*.74
	if n>=651 and n<725:player.walk=player.facing*clampf((dir.length()-5.)*.3,0.,1.)
	player.suit_down=n>=727 and n<770

func _hacks(n:int):
	# Start below maximum to show how much actual health returns.
	if n==0:player.hp=64.
	if n in [228,712]:
		results.append([roundi(player.hp),roundi(rival.hp)])
		press(KEY_P)
	if n in [20,253,738]:press(KEY_F)
	if n==145:press(KEY_1)
	if n==303:press(KEY_2)
	if n==802:press(KEY_3)
	var forward:Vector3=player.flat(rival.position-player.position).normalized()
	var heading:=atan2(-forward.x,-forward.z)
	g.yaw=lerp_angle(g.yaw,heading+.066,1.-exp(-10./FPS))
	g.pitch=lerpf(g.pitch,-.055,1.-exp(-5./FPS))
	player.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	player.walk=Vector3.ZERO
	if n>308 and n<696:
		var phase:=float(n-309)/FPS
		player.walk=forward.cross(Vector3.UP)*.39*sin(phase*1.46)+forward*.35*cos(phase*1.17)
	elif n>714 and n<778:player.walk=forward*.84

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
	press(KEY_C)
	g.combo_practice.response=g.combo_practice.Response.STAND
	g.combo_practice.distant="--hacks" in args
	press(KEY_P)
	player=g.player
	rival=g.fighters[1]
	g.survey_step(12)
	g.update_hud()
	var fired:=0
	var peak:=0.
	var hacking:bool="--hacks" in args
	var end:=(15 if hacking else 16)*FPS
	var labels:=HACK_STILLS if hacking else STILLS
	for n in end:
		if hacking:_hacks(n)
		else:_action(n)
		g.survey_step(1)
		g.update_hud()
		var suit=player.vibe.suit
		if suit.active:fired=maxi(fired,suit.VOLLEYS-suit.volleys)
		peak=maxf(peak,player.position.y)
		if n>=end-50:g.fx.music.volume_db=lerpf(-13.,-54.,smoothstep(end-50.,end-1.,n))
		if frames.is_empty():await process_frame
		elif labels.has(n):
			var label:String=labels[n]
			captured[label]=n
			print(n," ",label," ",player.position," HP ",rival.hp," Dylan ",player.hp)
			if DisplayServer.get_name()!="headless":
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(frames.path_join(label+".png"))
	print("Captured ",end," frames, volleys ",fired,", altitude ",peak,", carry/drop/hack ",[carried,dropped,hacked])
	var valid:bool=fired==3 and peak>3. and not player.vibe.suit.active and carried and dropped and hacked
	if hacking:
		results.append([roundi(player.hp),roundi(rival.hp)])
		print("Quick Hacks trial HP ",results)
		valid=results==[[76,88],[100,64],[100,76]]
	g.fx.music.stop()
	g.queue_free()
	await process_frame
	quit(0 if valid else 1)
