extends RefCounted
## Dylan M's powers run on the fighter's clock. Helpers are exposed positions
## and health pools, never additional roster members or sources of hit stun.
const CHAIN = preload("res://hit_chain.gd")
const BODY_RADIUS = preload("res://melee.gd").BODY_RADIUS
const AMBER := Color("ff832b")
const BLUE := Color("45cfff")
const TRANSIT := .18
var actor

func _init(fighter):
	actor = fighter

func busy() -> bool:
	return actor.vibe.hacks.busy()

func ready(slot: int, wait := 0., heading := Vector3.ZERO) -> bool:
	# Check geometry when a queued move commits. An earlier check would
	# reject a valid weave if a target steps into reach during the windup.
	if wait > 0.: return true
	var v = actor.vibe
	if slot == 0:
		if v.suit.lift.target:
			if actor.human: v.say("Release first", .75)
			return false
		if _blink_end(heading).is_finite(): return true
		if actor.human: v.say("Path blocked", .72)
		return false
	if slot == 1:
		if actor.gear.flight.on and actor == actor.arena.player: v.say("Land first")
		return not busy() and not actor.gear.flight.on
	return true

func activate(slot: int, heading := Vector3.ZERO) -> bool:
	var a = actor
	if slot == 1: return a.vibe.hacks.open()
	var dest := _blink_end(heading)
	if not dest.is_finite(): return false
	a.cds[0] = (11. - a.levels[0]) / a.gear.stats
	a.stats.casts += 1
	a.casting = a.CAST_TIME
	a.model.skill = slot
	a.fx.power(a, slot)
	_blink(dest)
	return true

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

func _move(to: Vector3):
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
	a.vibe.event("blink", origin, to)
	if a == a.arena.player:
		a.arena.kick = .14

func _blink(to: Vector3):
	var a = actor
	var origin: Vector3 = a.position
	_move(to)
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
