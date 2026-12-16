extends RefCounted
## Denial of Service. The owner forwards input, advances match time and calls
## release_inputs() on pause. Side 0 is Dylan, side 1 is the defender.
## human_side selects one local player or -1 for CPU play. Online, both
## players control their own side and -1 is a spectator. Only the host ticks.
## The HUD reads these clocks in seconds and court coordinates from (0,0) at
## top left to (1,1) at bottom right. Apply the result once done becomes true.
const TYPING := 0
const RALLY := 1
const WORDS := [
	"REBOOT", "KERNEL", "RUNTIME", "OVERRIDE", "COMMAND", "TERMINAL",
	"COMPILE", "NETWORK", "BACKUP", "PACKET", "EXECUTE", "FIREWALL"]
const PADDLE_X := .052
const PADDLE_WIDTH := .016
const BALL_RADIUS := Vector2(.0113, .0304)
const GATE_RADIUS := .15
const CONTACT := PADDLE_X + PADDLE_WIDTH * .5 + BALL_RADIUS.x
const STEP := 1. / 120.
const INTRO_TIME := 1.1
const PLAY_TIME := 4.
const RESULT_TIME := .75

var kind: int
var level: int
var human_side: int
var online := false
var serial := 0
var defender := -1
var wire
var axes := [0., 0.]
var age := 0.
var intro := INTRO_TIME
var limit := PLAY_TIME
var left := limit
var winner := -1
var result_age := 0.
var done := false
var score := [0, 0]
var words := ["", ""]
var mistake := [0., 0.]
var ball := Vector2(.5, .5)
var velocity := Vector2.ZERO
var paddles := [.5, .5]
var sizes := [.26, .22]
var boost := 0.
var impact := [0., 0.]

var _rng := RandomNumberGenerator.new()
var _held := {}
var _stick := 0.
var _carry := 0.
var _think := [0., 0.]
var _aim := [.5, .5]

func _init(variant: int, rank: int, local: int, seed_value: int):
	kind = variant
	level = clampi(rank, 1, 3)
	human_side = local
	_rng.seed = seed_value
	if kind == TYPING:
		words.fill(WORDS[_rng.randi_range(0, WORDS.size()-1)])
		score[0] = level
		for i in 2: _think[i] = _rng.randf_range(.65, .80)
	else:
		sizes[0] = .22 + .04 * level
		# Both sides see the serve direction throughout the countdown.
		velocity.x = .51 if _rng.randi() % 2 else -.51
		velocity.y = _rng.randf_range(.34, .49) * (1. if _rng.randi() % 2 else -1.)

func release_inputs():
	_held.clear()
	_stick = 0.

func _finish(side: int):
	if winner >= 0: return
	winner = side
	intro = 0.
	release_inputs()

func forfeit(side: int):
	if side in [0, 1]: _finish(1 - side)

func input(e: InputEvent):
	if online or winner >= 0 or human_side not in [0, 1]: return
	if kind == TYPING:
		var code := letter_code(e)
		if code: type_letter(human_side, code)
	else:
		motion(e)

# LAN forwards only the single letter or paddle intent returned here.
func letter_code(e: InputEvent) -> int:
	if not e is InputEventKey or not e.pressed or e.is_echo() or intro > 0.: return 0
	if e.ctrl_pressed or e.alt_pressed or e.meta_pressed: return 0
	var code: int = e.unicode if e.unicode else (e.physical_keycode if e.physical_keycode else e.keycode)
	if code >= 97 and code <= 122: code -= 32
	return code if code >= KEY_A and code <= KEY_Z else 0

func type_letter(side: int, code: int):
	if winner >= 0 or intro > 0. or kind != TYPING: return
	if code == words[side].unicode_at(score[side]):
		_letter(side)
	else:
		mistake[side] = .28

func motion(e: InputEvent) -> bool:
	if e is InputEventKey:
		if e.is_echo(): return false
		var key: int = e.physical_keycode if e.physical_keycode else e.keycode
		if key not in [KEY_W, KEY_S, KEY_UP, KEY_DOWN]: return false
		_held[key] = e.pressed
	elif e is InputEventJoypadMotion and e.axis == JOY_AXIS_LEFT_Y:
		_stick = e.axis_value if absf(e.axis_value) > .18 else 0.
	elif e is InputEventJoypadButton and e.button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
		_held[e.button_index] = e.pressed
	else:
		return false
	return true

func _letter(side: int):
	mistake[side] = 0.
	score[side] += 1
	if score[side] == words[side].length(): _finish(side)

func local_axis() -> float:
	var ws := float(_held.get(KEY_S, false)) - float(_held.get(KEY_W, false))
	var arrows := float(_held.get(KEY_DOWN, false)) - float(_held.get(KEY_UP, false))
	var pad := float(_held.get(JOY_BUTTON_DPAD_DOWN, false)) - float(_held.get(JOY_BUTTON_DPAD_UP, false))
	return clampf(ws + arrows + pad + _stick, -1., 1.)

func _cpu_axis(side: int) -> float:
	# Sample the visible flight with limited foresight. A late bank or a
	# burst through the gate can beat the prediction between reactions.
	if _think[side] <= 0.:
		_think[side] = _rng.randf_range(.14, .21)
		_aim[side] = .5
		if (velocity.x < 0.) == (side == 0):
			var face := CONTACT if side == 0 else 1. - CONTACT
			var eta := clampf((face - ball.x) / velocity.x, 0., .20)
			var y := ball.y + velocity.y * eta
			var edge := clampf(y, BALL_RADIUS.y, 1. - BALL_RADIUS.y)
			# Block the opening serve safely, then attempt riskier edge
			# shots once the exchange is underway.
			var spread := .072 if score[side] == 0 else .27
			_aim[side] = 2. * edge - y + _rng.randf_range(-spread, spread)
	return clampf((_aim[side] - paddles[side]) * 16., -.54, .54)

func _rally():
	for i in 2:
		var axis: float = axes[i] if online else local_axis() if human_side == i else _cpu_axis(i)
		var half_height: float = sizes[i] * .5
		paddles[i] = clampf(paddles[i] + axis * 1.42 * STEP, half_height, 1. - half_height)
	var start := ball
	ball += velocity * STEP
	var edge := clampf(ball.y, BALL_RADIUS.y, 1. - BALL_RADIUS.y)
	if edge != ball.y:
		ball.y = 2. * edge - ball.y
		velocity.y = -velocity.y
	# Test crossings, not occupancy. The initial serve starts inside the
	# gate and a ball that has already missed cannot be caught from behind.
	if (start.x - .5) * (ball.x - .5) <= 0. and start.x != .5 and absf(ball.y - .5) <= GATE_RADIUS:
		velocity.x = clampf(velocity.x * 1.16, -1.16, 1.16)
		velocity.y = clampf(velocity.y * 1.16, -1.68, 1.68)
		boost = .30
	var side := 0 if velocity.x < 0. else 1
	var face := CONTACT if side == 0 else 1. - CONTACT
	var inward := 1. if side == 0 else -1.
	if (start.x - face) * inward > 0. and (ball.x - face) * inward <= 0.:
		var offset: float = (ball.y - paddles[side]) / (sizes[side] * .5 + BALL_RADIUS.y)
		if absf(offset) <= 1.:
			ball.x = 2. * face - ball.x
			velocity.x = inward * minf(1.16, absf(velocity.x) * 1.10)
			velocity.y = clampf(velocity.y * .23 + offset * 1.28, -1.55, 1.55)
			score[side] += 1
			impact[side] = .20
	if ball.x <= 0. or ball.x >= 1.:
		ball.x = clampf(ball.x, 0., 1.)
		mistake[side] = .28
		_finish(1 - side)

func advance(dt: float):
	# The same serve and input sequence resolve identically across frame rates.
	_carry += maxf(0., dt)
	while not done and _carry + .0000001 >= STEP:
		_carry -= STEP
		age += STEP
		boost = maxf(0., boost - STEP)
		for i in 2:
			impact[i] = maxf(0., impact[i] - STEP)
			mistake[i] = maxf(0., mistake[i] - STEP)
		if winner >= 0:
			result_age += STEP
			done = result_age >= RESULT_TIME - .000001
			continue
		if intro > 0.:
			intro = maxf(0., intro - STEP)
			if intro < .000001: intro = 0.
			continue
		left -= STEP
		for i in 2:
			_think[i] -= STEP
			if not online and kind == TYPING and human_side != i and _think[i] <= 0. and winner < 0:
				_think[i] = _rng.randf_range(.32, .48)
				_letter(i)
		if kind == RALLY: _rally()
		if left < .000001:
			left = 0.
			_finish(0 if score[0] > score[1] else 1)
