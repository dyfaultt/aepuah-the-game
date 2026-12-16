extends RefCounted
## Shared geometry, per-drawer phase. Each animation uses the owner clock.
## No timers or tweens can leak into a retry, hit pause or the next match.
const DIAL = preload("res://vibe_portal.gdshader")
const TRACES = preload("res://vibe_traces.gdshader")
enum { AMBER, CYAN, DRIVE, STOP, SHIELD }
const SEEK_VIEW := 104.
static var plane: QuadMesh
static var ribbons: ArrayMesh
static var sling: QuadMesh
var cargo: MeshInstance3D
var wake: MeshInstance3D
var handoff: MeshInstance3D
var handoff_age := 1.
var handoff_style := AMBER
var trailing := Vector3.ZERO
var gates: Array[MeshInstance3D]
var bridge: MeshInstance3D
var disc: MeshInstance3D
var lock_ring: MeshInstance3D
var vortex: MeshInstance3D
var tether: MeshInstance3D
var cuff: MeshInstance3D
var shield: MeshInstance3D
var stop: MeshInstance3D
var style := AMBER
var gate_age := 1.
var shield_age := 1.
var stop_age := 1.
var armored := false

# Four tapered paths share a surface. The shader bends it around the actual
# flight vector for Cut & Paste, a rising suit-up helix or a cargo tether.
static func _paths() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for lane in 4:
		for j in 65:
			var t := j / 64.
			for side in [-1., 1.]:
				st.set_uv(Vector2(t, side))
				st.set_uv2(Vector2(lane, 0.))
				st.add_vertex(Vector3(side, t, 0.))
			if j == 0: continue
			var i := 130 * lane + 2 * (j - 1)
			for k in [i, i+1, i+2, i+2, i+1, i+3]: st.add_index(k)
	var mat := ShaderMaterial.new()
	mat.shader = TRACES
	st.set_material(mat)
	return st.commit()

# The two illuminated slings and chamfered cargo frame share one billboard.
# Keep the central opening clear for the actual pickup's icon. The top end
# follows the courier in camera space, even at a steep viewing angle.
static func _sling() -> QuadMesh:
	var shape := QuadMesh.new()
	shape.size = Vector2(2., 2.4)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """shader_type spatial;
	render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
	instance uniform vec4 phase; // clock, courier style, projected anchor xy
	void fragment() {
		vec2 p = (UV - .5) * vec2(2., -2.4);
		float t = phase.x;
		vec3 hue = phase.y < .5 ? vec3(3.15,.38,.016) : vec3(.007,1.35,2.8);
		float aa = clamp(fwidth(p.x)*.68,.001,.045);
		vec2 q = abs(p);
		float rim = max(max(q.x,q.y), dot(q,vec2(.7071)) + .033) - .376;
		float d = abs(rim);
		float cut = smoothstep(.055,.075,min(q.x,q.y));
		float trim = (1.-smoothstep(.017,.017+aa,d))*cut;
		float glow = .49*exp(-d*23.);
		float light = trim * smoothstep(.3,.96,cos(14.*(p.x+p.y)-t*9.));
		// A lit packet climbs each cable toward the agent.
		for (int i=0; i<2; i++) {
			vec2 base = vec2(i==0 ? -.25 : .25,.235);
			vec2 span = phase.zw - base;
			float u = clamp(dot(p-base,span)/max(.0001,dot(span,span)),0.,1.);
			float cable = length(p-base-span*u);
			float weight = smoothstep(.32,.63,phase.w);
			float wire = (1.-smoothstep(.014,.014+aa,cable))*weight;
			light += wire*smoothstep(.13,.89,cos(11.*u-17.*t));
			trim += wire;
			glow += .56*exp(-cable*29.)*weight;
		}
		float path = p.y + .61 - q.x*.56 + .035*sin(t*11.);
		float arrow = abs(abs(path)-.076);
		float tips = (1.-smoothstep(.031,.031+aa,arrow))*(1.-smoothstep(.16,.16+aa,q.x));
		light += tips*(.32+.28*sin(11.*t+path*16.));
		trim += tips;
		vec3 color = mix(hue, vec3(1.9,2.,2.25), clamp(light,0.,1.));
		float ink = (1.-smoothstep(.041,.041+aa,d));
		ALBEDO = mix(vec3(.004,.011,.047), color, clamp(trim+glow,0.,1.));
		ALPHA = max(ink*.91,clamp(glow+trim,0.,1.))*smoothstep(.75,1.7,-VERTEX.z);
	}"""
	mat.render_priority = 2
	shape.material = mat
	return shape

func _init(drawer):
	if not plane:
		plane = QuadMesh.new()
		plane.size = Vector2(2., 2.)
		plane.material = ShaderMaterial.new()
		plane.material.shader = DIAL
		ribbons = _paths()
		sling = _sling()
	for i in 2:
		gates.append(drawer._mesh(plane, "Gate%d" % i))
	bridge = drawer._mesh(ribbons, "DataTunnel")
	disc = drawer._mesh(plane, "Ignition")
	lock_ring = drawer._mesh(plane, "Assembly")
	vortex = drawer._mesh(ribbons, "Intake")
	vortex.custom_aabb = AABB(Vector3(-1.6,-.25,-1.6), Vector3(3.2,3.,3.2))
	tether = drawer._mesh(ribbons, "Grip")
	tether.custom_aabb = AABB(Vector3(-.36,-.36,-5.), Vector3(.72,.72,5.))
	cuff = drawer._mesh(plane, "GripRing")
	shield = drawer._mesh(plane, "Cache")
	stop = drawer._mesh(plane, "ForceQuit")
	cargo = drawer._mesh(sling, "SeekCargo")
	cargo.visibility_range_end = SEEK_VIEW
	wake = drawer._mesh(ribbons, "SeekWake")
	handoff = drawer._mesh(plane, "SeekLanding")

func reset():
	handoff_age = 1.
	trailing = Vector3.ZERO
	gate_age = 1.
	shield_age = 1.
	stop_age = 1.
	armored = false

func blink(from: Vector3, to: Vector3, swap: bool):
	style = CYAN if swap else AMBER
	gate_age = 0.
	gates[0].position = from + Vector3.UP * 1.09
	gates[1].position = to + Vector3.UP * 1.09
	var delta := to - from
	var length := delta.length()
	var pole := Vector3.RIGHT if absf(delta.normalized().y) > .99 else Vector3.UP
	bridge.transform = Transform3D(Basis.looking_at(delta, pole), gates[0].position)
	bridge.custom_aabb = AABB(Vector3(-1.2,-1.2,-length),Vector3(2.4,2.4,length))
	bridge.set_instance_shader_parameter(&"phase", Vector4(0., style, 1., length))
	bridge.show()

func force_quit(at: Vector3):
	stop_age = 0.
	stop.position = at

func _dial(node: MeshInstance3D, orientation: Basis, size: float, params: Vector4):
	node.visible = params.z > .006 and size > .002
	if not node.visible: return
	node.basis = orientation.scaled(Vector3.ONE * size)
	node.set_instance_shader_parameter(&"phase", params)

func _transfer(view: Basis):
	for i in 2:
		var t := gate_age - .055 * i
		var direction := -1. if i == 0 else 1.
		var open := smoothstep(-.04, .145, t)
		var fade := smoothstep(.28, .72, t)
		var radius := (.66 + .94 * open) * (1. - .58 * fade) + .14 * sin(t * 22.)
		# The gates lean away from one another, then snap shut independently.
		var lean := Basis(Vector3.UP, direction * (.18 + .38 * (1. - open)))
		_dial(gates[i], view * lean, radius, Vector4(t, style, open * (1. - fade), direction))
	bridge.visible = gate_age < .43
	if bridge.visible:
		var length := bridge.custom_aabb.size.z
		bridge.set_instance_shader_parameter(&"phase", Vector4(gate_age, style,
				1. - smoothstep(.11, .43, gate_age), length))

func delivered(at: Vector3, role: int):
	handoff_age = 0.
	handoff_style = role
	handoff.position = at + Vector3.UP * .04
	release_cargo()

func release_cargo():
	cargo.hide()
	wake.hide()

func _carry(v, view: Basis, clock: float, eye: Vector3, dt: float):
	var at: Vector3 = v._box.node.global_position
	var distance := eye.distance_to(at)
	if distance > SEEK_VIEW or (at-eye).dot(view.z) > 1.:
		release_cargo()
		return
	var size := 1. + .46 * smoothstep(10., 34., distance)
	var anchor: Vector3 = view.transposed() * (v._route - at) / size
	var role := CYAN if v._courier == 1 else AMBER
	if not cargo.visible: trailing = at
	cargo.transform = Transform3D(view.scaled(Vector3.ONE * size), at)
	cargo.set_instance_shader_parameter(&"phase", Vector4(clock, role, anchor.x, anchor.y))
	cargo.show()
	# Frame-rate independent lag shortens the wake as the parcel slows to
	# a stop. Reuse the portal's four luminous threads in a narrow bundle.
	trailing = trailing.lerp(at, 1. - exp(-dt * 7.))
	var delta := (trailing - at).limit_length(2.45)
	var length := delta.length()
	wake.visible = length > .10 and distance < 52.
	if not wake.visible: return
	var pole := Vector3.RIGHT if absf(delta.y) > length*.99 else Vector3.UP
	var width := .21 * size
	var frame := Basis.looking_at(delta, pole) * Basis.from_scale(Vector3(width,width,1.))
	wake.transform = Transform3D(frame, at)
	wake.custom_aabb = AABB(Vector3(-1.2,-1.2,-length), Vector3(2.4,2.4,length))
	wake.set_instance_shader_parameter(&"phase", Vector4(clock,role,.88*smoothstep(.1,.56,length)*(1.-smoothstep(32.,52.,distance)),length))

func _assemble(a, suit):
	# The guide ring tracks the order of the actual armor plates. Collapse
	# the ring onto the visor before the boots send out a wide shockwave.
	var t: float = suit.age
	var u: float = t / suit.ACTIVATE
	var feet: Vector3 = a.position
	var horizontal := Basis(Vector3.RIGHT,-PI*.5)
	var start := smoothstep(.0, .16, u)
	var end := smoothstep(.57, .72, u)
	var blast := smoothstep(.74, 1.15, u)
	var power := start * (1. - end)
	var height := smoothstep(.13, .76, u)
	var fade := 1. - smoothstep(.97, 1.23, u)
	disc.position = feet + Vector3.UP * .064
	_dial(disc, horizontal, start * (1.62 + blast*2.14), Vector4(t, DRIVE, start*fade, -1.))
	lock_ring.position = feet + Vector3.UP * (.13 + 1.61*height)
	var radius := .81 + .42*sin(height*PI) - .51*end
	_dial(lock_ring, horizontal, radius, Vector4(t, CYAN, power*.84, 1.))
	vortex.visible = power > .005
	if vortex.visible:
		vortex.position = feet
		vortex.set_instance_shader_parameter(&"phase", Vector4(t, DRIVE, power, height))

# Draw from the real left gauntlet to the carried fighter's chest after
# posing. Only the simulation positions the two bodies, including on LAN.
func grip(a, suit):
	var person = suit.lift.target
	if not is_instance_valid(person):
		tether.hide()
		cuff.hide()
		return
	var hand: Vector3 = a.model.limb_global("hand_l")
	var chest: Vector3 = person.position + Vector3.UP * 1.24
	var span := chest - hand
	var distance := span.length()
	tether.visible = distance > .03
	if tether.visible:
		var pole := Vector3.RIGHT if absf(span.y) > distance*.99 else Vector3.UP
		tether.transform = Transform3D(Basis.looking_at(span, pole), hand)
		tether.set_instance_shader_parameter(&"phase", Vector4(suit.age, 3., .96, distance))
	cuff.position = chest
	_dial(cuff, Basis(Vector3.RIGHT,-1.43), .74, Vector4(suit.age, CYAN, .94, 1.))

func update(v, view: Basis, dt: float, clock: float, eye: Vector3):
	var a = v.a
	if v._carrying:
		_carry(v, view, clock, eye, dt)
	elif cargo.visible:
		release_cargo()
	if handoff_age < .44:
		handoff_age += dt
		var flare := smoothstep(.0, .31, handoff_age)
		_dial(handoff, Basis(Vector3.RIGHT,-PI*.5), .42 + 1.04 * flare,
				Vector4(handoff_age, handoff_style, 1.-smoothstep(.13,.44,handoff_age), -1.))
	if gate_age < .78:
		gate_age += dt
		_transfer(view)
	if v.suit.active and v.suit.age < v.suit.ACTIVATE * 1.25:
		_assemble(a, v.suit)
	elif disc.visible or lock_ring.visible or vortex.visible:
		disc.hide()
		lock_ring.hide()
		vortex.hide()
	if not v.suit.active and cuff.visible:
		tether.hide()
		cuff.hide()
	if stop_age < .48:
		stop_age += dt
		var t := stop_age
		var size := .61 + .63 * smoothstep(0.,.105,t) - .24 * smoothstep(.15,.48,t)
		_dial(stop, view, size, Vector4(t,STOP,1.-smoothstep(.18,.48,t),-1.))
	if armored != (v.shield > 0.):
		armored = v.shield > 0.
		shield_age = 0.
		shield.position = a.position + Vector3.UP * .93
	if shield_age < .58:
		shield_age += dt
		var t := shield_age
		# Catch the impact at the hit location. On activation the halo
		# contracts into the shell, on break it bursts away from Dylan.
		var radius := lerpf(1.45, 2.23, smoothstep(.0,.48,t))
		if armored:
			shield.position = a.position + Vector3.UP * .93
			radius = 3.53 - radius
		_dial(shield, view, radius, Vector4(t, SHIELD, .82*(1.-smoothstep(.15,.58,t)),1.))
