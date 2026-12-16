extends SceneTree
## Run --fixed-fps 60 --quit-after 2400. Exercise real movement ticks with
## a real Q press and release at each catch. --trace prints the ray survey.
var g
var p
var errors:=[]
var checks:=0

func _initialize():call_deferred("run")
func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func press(down:bool):
	var e:=InputEventKey.new()
	e.physical_keycode=KEY_Q
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true

func sample(dt:float):
	g.local_clock+=dt
	g.tick(dt)
	g.fx._physics_process(dt)
	g.fx.action_fx._physics_process(dt)
	g.fx.afterimages._physics_process(dt)

func aim(yaw:float,pitch:float):
	g.yaw=yaw
	g.pitch=pitch
	p.rotation.y=yaw
	p.facing=-p.basis.z
	g.camera_step(0.)

func reset(at:Vector3):
	g.end_web_hold()
	p._reset_state()
	p.position=g.campus.position+at
	p.walk=Vector3.ZERO
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.web_aim.reset()
	g.dylan_view.reset()
	for i in ceili(.12*Engine.physics_ticks_per_second):
		await physics_frame
		sample(p.get_physics_process_delta_time())

func survey():
	await reset(Vector3(0,.06,-10))
	for tilt in [.18,.2,.22,.24,.26,.28,.30,.32,.39]:
		aim(0.,tilt)
		var cam:Camera3D=g.cam
		var center:=cam.get_viewport().get_visible_rect().size*.5
		var origin:=cam.global_position
		var hit:Dictionary=g.ray(origin,origin+cam.project_ray_normal(center)*34.)
		var target:Vector3=g.web_target
		var chest:Vector3=p.position+p.web.CHEST
		print("tilt ",tilt," eye ",origin," goal ",target," hit ",hit)
		if hit:
			var shape:CollisionShape3D=g.web_aim._shape(hit)
			print("shape ",shape," size ",shape.shape.get_debug_mesh().get_aabb().size," at ",shape.global_position," chest ",g.ray(chest,hit.position)," is clear ",g.web_aim._clear(g,chest,hit.position)," exact ",g.web_aim._surface(hit))
			if not g.web_aim._surface(hit):print("next surface ",g.ray(hit.position+cam.project_ray_normal(center)*.002,hit.position+cam.project_ray_normal(center)*.12))

func attempt(rate:int,kind:String):
	Engine.physics_ticks_per_second=rate if rate else 30
	var start:=kind=="lamp"
	var reverse:=kind in ["reverse","brake"]
	var rapid:=kind=="reverse"
	await reset(Vector3(0,.06 if start else 8.,24))
	if not start:
		p.position.y=8.
		p.velocity=Vector3(-8.,-3.,20.) if reverse else Vector3(5.,-7.,-20.)
	aim(0. if start else -.33,-.024 if start else .4)
	var label:=str(rate if rate else "variable")+" Hz "+kind
	var entry:Vector3=p.velocity
	var incoming:=0.
	var retained:=0.
	var end_speed:=0.
	var dive:=0.
	var min_y:=INF
	var climb:=0.
	var max_y:=0.
	var loaded:=0.
	var release:=false
	var regrabs:=0
	var elapsed:=0.
	var catch_time:=0.
	var min_ratio:=INF
	var brake_gap:=0.
	var first_length:=0.
	var longest:=0.
	var worst_drop:=0.
	var brake_speed:=0.
	var changed:=false
	var anchor_count:=0
	var ticks:=[]
	var min_t:=INF
	press(true)
	var anchor:Vector3=p.anchor
	check(p.swing>0.,label+" initial shot")
	while elapsed<2.0:
		await physics_frame
		var dt:float=p.get_physics_process_delta_time()
		if rate==0:
			Engine.physics_ticks_per_second=120 if elapsed>=.22 and elapsed<.75 else 30 if elapsed<1.12 else 60
		var hz:=roundi(1./dt)
		if hz not in ticks:ticks.append(hz)
		var catching:bool=not p.web.caught
		var before:Vector3=p.velocity
		sample(dt)
		elapsed+=dt
		if p.swing<=0. or not p.web.caught:continue
		if catching:
			incoming=before.length()
			retained=p.velocity.length()
			catch_time=elapsed
			if not start:
				min_ratio=minf(min_ratio,retained/incoming)
				if "--trace" in OS.get_cmdline_user_args():print(label," catch ",elapsed," ",p.anchor," from ",p.position," before ",before," after ",p.velocity)
		dive=minf(dive,p.velocity.y)
		if dive< -1.:
			if p.position.y<min_y:
				min_y=p.position.y
				min_t=elapsed
			climb=maxf(climb,p.velocity.y)
		max_y=maxf(max_y,p.position.y)
		end_speed=maxf(end_speed,p.velocity.length())
		loaded=maxf(loaded,p.web.tension)
		if reverse:
			if catching:
				if anchor_count==0:brake_speed=retained
				anchor_count+=1
				first_length=(p.position-p.velocity*dt+p.web.CHEST).distance_to(p.anchor)
			var gap:float=p.anchor.distance_to(p.position+p.web.CHEST)
			longest=maxf(longest,p.rope_length-first_length)
			brake_gap=maxf(brake_gap,gap-p.rope_length)
			worst_drop=maxf(worst_drop,(before.length()-p.velocity.length())/dt)
		if rapid and regrabs<4 and elapsed-catch_time>=.03:
			var exit:Vector3=p.velocity
			press(false)
			check(p.velocity.is_equal_approx(exit),label+" early release")
			press(true)
			if p.swing>0.:regrabs+=1
			else:break
		elif kind=="transfer" and regrabs==0 and elapsed>.25:
			var exit:Vector3=p.velocity
			aim(.35,.24)
			press(false)
			check(p.velocity.is_equal_approx(exit),label+" release into transfer")
			press(true)
			if p.swing<=0.:break
			regrabs=1
			changed=p.anchor!=anchor
		elif not reverse and elapsed>1.4 and climb>3.:
			var exit:Vector3=p.velocity
			press(false)
			check(p.velocity.is_equal_approx(exit),label+" arc release")
			release=true
			break
	if reverse:check(p.swing>0. and p.web.caught,label+" stayed attached")
	if start:min_ratio=1.
	press(false)
	print(label," ",ticks," anchor ",anchor," entry ",entry," catch %.2f→%.2f ratio %.3f peak %.2f dive %.2f min %.2f @ %.2f rise %.2f apex %.2f regrabs %d"%[incoming,retained,min_ratio,end_speed,dive,min_y,min_t,climb,max_y,regrabs])
	check(ticks==([rate] if rate else [30,120,60]),label+" real ticks")
	check(end_speed<28.1 and loaded>.5,label+" loaded and bounded")
	if reverse:
		print(label," braking catch %.2f payout %.2f max drop/s %.2f rope error %.4f"%[brake_speed,longest,worst_drop,brake_gap])
		if rapid:
			check(regrabs==4 and anchor_count==5,label+" regrabs")
			check(min_y>.2,label+" avoids touchdown after a late regrab")
		else:
			check(longest>1. and longest<=4.01,label+" limited payout")
			check(worst_drop<=110.,label+" bounded braking")
		check(end_speed<entry.length()+2.,label+" no slingshot")
		check(brake_gap<.05,label+" stays within line")
		check(brake_speed>17.,label+" no instant stop")
	else:
		check(release and dive< -3. and climb>3.,label+" arc")
		check(min_y>.3 and max_y>3.,label+" clearance")
		if kind=="transfer":check(changed,label+" distinct transfer")
		if kind=="dive":check(absf(min_t-.87)<.06 and absf(min_y-1.87)<.15,label+" consistent dive")
		if start:check(absf(min_t-1.42)<.06 and absf(min_y-2.03)<.15,label+" consistent takeoff")
		if not start:check(min_ratio>.92,label+" catch retains speed")

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	for actor in g.fighters:
		if actor!=p:actor.spawn_delay=100.
	if "--trace" in OS.get_cmdline_user_args():await survey()
	for rate in [30,60,120,0]:
		for kind in ["lamp","dive","transfer","reverse","brake"]:await attempt(rate,kind)
	print("PENDULUM RATE CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
