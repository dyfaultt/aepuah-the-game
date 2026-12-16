extends RefCounted

# A sprinter checks the next lane, dips the brim and then squares up.
# Keep the arms trailing the head. The feet still follow the gait solver.
static func animate(rig,dt:float,mode:String)->void:
	if rig._ouch>0.:return
	if mode in ["show","intro"]:
		var age:float=rig._motion.age if rig._motion.key==mode else 0.
		_tip(rig,fposmod(age,3.95) if dt>0. else .4,1.)
		return
	if mode=="landing":
		# Bend into contact, recover the horizon before the arms settle.
		var t:float=1.-rig._landing/.27
		var impact:float=rig._landing_force
		var load:=sin(PI*smoothstep(.0,.70,t))*impact
		var bounce:=sin(PI*smoothstep(.37,1.,t))*impact
		rig._rot[rig.HEAD]*=Quaternion(Vector3.RIGHT,-.265*load+.166*bounce)
		rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.073*load+.066*bounce,.043*load,-.049*load))
		rig._rot[rig.FORE_R]*=Quaternion(Vector3.RIGHT,.29*load-.09*bounce)
		rig._rot[rig.ARM]*=Quaternion(Vector3.RIGHT,-.21*load+.11*bounce)
		return
	if mode not in ["idle","run"]:return
	var phrase:float=rig.breath/30.
	var tick:=phrase*10.+.14*sin(phrase*3.)
	var hold:float=1.-smoothstep(.05,.88,rig.weight)
	# Age continues across walk/run changes. A newly spawned runner first
	# looks forward, then the head leads a shoulder roll into the glance.
	hold*=smoothstep(.14,.55,rig._motion.age)
	var check:=smoothstep(.27,.96,cos(tick-.8))*hold
	var drop:=smoothstep(.67,.998,cos(tick-1.39))*hold
	var follow:=smoothstep(.43,.99,cos(tick-1.11))*hold
	var drive:float=rig.weight*rig.gait.run
	var turn:float=rig.gait.bank*rig.weight
	# Carry the cap forward under braking. Counterbalance at the elbows,
	# then raise the brim as the stride intensity returns to zero.
	var brake:=smoothstep(.17,.96,-float(rig.gait.accel))
	var rebound:float=brake*(1.-rig.weight)
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(
		.065*check-.182*drop-.039*drive-.19*brake+.255*rebound,.251*check+.124*turn,.063*follow-.067*turn))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(
		-.044*follow-.025*drive-.099*brake+.13*rebound,.089*follow,.053*follow))
	rig._rot[rig.ARM_R]*=Quaternion.from_euler(Vector3(.19*follow-.22*brake,.07*check,.067*follow))
	rig._rot[rig.FORE_R]*=Quaternion(Vector3.RIGHT,.29*drop+.091*drive+.15*brake)
	rig._rot[rig.ARM]*=Quaternion(Vector3.RIGHT,-.142*follow+.21*brake)
	if rig.rest>2.46:
		# Offset simultaneous salutes by each runner's breathing phase
		# at the start of this pause. The delay stays fixed until they move.
		var delay:=.75*(1.-cos(rig.breath-2.78*rig.rest))
		var t:=fposmod(float(rig.rest)-2.46-delay,9.7)
		if t<1.48:_tip(rig,t,smoothstep(0.,.33,t)*(1.-smoothstep(1.,1.48,t)))


# Bring a gloved hand to the outer corner of the bill, dip it with a
# nod and flick it away. Follow the moving head even as the torso turns.
static func _tip(rig,t:float,mix:float)->void:
	var nod:=sin(PI*smoothstep(.24,.67,t))
	var repeat:=1.-smoothstep(3.32,3.89,t)
	var flick:=smoothstep(.60,.85,t)*repeat
	var settle:=smoothstep(.81,1.26,t)*repeat
	var b:=sin(rig.breath)
	var carry:=1.-settle
	# Open on the approach, pinch the outer seam, then fan the glove on
	# the way out. The material eases both hands toward this target.
	var touch:=smoothstep(.17,.34,t)*(1.-smoothstep(.55,.76,t))
	var spread:=.84-.48*touch+.14*flick-.48*settle
	rig.glove_open=lerpf(rig.glove_open,spread,mix)
	var chest:=Quaternion.from_euler(Vector3(
		.016-.075*nod,.18-.091*settle,.088*carry+.024*b))
	var head:=Quaternion.from_euler(Vector3(
		.023-.158*nod+.068*flick*carry,-.22-.06*b,-.136*carry-.051*nod))
	rig._rot[rig.TORSO]=rig._rot[rig.TORSO].slerp(chest,mix)
	rig._rot[rig.HEAD]=rig._rot[rig.HEAD].slerp(head,mix)
	var left:Quaternion=rig._rot[rig.ARM]
	var right:Quaternion=rig._rot[rig.ARM_R]
	var glove_l:Quaternion=rig._rot[rig.FORE]
	var glove_r:Quaternion=rig._rot[rig.FORE_R]
	# Leave room for the extended fingers before the knuckles close.
	var corner:=Vector3(.205-.02*touch+.222*flick,.191+.027*touch+.148*flick,-.258+.006*touch-.124*flick)
	var hand:Vector3=rig.CENTRE+chest*(rig._bones[rig.HEAD].position+head*corner)
	hand=hand.lerp(Vector3(.343,1.036+.01*b,-.151),settle)
	hand.x+=.14*sin(PI*settle)
	rig._reach(1,hand,Vector3(1.,-.26,-.57))
	rig._turn_palm(1,Vector3(-1.,-.5,-.24),.71*carry)
	rig._reach(0,Vector3(-.274,1.01+.012*b,-.13),Vector3(-1.,-.28,.31))
	rig._rot[rig.ARM]=left.slerp(rig._rot[rig.ARM],mix)
	rig._rot[rig.ARM_R]=right.slerp(rig._rot[rig.ARM_R],mix)
	rig._rot[rig.FORE]=glove_l.slerp(rig._rot[rig.FORE],mix)
	rig._rot[rig.FORE_R]=glove_r.slerp(rig._rot[rig.FORE_R],mix)
