extends SceneTree
## Replay X → flight → Enter, boost and fire three volleys in Combo Lab.
## --path game --fixed-fps 60 --write-movie /tmp/flight.avi --script
## ../tools/vibe_reel.gd or substitute -- --stills /tmp/flight-frames.
## Add --hacks after the argument separator for three Quick Hacks trials.
const FPS := 60
var g
var player
var rival
var frames := ""
var captured := {}
const IGNITION := 106
const STILLS := {18:"before",74:"typing",96:"command",121:"assemble",138:"pilot",150:"visor",161:"lift",205:"hover",267:"salvo",277:"arc",287:"lock",330:"soar",402:"boost",477:"volley",571:"above",675:"bank",738:"strike",835:"land",882:"off",940:"after"}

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
	if n==24:press(KEY_X)
	for i in 6:
		if n==44+i*9:press("FLIGHT".unicode_at(i))
	if n==IGNITION:press(KEY_ENTER)
	if n<IGNITION:return
	var t:=float(n-IGNITION)/FPS
	player.want_run=t>=3.95 and t<4.32
	player.mantle.held=(t>=1.52 and t<2.13) or (t>=7.76 and t<8.18)
	player.suit_down=(t>=6.92 and t<7.44) or (t>=10.43 and t<11.16)
	var forward:Vector3=player.flat(rival.position-player.position).normalized()
	var side:=forward.cross(Vector3.UP)
	var heading:=atan2(-forward.x,-forward.z)
	g.yaw=lerp_angle(g.yaw,heading+.065,1.-exp(-7.*minf(t,1.)/FPS))
	var slope:float=atan2(player.position.y-rival.position.y,player.position.distance_to(rival.position)+2.)
	g.pitch=lerpf(g.pitch,.04-slope,1.-exp(-7./FPS))
	player.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	player.walk=Vector3.ZERO
	if t>2.78 and t<4.32:player.walk=-forward*(1. if player.want_run else .29)
	elif t>4.6 and t<5.62:player.walk=side*.68
	elif t>6.6 and t<7.62:player.walk=-side*.73
	elif t>=8.45 and t<11.24:
		player.want_run=true
		player.walk=forward*clampf((player.flat(rival.position-player.position).length()-3.1)*.36,0.,1.)
	if n in [257,468,605]:press(KEY_F)
	if n==791:player.strike()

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
	g.combo_practice.distant=true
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
	print("Captured ",end," frames, volleys ",fired,", altitude ",peak,", cooldown ",player.vibe.suit.cooldown)
	var valid:bool=fired==3 and peak>3. and not player.vibe.suit.active and player.vibe.suit.cooldown>0.
	if hacking:
		results.append([roundi(player.hp),roundi(rival.hp)])
		print("Quick Hacks trial HP ",results)
		valid=results==[[76,88],[100,64],[100,76]]
	g.fx.music.stop()
	g.queue_free()
	await process_frame
	quit(0 if valid else 1)
