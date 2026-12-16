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

func challenge(pad := false):
	key(true, pad)
	key(false, pad)
	step(roundi(.5 * hz))
	expect(powers.target == iggy and dylan.service != null and dylan.service == iggy.service, "F locks both fighters")
	expect(not dylan.vibe.available(1) and dylan.cds[1] == 0., "Codex committed before cooldown")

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
		var reach: float = [26., 31., 36.][level - 1]
		iggy.position = dylan.position + line * (reach + .12)
		dylan.cast(1)
		expect(not powers.busy() and dylan.stats.casts == 0, "F%d rejects outside %.0f m" % [level, reach])
		iggy.position = dylan.position + line * (reach - .12)
		challenge()
	setup()
	dylan.charge = 100.
	iggy.position = dylan.position + line * 24.12
	dylan.cast(2)
	step(hz)
	expect(dylan.ult > 0. and iggy.hp == 100., "Night Shift ignores opponents beyond 24 m")
	iggy.position = dylan.position + line * 23.88
	step(hz)
	expect(iggy.hp < 100., "Night Shift reacquires a rival entering 24 m")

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

func night_seek():
	setup()
	var box: Dictionary = game.place_pickup(BASE, "protein", 1)
	place_loot(box, 34.12)
	dylan.charge = 100.
	dylan.cast(2)
	step(hz)
	expect(dylan.ult > 0. and powers.sub_pos[1].distance_to(dylan.position) < 3.,
			"Night Shift's courier ignores loot beyond 34 m")
	place_loot(box, 33.88)
	var origin: Vector3 = box.at
	step(2 * hz)
	expect(box.get("moving", false) and box.node.position != origin, "Night Shift fetches just inside 34 m")
	var other: Dictionary = game.place_pickup(BASE, "protein", 1)
	place_loot(other, 6.)
	expect(not dylan.vibe.seek(0), "one courier per fighter even when a second pickup is available")
	dylan.vibe.damage(3, 12.)
	step(1)
	expect(box.at == origin and box.node.position == origin and game.available(dylan, box, false),
			"fetch subagent knockout restores the original pickup")
	box.used = true
	other.used = true

func service_duel():
	for loser in 2:
		setup()
		dylan.hp = 77.
		iggy.hp = 57.
		challenge(loser == 1)
		if not dylan.service: continue
		var match_state = dylan.service
		var duel = match_state.duel
		expect(duel.human_side == 0 and duel.winner == -1, "player controls Dylan's side")
		if loser == 1: expect(duel.kind == duel.RALLY, "controller selects Pulse Rally")
		var age: float = duel.age
		step(hz)
		expect(is_equal_approx(duel.age - age, 1.), "two actors advance only one duel clock")
		dylan.take(iggy, 100., 30.)
		iggy.take(dylan, 100., 30.)
		expect(dylan.hp == 77. and iggy.hp == 57., "no ordinary damage during isolation")
		duel.forfeit(loser)
		step(ceili(duel.RESULT_TIME * hz)-1)
		expect(dylan.service == match_state and dylan.cds[1] == 0., "result plays before settlement")
		step(1)
		expect(duel.done and not dylan.service and not iggy.service, "duel releases both fighters")
		var punished = dylan if loser == 0 else iggy
		var other = iggy if loser == 0 else dylan
		expect(punished.hp == (38.5 if loser == 0 else 28.5) and punished.hacked > 4.9, "only half current HP is lost")
		expect(other.hp == (57. if loser == 0 else 77.) and other.hacked == 0., "winner remains intact")
		expect(punished.hit_chain.hits == 0 and punished.stun <= 0., "duel cannot start a combo")
		expect(dylan.cds[1] == 45. and not powers.busy(), "settlement starts the 45 s cooldown")
		step(5 * hz + 1)
		expect(punished.hacked == 0. and punished.hp == (38.5 if loser == 0 else 28.5), "hacked indicator expires without damage")

func cancellation():
	setup()
	dylan.cast(1)
	iggy.evade(Vector3.RIGHT)
	step(ceili(.2 * hz))
	expect(not powers.busy() and not iggy.service and dylan.cds[1] == 45., "dodge beats flight and starts cooldown")
	setup()
	dylan.cast(1)
	dylan.vibe.damage(1, 25.)
	step(hz)
	expect(iggy.hp == 100. and not dylan.service and dylan.cds[1] > 43., "Codex knockout interrupts outbound challenge")
	setup()
	challenge()
	game.set_mode("pause")
	game.set_mode("game")
	expect(powers.target == iggy and dylan.service != null, "pause keeps the duel")
	if dylan.service: dylan.service.cancel()
	expect(not powers.busy() and not iggy.service and iggy.hp == 100. and dylan.hp == 100., "cancellation resolves no penalty")
	setup()
	challenge()
	iggy.die(null)
	step(1)
	expect(not powers.busy() and not dylan.service and dylan.cds[1] > 0., "target death returns Codex")
	setup()
	challenge()
	dylan.die(null)
	expect(not powers.busy() and not iggy.service and iggy.hp == 100., "caster death clears F")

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
		directions()
		arena_edge()
		buffered_blink()
		burst()
		blink()
		ranges()
		prompt_attack()
		prompt_seek()
		night_seek()
		service_duel()
		cancellation()
	print("VIBE POWERS CHECKS ", checks, " failed ", failures)
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
