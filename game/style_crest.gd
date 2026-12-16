extends RefCounted

# A shoulder roll and a compact forearm pump. The chin and trailing hand
# release later than the torso, with a smaller counter-roll at speed.
static func animate(rig,dt:float,mode:String)->void:
	if rig._ouch>0.:return
	if mode in ["show","intro"]:
		var age:float=rig._motion.age if mode==rig._motion.key else 0.
		_sweep(rig,fposmod(age,4.8) if dt>0. else .32,1.)
		return
	if mode not in ["idle","run"]:return
	var t:float=rig.breath/30.
	var step:float=rig.weight
	var settle:=1.-smoothstep(.04,.81,step)
	var cycle:=11.*t+.24*sin(3.*t)
	var roll:=smoothstep(.32,.98,cos(cycle-1.11))*settle
	var press:=smoothstep(.41,.997,cos(cycle-1.43))*settle
	var nod:=smoothstep(.70,1.,cos(cycle-1.86))*settle
	# A slight delayed wrist roll carries the gesture through the release.
	var release:=smoothstep(.73,.995,cos(cycle-1.895))*settle
	var reset:=smoothstep(.81,.996,cos(cycle-2.155))*settle
	rig.glove_open*=1.-.42*press+.28*release
	var lead:=cos(4.*t-.38)
	var rush:float=rig.gait.run*step
	var dip:=sin(2.*float(rig.phase)+.52)*rush
	var lean:float=rig.gait.bank*step
	# Tuck into the change of direction. Keep the visor near the horizon
	# while the outside arm carries slightly farther through the turn.
	var turn:=absf(lean)*rush
	var brake:=maxf(0.,-rig.gait.accel)*step
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(
		.103*press-.181*nod+.021*dip-.05*brake,-.112*roll*lead+.12*lean,.067*press*lead+.049*lean))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(
		.065*roll-.035*press-.036*rush-.026*turn,.127*lead*press,-.081*roll*lead-.069*lean))
	for i in 2:
		var s:=2.*i-1.
		var side:=.52+.48*s*lead
		var lift:=press*side
		var arm:float=sin(rig.phase-.2)*step*s
		var outside:=maxf(0.,s*lean)
		var drive:float=s*cos(rig.phase+.42)*(.125*turn+.082*outside)
		rig._rot[rig.ARM+i]*=Quaternion.from_euler(Vector3(
			-.29*lift+.073*arm+.155*release*side+drive,.063*lift*s,
			.19*roll*s+(.036*step+.118*outside+.095*brake)*s))
		rig._rot[rig.FORE+i]*=Quaternion.from_euler(Vector3(
			.69*lift+.045*dip+.068*rush-.245*release*side+.094*turn-.081*brake,
			s*(.077*roll+.43*release*side-.19*reset*side),
			s*(-.104*press+.119*reset*side)))
	# The breath clock offsets the gesture across the crowd. Keep the
	# outgoing arc running as the next stride brings the arm back down.
	var beat:=fposmod(7.*t-1.49,TAU)*(30./(7.*2.78))
	var mix:float=rig.get_meta(&"crest_sweep",0.)
	if dt<=0. or rig._motion.key not in ["idle","run"]:mix=0.
	var arc:=smoothstep(0.,.47,beat)*(1.-smoothstep(1.02,1.65,beat))
	var target:=.78*arc*smoothstep(.87,1.61,rig.rest)
	mix=move_toward(mix,target,dt*4.4)
	rig.set_meta(&"crest_sweep",mix)
	if mix>0.:_sweep(rig,beat-.15,mix)

# Put the right shoulder forward, brush the glove across the lower ribs,
# then let the elbow fall behind the wrist as the chin lifts.
static func _sweep(rig,time:float,mix:float)->void:
	var wind:=smoothstep(4.21,4.8,time)
	var drop:=sin(PI*smoothstep(.02,.54,time))
	var open:=smoothstep(.32,.79,time)*(1.-wind)
	var trail:=smoothstep(.68,1.29,time)*(1.-wind)
	# Splay the fingers through the brush, clench as the elbow drives
	# out, then relax at the hip. The glove shader follows both wrists.
	var grip:=smoothstep(.42,.65,time)*(1.-wind)
	var fingers:=.85+.11*drop-.76*grip+.39*trail
	rig.glove_open=lerpf(rig.glove_open,fingers,mix)
	var arc:=sin(PI*open)
	var b:=sin(rig.breath)
	var torso:=Quaternion.from_euler(Vector3(-.087-.088*drop+.136*open+.017*b,
		.26-.52*open+.103*trail,.102-.198*open+.058*trail+.02*b))
	var head:=Quaternion.from_euler(Vector3(-.064-.119*drop+.212*open-.061*trail,
		-.367+.599*open+.046*b,-.186+.329*open-.048*trail))
	rig._rot[rig.TORSO]=rig._rot[rig.TORSO].slerp(torso,mix)
	rig._rot[rig.HEAD]=rig._rot[rig.HEAD].slerp(head,mix)
	var chest:Quaternion=rig._rot[rig.TORSO]
	var back:Quaternion=rig._rot[rig.ARM]
	var wrist:Quaternion=rig._rot[rig.FORE]
	rig._arm(0,-.31+.22*open,.46+.27*arc,.25+.15*drop,.06)
	rig._rot[rig.ARM]=back.slerp(rig._rot[rig.ARM],mix)
	rig._rot[rig.FORE]=wrist.slerp(rig._rot[rig.FORE],mix)
	var shoulder:Quaternion=rig._rot[rig.ARM_R]
	var elbow:Quaternion=rig._rot[rig.FORE_R]
	var glove:=Vector3(-.136+.648*open-.171*trail,.246+.014*b-.044*open-.12*trail,
		-.317-.097*arc-.027*open+.208*trail)
	rig._reach(1,rig.CENTRE+chest*glove,chest*Vector3(.78,-1.,.18))
	rig._turn_palm(1,chest*Vector3(-.42,-1.,.14),.64*(1.-trail))
	rig._rot[rig.ARM_R]=shoulder.slerp(rig._rot[rig.ARM_R],mix)
	rig._rot[rig.FORE_R]=elbow.slerp(rig._rot[rig.FORE_R],mix)
