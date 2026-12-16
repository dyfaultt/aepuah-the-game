extends SceneTree
## First swings from the practice roster. No camera yaw or target coordinates.
## Change only pitch, walk straight ahead, vary when Q/LB is pressed.
## Pass -- --extended for forty additional street layouts.
const SHOTS:=[[0,-.06],[15,.02],[30,.08],[45,-.02]]
var g
var p
var errors:=[]
var checks:=0
var wins:=0
var across:=0
var quick:=0
var worst:=0

func _initialize():call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func send(key:int,down:=true,pad:=false):
	var e
	if pad:
		e=InputEventJoypadButton.new()
		e.button_index=key
	else:
		e=InputEventKey.new()
		e.physical_keycode=key
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true

func attempt(delay:int,pitch:float,pad:bool):
	var id:int=g.campus.layout_id
	var tag:="map %d hold +%df pitch %.2f"%[id,delay,pitch]
	var roof:Transform3D=g.swing_practice.roof
	var local:=roof.affine_inverse()
	var start:Vector3=p.position
	check(p.is_on_floor() and start.y>12.,tag+" rooftop")
	var initial:float=g.pitch
	var hold:int=JOY_BUTTON_LEFT_SHOULDER if pad else KEY_Q
	var jump:int=JOY_BUTTON_A if pad else KEY_SPACE
	var fired:=-1
	var caught:=-1
	var source:=Vector3.INF
	var latched:=Vector3.INF
	var landed:=false
	var first:= -1
	var lowest:=INF
	var fastest:=0.
	var sampled:=false
	var progress:=0.
	send(jump,true,pad)
	for frame in 168:
		if frame==5:send(jump,false,pad)
		g.pitch=lerpf(initial,pitch,smoothstep(0.,25.,frame))
		p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
		p.walk=p.facing
		if frame==delay:send(hold,true,pad)
		g.survey_step(1)
		if g.web_target.is_finite() and first<0:first=frame
		if p.swing>0.:
			if fired<0:
				fired=frame
				source=local*p.anchor
				check(g.web_target==p.anchor,tag+" shot matches reticle")
			if caught<0 and p.web.caught:
				caught=frame
				latched=local*p.position
				sampled=g.web_aim._clear(g,p.model.hand_global(),p.anchor)
		if frame>5 and p.is_on_floor():
			landed=true
			break
		if caught>=0:
			lowest=minf(lowest,p.position.y)
			fastest=maxf(fastest,p.velocity.length())
			progress=maxf(progress,(local*p.position).z)
			if frame-caught>=82:break
	send(hold,false,pad)
	var reached:=caught>=0 and not landed
	var span:float=source.z-g.swing_practice.SPAWN.z if reached else 0.
	var wait_ticks:=caught-delay if reached else 999
	if reached:
		wins+=1
		worst=maxi(worst,wait_ticks)
		if wait_ticks<=27:quick+=1
		if source.z>g.campus.neighborhood.SETBACK:across+=1
	print("LAUNCH ",tag," lock ",first," shot ",fired," caught ",caught," wait ",wait_ticks," anchor ",source," latch ",latched," span %.1f low %.1f peak %.1f sight "%[span,lowest,fastest],sampled," landed ",landed)
	check(reached,tag+" held launch stays airborne")
	check(progress>12. and fastest>15.,tag+" clears the roof and builds speed")
	check(wait_ticks<=27 and source.z>g.campus.neighborhood.SETBACK,tag+" prompt catch across the street")
	check(caught>=0 and sampled,tag+" visible attachment")
	check(p.stats.casts==1 and p.swing==0. and p.web_coast,tag+" single shot and release")

func run():
	var extended:bool="--extended" in OS.get_cmdline_user_args()
	var maps:=40 if extended else 12
	seed(170119 if extended else 7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	await physics_frame
	var ids:=[]
	for i in maps:
		for j in SHOTS.size():
			var pad:bool=(i+j)%2==1
			send(JOY_BUTTON_X if pad else KEY_P,true,pad)
			p=g.player
			g.survey_step(12)
			if j==0:
				ids.append(g.campus.layout_id)
				print("ROOF ",g.swing_practice.roof," yaw ",g.yaw)
			attempt(SHOTS[j][0],SHOTS[j][1],pad)
		send(KEY_ESCAPE)
		send(KEY_M)
		await process_frame
	print("PRACTICE LAUNCH checks ",checks," wins ",wins,"/",maps*SHOTS.size()," across ",across," quick ",quick," worst wait ",worst," ids ",ids," failures ",errors.size())
	print("PRACTICE LAUNCH CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
