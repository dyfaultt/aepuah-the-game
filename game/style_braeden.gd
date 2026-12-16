extends RefCounted

static func animate(rig,dt:float,mode:String):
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
