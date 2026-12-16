extends SceneTree
## Exercise the active fighter, rendered pose mixer, hands and feet in the
## quad. Run with Godot --path game --headless --fixed-fps 60 --script
## ../tools/dylan_pose_test.gd. Add -- --detail to inspect fast transitions.
var g
var p
var r
var detail:=false
var checks:=0
var failures:=[]

func _initialize():call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok and what not in failures:
		failures.append(what)
		push_error(what)

func reset(yaw:float):
	g.end_web_hold()
	p._reset_state()
	p.position=g.campus.position+Vector3(0,.06,24.)
	p.rotation.y=yaw
	p.facing=-p.basis.z
	p.walk=Vector3.ZERO
	g.pitch=.48
	g.yaw=yaw
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.web_aim.reset()
	g.survey_step(21)
	g.camera_step(0.)

func release_after(frames:int):
	reset(-.33)
	var key:=InputEventKey.new()
	key.physical_keycode=KEY_Q
	for down in [true,false]:
		key.pressed=down
		g.survey=false
		g._input(key)
		g.survey=true
		if down:g.survey_step(frames)
	check(p.web_coast and p.swing<=0. and not p.is_on_floor(),"release a caught web with Q")

func release_tricks():
	var cube:Node3D=r._cube
	check(is_instance_valid(cube) and cube.get_child_count()==3,"three puzzle layers")
	if not is_instance_valid(cube) or cube.get_child_count()!=3:return
	# Release near the bottom of the arc. A skim should neither show a
	# trick nor advance the sequence for the next high release.
	release_after(85)
	g.survey_step(10)
	g.update_hud()
	check(r._dylan.trick<0 and not cube.visible and not g.hud.data.has("quip"),"low release stays clear")
	for variant in 4:
		release_after(120)
		g.survey_step(23)
		check(r._dylan.trick==variant,"wrong release trick "+str(variant))
		var entry:Basis=r.body.basis
		var top:float=cube.get_child(2).rotation.y
		var bottom:float=cube.get_child(0).rotation.y
		g.survey_step(11)
		g.update_hud()
		var bubble:Dictionary=g.hud.data.get("quip",{})
		check(bubble.get("text","")==r._dylan.QUIPS[variant] and bubble.get("mouth",Vector2.INF).is_finite()
			and bubble.get("anchor",Vector2.INF).is_finite(),"missing release quip "+str(variant))
		check(cube.visible==(variant==3),"cube only appears for the puzzle")
		match variant:
			0:check(entry.y.z>.8 and r.body.basis.y.y<-.85,"back flip")
			1:check(entry.y.z<-.8 and r.body.basis.y.y<-.85,"front flip")
			2:check(entry.z.x<-.8 and r.body.basis.z.z<-.85 and r.body.basis.y.y>0.,"upright spin")
			3:
				var palms:Vector3=(r.limb_global("hand_l")+r.limb_global("hand_r"))*.5
				check(cube.global_position.distance_to(palms)<.04,"puzzle stays between the hands")
				g.survey_step(11)
				check(angle_difference(top,cube.get_child(2).rotation.y)>1.
					and angle_difference(bottom,cube.get_child(0).rotation.y)<-1.,"opposite puzzle turns")
				p.request_dash(Vector3.RIGHT)
				g.survey_step(1)
				g.update_hud()
				check(p.air_dash and r._dylan.trick<0 and not cube.visible and not g.hud.data.has("quip"),"dash cancels puzzle")
		g.survey_step(72)
		g.update_hud()
		check(p.is_on_floor() and r._dylan.trick<0 and not cube.visible and not g.hud.data.has("quip"),"clean release landing")

func line(yaw:float,hold:int):
	reset(yaw)
	p.cast(0)
	g.survey_step(1)
	check(p.swing>0.,"valid web target")
	var side:int=r._web_hand
	var last:Vector3=p.to_local(r.hand_global())
	var from:Quaternion=r.body.quaternion
	var shoulder:Quaternion=r._bones[r.ARM+side].quaternion
	var yaw_last:float=p.rotation.y
	var fastest:=Vector4.ZERO
	var head_clearance:=INF
	var minimum:=INF
	var maximum:=-INF
	var seen_brace:=false
	var seen_flight:=false
	var samples:=0
	for i in range(1,hold):
		g.survey_step(1)
		var hand:Vector3=p.to_local(r.hand_global())
		var arm:Quaternion=r._bones[r.ARM+side].quaternion
		var head:Vector3=p.to_local(r.joints.Head.to_global(Vector3(0.,.18,0.)))
		var shoulder_gap:=absf(angle_difference(yaw_last,p.rotation.y))
		var step:=Vector4(hand.distance_to(last),from.angle_to(r.body.quaternion),shoulder.angle_to(arm),shoulder_gap)
		var a:Vector3=r.limb_global("foot_l")
		var b:Vector3=r.limb_global("foot_r")
		if i>8:
			head_clearance=minf(head_clearance,hand.distance_to(head))
			for n in 4:fastest[n]=maxf(fastest[n],step[n])
			if detail and (step.x>.15 or step.y>.2 or step.z>.5 or step.w>.24):
				print(i," change ",step," speed ",p.velocity.length()," anchor ",r.web_direction.normalized(), " bracing ",r._dylan.brace)
			check(r._web_hand==side and r._motion.key=="swing","switched hand or motion while held")
			check(r.body.transform.is_finite() and hand.is_finite() and a.is_finite() and b.is_finite(),"invalid transform")
		if p.web.caught and not seen_flight:
			seen_flight=true
			var shoulder_pos:Vector3=r._bones[r.ARM+side].global_position
			var extended:Vector3=r.hand_global()-shoulder_pos
			check(extended.length()>.48 and extended.normalized().dot((p.anchor-shoulder_pos).normalized())>.82,"delayed shoulder reach")
		if detail and i%20==0:print("trace ",i," ",p.position," ",p.velocity," ",p.anchor," t ",p.web.tension)
		if p.web.tension>.3 and p.velocity.y>3.:
			maximum=maxf(maximum,minf(a.y,b.y)-p.position.y)
			samples+=1
		if i>20 and p.velocity.y< -2.:
			minimum=minf(minimum,minf(a.y,b.y)-p.position.y)
		if r._dylan.brace>.88:seen_brace=true
		from=r.body.quaternion
		last=hand
		shoulder=arm
		yaw_last=p.rotation.y
	print("SWING hand ",side," fastest (grip, hip, arm, yaw) ",fastest," head distance ",head_clearance," low/high ",minimum," ",maximum," brace ",seen_brace)
	check(seen_flight and minimum<.6,"no descending line")
	check(samples>0 and maximum>.45,"insufficient upswing extension")
	check(head_clearance>.215,"grip through head")
	check(fastest.y<.36 and fastest.z<.85,"arm or hip discontinuity")
	p.release_web()
	var landed:=false
	for i in 200:
		g.survey_step(1)
		if p.is_on_floor():
			if not landed and r._motion.key=="landing":
				check(absf(r._floor_offset(false))<.13,"missed foot contact")
			landed=true
			if r._motion.key=="idle" or r._motion.key=="run":break
	check(landed and not r._dylan._coasting,"landing failed to exit")
	return side

func gainer():
	reset(0.)
	g.pitch=-.045
	p.walk=Vector3.FORWARD
	p.jump()
	g.survey_step(20)
	p.jump()
	g.survey_step(10)
	check(r._motion.key=="gainer" and r.body.basis.y.z>.3,"gainer starts backward")
	check(g.fx.afterimages.slots[0].count>=2,"gainer trail missing")
	g.survey_step(17)
	g.update_hud()
	var hand:MeshInstance3D=r.joints.ForeR
	var head:MeshInstance3D=r.joints.Head
	var to_camera:Vector3=head.global_position.direction_to(g.cam.global_position)
	check(r.body.basis.y.y<-.9 and -head.global_basis.z.dot(to_camera)>.85,"spot camera while inverted")
	check(hand.find_blend_shape_by_name("Peace")==1 and hand.get_blend_shape_value(1)>.99,"missing peace sign")
	check(head.get_instance_shader_parameter(&"blink")<-.9,"wink at apex")
	check(g.hud.data.has("quip") and g.hud.data.quip.mouth.is_finite(),"projected comic bubble")
	g.first_person=true
	g.camera_step(0.)
	g.update_hud()
	check(not g.hud.data.has("quip"),"first person hides callout")
	g.first_person=false
	p.evade(Vector3.LEFT)
	g.survey_step(1)
	g.update_hud()
	check(p.gainer_time==0. and hand.get_blend_shape_value(1)==0. and head.get_instance_shader_parameter(&"blink")==0.,"interrupted gainer clears pose")
	check(not g.hud.data.has("quip"),"air dash cancels bubble")

func combat():
	reset(0.)
	var target=g.fighters[1]
	target.spawn_delay=0.
	target.invul=0.
	target.position=p.position+Vector3.FORWARD*1.32
	target.next_think=100.
	g.survey_step(5)
	var y:=Vector3.ZERO
	var gap:=INF
	var hit:=false
	var launched:=false
	p.cast(1)
	for i in 40:
		g.survey_step(1)
		if r._motion.key=="uppercut":
			var h:Vector3=p.to_local(r.hand_global())
			if i<8:y.x=maxf(y.x,1.3-h.y)
			if not hit and target.duel.launched>0.:
				hit=true
				gap=r.hand_global().distance_to(target.position+Vector3.UP*1.56)
				y.y=h.y
			y.z=maxf(y.z,h.y)
		if target.model._motion.key=="launched":launched=true
	print("UPPERCUT windup, strike, follow ",y," distance to target ",gap)
	check(y.x>.31 and y.y>1.35 and y.y<1.85 and y.z>1.91,"missed uppercut path")
	check(gap<.31 and launched,"missed target or no launch reaction")
	check(r._motion.key!="uppercut","failed to recover")
	p.jump()
	g.survey_step(13)
	p.cast(1)
	var raised:=-INF
	var driven:=INF
	var slammed:=false
	for i in 62:
		g.survey_step(1)
		if r._motion.key=="stomp":
			var foot:float=p.to_local(r.limb_global("foot_r")).y
			raised=maxf(raised,foot)
			driven=minf(driven,foot)
		if r._motion.key=="impact":slammed=true
	print("STOMP heel min/max ",driven," ",raised)
	check(slammed and raised-driven>.46,"missing stomp chamber or landing")
	check(r._motion.key!="impact","stuck in recovery")

func settled_hold():
	# Replay an identical, fully settled hold through the real mixer. The
	# wrist should remain stable while the weight shifts from leg to leg.
	for hz in [30,60,120]:
		r.setup(0)
		r.breath=0.
		r.web_direction=Vector3(0,5.,0.)
		r.vertical_speed=0.
		r.step_vec=Vector3.ZERO
		p.swing=4.
		p.web.flight_time=.075
		p.web.tension=.42
		p.web.acceleration=Vector3.ZERO
		p.web.clearance=3.
		p.rope_length=5.
		var low:=INF
		var high:=-INF
		var reach:=0.
		var first:=Vector3.ZERO
		for i in range(4*hz):
			r.pose(1./hz,0.,false,"swing",1.)
			if i<hz:continue
			if i==hz:first=r.hand_global()
			var knee:float=r.joints.ShinL.global_position.y
			low=minf(low,knee)
			high=maxf(high,knee)
			reach=maxf(reach,r.hand_global().distance_to(first))
		print("SETTLED ",hz," Hz knee range ",high-low," wrist range ",reach)
		check(high-low>.025 and high-low<.16 and reach<.14,"settled hold rigidity or excessive wrist drift")
		p.release_web()

func run():
	seed(7355)
	detail="--detail" in OS.get_cmdline_user_args()
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	r=p.model
	for actor in g.fighters:
		if actor!=p:actor.spawn_delay=100.
	await physics_frame
	release_tricks()
	var right=line(-.33,420)
	var left=line(.55,208)
	line(.4,172)
	check(left!=right,"both shoulders must be available")
	gainer()
	combat()
	settled_hold()
	g.queue_free()
	await process_frame
	print("DYLAN POSE CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
