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

const INK := Color("11152d")
const SHELL := Color("32385c")
const ICE := Color("59eaff")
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
