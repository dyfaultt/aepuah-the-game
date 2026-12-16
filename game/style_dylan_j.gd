extends RefCounted

# Set the shoulder, take a quick look over it, then let the elbow settle.
# Rest time resets with movement and hands off to the hanging idle at 2.85 s.
static func animate(rig,_dt:float,mode:String):
	if rig._ouch>0.:return
	if mode=="show":
		_flex(rig)
		return
	if mode=="hang":
		_catch(rig)
		return
	if mode!="idle":return
	var t:float=rig.rest
	if t<=.28:return
	var glance:=smoothstep(.32,.85,t)*(1.-smoothstep(1.28,1.96,t))
	var load:=sin(PI*smoothstep(.41,1.51,t))
	var shrug:=sin(PI*smoothstep(.69,1.82,t))
	var release:=sin(PI*smoothstep(1.28,2.69,t))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(-.063*load+.024*release,-.257*glance,.062*shrug))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(.046*shrug,-.072*load,.047*load-.017*release))
	rig._rot[rig.ARM_R]*=Quaternion.from_euler(Vector3(-.095*load+.055*release,-.045*shrug,.077*load))
	rig._rot[rig.FORE_R]*=Quaternion.from_euler(Vector3(.215*shrug,-.12*shrug+.045*release,.014*release))
	rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(.065*load-.03*release,0.,-.044*shrug))
	if t>2.13 and rig.rope:_prepare(rig,t)

# Roster portrait. Turn the working shoulder forward and draw the fist
# in on the exhale. The opposite elbow follows the weight shift loosely.
static func _flex(rig):
	var breath:float=rig.breath
	var lift:=sin(breath)
	var squeeze:=smoothstep(-.81,.94,sin(.5*breath-.43))
	var lag:=sin(breath-.55)
	rig._joint(rig.TORSO,.025+.022*lift,.18+.064*squeeze,-.071+.021*lift)
	rig._joint(rig.HEAD,.014+.019*lag,-.177-.10*squeeze,.113-.054*squeeze)
	var grip:=Vector3(.541-.026*squeeze,1.55+.012*lift+.02*squeeze,-.175+.021*squeeze)
	rig._reach(1,grip,Vector3(1.,-.99+.047*lift,.24))
	# Rotate the humerus along its own axis until the biceps faces
	# the raised hand. The inverse rotation keeps the reach intact.
	var axis:Vector3=rig._bones[rig.FORE_R].position.normalized()
	var distal:Vector3=rig._rot[rig.FORE_R]*rig.FIST
	var angle:=Vector3.FORWARD.slide(axis).signed_angle_to(distal.slide(axis),axis)
	var roll:=Quaternion(axis,.62*angle)
	rig._rot[rig.ARM_R]*=roll
	rig._rot[rig.FORE_R]=roll.inverse()*rig._rot[rig.FORE_R]
	rig._turn_palm(1,Vector3(.27,-.41,1.),1.)
	rig._arm(0,-.155+.034*lag,.42-.045*lag,.196+.017*lift,.092,-.089)

# Spot the line, load the shoulder and sweep the hands forward. Lead
# with the right, then bring the left alongside as he leaves the floor.
static func _prepare(rig,t:float):
	var spot:=smoothstep(2.13,2.57,t)
	var dip:=sin(PI*smoothstep(2.23,2.73,t))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(.43*spot+.07*dip,.083*dip,-.05*spot))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.092*dip+.056*spot,-.076*dip,.034*dip))
	for i in 2:
		var side:=float(i*2-1)
		var beat:=t+.035*side
		var lift:=smoothstep(2.37,2.87,beat)
		var sweep:=sin(PI*lift)
		var upper:Quaternion=rig._rot[rig.ARM+i]*Quaternion(Vector3.RIGHT,-.26*dip)
		var fore:Quaternion=rig._rot[rig.FORE+i]
		# Come in toward the line only after the hands clear the cheeks.
		var width:=.331+.093*sweep-.167*smoothstep(.72,1.,lift)
		var grip:=Vector3(side*width,1.15+.733*lift,-.32-.216*sweep)
		rig._reach(i,grip,Vector3(side,-.73+.77*lift,.11),true)
		var reach:=smoothstep(2.32,2.68,beat)
		rig._rot[rig.ARM+i]=upper.slerp(rig._rot[rig.ARM+i],reach)
		rig._rot[rig.FORE+i]=fore.slerp(rig._rot[rig.FORE+i],reach)

static func _catch(rig):
	var f:float=rig.flip
	var draw:=sin(PI*smoothstep(.09,.64,f))
	var split:=1.-smoothstep(.49,.78,f)
	var hold:=smoothstep(.52,.92,f)
	var t:=maxf(0.,rig.rest-3.35)
	var recoil:=hold*exp(-3.45*t)*sin(11.2*t)
	rig._rot[rig.HEAD]*=Quaternion(Vector3.RIGHT,.22*(1.-smoothstep(.025,.25,f))-.24*recoil)
	for i in 2:
		var side:=float(i*2-1)
		var float_angle:=sin(rig.breath*.8+side*.54)*.067*hold
		var roll:=side*(.24*draw+.58*recoil+float_angle)
		var axis:Vector3=rig._bones[rig.FORE+i].position+rig._rot[rig.FORE+i]*rig.FIST
		# Keep a knuckle of air between the hands on their separate strands.
		# Rotate each reach as a unit, keeping the solved elbow bend intact.
		if split>0.:
			var upper:Quaternion=rig._rot[rig.TORSO]*rig._rot[rig.ARM+i]
			var offset:=upper.inverse()*(Vector3(.04,.012,0.)*side*split)
			rig._rot[rig.ARM+i]*=Quaternion(axis.normalized(),(axis+offset).normalized())
		# Elbow swivel about the new grip axis leaves the fingertips anchored.
		rig._rot[rig.ARM+i]*=Quaternion(axis.normalized(),roll)
