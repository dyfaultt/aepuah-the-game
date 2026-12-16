extends RefCounted
## A forced, damped spring in the upright fighter frame. Track changes in
## velocity rather than position, so teleports don't impulse the wardrobe.
## The solver runs at pose cadence, including the distant 7.5 Hz tier.
const STIFFNESS:=[24.,18.6,15.8,21.3,22.]
const DAMPING:=[.73,.58,.57,.68,.74]
const SWAY:=[.61,.85,1.,.72,.54]
var lag:=Vector4.ZERO
var rate:=Vector4.ZERO
var last:=Vector3.ZERO
var heading:=0.
var elapsed:=0.
var initialized:=false
var left:=0.
var right:=0.
var pressure:=Vector4.ZERO
var _arms:=[Quaternion.IDENTITY,Quaternion.IDENTITY]
var _sleeve:=[0.,0.]
var _sleeve_speed:=[0.,0.]

func reset():
	initialized=false
	elapsed=0.
	lag=Vector4.ZERO
	rate=Vector4.ZERO
	last=Vector3.ZERO
	for i in 2:
		_sleeve[i]=0.
		_sleeve_speed[i]=0.
		_arms[i]=Quaternion.IDENTITY
	pressure=Vector4.ZERO
	left=0.
	right=0.

func update(rig,dt:float,speed:float,grounded:bool):
	var k:int=4 if rig.default_extra else rig.kind
	var gait=rig.gait
	var velocity:Vector3=rig.step_vec
	if velocity.length_squared()<.0001:velocity.z=-speed
	velocity.y=0. if grounded else rig.vertical_speed
	velocity=velocity.limit_length(17.)
	var bones:Array=rig._bones
	var angle:float=gait.angle
	var fresh:=dt<=0. or dt>.21 or not initialized
	if fresh:
		reset()
		initialized=true
		heading=angle
		last=velocity
		for i in 2:_arms[i]=bones[2+i].quaternion
		dt=0.
	elapsed=fposmod(elapsed+dt,TAU*10.)
	var turn:=angle_difference(heading,angle)
	# The last velocity must be in today's local axes before subtraction.
	var accel:Vector3=(velocity-last.rotated(Vector3.UP,-turn))/maxf(dt,.001)
	accel=accel.limit_length(70.)
	var spin:=clampf(turn/maxf(dt,.001),-8.,8.)
	heading=angle
	last=velocity
	var w:float=STIFFNESS[k]
	var drag:float=2.*w*DAMPING[k]
	var steps:=maxi(1,ceili(dt*120.))
	var h:=dt/steps
	var travel:float=smoothstep(.05,8.8,speed)
	var pulse:float=sin(2.*rig.phase-.48)*gait.intensity*(.004+.008*travel)
	var force:=(-accel*.00042-velocity*.00152)*float(SWAY[k])
	force.y+=pulse+(.007*travel if grounded else 0.)
	var rest:=Vector4(force.x,force.y,force.z,-.013*spin)
	for n in steps:
		rate+=((rest-lag)*w*w-rate*drag)*h
		lag+=rate*h
	# Angular acceleration of each arm gives asymmetric sleeve follow-through.
	for side in 2:
		var current:Quaternion=bones[2+side].quaternion
		var change:Quaternion=_arms[side].inverse()*current
		_arms[side]=current
		var target:=clampf(change.x*(1. if change.w>=0. else -1.)/maxf(dt,.001),-7.,7.)*.00165
		for n in steps:
			_sleeve_speed[side]+=((target-_sleeve[side])*w*w-_sleeve_speed[side]*drag)*h
			_sleeve[side]+=_sleeve_speed[side]*h
	left=_sleeve[0]
	right=_sleeve[1]
	var wave:float=rig.breath/30.
	var breath:=.5+.37*sin(21.*wave+.37*sin(8.*wave))+.13*sin(42.*wave-.6)
	var flow:=Vector4(breath,elapsed,k,travel)
	var offset:=Vector3(lag.x,lag.y,lag.z).limit_length(.034)
	# Read the actual posed thigh angle. A raised leg gathers the hem
	# on its own side before inertia takes over as the leg falls.
	for i in 2:
		var axis:Vector3=bones[6+i].quaternion*Vector3.DOWN
		var lift:=smoothstep(.18,1.19,atan2(-axis.z,-axis.y))
		pressure[i]=lift if fresh else maxf(lift,pressure[i]*exp(-dt*15.))
	pressure.z=rig._model_index
	# A shadow uses the rookie motion set even when its source (including
	# Dylan) has individual meshes instead of a combined jersey.
	if rig.default_extra and rig._skin:
		var jersey:MeshInstance3D=rig._skin.display
		pressure.w=move_toward(pressure.w,rig.glove_open,dt*5.2) if dt>0. else rig.glove_open
		for i in 2:
			var fore:Quaternion=bones[0].quaternion*bones[2+i].quaternion*bones[4+i].quaternion
			jersey.set_instance_shader_parameter(&"hinge" if i==0 else &"mount",Vector4(fore.x,fore.y,fore.z,fore.w))
		jersey.set_instance_shader_parameter(&"fabric",Vector4(offset.x,offset.y,offset.z,lag.w))
		jersey.set_instance_shader_parameter(&"cadence",flow)
		jersey.set_instance_shader_parameter(&"pressure",pressure)
		var timer:float=rig._blink_time
		jersey.set_instance_shader_parameter(&"blink",smoothstep(0.,.1,timer)*(1.-smoothstep(.12,.19,timer)))
		return
	bones[0].set_instance_shader_parameter(&"pressure",pressure)
	var chest:Quaternion=bones[0].quaternion
	for i in 10:
		if (i in [2,3,4,5] and (k==0 or (k==2 and i>=4))) or (k==0 and i>=8):continue
		var bone:MeshInstance3D=bones[i]
		var q:Quaternion=bone.quaternion
		if i>0 and i<6:
			if i>=4:q=bones[i-2].quaternion*q
			q=chest*q
		if i>=8:q=bones[i-2].quaternion*q
		var local:=q.inverse()*offset
		if i>=2 and i<=5:local.z+=_sleeve[i%2]
		bone.set_instance_shader_parameter(&"fabric",Vector4(local.x,local.y,local.z,lag.w))
		bone.set_instance_shader_parameter(&"cadence",flow)
