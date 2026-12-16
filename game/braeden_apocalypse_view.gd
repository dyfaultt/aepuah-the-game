extends Node2D
## Shared arrival camera and the caster's temporary aerial command view.
const FONT=preload("res://art/Anton.ttf")
const INK:=Color("090c17")
const GOLD:=Color("ffe2a2")
var game
var state
var target:=Vector3.INF
var cursor:=Vector2(.5,.5)
var focus:=Vector3.ZERO
var altitude:=165.
var _phase:="idle"
var _command:=false
var _saved_yaw:=0.
var _saved_pitch:=0.
var _saved_far:=410.
var _trigger:=false
var clock:=0.

func bind(arena,controller):
	game=arena
	state=controller
	hide()

func commanding()->bool:
	return is_instance_valid(state.caster) and state.caster==game.player and state.phase in ["warning","flood"]

func clear():
	if not is_instance_valid(game):return
	game.fx.set_storm_cutaway(false)
	if _command:
		game.yaw=_saved_yaw
		game.pitch=_saved_pitch
	game.cam.far=_saved_far
	_command=false
	_phase="idle"
	target=Vector3.INF
	_trigger=false
	game.mouse_attack=false
	game.trigger_r=false
	game.mouse_ready=false
	if is_instance_valid(game.player):game.player.model.show()
	if game.mode=="game" and not game.survey and not game.test:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if game.lan_match and game.lan_match.menu_open else Input.MOUSE_MODE_CAPTURED
	hide()
	queue_redraw()

func advance(dt:float):
	clock+=dt
	if state.phase=="idle" or game.mode not in ["game","upgrade"]:
		if _phase!="idle":clear()
		return
	if _phase=="idle":_saved_far=game.cam.far
	var command:=commanding()
	game.fx.set_storm_cutaway(state.cinematic() or command)
	if command and not _command:
		_saved_yaw=game.yaw
		_saved_pitch=game.pitch
		focus=Vector3(state.origin.x,0.,state.origin.z)
		focus.x=clampf(focus.x,-80.,80.)
		focus.z=clampf(focus.z,-80.,80.)
		cursor=Vector2(.5,.5)
		game.mouse_attack=false
		game.trigger_r=false
		game.end_web_hold()
		if not game.survey and not game.test and not (game.lan_match and game.lan_match.menu_open):
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			game.get_viewport().warp_mouse(game.get_viewport().get_visible_rect().size*.5)
	_command=command
	_phase=state.phase
	visible=state.cinematic() or state.phase=="warning" or command
	if command and not game.survey and not game.test and not (game.lan_match and game.lan_match.menu_open):
		var pan:=Vector3(game.key(KEY_D)-game.key(KEY_A)+game.joy(JOY_AXIS_LEFT_X),0.,game.key(KEY_S)-game.key(KEY_W)+game.joy(JOY_AXIS_LEFT_Y))
		focus+=pan.limit_length()*dt*65.
		focus.x=clampf(focus.x,-145.,145.)
		focus.z=clampf(focus.z,-145.,145.)
		if game.pad:
			cursor+=Vector2(game.joy(JOY_AXIS_RIGHT_X),game.joy(JOY_AXIS_RIGHT_Y))*dt*.65
			cursor=cursor.clamp(Vector2(.04,.08),Vector2(.96,.92))
	queue_redraw()

func input_locked()->bool:
	return state.cinematic() or (is_instance_valid(game.player) and (state.busy(game.player) or state.held(game.player)))

func handle_input(event:InputEvent)->bool:
	if game.mode!="game" or not input_locked():return false
	if event is InputEventKey and event.physical_keycode==KEY_ESCAPE and event.pressed:
		game.set_mode("pause")
		return true
	if event is InputEventJoypadButton and event.button_index==JOY_BUTTON_START and event.pressed:
		game.set_mode("pause")
		return true
	if not commanding():return true
	if event is InputEventMouseMotion:
		game.pad=false
		cursor=event.position/game.get_viewport().get_visible_rect().size
		cursor=cursor.clamp(Vector2.ZERO,Vector2.ONE)
	elif event is InputEventMouseButton and event.pressed:
		game.pad=false
		cursor=event.position/game.get_viewport().get_visible_rect().size
		if event.button_index==MOUSE_BUTTON_LEFT:issue_strike()
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:altitude=maxf(90.,altitude-15.)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:altitude=minf(230.,altitude+15.)
	elif event is InputEventJoypadMotion:
		game.pad=true
		if event.axis==JOY_AXIS_TRIGGER_RIGHT:
			if event.axis_value>.55 and not _trigger:issue_strike()
			_trigger=event.axis_value>.25
	return true

func issue_strike()->bool:
	if game.lan_match:return game.lan_match.issue_apocalypse_strike()
	target=ground_target()
	return state.command_strike(target) if target.is_finite() else false

func ground_target()->Vector3:
	var screen:Vector2=cursor*game.get_viewport().get_visible_rect().size
	var origin:Vector3=game.cam.project_ray_origin(screen)
	var direction:Vector3=game.cam.project_ray_normal(screen)
	var hit:Dictionary=game.ray(origin,origin+direction*900.)
	if hit.is_empty() or hit.normal.y<.55:return Vector3.INF
	var point:Vector3=hit.position
	if absf(point.x)>game.LIMIT-1. or absf(point.z)>game.LIMIT-1.:return Vector3.INF
	return point

func camera_step(_dt:float)->bool:
	if game.mode not in ["game","upgrade"]:return false
	game.fx.set_storm_cutaway(state.cinematic() or commanding())
	if state.cinematic():
		var t:float=clampf(state.age/3.,0.,1.)
		var center:Vector3=state.origin
		var look:=center+Vector3.UP*57.
		if is_instance_valid(game.apocalypse_fx):look=game.apocalypse_fx.focus()
		var sweep:=lerpf(-.22,.25,smoothstep(0.,1.,t))
		game.cam.position=center+Vector3(38.,20.+t*10.,77.).rotated(Vector3.UP,sweep)
		game.cam.look_at(look)
		game.cam.fov=71.+8.*sin(t*PI)
		game.cam.far=900.
		game.cam.position+=Vector3(sin(clock*49.),cos(clock*43.),sin(clock*31.))*(.18+.12*(1.-t))
		return true
	if commanding():
		game.cam.far=900.
		game.cam.position=focus+Vector3(0.,altitude,altitude*.58)
		game.cam.look_at(focus)
		game.cam.fov=58.
		target=ground_target()
		return true
	return false

func impact_camera():
	if state.phase!="flood" or not is_instance_valid(game.player):return
	var strength:=0.
	for strike in state.strikes:
		var since:float=strike.age-state.STRIKE_WARNING
		if since<0. or since>.42:continue
		var distance:float=game.player.position.distance_to(strike.point)
		strength=maxf(strength,.24*(1.-since/.42)*clampf(1.-distance/90.,.08,1.))
	game.cam.position+=Vector3(sin(clock*63.),cos(clock*57.),0.)*strength

func _text(text:String,y:float,size:int,color:=Color.WHITE):
	var screen:=get_viewport_rect().size
	var width:=FONT.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var at:=Vector2((screen.x-width)*.5,y)
	draw_string_outline(FONT,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,7,Color(INK,.96))
	draw_string(FONT,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw():
	if not is_instance_valid(game) or game.mode not in ["game","upgrade"]:return
	var screen:=get_viewport_rect().size
	if state.cinematic():
		draw_rect(Rect2(0.,0.,screen.x,screen.y*.09),Color(INK,.97))
		draw_rect(Rect2(0.,screen.y*.86,screen.x,screen.y*.14),Color(INK,.97))
		_text("PREPARE FOR MY ARRIVAL, WORMS.",screen.y*.94,int(screen.y*.038),GOLD)
	elif state.phase=="warning":
		draw_rect(Rect2(0.,screen.y*.20,screen.x,screen.y*.20),Color(INK,.84))
		_text("PREPARE FOR THE FLOOD",screen.y*.285,int(screen.y*.052),GOLD)
		_text("GET TO HIGH GROUND IMMEDIATELY",screen.y*.355,int(screen.y*.027))
	elif commanding():
		if state.age<3.:
			_text("RT — CALL DOWN JUDGMENT" if game.pad else "CLICK — CALL DOWN JUDGMENT     WASD — PAN",screen.y*.10,int(screen.y*.024),GOLD)
		var center:=cursor*screen
		var tint:=GOLD if target.is_finite() else Color("ee816f")
		draw_arc(center,15.,0.,TAU,40,Color(INK,.9),5.,true)
		draw_arc(center,15.,0.,TAU,40,tint,2.,true)
		draw_line(center-Vector2(21.,0.),center+Vector2(21.,0.),tint,1.5,true)
		draw_line(center-Vector2(0.,21.),center+Vector2(0.,21.),tint,1.5,true)
