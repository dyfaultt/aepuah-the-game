extends RefCounted
## One indexed, two-sided emblem per assistant, shared by combat and the roster.
## The bevels, terminal glyph and optional status strip share one draw call.
const CLAUDE := Color("ff793e")
const CODEX := Color("2a9fff")
const COLORS := [CLAUDE, CODEX]
static var bodies: Dictionary = {}
var st := SurfaceTool.new()

static func paint() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://vibe_symbol.gdshader")
	return material

static func make(tint: Color) -> ArrayMesh:
	var blue := tint.g > tint.r
	if not bodies.has(blue):
		var builder = new()
		bodies[blue] = builder._build(blue)
	return bodies[blue]

# Claude's tapered hand-cut rays, with a couple of degrees of asymmetry.
func _spark() -> PackedVector2Array:
	var points := PackedVector2Array()
	var angles := [0., 20., 48., 80., 114., 146., 178., 206., 232., 260., 291., 318.]
	var lengths := [.358, .321, .349, .366, .344, .353, .368, .298, .362, .322, .357, .33]
	for i in angles.size():
		var ray := Vector2.from_angle(deg_to_rad(angles[i]))
		var tip: Vector2 = ray * lengths[i]
		var radius := .032 + .006 * sin(4. * i)
		points.append(ray.rotated(-.222) * .105)
		for step in 6:
			points.append(tip + ray.rotated(PI * (step / 5. - .5)) * radius)
	return points

func _cloud() -> PackedVector2Array:
	var points := PackedVector2Array()
	for arc: Vector4 in [Vector4(.227, -.046, .163, 87.), Vector4(-.024, .036, .228, 164.),
			Vector4(-.23, -.051, .158, 270.)]:
		var start: float = [-90., 16., 89.][points.size() / 17]
		for j in 17:
			var angle := deg_to_rad(lerpf(start, arc.w, j / 16.))
			points.append(Vector2(arc.x, arc.y) + Vector2.from_angle(angle) * arc.z)
	return points

func _vertex(p: Vector2, z: float, color: Color):
	st.set_color(color.srgb_to_linear())
	st.add_vertex(Vector3(p.x, p.y, z))

func _plate(points: PackedVector2Array, extent: float, depth: float, tint: Color, rim: Color):
	var indices := Geometry2D.triangulate_polygon(points)
	for s: float in [-1., 1.]:
		for i in indices:
			_vertex(points[i] * extent, depth * s, tint)
	# Cover both sides with a chamfer. The rim reads against light pavement.
	for i in points.size():
		var p := points[i - 1] * extent
		var q := points[i] * extent
		_vertex(p, -depth, rim)
		_vertex(q, -depth, rim)
		_vertex(p, depth, rim)
		_vertex(p, depth, rim)
		_vertex(q, -depth, rim)
		_vertex(q, depth, rim)

func _build(blue: bool) -> ArrayMesh:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2(-1., 0.))
	var outline := _cloud() if blue else _spark()
	var ink := Color("132061") if blue else Color("792436")
	var light := Color("97f9ff") if blue else Color("ffdf85")
	_plate(outline, 1., .056, ink, ink)
	_plate(outline, .947, .064, light, light.darkened(.24))
	_plate(outline, .875, .071, CODEX if blue else CLAUDE, light)
	if blue:
		# The prompt is extruded so it remains visible at a glancing angle.
		_plate(PackedVector2Array([Vector2(-.169, .085), Vector2(-.126, .132),
			Vector2(.008, .015), Vector2(.008, -.02), Vector2(-.126, -.136),
			Vector2(-.169, -.089), Vector2(-.072, -.002)]), 1., .087, Color.WHITE, ink)
		_plate(PackedVector2Array([Vector2(.038, -.112), Vector2(.194, -.112),
			Vector2(.194, -.053), Vector2(.038, -.053)]), 1., .087, Color.WHITE, ink)
	for p: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN]:
		st.set_uv(p)
		_vertex((p - Vector2(.5, .5)) * Vector2(.74, .091) + Vector2(0., .394 if blue else .505),
				.105, CODEX if blue else CLAUDE)
	st.index()
	var mesh := st.commit()
	mesh.surface_set_material(0, paint())
	return mesh
