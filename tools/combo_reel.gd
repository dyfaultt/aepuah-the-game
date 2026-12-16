extends SceneTree
## Record the live practice controls with 60 Hz game physics and a 30 fps movie.
## --fixed-fps 30 --write-movie [fresh dir]/round.png --script ../tools/combo_reel.gd
## Assemble with tools/encode-reel.swift [dir] [new mp4 path] --trim-scene.
## Optional -- --probe prints the projected target position for framing checks.
var g
var p
var t
var lab
var probe:=false
var ok:=true
const STEP:=1./60.
const FRAMES:=[90,96,110,212]
func _initialize():call_deferred("record")

func send(event:InputEvent):
	g.survey=false
	g._input(event)
	g.survey=true

func key(code:int,pressed:=true):
	var e:=InputEventKey.new()
	e.physical_keycode=code
	e.pressed=pressed
	send(e)

func click(pressed:bool):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=pressed
	send(e)

func look(yaw:float,pitch:float):
	var e:=InputEventMouseMotion.new()
	e.relative=Vector2((g.yaw-yaw)/.0032,(g.pitch-pitch)/.0028)
	send(e)

func step():
	g.drive(STEP)
	g.survey_step(1)
	g.update_hud()

func scene(index:int):
	var chase:=index==3
	if index in [1,2]:key(KEY_C)
	if chase:
		key(KEY_C)
		key(KEY_C)
		key(KEY_T)
	var attack:=false
	var jab:=-1
	var launch:=-1
	var air_hits:=0
	var last_hits:=0
	var resets:=0
	var name:String=lab.TIMINGS[g.combo_preset]
	for tick in FRAMES[index]*2:
		await physics_frame
		# Two simulation steps per rendered frame at normal speed. One in
		# the replay, keeping movement and impact timing at the same delta.
		if chase and tick%2==1:continue
		var n:int=tick/2 if chase else tick
		if chase:
			if n==29:key(KEY_Q)
			if n==31:key(KEY_Q,false)
			if not attack and p.duel.active and p.position.distance_to(t.position)<4.:
				click(true)
				attack=true
			if jab>=0 and n==jab+1:
				key(KEY_F)
				key(KEY_F,false)
			if launch>=0:
				var age:=n-launch
				if age==1:
					key(KEY_SPACE)
					key(KEY_SPACE,false)
				# Track the rise and rotate the player's view enough to see
				# both fighters during the chase.
				var tilt:=.31*smoothstep(0.,12.,age)-.26*smoothstep(15.,39.,age)-.09*smoothstep(64.,94.,age)
				look(.63*smoothstep(0.,37.,age)-.45*smoothstep(84.,130.,age),tilt)
			if n>=FRAMES[index]-19:g.fx.music.volume_db=lerpf(-21.,-53.,smoothstep(FRAMES[index]-19.,FRAMES[index]-1.,n))
		else:
			look((.23+.12*index)*smoothstep(2.,72.,n),-.065)
			if n==32:click(true)
		step()
		if launch<0 and t.duel.launched>0.:launch=n
		resets=maxi(resets,t.hit_chain.refreshes)
		var hit:bool=p.stats.hits>last_hits
		if hit:
			if jab<0:jab=n
			last_hits=p.stats.hits
			if t.position.y>.4 and p.position.y>.4:air_hits+=1
		if probe and (hit or (chase and n%5==0)):
			print("FRAME ",index,"/",n," hit ",p.stats.hits," chain ",t.hit_chain.hits," heights ",snappedf(p.position.y,.01),"/",snappedf(t.position.y,.01)," head ",g.cam.unproject_position(t.position+Vector3.UP*t.bar_height)," feet ",g.cam.unproject_position(p.position))
	click(false)
	print("COMBO REEL ",name," chase=",chase," damage=",p.stats.damage," best=",lab.best," hits=",p.stats.hits," air=",air_hits," refreshes=",resets," counter=",lab.replied)
	if chase:ok=ok and name=="STANDARD" and launch>=0 and resets==1 and air_hits>=2 and lab.best>=4
	else:ok=ok and g.combo_preset==index and lab.best==[1,3,4][index] and lab.replied

func record():
	probe="--probe" in OS.get_cmdline_user_args()
	seed(3754)
	# Leave headroom for simultaneous counter and impact sounds in AAC.
	AudioServer.set_bus_volume_db(0,-4.)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	for node in [g.fx,g.fx.action_fx,g.fx.afterimages]:node.set_physics_process(false)
	for channel in g.fx.pool:channel.stop()
	g.combo_preset=0
	key(KEY_C)
	key(KEY_T)
	p=g.player
	t=g.fighters[1]
	lab=g.combo_practice
	await process_frame
	for i in FRAMES.size():await scene(i)
	g.fx.music.stop()
	g.queue_free()
	await process_frame
	quit(0 if ok else 1)
