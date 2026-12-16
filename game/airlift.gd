extends RefCounted
## The host owns both ends of the grab. A guest only links the two existing
## fighter snapshots for the tether and prompts, never moves the passenger.
const RANGE := 4.5
const REGRAB_DELAY := 1.5
const SOCKET := Vector3(-.92, -1.15, -.16)
const PULL_SPEED := 36.

var actor
var target
var remote_candidate
var _held := 0.
var _protected_until := {}

func _init(fighter):
	actor = fighter

func _authority() -> bool:
	return not actor.arena.lan_match or actor.arena.lan.hosting

func _online() -> bool:
	return actor.vibe.suit.piloting() \
		and actor.active() and not actor.item_busy() and actor.stun <= 0. and actor.silence <= 0.

func candidate():
	if not _authority(): return remote_candidate
	if target or not _online() or actor.guard or actor.dodge > 0. or actor.vibe.hacks.selecting: return null
	var best = null
	var score := INF
	for mark in actor.arena.fighters:
		if not actor.can_hit(mark) or mark.summon_type != "" or mark.carried_by or mark.twister: continue
		var diff: Vector3 = mark.position - actor.position
		if diff.length_squared() > RANGE * RANGE: continue
		if mark.stun > 0. or mark.dodge > 0. or mark.invul > 0. or mark.gear.trip > 0. or mark.gear.frozen > 0.: continue
		if mark.guarding(actor.position) or mark.hit_chain.escape > 0.: continue
		if actor.vibe.suit.age < _protected_until.get(mark.number, 0.): continue
		# Favor the direction of flight without requiring a precise reticle hit.
		var rank := diff.length() - .6 * diff.normalized().dot(actor.facing)
		if rank < score and actor.arena.sees(actor, mark):
			score = rank
			best = mark
	return best

func toggle() -> bool:
	if not _authority(): return false
	if target:
		_release()
		actor.vibe.say("Rival released", .65)
		return true
	if not _online(): return false
	var mark = candidate()
	if not mark:
		actor.vibe.say("No grab within 4.5 m", .7)
		return false
	mark.interrupt_for_hit()
	mark.hit_chain.clear()
	mark.air_jump_requested = false
	mark.gainer_time = 0.
	mark.pickup_time = 0.
	mark.model.position.y = 0.
	mark.shove = Vector3.ZERO
	mark.walk = Vector3.ZERO
	# Detach the old floor flag before sweeping the suspended body. Otherwise
	# the passenger could jump off empty air on the first frame of a drop.
	mark.velocity = Vector3.UP * .1
	mark.move_and_slide()
	mark.velocity = Vector3.ZERO
	sync_passenger(mark)
	actor.vibe.say("Rival secured", .65)
	return true

func sync_passenger(mark):
	if target == mark: return
	if is_instance_valid(target) and target.carried_by == actor: target.carried_by = null
	target = mark
	_held = 0.
	if target: target.carried_by = actor

func _release():
	var mark = target
	sync_passenger(null)
	if not is_instance_valid(mark) or not mark.alive or mark.twister: return
	_protected_until[mark.number] = actor.vibe.suit.age + REGRAB_DELAY
	if mark.stun <= 0.:
		mark.hit_chain.release()
		mark.velocity = Vector3.DOWN * 3.
		mark.shove = Vector3.ZERO
	mark.path.clear()
	mark.path_cursor = 0
	mark.renew_at = 0.

func reset():
	remote_candidate = null
	if target and _authority(): _release()
	else: sync_passenger(null)
	_protected_until.clear()

func interrupt():
	if not target or not _authority(): return
	_release()
	actor.vibe.say("Grip broken", .65)

func update(dt: float):
	if not target or not _authority(): return
	if not _online() or not actor.can_hit(target) or target.carried_by != actor \
			or target.twister or target.gear.frozen > 0. or target.stun > 0.:
		interrupt()
		return
	# A blink cannot drag a body through a wall or across the map.
	if actor.position.distance_to(target.position) > RANGE + .8 or not actor.arena.sees(actor, target):
		interrupt()
		return
	_held += dt
	var goal: Vector3 = actor.position + actor.basis * SOCKET
	var edge: float = actor.arena.LIMIT
	goal.x = clampf(goal.x, -edge, edge)
	goal.z = clampf(goal.z, -edge, edge)
	goal.y = maxf(.001, goal.y)
	# Sweep the passenger's actual capsule. A floor can raise them alongside
	# the pilot, but a wall or low ceiling that separates them breaks the grip.
	var motion: Vector3 = (goal - target.position).limit_length(PULL_SPEED * dt)
	var hit: KinematicCollision3D = target.move_and_collide(motion, false, .0003)
	if hit:
		var along := hit.get_remainder().slide(hit.get_normal())
		if not along.is_zero_approx(): target.move_and_collide(along, false, .0003)
	var gap: Vector3 = goal - target.position
	if _held > .28 and (actor.flat(gap).length() > .7 or gap.y > .7 or gap.y < -1.65):
		interrupt()
		return
	target.velocity = Vector3.ZERO
	target.shove = Vector3.ZERO
	target.rotation.y = lerp_angle(target.rotation.y, actor.rotation.y + PI, minf(1., dt * 12.))
