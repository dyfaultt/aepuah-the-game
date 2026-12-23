extends RefCounted
## Only the authority chooses a target and applies damage. The menu costs
## nothing before commit and never silently retargets a different fighter.
const RANGE := 38.
const TIMEOUT := 4.
const COOLDOWN := 18.
const DURATION := 6.
const TICKS := 6
const SIPHON := 1
const CORRUPT := 2
const CRASH := 3
const STATS := ["", "Siphon", "Corrupt", "Crash"]

var actor
var target
var selecting := false
var left := 0.
var effect := 0
var age := 0.
var ticks := 0
var healed := 0.
var _damage := 0.
var _linger := 0.

func _init(fighter):
	actor = fighter

func reset():
	target = null
	selecting = false
	left = 0.
	effect = 0
	age = 0.
	ticks = 0
	healed = 0.
	_damage = 0.
	_linger = 0.

func busy() -> bool:
	return selecting or (effect == CORRUPT and ticks < TICKS)

func cancel():
	# A closed selector cannot interrupt an already committed effect.
	if selecting: reset()

func open() -> bool:
	if busy() or not actor.ready_to_act() or actor.cds[1] > .00001 or actor.silence > 0.: return false
	if not actor.vibe.available(1) or actor.gear.flight.on or actor.vibe.typing: return false
	var enemy = actor.vibe.nearest(RANGE, false, false, true)
	if not enemy:
		if actor.human: actor.vibe.say("No lock within 38 m", .75)
		return false
	reset()
	target = enemy
	selecting = true
	left = TIMEOUT
	if not actor.human or actor.arena.autoplay:
		var choice := CORRUPT
		if target.combat_hp() <= actor.power(1, "Crash"): choice = CRASH
		elif actor.hp <= actor.gear.max_hp() * .65: choice = SIPHON
		return select(choice)
	return true

func _locked() -> bool:
	if not actor.active() or actor.silence > 0. or actor.stun > 0. or actor.item_busy(): return false
	if actor.vibe.hp[1] <= 0. or actor.gear.flight.on: return false
	if not is_instance_valid(target) or not actor.can_hit(target) or target.twister: return false
	if actor.position.distance_squared_to(target.position) > RANGE * RANGE: return false
	return actor.arena.sees(actor, target)

func select(option: int) -> bool:
	if not selecting or option < SIPHON or option > CRASH: return false
	if not _locked() or left <= 0. or actor.cds[1] > .00001:
		cancel()
		return false
	if not actor.ready_to_act(): return false
	selecting = false
	left = 0.
	effect = option
	_damage = actor.power(1, STATS[option])
	actor.cds[1] = COOLDOWN
	actor.casting = .3
	actor.model.skill = 1
	actor.stats.casts += 1
	actor.vibe.remember(target)
	actor.fx.power(actor, 1)
	if effect != CORRUPT:
		var before: float = target.combat_hp()
		target.take(actor, _damage, 0.)
		ticks = 1
		if effect == SIPHON:
			var removed := clampf(before - target.combat_hp(), 0., _damage)
			var initial: float = actor.hp
			actor.restore(removed)
			healed = actor.hp - initial
	return true

func update(dt: float):
	if selecting:
		left = maxf(0., left - dt)
		if left <= .00001 or not _locked(): cancel()
		return
	if effect == 0: return
	age = minf(DURATION, age + dt)
	if not actor.active() or not is_instance_valid(target) or not actor.can_hit(target):
		reset()
		return
	if effect != CORRUPT:
		# Keep the mark for the short visual without tying up Codex.
		if age >= .8: reset()
		return
	if ticks == TICKS:
		# Give the final pulse a frame on every peer without reserving Codex.
		_linger -= dt
		if _linger <= 0.: reset()
		return
	# Range and cover matter at commit. Corrupt then follows its original
	# target for six pulses, even after a blink or an upgrade.
	while ticks < TICKS and age + .00001 >= (ticks + 1) * DURATION / TICKS:
		ticks += 1
		target.take(actor, _damage, 0.)
		if not target.active():
			reset()
			return
		if ticks == TICKS: _linger = .26
