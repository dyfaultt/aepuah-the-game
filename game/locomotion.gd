extends RefCounted
## Normalized stride, from one left heel strike to the next. Distances are
## local to a 1.91 m rig. The locomotion solver runs only on pose sample ticks.
const HIP:=.956
const ANKLE:=.096
const HEEL:=.108
const TOE:=.221
const UPPER:=.440256
const LOWER:=.420268
const REACH_SQ:=.859*.859
const TEMPO:=[.98,1.02,.968,1.045]
# Width, forward stagger, toe opening and hip bias for the four stances.
# The anchored foot positions stay constant through the breath cycle.
const REST:=[Vector4(.177,.094,.184,.037), Vector4(.148,-.076,.158,-.046),
	Vector4(.167,.055,.196,-.032), Vector4(.135,-.077,.126,.039)]
# Wider clothes and the slower follow-through of Braeden’s sleeves need
# slightly more separation at the top of each stride.
const CLEARANCE:=[.145,.155,.237,.209]
const NEUTRAL:=Vector4(.156,.067,.098,0.)
var footing:=NEUTRAL
var speed:=0.
var accel:=0.
var intensity:=0.
var run:=0.
var sprint:=0.
var stance:=.6
var stride:=0.
var plant:=-1
var clock:=0.
var hip_y:=HIP
var hip_turn:=Quaternion.IDENTITY
var shift:=Vector3.ZERO
var angle:=0.
var bank:=0.
var feet:=[Vector3.ZERO,Vector3.ZERO]
var pitch:=[0.,0.]
var shoe_roll:=Vector3.ZERO

func reset():
	speed=0.
	accel=0.
	intensity=0.
	plant=-1
	bank=0.
	angle=0.

func update(v:float,dt:float,phase:float,heading:float,height:float,kind:int):
	plant=-1
	footing=REST[kind] if kind<4 else NEUTRAL
	var turn:=clampf(angle_difference(angle,heading)/maxf(.001,dt*5.5),-1.,1.)
	angle=heading
	if dt>0.:
		bank=lerpf(bank,turn,1.-exp(-dt*9.))
		accel=lerpf(accel,clampf((v-speed)/(dt*29.),-1.,1.),1.-exp(-dt*13.))
		speed=lerpf(speed,v,1.-exp(-dt*22.))
		intensity=move_toward(intensity,smoothstep(.045,.76,v),dt*(8.5 if v>.1 else 6.3))
	else:
		accel=0.
		bank=0.
		speed=v
		intensity=smoothstep(.045,.76,v)
	# A slow step has overlapping contacts. Faster runs spend more time
	# airborne. Infer the stance duration from travel, instead of clamping
	# the step length while the body keeps moving.
	var rate:=minf(10.6,speed/height)
	run=smoothstep(1.76,3.9,rate)
	sprint=smoothstep(5.38,8.94,rate)
	var steps:=lerpf(1.44+.384*minf(rate,2.3),2.48+.143*rate,run)+.13*sprint
	steps*=TEMPO[kind] if kind<4 else 1.
	steps=minf(4.31,steps)*clampf(rate/.94,0.,1.)
	stride=2.*rate/maxf(.001,steps)
	var travel:=.95+.054*run+.025*sprint
	stance=clampf(travel/maxf(.01,stride),.18,.60)
	var start:=phase/TAU
	var end:=start+dt*steps*.5
	if end>=1.:plant=0
	elif start<.5 and end>=.5:plant=1
	clock=fposmod(end,1.)

static func curve(a:float,b:float,ta:float,tb:float,t:float)->float:
	# Cubic with endpoint velocities. Keep the shoe moving backwards as
	# it comes down, so planting it doesn't cause a one-frame skid.
	return lerpf(a,b,t*t*(3.-2.*t))+t*(1.-t)*(ta*(1.-t)-tb*t)

func shoe(i:int,cycle:float,side:float):
	var length:=stride*stance
	var strike:=length*(.465-.084*run-.046*sprint)
	var contact_angle:=.265-.185*run-.116*sprint
	var release_angle:=-.741-.128*run-.11*sprint
	var x:=strike-length
	var rotation:=0.
	var lift:=0.
	if cycle<=stance:
		var t:=cycle/stance
		rotation=contact_angle*(1.-smoothstep(0.,.28,t))+release_angle*smoothstep(.56-.09*run,1.,t)
		x=strike-length*t
	else:
		# Unweight the heel, fold the trailing leg under the hip, lead
		# with the knee, then open the shin and paw back into contact.
		var u:=(cycle-stance)/(1.-stance)
		var velocity:=-stride*(1.-stance)
		var curl:=-.288-.195*run-.062*sprint
		var high:=.035+.174*run+.101*sprint
		var kick:=strike+.025+.061*run+.018*sprint
		if u<.235:
			var t:=u/.235
			x=curve(x,curl,velocity*.235,.144,t)
			rotation=lerpf(release_angle,-.49-.686*run-.12*sprint,smoothstep(0.,1.,t))
			lift=curve(0.,high,.022+.36*run,.016+.143*run,t)
		elif u<.54:
			var t:=(u-.235)/.305
			x=curve(curl,.052+.057*run,.187,.37+.207*run,t)
			rotation=curve(-.49-.686*run-.12*sprint,-.09-.646*run-.119*sprint,0.,.292+.41*run,t)
			lift=curve(high,.025+.146*run+.103*sprint,.021+.186*run,-.197*run,t)
		elif u<.85:
			var t:=(u-.54)/.31
			x=curve(.052+.057*run,kick,.376+.21*run,0.,t)
			rotation=curve(-.09-.646*run-.119*sprint,.282-.047*run,.299+.416*run,0.,t)
			lift=curve(.025+.146*run+.103*sprint,.04+.018*run,-.201*run,-.083,t)
		else:
			var t:=(u-.85)/.15
			x=curve(kick,strike,0.,velocity*.15,t)
			rotation=lerpf(.282-.047*run,contact_angle,smoothstep(0.,1.,t))
			lift=curve(.04+.018*run,0.,-.04,-.021,t)
	# Roll around the back of the sole, then the ball of the foot.
	# The support point stays fixed on the pavement even with the heel up.
	var pivot:=-HEEL if rotation>=0. else TOE
	var c:=cos(rotation)
	var s:=sin(rotation)
	var y:=ANKLE*c-pivot*s+lift
	var roll:=pivot*(1.-c)-ANKLE*s
	var outward:=-side*lerpf(footing.z,.038,intensity)
	x+=cos(outward)*roll
	var width:=.093-.031*run-.009*sprint
	var arc:=sin(PI*clampf((cycle-stance)/(1.-stance),0.,1.))
	shoe_roll=Vector3(-sin(outward)*roll,y-lift-ANKLE,-cos(outward)*roll)*intensity
	var target:=Vector3(side*(width+arc*(.034+.023*run))-sin(outward)*roll,y,-x)
	feet[i]=Vector3(side*footing.x,ANKLE,-side*footing.y).lerp(target,intensity)
	pitch[i]=rotation*intensity

func solve_leg(rig,i:int,hips:Quaternion,d:Vector3,toe:Quaternion):
	var roll:=atan2(d.x,-d.y)
	var forward:=-d.z
	var down:=sqrt(d.x*d.x+d.y*d.y)
	var k:=acos(clampf((d.length_squared()-UPPER*UPPER-LOWER*LOWER)/(2.*UPPER*LOWER),-1.,1.))
	var h:=atan2(forward,down)+atan2(LOWER*sin(k),UPPER+LOWER*cos(k))-.034078
	var shin:=-k+.069777
	var upper:=Quaternion(Vector3.BACK,roll)*Quaternion(Vector3.RIGHT,h)
	var lower:=Quaternion(Vector3.RIGHT,shin)
	rig._rot[rig.THIGH+i]=hips.inverse()*upper
	rig._rot[rig.SHIN+i]=lower
	rig._rot[rig.FOOT+i]=(upper*lower).inverse()*toe

func legs(rig,heel:float,balance:float,breathing:float):
	var w:=intensity
	# Hips crest at mid-stance when walking and compress under the same
	# foot when running. Transfer body mass over one leg before toe-off.
	var step_angle:=TAU*clock
	shift=Vector3.ZERO
	var walk_y:=.922-.026*cos(2.*step_angle-.53)
	var air_y:=.883-(.057+.025*sprint)*cos(2.*step_angle-1.41+.26*sprint)
	hip_y=lerpf(.946+.004*breathing,lerpf(walk_y,air_y,run)-.049*absf(accel),w)
	shift.x=lerpf(footing.w+.021*sin(rig.breath*.44),-(.047-.025*run)*balance+.021*bank,w)
	shift.z=-.045*accel*w
	var yaw:=-(.12+.058*run+.046*sprint)*heel*w
	var tilt:=(.063-.019*run)*balance*w
	if not rig.default_extra:
		# Tip the belt toward the loose leg, opposing the line of the shoulders.
		var support:float=(.61*footing.w+.015*sin(rig.breath*.44))*(1.-w)
		tilt+=support
		yaw+=footing.y*(1.-w)*.97
		hip_y-=.006*(1.-w)
	hip_turn=Quaternion.from_euler(Vector3(-.021*w,yaw,tilt))
	# Each GLB has a distinct shoulder/hip width. Undo that axis scale
	# after the pelvic rotation, so weight transfer never drags the sole.
	var axis:=hip_turn*Vector3.RIGHT
	var inv_width:float=rig._height/rig._rig.scale.x-1.
	var depth:=hip_turn*Vector3.BACK
	var inv_depth:float=rig._height/rig._rig.scale.z-1.
	var height_adjust:=axis*axis.y*inv_width+depth*depth.y*inv_depth
	for i in 2:
		shoe(i,fposmod(clock+i*.5,1.),float(i*2-1))
		var hip:Vector3=axis*rig._bones[rig.THIGH+i].position.x
		var to:Vector3=feet[i]-shift
		var fixed:=to-shoe_roll
		# At sprint speed the shoe lands on the forefoot. Compensate
		# for the rig's width at that pivot as the pelvis turns.
		if sprint>0.:
			var toe:=Vector3(0.,-ANKLE,-TOE).rotated(Vector3.UP,-signf(hip.x)*(.098-.06*w))
			fixed+=toe*smoothstep(.24,.85,sprint)
		to+=axis*axis.dot(fixed)*inv_width+depth*depth.dot(fixed)*inv_depth-hip
		feet[i]=to
		var local:Vector3=to-height_adjust*hip_y
		var limit:=sqrt(maxf(.01,REACH_SQ-local.x*local.x-local.z*local.z))
		if fposmod(clock+i*.5,1.)<=stance:
			hip_y=minf(hip_y,to.y+limit)
		else:
			# Keep a soft knee as the shin swings out. Ease the leg
			# into extension instead of snapping onto the reach limit.
			var swing:float=(fposmod(clock+i*.5,1.)-stance)/(1.-stance)
			# A bent recovery leg keeps the heel up behind the runner.
			# Lower it as it passes the planted foot so the thigh stays
			# under the waistband. Fade out before the next foot strike.
			if not rig.default_extra:
				var pass_by:=smoothstep(.20,.52,swing)*(1.-smoothstep(.55,.82,swing))
				to.y-=.104*run*(.45+.55*sprint)*pass_by
			var relax:=run*smoothstep(0.,.095,swing)*(1.-smoothstep(.82,1.,swing))
			var floor_y:=hip_y-limit+.021*relax
			var softness:=.004+.073*relax
			var blend:=maxf(0.,softness-absf(floor_y-to.y))
			feet[i].y=maxf(floor_y,to.y)+.25*blend*blend/softness
	for i in 2:
		var hip:Vector3=axis*rig._bones[rig.THIGH+i].position.x
		var d:Vector3=feet[i]-Vector3.UP*hip_y
		d-=height_adjust*hip_y
		var toe:=Quaternion(Vector3.UP,-signf(hip.x)*lerpf(footing.z,.038,intensity))*Quaternion(Vector3.RIGHT,pitch[i])
		solve_leg(rig,i,hip_turn,d,toe)
	rig._pivot=Basis(hip_turn)
	rig._delta=shift*rig._height
	rig._lift=hip_y-HIP

func pose(rig,ground_stride:bool):
	var phase:=clock*TAU
	var heel:=cos(phase+.32)
	var balance:=sin(phase+.11+.67*run)
	var w:=intensity
	var b:=sin(rig.breath)
	var glance:=sin(rig.breath*.44)
	var dip:=cos(2.*phase-1.74)
	var drive_weight:=0. if rig.default_extra else run
	var torso_lag:=cos(phase+.052+.96*drive_weight)
	var bank_in:=bank*w
	if ground_stride:
		legs(rig,heel,balance,b)
	else:
		hip_turn=Quaternion.IDENTITY
		for i in 2:
			var side:=float(2*i-1)
			rig._plant(i,.08*side-.22*side*heel*w,.13*w*maxf(0.,balance*side),.112)
	# Opposing shoulder and pelvis rotations stretch the obliques. Let
	# the chin counter-rotate, keeping the gaze steady through footfall.
	var lean:=-(.047+.128*run+.145*sprint+.19*accel+(.026+.015*run)*dip)*w-.017-.008*b
	if rig.kind==2:lean-=.09
	if rig.kind==1:lean+=.031*w
	var yaw:=(.125+.113*run+.061*sprint)*w*torso_lag+.05*glance*(1.-w)+.105*bank_in
	var roll:=.045*balance*w+.023*glance*(1.-w)+.238*bank_in
	if not rig.default_extra:
		roll-=footing.w*.83*(1.-w)
		yaw-=.49*footing.y*(1.-w)
	var chest:=Quaternion.from_euler(Vector3(lean,yaw,roll))
	rig._rot[rig.TORSO]=hip_turn.inverse()*chest
	rig._joint(rig.HEAD,-.85*lean-.029*w*cos(2.*phase-2.1),-.75*yaw+.14*bank_in+.133*sin(rig.breath*.37)*(1.-w),-.87*roll)
	# Relax the elbow behind the body. Drive it in close as the opposite
	# knee rises. The forearms trail the upper arm by part of the step.
	# At running speed a shorter ground contact brings the knee drive earlier.
	var arm_phase:=phase+1.57*drive_weight
	for i in 2:
		var side:=float(2*i-1)
		var drive:=side*cos(arm_phase+.237)
		var trail:=side*cos(arm_phase-.27)
		var swing:=drive*(.378+.403*run+.207*sprint)
		var reach:=.363+.931*run+.083*sprint
		var flex:=reach+(.134+.17*run)*trail
		var spread:=(.195 if rig.kind==0 else .132)+.012*b-.035*side*bank_in
		spread+=w*(.046-.045*drive+.046*sprint)
		if rig.kind==2:swing*=.86;flex-=.17*run;spread+=.055
		if rig.kind==3:swing*=.9;flex+=.116
		var pull:=-.165-.176*run+.02*sprint
		var elbow:=lerpf(.244,flex,w)
		var shoulder:=lerpf(-.067-.043*b,swing+pull,w)
		if not rig.default_extra:
			# Shorten the backswing as the trunk tips into a sprint.
			var backswing:=maxf(-drive,0.)*w*run
			shoulder+=(.50+.08*bank*side)*backswing
			elbow+=.142*backswing
			var loose:=side*footing.w*18.
			spread-=(.071-.021*loose)*(1.-w)
			shoulder-=(.029+.071*loose)*(1.-w)
			elbow+=(.04+.102*loose)*(1.-w)
		rig._arm(i,shoulder,elbow,spread,(.105+.153*drive)*w+.046*side*glance,-.059*w*drive)
		if not rig.default_extra and run>0.:
			# Carry the forearm around the outside of the rising knee. A
			# bank brings the inside shoulder down, so allow more arc there.
			var thigh:Vector3=rig._rot[rig.THIGH+i]*Vector3.DOWN
			var rise:=smoothstep(.29,.84,-thigh.z)*w*run
			var sweep:float=(side+.49*bank)*CLEARANCE[rig.kind]*rise
			rig._rot[rig.ARM+i]=Quaternion(Vector3(0.,-.6,.8),sweep)*rig._rot[rig.ARM+i]
	if rig.kind==1 and w<1.:
		rig._rot[rig.ARM_R]=Quaternion.from_euler(Vector3(.32-.04*b,.44,.06)).slerp(rig._rot[rig.ARM_R],w)
		rig._rot[rig.FORE_R]=Quaternion.from_euler(Vector3(1.46+.078*b,0,.17)).slerp(rig._rot[rig.FORE_R],w)
