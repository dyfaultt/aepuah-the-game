extends SceneTree
## One continuous Q tap → F during the dash → jump → F in pursuit.
## Godot --path game --script ../tools/duel_review.gd --write-movie /path/round.png --fixed-fps 30
## Add -- --side for a profile check at contact, or -- --probe for telemetry.
var g
var p
var t
func _initialize():call_deferred("run")

func key(code:int,down:bool):
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	g.survey=false
	g._input(event)
	g.survey=true

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	t=g.actor_pool[1]
	for b in g.fighters:
		if b!=p and b!=t:b.spawn_delay=99.
	p.position=g.campus.position+Vector3(0.,.05,24.)
	t.position=g.campus.position+Vector3(.96,.05,8.)
	t.facing=Vector3.BACK
	t.rotation.y=PI
	p.facing=Vector3.FORWARD
	p.rotation.y=0.
	g.yaw=0.
	g.pitch=-.011
	g.survey_step(12)
	var profile:bool="--side" in OS.get_cmdline_user_args()
	var probe:bool="--probe" in OS.get_cmdline_user_args()
	var lens:Camera3D
	if profile:
		# Keep the targeting camera untouched when inspecting from the side.
		lens=Camera3D.new()
		g.add_child(lens)
		lens.current=true
		lens.fov=47.
		g.hud.get_parent().hide()
	var queued:=false
	var launched:=-1
	for frame in 216:
		await physics_frame
		if frame==36:key(KEY_Q,true)
		if frame==40:key(KEY_Q,false)
		if p.duel.active and not queued and p.position.distance_to(t.position)<6.:
			key(KEY_F,true)
			key(KEY_F,false)
			queued=true
		if p.duel.pursuit>0. and launched<0:launched=frame
		if launched>=0:
			var dt:int=frame-launched
			if dt==3:
				key(KEY_SPACE,true)
				key(KEY_SPACE,false)
			if dt==49:
				key(KEY_F,true)
				key(KEY_F,false)
			# Follow the rising opponent with the same pitch control as play.
			g.pitch=-.011+.36*smoothstep(0.,18.,dt)-.50*smoothstep(33.,69.,dt)+.12*smoothstep(85.,109.,dt)
		g.survey_step(1)
		if probe:
			if frame%4==0 or frame in [launched,launched+1]:
				var hand:Vector3=p.model.limb_global("hand_r")
				print(frame," ",p.model.prior," gap ",snappedf(p.position.distance_to(t.position),.01)," y ",snappedf(p.position.y,.01)," / ",snappedf(t.position.y,.01)," speed ",snappedf(p.velocity.length(),.01)," HP ",t.hp," fist ",snappedf(hand.distance_to(t.position+Vector3.UP*1.53),.01)," mark ",g.cam.unproject_position(t.position+Vector3.UP*1.23))
		else:
			g.update_hud()
			if profile:
				var mid:Vector3=(p.position+t.position)*.5+Vector3.UP
				lens.position=mid+Vector3(3.8,.44,.19)*maxf(1.,p.position.distance_to(t.position)*.28)
				lens.look_at(mid,Vector3.UP)
		if frame==87 and not queued:push_error("missed combat lock")
	print("DUEL REVIEW launch frame ",launched," final HP ",t.hp)
	g.queue_free()
	await process_frame
	quit(0 if launched>=0 else 1)
