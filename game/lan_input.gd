extends RefCounted
## Continuous input can be superseded by a later sample. Button presses
## travel reliably and are consumed once, even if a newer motion arrived.
const RUN:=1
const GUARD:=2
const ATTACK:=4
const CLIMB:=8
const WEB:=16
const PAD:=32
# Motion bits 6..17 hold a Q heading sampled on press. The action word
# keeps eight combat buttons plus up to five ordered terminal operations.
# All packed integers fit exactly into the existing float32 datagram.
const ANGLES:=4096
enum Terminal { OPEN=1, CLOSE, SHIELD, SEEK, ATTACK, INVALID }
const COMMANDS:=["shield","seek","attack"]
const JUMP:=1
const DASH:=2
const STRIKE:=4
const FIRST:=8
const SECOND:=16
const ULTIMATE:=32
const RELEASE:=64
const GUARD_DOWN:=128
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
	var pad:=false
	var blink:=Vector3.ZERO
	var terminal:Array[int]=[]
	var prompt_ack:=-1
	var _last_prompt:=-1

	func accept(packet:PackedFloat32Array,now:float):
		if packet.size()!=MOTION_SIZE and packet.size()!=ACTION_SIZE:return
		if packet[4]<0. or packet[4]>63.+64.*ANGLES or packet[5]<0. or packet[5]>16777215.:return
		var serial:=int(packet[5])
		if serial>sequence:
			sequence=serial
			last_seen=now
			yaw=wrapf(packet[2],-PI,PI)
			pitch=clampf(packet[3],-1.48,1.48)
			walk=Vector3(clampf(packet[0],-1.,1.),0.,clampf(packet[1],-1.,1.)).limit_length()
			held=int(packet[4]) & 31
			pad=bool(int(packet[4]) & PAD)
			view_offset=Vector3(packet[6],packet[7],packet[8]).limit_length(10.)
			view_yaw=wrapf(packet[9],-PI,PI)
			fov=clampf(packet[10],48.,73.)
		if packet.size()==ACTION_SIZE and serial>last_action and packet[11]>=0. and packet[11]<=8388607.:
			last_action=serial
			var action:=int(packet[11])
			pressed|=action & 255
			if action & FIRST:
				var angle:=(int(packet[4]) >> 6)-1
				blink=Vector3.FORWARD.rotated(Vector3.UP,angle*TAU/ANGLES) if angle>=0 else Vector3.ZERO
			var ops:=action >> 8
			while ops>0:
				var op:=ops & 7
				ops >>= 3
				if op<Terminal.OPEN or op>Terminal.INVALID or terminal.size()>=16:continue
				terminal.append(op)
				_last_prompt=serial

	# Never trust the guest to choose an opponent, apply damage, start an
	# effect or bypass an interrupted prompt. Submission runs on the host.
	func drive_prompt(a)->bool:
		var v=a.vibe
		prompt_ack=_last_prompt
		if not v or a.service!=null:
			terminal.clear()
			return false
		for op in terminal:
			if op==Terminal.OPEN:
				if not v.typing:v._open()
			elif op==Terminal.CLOSE:
				v.cancel_input()
			elif v.typing:
				v.typed="" if op==Terminal.INVALID else COMMANDS[op-Terminal.SHIELD]
				v.submit()
		terminal.clear()
		if not v.typing:return false
		pressed=0
		a.walk=Vector3.ZERO
		a.want_run=false
		a.mantle.held=false
		return true

	func cast_q(a):
		# A newer unreliable walk sample may have arrived before the
		# reliable key edge. Only the cast uses the original heading.
		var current:Vector3=a.walk
		if a.vibe and blink!=Vector3.ZERO:a.walk=blink
		a.cast(0)
		a.walk=current
		blink=Vector3.ZERO

	func stop():
		terminal.clear()
		blink=Vector3.ZERO
		held=0
		pressed=0
		walk=Vector3.ZERO

var serial:=0
var pressed:=0
var web:=false
var attack:=false
var trigger:=false
var ultimate:=false
var last_shift:=-1000
var last_guard:=false
var _heading:=0
var _ops:Array[int]=[]
var _awaiting:=-1

# The draft stays on the owner's machine. Reliable packets carry only a
# bounded command ID, never chat, arbitrary keystrokes or a guest target.
func prompt_event(g,e:InputEvent)->bool:
	var a=g.player
	if not a.vibe or a.service!=null:return false
	var v=a.vibe
	var key:int=(e.physical_keycode if e.physical_keycode else e.keycode) if e is InputEventKey else 0
	if key and not e.is_pressed():v._keys.erase(key)
	var opening:bool=not v.typing and key==KEY_X and e.is_pressed() and not e.is_echo()
	if not opening and not v.typing:return false
	if opening:
		g.pad=false
		reset()
	if g.lan.hosting:return v.input(e)
	if opening:
		_ops.append(Terminal.OPEN)
		v.cancel_input()
		v.typing=true
		v.audio.play(v,"open")
	elif key in [KEY_ENTER,KEY_KP_ENTER] and e.is_pressed() and not e.is_echo():
		var choice:=COMMANDS.find(v.typed)
		_ops.append(Terminal.INVALID if choice<0 else Terminal.SHIELD+choice)
	else:
		v.input(e)
		if not v.typing:_ops.append(Terminal.CLOSE)
	return true

func reconcile(v,active:bool,error:String,ack:int):
	# Ignore snapshots produced before the host processed our last edit.
	if not _ops.is_empty() or ack<_awaiting:return
	if not active:
		if v.typing:v.cancel_input()
	elif _awaiting>=0:
		v.typing=true
		v.error=error
		if error:v.a.fx.audio("vc_glitch",-12.,1.65)
	_awaiting=-1

func reset():
	_heading=0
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
		if e.pressed:
			pressed|=FIRST
			if g.player.vibe:
				var dir:Vector3=g._movement()
				if dir.length()<=.14:dir=Vector3.BACK.rotated(Vector3.UP,g.yaw)
				_heading=1+posmod(roundi(atan2(-dir.x,-dir.z)*ANGLES/TAU),ANGLES)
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
	if enabled and not (g.player.vibe and g.player.vibe.typing):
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
	var flags:=held | (PAD if g.pad else 0) | (_heading << 6)
	_heading=0
	var packet:=PackedFloat32Array([walk.x,walk.z,g.yaw,g.cam.rotation.x,flags,serial,
		offset.x,offset.y,offset.z,g.cam.rotation.y,g.cam.fov])
	# Send both guard edges reliably. A quick tap can begin and end between
	# physics frames, or both packets can reach the host in the same poll.
	var guard:=bool(held & GUARD)
	if guard and not last_guard:pressed|=GUARD_DOWN
	if not _ops.is_empty():
		_awaiting=serial
		for i in mini(5,_ops.size()):pressed|=int(_ops.pop_front()) << (8+3*i)
	if pressed or guard!=last_guard:packet.append(pressed)
	last_guard=guard
	pressed=0
	return packet
