extends RefCounted

# A sound catches the visor first. The shoulders follow and release later
# as the runner tucks both elbows close to the ribs and levels their gaze.
static func animate(rig,dt:float,mode:String)->void:
	if mode not in ["idle","run","show"] or rig._ouch>0.:return
	var t:float=rig.breath/30.
	var pace:float=rig.weight
	var quiet:=1.-smoothstep(.0,.83,pace)
	var scan:=t*15.+.42*sin(6.*t)
	var listen:=smoothstep(.31,.99,cos(scan-1.43))*quiet
	var follow:=smoothstep(.10,.96,cos(scan-1.88))*quiet
	var ear:=smoothstep(.62,.99,cos(scan-1.07))*quiet
	var side:=cos(7.*t)
	var stride:float=sin(rig.phase-.47)*pace
	var sprint:float=rig.gait.run*pace
	# Accent the second half of a stride. Keep the head level while the
	# right shoulder leads, then let the wrist and opposite shoulder trail.
	var jog:float=pace*(.67+.33*rig.gait.run)
	var beat:float=cos(rig.phase-.31)*jog
	var reply:float=sin(2.*rig.phase-1.19)*jog
	# Deceleration survives the first planted foot, unlike the step clock.
	var braking:=smoothstep(.05,.84,-float(rig.gait.accel)) if mode!="show" else 0.
	if mode=="show":
		listen*=.66
		follow*=.36
		ear*=.62
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(
		.097*ear-.066*follow+.034*sprint,.298*side*listen-.025*stride,
		(.17*listen+.11*ear-.022*follow)*side-.044*beat+.031*braking))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(
		-.025*follow-.039*sprint-.055*braking,.075*side*follow,
		-.075*follow*side-.015*stride+.067*beat+.023*reply-.039*braking))
	if mode=="show":
		rig._arm(0,-.18,.49,.25,.06)
		_monitor(rig,t,1.)
		return
	rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(
		-.064*follow-.035*stride-.092*beat,-.023*listen,-.046*follow-.07*braking))
	rig._rot[rig.FORE]*=Quaternion(Vector3.RIGHT,.22*follow+.055*stride+.16*braking)
	rig._rot[rig.ARM_R]*=Quaternion.from_euler(Vector3(
		.036*listen+.042*stride+.073*reply,.044*listen,-.028*sprint+.087*jog))
	rig._rot[rig.FORE_R]*=Quaternion(Vector3.RIGHT,.095*listen-.049*stride+.19*jog-.089*reply)
	# The shared stride clock blends straight through stops. Wait for
	# planted feet before reaching up, and ease the glove down on takeoff.
	var rest:float=rig.get_meta(&"ear_pause",0.)
	if dt<=0. or rig._motion.key not in ["idle","run"]:rest=0.
	if mode=="idle" and pace<.02:
		rest=minf(rest+dt,1.22)
	else:
		rest=rest-1.7*dt if rest>.8 else 0.
	rig.set_meta(&"ear_pause",rest)
	var lift:=smoothstep(.70,.945,cos(t*8.-2.67))*smoothstep(.8,1.22,rest)
	if lift>.0:_monitor(rig,t,lift)

static func _monitor(rig,t:float,lift:float)->void:
	# Keep the glove on the ear cup as the helmet nods.
	rig.glove_open=lerpf(rig.glove_open,.91,smoothstep(.08,.72,lift))
	var nod:=Quaternion.from_euler(Vector3(-.04+.035*sin(t*23.),
		.10+.078*sin(t*11.),-.18+.04*cos(t*17.)))
	var head:Quaternion=rig._rot[rig.HEAD].slerp(nod,lift)
	rig._rot[rig.HEAD]=head
	var chest:Quaternion=rig._rot[rig.TORSO]
	var cup:Vector3=rig._bones[rig.HEAD].position+head*Vector3(.273,.133,-.019)
	var shoulder:Quaternion=rig._rot[rig.ARM_R]
	var elbow:Quaternion=rig._rot[rig.FORE_R]
	rig._reach(1,rig.CENTRE+chest*cup,chest*Vector3(.72,-.34,-.86))
	rig._turn_palm(1,chest*head*Vector3.LEFT,1.)
	rig._rot[rig.ARM_R]=shoulder.slerp(rig._rot[rig.ARM_R],lift)
	rig._rot[rig.FORE_R]=elbow.slerp(rig._rot[rig.FORE_R],lift)
