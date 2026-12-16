extends RefCounted
## Dylan's body acts around the hips. The fighter owns all motion and timing.
## Angles in radians, timing in seconds. All input vectors are fighter-local.
const SHOULDER_RESPONSE:=21.
const HIP_RESPONSE:=15.
const KNEE_RESPONSE:=12.
const PREPARE_TO_LAND:=.24
const RELEASE_FOLLOW:=.29
const COMBAT=preload("res://dylan_combat.gd")
const TRICKS=preload("res://swing_tricks.gd")
const QUIPS:=["HERE WE GO!", "MJ, RATE THAT!", "TOUGH ENOUGH?", "GWEN STACY, TIME ME!"]
const CONTACT:=COMBAT.CUT_HIT/COMBAT.CUT_DURATION
var _load:=0.
var brace:=0.
var _bracing:=false
var _drive:=0.
var _hip:=Vector3.ZERO
var _grips:=0
var _coasting:=false
var _release_age:=0.
var _release_rise:=0.
var _release_hip:=Vector3.ZERO
var _carry_hand:=0
var _carry_time:=0.
var _clearance:=0.
var peace:=0.
var wink:=0.
var _camera_yaw:=0.
var trick:=-1
var trick_progress:=0.
var replicated:=false
var _next_trick:=0
var _trick_duration:=0.

func sample(r,dt:float,speed:float,ground:bool,mode:String,p:float):
	peace=0.
	wink=0.
	if mode!="jump":trick=-1
	match mode:
		"gainer":_gainer(r,p)
		"strain":_strain(r,p)
		"swing","grapple":
			_line(r,dt,speed,ground,p,mode=="grapple")
			_coasting=false
			return
		"jump":
			if r._motion.key=="swing":
				_coasting=true
				_release_age=0.
				_release_rise=clampf(r.vertical_speed/11.,-1.,1.)
				_release_hip=_hip
			if _coasting:_coast(r,dt,speed)
			# A guest can first see the release halfway through a trick.
			# Its host already chose the variant and measured landing room.
			if replicated and trick>=0:
				trick_progress=p
				TRICKS.pose(r,trick,p)
			return
		"landing":
			if _coasting:_touchdown(r,speed)
			return
		"uppercut":_uppercut(r,p)
		"stomp":_stomp(r,p)
	_coasting=false

func _strain(r,p:float):
	# Keep his hips on the seat and his sneakers planted while he leans
	# forward, braces both hands on his knees and holds his breath.
	var shake:=sin(r.breath*25.)*p*p
	var breath:=sin(r.breath*1.95)
	r._rate=52.
	r._lift=-.364
	r._joint(r.TORSO,-.25-.37*p+.037*breath,.025*shake,.032*shake)
	r._joint(r.HEAD,.19+.16*p-.075*breath+.057*shake,.09*breath,.05*p)
	for i in 2:
		var side:=float(i*2-1)
		r._leg(i,1.43,-1.51,.08,.10,-.34)
		r._reach(i,Vector3(side*.239,1.04-.025*p,-.376-.02*p),Vector3(side,-.36,.52))
		r._turn_palm(i,Vector3.DOWN,.92)

func _gainer(r,p:float):
	# Drive the right knee through, throw the shoulders back and spot the
	# landing over the left foot. Let the rotation hang at the apex.
	var kick:=sin(PI*smoothstep(0.,.39,p))
	var tuck:=smoothstep(.08,.35,p)*(1.-smoothstep(.65,.93,p))
	var open:=sin(PI*smoothstep(.59,1.,p))
	var flash:=sin(PI*smoothstep(.32,.46,p))
	peace=smoothstep(.30,.37,p)*(1.-smoothstep(.66,.77,p))
	wink=smoothstep(.38,.43,p)*(1.-smoothstep(.55,.60,p))
	var turn:=(PI-.28)*(smoothstep(.015,.43,p)+smoothstep(.57,1.,p))+.56*p
	# Turn the pose into the chase camera even while strafing. Unwrap the
	# angle so a backward run cannot flip the pose across the +/- PI seam.
	var pitch:=0.
	var camera:Camera3D=r.get_viewport().get_camera_3d() if r.is_inside_tree() else null
	if camera:
		var eye:Vector3=r.to_local(camera.global_position)-r.CENTRE
		var yaw:=atan2(eye.x,eye.z)
		if r._motion.key!="gainer":_camera_yaw=yaw
		_camera_yaw+=angle_difference(_camera_yaw,yaw)
		pitch=clampf(eye.normalized().y,-.53,.67)
	r._rate=85.
	r._pivot=Basis(Vector3.UP,_camera_yaw*tuck)*Basis(Vector3.RIGHT,turn-.18*tuck)*Basis(Vector3.BACK,-.17*tuck+.09*open)
	r._delta=Vector3(.026*kick,.06*tuck,.07*tuck)
	r._joint(r.TORSO,.26*kick-.13*tuck-.28*open,.21*tuck-.19*open,.07*tuck)
	r._joint(r.HEAD,.27*kick+(.31-pitch)*peace-.28*open,-.22*tuck,.17*peace+.08*wink)
	r._leg(1,1.05+1.03*kick+.84*tuck-.78*open,-1.23-.78*tuck+.49*open,-.23,.24+.21*tuck)
	r._leg(0,-.22+.87*tuck+1.13*open,-.67-1.24*tuck-.41*open,-.31,.15+.17*tuck)
	r._arm(0,1.79*kick-.41*tuck-.52*open,.37+.33*tuck,.78+.67*tuck+.46*open,-.17)
	# Bring the V up beside his cheek, with the palm facing the viewer.
	r._reach(1,Vector3(.47-.17*peace+.055*flash,1.22+.46*peace+.32*kick+.08*flash,-.32-.09*peace-.11*flash),
		Vector3(.83,-1.,.12))
	r._turn_palm(1,Vector3.FORWARD,peace)

func _line(r,dt:float,speed:float,ground:bool,p:float,grapple:bool):
	var line:Vector3=r.web_direction.normalized()
	var fresh:bool=r._motion.key!=("grapple" if grapple else "swing")
	if fresh:
		# A quick recast changes the reaching hand immediately. Keep the
		# old leg lead until the release tuck has crested under the hips.
		_carry_hand=r._web_hand
		_carry_time=0.
		if _coasting and r._motion.key=="jump" and not grapple and not ground and _release_rise>0.:
			_carry_time=clampf(.375-_release_age,0.,.25)
		# Pick a shoulder once, switching hands on successive central shots.
		# During a running leap the chest still faces the previous heading.
		# Predict which side will carry the load from the travel direction,
		# so the line need never cross Dylan's face as the chest catches up.
		var across:=line.x
		if not grapple and not ground and speed>6.:
			var heading:Vector3=r.step_vec.normalized()
			if not heading.is_zero_approx():across=heading.cross(Vector3.UP).dot(line)
		var alternate:int=1-r._web_hand if _grips>0 else 1
		r._web_hand=alternate if absf(across)<.105 else (0 if across<0. else 1)
		_grips+=1
		_load=0.
		brace=0.
		_bracing=false
		if _carry_time<=0.:_hip=Vector3.ZERO
		_drive=0.
	var hand:int=r._web_hand
	var side:=float(2*hand-1)
	var a=r.get_parent_node_3d()
	var travel:=smoothstep(1.5,21.,speed)
	var rise:=clampf(r.vertical_speed/12.,-1.,1.)
	var bank:=clampf(r.step_vec.x/12.,-1.,1.)
	var aim:=smoothstep(0.,.55,p)
	var load:=aim
	var steer:=0.
	var under:=0.
	var long_arc:=.5
	if a and "web" in a and not grapple:
		aim=clampf(a.swing/maxf(.01,a.web.flight_time),0.,1.)
		load=a.web.tension
		_clearance=a.web.clearance
		var force:Vector3=a.basis.inverse()*a.web.acceleration
		var input:Vector3=a.basis.inverse()*a.walk
		steer=clampf(input.x*.55+force.x*.016,-1.,1.)
		under=smoothstep(.6,.99,line.y)*load
		long_arc=smoothstep(3.,20.,a.rope_length)
	if grapple:
		_rush(r,speed,rise,line,side,ground,p)
		_grip(r,side,.53+.104*aim)
		return

	# The shoulder takes load first. Hips lag; the knee follows the hips.
	# While approaching the anchor, positive vy is a jump, not an upswing.
	var out:=smoothstep(-.43,.47,line.z)
	var climb:=out*smoothstep(-.16,.38,rise)
	var dive:=smoothstep(.04,.76,-rise)
	var sweep:=clampf(.6*line.z+.55*rise*out-.36*dive,-1.,1.)
	var gain:=.26+.74*travel
	var hip:=Vector3(.73*sweep*gain-.10*travel+.40*climb+.20*maxf(0.,rise)*(1.-out),
		.24*side*gain*(.63-1.6*out)-.14*bank,
		-.27*line.x-.16*steer-.16*bank+.08*side*under)
	_carry_time=maxf(0.,_carry_time-dt)
	var carry:=smoothstep(0.,.163,_carry_time)*travel
	if carry>0.:
		_release_age+=dt
		hip.y=lerpf(hip.y,.44*(2*_carry_hand-1),carry)
	var pump:=clampf(.70*sweep+.84*climb+.32*under,-1.,1.)
	_load=lerpf(_load,load,1.-exp(-SHOULDER_RESPONSE*dt))
	_hip=_hip.lerp(hip,1.-exp(-HIP_RESPONSE*dt))
	_drive=lerpf(_drive,pump,1.-exp(-KNEE_RESPONSE*dt))
	var takeoff:=smoothstep(.27,1.,rise)*(1.-out)
	# The back heel folds toward the seat as upward velocity bleeds off.
	# A second, off-beat scissor opens the legs through the falling phase.
	var apex:=(1.-smoothstep(.0,.76,absf(rise)))*(1.-out)*travel
	var scissor:=smoothstep(.14,.75,dive)*(1.-under)*travel
	# A building below a rooftop start calls for a lifted leading thigh.
	# Leave the other heel tucked behind, never lock both knees in a dive.
	var drop:=(1.-smoothstep(-.09,.35,line.y))*smoothstep(.65,3.4,_clearance)*(1.-out)
	# As the swing runs out of energy, the loaded shoulder settles and
	# the feet trade height. Follow the rig's breath clock, including wrap.
	var settle:=(1.-smoothstep(1.4,7.,speed))*(1.-smoothstep(.08,.62,absf(rise)))*aim
	var relax:=sin(r.breath*.8)*settle
	var shift:=sin(r.breath*.6+.71)*settle
	var firing:=1.-aim
	var yaw:float=-side*line.z*.4-line.x*.25+side*(.17*apex-.14*scissor)
	# A mid-arc turn can put the load on the far side. Rotate the rib
	# cage under the support before the forearm reaches its head clearance.
	var across_chest:=smoothstep(.3,.91,-line.x*side)
	yaw+=.52*side*across_chest
	var pitch:float=.17*line.z-.14*travel-.16*dive-.26*climb
	var roll:float=side*(.105+.115*_load)-.19*line.x-.12*bank+.047*shift
	r._rate=96. if firing>.1 else 61.
	if ground:
		r._brace(.04+.085*aim,.11*side,.115)
		pitch=-.14-.19*aim
		roll*=.65
	else:
		r._pivot=Basis.from_euler(_hip)
		# Maintain a small offset between the wrist and the load-bearing hip.
		r._delta=Vector3(-side*.048+.019*shift,_load*.037+.013*relax,-.04*travel)
		var kick:=maxf(0.,_drive)
		var trail:=maxf(0.,-_drive)
		var length_mix:=.12*long_arc*travel
		var lift:=.51+.62*travel+.58*kick-.68*trail+.72*takeoff+.16*apex+.25*scissor+.83*drop+.11*relax
		r._leg(1-hand,lift,-.82-.32*travel-.35*takeoff-.15*kick-.28*trail+.52*apex-.40*scissor-.39*drop,-.18+.13*climb,.18+.15*travel+.18*drop)
		r._leg(hand,-.12-.16*travel+1.32*kick+.18*trail+.43*apex+.24*scissor-.081*relax,
			-.55-.95*takeoff-.13*under+.19*kick+length_mix-1.32*apex-.20*scissor-.51*drop+.09*shift,-.29,.095+.075*under)
		if carry>0.:
			var tuck:=sin(PI*smoothstep(.015,.52,_release_age))
			var follow:=1.-smoothstep(0.,RELEASE_FOLLOW,_release_age)
			_release_legs(r,_carry_hand,tuck,follow,maxf(0.,rise),0.,0.,carry)
	r._joint(r.TORSO,pitch,yaw-_hip.y,roll)
	r._joint(r.HEAD,-.70*(pitch+_hip.x)+.22*firing*line.y,-.79*yaw-.23*firing*line.x+.07*shift,-.65*(roll+_hip.z))
	# Fan open with the counterweight arm and sweep it past the hips as
	# the load peaks. The rear leg and the free arm never share a phase.
	var lateral:=smoothstep(.28,.68,absf(line.x))*(1.-smoothstep(.18,.58,line.y))*travel
	r._arm(1-hand,-.20-.73*travel-.46*under+.54*climb+.53*apex-.44*drop+.32*lateral,.45+.45*firing+.42*climb+.64*lateral,
		.36+.46*travel+.28*dive+.39*apex+.19*absf(steer)+.088*relax-.64*lateral,.18*climb)
	# Both hands brace a steep, loaded catch. Release the spare hand first,
	# before the support moves behind the head on the rising side.
	if _load<.15 or line.y<.48 or line.z>.16:_bracing=false
	elif _load>.32 and line.y>.7 and line.z<.02 and speed>8.:_bracing=true
	brace=move_toward(brace,1. if _bracing else 0.,dt*6.8)
	_grip(r,side,.55+.052*aim+.032*_load)
	if brace>.005:
		var arm:int=r.ARM+1-hand
		var fore:int=r.FORE+1-hand
		var before:Quaternion=r._rot[arm]
		var wrist:Quaternion=r._rot[fore]
		_grip(r,-side,.58,true)
		r._rot[arm]=before.slerp(r._rot[arm],brace)
		r._rot[fore]=wrist.slerp(r._rot[fore],brace)

func _grip(r,side:float,reach:float,assist:=false):
	# Work in unscaled pelvis space. A ray from the shoulder prevents
	# parallel-offset error, especially near short, high attachment points.
	var h:int=1-r._web_hand if assist else r._web_hand
	var chest:Quaternion=r._rot[r.TORSO]
	var center:Vector3=r.CENTRE*r._height
	var target:Vector3=r.web_direction+Vector3.UP*1.3-r._delta-Vector3.UP*r._lift*r._height
	target=(center+r._pivot.inverse()*(target-center))/r._rig.scale
	var shoulder:Vector3=r.CENTRE+chest*r._bones[r.ARM+h].position
	var axis:Vector3=chest.inverse()*(target-shoulder).normalized()
	axis.x=side*maxf(side*axis.x,-.045-.42*absf(axis.z))
	axis.y=maxf(axis.y,-.4*side*axis.x)
	# On a downhill shot directly under the wrist, reach to the side.
	# Protect the shoulder from an antipodal roll on a sharp reversal.
	if axis.length_squared()<.001:axis=Vector3(side,-.25,0.)
	if axis.z>.85:axis.x=side*maxf(side*axis.x,(axis.z-.85)*2.)
	axis=axis.normalized()
	if brace>.005:
		var vertical:=Vector3(.0,1.,minf(-.42,axis.z)).normalized()
		var stack:Vector3=Vector3(.071*side,.5,-.06)+vertical*(.5 if assist else .55)
		var to_stack:Vector3=stack-r._bones[r.ARM+h].position
		var weight:=1. if assist else brace
		axis=axis.lerp(to_stack.normalized(),weight).normalized()
		reach=lerpf(reach,minf(reach,to_stack.length()),weight)
	# Bend through the outside of the elbow. Use forward as the rest
	# direction so a vertical arm never crosses an antipodal quaternion.
	var upper:Vector3=r._bones[r.FORE+h].position
	var fist:Vector3=r.FIST
	var d:=minf(reach,upper.length()+fist.length()-.001)
	var c:=(d*d+upper.length_squared()-fist.length_squared())/(2.*d)
	var pole:=Vector3(side,-.48,.27).slide(axis).normalized()
	var elbow:=axis*c+pole*sqrt(maxf(0.,upper.length_squared()-c*c))
	var arm:=Quaternion(Vector3.FORWARD,elbow.normalized())*Quaternion(upper.normalized(),Vector3.FORWARD)
	r._rot[r.ARM+h]=arm.normalized()
	r._rot[r.FORE+h]=Quaternion(fist.normalized(),(arm.inverse()*(axis*d-elbow)).normalized())

func _coast(r,dt:float,speed:float):
	var previous_age:=_release_age
	_release_age+=dt
	var a=r.get_parent_node_3d()
	if a and "web" in a:_clearance=a.web.clearance
	var h:int=r._web_hand
	var side:=float(2*h-1)
	var travel:=smoothstep(1.,19.,speed)
	var fall:=smoothstep(.2,13.,-r.vertical_speed)
	var rise:=smoothstep(-1.,11.,r.vertical_speed)
	var brake:=1.-smoothstep(.025,PREPARE_TO_LAND,_clearance/maxf(.1,-r.vertical_speed))
	var plant:=brake*smoothstep(1.,5.,-r.vertical_speed)
	var follow:=(1.-smoothstep(.0,RELEASE_FOLLOW,_release_age))*(1.-plant)
	var tuck:=sin(PI*smoothstep(.015,.52,_release_age))*(1.-plant)
	var hang:=(1.-fall)*(1.-rise)
	var bank:=clampf(r.step_vec.x/10.,-1.,1.)
	var drift:=sin(3.8*_release_age+.37)*.068*(1.-plant)
	var twist:=side*(.12+.46*tuck+.16*hang-.17*fall)*(1.-plant)
	var dive:=fall*travel*(1.-plant)
	var hips:=Vector3(-.15-.58*dive+.22*rise-.1*tuck,twist,-.23*bank+.16*side*tuck)
	_hip=_release_hip.lerp(hips,1.-follow)
	r._pivot=Basis.from_euler(_hip)
	r._rate=35.
	var pitch:=-.12-.17*tuck-.17*dive-.19*follow*_release_rise
	r._joint(r.TORSO,pitch,-.54*twist,-.14*side*tuck-.15*bank)
	r._joint(r.HEAD,-.68*(_hip.x+pitch)-.23*fall,-.49*twist,.25*bank)
	r._arm(h,-.54-.73*dive+.34*rise,.32+.38*tuck,.57+1.52*follow+.59*hang+.17*dive+drift,.19*tuck)
	r._arm(1-h,-.51+.88*tuck-.66*dive,.40+.56*tuck,.52+.75*hang+.31*dive-drift,.18-.34*hang)
	_release_legs(r,h,tuck,follow,rise,dive,plant,1.)
	if replicated or not a or not "web" in a or not a.web_coast:return
	# Estimate time to the ground from the same clearance as Web Swing.
	# A quick re-catch or skim keeps the ordinary shoulder follow-through.
	if _release_age>=.10 and previous_age<.10:
		var vy:float=r.vertical_speed
		var gravity:float=a.web.GRAVITY
		var room:float=(vy+sqrt(vy*vy+2.*gravity*_clearance))/gravity-.11
		var puzzle:=_next_trick==3
		if room>=(.87 if puzzle else .59):
			trick=_next_trick
			_next_trick=(trick+1)%QUIPS.size()
			_trick_duration=minf(room,1.24 if puzzle else .93)
	if trick<0:return
	trick_progress=clampf((_release_age-.10)/_trick_duration,0.,1.)
	if trick_progress>=1. or plant>.42:
		trick=-1
		return
	TRICKS.pose(r,trick,trick_progress)

func _release_legs(r,h:int,tuck:float,follow:float,rise:float,dive:float,plant:float,weight:float):
	for i in 2:
		var thigh:Quaternion=r._rot[r.THIGH+i]
		var shin:Quaternion=r._rot[r.SHIN+i]
		var foot:Quaternion=r._rot[r.FOOT+i]
		if i!=h:
			r._leg(i,.68+.78*tuck+.23*rise-.22*dive-.15*plant+.93*follow,-.92-.59*tuck+.28*plant,-.18+.32*plant,.15+.14*tuck)
		else:
			r._leg(i,-.05+.47*tuck-.14*rise+.19*dive+.27*plant+1.19*follow,-.6-1.04*tuck-.17*rise+.19*plant,-.22+.31*plant,.11+.25*tuck)
		if weight<1.:
			r._rot[r.THIGH+i]=thigh.slerp(r._rot[r.THIGH+i],weight)
			r._rot[r.SHIN+i]=shin.slerp(r._rot[r.SHIN+i],weight)
			r._rot[r.FOOT+i]=foot.slerp(r._rot[r.FOOT+i],weight)

func _touchdown(r,speed:float):
	var compression:float=sin(PI*pow(1.-r._landing/.27,.56))*r._landing_force
	var run:=smoothstep(1.,9.,speed)
	var side:=float(1-2*r._web_hand)
	if run>.65:r._landing=minf(r._landing,.16)
	r._brace(.046+(.26-.08*run)*compression,.18*side,.115)
	r._joint(r.TORSO,-.16-.55*compression-.08*run,.18*side*compression,.06*side)
	r._joint(r.HEAD,.12+.27*compression,-.15*side*compression)
	r._arm(1-r._web_hand,-.36-.64*compression,.64,.34+.39*compression)
	r._arm(r._web_hand,.29+.48*compression,1.17,.34+.19*compression)
	r._rate=56.

func _rush(r,speed:float,rise:float,line:Vector3,side:float,ground:bool,p:float):
	var thrust:=smoothstep(.06,.75,p)
	var run:=smoothstep(2.,22.,speed)
	var h:int=r._web_hand
	var pitch:=-.17-.51*run+.29*rise
	var brace_for_landing:=0.
	if ground:
		# Lead with one heel and drag the rear shoe at speed. Recover the
		# rear leg as the body decelerates into the planted punch stance.
		r._lift=-.055-.194*run
		r._plant(1-h,.15+.25*run,0.,.15,.13*run)
		r._plant(h,-.13-.34*run,.065*run,.12,-.37*run)
	else:
		# Estimate ground contact from the rival's feet as the powered
		# dive brakes. Draw the legs under the body before the punch
		# buffer opens. A genuinely airborne target never triggers this.
		var a=r.get_parent_node_3d()
		if a and "duel" in a and a.duel.active and rise<=0.:
			var b=a.duel.target
			if is_instance_valid(b) and b.is_on_floor():
				var offset:Vector3=a.position-b.position
				if offset.y>=-.1:
					var distance:=maxf(offset.y,(offset.length()-1.4)*.56)
					brace_for_landing=1.-smoothstep(.0,2.,distance)
		var air:=1.-brace_for_landing
		r._pivot=Basis.from_euler(Vector3(-.38*run+.33*rise,-.12*side,-.13*side)*air)
		r._leg(h,-.17-.25*run,-.33-.5*thrust,-.25,.12)
		r._leg(1-h,.55+.52*thrust,-1.25-.28*thrust,-.17,.14)
		if brace_for_landing>0.:
			pitch=lerpf(pitch,-.28,brace_for_landing)
			r._lift=-.063*brace_for_landing
			for i in 2:
				var thigh:Quaternion=r._rot[r.THIGH+i]
				var shin:Quaternion=r._rot[r.SHIN+i]
				var shoe:Quaternion=r._rot[r.FOOT+i]
				r._plant(i,.162 if i==0 else -.162,0.,.154)
				r._rot[r.THIGH+i]=thigh.slerp(r._rot[r.THIGH+i],brace_for_landing)
				r._rot[r.SHIN+i]=shin.slerp(r._rot[r.SHIN+i],brace_for_landing)
				r._rot[r.FOOT+i]=shoe.slerp(r._rot[r.FOOT+i],brace_for_landing)
	r._joint(r.TORSO,pitch,.33*side,-.075*side)
	r._joint(r.HEAD,-.82*pitch+.18*line.y,-.35*side,.15*side)
	r._arm(1-h,-.25-1.17*run+.65*brace_for_landing,.72-.32*run+.48*brace_for_landing,.37+.24*run)
	r._rate=72.

func _uppercut(r,p:float):
	# Low right hand beside the ribs, weight over the back foot. Drive
	# from the rear leg through the chin, then finish above the shoulder.
	var load:=smoothstep(0.,.19,p)*(1.-smoothstep(.21,CONTACT,p))
	var hit:=smoothstep(.195,CONTACT,p)*(1.-smoothstep(.54,.9,p))
	var rise:=smoothstep(CONTACT,.57,p)*(1.-smoothstep(.63,.98,p))
	var twist:=.62*hit-.39*load+.31*rise
	var sink:=.068+.24*load-.059*hit
	r._brace(sink,.162,.154)
	r._joint(r.TORSO,-.18-.43*load+.24*rise,twist,.15*hit-.18*load+.09*rise)
	r._joint(r.HEAD,.11+.27*load+.12*rise,-.76*twist,-.1*hit+.08*load)
	r._delta=Vector3(.065*load-.043*hit,0.,.09*load-.21*hit-.06*rise)
	var fist:=Vector3(.30,1.29,-.34)
	fist+=Vector3(.11,-.39,.21)*load+Vector3(-.18,.36,-.395)*hit+Vector3(.02,.46,.39)*rise
	r._reach(1,fist,Vector3(.75,-1.,.46))
	r._turn_palm(1,Vector3(-.31,.92,.49),.58)
	r._reach(0,Vector3(-.33-.11*hit,1.39-.26*hit,-.46+.26*hit),Vector3(-1,-.89,.47))
	r._rate=99.

func _stomp(r,p:float):
	# One tucked knee, then a fast heel drive, held through the descent.
	# On collision the existing slam landing brings the fist down.
	var load:=smoothstep(0.,.30,p)*(1.-smoothstep(.4,.76,p))
	var drive:=smoothstep(.38,.89,p)
	var fall:=smoothstep(2.,22.,-r.vertical_speed)
	r._pivot=Basis.from_euler(Vector3(.19*load-.07*fall,.13*load-.24*drive,-.1*load+.09*drive))
	r._joint(r.TORSO,-.1-.35*load-.43*drive,-.38*load+.42*drive,.12*drive)
	r._joint(r.HEAD,-.26+.1*load+.06*drive,.17*load,-.1*drive)
	r._leg(1,.48+1.26*load-.34*drive,-1.15-.95*load+.94*drive,-.12,.2)
	r._leg(0,.47+.71*load+.45*drive,-1.17-.56*load-.43*drive,-.26,.26)
	r._arm(1,1.18+1.28*load-.72*drive,1.09-.76*drive,.45)
	r._arm(0,.87+.36*load-1.75*drive,.89-.55*drive,.7+.23*drive)
	r._rate=71.

static func launched(r,p:float):
	var hit:=smoothstep(0.,.22,p)*(1.-smoothstep(.43,1.,p))
	var hang:=smoothstep(.25,1.,p)
	r._pivot=Basis.from_euler(Vector3(.33*hit,-.19*hit,.23*hit))
	r._joint(r.TORSO,.09+.28*hit-.39*hang,.26*hit,-.07)
	r._joint(r.HEAD,.25*hit-.34*hang,-.17,-.08*hit)
	r._arm(1,-.71+.82*hang,.7+.47*hit,.68+.81*hit)
	r._arm(0,-.26+.61*hang,.38+.35*hit,.58+.37*hit)
	r._leg(1,.11+.73*hang,-.63-.66*hang,-.21,.17)
	r._leg(0,.49+.84*hit,-.91-.48*hit,-.14,.11)
	r._rate=57.
