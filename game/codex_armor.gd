extends RefCounted

## Overdrive uses the same 12 rigid joints as the Heroic avatar. Its shells
## follow the authored punches, IK, transitions and hit reactions on each peer.
const PLATING := preload("res://codex_plate.gdshader")
const THRUSTER := preload("res://codex_thruster.gdshader")
const EMBLEM := preload("res://assistant_model.gd")

const INK := Color("0a1325")
const NAVY := Color("1d3254")
const SLATE := Color("40587c")
const TITANIUM := Color("829db6")
const ICE := Color("daefff")
const GOLD := Color("ffb54a")
const BLUE := Color("0486fd")
const CYAN := Color("00e0ff")
const HOT := Color("c4fffc")
const GLASS := Color("031331")
# Torso, head, then left/right pairs: upper arm, forearm, thigh, shin, foot.
const MOUNT := [.13, .46, .21, .24, .34, .32, .07, .10, .03, .0, .08, .06]

static var _shells: Array[ArrayMesh] = []
static var _flame: ArrayMesh
var _rig: Node3D
var _plates: Array[MeshInstance3D] = []
var _jets: Array[MeshInstance3D] = []
var _layers: Array[int] = []
var _active := false
var _age := 0.
var _flying := false
var _push := 0.
var _recoil := 0.
var _thrust := 0.
var _wings := 0.

func _init(actor):
	_rig = actor.model
	# Prepare shared buffers while the roster loads, before the first activation.
	if _shells.is_empty(): _build()

func reset():
	if not _active: return
	_active = false
	_thrust = 0.
	_wings = 0.
	if not is_instance_valid(_rig): return
	_rig.overdrive = null
	for i in _plates.size():
		if is_instance_valid(_plates[i]):
			_plates[i].visible = false
			_plates[i].get_parent().layers = _layers[i]

func _install():
	_plates.clear()
	_jets.clear()
	for i in _shells.size():
		var shell := MeshInstance3D.new()
		shell.name = "Overdrive"
		shell.mesh = _shells[i]
		shell.extra_cull_margin = 1.65
		_rig._bones[i].add_child(shell)
		_plates.append(shell)
		if i in [4, 5, 10, 11]:
			var jet := MeshInstance3D.new()
			jet.name = "Jet"
			jet.mesh = _flame
			jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			jet.extra_cull_margin = 1.8
			jet.position = Vector3(0, -.413, -.041) if i < 6 else Vector3(0, -.097, .023)
			shell.add_child(jet)
			_jets.append(jet)

func update(suit, dt: float):
	if not suit.active:
		reset()
		return
	if not _active:
		if _plates.is_empty() or not is_instance_valid(_plates[0]): _install()
		_layers.clear()
		for joint in _rig._bones: _layers.append(joint.layers)
		_rig.overdrive = self
		_active = true
	_age = suit.age
	_flying = suit.flying
	_push = smoothstep(1.5, 14., _rig.step_vec.length())
	_recoil = 0.
	for i in 3:
		var elapsed: float = suit.salvo_age - i * .09
		if elapsed >= 0.: _recoil = maxf(_recoil, 1. - smoothstep(0., .16, elapsed))
	var power := minf(smoothstep(0., .75, _age), smoothstep(0., .45, suit.left))
	var charge := Vector4(power, _age, _recoil, smoothstep(.15, .41, _rig._ouch))
	for i in _plates.size():
		var plate := _plates[i]
		if not plate.visible: plate.show()
		plate.set_instance_shader_parameter(&"charge", charge)
		var layers := 0 if power >= MOUNT[i] + .36 else _layers[i]
		if _rig._bones[i].layers != layers: _rig._bones[i].layers = layers
	# Open the two dorsal vanes at speed and snap them out for a salvo.
	var kick := 1. - smoothstep(.22, .59, suit.salvo_age)
	var extend := maxf(kick, smoothstep(5., 14., _rig.step_vec.length()) if _flying else 0.)
	_wings = lerpf(_wings, extend, 1. - exp((-31. if kick > .8 else -11.) * dt))
	_plates[0].set_instance_shader_parameter(&"deployment", _wings * smoothstep(.55, .98, power))
	var ignition := smoothstep(.56, .73, _age) * (1. - smoothstep(.78, 1.1, _age))
	var target := (.73 + _push * .84) if _flying else 0.
	target += .6 * ignition + .23 * _recoil
	_thrust = lerpf(_thrust, target, 1. - exp(-16. * dt))
	for i in _jets.size():
		var jet := _jets[i]
		var burn := _thrust * smoothstep(.6, 1., power) * (.52 if i < 2 else 1.)
		jet.visible = burn > .01
		jet.set_instance_shader_parameter(&"burn", Vector3(_age, burn, i*4.8))

# Called between the avatar's move selection and pose blending. The authored
# four-hit chain, hurt, dodge and block poses always keep their own timing.
func pose(rig, mode: String, _dt: float) -> String:
	if mode not in ["idle", "jump", "run", "landing", "cast"]: return mode
	if mode == "cast" and rig.skill != 1: return mode
	rig.joints.Laptop.visible = false
	var wave := sin(_age * 3.7)
	if _age < .72:
		var coil := smoothstep(0., .26, _age) * (1. - smoothstep(.32, .64, _age))
		var open := smoothstep(.33, .61, _age)
		rig._brace(.05 + .15 * coil, .15, .26)
		rig._joint(rig.TORSO, -.1 - .49*coil + .21*open, -.12 + .22*coil)
		rig._joint(rig.HEAD, -.1 + .1*coil + .19*open)
		for i in 2:
			rig._arm(i, .37*coil - .52*open, .6 + 1.39*coil - .49*open, .27 + .56*open, .81*coil, -.29*coil)
		rig._rate = 29.
	elif _flying:
		var bank := clampf(rig.step_vec.x/12., -1., 1.)
		var ahead := smoothstep(0., 14., -rig.step_vec.z)
		var climb := clampf(rig.vertical_speed/8., -1., 1.)
		var pitch := -.08 - 1.07*ahead + .20*climb + .018*wave + .07*_recoil
		rig._joint(rig.TORSO, pitch, .12 - .19*_recoil, -.48*bank)
		rig._joint(rig.HEAD, -.86*pitch - .06, -.12 - .09*bank, .31*bank)
		rig._arm(0, -.27 - .16*ahead, .28, .42 + .19*_push + .17*bank, .06, .06)
		rig._arm(1, -.40 + .24*ahead, .25 + .1*wave, .46 - .22*ahead - .14*bank, .09, .09)
		rig._leg(0, .68 - 1.1*ahead + .05*wave, -.95 + .49*ahead, -.21, .14)
		rig._leg(1, -.14 - .86*ahead - .04*wave, -.34, -.1, .15)
		rig._lift = 0.
		rig._leap = 0.
		rig._rate = 14.
	elif mode == "idle":
		rig._brace(.06+.008*wave, .14, .21)
		rig._joint(rig.TORSO, -.08+.05*_recoil, -.22, -.037)
		rig._joint(rig.HEAD, -.047, .21)
		rig._arm(0, -.12, .51, .34)
		rig._arm(1, -.21, .41, .31)
	else:
		return mode
	return "overdrive"

# All sculpting dimensions below are in the Heroic model's local millimetres.
# A single indexed surface per joint carries material and deployment data.
var _st: SurfaceTool
var _flight: Vector2

func _build():
	var material := ShaderMaterial.new()
	material.shader = PLATING
	for i in 12:
		_st = SurfaceTool.new()
		_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st.set_material(material)
		var side := 1. if i % 2 else -1.
		_flight = Vector2(MOUNT[i], side*(1.15 + .14*i))
		match i:
			0: _torso()
			1: _helmet()
			2, 3: _arm(side)
			4, 5: _gauntlet(side)
			6, 7: _thigh(side)
			8, 9: _greave(side)
			10, 11: _boot(side)
		_st.index()
		_shells.append(_st.commit())
	_st = null
	_flame = _exhaust()

func _exhaust() -> ArrayMesh:
	var material := ShaderMaterial.new()
	material.shader = THRUSTER
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	for h in 2:
		for uv: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ONE, Vector2.DOWN, Vector2.ZERO]:
			st.set_uv(Vector2(uv.x + h*2, uv.y))
			var y := (uv.y-.5)*.35 if h else uv.y*.94
			st.add_vertex(Vector3((uv.x-.5)*.35, y, h))
	return st.commit()

func _paint(tint: Color):
	var glow := .88 if tint == CYAN or tint == HOT else .45 if tint == BLUE else 0.
	_st.set_color(Color(tint.srgb_to_linear(), glow))
	_st.set_uv(_flight)

func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3):
	_st.set_normal((b-a).cross(c-a).normalized())
	for p: Vector3 in [a, c, b, a, d, c]: _st.add_vertex(p*.001)

# Loft an elliptical hard-surface shell with faceted edge bevels. Rings are
# (height, horizontal radius, depth radius, depth offset) from bottom to top.
func _loft(rings: Array, tints: Array, x:=0., sweep:=TAU, center:=0.):
	var n := 14
	var prev := PackedVector3Array()
	for i in rings.size():
		var r: Vector4 = rings[i]
		var row := PackedVector3Array()
		_paint(tints[maxi(0, i-1)])
		for j in n+1:
			var a := center + (float(j)/n - .5)*sweep
			row.append(Vector3(x + r.y*sin(a), r.x, r.w + r.z*cos(a)))
			if i > 0 and j > 0: _face(prev[j-1], prev[j], row[j], row[j-1])
		if is_equal_approx(sweep, TAU) and (i == 0 or i == rings.size()-1):
			var normal := Vector3.DOWN if i == 0 else Vector3.UP
			_st.set_normal(normal)
			for j in n:
				_st.add_vertex(Vector3(x, r.x, r.w)*.001)
				_st.add_vertex(row[j if i == 0 else j+1]*.001)
				_st.add_vertex(row[j+1 if i == 0 else j]*.001)
		prev = row

# Flush chamfered plate, facing the back camera at yaw=0, front at PI.
func _plate(at: Vector3, yaw: float, w: float, h: float, d: float, tint: Color, roll:=0., taper:=1.):
	var rot := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll)
	var bevel := minf(minf(w*taper,h)*.18, d*.42)
	var c := minf(w*taper,h)*.19
	var a := w*taper*.5
	var b := w*.5
	var r := h*.5
	var outline := [Vector2(-a+c,-r), Vector2(a-c,-r), Vector2(a,c-r), Vector2(b,r-c),
			Vector2(b-c,r), Vector2(c-b,r), Vector2(-b,r-c), Vector2(-a,c-r)]
	var base := PackedVector3Array()
	var edge := PackedVector3Array()
	var top := PackedVector3Array()
	for p: Vector2 in outline:
		base.append(at + rot*Vector3(p.x,p.y,0.))
		edge.append(at + rot*Vector3(p.x,p.y,d-bevel))
		top.append(at + rot*Vector3(p.x*(1.-bevel/b),p.y*(1.-bevel/r),d))
	_paint(tint)
	for j in outline.size():
		_face(base[j-1],base[j],edge[j],edge[j-1])
		_face(edge[j-1],edge[j],top[j],top[j-1])
		_st.set_normal(rot.z)
		_st.add_vertex((at+rot.z*d)*.001)
		_st.add_vertex(top[j]*.001)
		_st.add_vertex(top[j-1]*.001)

func _insignia(at: Vector3, yaw: float, extent: float):
	var rot := Basis(Vector3.UP,yaw)
	var path := EMBLEM.new()._cloud()
	var glyph := PackedVector2Array([Vector2(-.169,.085), Vector2(-.126,.132), Vector2(.008,.015),
		Vector2(.008,-.02), Vector2(-.126,-.136), Vector2(-.169,-.089), Vector2(-.072,-.002)])
	var cursor := PackedVector2Array([Vector2(.038,-.112),Vector2(.194,-.112),Vector2(.194,-.053),Vector2(.038,-.053)])
	for j in 4:
		var points: PackedVector2Array = [path,path,glyph,cursor][j]
		_paint([CYAN, BLUE, HOT, HOT][j])
		_st.set_normal(rot.z)
		for i in Geometry2D.triangulate_polygon(points):
			var p := points[i] * extent * (1.11 if j == 0 else 1.)
			_st.add_vertex((at + rot*Vector3(p.x,p.y,2.+2.*j))*.001)

func _torso():
	_loft([Vector4(-107,152,124,6), Vector4(-54,191,147,5), Vector4(26,188,143,1),
			Vector4(55,171,131,0), Vector4(172,178,135,-3), Vector4(260,224,151,-4),
			Vector4(411,251,172,-7), Vector4(497,218,142,0), Vector4(540,125,112,0),
			Vector4(565,105,95,0), Vector4(632,101,93,0)],
			[NAVY,INK,SLATE,INK,NAVY,NAVY,SLATE,NAVY,TITANIUM,INK])
	# Wraparound waist, lapped abdominal scales, then the two halves of the yoke.
	_loft([Vector4(12,188,145,0),Vector4(40,202,156,0),Vector4(74,196,156,0),
			Vector4(83,179,143,0)], [INK,NAVY,TITANIUM])
	for i in 3:
		_plate(Vector3(0,101+i*48,-127-i*6),PI,216+i*28,62,29,SLATE if i==1 else NAVY,0.,.74)
		_plate(Vector3(0,97+i*48,125+i*6),0.,168+i*20,49,24,SLATE,0.,.76)
	_plate(Vector3(0,46,-147),PI,88,60,24,GOLD)
	_plate(Vector3(0,46,-168),PI,59,36,9,INK)
	_plate(Vector3(0,46,-176),PI,33,11,4,CYAN)
	for s: float in [-1.,1.]:
		_flight = Vector2(.225+.03*s, s*2.49)
		_plate(Vector3(163*s,352,-115),PI-.43*s,209,205,53,ICE,-.31*s,.65)
		_plate(Vector3(174*s,401,-166),PI-.43*s,149,28,8,INK,-.31*s)
		_plate(Vector3(175*s,401,-171),PI-.43*s,132,12,5,CYAN,-.31*s)
		_plate(Vector3(166*s,476,-76),PI-.43*s,138,68,79,NAVY,-.22*s)
		_plate(Vector3(157*s,483,-141),PI-.43*s,88,17,12,GOLD,-.22*s)
		_plate(Vector3(147*s,191,-83),PI-.73*s,73,140,34,INK,-.33*s,.74)
		_plate(Vector3(170*s,203,-108),PI-.73*s,12,96,7,CYAN,-.33*s)
		# Swept fins frame the pack. The player sees the bright inboard rails
		# from above while accelerating and the layered chevrons while hovering.
		_flight = Vector2(.29+.05*s, s*.64)
		_plate(Vector3(167*s,393,84),.36*s,137,366,101,NAVY,-.23*s,.62)
		_plate(Vector3(176*s,430,176),.36*s,112,269,35,ICE,-.23*s,.6)
		_plate(Vector3(199*s,481,202),.36*s,57,142,18,INK,-.23*s,.71)
		_plate(Vector3(204*s,485,219),.36*s,25,103,7,CYAN,-.23*s,.59)
		_plate(Vector3(167*s,345,212),.36*s,57,23,6,GOLD,-.23*s)
		for i in 3:
			_plate(Vector3((128+i*4)*s,228+21*i,193),.36*s,68,10,6,CYAN,-.23*s)
		# UV.y outside ±PI marks a vane. The shader telescopes the
		# complete stack from the shoulder actuator in a single draw.
		_flight = Vector2(.34, 8.64*s)
		for i in 2:
			var angle := (.85 + .43*i)*s
			var center := Vector3((354.-16.*i)*s, 560.-101.*i, 165.+21.*i)
			var length := 442.-114.*i
			_plate(center,0.,72.,length,37,NAVY,-angle,1.24)
			_plate(center+Vector3.BACK*34.,0.,54.,length-16.,10,ICE,-angle,1.28)
			_plate(center+Vector3.BACK*42.,0.,32.,length-51.,9,INK,-angle,1.37)
			_plate(center+Vector3.BACK*49.,0.,13.,length-68.,5,CYAN,-angle,1.24)
			_plate(center+Vector3.FORWARD*9.,0.,42.,length-37.,11,SLATE,-angle,1.29)
			_plate(center+Vector3.FORWARD*13.,PI,15.,length-58.,6,CYAN,angle)
	for rear in 2:
		var yaw := 0. if rear else PI
		var z := 1. if rear else -1.
		_flight = Vector2(.37, yaw)
		_plate(Vector3(0,357,z*140),yaw,314,252,50,INK,0.,.68)
		_plate(Vector3(0,359,z*187),yaw,282,193,15,SLATE,0.,.81)
		_plate(Vector3(0,361,z*200),yaw,250,171,8,GLASS,0.,.86)
		_insignia(Vector3(0,357,z*209),yaw,257.)
		_plate(Vector3(0,258,z*188),yaw,99,10,9,CYAN)

func _helmet():
	_flight = Vector2(.45,0.)
	_loft([Vector4(-37,79,108,-21),Vector4(-3,122,139,-5),Vector4(69,147,158,0),
			Vector4(193,152,161,0),Vector4(259,137,144,4),Vector4(299,83,98,8),
			Vector4(308,64,80,9)], [SLATE,NAVY,INK,NAVY,SLATE,NAVY])
	_plate(Vector3(0,143,135),0.,151,164,32,NAVY,0.,.66)
	for i in 3:
		_plate(Vector3(0,106+24*i,165),0.,61+i*15,10,7,CYAN if i == 2 else INK)
	for s: float in [-1.,1.]:
		_flight = Vector2(.49,s*1.46)
		_plate(Vector3(133*s,131,13),s*PI*.5,113,167,35,ICE,.11*s,.61)
		_plate(Vector3(159*s,143,18),s*PI*.5,82,104,21,INK,.11*s)
		_plate(Vector3(179*s,145,18),s*PI*.5,18,61,4,GOLD,.11*s)
		_plate(Vector3(85*s,34,-109),PI-.71*s,88,115,34,ICE,-.38*s,.55)
		_plate(Vector3(96*s,38,-134),PI-.71*s,12,58,8,SLATE,-.38*s)
	# A single wraparound optic, with a bright narrow core set in blue glass.
	_flight = Vector2(.575,PI)
	_loft([Vector4(67,144,165,-10), Vector4(81,156,172,-10),
			Vector4(182,156,172,-10),Vector4(200,149,164,-10)],[SLATE,GLASS,TITANIUM],0.,2.87,PI)
	_loft([Vector4(107,156,173,-14),Vector4(119,160,174,-14),Vector4(148,160,174,-14),
			Vector4(154,159,173,-14)], [BLUE,CYAN,HOT],0.,2.75,PI)
	_plate(Vector3(0,24,-151),PI,93,76,21,NAVY,0.,.62)
	_plate(Vector3(0,26,-170),PI,46,14,5,INK)
	_plate(Vector3(0,220,-141),PI,100,57,19,SLATE,0.,.59)
	_plate(Vector3(0,215,-158),PI,52,11,5,GOLD)

func _arm(s: float):
	_loft([Vector4(-348,75,78,15),Vector4(-288,88,89,13),Vector4(-175,93,99,8),
			Vector4(-91,104,106,4), Vector4(32,109,114,3), Vector4(81,76,84,0)],
			[INK,NAVY,INK,NAVY,SLATE],25*s)
	_flight = Vector2(.29+.04*s, s*1.65)
	_loft([Vector4(-158,123,138,0),Vector4(-131,131,151,0), Vector4(-105,137,153,0),
			Vector4(-89,141,151,0),Vector4(28,145,150,0), Vector4(94,117,116,0),
			Vector4(119,69,86,0)], [INK,SLATE,CYAN,NAVY,ICE,ICE],49*s)
	_plate(Vector3(172*s,-19,0),s*PI*.5,136,102,31,ICE,.11*s,.82)
	_plate(Vector3(202*s,-21,0),s*PI*.5,86,50,7,NAVY,.11*s)
	for i in 3:
		_plate(Vector3(208*s,-20,(i-1)*21),s*PI*.5,11,33,5,GOLD,-.35*s)
	_plate(Vector3(89*s,-241,11),s*PI*.5,119,119,57,SLATE,.13*s,.74)
	_plate(Vector3(144*s,-237,11),s*PI*.5,78,45,8,NAVY,.13*s)
	_plate(Vector3(151*s,-237,11),s*PI*.5,43,13,6,GOLD,.13*s)
	_plate(Vector3(38*s,-294,76),0.,132,78,36,NAVY,.05*s,.84)
	_plate(Vector3(38*s,-294,111),0.,66,13,6,CYAN,.05*s)

func _gauntlet(s: float):
	_loft([Vector4(-419,65,78,-41),Vector4(-393,78,88,-41),Vector4(-330,75,84,-41),
			Vector4(-280,64,68,-22),Vector4(-242,72,72,-13),Vector4(-214,79,86,-11),
			Vector4(-86,103,108,0),Vector4(-31,92,95,3),Vector4(11,69,65,7)],
			[SLATE,NAVY,INK,GOLD,NAVY,SLATE,NAVY,INK])
	_flight.x += .08
	_plate(Vector3(72*s,-145,-3),s*PI*.5,146,227,48,ICE,.11*s,.7)
	_plate(Vector3(114*s,-133,-3),s*PI*.5,75,164,19,NAVY,.11*s,.64)
	_plate(Vector3(131*s,-124,-4),s*PI*.5,24,105,7,CYAN,.11*s,.64)
	_plate(Vector3(18*s,-117,74),.32*s,90,153,28,NAVY,-.12*s,.71)
	_plate(Vector3(20*s,-111,101),.32*s,24,100,7,CYAN,-.12*s,.75)
	for i in 4:
		_plate(Vector3(60*s,-365,-95+i*32),s*PI*.5,28,63,24,TITANIUM,.1*s)
	_loft([Vector4(-430,49,54,-41),Vector4(-422,58,64,-41),Vector4(-405,63,70,-41)],
			[HOT,CYAN])

func _thigh(s: float):
	_loft([Vector4(-461,77,86,-14),Vector4(-391,92,104,-13),Vector4(-321,98,112,-12),
			Vector4(-167,111,131,-3),Vector4(-69,112,136,0),Vector4(24,84,108,0)],
			[INK,NAVY,SLATE,INK,NAVY])
	_flight.x += .08
	_plate(Vector3(80*s,-203,-6),s*PI*.5,174,294,53,NAVY,-.04*s,.74)
	_plate(Vector3(127*s,-184,-7),s*PI*.5,114,185,23,ICE,-.04*s,.74)
	_plate(Vector3(147*s,-172,14),s*PI*.5,17,120,9,GOLD)
	_plate(Vector3(0,-228,-102),PI,173,240,39,NAVY,0.,.63)
	_plate(Vector3(0,-233,-139),PI,92,10,6,CYAN)
	_plate(Vector3(0,-219,93),0.,158,196,42,NAVY,0.,.7)
	for i in 3:
		_plate(Vector3(0,-259+25*i,133),0.,73+i*9,11,6,SLATE)

func _greave(s: float):
	_loft([Vector4(-435,68,79,16),Vector4(-377,79,88,20),Vector4(-352,82,95,20),
			Vector4(-201,102,112,21),Vector4(-108,97,111,16),Vector4(-43,83,90,0),
			Vector4(11,79,85,0)], [INK,GOLD,NAVY,SLATE,INK,NAVY])
	_flight.x += .12
	_plate(Vector3(0,-205,-78),PI,174,309,46,ICE,0.,.57)
	_plate(Vector3(0,-195,-121),PI,82,228,11,NAVY,0.,.51)
	_plate(Vector3(0,-171,-131),PI,22,149,7,CYAN,0.,.56)
	_plate(Vector3(0,-19,-81),PI,154,138,63,SLATE,0.,.67)
	_plate(Vector3(0,-25,-140),PI,96,22,10,GOLD)
	_plate(Vector3(0,-206,92),0.,157,233,61,NAVY,0.,.7)
	_plate(Vector3(0,-203,150),0.,96,169,11,INK,0.,.65)
	_plate(Vector3(0,-192,160),0.,22,122,6,CYAN)
	_plate(Vector3(82*s,-200,34),s*PI*.5,110,237,36,ICE,-.11*s,.54)

func _boot(s: float):
	_loft([Vector4(-101,85,151,-51),Vector4(-87,97,164,-50),Vector4(-73,96,162,-50),
			Vector4(-36,96,160,-50),Vector4(24,86,139,-31), Vector4(80,80,97,8)],
			[INK,CYAN,NAVY,SLATE,NAVY])
	_plate(Vector3(0,-36,-182),PI,145,68,39,ICE)
	_plate(Vector3(0,-32,-220),PI,95,15,5,NAVY)
	_plate(Vector3(66*s,-36,-138),s*1.91,104,63,25,ICE,.12*s)
	_plate(Vector3(85*s,-40,-134),s*1.91,74,12,8,NAVY,.12*s)
	_plate(Vector3(74*s,-27,-11),s*PI*.5,182,84,29,NAVY,.12*s)
	_plate(Vector3(0,-24,97),0.,119,95,27,SLATE,0.,.8)
	_plate(Vector3(0,-17,123),0.,71,13,6,CYAN)
	_loft([Vector4(-112,57,61,23),Vector4(-107,64,69,23),Vector4(-97,73,74,23)], [HOT,BLUE])
