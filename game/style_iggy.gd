extends RefCounted

const DURATION:=1.20
const TAKEOFF:=.15
const CLICKS:=[.40,.65,.90]
const LAND:=1.15

# The fighter moves the capsule through one jump. Tuck both shins behind
# the hips, snapping the heels in and opening back out between the clicks.
static func heels(rig,p:float)->void:
	var t:=p*DURATION
	var load_up:=smoothstep(0.,.075,t)*(1.-smoothstep(.09,TAKEOFF,t))
	var catch:=smoothstep(LAND,DURATION,t)
	var tuck:=smoothstep(TAKEOFF,TAKEOFF+.15,t)*(1.-smoothstep(LAND-.15,LAND,t))
	var click:=0.
	for beat in CLICKS:
		click=maxf(click,1.-smoothstep(.018,.118,absf(t-beat)))
	var reach:=smoothstep(.08,CLICKS[0],t)*(1.-smoothstep(CLICKS[-1],LAND,t))
	var twist:=reach*(1.-2.*smoothstep(TAKEOFF,LAND,t))
	rig._lift=-.021-.225*load_up-.168*catch
	rig._joint(rig.TORSO,-.52*load_up+.13*reach-.35*catch,-.15*twist,.10*reach+.08*twist)
	rig._joint(rig.HEAD,.33*load_up-.16*reach+.15*catch,.15*twist,-.07*reach)
	# The mic leads the jump. The free arm counters the shoulders.
	rig._arm(1,-.52*load_up+.32*reach-.21*catch,.46-.23*reach,.24+1.85*reach+.08*click+.23*twist)
	rig._arm(0,-.72*load_up-.18*reach-.31*catch,.33,.34+1.06*reach-.13*click-.25*twist)
	for i in 2:
		var side:=float(2*i-1)
		# Iggy's turned-out sneaker contacts its mirror at this ankle offset.
		var width:=lerpf(lerpf(.174,.453,tuck),.10565,click)
		var ankle:=Vector3(side*width,.096+.25*tuck+.092*click,.27*tuck+.04*click)
		# Solve each leg in a turned-out plane so the knees stay wide
		# while the inner heel edges meet and the toes still point apart.
		var plane:=Quaternion(Vector3.UP,side*(.16+.43*tuck))
		var sole:=Quaternion(Vector3.UP,-side*(.16+.14*tuck)) \
			*Quaternion(Vector3.RIGHT,-1.17*tuck)*Quaternion(Vector3.UP,-side*.35*tuck)
		var hip:Vector3=rig._bones[rig.THIGH+i].position+Vector3.UP*rig._lift
		rig.gait.solve_leg(rig,i,plane,plane*(ankle-hip),plane*sole)

## Iggy anticipates a downbeat before glancing at his mic. The torso
## follows his head, with a smaller offbeat in his free hand.
static func animate(rig,dt:float,mode:String)->void:
	if mode=="show":
		_perform(rig,dt)
		return
	if mode=="landing":
		_land(rig)
		return
	if mode!="idle" and mode!="run":return
	if rig.weight>0. or rig.gait.accel<-.08:
		_stride(rig)
	var hold:=1.-smoothstep(.0,.9,rig.weight)
	if hold<=.001:return
	# Breath wraps at thirty complete rotations. Integer harmonics of
	# that clock keep the phrase continuous when the clock rolls over.
	var phrase:float=rig.breath/30.
	var beat:=phrase*120.+.35*sin(phrase*6.)
	var listening:=smoothstep(.1,.96,cos(phrase*10.-.64))
	var pickup:=sin(beat-.46)*(.27+.73*listening)
	var glance:=smoothstep(.80,.996,cos(phrase*10.-.90))
	var echo:=smoothstep(.85,.996,cos(phrase*10.-1.12))
	var sway:=sin(phrase*13.-.35)
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(
		-.151*glance-.066*pickup,-.079-.204*glance,.035+.053*listening+.027*pickup)*hold)
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(
		-.014*pickup,.108+.033*listening+.036*sway,-.072-.019*listening+.023*sway)*hold)
	rig._rot[rig.ARM_R]*=Quaternion.from_euler(Vector3(
		.119*glance,.043*listening,-.014*pickup)*hold)
	rig._rot[rig.FORE_R]*=Quaternion.from_euler(Vector3(
		.158*glance+.021*pickup,.037*listening,.054*glance)*hold)
	# Lead the gesture with the elbow, then turn the palm out on release.
	rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(
		-.162+.234*glance,-.04-.105*glance,-.105-.048*glance+.03*sway)*hold)
	rig._rot[rig.FORE]*=Quaternion.from_euler(Vector3(
		.261+.32*echo+(.07+.06*sin(beat+.43))*listening,.16*echo+.112,.177-.14*echo)*hold)

static func _stride(rig)->void:
	# Keep his feet on the shared clock. The free arm leads the downbeat,
	# relaxes on the backswing and gives a second pulse at the wrist.
	var gait=rig.gait
	var step:float=rig.phase
	var drive:float=rig.weight*(.72+.28*gait.run)
	var push:float=smoothstep(.17,.88,gait.accel)*drive
	var stop:float=smoothstep(.08,.93,-gait.accel)
	var turn:float=gait.bank*drive
	var flick:=sin(step+.13)*drive
	var back:=cos(step+.27)*drive
	var pulse:=cos(step*2.-.98)*drive
	var outside:=maxf(-turn,0.)
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(
		-.029*pulse-.043*push-.177*stop,
		-.053*flick+.071*stop, .049*back-.09*stop+.04*turn))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(
		.022*pulse-.04*flick+.036*stop,
		.176*turn+.034*flick-.086*stop, -.042*back+.04*stop-.056*turn))
	rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(
		.132*flick-.044*pulse+.17*stop,
		.097*back-.094*turn, -.076*back-.146*outside-.185*stop))
	rig._rot[rig.FORE]*=Quaternion.from_euler(Vector3(
		.096*drive+.115*sin(step-.84)*drive+.184*stop,
		-.129*flick+.187*stop, -.057*pulse-.135*outside))

static func _land(rig)->void:
	# Catch his balance with the free arm. Let the chin follow the chest
	# as the shoulder recoils. The mic stays in its authored grip.
	var t:float=1.-rig._landing/.27
	var impact:=sqrt(float(rig._landing_force))
	var catch:=sin(PI*smoothstep(0.,.84,t))*impact
	var rebound:=sin(PI*smoothstep(.34,1.,t))*impact
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(
		-.054*catch+.044*rebound,-.134*catch,.103*catch-.041*rebound))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(
		-.084*rebound,.098*catch,-.089*catch))
	rig._rot[rig.ARM]*=Quaternion.from_euler(Vector3(
		.64*catch-.088*rebound,-.173*catch,-.42*catch))
	rig._rot[rig.FORE]*=Quaternion.from_euler(Vector3(
		.31*rebound-.092*catch,.243*catch,-.082*rebound))

# Local points after the portrait scale and the offset of the grip in
# iggy.py. During a show, use the mic grille as the target of the reach.
const LIPS:=Vector3(0.,.053,-.107)
const GRILLE:=Vector3(-.003,-.316,-.204)

static func _perform(rig,dt:float)->void:
	var age:float=rig._motion.age if rig._motion.key=="show" else 0.
	var flourish:=sin(PI*smoothstep(.06,.56,age)) if dt>0. else 0.
	var beat:=sin(4.*rig.breath)
	var call:=smoothstep(.25,.99,cos(rig.breath*2.-1.4))
	var answer:=smoothstep(.19,.99,cos(rig.breath*2.-2.08))
	var sway:=sin(rig.breath-.83)
	rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(
		-.071-.028*beat+.039*flourish,-.098+.054*call+.046*sway,.026-.058*answer))
	rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(
		.048-.056*beat-.062*call,.043-.096*call,.056*answer))
	# Let the mic lead. Follow with the elbow, then ease the palm up.
	var lift:=smoothstep(.12,.48,age) if dt>0. else 1.
	var open:=smoothstep(.20,.56,age) if dt>0. else 1.
	var hand:=Vector3(-.401-(.097+.045*sway-.028*answer)*lift,1.035+(.14+.148*answer)*lift,
		-.199-(.216+.042*answer)*lift)
	rig._reach(0,hand,Vector3(-.47-.08*call,-1.,.16-.32*lift))
	rig._turn_palm(0,Vector3(.76,.55+.21*answer,-.23),.37+.41*open)

	var torso:Quaternion=rig._rot[rig.TORSO]
	var head:Quaternion=rig._rot[rig.HEAD]
	var lip:Vector3=rig._bones[rig.HEAD].position+head*LIPS
	var elbow:Vector3=rig._bones[rig.FORE_R].position
	# Sing across the top of the grille. Keep the wrist below the chin
	# even when the audience looks up at him from below eye level.
	var offset:=Vector3(.069+.011*flourish,-.074-.011*answer,-.062-.016*answer)
	var target:Vector3=lip+head*offset-rig._bones[rig.ARM_R].position
	var axis:=target.normalized()
	var pole:Vector3=(torso.inverse()*Vector3(.52,-1.,-.27)).slide(axis).normalized()
	var reach:=(target.length_squared()+elbow.length_squared()-GRILLE.length_squared())/(2.*target.length())
	var bend:=axis*reach+pole*sqrt(maxf(0.,elbow.length_squared()-reach*reach))
	var upper:=Quaternion(elbow.normalized(),bend.normalized())
	var fore_axis:=(target-bend).normalized()
	var swing:=Quaternion(GRILLE.normalized(),fore_axis)
	# Roll about the reach line, keeping the grille fixed clear of the lips.
	var shaft:=(swing*Vector3(0.,.246,-1.)).slide(fore_axis)
	var toward:=(torso.inverse()*Vector3(-.087,.145+.018*answer,.115)).slide(fore_axis)
	var roll:=Quaternion(fore_axis,shaft.signed_angle_to(toward,fore_axis))
	rig._rot[rig.ARM_R]=upper
	rig._rot[rig.FORE_R]=upper.inverse()*roll*swing
