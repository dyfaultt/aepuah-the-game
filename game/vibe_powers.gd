extends RefCounted
## Dylan M's powers run on the fighter's clock. Helpers are exposed positions
## and health pools, never additional roster members or sources of hit stun.
const CHAIN = preload("res://hit_chain.gd")
const BODY_RADIUS = preload("res://melee.gd").BODY_RADIUS
const AMBER := Color("ff832b")
const BLUE := Color("45cfff")
const INFECTION := 5.
const TRANSIT := .18
const SUB_HEALTH := 12.
const ORBIT_HEIGHT := .84

var actor
var flight := 0.
var _travel := 0.
var _departure := Vector3.ZERO
var _mark
var target
var remaining := 0.
var _tick := 0.
var _cooldown := 0.

# The two orange jobs intercept and fetch. Blue infects and pursues.
var sub_pos: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var sub_hp: Array[float] = [0., 0., 0., 0.]
var _night := false
var _infection
var _shot := 0.
var _shield := 0.
var _intercept := 0.
var _fetch := 0.
var _virus := 0.
var _pursue := 0.
var _hunter
var _drone := Vector3.ZERO

func _init(fighter):
	actor = fighter

func reset():
	_mark = null
	target = null
	flight = 0.
	remaining = 0.
	_infection = null
	_hunter = null
	_night = false
	sub_hp.fill(0.)
	sub_pos.fill(Vector3.ZERO)

func busy() -> bool:
	return flight > 0. or target != null or _night

func _range() -> float:
	return actor.power(1, "Target range") * actor.gear.reach()

func ready(slot: int, wait := 0., heading := Vector3.ZERO) -> bool:
	# Check geometry when a queued move commits. An earlier check would
	# reject a valid weave if a target steps into reach during the windup.
	if wait > 0.: return true
	var v = actor.vibe
	if slot == 0:
		if _blink_end(heading).is_finite(): return true
		if actor.human: v.say("Path blocked", .72)
		return false
	if slot == 1:
		if busy(): return false
		if v.nearest(_range()) != null: return true
		if actor.human: v.say("No rival within %d m" % _range(), .72)
		return false
	return true

func activate(slot: int, heading := Vector3.ZERO) -> bool:
	var a = actor
	if slot == 2:
		_start_night()
		return true # R shares the game's regular meter and cast animation
	var dest := Vector3.ZERO
	if slot == 0:
		dest = _blink_end(heading)
		if not dest.is_finite(): return false
		a.cds[0] = (11. - a.levels[0]) / a.gear.stats
	else:
		_mark = a.vibe.nearest(_range())
		if not _mark: return false
		_departure = a.vibe.pos[1]
		_travel = clampf(a.position.distance_to(_mark.position) / 44., .20, .45)
		flight = _travel
		_cooldown = (13. - a.levels[1]) / a.gear.stats
		if a.human: a.fx.audio("silk_cast", -6., 1.35)
		if _mark.human: a.arena.announce("REMOTE ACCESS   /   DODGE", _travel)
	a.stats.casts += 1
	a.casting = a.CAST_TIME
	a.model.skill = slot
	a.fx.power(a, slot)
	if slot == 0: _blink(dest)
	return true

func knockout(slot: int):
	if slot == 1 and (target or flight > 0.): _recall()
	if slot == 4: _infection = null
	if slot == 5: _hunter = null

func update(dt: float):
	if flight > 0.: _outbound(dt)
	elif target != null: _attached(dt)
	if _night:
		if actor.ult > 0.: _night_step(dt)
		else:
			sub_hp.fill(0.)
			_infection = null
			_hunter = null
			_night = false

# Cut & Paste ----------------------------------------------------------------

func blink_heading() -> Vector3:
	var input: Vector3 = actor.flat(actor.walk)
	return input.normalized() if input.length() > .14 else -actor.flat(actor.facing).normalized()

func _blink_end(heading := Vector3.ZERO) -> Vector3:
	var a = actor
	var dir: Vector3 = heading if heading != Vector3.ZERO else blink_heading()
	# Shorten the same ray at the arena edge so a diagonal never turns.
	var distance: float = a.power(0, "Distance")
	for axis in [Vector3.AXIS_X, Vector3.AXIS_Z]:
		if absf(dir[axis]) > .00001:
			var edge: float = signf(dir[axis]) * a.arena.LIMIT
			distance = minf(distance, (edge - a.position[axis]) / dir[axis])
	if distance < .5: return Vector3.INF
	var end: Vector3 = a.position + dir * distance
	# Sweep the fighter's entire capsule along the route. A camera ray
	# would let the player tunnel through low ledges or narrow gaps.
	var hit := KinematicCollision3D.new()
	if a.test_move(a.global_transform, end - a.position, hit, .0003):
		end = a.position + dir * maxf(0., hit.get_travel().dot(dir) - .03)
	return end if end.distance_squared_to(a.position) >= .25 else Vector3.INF

func _move(to: Vector3, swap: bool):
	var a = actor
	var origin: Vector3 = a.position
	a.position = to
	a.invul = maxf(a.invul, TRANSIT)
	a.shove = Vector3.ZERO
	a.velocity.x = 0.
	a.velocity.z = 0.
	a.path.clear()
	a.path_cursor = 0
	a.renew_at = 0.
	a.vibe.event("swap" if swap else "blink", origin, to)
	if a.human:
		a.arena.kick = .14

func _blink(to: Vector3):
	var a = actor
	var origin: Vector3 = a.position
	_move(to, false)
	var radius: float = (.5 * a.levels[0] + 3.5) * a.gear.reach()
	var touched := []
	for point: Vector3 in [origin, to]:
		a.fx.ring(point, radius, AMBER, .39, false, true)
		for enemy in a.arena.fighters:
			if not a.can_hit(enemy): continue
			var delta: Vector3 = enemy.position - point
			if absf(delta.y) > 1.55 or a.flat(delta).length() > radius + BODY_RADIUS: continue
			if not a.arena.ray(point + Vector3.UP, enemy.position + Vector3.UP).is_empty(): continue
			# A target straddling both pulses can take both damage events,
			# but only a single one may acquire or extend a hit chain.
			var tag := 0 if enemy in touched else CHAIN.POWER
			enemy.take(a, a.power(0, "Burst damage"), 2., false, point, tag, .17)
			touched.append(enemy)

# Remote Access --------------------------------------------------------------

func _valid(enemy) -> bool:
	return is_instance_valid(enemy) and actor.can_hit(enemy)

func _socket(enemy) -> Vector3:
	return enemy.position + Vector3.UP * (enemy.bar_height * .57) - enemy.facing * .42

func _outbound(dt: float):
	var a = actor
	if not _valid(_mark):
		_recall()
		return
	flight = maxf(0., flight - dt)
	var u := 1. - flight / _travel
	a.vibe.pos[1] = _departure.lerp(_socket(_mark), u) + Vector3.UP * (.52 * sin(u * PI))
	if flight > .00001: return
	flight = 0.
	if _mark.dodge > 0. or _mark.invul > 0. or _mark.gear.trip > 0. or not a.arena.sees(a, _mark):
		if _mark.dodge > 0.: _mark.take(a, 0., 0.)
		if a.human: a.arena.announce("ACCESS DENIED", .68)
		_recall()
		return
	target = _mark
	a.vibe.remember(target)
	_mark = null
	remaining = INFECTION
	_tick = 1.
	a.vibe.event("attach", _departure, _socket(target))
	if target.human: a.fx.audio("silk_set", -5., 1.3)

func _attached(dt: float):
	if not _valid(target):
		_recall()
		return
	actor.vibe.pos[1] = _socket(target)
	remaining -= dt
	_tick -= dt
	if _tick <= .00001:
		_tick += 1.
		target.take(actor, actor.power(1, "Damage per tick"), 0., true)
	if remaining <= .00001 or not _valid(target): _recall()

func _recall():
	actor.cds[1] = _cooldown
	target = null
	_mark = null
	flight = 0.
	remaining = 0.

func recast(swap: bool) -> bool:
	var a = actor
	if not _valid(target) or not a.vibe.can_recast() or a.vibe.typing or a.vibe.hp[1] <= 0.: return false
	if swap:
		var spot := _behind_target()
		if not spot.is_finite():
			if a.human: a.arena.announce("NO ROOM TO SWAP", .7)
			return false
		if a.hitting > 0.: a.cancel_chain()
		_move(spot, true)
		a.facing = a.flat(target.position - spot).normalized()
		a.rotation.y = atan2(-a.facing.x, -a.facing.z)
		if a.human and not a.arena.autoplay: a.arena.yaw = a.rotation.y
		a.fx.ring(spot, 1.3, BLUE, .34, false, true)
	else:
		_force_quit()
	_recall()
	return true

func _behind_target() -> Vector3:
	# Access stays attached when its host turns a corner. Check the host's
	# side of the swap for capsule clearance, including low roofs.
	var a = actor
	var at: Transform3D = target.global_transform
	at.origin += Vector3.UP * .025
	for angle: float in [0., .56, -.56, 1.18, -1.18]:
		var offset: Vector3 = -target.facing.rotated(Vector3.UP, angle) * 1.24
		var spot := at.origin + offset
		if maxf(absf(spot.x), absf(spot.z)) > a.arena.LIMIT: continue
		if not a.test_move(at, offset, null, .0003, true): return spot
	return Vector3.INF

func _force_quit():
	# Interrupt a pending special, not a normal attack, movement or guard.
	var b = target
	b.silence = maxf(b.silence, 1.5)
	b._pending_power = -1
	if b.kind == 0:
		b.duel.interrupt(b)
		b.stop_web()
		if b.human: b.arena.end_web_hold()
	if b.heel_cast:
		b.heel_cast = null
		b.ult = 0.
		b.ult_age = 99.
	b.casting = 0.
	actor.vibe.event("quit", _socket(b), b.position + Vector3.UP)
	if b.human or actor.human:
		if b.human: actor.fx.audio("cut", -4., .82)
		actor.arena.announce("FORCE QUIT   /   1.5 s", .87)

# Night Shift ----------------------------------------------------------------

func _start_night():
	var a = actor
	_night = true
	sub_hp.fill(SUB_HEALTH)
	sub_pos.fill(a.position + Vector3.UP * 1.2)
	# If F was running, hand its victim to the infection subagent before
	# freeing the physical Codex symbol to deploy as the turret.
	_infection = target
	_hunter = null
	if target or flight > 0.: _recall()
	_shot = 0.
	_shield = 0.
	_intercept = 0.
	_fetch = 0.
	_virus = .5
	_pursue = .24
	a.vibe.event("ult", a.position, a.position)

func _night_step(dt: float):
	var a = actor
	var v = a.vibe
	var center: Vector3 = a.position + Vector3.UP * 1.35
	# The main agents fan out to either side of the seat. Their collision
	# centres continue to coincide with the two visible symbols.
	var fan := smoothstep(.23, .93, a.ult_age) * smoothstep(0., .39, a.ult)
	var right: Vector3 = a.facing.cross(Vector3.UP).normalized()
	for i in 2:
		var side := 1. if i == 1 else -1.
		var wing: Vector3 = center + right * side * 1.06 + Vector3.UP * (.35 + side * .055 * sin(a.ult_age * 3.))
		v.pos[i] = v.pos[i].lerp(wing, fan)
	for i in 4:
		var angle: float = a.ult_age * 1.65 + i * PI * .5
		sub_pos[i] = a.position + Vector3(cos(angle) * 1.68, ORBIT_HEIGHT + .16 + sin(angle * 2.) * .22, sin(angle) * 1.68)
	if a.ult_age < a.ULT_CAST_TIME: return
	_shot -= dt
	_shield -= dt
	_intercept -= dt
	_fetch -= dt
	_virus -= dt
	_pursue -= dt
	if v.hp[0] > 0. and _shield <= 0. and v.shield <= 0.:
		_shield = 4.
		v.shield = 3.
		v.event("shield", v.pos[0], center)
	if sub_hp[1] > 0. and _fetch <= 0.:
		_fetch = 4. if v.seek(3) else .65
	if not _valid(_infection): _infection = null
	if _infection: sub_pos[2] = _socket(_infection)
	if _hunter: _pursuit(dt)
	if minf(minf(_shot, _intercept), minf(_virus, _pursue)) > 0.: return
	var enemy = v.nearest(24. * a.gear.reach())
	if _shot <= 0.:
		_shot = a.power(2, "Turret interval") if enemy else .12
		if enemy and v.hp[1] > 0.: _zap(v.pos[1], enemy, a.power(2, "Turret damage"))
	if _intercept <= 0.:
		var close = a.arena.closest(a, 5.) if sub_hp[0] > 0. else null
		_intercept = 1.9 if close else .12
		if close:
			var delta: Vector3 = a.flat(close.position - a.position).normalized()
			sub_pos[0] = center + delta * .85
			if _zap(sub_pos[0], close, 2.): close.shove += delta * 9.
	if _virus <= 0.:
		if sub_hp[2] > 0. and not _infection and _valid(enemy): _infection = enemy
		_virus = 1. if _infection else .12
		if _infection:
			sub_pos[2] = _socket(_infection)
			_infection.take(a, 2., 0., true)
	if _pursue <= 0.:
		_pursue = 1.42 if enemy else .12
		if sub_hp[3] > 0. and _valid(enemy):
			_hunter = enemy
			_drone = sub_pos[3]

func _pursuit(dt: float):
	if not _valid(_hunter) or not actor.arena.sees(actor, _hunter):
		_hunter = null
		return
	var aim: Vector3 = _hunter.position + Vector3.UP
	var next := _drone.move_toward(aim, dt * 24.)
	if not actor.arena.ray(_drone, next).is_empty():
		_hunter = null
		return
	_drone = next
	sub_pos[3] = _drone
	if _drone.distance_to(aim) <= .88:
		_zap(_drone, _hunter, 3.)
		_hunter = null

func _zap(origin: Vector3, enemy, damage: float) -> bool:
	var impact: Vector3 = enemy.position + Vector3.UP
	if not actor.arena.ray(origin, impact).is_empty(): return false
	var before: float = enemy.hp
	actor.vibe.event("zap", origin, impact)
	enemy.take(actor, damage, 0., false, origin)
	return enemy.hp < before
