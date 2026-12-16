extends SceneTree
## Exercise the real pose mixer and props at several sample rates, including
## changes of direction midway through a transition and reuse across rounds.
const Rig=preload("res://avatar.gd")
var errors:=[]
var checks:=0

func _initialize():call_deferred("run")

func expect(ok:bool,message:String):
	checks+=1
	if not ok and message not in errors:
		errors.append(message)
		push_error(message)

func center(rig:Rig)->Vector3:
	return rig.body.transform*(rig.CENTRE*rig._height)

func idle(rig:Rig,hz:int,kind:int,action:String):
	var dt:=1./hz
	rig.setup(kind)
	rig.breath=.74
	rig.allow_idle=false
	for i in 4*hz:rig.pose(dt,0.,true,"idle",0.)
	expect(rig.rest==0. and rig.flip==0.,"idled during lift")
	rig.allow_idle=true
	for i in 4*hz:rig.pose(dt,0.,false,"idle",0.)
	expect(rig.rest==0. and rig.flip==0.,"idled in air")
	for i in hz*5:
		rig.pose(dt,0.,true,"idle",0.)
		if i<int(2.84*hz):expect(rig.flip==0.,"early idle")
		if i<4*hz:continue
		var grip:=(rig.limb_global("hand_l")+rig.hand_global())*.5
		expect(rig.flip==1.,"idle never finished")
		if kind==0:
			expect(rig.rope.visible and rig.body.basis.y.y<-.95,"no inversion")
			expect(rig.rope.global_position.distance_to(grip)<.002,"rope detached")
		else:
			expect(rig._pad.visible and rig._pad_amount==1.,"missing controller")
			expect(rig._pad.global_position.distance_to(grip)<.05,"controller drift")
	var from:=center(rig)
	var pose:=rig.body.quaternion
	var max_y:=from.y
	for i in hz/2:
		var progress:=clampf(float(i)*dt/.34,0.,1.)
		rig.pose(dt,5. if action=="run" else 0.,true,action,progress)
		if i==0:
			expect(pose.angle_to(rig.body.quaternion)<.45,"snapped from "+action)
			expect(rig._motion.duration>dt and rig._motion.age<rig._motion.duration,"no fade")
		max_y=maxf(max_y,center(rig).y)
		if i*dt>.14:expect(not (rig.rope.visible if kind==0 else rig._pad.visible),"stuck prop")
	expect(max_y<=maxf(from.y,1.16)+.06,"height spike on "+action)
	expect(rig.body.basis.y.y>.99 and rig.flip==0.,"failed to leave idle")
	rig.setup(kind)
	expect(rig._motion.duration==0. and rig.rest==0. and rig._motion.key=="idle","stale pose on retry")

func track(rig:Rig,kind:int,hz:int):
	var dt:=1./hz
	rig.setup(kind)
	var stage:=0
	var slot:=0
	for action in ["show","intro","idle","run","hit","cast","hit","cast","hit","cast","hit","dodge","airdash","swing","cape","dive","run","block","parried","stun","cheer"]:
		if action=="hit":
			rig.combo_stage=stage
			stage+=1
		if action=="cast":
			rig.skill=slot
			slot+=1
		var airborne:bool=action in ["airdash","swing","cape","dive"]
		for i in hz/3:
			rig.vertical_speed=-7. if airborne else 0.
			var prev:Quaternion=rig._bones[0].quaternion
			rig.pose(dt,4. if action=="run" else 0.,not airborne,action,i*dt*3.)
			if i==0:
				expect(prev.angle_to(rig._bones[0].quaternion)<1.0,"torso snap "+action)
			expect(rig.body.transform.is_finite() and rig.hand_global().is_finite(),"invalid rig "+action)
			for bone in rig._bones:
				expect(bone.quaternion.is_normalized(),"invalid joint "+action)
	# Reverse before the last fade has completed.
	for action in ["idle","hit","block","cast","run","dodge","stun"]:
		var prev:=rig.body.position
		rig.pose(dt,0.,true,action,.11)
		expect(rig.body.position.distance_to(prev)<.26,"interrupted pose jump "+action)

func run():
	var rig:=Rig.new()
	root.add_child(rig)
	for hz in [30,60,120]:
		for kind in 4:
			if kind in [0,2]:
				for action in ["run","hit"]:idle(rig,hz,kind,action)
			track(rig,kind,hz)
	rig.queue_free()
	await process_frame
	print("MOTION CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
