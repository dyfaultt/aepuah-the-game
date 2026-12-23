extends RefCounted
## The host simulates the suit. Guests draw the same paths from snapshots,
## without running target selection, movement or damage for the missiles.
const ACTIVATE := 1.5
const RELEASE := .45
const RANGE := 38.
const RELOAD := 1.6
const VOLLEYS := 3
const CEILING := 32.
const CRUISE := 10.
const BOOST := 15.
const DAMAGE := 6.
const COUNT := 3
const STAGGER := .09
const TINT := Color("37ffdf")
const GLYPH = preload("res://codex_missile.gdshader")
const SNAPSHOT_SIZE := 9 + COUNT * 5 + 1

class Bolt:
	var slot: int
	var time: float
	var pos: Vector3
	var enemy
	var origin: Vector3
	var bow: Vector3
	var travel: float

var actor
var active := false
var age := 0.
var duration := 0.
var left := 0.
var flying := false
var salvo_age := 99.
var overhealth := 0.
var max_overhealth := 0.
var volleys := 0
var reload := 0.
var pitch := 0.
var lift
var missiles: Array[Bolt] = []
var _ceiling := CEILING
var _auto_fire := 0.
var _glyphs: Array[MeshInstance3D] = []
var _remote := false
var _impacts: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]

func _init(fighter):
	actor = fighter
	lift = preload("res://airlift.gd").new(actor)

func _disarm():
	lift.reset()
	active = false
	age = 0.
	duration = 0.
	left = 0.
	flying = false
	salvo_age = 99.
	overhealth = 0.
	max_overhealth = 0.
	volleys = 0
	reload = 0.

func reset():
	_disarm()
	pitch = 0.
	_remote = false
	missiles.clear()
	_impacts.fill(Vector3.ZERO)
	for glyph in _glyphs: glyph.hide()

func start() -> bool:
	if not actor.active() or actor.ult > 0. or not actor.vibe.can_start_ultimate(): return false
	if actor.item_busy(): return false
	reset()
	active = true
	duration = ACTIVATE + actor.power(2, "Flight") + RELEASE
	left = duration
	max_overhealth = actor.power(2, "Overhealth")
	overhealth = max_overhealth
	volleys = VOLLEYS
	_auto_fire = ACTIVATE + .25
	_ceiling = maxf(CEILING, actor.position.y + (CEILING if actor.is_on_floor() else 0.))
	return true

func absorb(amount: float) -> float:
	if not active or amount <= 0. or overhealth <= 0.: return amount
	var spent := minf(overhealth, amount)
	overhealth -= spent
	return amount - spent

func _bot() -> bool:
	return not actor.human or actor.arena.autoplay

func update(dt: float):
	if active:
		age += dt
		left = maxf(0., duration - age)
		actor.ult = left
		actor.ult_age = age
		lift.update(dt)
		reload = maxf(0., reload - dt)
		salvo_age += dt
		if left <= .00001:
			_disarm()
			actor.ult = 0.
		elif _bot() and volleys > 0 and reload <= .00001 and age >= _auto_fire:
			_auto_fire = age + .25
			fire()
	# Let a volley launched at the last second finish its flight. Death
	# and retry still cancel every projectile immediately through reset().
	for i in range(missiles.size() - 1, -1, -1):
		var bolt := missiles[i]
		if not _advance(bolt, dt): missiles.remove_at(i)

func piloting() -> bool:
	return active and age + .00001 >= ACTIVATE and left > RELEASE + .00001

func remaining() -> float:
	return clampf(left - RELEASE, 0., maxf(0., duration - ACTIVATE - RELEASE))

func motion(dt: float):
	var a = actor
	if a.stun > 0. or a.gear.frozen > 0.:
		a.velocity.y -= dt * 23.
		if a.hit_chain.linked: a.hit_chain.follow_air(a, dt)
		flying = not a.is_on_floor()
		return
	var desired := Vector3.ZERO
	if age + .00001 < ACTIVATE:
		# Hold the pilot in frame until the last shells seal, then lift
		# the real capsule before the twelve seconds of control begin.
		desired.y = 6.4 * sin(PI * smoothstep(.94, ACTIVATE, age))
	elif left <= RELEASE + .00001:
		desired.y = -6. * smoothstep(0., RELEASE, RELEASE - left)
	else:
		var bot := _bot()
		var boost: bool = (a.want_run or bot) and not a.guard and a.hitting <= 0.
		var speed: float = (BOOST if boost else CRUISE) * a.gear.stats
		if a.guard: speed *= .44
		if a.hitting > 0.: speed *= .64
		# Tilt just the forward component of the camera-relative input.
		# This preserves analog speed, lateral strafing and diagonal aim.
		var forward: Vector3 = a.flat(a.facing).normalized()
		var right := forward.cross(Vector3.UP)
		var climb := int(a.mantle.held) - int(a.suit_down)
		var angle := 0. if bot or climb else clampf(pitch, -1.48, 1.48)
		var aim := forward * cos(angle) + Vector3.UP * sin(angle)
		desired = (aim * a.walk.dot(forward) + right * a.walk.dot(right)) * speed
		if climb: desired.y = 8. * climb
		if bot and volleys == 0: desired.y = -4.
	desired.y = minf(desired.y, 8. * maxf(0., _ceiling - a.position.y))
	# Brake faster than we accelerate. Let go to park in midair, including
	# after a steep climb. Collision resolution stays in move_and_slide.
	var velocity: Vector3 = a.velocity
	var planar := Vector3(desired.x, 0., desired.z)
	var horizontal := Vector3(velocity.x, 0., velocity.z).move_toward(planar, dt * (96. if planar.is_zero_approx() else 69.))
	var vertical := move_toward(velocity.y, desired.y, dt * (96. if is_zero_approx(desired.y) else 69.))
	a.velocity = Vector3(horizontal.x, vertical, horizontal.z)
	flying = not a.is_on_floor() or vertical > .02

func target():
	return actor.vibe.nearest(RANGE, false, false, true)

func fire() -> bool:
	if not piloting() or reload > .00001 or actor.vibe.hacks.selecting: return false
	if volleys <= 0:
		if not _bot(): actor.vibe.say("Missiles depleted", .66)
		return false
	if not actor.active() or actor.stun > 0. or actor.casting > .00001 or actor.silence > 0.: return false
	if actor.item_busy() or actor.guard or actor.dodge > 0. or actor.vibe.typing: return false
	var mark = target()
	if not mark:
		if not _bot(): actor.vibe.say("No lock within 38 m", .66)
		return false
	actor.vibe.remember(mark)
	volleys -= 1
	reload = RELOAD
	salvo_age = 0.
	_impacts.fill(Vector3.ZERO)
	for i in COUNT:
		var bolt := Bolt.new()
		bolt.slot = i
		bolt.time = -STAGGER * i
		bolt.enemy = mark
		bolt.pos = actor.position + Vector3.UP * 1.46
		missiles.append(bolt)
	return true

func _advance(bolt: Bolt, dt: float) -> bool:
	var mark = bolt.enemy
	if not is_instance_valid(mark) or not actor.can_hit(mark) or mark.twister: return false
	var spawn := bolt.time <= 0.
	bolt.time += dt
	if bolt.time <= 0.: return true
	var aim: Vector3 = mark.position + Vector3.UP
	if spawn:
		var lane: float = [-1., 1., 0.][bolt.slot]
		var side: Vector3 = (aim - actor.position).cross(Vector3.UP).normalized()
		var chest: Vector3 = actor.position + Vector3.UP * 1.46
		bolt.pos = chest
		bolt.origin = chest + side * lane * .42 + Vector3.UP * (.36 if lane == 0. else .04)
		var distance := chest.distance_to(aim)
		bolt.travel = clampf(.23 + distance * .02, .32, 1.04)
		var spread := clampf(distance * .19, .5, 2.)
		bolt.bow = (side * lane + Vector3.UP * (1.12 if lane == 0. else .41)) * spread
	var t := clampf(bolt.time / bolt.travel, 0., 1.)
	# Re-evaluate a curved arc against the moving mark. A blink can still
	# break contact: travel per frame and the lifetime are both bounded.
	var curve := bolt.origin.lerp(aim, t) + bolt.bow * (4. * t * (1. - t))
	var next := bolt.pos.move_toward(curve, dt * 52.)
	if not next.is_equal_approx(bolt.pos):
		var wall: Dictionary = actor.arena.ray(bolt.pos, next)
		if wall:
			_impact(bolt.slot, wall.position)
			return false
	bolt.pos = next
	if t >= .85 and next.distance_squared_to(aim) <= .45 * .45:
		if next.is_equal_approx(aim) or actor.arena.ray(next, aim).is_empty():
			mark.take(actor, DAMAGE, 0., false, bolt.origin)
			_impact(bolt.slot, next)
			return false
	return bolt.time < 1.3

func _impact(slot: int, pos: Vector3):
	_impacts[slot] = pos
	actor.fx.burst(pos, TINT, 7)
	actor.fx.ring(pos, .64, TINT, .19, false, false)
	if actor.arena.cam.global_position.distance_squared_to(pos) < 32. * 32.:
		actor.fx.audio("vc_zap", -12., 1. + .13 * slot)

func _build_glyphs():
	for i in COUNT:
		var glyph := MeshInstance3D.new()
		var mat := ShaderMaterial.new()
		mat.shader = GLYPH
		glyph.mesh = QuadMesh.new()
		glyph.material_override = mat
		glyph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glyph.name = "ChatGPT_%d" % i
		actor.vibe.visuals.world.add_child(glyph)
		glyph.hide()
		_glyphs.append(glyph)

func display(dt: float):
	if _glyphs.is_empty() and missiles.is_empty(): return
	if _glyphs.is_empty() and not missiles.is_empty(): _build_glyphs()
	var visible_slots := 0
	for bolt in missiles:
		if bolt.time < 0.: continue
		visible_slots |= 1 << bolt.slot
		var glyph := _glyphs[bolt.slot]
		var pos := bolt.pos
		if glyph.visible:
			var last := glyph.position
			if _remote: pos = last.lerp(pos, minf(1., dt * 30.))
			var fx = actor.fx.action_fx
			fx.streak(last, pos, Color("158eff"), .176, .21)
			fx.streak(last, pos, TINT, .082, .165)
			fx.streak(last, pos, Color.WHITE, .029, .1)
		var distance: float = actor.arena.cam.global_position.distance_to(pos)
		var size := clampf(distance * .043, .88, 1.54)
		glyph.transform = Transform3D(actor.vibe.visuals.view.scaled(Vector3.ONE * size), pos)
		glyph.material_override.set_shader_parameter("phase", bolt.time * 2.6 + bolt.slot)
		glyph.show()
	for i in _glyphs.size():
		if not (visible_slots & (1 << i)): _glyphs[i].hide()

# Nine suit values, then a fixed slot per glyph. Keep impact positions until
# the next volley so losing a network frame cannot lose the terminal flash.
func capture(data: PackedFloat32Array):
	var offset := data.size()
	data.append_array(PackedFloat32Array([float(active), age, duration, float(flying),
		salvo_age, overhealth, max_overhealth, volleys, reload]))
	data.resize(offset + SNAPSHOT_SIZE)
	data[offset + SNAPSHOT_SIZE - 1] = lift.target.number if is_instance_valid(lift.target) else -1
	for i in COUNT:
		var p: Vector3 = _impacts[i]
		if p == Vector3.ZERO: continue
		var k := offset + 9 + i * 5
		data[k] = 2.
		data[k + 2] = p.x
		data[k + 3] = p.y
		data[k + 4] = p.z
	for bolt in missiles:
		var k := offset + 9 + bolt.slot * 5
		data[k] = 1.
		data[k + 1] = bolt.time
		data[k + 2] = bolt.pos.x
		data[k + 3] = bolt.pos.y
		data[k + 4] = bolt.pos.z

func receive(data: PackedFloat32Array, offset: int):
	var passenger := int(data[offset + SNAPSHOT_SIZE - 1])
	var equipped := data[offset] >= .5
	var roster: Array = actor.arena.fighters
	lift.sync_passenger(roster[passenger] if equipped and passenger >= 0 and passenger < roster.size() else null)
	if not equipped and not active and missiles.is_empty(): return
	var fresh := equipped and (not active or age > data[offset + 1] or volleys != int(data[offset + 7]))
	if fresh:
		_impacts.fill(Vector3.ZERO)
		for glyph in _glyphs: glyph.hide()
	_remote = true
	active = equipped
	age = data[offset + 1]
	duration = data[offset + 2]
	left = maxf(0., duration - age)
	flying = data[offset + 3] > .5
	salvo_age = data[offset + 4]
	overhealth = data[offset + 5]
	max_overhealth = data[offset + 6]
	volleys = int(data[offset + 7])
	reload = data[offset + 8]
	missiles.clear()
	for i in COUNT:
		var k := offset + 9 + i * 5
		var pos := Vector3(data[k + 2], data[k + 3], data[k + 4])
		match int(data[k]):
			1:
				var bolt := Bolt.new()
				bolt.slot = i
				bolt.time = data[k + 1]
				bolt.pos = pos
				missiles.append(bolt)
			2:
				if _impacts[i] == Vector3.ZERO: _impact(i, pos)
