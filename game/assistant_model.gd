extends RefCounted
## Use the same sculpt for the roster, casts, and melee summons. The eyes,
## side fins and tail are articulated in the shader in this single surface.
const PARTS=preload("res://hand_props.gd")
const FINISH=preload("res://hero_finish.gdshader")
static var bodies:Dictionary={}
static func paint()->ShaderMaterial:
	var material:=ShaderMaterial.new()
	material.shader=FINISH
	material.set_shader_parameter("style",0)
	material.set_shader_parameter("blossom",preload("res://companions/openai.svg"))
	material.set_shader_parameter("spark",preload("res://companions/claude.svg"))
	return material

static func make(tint:Color)->ArrayMesh:
	var aqua:=tint.g>tint.r
	if bodies.has(aqua):return bodies[aqua]
	var shell:=Color("09e6d1") if aqua else Color("ff7a26")
	var pale:=Color("befffa") if aqua else Color("ffde8c")
	var edge:=Color("146c90") if aqua else Color("a83528")
	var trim:=Color("102441") if aqua else Color("452238")
	var g:=PARTS.new()
	var id:=Basis.IDENTITY
	g.form(Vector3.ZERO,Vector3(.625,.533,.416),.107,shell,id,.42)
	g.form(Vector3(0,0,-.165),Vector3(.503,.416,.14),.064,edge,id,.25)
	g.form(Vector3(0,0,.151),Vector3(.581,.49,.174),.086,pale,id,.68)
	g.form(Vector3(0,0,.187),Vector3(.546,.452,.15),.074,trim,id,.04,1. if aqua else 2.)
	for s:float in [-1.,1.]:
		g.form(Vector3(s*.126,-.046,.268),Vector3(.058,.104,.036),.017,Color.WHITE,id,1.8,3.)
		g.form(Vector3(s*.164,-.112,.268),Vector3(.063,.016,.017),.007,shell,id,.76)
		g.form(Vector3(s*.025,-.131,.269),Vector3(.061,.023,.021),.01,pale,Basis(Vector3.BACK,s*.35 if aqua else .01),1.35)
		g.form(Vector3(s*.307,.021,-.013),Vector3(.086,.197,.189),.042,edge,id,.21)
		g.form(Vector3(s*.34,.028,-.011),Vector3(.072,.159,.132),.035,pale,id,.88)
		g.form(Vector3(s*.368,-.15,.012),Vector3(.086,.161,.109),.041,shell,Basis(Vector3.BACK,s*.79),.69,4.)
		g.form(Vector3(s*.413,-.195,.026),Vector3(.058,.079,.071),.028,pale,Basis(Vector3.BACK,s*.69),1.08,4.)
	# Continuous, tapering trail. The vertex shader undulates the rings.
	for j in 20:
		for k in 8:
			for offset in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
				var f:float=(j+offset.y)/20.
				var w:=.195*pow(1.-f,1.32)+.009
				var a:float=(k+offset.x)*TAU/8.
				var n:=Vector3(cos(a),0,sin(a))
				g.st.set_normal(n)
				g.st.set_color(Color(shell.lerp(pale,.35+.35*sin(a)).srgb_to_linear(),.27))
				g.st.set_uv(Vector2(5.,f))
				g.st.add_vertex(Vector3(0,-.21-f*.59,-.054-f*.154)+n*w*.57)
	var mesh:=g.bake()
	bodies[aqua]=mesh
	mesh.surface_set_material(0,paint())
	return mesh
