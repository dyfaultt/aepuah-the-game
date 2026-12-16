extends SceneTree
## Live fighter movement and input on an isolated deck above campus.
const BASE := Vector3(0., 110., 0.)
var game
var pilot
var rival
var suit
var lift
var wall: StaticBody3D
var hz := 60
var failures := []
var checks := 0

func _initialize(): call_deferred("run")

func expect(ok: bool, what: String):
	checks += 1
	if not ok:
		failures.append("%d Hz %s" % [hz, what])
		push_error(failures.back())

func block(size: Vector3, at: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	game.add_child(body)
	body.position = at
	body.force_update_transform()
	return body

func step(frames: int):
	var dt := 1. / hz
	for i in frames:
		game.elapsed += dt
		pilot.advance(dt)
		rival.advance(dt)

func grab(pad := false):
	var e
	if pad:
		e = InputEventJoypadButton.new()
		e.button_index = JOY_BUTTON_X
	else:
		e = InputEventKey.new()
		e.physical_keycode = KEY_E
	game.survey = false
	for down in [true, false]:
		e.pressed = down
		game._input(e)
	game.survey = true

func start_flight():
	wall.position = BASE + Vector3.RIGHT * 40.
	wall.force_update_transform()
	for actor in [pilot, rival]:
		actor._reset_state()
		actor.next_think = INF
		actor.position = BASE + Vector3.UP * .015
		actor.rotation = Vector3.ZERO
	rival.position += Vector3.FORWARD * 2.
	rival.facing = Vector3.BACK
	step(4)
	pilot.charge = 100.
	pilot.cast(2)
	expect(suit.active and not lift.toggle(), "No grab during assembly")
	step(roundi(hz * suit.ACTIVATE))
	expect(suit.piloting() and lift.candidate() == rival, "Open target at ignition")

func carry_and_drop():
	start_flight()
	rival.strike()
	expect(rival.hitting > 0., "Passenger starts an attack")
	grab()
	expect(lift.target == rival and rival.carried_by == pilot, "E grabs exactly once")
	expect(rival.active() and not rival.ready_to_act() and rival.hitting == 0., "Grab cancels the attack without hiding the fighter")
	rival.strike()
	rival.jump()
	rival.cast(0)
	rival.request_dash(Vector3.RIGHT)
	pilot.walk = Vector3.FORWARD
	pilot.want_run = true
	suit.pitch = .62
	step(hz)
	expect(rival.dodge == 0. and rival.hitting <= 0. and rival.stats.casts == 0, "No moves while carried")
	expect(rival.position.y > BASE.y + 6. and rival.position.z < -8., "Flight lifts and transports the rival")
	pilot.walk = Vector3.ZERO
	step(roundi(.25 * hz))
	expect(rival.position.distance_to(pilot.position + pilot.basis * lift.SOCKET) < .04, "Rival settles under the gauntlet")
	expect(rival.pose_action == "launched" and not rival.is_on_floor(), "Suspended pose and airborne physics agree")
	var at: Vector3 = rival.position
	grab(true)
	expect(lift.target == null and rival.carried_by == null and rival.ready_to_act(), "Controller X drops and restores controls")
	expect(rival.hit_chain.escape > 0. and not lift.toggle(), "No instant regrab")
	step(roundi(.2 * hz))
	expect(rival.position.y < at.y - .5 and rival.flat(rival.position - at).length() < .01, "Drop falls vertically from chosen location")
	step(hz)
	expect(rival.is_on_floor() and rival.hp == 100., "Passenger lands safely")

func rules():
	start_flight()
	rival.defend(true)
	expect(not lift.toggle(), "Frontal guard rejects a grab")
	rival.defend(false)
	rival.invul = .1
	expect(not lift.toggle(), "Invulnerability rejects a grab")
	rival.invul = 0.
	rival.dodge = .1
	expect(not lift.toggle(), "Dodge rejects a grab")
	rival.dodge = 0.
	rival.summon_type = "cop"
	expect(not lift.toggle(), "Summons are excluded")
	rival.summon_type = ""
	rival.position.z = -5.
	expect(not lift.toggle(), "Range is bounded")
	rival.position.z = -2.
	wall.position = BASE + Vector3(0., 2., -1.)
	wall.force_update_transform()
	expect(not lift.toggle(), "A wall blocks acquisition")
	wall.position = BASE + Vector3(0., 2., -4.)
	wall.force_update_transform()
	expect(lift.toggle(), "Grab starts in front of cover")
	step(roundi(.3 * hz))
	pilot.position.z = -6.
	step(1)
	expect(not lift.target and not rival.carried_by and rival.position.z > -4., "No dragging through walls on a blink")

func clearance():
	start_flight()
	# A rail below chest level lets the sight ray through but obstructs feet.
	wall.position = BASE + Vector3(0., -.7, -1.)
	wall.force_update_transform()
	expect(lift.toggle(), "Clear chest ray above rail")
	step(roundi(.45 * hz))
	expect(not lift.target and rival.position.z < -1., "Blocked capsule releases on the near side")
	start_flight()
	pilot.position = Vector3(-game.LIMIT + .1, BASE.y + 6., 0.)
	rival.position = pilot.position + Vector3.FORWARD * 2.
	expect(lift.toggle(), "Grip available at arena edge")
	step(roundi(.4 * hz))
	expect(lift.target == rival and rival.position.x >= -game.LIMIT, "Carrying respects world limits")

func guest():
	start_flight()
	game.lan_match = preload("res://lan_match.gd").new()
	# A guest has the last host-approved target, never a local prediction.
	expect(not lift.candidate(), "Guest does not acquire locally")
	lift.remote_candidate = rival
	expect(lift.candidate() == rival and not lift.toggle(), "Guest reads the lock without deciding the grab")
	var old: Vector3 = rival.position
	lift.sync_passenger(rival)
	lift.update(1. / hz)
	expect(rival.carried_by == pilot and rival.position == old, "Guest link does not simulate movement")
	lift.reset()
	expect(not lift.remote_candidate and not lift.target and not rival.carried_by, "Guest reset clears all links")
	game.lan_match = null

func cleanup():
	start_flight()
	grab()
	step(roundi(.25 * hz))
	grab()
	step(hz)
	expect(not lift.toggle(), "Regrab protection lasts longer than the chain window")
	step(roundi(.6 * hz))
	expect(lift.toggle(), "Regrab possible after protection ends")
	pilot.stun = .3
	step(1)
	expect(not lift.target and not rival.carried_by, "Pilot interruption drops the passenger")
	start_flight()
	grab()
	rival.die(null)
	expect(not lift.target and not rival.carried_by, "Passenger elimination releases the pilot")
	start_flight()
	grab()
	pilot.die(null)
	expect(not rival.carried_by and not lift.target and rival.ready_to_act(), "Pilot elimination releases the passenger")
	start_flight()
	grab()
	pilot._reset_state()
	expect(not rival.carried_by and not lift.target, "Retry clears both references")
	start_flight()
	grab()
	suit.age = suit.duration - suit.RELEASE - .5 / hz
	step(1)
	expect(not lift.target and not rival.carried_by and not lift.toggle(), "Shutdown forces a drop")

func run():
	seed(771)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey = true
	block(Vector3(60., 1., 80.), BASE - Vector3.UP * .5)
	wall = block(Vector3(6., 4., .3), BASE + Vector3.RIGHT * 40.)
	await physics_frame
	game.kind = 3
	game.start()
	game.stage_survey()
	pilot = game.player
	suit = pilot.vibe.suit
	lift = suit.lift
	for actor in game.fighters:
		if actor.kind == 0: rival = actor
		elif actor != pilot: actor.spawn_delay = 200.
	for rate in [30, 60, 120]:
		hz = rate
		Engine.physics_ticks_per_second = hz
		await physics_frame
		carry_and_drop()
		rules()
		clearance()
		guest()
		cleanup()
	print("AIRLIFT CHECKS ", checks, " failed ", failures)
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
