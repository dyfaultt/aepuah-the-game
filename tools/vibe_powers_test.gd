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

func blink():
	setup()
	wall.position = BASE + Vector3(0., 1., -3.)
	wall.force_update_transform()
	iggy.position = BASE + Vector3.FORWARD * 3.8
	dylan.walk = Vector3.FORWARD
	dylan.cast(0)
	expect(dylan.position.z < -2. and dylan.position.z > -2.6, "body sweep stops before wall")
	expect(iggy.hp == 100., "arrival respects cover")
	step(hz)
	dylan.position = BASE + Vector3(0., .01, -2.44)
	dylan.cds[0] = 0.
	var casts: int = dylan.stats.casts
	dylan.cast(0)
	expect(dylan.cds[0] == 0. and dylan.stats.casts == casts, "blocked blink costs nothing")
	setup()
	dylan.jump()
	step(ceili(.18*hz))
	var midair: Vector3 = dylan.position
	dylan.walk = Vector3.RIGHT
	dylan.cast(0)
	expect(midair.y > BASE.y + .5 and dylan.position.is_equal_approx(midair + Vector3.RIGHT*6.), "midair blink")
	setup()
	dylan.vibe.damage(0, 25.)
	dylan.cast(0)
	expect(dylan.cds[0] == 0., "Claude knockout disables Q")
	step(5*hz)
	dylan.cast(0)
	expect(dylan.cds[0] == 10., "reboot restores Q")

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
		blink()
		remote()
		cancellation()
	print("VIBE POWERS CHECKS ", checks, " failed ", failures)
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
