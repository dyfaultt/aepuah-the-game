extends SceneTree
## Run in the native scene with the regular camera, collisions, input and HUD.
## Add -- --photos for rendered checkpoints in /private/tmp.
var g
var p
var errors:=[]
var checks:=0
var photos:=false

func _initialize():call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func button(down:bool,pad:=false):
	var e
	if pad:
		e=InputEventJoypadButton.new()
		e.button_index=JOY_BUTTON_LEFT_SHOULDER
	else:
		e=InputEventKey.new()
		e.physical_keycode=KEY_Q
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true

func stance(yaw:float,pitch:float,z:=24.):
	g.end_web_hold()
	p._reset_state()
	p.position=g.campus.position+Vector3(0,.06,z)
	p.rotation.y=yaw
	p.facing=-p.basis.z
	g.yaw=yaw
	g.pitch=pitch
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.web_aim.reset()
	g.survey_step(5)
	g.camera_step(0.)
	g.update_hud()

func photo(label:String):
	if photos:await g.snap("web-"+label)

func run():
	seed(7355)
	photos="--photos" in OS.get_cmdline_user_args()
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	for actor in g.fighters:
		if actor!=p:actor.spawn_delay=100.
	await physics_frame
	stance(0.,-.024)
	check(g.web_target.is_finite() and g.web_target in g.campus.swing_points,"nearby lamp snaps off center")
	check(g.hud.data.has("web_point") and g.hud.data.web_point.distance_to(g.hud.CENTER)>50.,"reticle moves away from camera dot")
	var lamp:Vector3=g.web_target
	g.yaw+=.01
	g.camera_step(0.)
	check(lamp==g.web_target,"stable lock during small look adjustments")
	await photo("snap")
	# The moving entrance door is ineligible. Aim at the fixed lintel.
	stance(0.,.22,-10.)
	var facade:Vector3=g.web_target
	check(facade.is_finite() and g.hud.data.web_point.distance_to(g.hud.CENTER)<1.,"precise building hit")
	g.pitch=.39
	g.camera_step(0.)
	check(g.web_target.is_finite() and g.web_target.y>facade.y+2.,"pitch picks a higher contact")
	button(true,true)
	check(p.swing>0. and p.anchor==g.web_target,"LB fires at the indicated surface")
	g.survey_step(23)
	check(p.position.y>1. and p.web.caught,"ground launch when web lands")
	button(false,true)
	check(p.swing==0. and p.web_coast,"LB releases into free flight")

	stance(.4,.48)
	var left:Vector3=g.web_target
	check(left.x<g.campus.position.x,"left palm")
	stance(-.33,.48)
	var right:Vector3=g.web_target
	check(right.x>g.campus.position.x and right.y>9. and right.is_finite(),"right palm crown")
	check(not g.web_aim.valid(g,p,left),"reject a point outside the aim cone")
	check(not g.web_aim.valid(g,p,right+Vector3.UP*31.),"range check")
	check(not g.web_aim.valid(g,p,p.position+Vector3.FORWARD*4.),"ground cannot hold a web")
	# A narrow blocker can hide the line from the chest even while the
	# shoulder camera still sees the target. Never shoot through it.
	var wall:=StaticBody3D.new()
	var shape:=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(.32,.35,.32)
	wall.add_child(shape)
	g.add_child(wall)
	wall.position=(p.position+p.web.CHEST).lerp(right,.15)
	wall.force_update_transform()
	check(not g.web_aim.valid(g,p,right),"clear camera but blocked player")
	check(g.web_aim.target(g,p)!=right,"obstructed point drops out of aim assist")
	wall.free()
	g.camera_step(0.)
	check(g.web_target==right,"reacquires after obstruction clears")
	await photo("aim")
	var start:Vector3=p.position
	var heading:Vector3=p.flat(right-start).normalized()
	button(true)
	g.survey_step(3)
	check(p.swing>0. and p.webs==0 and p.anchor==right and p.stats.casts==1,"Q consumes one charge at displayed point")
	check(not p.web.caught and p.rope.visible and p.rope.basis.z.length()<start.distance_to(right)*.7,"outbound strand travels to target")
	await photo("fire")
	g.survey_step(14)
	check(p.web.caught and (p.rope.position-p.rope.basis.z*.5).distance_to(right)<.01,"web tip and reticle coincide")
	check((p.rope.position+p.rope.basis.z*.5).distance_to(p.model.hand_global())<.01,"strand starts at hand")
	check((p.position-start).dot(heading)>1. and p.velocity.dot(heading)>9.,"accelerates toward chosen object")
	await photo("catch")
	g.survey_step(19)
	await photo("launch")
	g.yaw+=.6
	g.pitch=.08
	g.survey_step(15)
	button(true)
	p.jump()
	check(p.anchor==right and p.swing>0. and p.stats.casts==1,"camera movement, jump and repeated presses keep the anchor")
	g.yaw=-.33
	g.survey_step(28)
	check(p.velocity.y<0. and p.velocity.dot(heading)>12.,"gains speed on descent")
	await photo("low")
	g.survey_step(24)
	check(p.swing>1.5 and p.velocity.y>3. and (p.position-right).dot(heading)>2.,"passes underneath and climbs past old timeout")
	await photo("rise")
	var before:Vector3=p.velocity
	button(false)
	check(p.swing==0. and p.velocity.is_equal_approx(before),"release preserves the full tangent")
	g.survey_step(6)
	check(p.velocity.y<before.y-1.9 and p.flat(p.velocity).length()>.96*p.flat(before).length(),"gravity and forward momentum after release")
	g.survey_step(13)
	await photo("coast")
	stance(-.33,.48)
	button(true,true)
	var reverse:=false
	var stretch:=0.
	var finite:=true
	for i in 480:
		g.survey_step(1)
		if i>150 and p.velocity.dot(heading)<-4.:reverse=true
		if p.web.caught:stretch=maxf(stretch,(p.position+p.web.CHEST).distance_to(right)-p.rope_length)
		finite=finite and p.position.is_finite() and p.velocity.length()<29.
	check(finite and stretch<.08 and reverse,"rope remains bounded and swings back")
	check(p.swing>7.9 and p.anchor==right and p.webs==1 and p.stats.casts==1,"LB stays attached through a full recharge")
	g.set_mode("pause")
	button(false,true)
	check(p.swing==0. and g.web_buttons==0,"button release in pause")
	g.set_mode("game")
	stance(0.,-.91)
	button(true)
	g.survey_step(7)
	check(not g.web_target.is_finite() and p.swing==0. and p.cds[0]==0. and p.webs==1,"no phantom anchor or charge on a miss")
	g.yaw=-.33
	g.pitch=.48
	g.survey_step(2)
	check(p.swing>0. and p.stats.casts==1,"holding through a miss acquires the first valid point")
	button(false)
	g.survey_step(13)
	check(p.swing==0. and not p.web.caught and p.is_on_floor(),"letting go during the shot prevents a late tug")
	stance(-.33,.48)
	p.strike()
	button(true)
	check(p.web_committed() and p.stats.casts==0,"shot buffered behind melee")
	button(false)
	g.survey_step(45)
	check(not p.web_committed() and p.stats.casts==0 and p.webs==1,"release cancels a buffered shot without spending it")
	stance(0.,.24,-3.)
	p.gear.passives["stick"]=true
	g.camera_step(0.)
	var extended:Vector3=g.web_target
	check(extended.is_finite() and extended.distance_to(p.position)>26.,"reach bonus extends the camera ray")
	p.gear.passives.erase("stick")
	check(not g.web_aim.valid(g,p,extended),"loss of range bonus invalidates stale target")
	stance(-.33,.48)
	button(true)
	g.survey_step(54)
	var falling:Vector3=p.velocity
	button(false)
	check(falling.y<0. and p.velocity.is_equal_approx(falling),"no upward boost on a descending release")
	var lateral:=[]
	for sign_ in [-1.,1.]:
		stance(-.33,.48)
		button(true)
		g.survey_step(17)
		var side:=heading.cross(Vector3.UP)
		p.walk=side*sign_
		g.survey_step(20)
		lateral.append(p.velocity.dot(side))
		button(false)
	check(lateral[1]>lateral[0]+4.,"steering changes the arc")
	print("WEB CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
