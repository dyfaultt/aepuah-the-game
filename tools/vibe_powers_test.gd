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

func attach(pad := false):
	key(true, pad)
	key(false, pad)
	step(roundi(.5 * hz))
	expect(powers.target == iggy and powers.remaining > 4., "F locks without a reticle")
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
	# The diagonal keeps the rival and pickup on the deck at maximum range.
	var line := Vector3(1., 0., -1.).normalized()
	for level in range(1, 4):
		setup()
		dylan.levels[1] = level
		var reach: float = [26., 31., 36.][level - 1]
		iggy.position = dylan.position + line * (reach + .12)
		dylan.cast(1)
		expect(not powers.busy() and dylan.stats.casts == 0, "F%d rejects outside %.0f m" % [level, reach])
		iggy.position = dylan.position + line * (reach - .12)
		attach()
	setup()
	iggy.position = dylan.position + line * 26.12
	expect(not dylan.vibe.attack(), "attack rejects targets beyond 26 m")
	iggy.position = dylan.position + line * 25.88
	expect(dylan.vibe.attack(), "attack accepts targets just inside 26 m")
	step(hz * 3)
	expect(is_equal_approx(iggy.hp, 82.), "Codex reaches a distant opponent and completes all three hits")
	setup()
	var box: Dictionary = game.place_pickup(BASE, "protein", 1)
	box.at = dylan.position + line * 34.12
	box.node.position = box.at
	expect(not dylan.vibe.seek(0), "seek ignores loot beyond 34 m")
	box.at = dylan.position + line * 33.88
	box.node.position = box.at
	expect(dylan.vibe.seek(0), "seek accepts loot just inside 34 m")
	step(hz * 5)
	expect(game.nearby(dylan) == box and dylan.vibe.available(0), "distant pickup returns before timeout")
	box.used = true
	setup()
	dylan.charge = 100.
	iggy.position = dylan.position + line * 24.12
	dylan.cast(2)
	step(hz)
	expect(dylan.ult > 0. and iggy.hp == 100., "Night Shift ignores opponents beyond 24 m")
	iggy.position = dylan.position + line * 23.88
	step(hz)
	expect(iggy.hp < 100., "Night Shift reacquires a rival entering 24 m")

func remote():
	setup()
	iggy.facing = Vector3.BACK
	iggy.position += Vector3.BACK * 3.
	attach()
	iggy.charge = 100.
	iggy.cast(2)
	expect(iggy.heel_cast != null, "opponent winds up")
	key(true)
	key(false)
	expect(iggy.silence == 1.5 and not iggy.heel_cast and iggy.ult == 0., "tap interrupts ultimate windup")
	expect(dylan.cds[1] == 12. and not powers.busy(), "tap starts cooldown")
	iggy.cast(0)
	expect(iggy.cds[0] == 0., "silence gates powers")
	step(ceili(1.5 * hz) + 1)
	iggy.cast(0)
	expect(iggy.cds[0] > 0. and iggy.hp == 100., "silence expires and drops future ticks")
	setup()
	attach(true)
	key(true, true)
	step(ceili(.20 * hz))
	expect(powers.target == iggy and dylan.vibe.holding, "short hold has not committed")
	step(ceili(.2 * hz))
	key(false, true)
	var offset: Vector3 = dylan.position - iggy.position
	expect(iggy.facing.dot(offset) < -1. and offset.length() < 1.5, "hold lands behind host")
	expect(dylan.facing.dot(offset) < -1. and dylan.cds[0] == 0., "swap faces host and keeps Q")
	expect(iggy.silence == 0. and not powers.busy(), "release after swap does not silence")
	setup()
	attach()
	step(hz*5)
	expect(iggy.hp == 80. and not powers.busy(), "five unextended infection ticks")
	expect(iggy.hit_chain.hits == 0, "infection never starts a combo")

func cancellation():
	setup()
	dylan.cast(1)
	iggy.evade(Vector3.RIGHT)
	step(ceili(.45 * hz))
	expect(not powers.busy() and dylan.cds[1] > 0., "dodge beats committed flight")
	setup()
	attach()
	key(true)
	game.set_mode("pause")
	key(false)
	game.set_mode("game")
	step(ceili(.45 * hz))
	expect(not dylan.vibe.holding and powers.target == iggy and iggy.silence == 0., "pause cancels held input only")
	dylan.vibe.damage(1, 25.)
	step(hz)
	expect(iggy.hp == 100. and powers.target == null and dylan.cds[1] > 0., "knockout cancels infection")
	setup()
	attach()
	iggy.die(null)
	step(1)
	expect(not powers.busy() and dylan.cds[1] > 0., "target death returns Codex")
	setup()
	attach()
	dylan.die(null)
	expect(not powers.busy() and not dylan.vibe.holding, "caster death clears F")

func run():
	seed(433)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey = true
	block(Vector3(60.,1.,60.), BASE - Vector3.UP*.5)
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
		remote()
		cancellation()
	print("VIBE POWERS CHECKS ", checks, " failed ", failures)
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
