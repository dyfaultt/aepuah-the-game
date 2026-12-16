extends RefCounted
## Shared curved surfaces for the controller, cable reel and companions.
## Radius rounds edges in metres and leaves the rectangular faces flat.
var st:=SurfaceTool.new()
static var bevel:Array=[]
static var round_part:Array=[]
static var pad_mesh:ArrayMesh
static var cable_mesh:ArrayMesh
func _init():
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if bevel.is_empty():
		var cube:=BoxMesh.new()
		cube.subdivide_width=6
		cube.subdivide_height=6
		cube.subdivide_depth=6
		bevel=cube.get_mesh_arrays()
		var ball:=SphereMesh.new()
		ball.radial_segments=12
		ball.rings=6
		round_part=ball.get_mesh_arrays()

func form(at:Vector3,size:Vector3,radius:float,color:Color,rotation:=Basis.IDENTITY,light:=0.,uv:=0.):
	var source:=round_part if radius<0. else bevel
	var points:PackedVector3Array=source[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=source[Mesh.ARRAY_NORMAL]
	var faces:PackedInt32Array=source[Mesh.ARRAY_INDEX]
	var bounds:=size*.5
	var inside:=bounds-Vector3.ONE*radius
	st.set_color(Color(color.srgb_to_linear(),light*.25))
	st.set_uv(Vector2(uv,0.))
	for id in faces:
		var v:=points[id]*size
		var n:=normals[id]
		if radius>0.:
			var center:=v.clamp(-inside,inside)
			n=(v-center).normalized()
			v=center+n*radius
		elif radius<0.:
			v.y*=.5
			n=(n/size).normalized()
		st.set_normal(rotation*n)
		st.add_vertex(at+rotation*v)

func bake()->ArrayMesh:
	st.index()
	return st.commit()

static func controller(parent:Node3D)->MeshInstance3D:
	if not pad_mesh:
		var g=new()
		var ink:=Color("15182e")
		var white:=Color("f9f6ed")
		var mint:=Color("c0ff41")
		g.form(Vector3.ZERO,Vector3(.269,.068,.118),.032,ink)
		g.form(Vector3(0,.014,-.012),Vector3(.211,.051,.114),.023,white)
		g.form(Vector3(0,.031,-.026),Vector3(.086,.028,.074),.011,ink)
		g.form(Vector3(0,.046,-.044),Vector3(.062,.004,.007),.001,mint,Basis.IDENTITY,1.4)
		g.form(Vector3(0,-.006,-.067),Vector3(.078,.023,.01),.004,ink)
		g.form(Vector3(0,-.006,-.073),Vector3(.044,.006,.003),.001,mint,Basis.IDENTITY,1.6)
		for s:float in [-1.,1.]:
			var tilt:=Basis(Vector3.UP,.26*s)*Basis(Vector3.RIGHT,.36)
			g.form(Vector3(s*.104,-.011,.035),Vector3(.077,.091,.188),.038,white,tilt)
			g.form(Vector3(s*.1,-.021,.056),Vector3(.083,.071,.156),.034,ink,tilt)
			g.form(Vector3(s*.101,.015,-.062),Vector3(.061,.042,.032),.014,ink)
			g.form(Vector3(s*.101,-.013,-.066),Vector3(.045,.018,.022),.009,mint)
			g.form(Vector3(.05*s,.042,.024),Vector3(.049,.021,.05),-.1,ink)
			g.form(Vector3(.05*s,.055,.024),Vector3(.034,.016,.034),-.1,Color("65678a"))
		for i in 4:
			var p:=Vector3(.099+.018*cos(PI*.5*i),.045,-.016+.018*sin(PI*.5*i))
			g.form(p,Vector3(.016,.015,.016),-.1,Color(["ff3668","39c4ff","df7dff","8cff75"][i]),Basis.IDENTITY,.31)
		g.form(Vector3(-.096,.044,-.018),Vector3(.049,.009,.014),.004,ink)
		g.form(Vector3(-.096,.045,-.018),Vector3(.014,.01,.047),.004,ink)
		pad_mesh=g.painted()
	var result:=MeshInstance3D.new()
	result.mesh=pad_mesh
	result.visible=false
	parent.add_child(result)
	return result

static func cable(parent:Node3D)->MeshInstance3D:
	if not cable_mesh:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for line in 3:
			for k in 91:
				var t:=float(k)/90.
				var a:=t*87.+TAU*line/3.
				var strand:=(.008+.009*exp(-10.*t))*smoothstep(0.,.018,t)
				# The two lower strands meet the posed hands. Above the
				# fork all three lines twist back together.
				var y:=.237+4.763*t if line==2 else 5.*t
				var p:=Vector3(strand*cos(a),y,strand*sin(a))
				st.set_uv(Vector2((1.-smoothstep(.0,.235,y))*float(line*2-1),0.))
				for j in 5:
					var n:=Vector3(cos(TAU*j/5.),0,sin(TAU*j/5.))
					st.set_normal(n)
					st.add_vertex(p+n*.0046)
					if k:
						var base:=line*455+5*(k-1)
						var i:=base+j
						var m:=base+(j+1)%5
						for v in [i,m,i+5,i+5,m,m+5]:st.add_index(v)
		var mat:=ShaderMaterial.new()
		mat.shader=Shader.new()
		mat.shader.code="""shader_type spatial;
		render_mode unshaded,cull_disabled;
		instance uniform vec3 split_grip;
		void vertex(){VERTEX+=UV.x*split_grip;}
		void fragment(){ALBEDO=vec3(.76,.92,1.);}"""
		st.set_material(mat)
		cable_mesh=st.commit()
	var obj:=MeshInstance3D.new()
	obj.mesh=cable_mesh
	obj.extra_cull_margin=.47
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.visible=false
	parent.add_child(obj)
	return obj

# Bake rigid accessories once. Vertex alpha stores an emission factor.
static var enamel: ShaderMaterial
func painted() -> ArrayMesh:
	if not enamel:
		enamel = ShaderMaterial.new()
		enamel.shader = Shader.new()
		enamel.shader.code = """shader_type spatial;
		void fragment(){
			ALBEDO=COLOR.rgb;
			EMISSION=COLOR.rgb*COLOR.a*4.;
			ROUGHNESS=.43;
		}"""
	st.set_material(enamel)
	return bake()

static var chair_mesh: ArrayMesh
const INK := Color("11152d")
const SHELL := Color("32385c")
const CHROME := Color("8694b0")
const ICE := Color("59eaff")
const CITRUS := Color("ff883c")

# Faceted armour and inlays. Split the edges from the front for sharp
# highlights. Both winding orders are supported for mirrored panels.
func _plate(at: Vector3, axis: Basis, points: PackedVector2Array, depth: float, color: Color, glow := 0.):
	if Geometry2D.is_polygon_clockwise(points): points.reverse()
	var tris := Geometry2D.triangulate_polygon(points)
	var z := axis.z * depth * .5
	st.set_color(Color(color.srgb_to_linear(), glow * .25))
	st.set_uv(Vector2.ZERO)
	for side: float in [-1., 1.]:
		st.set_normal(axis.z * side)
		for k in tris.size():
			var i := tris[k if side < 0. else tris.size() - k - 1]
			var p := points[i]
			st.add_vertex(at + axis.x * p.x + axis.y * p.y + z * side)
	for i in points.size():
		var p := at + axis.x * points[i - 1].x + axis.y * points[i - 1].y
		var q := at + axis.x * points[i].x + axis.y * points[i].y
		st.set_normal((q - p).cross(axis.z).normalized())
		for v in [p-z, p+z, q-z, q-z, p+z, q+z]: st.add_vertex(v)

const ONYX := Color("0b0e1c")
const CARBON := Color("24283a")
const STEEL := Color("47506c")
const GOLD := Color("f1b451")
const GLINT := Color("ffe8a2")

func _pod(at: Vector3, tint: Color):
	# Staggered turbine bells and a bright recessed ion core.
	var rings := [Vector3(.202,.164,.159), Vector3(.149,.167,.028),
			Vector3(.102,.135,.08), Vector3(.068,.135,.019),
			Vector3(.037,.151,.033), Vector3(.009,.115,.026)]
	var colors := [CARBON, GOLD, ONYX, tint, STEEL, ICE]
	for i in rings.size():
		var r: Vector3 = rings[i]
		var loop := PackedVector2Array()
		for j in 10: loop.append(Vector2.from_angle(TAU*j/10.) * r.y)
		_plate(at + Vector3.UP*r.x, Basis(Vector3.RIGHT,PI*.5), loop, r.z,
				colors[i], 2.2 if i==3 or i==5 else .07)
	for i in 6:
		var angle := Basis(Vector3.UP, TAU*i/6.)
		form(at + Vector3.UP*.211 + angle.z*.15, Vector3(.034,.096,.025),.008,tint,angle,1.13)

static func chair() -> ArrayMesh:
	if chair_mesh: return chair_mesh
	var g = new()
	var back := Basis(Vector3.RIGHT, .316)
	var pivot := Vector3(0., .545, .149)
	# The seat floats on two compact drive pods. The underside stays open.
	g._plate(Vector3(0.,.316,-.061), Basis.IDENTITY, PackedVector2Array([
			Vector2(-.27,0.),Vector2(.27,0.),Vector2(.43,.105),Vector2(.365,.176),
			Vector2(-.365,.176),Vector2(-.43,.105)]),.472,ONYX)
	g.form(Vector3(0.,.44,-.066),Vector3(.77,.04,.506),.016,GOLD)
	g.form(Vector3(0.,.498,-.067),Vector3(.701,.103,.522),.044,CARBON)
	g.form(Vector3(0.,.364,-.303),Vector3(.454,.021,.019),.006,ICE,Basis.IDENTITY,1.4)
	# Recess the centre so Dylan's face and hair clear the high shoulders.
	var spine := PackedVector2Array([Vector2(-.259,0.), Vector2(-.412,.627),
			Vector2(-.296,.816), Vector2(.296,.816), Vector2(.412,.627), Vector2(.259,0.)])
	g._plate(pivot, back, spine, .161, ONYX)
	g.form(pivot+back.y*.476-back.z*.072, Vector3(.434,.646,.122),.053,CARBON,back)
	g.form(pivot+back.y*.706-back.z*.114, Vector3(.364,.185,.092),.045,ONYX,back)
	var rear := pivot + back.z*.083
	g._plate(rear, back, PackedVector2Array([Vector2(0.,.021),Vector2(.322,.386),
			Vector2(.289,.776),Vector2(-.289,.776),Vector2(-.322,.386)]),.031,STEEL)
	g._plate(rear+back.z*.022, back, PackedVector2Array([Vector2(0.,.076),
			Vector2(.291,.389),Vector2(.262,.745),Vector2(-.262,.745),Vector2(-.291,.389)]),.023,CARBON)
	# A gold three-point crown over the recessed cyan terminal badge.
	var crest := rear + back.z*.041
	g._plate(crest,back,PackedVector2Array([Vector2(-.115,.556),Vector2(-.176,.701),
			Vector2(-.06,.632),Vector2(0.,.748),Vector2(.06,.632),Vector2(.176,.701),
			Vector2(.115,.556)]),.018,GOLD,.44)
	g.form(crest+back.y*.521,Vector3(.222,.019,.021),.007,GLINT,back,.66)
	g.form(crest+back*Vector3(.085,.315,0.),Vector3(.118,.033,.018),.006,ICE,back,1.52)
	for s: float in [-1.,1.]:
		var tint := CITRUS if s<0. else ICE
		g._pod(Vector3(s*.34,.115,.02),tint)
		g.form(crest+back*Vector3(-.049,.385+s*.049,0.), Vector3(.155,.036,.021),.009,
				ICE,back*Basis(Vector3.BACK,-.727*s),1.5)
		# Swept shoulder fins frame his head. Thin machined inserts pick up
		# each assistant's colour from both sides of the throne.
		g._plate(pivot,back,PackedVector2Array([Vector2(s*.229,.021),Vector2(s*.476,.439),
				Vector2(s*.595,1.142),Vector2(s*.323,.818),Vector2(s*.232,.424)]),.216,GOLD,.096)
		g._plate(pivot,back,PackedVector2Array([Vector2(s*.256,.12),Vector2(s*.453,.452),
				Vector2(s*.559,1.042),Vector2(s*.344,.788),Vector2(s*.253,.437)]),.235,ONYX)
		g._plate(pivot,back,PackedVector2Array([Vector2(s*.331,.333),Vector2(s*.444,.532),
				Vector2(s*.527,.972),Vector2(s*.392,.709)]),.244,STEEL)
		g._plate(pivot,back,PackedVector2Array([Vector2(s*.373,.464),Vector2(s*.426,.568),
				Vector2(s*.497,.903),Vector2(s*.42,.73)]),.252,tint,1.67)
		g._plate(pivot,back,PackedVector2Array([Vector2(s*.378,.136),Vector2(s*.527,.364),
				Vector2(s*.653,.763),Vector2(s*.411,.47)]),.152,CARBON)
		g._plate(pivot,back,PackedVector2Array([Vector2(s*.451,.288),Vector2(s*.506,.385),
				Vector2(s*.604,.673),Vector2(s*.49,.508)]),.163,GOLD,.22)
		# Wide armoured rails, inlaid switches and a gold lower edge.
		var rail := Vector3(s*.388,.548,-.106)
		g.form(rail,Vector3(.127,.316,.36),.034,ONYX)
		g.form(rail+Vector3.UP*.126,Vector3(.186,.067,.541),.023,GOLD)
		g.form(rail+Vector3.UP*.184,Vector3(.189,.089,.565),.031,CARBON)
		g.form(rail+Vector3(s*.092,.18,0.),Vector3(.015,.024,.427),.006,tint,Basis.IDENTITY,1.64)
		g.form(rail+Vector3(0.,.18,-.286),Vector3(.125,.03,.016),.007,tint,Basis.IDENTITY,1.53)
		for i in 3:
			g.form(rail+Vector3(s*.067,.016,-.094+.082*i),Vector3(.019,.099,.034),
					.006,GOLD,Basis(Vector3.RIGHT,.31),.29)
	# Mirror-polished edges and a slow electric chase up the split crest.
	var enamelled := ShaderMaterial.new()
	enamelled.shader = Shader.new()
	enamelled.shader.code = """shader_type spatial;
	instance uniform float cadence;
	varying vec3 p;
	void vertex(){p=VERTEX;}
	void fragment(){
		float trim = step(.42,COLOR.r)*step(.22,COLOR.g);
		float chase = pow(max(0.,cos(6.*p.y-cadence*2.45 + p.x*3.)),8.);
		float rim = pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),3.);
		ALBEDO=COLOR.rgb;
		METALLIC=.37+.38*trim;
		ROUGHNESS=.34-.17*trim;
		EMISSION=COLOR.rgb*(COLOR.a*(3.65+chase*2.3)+trim*(.23+.32*rim))
				+vec3(.028,.091,.202)*rim;
	}"""
	g.st.set_material(enamelled)
	chair_mesh = g.bake()
	return chair_mesh

static var enter_mesh: ArrayMesh
static func enter_key() -> ArrayMesh:
	if enter_mesh: return enter_mesh
	var g = new()
	g.form(Vector3(0., .14, 0.), Vector3(1.64, .28, .914), .121, INK)
	g.form(Vector3(0., .213, 0.), Vector3(1.602, .215, .88), .103, ICE, Basis.IDENTITY, 1.32)
	g.form(Vector3(0., .301, 0.), Vector3(1.52, .244, .798), .116, SHELL)
	# Raised return arrow on the top and a smaller one on the front lip.
	for i in 2:
		var face := Basis(Vector3.RIGHT, i * PI * .5)
		var anchor := Vector3(0., .426, 0.) if i == 0 else Vector3(0., .14, .46)
		var k := 1. if i == 0 else .376
		g.form(anchor + face * Vector3(0., 0., .062) * k, Vector3(.843, .032, .092) * k, .015 * k, Color.WHITE, face, 1.5)
		g.form(anchor + face * Vector3(.379, 0., -.066) * k, Vector3(.094, .032, .313) * k, .015 * k, Color.WHITE, face, 1.5)
		for side: float in [-1., 1.]:
			g.form(anchor + face * Vector3(-.31, 0., .062 + .098 * side) * k,
					Vector3(.335, .032, .085) * k, .015 * k, Color.WHITE, face * Basis(Vector3.UP, -.757 * side), 1.5)
	enter_mesh = g.painted()
	return enter_mesh

static var mount_mesh: ArrayMesh
static func terminal_mount() -> ArrayMesh:
	if mount_mesh: return mount_mesh
	var g = new()
	g.form(Vector3(0., -.366, 0.), Vector3(.872, .121, .336), .057, INK)
	g.form(Vector3(0., -.347, 0.), Vector3(.89, .044, .338), .021, ICE, Basis.IDENTITY, 1.16)
	for side: float in [-1., 1.]:
		g.form(Vector3(.386 * side, -.161, 0.), Vector3(.137, .454, .24), .064, SHELL)
		g.form(Vector3(.386 * side, -.143, .122), Vector3(.087, .212, .017), .008, INK)
		for row in 3:
			g.form(Vector3(.386 * side, -.201 + row * .058, .132),
					Vector3(.061, .024, .012), .005, ICE, Basis.IDENTITY, 1.19)
	mount_mesh = g.painted()
	return mount_mesh
