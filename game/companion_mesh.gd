extends RefCounted
## Each moving part is a single indexed surface, shared by every pet of its kind.
## Local forward is -Z. Profiles run from nose to tail in (z, radius, y) space.
const WHITE:=Color("fff6dc")
const INK:=Color("16122a")
const PINK:=Color("ff7493")
const TOFFEE:=Color("e89838")
const CHESTNUT:=Color("994124")
const SLATE:=Color("42476b")
const TEAL:=Color("34f3cf")
const OCEAN:=Color("299ad4")
const NAVY:=Color("17478b")
const ICE:=Color("60e7ff")
const ROUND:=[[-1.,0.],[-.78,.65],[-.39,.94],[.25,1.],[.78,.68],[1.,0.]]
const POINT:=[[-1.,0.],[.45,1.],[.82,.91],[1.,0.]]
const DOWN:=Basis(Vector3.RIGHT,PI*.5)
static var cache:={}
static var material:StandardMaterial3D
var tool:=SurfaceTool.new()

static func rig(id:String)->Dictionary:
	if not cache.has(id):
		var builder=new()
		cache[id]=builder._shark() if id=="shark" else builder._pet(id=="leia")
	return cache[id]

func _init():
	if not material:
		material=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.vertex_color_is_srgb=true
		material.roughness=.74
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)

func _finish()->ArrayMesh:
	tool.set_material(material)
	tool.index()
	var mesh:=tool.commit()
	tool.clear()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	return mesh

func _tri(a:Vector3,b:Vector3,c:Vector3):
	var n:=(c-a).cross(b-a)
	if n.length_squared()<1.e-16:return
	tool.set_normal(n.normalized())
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)

func _shape(p:Vector3,r:Vector3,tint:Color,turn:=Basis.IDENTITY,profile:=ROUND,count:=8,belly:=Color.TRANSPARENT):
	var prev:=PackedVector3Array()
	for row in profile:
		var ring:=PackedVector3Array()
		var lift:float=row[2] if row.size()>2 else 0.
		for i in count:
			var u:=TAU*i/count
			var v:=Vector3(cos(u)*row[1],sin(u)*row[1]+lift,row[0])
			ring.append(p+turn*(r*v))
		if not prev.is_empty():
			for i in count:
				var j:=(i+1)%count
				tool.set_color(belly if belly.a>0. and sin(TAU*(i+.5)/count)<-.3 else tint)
				_tri(prev[i],ring[i],ring[j])
				_tri(prev[i],ring[j],prev[j])
		prev=ring

func _eyes(side:float,center:Vector3,angle:float,iris:Color):
	var yaw:=Basis(Vector3.UP,-side*angle)
	_shape(center,Vector3(.053,.061,.038),INK,yaw)
	_shape(center+yaw*Vector3(0,-.006,-.008),Vector3(.043,.047,.038),iris,yaw)
	_shape(center+yaw*Vector3(0,.004,-.025),Vector3(.03,.041,.029),INK,yaw)
	_shape(center+yaw*Vector3(-.014,.027,-.047),Vector3.ONE*.014,Color.WHITE)

func _pet(cat:bool)->Dictionary:
	var parts:={}
	var coat:=SLATE if cat else TOFFEE
	var trim:=TEAL if cat else Color("fc4842")
	_shape(Vector3.ZERO,Vector3(.205,.219,.443),coat,Basis.IDENTITY,
		[[-1.,0.,.14],[-.77,1.,.08],[-.36,1.08],[.37,.86],[.75,.96],[1.,0.]],10)
	_shape(Vector3(0,.08,-.298),Vector3(.214,.24,.185),WHITE)
	_shape(Vector3(0,.185,-.295),Vector3(.236,.19,.055),trim,DOWN)
	_shape(Vector3(0,.133,-.492),Vector3(.05,.061,.019),Color("ffc429"))
	parts.body=_finish()

	# Oversized cheeks, inset ears on the cat and floppy chestnut ears on the dog.
	_shape(Vector3.ZERO,Vector3(.271,.252,.242),coat,Basis.IDENTITY,ROUND,12)
	for s in [-1.,1.]:
		var bank:=Basis(Vector3.BACK,-s*.38)
		if cat:
			_shape(Vector3(s*.175,.188,.007),Vector3(.128,.083,.173),SLATE,bank*DOWN,POINT)
			_shape(Vector3(s*.184,.215,-.031),Vector3(.084,.066,.124),PINK,bank*DOWN,POINT)
			for k in 2:
				var whisker:=Basis(Vector3.BACK,(k-.5)*s*.37)
				_shape(Vector3(s*.206,-.098+k*.041,-.207),Vector3(.167,.008,.009),WHITE,whisker)
			_shape(Vector3(s*.233,.011,.063),Vector3(.058,.074,.031),INK,bank)
		else:
			_shape(Vector3(s*.242,.019,.054),Vector3(.095,.146,.222),CHESTNUT,
				Basis(Vector3.BACK,s*.36)*Basis(Vector3.RIGHT,1.25))
			_shape(Vector3(s*.126,.147,-.149),Vector3(.056,.023,.033),WHITE,bank)
		_eyes(s,Vector3(.124*s,.039,-.19),.47,TEAL if cat else CHESTNUT)
		_shape(Vector3(s*.061,-.078,-.194),Vector3(.107,.082,.082 if cat else .136),WHITE)
	_shape(Vector3(0,-.034,-.266 if cat else -.318),Vector3(.052,.039,.035),PINK if cat else INK)
	if not cat:_shape(Vector3(0,.063,-.218),Vector3(.052,.151,.029),WHITE)
	parts.head=_finish()
	_shape(Vector3(0,-.018,-.088),Vector3(.117,.055,.121),WHITE)
	_shape(Vector3(0,.015,-.141),Vector3(.063,.025,.108),PINK)
	parts.jaw=_finish()

	_shape(Vector3(0,-.085,0),Vector3(.081,.159,.099),coat)
	parts.leg=_finish()
	_shape(Vector3(0,-.078,0),Vector3(.058,.133,.066),coat)
	_shape(Vector3(0,-.173,-.034),Vector3(.076,.063,.112),WHITE)
	parts.paw=_finish()
	var r:=.05 if cat else .073
	_shape(Vector3(0,0,.116),Vector3(r,r,.177),coat)
	parts.tail=_finish()
	_shape(Vector3(0,0,.088),Vector3(r,r,.165),coat)
	_shape(Vector3(0,0,.236),Vector3(r,r,.113),WHITE)
	parts.tip=_finish()
	if not cat:
		# A frost-blue mantle with a snowflake badge, colored from both sides.
		_shape(Vector3(0,.025,.27),Vector3(.315,.043,.391),ICE,Basis.IDENTITY,
			[[-1.,0.],[-.77,.6],[.67,1.],[1.,0.]],10,Color("1467c1"))
		for side in [-1.,1.]:
			_shape(Vector3(side*.189,.047,.359),Vector3(.045,.018,.226),WHITE,
				Basis(Vector3.UP,side*.42),POINT,6)
		_shape(Vector3(0,.065,.32),Vector3(.147,.152,.02),Color("2152ad"),DOWN,ROUND,6)
		for k in 3:
			_shape(Vector3(0,.086,.32),Vector3(.021,.01,.129),Color.WHITE,Basis(Vector3.UP,k*PI/3.))
		parts.mantle=_finish()
	return parts

func _shark()->Dictionary:
	var parts:={}
	# White underside and an asymmetric dorsal fin swept back from the shoulders.
	_shape(Vector3(0,0,.057),Vector3(.247,.264,.583),OCEAN,Basis.IDENTITY,
		[[-1.,0.],[-.86,.73],[-.54,1.],[-.23,1.],[.27,.86],[.84,.34],[1.,0.]],12,WHITE)
	_shape(Vector3(0,.311,.106),Vector3(.052,.158,.221),NAVY,Basis(Vector3.RIGHT,2.03),POINT)
	_shape(Vector3(0,.327,.096),Vector3(.057,.086,.04),ICE,Basis(Vector3.RIGHT,.44))
	for s in [-1.,1.]:
		for j in 3:
			_shape(Vector3(s*(.245-.004*j),.02,-.141+.051*j),Vector3(.012,.086,.016),NAVY,Basis(Vector3.RIGHT,.29))
	parts.body=_finish()

	_shape(Vector3(0,.047,-.156),Vector3(.252,.201,.321),OCEAN,Basis.IDENTITY,
		[[-1.,0.],[-.85,.66],[-.3,.98],[.4,1.],[1.,0.]],12,WHITE)
	_shape(Vector3(0,-.075,-.195),Vector3(.216,.078,.217),Color("601239"))
	for s in [-1.,1.]:
		_eyes(s,Vector3(s*.201,.082,-.291),.96,Color("ffb32b"))
		for j in 3:
			var x:float=s*(.035+.066*j)
			var z:float=-.403+.022*j*j
			_shape(Vector3(x,-.072,z),Vector3(.036,.03,.065),Color.WHITE,Basis(Vector3.RIGHT,-PI*.5),POINT,5)
	parts.head=_finish()
	_shape(Vector3(0,-.024,-.195),Vector3(.206,.083,.235),WHITE)
	_shape(Vector3(0,.004,-.195),Vector3(.173,.061,.2),PINK)
	parts.jaw=_finish()
	_shape(Vector3(0,0,.075),Vector3(.088,.102,.191),OCEAN,Basis.IDENTITY,ROUND,8,WHITE)
	parts.tail=_finish()
	for s in [-1.,1.]:
		_shape(Vector3(0,.099*s,.055),Vector3(.053,.091,.212 if s>0 else .15),NAVY,
			Basis(Vector3.RIGHT,2.06*s),POINT)
	parts.tip=_finish()
	_shape(Vector3(0,0,-.126),Vector3(.114,.047,.251),NAVY,Basis.IDENTITY,POINT,8,WHITE)
	parts.fin=_finish()
	return parts
