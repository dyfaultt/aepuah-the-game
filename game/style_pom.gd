extends RefCounted

# Cold-weather shrug. The head tucks into the collar after the shoulders
# rise and the off hand settles last. Fade the gesture out as gait takes over.
static func animate(rig,dt:float,mode:String)->void:
	if rig._ouch>0.:return
	if mode=="landing":
		# Absorb the landing in the upper back, then recover the wrists.
		# Each response fades to zero before the gait regains control.
		var t:float=1.-rig._landing/.27
		var catch:float=sin(PI*smoothstep(0.,.74,t))*rig._landing_force
		var trail:float=sin(PI*smoothstep(.27,1.,t))*rig._landing_force
		rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.095*catch,.091*trail,-.075*catch))
		rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(-.176*trail,.053*catch,.094*trail))
		rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(.19*catch,.12*catch,-.17*trail))
		rig._rot[rig.ARM_R]*=Quaternion.from_euler(Vector3(-.15*catch,-.11*trail,.094*catch))
		rig._rot[rig.FORE]*=Quaternion(Vector3.RIGHT,.36*trail)
		rig._rot[rig.FORE_R]*=Quaternion(Vector3.RIGHT,.22*trail)
		return
	if mode not in ["idle","run","show"]:return
	var phrase:float=rig.breath/30.
	var cycle:=phrase*12.+.18*sin(5.*phrase)
	var ease:float=1.-smoothstep(.06,.88,rig.weight)
	var lift:=smoothstep(.51,.997,cos(cycle-.93))*ease
	var tuck:=smoothstep(.28,.97,cos(cycle-1.22))*ease
	var release:=smoothstep(.26,.99,cos(cycle-1.53))*ease
	var settle:=smoothstep(.61,.995,cos(cycle-1.98))*ease
	var glance:=sin(7.*phrase+.23)*tuck
	var stride:float=rig.weight*(.27+.73*rig.gait.run)
	var drive:float=sin(rig.phase-.18)*stride
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.077*lift,-.071*tuck,.048*lift-.031*drive))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(-.136*tuck+.074*release+.05*settle+.031*stride,
		-.3*glance+.029*drive+.061*settle,.13*tuck-.041*release-.05*settle))
	if mode=="show":
		# The shared pose crossfade first lifts the gloves from the sides.
		# Press the cuffs in close, rub them, then open toward the crowd.
		var time:float=rig._motion.age if rig._motion.key=="show" else 0.
		var open:=smoothstep(.41,.84,time)
		var heat:=1.-open
		var wave:=sin(25.*time)*heat
		# Let the palms clear one another before the fingers unfurl.
		rig.glove_open=.29+.71*smoothstep(.07,.81,open)-.17*smoothstep(.87,1.19,time)
		rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.127*heat,.054*open,.025*wave))
		rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(-.18*heat+.061*open,-.13,-.06*heat))
		var arc:=.069*sin(PI*open)+open*(.016*sin(4.*time)-.024*smoothstep(.83,1.13,time))
		_gloves(rig,1.,open,wave,arc)
		return
	rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(.072*lift-.039*stride,.15*release,-.104*lift))
	rig._rot[rig.ARM_R]*=Quaternion.from_euler(Vector3(.049*tuck,-.12*tuck,.125*lift))
	rig._rot[rig.FORE]*=Quaternion(Vector3.RIGHT,.43*release+.09*stride)
	rig._rot[rig.FORE_R]*=Quaternion(Vector3.RIGHT,.32*tuck+.078*stride)

	# The low-speed gesture releases over several frames if a stride starts
	# midway through the warm-up. Reset it when a pooled rig changes roles.
	var hold:float=rig.get_meta(&"warm_gloves",0.)
	if dt<=0. or rig._motion.key not in ["idle","run"]:hold=0.
	var warming:=smoothstep(.63,.967,cos(phrase*7.-2.34))
	var target:float=warming*smoothstep(.85,1.57,rig.rest) if mode=="idle" else 0.
	hold=move_toward(hold,target,dt*(5. if rig.weight>.01 else 2.92))
	rig.set_meta(&"warm_gloves",hold)
	if hold>0.:
		rig.glove_open=lerpf(rig.glove_open,.33,hold)
		rig._rot[rig.TORSO]*=Quaternion(Vector3.RIGHT,-.071*hold)
		rig._rot[rig.HEAD]*=Quaternion(Vector3.RIGHT,-.217*hold)
		_gloves(rig,hold,0.,sin(phrase*212.)*.59)

static func _gloves(rig,amount:float,spread:float,rub:float,arc:=0.)->void:
	var chest:Quaternion=rig._rot[rig.TORSO]
	for i in 2:
		var s:=2.*i-1.
		var upper:Quaternion=rig._rot[rig.ARM+i]
		var lower:Quaternion=rig._rot[rig.FORE+i]
		# Leave room for both curled thumbs at the closest point.
		var at:=Vector3(s*lerpf(.071,.409,spread),
			.426+.024*rub*s-.143*spread+.053*s*spread+arc,
			-.344-.011*s-.027*spread-.031*rub*s)
		rig._reach(i,rig.CENTRE+chest*at,chest*Vector3(.43*s,-1.,.16))
		rig._turn_palm(i,chest*Vector3(-s,.84*spread,-.36*spread),1.)
		rig._rot[rig.ARM+i]=upper.slerp(rig._rot[rig.ARM+i],amount)
		rig._rot[rig.FORE+i]=lower.slerp(rig._rot[rig.FORE+i],amount)
