extends SceneTree
## Walk a straight line at each speed for three seconds. Measure contact
## movement on the moving rig, including the forward roll over each sole.
const Rig=preload("res://avatar.gd")
var checks:=0
var errors:=[]
func _initialize():call_deferred("run")
func expect(result:bool,label:String):
	checks+=1
	if not result and label not in errors:
		errors.append(label)
		push_error(label)

func sample(a:Rig,pace:float,hz:int):
	var dx:=1./hz
	var foot:Node3D=a._bones[a.FOOT]
	a.step_vec=Vector3.FORWARD*pace
	a.position=Vector3.ZERO
	a.pose(0.,pace,true,"run",0.)
	var contacts:=0
	var height:=a._height
	var lo:=INF
	var hi:=-INF
	var spike:=0.
	var skid:=0.
	var lift:=0.
	var ground:=0.
	var min_y:=1.
	var peak:=0.
	var q:Quaternion=a._bones[a.THIGH].quaternion
	var prev_y:=0.
	var frames:=0
	var last_angle:=0.
	var last_support:=false
	var last_pose:=Transform3D.IDENTITY
	for i in 3*hz:
		a.position.z-=pace*dx
		a.pose(dx,pace,true,"run",0.)
		if a.gait.plant>=0:contacts+=1
		if "--trace" in OS.get_cmdline_user_args() and hz==60 and a._model_index==0 and i<35:
			print("TRACE %.2f  %5.3f %5.2f %5.2f %5.2f %5.2f %5.2f %5.2f"%[pace,a.gait.clock,a.gait.hip_y,-a.gait.feet[0].z,a.gait.feet[0].y,a.gait.pitch[0],a._bones[a.THIGH].rotation.x,a._bones[a.SHIN].rotation.x])
		var supporting:=a.gait.clock<=a.gait.stance
		var angle:float=a.gait.pitch[0]
		var hip:Vector3=a.body.transform*(a.CENTRE*height)
		peak=maxf(peak,q.angle_to(a._bones[a.THIGH].quaternion))
		q=a._bones[a.THIGH].quaternion
		if i>0:spike=maxf(spike,absf(hip.y-prev_y))
		prev_y=hip.y
		hi=maxf(hi,hip.y)
		lo=minf(lo,hip.y)
		var sole:=Vector3(0.,-.096,.108 if angle>=0. else -.221)
		var pt:Vector3=foot.global_transform*sole
		lift=maxf(lift,pt.y)
		min_y=minf(min_y,pt.y)
		expect(pt.is_finite() and hip.is_finite(),"non-finite foot or hip")
		if supporting:
			ground=maxf(ground,absf(pt.y))
			if last_support and last_angle*angle>=0.:
				# At zero pitch both ends touch. Track the end that's already planted.
				if angle==0. and last_angle<0.:sole.z=-.221
				skid=maxf(skid,(foot.global_transform*sole).distance_to(last_pose*sole))
				frames+=1
		last_pose=foot.global_transform
		last_support=supporting
		last_angle=angle
	var label:="%d @ %.2f %d Hz"%[a._model_index,pace,hz]
	if (a._model_index==0 and hz==60) or (a._model_index in [1,5] and hz==30):
		print("STRIDE ",label," strikes ",contacts," lift %.3f hip %.3f..%.3f vertical step %.4f skid %.5f ground %.5f min %.5f thigh %.4f"%[lift,lo,hi,spike,skid,ground,min_y,peak])
	expect(frames>4, "missing contact samples")
	expect(ground<.003 and min_y>-.003, "planted shoe missed ground "+label)
	expect(skid<.003,"shoe slid "+label)
	expect(hi-lo>.022 and hi-lo<.241,"invalid hip travel "+label)
	expect(spike*hz<3.45,"abrupt height change "+label)
	expect(contacts>4 and contacts<15,"bad cadence "+label)
	expect(lift>(.22 if pace>=5. else .019),"no swing "+label)

func run():
	var a=Rig.new()
	root.add_child(a)
	for index in 8:
		a.setup(index)
		for hz in [30,60,120]:
			for pace in [1.66,2.95,5.65,8.85]:
				sample(a,pace,hz)
	a.queue_free()
	await process_frame
	print("STRIDE CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
