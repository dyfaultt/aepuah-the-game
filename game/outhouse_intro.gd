extends Node3D
## Dylan is occupied while the rest of the match runs at street level.
const TARGETS:=[Vector2(.43,.71),Vector2(.59,.82),Vector2(.71,.90)]
const LIMIT:=12.
const EXIT:=1.28
const SKIP:=Rect2(1160,702,228,71)
const GREEN:=Color("bffa42")
var cabin:=preload("res://outhouse.gd").new()
var vapor:=preload("res://outhouse_stink.gd").new()
var left:=LIMIT
var count:=0
var pressure:=0.
var held:=0
var pad:=false
var feedback:=""
var pulse:=0.
var exit_time:=-1.
var closed:=false
var _attempt:=0

func _ready():
	add_child(cabin)
	cabin.add_child(vapor)

func start(controller:bool):
	left=LIMIT
	count=0
	pressure=0.
	held=0
	pad=controller
	feedback=""
	pulse=0.
	exit_time=-1.
	closed=false
	_attempt=0
	show()

func _flush(fx,word:String):
	held=0
	exit_time=0.
	feedback=word
	if fx:fx.audio("outhouse_flush",-5.)

func in_zone()->bool:
	var band:Vector2=TARGETS[mini(count,2)]
	return pressure>=band.x and pressure<=band.y

func _release(fx):
	held=0
	_attempt+=1
	pulse=.43
	if in_zone():
		count+=1
		feedback=["PFFT!","BRRRT!","BOOM!"][count-1]
		if fx:fx.audio("outhouse_toot",-3.,1.18-count*.14)
		if count==3:_flush(fx,"SWEET RELIEF!")
	else:
		feedback="TOO SOON!" if pressure<TARGETS[count].x else "TOO MUCH!"
		if fx:fx.audio("outhouse_squeak",-5.,.88+.29*pressure)

func pressure_button(e:InputEvent)->int:
	if exit_time>=0. or e.is_echo():return 0
	if e is InputEventKey and e.physical_keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		pad=false
		return e.physical_keycode
	if e is InputEventJoypadButton and e.button_index==JOY_BUTTON_A:
		pad=true
		return 1
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		pad=false
		return 2
	return 0

func handle_input(e:InputEvent,fx)->bool:
	if exit_time>=0. or e.is_echo():return false
	var button:=pressure_button(e)
	var skip:bool=(e is InputEventKey and e.physical_keycode in [KEY_ESCAPE,KEY_TAB]) or (
		e is InputEventJoypadButton and e.button_index in [JOY_BUTTON_B,JOY_BUTTON_START]) or (
		button==2 and SKIP.has_point(e.position))
	if skip and e.is_pressed():
		_flush(fx,"FLUSH!")
		return true
	if button==0:return false
	push(button,e.is_pressed(),fx)
	return true

func push(button:int,down:bool,fx):
	if exit_time>=0.:return
	if down:
		if held==0 and pulse<.24:
			held=button
			pressure=0.
			pulse=0.
			feedback=""
	elif held==button:_release(fx)

# Only the host calls push and advance during LAN play. The attempt number
# lets a guest play each sound once, including consecutive identical misses.
func snapshot()->Dictionary:
	return {"left":left,"count":count,"held":held,"pressure":pressure,"exit":exit_time,
		"pulse":pulse,"feedback":feedback,"attempt":_attempt}

func sync(state:Dictionary,fx):
	if fx:
		if state.count>count:fx.audio("outhouse_toot",-3.,1.18-state.count*.14)
		elif state.attempt>_attempt:fx.audio("outhouse_squeak",-5.,.88+.29*state.pressure)
		if exit_time<0. and state.exit>=0.:fx.audio("outhouse_flush",-5.)
	left=state.left
	count=state.count
	held=state.held
	pressure=state.pressure
	exit_time=state.exit
	pulse=state.pulse
	feedback=state.feedback
	_attempt=state.attempt

func advance(dt:float,fx)->bool:
	pulse=maxf(0.,pulse-dt)
	if exit_time>=0.:
		exit_time+=dt
		pressure=move_toward(pressure,0.,dt*3.)
		return exit_time>=EXIT
	left=maxf(0.,left-dt)
	if left<=0.:_flush(fx,"AUTO-FLUSH!")
	elif held!=0:
		# Build resistance near the top of each push. Holding too long
		# vents the pressure and requires a fresh press.
		pressure=minf(1.,pressure+dt*(.91+.14*count)*(1.-.28*pressure))
		if pressure>=1.:_release(fx)
	else:pressure=move_toward(pressure,0.,dt*2.5)
	return false

func present(intro,dt:float):
	var t:float=intro.elapsed
	var playing:bool=intro.in_stall()
	var clock:=t+(LIMIT-left)+maxf(exit_time,0.)
	var mesh=intro.mesh
	var camera:Camera3D=intro.camera
	var enter:=smoothstep(.25,1.88,t)
	var sit:=smoothstep(1.71,2.14,t)
	var rise:=smoothstep(.09,.38,exit_time)
	var step_out:=smoothstep(.30,.88,exit_time)
	var door:=1.-smoothstep(1.81,2.19,t)+smoothstep(.04,.29,exit_time)
	var cutaway:bool=intro.local_ride and playing and exit_time<.04
	var force:=maxf(pressure,pulse*2.)
	var rattle:=force*force+.62*sin(PI*smoothstep(2.16,2.56,t))
	if t>=2.19 and not closed:
		closed=true
		if not playing and intro.local_ride:intro.host.fx.audio("outhouse_door",-3.)
	# The booth rides the actual deck. Its walls spring upward clear of
	# the player after he steps through the front door.
	cabin.position=Vector3(.012*rattle*sin(clock*62.),8.*pow(smoothstep(.74,1.25,exit_time),2.),-.29)
	cabin.rotation.z=.018*rattle*sin(clock*47.)
	cabin.pose(door,cutaway,pressure,clock)
	vapor.pose(clock,smoothstep(2.,3.65,t)*(.67+.33*force),force,cutaway)
	var world:=global_transform
	var z:=lerpf(1.54,-.035,enter)-.435*sit*(1.-rise)+1.075*step_out
	var heading:=PI*smoothstep(1.43,1.91,t)
	mesh.global_transform=world*Transform3D(Basis(Vector3.UP,heading),Vector3(0.,.068*enter*(1.-step_out),z))
	if sit>0. and rise<1.:
		mesh.step_vec=Vector3.ZERO
		mesh.pose(dt,0.,true,"strain",pressure)
	elif (enter>0. and enter<1.) or (step_out>0. and step_out<1.):
		var pace:=1.51 if rise==0. else 2.75
		mesh.step_vec=Vector3.FORWARD*pace
		mesh.pose(dt,pace,true,"run",0.)
	else:mesh.pose(dt,0.,true,"idle",0.)
	if not intro.local_ride:return
	# Keep the stall legible in wide and close shots, then slide it left
	# to make room for the pressure dial without moving the aiming camera.
	var eye:=Vector3.ZERO
	var aim:=Vector3(0.,1.23,-.10)
	var lens:=46.
	var shift:=0.
	if t<2.32:
		var k:=smoothstep(.0,2.32,t)
		eye=Vector3(3.05-1.64*k,1.7+.74*k,3.93+.26*k)
		aim.z=.38-.49*k
	elif t<5.54:
		var k:=smoothstep(2.32,5.54,t)
		eye=Vector3(-1.34+3.27*k,.86+.51*k,4.04-.63*k)
		shift=.18*smoothstep(3.46,3.92,t)*(1.-smoothstep(5.19,5.54,t))
		aim.y=1.38
	elif t<intro.BREAKTHROUGH:
		var k:=smoothstep(5.54,intro.BREAKTHROUGH,t)
		eye=Vector3(2.51-1.93*k,.46-.33*k,2.27+.75*k)
		aim.y=1.97+.64*k
		lens=67.
	else:
		var k:=smoothstep(intro.BREAKTHROUGH,intro.COUNT_START,t)
		var reveal:=smoothstep(0.,.27,LIMIT-left)
		var exit_pan:=smoothstep(.0,.57,exit_time)
		eye=Vector3(1.76-1.05*k-.60*reveal+1.07*exit_pan,4.3-2.65*k+.24*exit_pan,4.34-.65*k-.60*reveal+1.98*exit_pan)
		aim.y-=.18*reveal
		aim.z+=.53*step_out
		shift=.23*k*(1.-exit_pan)
		lens=47.+6.*reveal-9.*exit_pan
	camera.h_offset=0.
	camera.global_position=world*eye
	camera.look_at(world*aim)
	camera.fov=lens
	camera.h_offset=shift*(16./9.)*2.*eye.distance_to(aim)*tan(deg_to_rad(lens*.5))

func draw_game(h):
	var seconds:=ceili(h.host.time)
	h._strip(Vector2(206,53),361.,51.,h.INK,-.025)
	h._word("MATCH LIVE",Vector2(115,55),25,145,GREEN,-.025)
	h._word("%02d:%02d   /   %d LEFT"%[floori(seconds/60.),seconds%60,h.host.alive],Vector2(282,51),23,178,h.PAPER,-.025)
	if h.host.elapsed<.61:
		h._word("GO!",Vector2(435,147),97,240,h.GOLD,-.11,16)
	if exit_time>=0.:
		if exit_time<.88:
			h._word(feedback,Vector2(969,204),85,621,GREEN,-.08,15)
		return
	# Angled die-cut card, with a dial that reads like a pressure gauge.
	var c:=Vector2(1057,410)
	h._strip(c+Vector2(7,12),638.,598.,h.INK,-.018,.061)
	h._strip(c,631.,597.,h.CYAN,-.018,.061)
	h._strip(c,616.,584.,Color("1b2042"),-.018,.061)
	h.draw_texture_rect(h.dots,Rect2(800,139,531,161),true,Color(1.,1.,1.,.08))
	h._strip(Vector2(1057,113),525.,65.,h.INK,-.05)
	h._word("DYLAN J    /    OCCUPIED",Vector2(1057,111),24,371,h.CYAN,-.05)
	h._word("THE BIG PUSH",Vector2(1057,193),84,525,h.INK,-.05,15)
	h._word("THE BIG PUSH",Vector2(1057,186),84,525,h.GOLD,-.05,10)
	h._strip(Vector2(1052,267),561.,40.,h.INK,-.015)
	h._word("RELEASE IN THE GREEN",Vector2(1057,267),26,454,h.PAPER,-.015)
	var dial:=Vector2(1057,495)
	h.draw_arc(dial,164.,PI,TAU,72,h.INK,72.,true)
	var band:Vector2=TARGETS[count]
	for i in 36:
		var val:=(i+.5)/36.
		var dir:=Vector2.from_angle(PI+PI*val)
		var good:=val>=band.x and val<=band.y
		var color:Color=GREEN if good else (h.RED if val>band.y else Color("4277af"))
		h.draw_line(dial+dir*139.,dial+dir*(192. if good else 183.),color,11.5,true)
	var arrow:=Vector2.from_angle(PI+PI*pressure)
	h.draw_line(dial,dial+arrow*189.,h.INK,16.,true)
	h.draw_line(dial,dial+arrow*188.,h.PAPER,7.,true)
	h.draw_circle(dial,24.,h.INK)
	h.draw_circle(dial,15.,h.GOLD)
	h.draw_circle(dial,7.,h.INK)
	h._word("%.1f s"%left,Vector2(1272,348),31,98,h.RED if left<3. else h.PAPER,0.,4)
	for i in 3:
		h._strip(Vector2(927.+130.*i,544),123.,17.,GREEN if count>i else Color("465276"))
	h._word("%d / 3"%count,Vector2(824,545),26,73,h.PAPER)
	var release:=held!=0 and in_zone()
	var prompt:="RELEASE!" if release else ("HOLD  %s  TO SQUEEZE"%("A" if pad else "SPACE") if not held else "SQUEEZE...")
	if pulse>0.:prompt=feedback
	var color:Color=GREEN if release or (pulse>0. and not feedback.begins_with("TOO")) else h.RED if pulse>0. else h.GOLD
	h._strip(Vector2(1054,616),516.,78.,h.INK)
	h._strip(Vector2(1057,609),516.,78.,color)
	h._word(prompt,Vector2(1057,609),43,452,h.INK)
	if h.host.lan_match:return
	h._strip(SKIP.get_center(),204.,46.,h.INK)
	h._word("B   SKIP" if pad else "TAB   SKIP",SKIP.get_center(),24,168,h.PAPER)
