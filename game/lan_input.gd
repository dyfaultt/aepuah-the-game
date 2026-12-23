extends RefCounted
## Continuous input can be superseded by a later sample. Button presses
## travel reliably and are consumed once, even if a newer motion arrived.
const RUN:=1
const GUARD:=2
const ATTACK:=4
const CLIMB:=8
const WEB:=16
const JUMP:=1
const DASH:=2
const STRIKE:=4
const FIRST:=8
const SECOND:=16
const ULTIMATE:=32
const RELEASE:=64
const GUARD_DOWN:=128
const PUSH_DOWN:=256
const PUSH_UP:=512
const PUSH_CANCEL:=1024
const ACTION_MASK:=(PUSH_CANCEL<<1)-1
const MOTION_SIZE:=11
const ACTION_SIZE:=MOTION_SIZE+1

class Driver:
	var sequence:=-1
	var last_action:=-1
	var last_seen:=0.
	var yaw:=0.
	var pitch:=-.07
	var view_offset:=Vector3.ZERO
	var view_yaw:=0.
	var fov:=49.
	var walk:=Vector3.ZERO
	var held:=0
	var pressed:=0

	func accept(packet:PackedFloat32Array,now:float):
		if packet.size()!=MOTION_SIZE and packet.size()!=ACTION_SIZE:return
		if packet[4]<0. or packet[4]>31. or packet[5]<0. or packet[5]>16777215.:return
		var serial:=int(packet[5])
		if serial>sequence:
			sequence=serial
			last_seen=now
			yaw=wrapf(packet[2],-PI,PI)
			pitch=clampf(packet[3],-1.48,1.48)
			walk=Vector3(clampf(packet[0],-1.,1.),0.,clampf(packet[1],-1.,1.)).limit_length()
			held=int(packet[4])
			view_offset=Vector3(packet[6],packet[7],packet[8]).limit_length(10.)
			view_yaw=wrapf(packet[9],-PI,PI)
			fov=clampf(packet[10],48.,73.)
		if packet.size()==ACTION_SIZE and serial>last_action and packet[11]>=0. and packet[11]<=ACTION_MASK:
			last_action=serial
			pressed|=int(packet[11])

	func stop():
		held=0
		pressed=0
		walk=Vector3.ZERO

# A guest previews ordinary ground movement only. Replaying the last few
# input samples on top of the acknowledged position avoids applying a walk
# twice when the matching snapshot arrives. Combat stays on the host.
class WalkPrediction:
	const STEP:=1./60.
	const HISTORY:=6
	const HORIZON:=HISTORY*STEP
	const MAX_LEAD:=.95
	var serials:Array[int]=[]
	var desired:Array[Vector3]=[]

	func clear():
		serials.clear()
		desired.clear()

	func acknowledge(serial:int):
		while not serials.is_empty() and serials[0]<=serial:
			serials.pop_front()
			desired.pop_front()

	func record(packet:PackedFloat32Array,stamina:float,bonus:float):
		var sequence:=int(packet[5])
		if not serials.is_empty() and sequence<=serials.back():return
		if serials.size()>=HISTORY:
			serials.pop_front()
			desired.pop_front()
		var walk:=Vector3(packet[0],0.,packet[1]).limit_length()
		var held:=int(packet[4])
		# Match the ordinary acceleration and sprint threshold in rival.advance.
		var sprint:=bool(held&RUN) and stamina>1. and walk.length_squared()>.09
		var speed:=3. if held&GUARD else 8.85 if sprint else 5.65
		serials.append(sequence)
		desired.append(walk*speed*bonus)

	func project(origin:Vector3,reported:Vector3,displayed:Vector3,dt:float)->Vector3:
		var goal:=origin
		var velocity:=Vector3(reported.x,0.,reported.z)
		for wish in desired:
			velocity.x=move_toward(velocity.x,wish.x,48.*STEP)
			velocity.z=move_toward(velocity.z,wish.z,48.*STEP)
			goal+=velocity*STEP
		# Show this tick's movement immediately. Only smooth the residual
		# error, so a matching acknowledgement does not slow the stride.
		var next:=displayed+velocity*dt
		next=next.lerp(goal,1.-exp(-dt*22.))
		next.y=origin.y
		return (next-origin).limit_length(MAX_LEAD)

var serial:=0
var pressed:=0
var web:=false
var attack:=false
var trigger:=false
var ultimate:=false
var last_shift:=-1000
var last_guard:=false

func reset():
	pressed=RELEASE if web else 0
	web=false
	attack=false
	trigger=false
	ultimate=false
	last_shift=-1000

func event(g,e):
	if e is InputEventMouseMotion:
		g.pad=false
		if not g.mouse_ready:
			g.mouse_ready=true
			return
		g.yaw-=e.relative.x*.0032
		g.pitch=g.look_pitch(g.pitch-e.relative.y*.0028)
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		g.pad=false
		attack=e.pressed
		if attack:pressed|=STRIKE
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
		g.pad=false
		if e.pressed:pressed|=GUARD_DOWN
		return
	if e is InputEventJoypadMotion:
		if absf(e.axis_value)>.34:g.pad=true
		if e.axis==JOY_AXIS_TRIGGER_RIGHT:
			if e.axis_value>.55 and not trigger:pressed|=STRIKE
			trigger=e.axis_value>(.25 if trigger else .55)
		if e.axis==JOY_AXIS_TRIGGER_LEFT:
			if e.axis_value>.55 and not ultimate:pressed|=ULTIMATE
			ultimate=e.axis_value>(.25 if ultimate else .55)
		return
	if e.is_echo():return
	var k:=-1
	var b:=-1
	if e is InputEventKey:
		k=e.physical_keycode
		g.pad=false
	elif e is InputEventJoypadButton:
		b=e.button_index
		g.pad=true
	else:return
	if k==KEY_Q or b==JOY_BUTTON_LEFT_SHOULDER:
		if e.pressed:pressed|=FIRST
		elif web:pressed|=RELEASE
		web=e.pressed and g.kind==0
	if not e.pressed:return
	if b==JOY_BUTTON_Y:pressed|=GUARD_DOWN
	if k==KEY_SPACE or b==JOY_BUTTON_A:pressed|=JUMP
	if k==KEY_CTRL or b==JOY_BUTTON_B:pressed|=DASH
	if k==KEY_SHIFT:
		var now:=Time.get_ticks_msec()
		if now-last_shift<=g.SHIFT_WINDOW_MS:
			pressed|=DASH
			last_shift=-1000
		else:last_shift=now
	if k==KEY_F or b==JOY_BUTTON_RIGHT_SHOULDER:pressed|=SECOND
	if k==KEY_R:pressed|=ULTIMATE

func sample(g,dt:float,enabled:bool)->PackedFloat32Array:
	serial+=1
	var walk:=Vector3.ZERO
	var held:=0
	if enabled:
		g.yaw-=(g.joy(JOY_AXIS_RIGHT_X)*2.95+(g.key(KEY_RIGHT)-g.key(KEY_LEFT))*1.8)*dt
		g.pitch=g.look_pitch(g.pitch-dt*(g.joy(JOY_AXIS_RIGHT_Y)*1.86+g.key(KEY_DOWN)-g.key(KEY_UP)))
		walk=g._movement()
		if g.key(KEY_SHIFT)>0 or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_STICK):held|=RUN
		elif g.key(KEY_ALT)>0:walk=walk.limit_length(.294)
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_joy_button_pressed(0,JOY_BUTTON_Y):held|=GUARD
		if g.key(KEY_SPACE)>0 or Input.is_joy_button_pressed(0,JOY_BUTTON_A):held|=CLIMB
		if attack or trigger:held|=ATTACK
		if web:held|=WEB
	# The displayed camera already includes airborne/combat tilt, zoom and
	# shoulder movement. Its origin is relative to the simulated fighter.
	var offset:Vector3=g.cam.position-g.player.position
	var packet:=PackedFloat32Array([walk.x,walk.z,g.yaw,g.cam.rotation.x,held,serial,
		offset.x,offset.y,offset.z,g.cam.rotation.y,g.cam.fov])
	# Send both guard edges reliably. A quick tap can begin and end between
	# physics frames, or both packets can reach the host in the same poll.
	var guard:=bool(held & GUARD)
	if guard and not last_guard:pressed|=GUARD_DOWN
	if pressed or guard!=last_guard:packet.append(pressed)
	last_guard=guard
	pressed=0
	return packet
