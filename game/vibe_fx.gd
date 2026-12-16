extends RefCounted
## All visuals use the fighter clock. The world-space drawer follows the
## actor's visibility, while agent poses follow their real hit positions.
const SYMBOL = preload("res://assistant_model.gd")
const PROPS = preload("res://hand_props.gd")
const GLITCH = preload("res://vibe_glitch.gdshader")
const CIRCUITS = preload("res://vibe_circuits.gd")
const ROLE := [0, 1, 0, 0, 1, 1]
const LABELS := ["Claude", "Codex", "Intercept", "Fetch", "Infect", "Pursue"]
const BLUE := SYMBOL.CODEX
const AMBER := SYMBOL.CLAUDE

var a
var fx
var world := Node3D.new()
var agents: Array[MeshInstance3D] = []
var trail := PackedFloat32Array()
var last_hp := PackedFloat32Array()
var pulse := PackedFloat32Array()
var turret: MeshInstance3D
var bubble: MeshInstance3D
var key: MeshInstance3D
var key_age := 1.
var key_at := Vector3.ZERO
var marks: Array[MeshInstance3D] = []
var echoes: Array[MeshInstance3D] = []
var parts: Array[MeshInstance3D] = []
var originals: Array[Material] = []
var source := ShaderMaterial.new()
var destination := ShaderMaterial.new()
var blink_age := 1.
var clock := 0.
var view := Basis.IDENTITY
var circuits: CIRCUITS
var glow := OmniLight3D.new()

func _init(actor):
	a = actor
	fx = a.fx.action_fx
	world.name = "VibeFX"
	a.add_child(world)
	world.top_level = true
	world.global_transform = Transform3D.IDENTITY
	circuits = CIRCUITS.new(self)
	glow.name = "ScreenLight"
	glow.omni_range = 2.6
	glow.light_specular = .42
	glow.shadow_enabled = false
	world.add_child(glow)
	glow.hide()
	for i in ROLE.size():
		agents.append(_mesh(SYMBOL.make(SYMBOL.COLORS[ROLE[i]]), LABELS[i]))
		trail.append(1.)
		last_hp.append(1.)
		pulse.append(0.)
	turret = _mesh(PROPS.terminal_mount(), "Turret")
	key = _mesh(PROPS.enter_key(), "Deploy")
	var sphere := SphereMesh.new()
	sphere.radius = 1.
	sphere.height = 2.
	sphere.radial_segments = 24
	sphere.rings = 14
	bubble = _mesh(sphere, "Shield")
	bubble.material_override = ShaderMaterial.new()
	bubble.material_override.shader = preload("res://action_guard.gdshader")
	for i in 2:
		var mark := _mesh(SYMBOL.make(AMBER), "Blink%d" % i)
		mark.material_override = SYMBOL.paint()
		mark.material_override.render_priority = 2
		marks.append(mark)
	source.shader = GLITCH
	destination.shader = GLITCH
	destination.set_shader_parameter("arrival", true)

func _mesh(shape: Mesh, title: String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = title
	n.mesh = shape
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = .67
	n.visibility_range_end = 72.
	n.hide()
	world.add_child(n)
	return n

func reset():
	_restore()
	circuits.reset()
	for n in world.get_children(): n.hide()
	pulse.fill(0.)
	trail.fill(1.)
	last_hp.fill(1.)
	a.model.vibe_live = true
	a.model.vibe_typing = false
	a.model.vibe_chair = false
	a.model.rotation = Vector3.ZERO
	a.model.position.y = 0.
	blink_age = 1.
	key_age = 1.
	clock = 0.

func _agent(i: int, at: Vector3, hp: float, dt: float, attached := false):
	var n := agents[i]
	if hp <= 0.:
		n.hide()
		return
	var tint: Color = SYMBOL.COLORS[ROLE[i]]
	# A manual Seek can cross the normal 72 m symbol cutoff.
	var limit := CIRCUITS.SEEK_VIEW if i==a.vibe._courier and a.human else 72.
	if n.visibility_range_end != limit: n.visibility_range_end = limit
	var distance: float = fx.eye.distance_to(at)
	var drift := at - n.position
	var moved := drift.length()
	var fast := n.visible and moved > dt * 9. and moved < 3.5
	if n.visible and distance < 32. and fast:
		fx.streak(n.position, at, tint, .138 if i < 2 else .083, .19)
		fx.streak(n.position + view.y * .072, at + view.y * .072, Color.WHITE, .026, .105)
		if i < 2 and moved > .28:
			fx._p(n.position, -drift * 1.3, tint, .24, .109, fx.PIXEL)
	if not n.visible:
		pulse[i] = 0.
		trail[i] = hp
	elif hp < last_hp[i]:
		pulse[i] = 1.
	last_hp[i] = hp
	pulse[i] = maxf(0., pulse[i] - dt * 4.)
	trail[i] = move_toward(trail[i], hp, dt * 3.) if pulse[i] < .73 else trail[i]
	var t := clock + i * 1.63
	var size := .545 if i < 2 else .39
	# A helper on the near side of the orbit can approach the shoulder
	# camera. Keep it legible without blocking a rival in front of Dylan.
	if a.human: size *= lerpf(.45, 1., smoothstep(.75, 2.68, distance))
	if attached: size = .74
	if i >= 2: size *= maxf(.01, smoothstep(0., .26, a.ult_age))
	var turn := sin(t * 2.7) * .09 + clampf(drift.dot(view.x), -.4, .4)
	if attached:
		turn += .08 * sin(t * 50.)
		if distance < 36. and int(clock * 24.) != int((clock - dt) * 24.):
			var scan := at + view.y * (.4 * sin(t * 9.))
			fx.streak(scan - view.x * .38, scan + view.x * .28, BLUE, .041, .097)
	n.transform = Transform3D(view.scaled(Vector3.ONE * size), at)
	n.set_instance_shader_parameter(&"motion", Vector3(t, turn, 1. if fast else 0.))
	var scale := clampf(distance * .13, 1., 1.7)
	n.set_instance_shader_parameter(&"meter", Vector4(hp, trail[i], pulse[i], scale))
	n.show()

func update(v, dt: float):
	clock += dt
	view = a.arena.cam.global_basis.orthonormalized()
	a.model.vibe_typing = v.typing or a.service != null
	a.model.vibe_chair = a.ult > 0. and a.ult_age >= .42
	_throne(dt)
	circuits.update(v, view, dt, clock, fx.eye)
	_light(v)
	for i in 2:
		_agent(i, v.pos[i], v.hp[i] / v.LIFE, dt, i == 1 and v.p.target != null)
	for i in 4:
		_agent(i + 2, v.p.sub_pos[i], v.p.sub_hp[i] / v.p.SUB_HEALTH, dt)
	turret.visible = a.ult > 0. and agents[1].visible
	if turret.visible:
		turret.transform = agents[1].transform
		turret.scale *= maxf(.01, smoothstep(.04, .39, a.ult_age))
	bubble.visible = v.shield > 0.
	if bubble.visible:
		bubble.position = a.position + Vector3.UP * (.904 + .62 * a.model.position.y)
		bubble.scale = Vector3.ONE * (1.095 + .17 * a.model.position.y + .021 * sin(clock * 5.))
		bubble.material_override.set_shader_parameter("clock", clock)
		var alpha := .8 + .2 * sin(clock * (26. if v.shield < 1. else 4.))
		bubble.material_override.set_shader_parameter("opacity", alpha * (.45 if a.model.vibe_chair else 1.))
	if blink_age < .54: _glitch(dt)
	if key_age < .53: _drop_key(dt)

# Only the visual rig lifts. Gravity, hurtbox, floor checks, travel and
# collision all stay on the normal CharacterBody3D, including during Q.
func _throne(dt: float):
	var m = a.model
	if not m.vibe_chair:
		m.rotation = Vector3.ZERO
		m.position.y = 0.
		return
	var t: float = a.ult_age
	var rise := smoothstep(.43, 1.09, t) * smoothstep(.0, .48, a.ult)
	var swell := sin(PI * smoothstep(.49, 1.19, t))
	m.position.y = (.558 + .044 * sin(3.84*t) + .103 * swell) * rise
	# Turn and hold for the reveal. Bank with lateral acceleration as the
	# throne settles back into the chase view.
	var turn := smoothstep(.42, 1.13, t) * 2.83 + smoothstep(2.14, 3.07, t) * (TAU - 2.83)
	var local: Vector3 = a.basis.inverse() * a.velocity
	var ease := 1. - exp(-dt * 9.)
	m.rotation.y = -turn + .059 * sin(2.55 * t) * rise
	m.rotation.z = lerpf(m.rotation.z, -.011 * clampf(local.x, -7., 7.) * rise, ease)
	m.rotation.x = lerpf(m.rotation.x, (.011 * clampf(local.z, -7., 7.) + .018 * sin(t * 3.84)) * rise, ease)

# The laptop and chair throw light on the actual moving rig. No change
# to the shared sky, and no additional shadow passes for distant rivals.
func _light(v):
	var chair := smoothstep(.06, .68, a.ult_age) * smoothstep(.0, .45, a.ult)
	var pulse_light := 1. - smoothstep(.0, .56, blink_age)
	var strength: float = maxf(chair, maxf(v.framing, pulse_light))
	glow.visible = strength > .01 and fx.eye.distance_squared_to(a.position) < 24.*24.
	if not glow.visible: return
	glow.light_color = Color("86defe").lerp(Color("ffb477"), chair * .72)
	if pulse_light > .2: glow.light_color = AMBER if v.cue == "blink" else BLUE
	var point: Vector3 = a.position + Vector3.UP * (1.64 + a.model.position.y * .72) + view.z * 1.12 - view.x * .38
	var laptop: Vector3 = a.position + Vector3.UP * 1.36 - a.basis.z * .68
	glow.position = point.lerp(laptop, v.framing)
	glow.light_energy = strength * (1.65 + .32*sin(clock*5.) + 1.8*pulse_light)

func _drop_key(dt: float):
	key_age += dt
	key.visible = key_age < .53 and (key_age >= .29 or a.hitting > 0.)
	if not key.visible:
		key_age = 1.
		return
	var fall := clampf(key_age / .29, 0., 1.)
	var bounce := sin(PI * smoothstep(.29, .435, key_age))
	var size := maxf(.01, smoothstep(0., .09, key_age) * (1. - smoothstep(.40, .53, key_age)))
	key.position = key_at + Vector3.UP * (3.46 * (1. - fall * fall) + .15 * bounce)
	key.rotation.x = .59 * (1. - fall)
	key.scale = Vector3(1., 1. + .47 * (1. - fall) - .56 * bounce, 1.) * size
	if key_age >= .29 and key_age - dt < .29:
		_bits(key_at + Vector3.UP * .22, BLUE, 14)

func event(label: String, from: Vector3, to: Vector3):
	match label:
		"type": a.model.vibe_key()
		"enter": _bits(from + Vector3.UP * 1.27 + a.facing * .36, BLUE, 6)
		"blink", "swap": _blink(from, to, label == "swap")
		"deploy":
			key_age = 0.
			key_at = to
			key.rotation.y = atan2(from.x - to.x, from.z - to.z)
		"attach", "zap", "attack":
			var tint := BLUE
			if label == "zap" and from.is_equal_approx(a.vibe.p.sub_pos[0]): tint = AMBER
			fx.streak(from, to, tint, .123, .19)
			fx.streak(from, to, Color.WHITE, .037, .12)
			if label != "attack": _bits(to, tint, 6)
		"delivered":
			var role := 1 if a.vibe._courier == 1 else 0
			var tint: Color = SYMBOL.COLORS[role]
			circuits.delivered(to, role)
			if from.distance_squared_to(to) < 16.: fx.streak(from, to, tint, .21, .14)
			_bits(to + Vector3.UP * .23, tint, 12)
		"quit":
			circuits.force_quit(to)
			for i in 7:
				var center := to + view.y * (i - 3.) * .153
				fx.streak(center - view.x * .57, center + view.x * .57, BLUE, .073, .32 - .023 * i)
			_bits(to, BLUE, 13)
		"ult":
			for i in 2: _bits(from + Vector3.UP + a.basis.x * (i - .5), SYMBOL.COLORS[i], 14)
		"shield": _bits(to + Vector3.UP * .22, AMBER, 11)
		"ko":
			if not a.vibe._carrying: circuits.release_cargo()
			_bits(to, Color("ff415f"), 13)
		"reboot": _bits(to, Color("88ffcb"), 10)

func _bits(at: Vector3, tint: Color, count: int):
	if fx.eye.distance_squared_to(at) > 36. * 36.: return
	for j in count:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, j * TAU / count)
		dir.y = .43 + .89 * sin(j * 1.7)
		fx._p(at, dir * (2.61 + sin(j)), tint if j % 3 else Color.WHITE, .31, .198, fx.PIXEL)

# Freeze the articulated start pose before the next frame. Only the
# destination skin is temporarily replaced. Hit flash and ink stay intact.
func _blink(from: Vector3, to: Vector3, swap: bool):
	_restore()
	circuits.blink(from, to, swap)
	if parts.is_empty():
		parts.assign(a.model._meshes)
		parts.append(a.model._chair)
		for part in parts:
			var ghost := _mesh(part.mesh, "Paste_" + part.name)
			ghost.material_override = source
			echoes.append(ghost)
	for i in parts.size():
		var part := parts[i]
		echoes[i].visible = part.visible
		echoes[i].transform = part.global_transform.translated(from - to)
		originals.append(part.material_override)
		part.material_override = destination
	var tint := BLUE if swap else AMBER
	for mat in [source, destination]:
		mat.set_shader_parameter("tint", tint)
		mat.set_shader_parameter("level", from.y if mat == source else to.y)
	for i in 2:
		var at := (from if i == 0 else to) + Vector3.UP
		marks[i].mesh = SYMBOL.make(tint)
		marks[i].show()
		_bits(at, tint, 24)
	for i in 6:
		var shift := Vector3.UP * (.33 + .21 * i) + view.x * .28 * sin(i * 2.7)
		fx.streak(from + shift, to + shift, tint, .045, .11 + .025 * i)
	blink_age = 0.
	_glitch(0.)

func _restore():
	for i in originals.size():
		parts[i].material_override = originals[i]
	originals.clear()

func _glitch(dt: float):
	blink_age += dt
	if blink_age >= .18: _restore()
	source.set_shader_parameter("progress", smoothstep(.09, .45, blink_age))
	destination.set_shader_parameter("progress", 1. - smoothstep(0., .18, blink_age))
	if blink_age >= .45:
		for ghost in echoes: ghost.hide()
	for i in 2:
		var mark := marks[i]
		var t := blink_age - .06 * i
		mark.visible = t > 0. and t < .47
		if not mark.visible: continue
		# Pin the emblem to the crest. Keeping the portal centre open lets
		# the player track both Dylan and his target during reconstruction.
		var rise := smoothstep(.0, .135, t)
		var size := .47 + .69 * rise - .31 * smoothstep(.26, .47, t)
		mark.position = circuits.gates[i].position + view.y * (1.03 + .21 * rise) + view.z * .08
		mark.basis = view.rotated(view.z, .35 - t * 1.5).scaled(Vector3.ONE * size)
		mark.material_override.set_shader_parameter("opacity", 1. - smoothstep(.31, .47, t))
