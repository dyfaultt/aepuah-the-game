extends RefCounted
## The regular rookie skin hides the individual joint meshes. Attach the
## uniform to its animated skeleton so the cap and vest follow rolls and kicks.
const PARTS = preload("res://prop_mesh.gd")
const NAVY := Color("243f73")
const INK := Color("111c35")
const GOLD := Color("ffbf46")
const LIGHT := Color("fff6db")
const SIGNALS := [Color("ff2953"),Color("258fff")]
static var cap: ArrayMesh
static var vest: ArrayMesh
static var jacket: ShaderMaterial

static func dress(model, fx) -> Array:
	if not cap:
		cap = _cap()
		vest = _vest()
		jacket = ShaderMaterial.new()
		jacket.shader = preload("res://patrol_kit.gdshader")
	var skin = model._skin
	skin.display.material_override = jacket
	_attach(skin,model.HEAD,cap)
	var chest := _attach(skin,model.TORSO,vest)
	var lights := []
	for i in 2:
		var at := Vector3((2*i-1)*.203,.553,-.045)
		lights.append(fx.box(chest,at,Vector3(.085,.038,.17),SIGNALS[i],2.4))
	return lights

static func _attach(skin:Skeleton3D, index:int, mesh:ArrayMesh) -> MeshInstance3D:
	var socket := BoneAttachment3D.new()
	skin.add_child(socket)
	socket.bone_name = skin.get_bone_name(index)
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	socket.add_child(piece)
	return piece

# Bake the tapered crown, piping and visor into a single draw.
static func _oval(parts,at:Vector3,size:Vector3,taper:float,col:Color,tilt:=0.):
	var cyl := CylinderMesh.new()
	cyl.radial_segments = 24
	cyl.top_radius = taper
	cyl.bottom_radius = 1.
	cyl.height = 1.
	cyl.rings = 0
	var arrays := cyl.get_mesh_arrays()
	var rot := Basis(Vector3.RIGHT,tilt)
	parts.st.set_color(Color(col.srgb_to_linear(),0.))
	for i in arrays[Mesh.ARRAY_INDEX]:
		parts.st.set_normal(rot*(arrays[Mesh.ARRAY_NORMAL][i]/size).normalized())
		parts.st.add_vertex(at+rot*(arrays[Mesh.ARRAY_VERTEX][i]*size))

static func _badge(parts,at:Vector3):
	parts.box(at,Vector3(.082,.076,.017),GOLD,.36)
	parts.box(at-Vector3.UP*.022,Vector3(.058,.058,.017),GOLD,.36,Basis(Vector3.BACK,PI*.25))
	parts.box(at+Vector3.FORWARD*.012,Vector3(.039,.039,.008),INK,0.,Basis(Vector3.BACK,PI*.25))
	parts.box(at+Vector3.FORWARD*.018,Vector3(.017,.026,.005),LIGHT,.55)

static func _cap() -> ArrayMesh:
	var p := PARTS.new()
	_oval(p,Vector3(0,.261,-.157),Vector3(.193,.022,.146),1.,INK,-.055)
	_oval(p,Vector3(0,.294,0),Vector3(.185,.078,.178),1.02,INK)
	_oval(p,Vector3(0,.289,0),Vector3(.189,.018,.181),1.02,GOLD)
	_oval(p,Vector3(0,.355,0),Vector3(.185,.085,.177),1.24,NAVY,.09)
	_oval(p,Vector3(0,.407,0),Vector3(.229,.026,.219),.93,INK,.09)
	_badge(p,Vector3(0,.359,-.205))
	return p.bake()

static func _vest() -> ArrayMesh:
	var p := PARTS.new()
	for s in [-1.,1.]:
		p.box(Vector3(0,.29,s*.144),Vector3(.365,.285,.057),INK)
		p.box(Vector3(s*.135,.318,0),Vector3(.068,.391,.304),Color("192e56"))
		p.box(Vector3(s*.203,.521,-.045),Vector3(.094,.034,.179),GOLD,.11)
		p.box(Vector3(s*.105,.21,-.174),Vector3(.133,.1,.038),NAVY)
		p.box(Vector3(s*.105,.246,-.196),Vector3(.138,.034,.008),Color("405c8c"))
		p.box(Vector3(s*.196,.018,0),Vector3(.099,.122,.183),INK)
		p.box(Vector3(s*.196,.035,-.091),Vector3(.104,.035,.016),NAVY)
	p.box(Vector3(0,.033,-.159),Vector3(.381,.073,.038),INK)
	p.box(Vector3(0,.033,-.183),Vector3(.098,.068,.019),GOLD,.22)
	p.box(Vector3(0,.033,-.194),Vector3(.052,.038,.009),INK)
	_badge(p,Vector3(-.105,.36,-.179))
	p.box(Vector3(.105,.362,-.174),Vector3(.109,.027,.019),GOLD,.25)
	# Five rows of white block letters on each patch, mirrored for the chest.
	var letters := [[7,5,7,4,4],[7,5,5,5,7],[4,4,4,4,7],[7,2,2,2,7],[7,4,4,4,7],[7,4,7,4,7]]
	for side in [-1.,1.]:
		var unit := .0135 if side>0 else .008
		var center := Vector3(0,.33 if side>0 else .203,side*(.178 if side>0 else .198))
		p.box(center,Vector3(25.,7.,.4)*unit,Color("0b142b"))
		for letter in 6:
			for y in 5:
				for x in 3:
					if letters[letter][y] & (4>>x):
						var pixel := Vector3(side*(letter*4+x-11),2-y,side*.24)
						p.box(center+pixel*unit,Vector3(1.,1.,.12)*unit,LIGHT,.4)
	return p.bake()
