extends RefCounted
## The host owns the simulation. Each reliable input is a duel id, input
## sequence, action and scalar. The session supplies the sender's hero after
## checking round membership. Neither player chooses a side or reports hits.
const Duel = preload("res://service_duel.gd")
const INPUT_SIZE := 4
const AXIS_STEPS := 32
enum { LETTER, PADDLE, CONCEDE }

class Channel:
	var sent := 0
	var received := [0, 0]
	var last_axis := 0

# Only the guest samples between 30 Hz snapshots. This presentation state
# cannot change the host's timer, collisions, scores or winner.
class View:
	var age := 0.
	var result_age := 0.
	var paddles := [.5,.5]
	var ball := Vector2(.5,.5)
	var _last := -1.
	var _remaining := 0.

	func update(d,dt:float):
		if d.age!=_last:
			_remaining = 0. if _last<0. else clampf(d.age-_last,1./60.,.05)
			_last = d.age
		var fraction := minf(1.,dt/_remaining) if _remaining>0. else 1.
		_remaining = maxf(0.,_remaining-dt)
		age = lerpf(age,d.age,fraction)
		result_age = lerpf(result_age,d.result_age,fraction)
		ball = ball.lerp(d.ball,fraction)
		for i in 2:paddles[i] = lerpf(paddles[i],d.paddles[i],fraction)

static func _side(d, hero: int) -> int:
	if hero == 3: return 0
	return 1 if hero == d.defender and hero >= 0 else -1

static func bind(d, serial: int, defender: int, hero: int):
	d.serial = serial
	d.defender = defender
	d.human_side = _side(d, hero)
	d.online = true
	d.wire = Channel.new()
	return d

static func _active(d) -> bool:
	return d != null and d.online and d.serial > 0 and d.winner < 0 and not d.done

static func _packet(d, action: int, value: int) -> PackedInt32Array:
	d.wire.sent += 1
	return PackedInt32Array([d.serial, d.wire.sent, action, value])

static func encode(d, e: InputEvent) -> PackedInt32Array:
	if not _active(d) or d.human_side < 0: return PackedInt32Array()
	if d.kind == Duel.TYPING:
		var code: int = d.letter_code(e)
		return _packet(d, LETTER, code) if code else PackedInt32Array()
	if not d.motion(e): return PackedInt32Array()
	var axis := roundi(d.local_axis() * AXIS_STEPS)
	if axis == d.wire.last_axis: return PackedInt32Array()
	d.wire.last_axis = axis
	return _packet(d, PADDLE, axis)

static func release(d) -> PackedInt32Array:
	if not _active(d) or d.human_side < 0: return PackedInt32Array()
	d.release_inputs()
	if d.kind != Duel.RALLY or d.wire.last_axis == 0: return PackedInt32Array()
	d.wire.last_axis = 0
	return _packet(d, PADDLE, 0)

static func forfeit(d) -> PackedInt32Array:
	if not _active(d) or d.human_side < 0: return PackedInt32Array()
	return _packet(d, CONCEDE, 0)

static func accept(d, hero: int, packet: PackedInt32Array) -> bool:
	if not _active(d) or packet.size() != INPUT_SIZE or packet[0] != d.serial: return false
	var side := _side(d, hero)
	if side < 0 or packet[1] <= d.wire.received[side]: return false
	var value := packet[3]
	match packet[2]:
		LETTER:
			if d.kind != Duel.TYPING or d.intro > 0. or value < KEY_A or value > KEY_Z: return false
			d.type_letter(side, value)
		PADDLE:
			if d.kind != Duel.RALLY or value < -AXIS_STEPS or value > AXIS_STEPS: return false
			d.axes[side] = float(value) / AXIS_STEPS
		CONCEDE:
			if value != 0: return false
			d.forfeit(side)
		_: return false
	d.wire.received[side] = packet[1]
	return true

# Flat host snapshot on the existing ordered state stream. Only the word
# index and correct counts cross the wire, never the players' typed text.
enum { ID, DEFENDER, KIND, LEVEL, AGE, INTRO, LEFT, WINNER, RESULT,
		SCORE_A, SCORE_B, MISS_A, MISS_B, COMMON }
enum { BX = COMMON, BY, VX, VY, PAD_A, PAD_B, BOOST, HIT_A, HIT_B, RALLY_SIZE }

static func capture(d) -> PackedFloat32Array:
	if d == null or d.done: return PackedFloat32Array()
	var state := PackedFloat32Array([d.serial, d.defender, d.kind, d.level, d.age, d.intro,
			d.left, d.winner, d.result_age, d.score[0], d.score[1], d.mistake[0], d.mistake[1]])
	if d.kind == Duel.TYPING:
		state.append(Duel.WORDS.find(d.words[0]))
	else:
		state.append_array(PackedFloat32Array([d.ball.x, d.ball.y, d.velocity.x, d.velocity.y,
				d.paddles[0], d.paddles[1], d.boost, d.impact[0], d.impact[1]]))
	return state

static func receive(d, state: PackedFloat32Array, hero: int):
	if state.is_empty(): return null
	if state.size() not in [COMMON + 1, RALLY_SIZE]: return d
	for item in state:
		if not is_finite(item): return d
	var variant := int(state[KIND])
	if variant not in [Duel.TYPING, Duel.RALLY] or int(state[DEFENDER]) not in [0, 1, 2]: return d
	if variant == Duel.TYPING:
		if state.size() != COMMON + 1 or int(state[COMMON]) < 0 or int(state[COMMON]) >= Duel.WORDS.size(): return d
	elif state.size() != RALLY_SIZE: return d
	# Keep held controls and the monotonic input counter through snapshots.
	if d == null or d.serial != int(state[ID]):
		d = bind(Duel.new(variant, int(state[LEVEL]), -1, 0), int(state[ID]), int(state[DEFENDER]), hero)
	elif d.age > state[AGE] + .0001: return d
	d.age = state[AGE]
	d.intro = state[INTRO]
	d.left = state[LEFT]
	d.winner = int(state[WINNER])
	d.result_age = state[RESULT]
	for i in 2:
		d.score[i] = int(state[SCORE_A + i])
		d.mistake[i] = state[MISS_A + i]
	if variant == Duel.TYPING:
		d.words.fill(Duel.WORDS[int(state[COMMON])])
	else:
		d.ball = Vector2(state[BX], state[BY])
		d.velocity = Vector2(state[VX], state[VY])
		d.boost = state[BOOST]
		for i in 2:
			d.paddles[i] = state[PAD_A + i]
			d.impact[i] = state[HIT_A + i]
	return d
