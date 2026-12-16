extends RefCounted

# Route a hand around the display without overriding the shared IK solver.
# Positions are in the torso frame so the path follows a turning shoulder.
static func _guide(rig, i:int, point:Vector3, palm:Vector3, strength:float):
	if strength<=0.:return
	var torso:Quaternion=rig._rot[rig.TORSO]
	var arm:Quaternion=rig._rot[rig.ARM+i]
	var fore:Quaternion=rig._rot[rig.FORE+i]
	rig._reach(i,rig.CENTRE+torso*point,Vector3(i*2-1,-1.,.25))
	rig._turn_palm(i,torso*palm,1.)
	rig._rot[rig.ARM+i]=arm.slerp(rig._rot[rig.ARM+i],strength)
	rig._rot[rig.FORE+i]=fore.slerp(rig._rot[rig.FORE+i],strength)

# The pose solver eases the shoulders from typing to the presentation
# over 0.29 s. Guide both wrists around the corners before the lid turns.
static func _present(rig, progress:float):
	var torso:Quaternion=rig._rot[rig.TORSO]
	# Scoop the free hand beneath the orange assistant. Its lift follows
	# the assistant's bob, with a little lead from the open palm.
	var bob:float=-sin(rig.breath+.27)
	var sweep:float=cos(rig.breath*14./30.+.52)
	var offer:=Vector3(.416+.039*sweep,.265+.036*bob-.019*sweep,-.306+.024*sweep)
	var facing:=Vector3(-.31+.105*sweep,.95,-.18-.13*bob)
	_guide(rig,1,offer,facing,1.)
	# The open thumb lies across the outside of the palm. A little
	# outward roll lets its pad touch the underside of the trackpad.
	# Wait until the arm has unfolded before the last quarter turn so
	# interpolation from the typing pose always takes the same arc.
	var support:=Vector3(.063,.995,.078).lerp(Vector3(-.43,.9,.08),smoothstep(.55,.754,progress))
	rig._turn_palm(0,torso*support,1.)
	if progress>=.76:return
	for i in 2:
		var side:=float(i*2-1)
		var corner:=Vector3(side*.625,.252,-.137)
		var palm:=Vector3(-side,-.25,0.)
		var release:=smoothstep(.30,.66,progress)
		if i==0:
			# The supporting palm rolls up as the elbow opens. Reach
			# forward only once the wrist has cleared the near left rim.
			var scoop:=smoothstep(.265,.60,progress)
			corner=corner.lerp(Vector3(-.438,.043,-.209),scoop)
			palm=palm.lerp(Vector3(.035,.96,.12),scoop)
			release=smoothstep(.49,.76,progress)
		_guide(rig,i,corner,palm,1.-release)

static func _release(rig,p:float):
	# The deck swings back to its middle position first. Lift the left
	# thumb around its departing corner. Turn the open hand over outside
	# the deck before the fingers come down to the home row.
	var rise:=smoothstep(.18,.56,p)
	var arc:=Vector3(-.45,.105,-.232).lerp(Vector3(-.322,.306,-.182),rise)
	var roll:=lerpf(.12,2.89,smoothstep(.17,.66,p))
	_guide(rig,0,arc,Vector3(sin(roll),cos(roll),.08),1.-smoothstep(.52,.9,p))
	var turn:=smoothstep(.09,.58,p)
	var right:=Vector3(.418,.285,-.274).lerp(Vector3(.323,.263,-.215),turn)
	var palm:=Vector3(-.41-.55*sin(PI*turn),.88-1.76*turn,-.15+.19*turn)
	_guide(rig,1,right,palm,1.-smoothstep(.48,.86,p))

static func _ready(rig,reach:float):
	# Open the elbows as the laptop materializes. Drop the fingertips
	# onto the keys from above once the lid opens.
	for i in 2:
		var side:=float(i*2-1)
		var point:=Vector3((.287+.039*i)*side,.296-.024*i,-.224-.023*i)
		# Lead with the supporting hand by about two frames.
		var stagger:float=reach*reach if i==1 and rig._lap_amount<=.25 else reach
		_guide(rig,i,point,Vector3(-.38*side,-.92,.06),stagger)

# Eye line tracks a line of code, scans a second pane, then briefly checks
# the room. All frequencies repeat exactly over the 30-cycle breath clock.
static func animate(rig, dt:float, mode:String):
	if rig._ouch>0.:return
	var t:float=rig.breath
	var chest:=sin(t*17./30.-.5)
	var shift:=sin(t*7./30.+.81)
	var lift:=smoothstep(.66,.98,cos(t*11./30.-.68))
	var look:=smoothstep(-.62,.72,sin(t*14./30.+.69))
	var body_turn:=Vector3(.008*chest,.019*shift,.016*sin(t*8./30.))
	match mode:
		"idle":
			# Find the hinge a few frames before the hands move, then
			# follow the display up. Finish reading before looking away.
			var focus:=1.-smoothstep(.30,.99,float(rig.weight))
			var opened:=smoothstep(.24,.98,float(rig._lap_amount))
			var reading:=smoothstep(.23,.61,float(rig.rest)) if rig.allow_idle else opened
			var glance:=lift*reading
			var read:=sin(t*32./30.+.7)+.33*sin(t*64./30.+.9)
			# He sits up to scan the results pane, cocking his head to
			# read the last line before dropping his chin to the keys.
			var scan:=smoothstep(-.65,.96,cos(t*23./30.-1.2))*reading
			var pitch:float=-.464+.166*opened+.037*read+.022*chest
			pitch=lerpf(pitch+.073*scan,.064+.029*shift,glance)
			# The iris leads the turn. A positive yaw looks left in
			# torso space and follows a negative X displacement.
			var yaw:float=((look-.5)*.143-.084*read)*opened+.112*shift*glance-.056*scan
			var tilt:float=.018+.061*shift+.092*scan-.104*glance
			rig._rot[rig.HEAD]=rig._rot[rig.HEAD].slerp(Quaternion.from_euler(Vector3(pitch,yaw,tilt)),focus)
			rig._rot[rig.TORSO]*=Quaternion.from_euler(body_turn)
			if rig._present_laptop>0. and dt>0.:
				# Lead the returning deck with the gaze.
				var follow:=smoothstep(.02,.83,float(rig._present_laptop))
				var hinge:=Quaternion.from_euler(Vector3(-.319,.311,-.042))
				rig._rot[rig.HEAD]=rig._rot[rig.HEAD].slerp(hinge,follow)
				_release(rig,1.-rig._present_laptop)
			elif rig._lap_amount<1.:
				var prepare:=1.-smoothstep(.04,.82,float(rig.weight))
				_ready(rig,prepare*(1.-smoothstep(.29,.98,float(rig._lap_amount))))
		"show":
			var p:float=rig._present_laptop if dt>0. else 1.
			# Follow the screen to its new position, then make eye contact
			# as the palm opens. Check the display again on a long hold.
			var read:=smoothstep(.31,.98,cos(t*14./30.+.52))
			read=lerpf(1.,read,smoothstep(.53,1.,p))
			var tilt:float=-.041-.028*read+.021*chest
			rig._rot[rig.TORSO]=Quaternion.from_euler(Vector3(tilt,.096+.055*read,.031+.012*shift))
			var pitch:float=-.055-.328*read+.014*shift
			var yaw:float=-.097+.543*read*smoothstep(.26,.82,p)+.042*shift
			rig._rot[rig.HEAD]=Quaternion.from_euler(Vector3(pitch,yaw,-.071+.046*chest+.087*read))
			# Preserve the supporting hand's target as the ribs turn.
			rig._reach(0,Vector3(-.432,1.11+.014*sin(t),-.393),Vector3(-1,-1,.3))
			_present(rig,p)
		"run":
			# Counter-rotate the head at pace so the gaze remains steady.
			rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(.009*chest,.042*shift,-.012*shift))
		"landing":
			# Let the shoulder take the first impact. The chin dips a
			# little later before the eyes pick up the returning screen.
			var p:float=1.-rig._landing/.27
			var drop:float=sin(p*PI)*rig._landing_force
			var lead:float=1.-rig._flight_side*2.
			var nod:float=sin(PI*smoothstep(.17,.99,p))*rig._landing_force
			rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.065,.11*lead,.09*lead)*drop)
			var anticipate:=smoothstep(.17,.59,p)*(1.-smoothstep(.2,.98,float(rig.weight)))
			var dip:float=.18*nod+.435*anticipate
			rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(-dip,-.063*lead*drop,-.056*lead*drop))
			if rig.weight<.9:_ready(rig,smoothstep(.30,.77,p)*(1.-smoothstep(.1,.9,float(rig.weight))))
	if mode=="run" or mode=="idle":
		var brake:float=maxf(0.,-rig.gait.accel)*rig.weight
		if brake>.001:
			# Momentum carries the shoulders ahead of the heels at a stop.
			var turn:=cos(float(rig.phase)+.26)
			rig._rot[rig.TORSO]*=Quaternion.from_euler(Vector3(-.071,.054*turn,.045*turn)*brake)
			rig._rot[rig.HEAD]*=Quaternion.from_euler(Vector3(-.078,-.064*turn,-.024*turn)*brake)
