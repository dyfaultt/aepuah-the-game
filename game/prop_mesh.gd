extends RefCounted
## Bake the stationary pieces of a chest or a ghost into one indexed surface.
## Color stores linear pigment and a small per-vertex emission multiplier.
static var cube:=BoxMesh.new().get_mesh_arrays()
static var paint: ShaderMaterial
var st:=SurfaceTool.new()
func _init():
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func box(at:Vector3,size:Vector3,c:Color,glow:=0.,rotation:=Basis.IDENTITY):
	var points:PackedVector3Array=cube[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=cube[Mesh.ARRAY_NORMAL]
	var indices:PackedInt32Array=cube[Mesh.ARRAY_INDEX]
	st.set_color(Color(c.srgb_to_linear(),glow*.25))
	for i in indices:
		st.set_normal(rotation*normals[i])
		st.add_vertex(at+rotation*(size*points[i]))

func bake()->ArrayMesh:
	if paint==null:
		paint=ShaderMaterial.new()
		paint.shader=Shader.new()
		paint.shader.code="""shader_type spatial;
		void fragment(){
			ALBEDO=COLOR.rgb;
			EMISSION=COLOR.rgb*COLOR.a*4.;
		}"""
	st.set_material(paint)
	st.index()
	return st.commit()

const LOOT=preload("res://loot.gd")
static func heal_pad(tier:int)->ArrayMesh:
	var p=new()
	var rim=LOOT.INK[tier]
	for i in 2:
		var rot=Basis(Vector3.UP,i*PI*.25)
		p.box(Vector3(0,.06,0),Vector3(1.05,.12,1.05),Color("162446"),0.,rot)
		p.box(Vector3(0,.135,0),Vector3(.99,.05,.99),rim,1.1,rot)
		p.box(Vector3(0,.19,0),Vector3(.91,.08,.91),Color("17605d"),0.,rot)
		p.box(Vector3(0,.24,0),Vector3(.22,.03,.8),Color("82ffce"),1.2,Basis(Vector3.UP,i*PI*.5))
	return p.bake()

static func shrooms()->ArrayMesh:
	var p=new()
	for i in 3:
		var pos=[Vector3(.29,-.10,-.04),Vector3(-.27,-.13,.09),Vector3(0,.03,0)][i]
		var r=[.56,.51,.92][i]
		var rot=Basis(Vector3.BACK,[-.28,.36,.12][i])
		var cap=[Color("ff9b33"),Color("ab60ff"),Color("ff2255")][i]
		p.box(pos-rot.y*.16*r,Vector3(.22,.42,.21)*r,Color("ffebc4"),.36,rot)
		p.box(pos+rot.y*.08*r,Vector3(.67,.2,.53)*r,cap,.48,rot)
		p.box(pos+rot.y*.24*r,Vector3(.48,.14,.39)*r,cap,.48,rot)
		for j in 5:
			var ang=TAU*j/5.
			p.box(pos+rot*Vector3(.29*cos(ang),.17,.23*sin(ang))*r,Vector3.ONE*.11*r,Color.WHITE,.89,rot)
	return p.bake()

const TREASURE=preload("res://treasure.gd")
static func chest(_tier:int) -> Array:
	return TREASURE.pieces()

static func ghost(color:Color) -> ArrayMesh:
	return preload("res://assistant_model.gd").make(color)

static func registrar()->ArrayMesh:
	var n=new()
	var navy:=Color("2a2346")
	var red:=Color("ff1837")
	var ivory:=Color("fff5e2")
	var brass:=Color("ffb83d")
	n.box(Vector3.ZERO,Vector3(1.55,1.7,.84),navy)
	n.box(Vector3(0,.26,.42),Vector3(1.38,.69,.12),Color("140c2f"))
	for side in [-1.,1.]:
		n.box(Vector3(side*.34,.28,.5),Vector3(.45,.15,.09),red,2.6,Basis(Vector3.BACK,.34*side))
		n.box(Vector3(side*.22,-.35,.46),Vector3(.47,.4,.09),ivory,0.,Basis(Vector3.BACK,-.6*side))
		for k in 4:
			var at:=Vector3(side*(.99+k*.36),.04+k*.21,.02)
			var turn:=Basis(Vector3.BACK,-side*(.28+.13*k))
			n.box(at,Vector3(.66,.96-k*.1,.13),ivory,0.,turn)
			n.box(at+turn*Vector3(0,.13,.078),Vector3(.45,.146,.022),red,.3,turn)
			for yy in 3:
				n.box(at+turn*Vector3(0,.01-.07*yy,.078),Vector3(.44,.035,.025),navy,0.,turn)
	n.box(Vector3(0,.95,0),Vector3(1.96,.135,1.63),navy,0.,Basis(Vector3.UP,.32))
	n.box(Vector3(0,.85,0),Vector3(1.66,.07,.97),brass,.4)
	n.box(Vector3(0,-.72,.57),Vector3(.21,.94,.123),red,.22)
	n.box(Vector3(0,-.31,.57),Vector3(.28,.28,.162),red,.35,Basis(Vector3.BACK,.78))
	n.box(Vector3(.74,.56,.7),Vector3(.067,.89,.067),brass,.7)
	return n.bake()
