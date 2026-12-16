extends SceneTree
## Check the real pose path. Each rig is reused across cadences and distances.
const Rig=preload("res://avatar.gd")
var failures:=[]
var checks:=0

func _initialize():call_deferred("verify")

func expect(ok:bool,message:String):
	checks+=1
	if not ok and message not in failures:failures.append(message)

func sample(actor:Rig,hz:int,skip:int):
	var spring=actor._fabric_motion
	var owner:=actor.get_parent_node_3d()
	var label:="%d at %d / %d "%[actor._model_index,hz,skip]
	var dt:=1./hz
	actor._stride=skip
	var peak:=Vector4.ZERO
	var landing:=0.
	var previous:=0.
	var speed:=0.
	var lift:=Vector2.ZERO
	var sleeve:=0.
	actor.allow_idle=false
	for frame in 5*hz:
		var t:=frame*dt
		var air:=t>=1.65 and t<2.25
		speed=8.5*smoothstep(.23,.53,t)*(1.-smoothstep(2.63,2.84,t))
		owner.rotation.y=2.87+1.82*smoothstep(.84,1.37,t)
		actor.step_vec=Vector3.FORWARD*speed
		actor.vertical_speed=5.4-18.*(t-1.65) if air else 0.
		actor.pose(dt,speed,not air,"run" if speed>0. else "idle",0.)
		var surface:MeshInstance3D=actor._skin.display if actor.default_extra else actor._bones[0]
		var v:Vector4=surface.get_instance_shader_parameter(&"fabric")
		var p:Vector4=surface.get_instance_shader_parameter(&"pressure")
		var c:Vector4=surface.get_instance_shader_parameter(&"cadence")
		expect(v.is_finite() and c.is_finite() and p.is_finite(),label+"nonfinite value")
		expect(Vector3(v.x,v.y,v.z).length()<=.0341 and absf(v.w)<.19,label+"overextended")
		expect(p.x>=0. and p.y>=0. and p.x<=1. and p.y<=1.,label+"invalid gather")
		expect(int(c.z)==mini(4,actor._model_index),label+"wrong material")
		expect(0.<=c.x and c.x<=1.01,label+"breathing out of range")
		expect(actor.position.is_zero_approx(),label+"moved the root")
		peak=peak.max(v.abs())
		lift=lift.max(Vector2(p.x,p.y))
		sleeve=maxf(sleeve,absf(spring.left-spring.right))
		if t>=2.25 and t<2.55:landing=maxf(landing,absf(v.y-previous))
		previous=v.y
	expect(peak.z>.003 and peak.w>.03,label+"no drag or turn")
	expect(lift.x>.12 and lift.y>.12,label+"missing knee response")
	expect(landing>.0002,label+"no landing response")
	expect(sleeve>.0001,label+"coupled arms")
	expect(spring.lag.length()<.0001 and spring.rate.length()<.001,label+"did not settle")
	actor.pose(0.,6.,true,"run",0.)
	expect(spring.lag.is_zero_approx() and spring.rate.is_zero_approx(),label+"snapshot inherited momentum")
	actor.setup(actor._model_index)
	expect(spring.lag.is_zero_approx() and spring.left==0. and spring.right==0.,label+"respawn retained motion")

func portrait(actor:Rig):
	# Test the actual imported channels, stance and expressions. Keep a
	# crouched display from rolling a shoe over onto its outside edge.
	var slot:=str(actor._model_index)
	var head:MeshInstance3D=actor._bones[Rig.HEAD]
	var surface:=head.mesh.surface_get_arrays(0)
	var labels:PackedVector2Array=surface[Mesh.ARRAY_TEX_UV]
	var motion:PackedVector2Array=surface[Mesh.ARRAY_TEX_UV2]
	var lip_count:=0
	for i in motion.size():
		if motion[i].x>8. and motion[i].x<12. and (labels[i].x>.875 or labels[i].x<.031):
			lip_count+=1
	expect(lip_count>=360,"missing lip motion "+slot)
	actor.pose(0.,0.,true,"show",0.)
	var grin:=actor._expression.w
	for side in 2:
		var shoe:Transform3D=actor._bones[Rig.FOOT+side].global_transform
		var heel:=shoe*Vector3(0.,-.096,.045)
		var toe:=shoe*Vector3(.057,-.096,-.13)
		expect(absf(heel.y)<.003 and absf(toe.y)<.003,"unplanted display pose "+slot)
		var fore:Node3D=actor._bones[Rig.FORE+side]
		expect(absf(fore.position.y+.3315)<.0002,"arm hinge and mesh disagree "+slot)
	actor.pose(0.,0.,true,"hit",.41)
	expect(actor._expression.w<grin-.48,"fixed smile "+slot)
	actor.setup(actor._model_index)
	actor.allow_idle=false
	var left:=actor._bones[Rig.FOOT].global_position
	var right:=actor._bones[Rig.FOOT_R].global_position
	for f in 180:
		actor.pose(1./60.,0.,true,"idle",0.)
		expect(actor._expression.is_finite() and actor._expression.w>=-1. and actor._expression.w<=0.,"invalid expression "+slot)
		expect(left.distance_to(actor._bones[Rig.FOOT].global_position)<.003,"left idle foot drift "+slot)
		expect(right.distance_to(actor._bones[Rig.FOOT_R].global_position)<.003,"right idle foot drift "+slot)
	actor.setup(actor._model_index)

func sprint_turn(actor:Rig):
	# Follow the same accelerating S turn as the overhead camera. A cuff
	# can pass inside the upper leg for just one frame at full bank.
	actor.phase=0.
	actor.breath=.81
	var runner:=actor.get_parent_node_3d()
	var sampled:=[0,0]
	var worst_drop:=10.
	var worst_lead:=10.
	for f in 230:
		var speed:=(2.2*smoothstep(72.,88.,f)+6.26*smoothstep(111.,131.,f))*(1.-smoothstep(206.,229.,f))
		runner.rotation.y=PI+.36+1.18*smoothstep(87.,135.,f)-2.84*smoothstep(149.,196.,f)+.97*smoothstep(223.,244.,f)
		actor.step_vec=Vector3.FORWARD*speed
		actor.pose(1./60.,speed,true,"run" if f>=72 and f<229 else "idle",0.)
		if f<125:continue
		for side in 2:
			var fore:=actor._bones[Rig.FORE+side]
			var hip:=actor._bones[Rig.THIGH+side].global_position
			var knee:=actor._bones[Rig.SHIN+side].global_position
			if f>=140 and f<=205:
				# Compare in the runner’s frame even as the world heading changes.
				var other:=actor._bones[Rig.FORE+1-side]
				var other_knee:=actor._bones[Rig.SHIN+1-side].global_position
				var forward:=-runner.global_basis.z
				var drop:=actor._bones[Rig.ARM+side].global_position.y-fore.global_position.y
				worst_drop=minf(worst_drop,drop)
				if forward.dot(knee-other_knee)>.36:
					sampled[side]+=1
					var lead:=forward.dot(other.to_global(Rig.FIST)-fore.to_global(Rig.FIST))
					worst_lead=minf(worst_lead,lead)
			var near:=Geometry3D.get_closest_points_between_segments(fore.global_position,fore.to_global(Rig.FIST),hip,knee)
			expect(near[0].distance_to(near[1])>.165,"arm crossed thigh on %d at %d"%[actor.kind,f])
	var slot:=str(actor.kind)
	expect(sampled[0]>=8 and sampled[1]>=8,"insufficient high strides "+slot)
	expect(worst_drop>.025,"rear elbow reaches shoulder height "+slot)
	expect(worst_lead>.18,"hand tracks same-side knee "+slot)
	actor.setup(actor._model_index)

func verify():
	var parent:=Node3D.new()
	root.add_child(parent)
	var actor:=Rig.new()
	parent.add_child(actor)
	for slot in 8:
		actor.setup(slot)
		if slot<4:
			portrait(actor)
			sprint_turn(actor)
		for hz in [30,60,120]:sample(actor,hz,1)
		sample(actor,60,8)
	print("FABRIC CHECKS ",checks," failed ",failures)
	quit(int(not failures.is_empty()))
