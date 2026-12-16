extends RefCounted

static func animate(rig,dt:float,mode:String):
	if rig.swarm_form:return
	if rig._ouch>0.:return
	if mode=="landing":
		_landing(rig)
	elif mode=="show":
		_shrug(rig,dt)
	elif mode=="gaming":
		_controller(rig)
	elif mode=="idle" or mode=="run":
		if mode=="idle" and rig.rest>.12:_swat(rig)
		if rig.weight>0. or rig.rest<.42:_stride(rig,dt)

static func swarm_locomotion(rig,mode:String,speed:float):
	# The hive keeps Braeden's broad outline, but the arms float away from
	# his sides and the chest leads each step like a gathered hunting swarm.
	var breathe:=sin(rig.breath*2.3)
	var drive:=smoothstep(0.,7.,speed)
	rig._joint(rig.TORSO,-.34-.24*drive,.06*breathe,.045*cos(rig.breath))
	rig._joint(rig.HEAD,.26+.19*drive,-.07*breathe)
	for side in 2:
		var s:=float(2*side-1)
		rig._arm(side,-.48-.32*drive,1.17+.10*sin(rig.breath*3.+s),.54+.13*breathe*s,.31)
	if mode=="jump":
		rig._leg(0,.64,-1.20,.14,.24)
		rig._leg(1,-.21,-.77,.11,.28)
		rig._arm(0,-.30,.54,1.21+.08*breathe)
		rig._arm(1,-.47,.62,1.09-.08*breathe)

static func swarm_strike(rig,p:float):
	var stage:=clampi(rig.combo_stage,0,3)
	var load:=smoothstep(.0,.25,p)*(1.-smoothstep(.29,.43,p))
	var hit:=smoothstep(.29,.46,p)*(1.-smoothstep(.62,.94,p))
	var follow:=smoothstep(.43,.65,p)*(1.-smoothstep(.70,.98,p))
	rig._brace(.085+.09*load,.13,.16)
	rig._joint(rig.HEAD,.17+.10*hit)
	rig._arm(0,-.26,1.13,.35)
	rig._arm(1,-.22,1.17,.36)
	match stage:
		0: # FLY CLAW: a raking left hand, opposite elbow kept high.
			rig._joint(rig.TORSO,-.28-.24*hit,-.76*load+1.03*hit+.22*follow,-.20*load)
			rig._reach(0,Vector3(-.32-.48*load+.86*follow,1.36+.38*load,-.22-.81*hit),Vector3(-1.,.23,.31))
			rig._arm(1,.37,1.63,.61,.29)
			rig._delta=Vector3(.04*follow,0.,.08*load-.16*hit)
		1: # WING SWEEP: both arms fan outward, then shear across the front.
			rig._joint(rig.TORSO,-.20-.26*load,.94*load-1.48*hit,.14*follow)
			rig._joint(rig.HEAD,.13,-.28*load+.43*hit)
			for side in 2:
				var s:=float(2*side-1)
				rig._reach(side,Vector3(s*(.31+.57*hit),1.23+.15*hit,-.26-.39*hit+s*.23*follow),Vector3(s,.35,.31))
			rig._pivot=Basis(Vector3.UP,-.72*follow)
		2: # BROOD RUSH: folded wings open behind a two-handed forward drive.
			rig._brace(.12+.23*load,.28,.23)
			rig._joint(rig.TORSO,-.37-.69*hit,.19*load,-.08*follow)
			rig._joint(rig.HEAD,.31+.49*hit)
			for side in 2:
				var s:=float(2*side-1)
				rig._reach(side,Vector3(s*(.39-.24*hit),1.24-.10*hit,-.14-.84*hit),Vector3(s,-.62,.37))
			rig._delta=Vector3(0.,-.05*load,.16*load-.40*hit)
		3: # DEVOUR: open mandibles rise, then close around the victim.
			rig._brace(.10+.23*load+.10*hit,.21,.30)
			rig._joint(rig.TORSO,-.11+.45*load-.90*hit,-.20*load,.12*follow)
			rig._joint(rig.HEAD,-.27*load+.63*hit)
			for side in 2:
				var s:=float(2*side-1)
				rig._reach(side,Vector3(s*(.49+.37*load-.37*hit),1.37+.48*load-.43*hit,-.12-.81*hit),Vector3(s,.38,.29))
			rig._delta.z=.16*load-.37*hit
			rig._leap=.085*sin(PI*p)

static func swarm_special(rig,p:float):
	var load:=sin(PI*smoothstep(0.,.42,p))
	var fire:=smoothstep(.20,.48,p)*(1.-smoothstep(.70,1.,p))
	if rig.skill==0:
		# SWARM SPEAR: gather at the shoulder, point, and drive the whole
		# forearm through the spear's firing line. The other hand guides it.
		rig._brace(.10+.08*load,.20,.17)
		rig._joint(rig.TORSO,-.18-.39*fire,-.83*load+.85*fire,-.18*fire)
		rig._joint(rig.HEAD,.12+.17*fire,.24*load-.27*fire)
		rig._reach(1,Vector3(.43-.30*fire,1.36+.22*load,-.05+.40*load-1.10*fire),Vector3(1.,.23,.31))
		rig._reach(0,Vector3(-.22+.14*fire,1.23,-.37-.29*fire),Vector3(-1.,-.71,.12))
		rig._delta.z=.14*load-.28*fire
	elif rig.skill==1:
		# HIVE STEP: collapse into a vertical corkscrew and reassemble with
		# wings open. The fly shader disperses this pose into a real cyclone.
		var cyclone:=sin(PI*p)
		rig._pivot=Basis(Vector3.UP,TAU*smoothstep(.08,.90,p)).scaled(Vector3(1.-.28*cyclone,1.+.15*cyclone,1.-.28*cyclone))
		rig._joint(rig.TORSO,-.18-.23*cyclone,.46*cyclone)
		rig._joint(rig.HEAD,.13,-.32*cyclone)
		rig._arm(0,.78,1.57-.95*fire,.24+1.13*fire,.43)
		rig._arm(1,.69,1.71-.97*fire,.22+1.18*fire,.38)
		rig._leg(0,.31+.43*cyclone,-.66-.47*cyclone,.18,.16)
		rig._leg(1,.27,-.51,.11,.18)
		rig._leap=.12*cyclone
	else:
		# LORD OF THE FLIES: the body opens from a compact cocoon.
		rig._brace(.09+.24*load,0.,.22)
		rig._joint(rig.TORSO,-.58*load+.16*fire)
		rig._joint(rig.HEAD,.28*load-.14*fire)
		for side in 2:rig._arm(side,.33-.55*fire,1.28-.86*fire,.20+1.40*fire,.19)

static func swarm_evade(rig,p:float,air:bool):
	var direction:=Vector3(rig.dodge_vec.x,0.,rig.dodge_vec.z).normalized()
	if direction.is_zero_approx():direction=Vector3.FORWARD
	var surge:=smoothstep(0.,.18,p)*(1.-smoothstep(.60,1.,p))
	var side:=1. if direction.x>=0. else -1.
	var lateral:=absf(direction.x)>.60
	var back:=direction.z>.60
	var angle:=atan2(-direction.x,-direction.z)
	rig._pivot=Basis(Vector3.UP,angle*surge)
	rig._delta=direction*.17*surge
	rig._lift=-.18*surge if not air else 0.
	rig._joint(rig.HEAD,.32*surge,-.17*side*surge)
	if lateral:
		# Left and right open the leading wing, bank, and drag the other.
		rig._joint(rig.TORSO,-.42*surge,-.22*side*surge,.48*side*surge)
		rig._arm(1 if side>0 else 0,.44+.83*surge,.29,.52+.76*surge)
		rig._arm(0 if side>0 else 1,-.61*surge,.75,.42)
	elif back:
		# Backward escape throws both wings out before recoiling upright.
		rig._joint(rig.TORSO,.34*surge,.18*surge)
		for i in 2:rig._arm(i,-.42*surge,.36,.39+1.05*surge)
	else:
		# Forward dart forms a narrow insect wedge instead of a human roll.
		rig._joint(rig.TORSO,-.89*surge,.20*surge)
		rig._arm(0,-.79*surge,.28,.34)
		rig._arm(1,.62+1.39*surge,.24,.13)
	rig._leg(0,.51+.51*surge,-1.23-.29*surge,.18,.22)
	rig._leg(1,-.16-.34*surge,-.64+.24*surge,.07,.17)
	rig._leap=(.14 if air else .06)*sin(PI*p)

static func _palm(rig,i:int)->Vector3:
	var fore:Vector3=rig._bones[rig.FORE+i].position+rig._rot[rig.FORE+i]*rig.FIST
	return rig.CENTRE+rig._rot[rig.TORSO]*(rig._bones[rig.ARM+i].position+rig._rot[rig.ARM+i]*fore)

static func _shrug(rig,dt:float):
	# Lift one shoulder, turn to see what's floating up, then let the
	# elbow settle closer to the ribs while the palm stays underneath.
	var t:float=rig.breath
	var sway:=sin(t)
	var lift:=smoothstep(.01,.95,sin(.5*t+.86))
	var glance:=smoothstep(.17,.98,sin(.5*t+.32))
	var roll:=sin(t-.84)
	rig._joint(rig.TORSO,-.178+.025*sway,.212+.052*lift,.011-.093*lift)
	rig._joint(rig.HEAD,.132-.11*glance,-.207+.277*glance,-.138+.076*lift+.06*roll)
	rig._arm(1,-.161-.075*lift,.386+.105*lift,.216+.027*roll,-.143,.038)
	var target:=Vector3(-.527-.022*lift,1.421+.03*sway+.016*lift,-.246-.013*roll)
	rig._reach(0,target,Vector3(.132+.132*lift,-1.,-.187+.162*roll))
	rig._turn_palm(0,Vector3(.228+.18*roll,1.,-.21+.148*lift),1.)
	# The curl is parented to the body, outside the scaled armature.
	# Let it emerge as the actual hand rises through the pose crossfade.
	var palm:Vector3=target*rig._rig.scale
	if dt>0.:
		palm=rig.body.to_local(rig._bones[rig.FORE].to_global(rig.FIST))
	var rise:=smoothstep(1.066,1.395,palm.y)
	rig._scent.position=palm+Vector3(-.046,.074,-.012)
	# The show state owns visibility. Keep the transform invertible even
	# on the very first frame, before the hand starts to rise.
	rig._scent.scale*=maxf(.001,rise)

static func _controller(rig):
	# Use the actual handle spacing, retaining the midpoint and the tilt
	# from the alternating thumb presses. Approach from outside the shell.
	var a:=_palm(rig,0)
	var b:=_palm(rig,1)
	var axis:=(b-a).normalized()
	# The controller grows over its first nine frames. Lead the last part
	# of that motion slightly to account for the incoming arm crossfade.
	var reach:=.106+.051*smoothstep(.087,.17,rig.flip)
	var half_grip:Vector3=axis*(reach/(axis*rig._rig.scale).length())
	for i in 2:
		var side:=float(2*i-1)
		rig._reach(i,(a+b)*.5+side*half_grip,Vector3(side*.58,-1.,.58))
		# Roll the thumb toward the stick without changing the grip anchor.
		rig._rot[rig.FORE+i]*=Quaternion(rig.FIST.normalized(),.187*side)
	# Briefly peer past the gamepad, cock the head and ease back.
	var t:float=rig.rest-2.85
	var time:=fposmod(t,5.37)
	var glance:=smoothstep(.67,1.27,time)*(1.-smoothstep(1.47,2.07,time))
	var drop:=smoothstep(1.62,2.09,time)*(1.-smoothstep(2.09,2.82,time))
	var tilt:=smoothstep(.95,1.61,time)*(1.-smoothstep(1.61,2.36,time))
	var shift:=sin(2.1*t)*smoothstep(.38,1.16,t)
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(.142*glance-.059*drop,.124*glance-.03*shift,.113*tilt-.054*shift))

static func _stride(rig,dt:float):
	# Shoulders roll into the stop. His hanging forearms continue swinging
	# through the last step, then slow as he regains his balance.
	var brake:=smoothstep(.025,.87,-rig.gait.accel)
	var transfer:=brake*cos(rig.phase+.31)
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.084*brake,.038*transfer,.046*brake))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(.042*brake,-.038*transfer,-.035*brake))
	for side in 2:
		var s:=float(2*side-1)
		rig._rot[rig.ARM+side]*=Quaternion.from_euler(Vector3(.087*brake+s*.042*transfer,0.,s*.047*brake))
		rig._rot[rig.FORE+side]*=Quaternion.from_euler(Vector3(.193*brake,-.087*s*brake,0.))
	# The shared pose blender already damps all four limbs. Compensate for
	# that step to give just the arms a heavier, frame-rate independent swing.
	if dt<=0. or dt>.18:return
	var base:=1.-exp(-rig._rate*dt)
	for i in range(rig.ARM,rig.FORE_R+1):
		var rate:=25. if i<rig.FORE else 18.5
		var follow:=(1.-exp(-rate*dt))/base
		rig._rot[i]=rig._bones[i].quaternion.slerp(rig._rot[i],follow)

static func _landing(rig):
	# Let the knees absorb the drop first. The shoulders and elbows arrive
	# later, with the lead hand falling slightly behind the other one.
	var t:float=1.-rig._landing/.27
	var side:=float(2*rig._flight_side-1)
	var load:float=rig._landing_force*smoothstep(.05,.49,t)*(1.-smoothstep(.49,1.,t))
	var recover:float=rig._landing_force*smoothstep(.41,.84,t)
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.136*load+.035*recover,.074*side*load,.064*side*load))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(.04*load-.091*recover,-.047*side*load,-.055*side*load))
	for i in 2:
		var s:=float(2*i-1)
		var lag:=.062*(1.+s*side)
		var reach:float=rig._landing_force*smoothstep(.2+lag,.73+lag,t)
		rig._rot[rig.ARM+i]*=Quaternion.from_euler(Vector3(-.133*load+.21*reach,0.,s*(.121*load-.114*reach)))
		rig._rot[rig.FORE+i]*=Quaternion.from_euler(Vector3(.254*reach,.102*s*load,0.))

static func _swat(rig):
	# Watch a fly go by, tip one shoulder away and flick the forearm outward.
	var t:float=rig.rest
	# Carry weight over the supporting leg, then let the trailing shoulder
	# and wrist settle separately. Release before reaching for the pad.
	var lean:=smoothstep(.12,.85,t)*(1.-smoothstep(1.19,2.11,t))
	var lag:=smoothstep(.32,1.03,t)*(1.-smoothstep(1.42,2.25,t))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.043*lean,.041*lean,.088*lean))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(.034*lag,-.039*lag,-.032*lag))
	rig._rot[rig.ARM_R]*=Quaternion.from_euler(Vector3(-.073*lag,-.036*lean,-.053*lean))
	rig._rot[rig.FORE_R]*=Quaternion.from_euler(Vector3(.11*lag,.08*lag,-.027*lag))
	rig._rot[rig.ARM]*=Quaternion(Vector3.BACK,-.041*lean)
	var watch:=smoothstep(.32,.74,t)*(1.-smoothstep(1.32,2.19,t))
	var twist:=smoothstep(.53,.94,t)*(1.-smoothstep(1.44,2.46,t))
	var twitch:=smoothstep(.76,1.03,t)*(1.-smoothstep(1.03,1.62,t))
	var flick:=smoothstep(.89,1.15,t)*(1.-smoothstep(1.15,1.68,t))
	var release:=smoothstep(1.28,1.68,t)*(1.-smoothstep(1.68,2.38,t))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(.037*watch-.04*twitch,.139*watch,-.079*watch+.041*release))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.019*twist,.046*twist,.032*twist))
	rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(-.038*twist,.036*twitch,-.049*twist-.048*twitch))
	rig._rot[rig.FORE]*=Quaternion.from_euler(Vector3(.091*twist+.091*flick-.050*release,-.193*flick+.072*release,-.122*flick+.034*release))
	if t<=1.89:return
	# Turn the gaze first and catch the falling hand to start reaching for
	# the controller. From 2.85 s onward the two-hand pose owns both grips.
	var look:=smoothstep(1.89,2.51,t)*(1.-smoothstep(2.51,2.96,t))
	var nod:=smoothstep(2.33,2.97,t)
	var wind:=smoothstep(2.12,2.87,t)
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(-.22*nod,.206*look,-.038*look))
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.043*look,-.124*wind,-.054*look))
	for i in 2:
		var s:=float(2*i-1)
		var ready:=smoothstep(2.23+.124*i,2.95+.038*i,t)
		rig._rot[rig.ARM+i]*=Quaternion.from_euler(Vector3(.078*ready,s*.21*ready,-s*.064*ready))
		rig._rot[rig.FORE+i]*=Quaternion.from_euler(Vector3(.69*ready,s*.089*ready,-s*.28*ready))
