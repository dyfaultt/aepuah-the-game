extends SceneTree
## Run the actual character controller at 30, 60 and 120 updates per second.
## A test deck above campus keeps the collision cases independent of loot.
const BASE := Vector3(0.,110.,0.)
var game
var dylan
var iggy
var powers
var wall: StaticBody3D
var hz := 60
var failures := []
var checks := 0

func _initialize(): call_deferred("run")

func expect(condition: bool, what: String):
	checks += 1
	if condition: return
	var label := "%d Hz  %s" % [hz, what]
	failures.append(label)
	push_error(label)

func block(size: Vector3, point: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = size
	body.add_child(hit)
	game.add_child(body)
	body.position = point
	body.force_update_transform()
	return body

func step(frames: int):
	var dt := 1. / hz
	for frame in frames:
		game.elapsed += dt
		dylan.advance(dt)
		iggy.advance(dt)

func setup():
	wall.position = BASE + Vector3.RIGHT * 40.
	wall.force_update_transform()
	for actor in [dylan, iggy]:
		actor._reset_state()
		actor.next_think = 10000.
		actor.position = BASE + Vector3.UP * .01
	iggy.position += Vector3.FORWARD * 7.
	iggy.facing = Vector3.BACK
	game.yaw = 0.
	step(4)

func key(down: bool, pad := false):
	var event
	if pad:
		event = InputEventJoypadButton.new()
		event.button_index = JOY_BUTTON_RIGHT_SHOULDER
	else:
		event = InputEventKey.new()
		event.physical_keycode = KEY_F
	event.pressed = down
	game.survey = false
	game._input(event)
	game.survey = true

func overdrive():
	dylan.charge = 100.
	dylan.cast(2)
	var suit = dylan.vibe.suit
	expect(suit.active and dylan.charge == 0. and dylan.stats.ultimates == 1, "Overdrive spends ultimate charge")
	expect(dylan.vibe.available(1) and dylan.cds[1] == 0., "Quick Hacks has independent cooldown")
	expect(not suit.fire() and suit.volleys == 3, "no volley during assembly")
	step(roundi(hz * suit.ACTIVATE))
	expect(suit.piloting() and is_equal_approx(suit.remaining(), 12.), "twelve usable seconds after assembly")
	expect(suit.flying and dylan.position.y > BASE.y + .8, "automatic lift")

func physical(code: int, down: bool):
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	game.survey = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	game.survey = true

func press_q(held: Array):
	# No physics step between the direction and Q. The cast must sample
	# the live keyboard state instead of reusing the previous frame.
	for code in held: physical(code, true)
	physical(KEY_Q, true)
	physical(KEY_Q, false)
	for code in held: physical(code, false)

func direction(held: Array, expected: Vector3, level: int, yaw := 0.):
	setup()
	game.yaw = yaw
	dylan.walk = -expected
	dylan.levels[0] = level
	var start: Vector3 = dylan.position
	press_q(held)
	var distance: float = [14., 17., 20.][level - 1]
	var delta: Vector3 = dylan.position - start
	var label := "Q level %d keys %s yaw %.2f" % [level, held, yaw]
	expect(delta.distance_to(expected.normalized() * distance) < .002, "%s moved %s" % [label, delta])
	expect(dylan.stats.casts == 1 and dylan.cds[0] == 11. - level, label + " charges once")

func directions():
	direction([KEY_W], Vector3.FORWARD, 1)
	direction([KEY_S], Vector3.BACK, 1)
	direction([KEY_A], Vector3.LEFT, 2)
	direction([KEY_D], Vector3.RIGHT, 2)
	direction([KEY_W, KEY_D], Vector3(1., 0., -1.), 3)
	direction([KEY_A, KEY_S], Vector3(-1., 0., 1.), 3)
	direction([], Vector3.BACK, 1)
	direction([KEY_W], Vector3.LEFT, 3, PI * .5)
	direction([], Vector3.RIGHT, 2, PI * .5)

func arena_edge():
	# Clipping each axis independently would redirect the diagonal along
	# the boundary. The two coordinates must travel equal distances.
	for start in [Vector3(game.LIMIT - 3., .01, 0.), Vector3(0., .01, 3. - game.LIMIT)]:
		setup()
		dylan.position = BASE + start
		press_q([KEY_W, KEY_D])
		var edge: Vector3 = BASE + start + Vector3(3., 0., -3.)
		expect(dylan.position.distance_to(edge) < .002, "diagonal stops on its original ray at %s" % edge)
		setup()
		dylan.position = edge
		press_q([KEY_W, KEY_D])
		expect(dylan.position == edge and dylan.cds[0] == 0. and dylan.stats.casts == 0,
				"outward diagonal at %s costs nothing" % edge)
		press_q([KEY_S, KEY_A])
		var back := Vector3(-1., 0., 1.).normalized() * 14.
		expect(dylan.position.distance_to(edge + back) < .002, "diagonal back into the arena travels full distance")

func buffered_blink():
	for reverse in [false, true]:
		setup()
		dylan.strike()
		step(2)
		press_q([KEY_W])
		expect(dylan._pending_power == 0 and dylan.cds[0] == 0., "W + Q buffers during the opener")
		if reverse: physical(KEY_S, true)
		# The ordinary movement poll now sees a release or a change of
		# direction. Only measure the step on which the blink commits.
		var previous: Vector3 = dylan.position
		for frame in hz:
			game.drive(1. / hz)
			previous = dylan.position
			step(1)
			if dylan.cds[0] > 0.: break
		if reverse: physical(KEY_S, false)
		var delta: Vector3 = dylan.position - previous
		var action := "switching to S" if reverse else "releasing W"
		expect(dylan.stats.casts == 1 and delta.distance_to(Vector3.FORWARD * 14.) < .25,
				"buffered Q stays forward after %s, moved %s" % [action, delta])
	setup()
	dylan.strike()
	press_q([KEY_W])
	dylan.cancel_chain()
	press_q([KEY_S])
	expect(dylan.stats.casts == 1 and dylan.position.z > 13.9, "cancelled Q cannot steer the next cast")

func burst():
	for level in range(1, 4):
		var radius: float = [4., 4.5, 5.][level - 1] + powers.BODY_RADIUS
		for z in [0., -[14., 17., 20.][level - 1]]:
			for margin in [-.08, .08]:
				setup()
				dylan.levels[0] = level
				iggy.position = dylan.position + Vector3(radius + margin, 0., z)
				press_q([KEY_W])
				var damage: float = dylan.power(0, "Burst damage") if margin < 0. else 0.
				expect(is_equal_approx(iggy.hp, 100. - damage),
						"Q%d burst at z %.0f respects radius %.2f with margin %.2f" % [level, z, radius, margin])

func blink():
	setup()
	wall.position = BASE + Vector3(0., 1., 12.)
	wall.force_update_transform()
	dylan.levels[0] = 3
	press_q([KEY_S])
	expect(dylan.position.z > 11. and dylan.position.z < 11.6, "long backward blink sweeps the whole route")
	setup()
	wall.position = BASE + Vector3(0., 1., -3.)
	wall.force_update_transform()
	iggy.position = BASE + Vector3.FORWARD * 3.8
	press_q([KEY_W])
	expect(dylan.position.z < -2. and dylan.position.z > -2.6, "body sweep stops before wall")
	expect(iggy.hp == 100., "arrival respects cover")
	step(hz)
	dylan.position = BASE + Vector3(0., .01, -2.44)
	dylan.cds[0] = 0.
	var casts: int = dylan.stats.casts
	var start: Vector3 = dylan.position
	press_q([KEY_W])
	expect(dylan.position == start and dylan.cds[0] == 0. and dylan.stats.casts == casts, "blocked blink costs nothing")
	press_q([KEY_S])
	expect(dylan.position.is_equal_approx(start + Vector3.BACK * 14.), "Q immediately retreats from a blocked cast")
	setup()
	dylan.jump()
	step(ceili(.18*hz))
	var midair: Vector3 = dylan.position
	dylan.walk = Vector3.RIGHT
	dylan.cast(0)
	expect(midair.y > BASE.y + .5 and dylan.position.is_equal_approx(midair + Vector3.RIGHT*14.), "midair blink")
	setup()
	dylan.vibe.damage(0, 25.)
	dylan.cast(0)
	expect(dylan.cds[0] == 0., "Claude knockout disables Q")
	step(5*hz)
	dylan.cast(0)
	expect(dylan.cds[0] == 10., "reboot restores Q")

func ranges():
	var line := Vector3(1., 0., -1.).normalized()
	for level in range(1, 4):
		setup()
		dylan.levels[1] = level
		iggy.position = dylan.position + Vector3.FORWARD * 45.
		overdrive()
		var suit = dylan.vibe.suit
		iggy.position = dylan.position + line * 38.12
		expect(not suit.fire() and suit.volleys == 3 and suit.reload == 0., "no charge consumed beyond 38 m")
		iggy.position = dylan.position + line * 37.88
		expect(suit.target() == iggy and suit.fire(), "R with hack level %d locks just inside 38 m" % level)
		step(roundi(1.5 * hz))
		expect(iggy.hp == 82., "outer-range volley arrives before reload")

func prompt_attack():
	for distance in [7., 64.88]:
		setup()
		var v = dylan.vibe
		iggy.position = dylan.position + Vector3.FORWARD * 65.12
		expect(not v.attack(), "attack rejects targets beyond 65 m")
		iggy.position = dylan.position + Vector3.FORWARD * distance
		var start: Vector3 = v.pos[1]
		expect(v.attack(), "attack accepts a rival %.2f m away" % distance)
		var contacts: Array[int] = []
		for frame in range(1, 5 * hz + 1):
			var hp: float = iggy.hp
			step(1)
			if distance > 60. and frame == hz:
				expect(absf(start.distance_to(v.pos[1]) - 45.) < .05 and iggy.hp == 100.,
						"Codex travels 45 m in one second before reaching a distant rival")
			if iggy.hp == hp: continue
			expect(is_equal_approx(hp - iggy.hp, 7.) and iggy.hit_chain.left <= 0., "seven damage without stun")
			if contacts.is_empty():
				expect(v.pos[1].distance_to(iggy.position + Vector3.UP * 1.2) < .8,
						"first hit waits for physical contact")
			else:
				var gap: int = frame - contacts.back()
				expect(gap >= roundi(hz * .6) and gap <= roundi(hz * .6) + 1,
						"contacts remain 0.6 s apart after arrival at %.2f m" % distance)
			contacts.append(frame)
		expect(contacts.size() == 6 and is_equal_approx(iggy.hp, 58.) and v.available(1),
				"six hits deal 42 total and release Codex at %.2f m" % distance)
	setup()
	# Alternate sides without breaking line of sight so no contact is possible.
	iggy.position = dylan.position + Vector3.FORWARD * 60.
	expect(dylan.vibe.attack(), "start a prolonged chase")
	for i in 12:
		iggy.position = dylan.position + Vector3.FORWARD * (60. if i % 2 == 0 else -60.)
		step(hz / 2 - (1 if i == 11 else 0))
	expect(not dylan.vibe.available(1) and iggy.hp == 100., "an evasive rival can occupy Codex for six seconds")
	step(3)
	expect(dylan.vibe.available(1) and iggy.hp == 100., "chase times out without phantom damage")

func place_loot(box: Dictionary, distance: float):
	box.at = dylan.position + Vector3.FORWARD * distance
	box.node.position = box.at

func prompt_seek():
	setup()
	var v = dylan.vibe
	var box: Dictionary = game.place_pickup(BASE, "protein", 1)
	place_loot(box, 90.12)
	expect(not v.seek(0), "seek ignores loot beyond 90 m")
	place_loot(box, 89.88)
	var start: Vector3 = v.pos[0]
	expect(v.seek(0), "seek dispatches a courier just inside 90 m")
	step(hz)
	expect(absf(start.distance_to(v.pos[0]) - 36.) < .05 and game.available(dylan, box, false),
			"outbound courier covers 36 m/s while loot stays contestable")
	step(3 * hz)
	var cargo: Vector3 = box.node.position
	expect(box.get("moving", false) and not game.available(dylan, box, false), "cargo is unavailable during return")
	step(hz)
	expect(absf(cargo.distance_to(box.node.position) - 14.) < .15, "cargo cruises at 14 m/s on a long return")
	step(3 * hz)
	expect(box.get("moving", false) and not v.available(0), "distant loot survives the old timeout")
	step(2 * hz)
	expect(game.nearby(dylan) == box and game.available(dylan, box, false) and v.available(0),
			"same pickup arrives at Dylan's feet from nearly 90 m away")
	box.used = true
	setup()
	box = game.place_pickup(BASE, "protein", 1)
	place_loot(box, 24.)
	var origin: Vector3 = box.at
	expect(v.seek(0), "dispatch before the route is obstructed")
	step(hz)
	expect(box.get("moving", false), "route is clear on pickup")
	wall.position = BASE + Vector3(0., 1., -11.)
	wall.force_update_transform()
	step(2 * hz)
	expect(v.available(0) and box.at == origin and box.node.position == origin and game.available(dylan, box, false),
			"a blocked return releases the item at its original location")
	box.used = true

func aim_flight():
	for yaw: float in [0., 1.1, -2.4]:
		setup()
		overdrive()
		var s = dylan.vibe.suit
		game.yaw = yaw
		game.pitch = .86
		physical(KEY_W, true)
		game.drive(1. / hz)
		step(hz)
		game.camera_step(0.)
		var forward := Vector3.FORWARD.rotated(Vector3.RIGHT, game.pitch).rotated(Vector3.UP, yaw)
		expect(dylan.velocity.normalized().dot(forward) > .999, "W follows camera pitch and yaw")
		expect((-game.cam.global_basis.z).dot(forward) > .999, "chase camera and thrust align")
		physical(KEY_W, false)
		game.drive(1. / hz)
		step(hz)
		expect(dylan.velocity.is_zero_approx(), "release all controls to hover")
		dylan.walk = -dylan.facing
		step(roundi(.4 * hz))
		expect(dylan.velocity.normalized().dot(-forward) > .999, "S reverses flight")
		dylan.walk = dylan.facing.cross(Vector3.UP)
		step(roundi(.4 * hz))
		expect(is_zero_approx(dylan.velocity.y), "strafe keeps altitude")
		dylan.walk = dylan.facing
		s.pitch = -.78
		step(roundi(.3 * hz))
		expect(dylan.velocity.y < -6., "aim down and W to descend")
	game.pitch = 0.

func quick_hacks():
	setup()
	var h = dylan.vibe.hacks
	iggy.position = dylan.position + Vector3.FORWARD * 38.1
	dylan.cast(1)
	expect(not h.selecting and dylan.cds[1] == 0., "no visible target within 38 m costs nothing")
	iggy.position = dylan.position + Vector3.FORWARD * 37.9
	key(true)
	key(false)
	expect(h.selecting and h.target == iggy and h.left == 4. and dylan.stats.casts == 0, "F locks one rival without spending cooldown")
	expect(not h.select(0) and not h.select(4) and h.selecting, "unknown choices cannot commit")
	step(4 * hz - 1)
	expect(h.selecting, "four second choice window")
	step(1)
	expect(not h.busy() and h.target == null and dylan.cds[1] == 0., "timeout releases Codex for free")
	dylan.cast(1)
	iggy.position += Vector3.FORWARD
	expect(not h.select(3) and not h.selecting and dylan.cds[1] == 0., "range rechecked on commit")
	setup()
	dylan.cast(1)
	wall.position = BASE + Vector3(0., 2., -3.5)
	wall.force_update_transform()
	step(1)
	expect(not h.selecting and not h.select(1), "cover before committing drops the lock")
	setup()
	dylan.cast(1)
	dylan.take(iggy, 2., 0.)
	expect(not h.selecting and dylan.cds[1] == 0., "damage interrupts an uncommitted choice")
	dylan.cast(1)
	dylan.silence = .3
	step(1)
	expect(not h.selecting and dylan.cds[1] == 0., "silence interrupts the choice")
	setup()
	dylan.cast(1)
	dylan.vibe.damage(1, 25.)
	expect(not h.select(1) and not h.busy() and dylan.cds[1] == 0., "Codex knockout cancels a pending choice")
	setup()
	dylan.hp = 65.
	iggy.hp = 5.
	dylan.cast(1)
	expect(h.select(1) and dylan.hp == 70. and h.healed == 5., "Siphon heals only actual HP removed")
	setup()
	dylan.hp = 96.
	dylan.cast(1)
	expect(h.select(1) and dylan.hp == 100. and iggy.hp == 88. and h.healed == 4., "Siphon caps at maximum HP")
	setup()
	dylan.hp = 70.
	dylan.cast(1)
	iggy.evade(Vector3.RIGHT)
	expect(h.select(1) and dylan.hp == 70. and iggy.hp == 100. and h.healed == 0., "dodge denies Siphon healing")
	expect(dylan.cds[1] == 18. and dylan.stats.casts == 1 and not h.select(3), "one cooldown per valid choice")
	setup()
	dylan.hp = 70.
	dylan.cast(1)
	iggy.invul = 1.
	expect(h.select(1) and h.healed == 0. and iggy.hp == 100. and dylan.hp == 70., "invulnerability denies Siphon healing")
	setup()
	dylan.hp = 70.
	iggy.defend(true)
	step(roundi(.3 * hz))
	dylan.cast(1)
	expect(h.select(1) and is_equal_approx(h.healed, 100. - iggy.hp) and h.healed < 2., "Siphon heals only the damage that gets through guard")
	setup()
	dylan.cast(1)
	expect(h.select(2) and h.busy() and h.ticks == 0 and iggy.hp == 100., "Corrupt has no initial damage")
	dylan.levels[1] = 3
	wall.position = BASE + Vector3(0., 2., -3.5)
	wall.force_update_transform()
	iggy.position = BASE + Vector3.FORWARD * 55.
	for i in 6:
		step(hz - 1)
		expect(h.ticks == i and iggy.hp == 100. - 6. * i, "Corrupt waits a full second before pulse %d" % (i+1))
		step(1)
		expect(iggy.hp == 100. - 6. * (i+1) and iggy.stun <= 0. and iggy.hit_chain.hits == 0,
				"Corrupt pulse %d follows without stun or extra damage from upgrades" % (i+1))
	expect(h.ticks == 6 and not h.busy() and dylan.vibe.available(1), "six ticks show the final pulse and release Codex")
	step(hz)
	expect(h.effect == 0 and h.target == null and iggy.hp == 64., "last pulse fades with no seventh hit")
	setup()
	dylan.cast(1)
	h.select(2)
	iggy.die(null)
	step(1)
	expect(not h.busy() and h.target == null, "target death clears Corrupt")
	setup()
	dylan.cast(1)
	h.select(2)
	dylan.die(null)
	step(hz)
	expect(not h.busy() and iggy.hp == 100., "caster death cancels future pulses")
	setup()
	dylan.cast(1)
	expect(h.select(3) and h.effect == 3 and h.target == iggy and iggy.hp == 76., "Crash deals instant damage")
	expect(iggy.stun <= 0. and iggy.hit_chain.hits == 0, "Crash cannot start a hit chain")
	step(hz)
	step(17 * hz - 1)
	dylan.cast(1)
	expect(not h.selecting and dylan.cds[1] > 0., "cannot reopen before eighteen seconds")
	step(1)
	dylan.cast(1)
	expect(h.selecting and h.select(3), "reopen at eighteen seconds")
	step(hz)
	dylan.charge = 100.
	dylan.cast(2)
	expect(h.target == null and is_equal_approx(dylan.cds[1], 17.) and dylan.vibe.suit.active, "R independent of F cooldown")
	step(hz * 2)
	dylan.cast(2)
	expect(dylan.vibe.suit.volleys == 2 and is_equal_approx(dylan.cds[1], 15.), "R fires without changing hack cooldown")

func suit_flight():
	setup()
	overdrive()
	var suit = dylan.vibe.suit
	dylan.levels[1] = 3
	expect(is_equal_approx(suit.duration, 13.95) and suit.max_overhealth == 30., "upgrades do not extend the current flight")
	dylan.mantle.held = true
	dylan.walk = Vector3.RIGHT
	step(hz)
	expect(dylan.position.y > BASE.y + 7. and is_equal_approx(dylan.velocity.x, 10.), "climb and cruise")
	dylan.mantle.held = false
	dylan.want_run = true
	step(roundi(.5 * hz))
	var height: float = dylan.position.y
	expect(is_zero_approx(dylan.velocity.y) and is_equal_approx(dylan.velocity.x, 15.), "release hovers while sprinting")
	dylan.walk = Vector3.ZERO
	step(roundi(.5 * hz))
	expect(is_equal_approx(height, dylan.position.y), "hover holds altitude")
	dylan.suit_down = true
	step(2 * hz)
	dylan.suit_down = false
	expect(dylan.is_on_floor() and not suit.flying and suit.active, "land without consuming the suit")
	dylan.fined(18.)
	expect(dylan.hp == 100. and suit.overhealth == 12., "bonus health shields base health")
	dylan.fined(20.)
	expect(dylan.hp == 92. and suit.overhealth == 0., "only excess damage affects base health")
	dylan.strike()
	expect(is_equal_approx(dylan.attack_damage, dylan.MOVES.STRINGS[3][0][5] * 1.35), "35% stronger basic attack")
	step(roundi(suit.remaining() * hz) - 1)
	expect(suit.piloting() and suit.active, "flight still controlled on the last frame")
	step(1)
	expect(not suit.piloting() and suit.active, "twelve seconds then automatic shutdown")
	step(ceili(suit.RELEASE * hz))
	expect(not suit.active and dylan.vibe.available(1) and dylan.ult == 0. and dylan.cds[1] == 0., "no extra cooldown")
	dylan.cast(2)
	expect(not suit.active, "empty ultimate meter blocks reactivation")
	dylan.cast(1)
	expect(dylan.vibe.hacks.selecting and not suit.active, "Quick Hacks works after landing")

func missiles():
	setup()
	overdrive()
	var suit = dylan.vibe.suit
	physical(KEY_R, true)
	physical(KEY_R, false)
	expect(suit.missiles.size() == 3 and suit.volleys == 2, "R recasts a three-missile volley")
	iggy.walk = Vector3.RIGHT
	step(hz)
	iggy.walk = Vector3.ZERO
	expect(iggy.hp == 82. and iggy.stun <= 0. and iggy.hit_chain.hits == 0, "homing hits a moving rival without stun or combo")
	iggy.position = BASE + Vector3.FORWARD * 7. + Vector3.UP * .01
	iggy.velocity = Vector3.ZERO
	step(roundi(.6 * hz) - 1)
	expect(not suit.fire() and suit.volleys == 2, "reload rejects early recast")
	step(1)
	expect(suit.fire(), "reload takes 1.6 seconds")
	wall.position = BASE + Vector3(0., 2., -3.5)
	wall.force_update_transform()
	step(roundi(1.6 * hz))
	expect(iggy.hp == 82. and suit.missiles.is_empty(), "solid wall intercepts a fired volley")
	expect(not suit.fire() and suit.volleys == 1, "cannot acquire through a wall")
	wall.position = BASE + Vector3.UP * 40.
	wall.force_update_transform()
	expect(suit.fire(), "final volley")
	step(roundi(.18 * hz))
	iggy.evade(Vector3.RIGHT)
	step(2 * hz)
	expect(iggy.hp == 82. and iggy.stats.dodges > 0, "dodge avoids incoming missiles")
	expect(not suit.fire() and suit.volleys == 0, "no fourth volley")

	# A late volley can still hit after the suit disassembles.
	setup()
	overdrive()
	iggy.position = BASE + Vector3.FORWARD * 30.
	suit.age = suit.duration - suit.RELEASE - .1
	step(1)
	expect(suit.fire(), "last moment recast")
	step(hz)
	expect(not suit.active and iggy.hp == 82., "launched missiles survive a normal shutdown")
	setup()
	overdrive()
	var before:float=iggy.stats.damage
	dylan.take(iggy, 6., 2., false, null, iggy.CHAIN.MELEE)
	expect(is_equal_approx(dylan.hp, 100.) and suit.overhealth < 30., "suit takes a melee hit first")
	expect(iggy.stats.damage > before and dylan.hit_chain.hits == 1, "absorbed hits earn credit and start a normal chain")

func cancellation():
	setup()
	dylan.vibe.damage(1, 25.)
	dylan.charge = 100.
	dylan.cast(2)
	expect(not dylan.vibe.suit.active and dylan.charge == 100., "offline Codex rejects flight without wasting charge")
	dylan.cast(1)
	expect(not powers.busy() and dylan.cds[1] == 0., "Codex must be online to assemble")
	setup()
	overdrive()
	var suit = dylan.vibe.suit
	dylan.vibe.damage(1, 25.)
	expect(suit.active and dylan.vibe.hp[1] == 0., "losing Codex mid-flight disables hacks without losing flight")
	dylan.cast(2)
	iggy.die(null)
	step(1)
	expect(suit.missiles.is_empty() and suit.active, "target loss clears only the volley")
	setup()
	overdrive()
	dylan.cast(2)
	dylan.die(null)
	expect(not powers.busy() and suit.overhealth == 0. and suit.missiles.is_empty() and iggy.hp == 100., "death clears armor and live missiles")
	setup()
	expect(not suit.flying and not suit.active and dylan.cds[1] == 0., "clean retry")

func run():
	seed(433)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey = true
	block(Vector3(60.,1.,200.), BASE - Vector3.UP*.5)
	wall = block(Vector3(7.,4.,.3), BASE + Vector3.UP*40.)
	await physics_frame
	game.kind = 3
	game.start()
	game.stage_survey()
	dylan = game.player
	powers = dylan.vibe.p
	for actor in game.fighters:
		if actor.kind == 1: iggy = actor
		elif actor != dylan: actor.spawn_delay = 200.
	for rate in [30,60,120]:
		hz = rate
		# CharacterBody3D.move_and_slide uses the engine step even when
		# advance(dt) is called directly by this harness.
		Engine.physics_ticks_per_second = hz
		await physics_frame
		directions()
		arena_edge()
		buffered_blink()
		burst()
		blink()
		ranges()
		prompt_attack()
		prompt_seek()
		aim_flight()
		quick_hacks()
		suit_flight()
		missiles()
		cancellation()
	print("VIBE POWERS CHECKS ", checks, " failed ", failures)
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
