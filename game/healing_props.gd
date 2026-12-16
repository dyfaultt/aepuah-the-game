extends "res://prop_mesh.gd"
## Rotating pad props, one shared surface per item for the whole arena.
const NAVY:=Color("281b48")
const MILK:=Color("fff7d9")
const CYAN:=Color("37faff")
const LIME:=Color("8bff5e")
const ROSE:=Color("ff3264")
const CORAL:=Color("f94725")
const GOLD:=Color("ffa834")

func tube(at:Vector3,width:float,h:float,c:Color,basis:=Basis.IDENTITY,glow:=0.,top:=1.):
	var cylinder:=CylinderMesh.new()
	cylinder.radial_segments=16
	cylinder.rings=0
	cylinder.height=h
	cylinder.top_radius=width*.5*top
	cylinder.bottom_radius=width*.5
	var mesh:=cylinder.get_mesh_arrays()
	var vertices:PackedVector3Array=mesh[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=mesh[Mesh.ARRAY_NORMAL]
	st.set_color(Color(c.srgb_to_linear(),glow*.25))
	for i in mesh[Mesh.ARRAY_INDEX]:
		st.set_normal(basis*normals[i])
		st.add_vertex(at+basis*vertices[i])

func treats(quantity:int):
	# Keep the number of visible sticks in sync with a partial pickup.
	for side in ([-1.,1.] if quantity==2 else [0.]):
		var tilt:=Basis(Vector3.BACK,.19*side)
		var base:=Vector3(side*.14,.175,0)
		tube(base,.133,.39,Color("ab3825"),tilt)
		for i in 3:tube(base+tilt.y*(.064+.048*i),.136,.016,GOLD,tilt,.12)
		tube(base+tilt.y*.195,.128,.016,Color("ff8651"),tilt,.15)
	box(Vector3(0,-.052,0),Vector3(.521,.494,.228),CORAL,.18)
	for edge in [-1.,1.]:
		box(Vector3(0,-.052+edge*.235,0),Vector3(.56,.046,.234),GOLD,.42)
		box(Vector3(0,-.052+edge*.186,0),Vector3(.535,.026,.236),MILK,.22)
		var center:=Vector3(0.,-.05,.119*edge)
		var face:=Basis(Vector3.RIGHT,PI*.5)
		var angle:=Basis(Vector3.BACK,.28)
		tube(center,.324,.028,NAVY,face)
		box(center+Vector3.BACK*.019*edge,Vector3(.30,.068,.025),MILK,.25,angle)
		for sx in [-1.,1.]:
			for sy in [-1.,1.]:
				tube(center+angle*Vector3(.135*sx,.04*sy,.020*edge),.092,.032,MILK,face,.25)

func joint():
	var tilt:=Basis(Vector3.BACK,-.98)
	tube(tilt.y*.029,.126,.598,MILK,tilt,.28,1.36)
	tube(tilt.y*(-.32),.117,.123,GOLD,tilt,.23,1.09)
	tube(tilt.y*(-.209),.139,.056,Color("1b905b"),tilt,.15)
	tube(tilt.y*(-.198),.14,.015,LIME,tilt,.54)
	tube(tilt.y*.33,.178,.043,CORAL,tilt,1.4)
	tube(tilt.y*.352,.176,.027,Color("ffc63f"),tilt,1.65,.75)
	tube(tilt.y*.374,.123,.027,Color("715c69"),tilt,.25,.75)
	for i in 3:
		var at:=Vector3(.324+.043*sin(i*3.4+1.),.297+.073*i,.011)
		box(at,Vector3.ONE*(.037-.004*i),MILK,.6,Basis(Vector3.BACK,.69+.28*i))
	for side in [-1.,1.]:
		var c:=Vector3(.021,.018,.078*side)
		for i in range(-2,3):
			var leaf:=Basis(Vector3.BACK,.5*i)
			box(c+leaf.y*(.081-.018*abs(i)),Vector3(.039,.171-.034*abs(i),.029),Color("18b370"),.27,leaf)

func protein():
	tube(Vector3(0,-.05,0),.508,.47,NAVY)
	tube(Vector3(0,.217,0),.508,.069,NAVY,Basis.IDENTITY,0.,.8)
	tube(Vector3(0,.292,0),.441,.086,Color("6752be"),Basis.IDENTITY,.24)
	tube(Vector3(0,.32,0),.437,.028,CYAN,Basis.IDENTITY,.36)
	tube(Vector3(0,-.048,0),.515,.338,Color("774aff"),Basis.IDENTITY,.18)
	for edge in [-1.,1.]:
		var stripe:=Basis(Vector3.BACK,.099)
		tube(Vector3(0,-.046+.151*edge,0),.52,.036,ROSE,stripe,.35)
		tube(Vector3(0,-.046+.116*edge,0),.522,.014,CYAN,stripe,.5)
		var c:=Vector3(0.,-.05,edge*.26)
		box(c,Vector3(.23,.038,.035),MILK,.45,stripe)
		for x in [-1.,1.]:
			box(c+stripe.x*x*.111,Vector3(.056,.162,.044),MILK,.27,stripe)
			box(c+stripe.x*x*.155,Vector3(.022,.105,.035),GOLD,.36,stripe)

static func make(id:String,quantity:=2)->ArrayMesh:
	var item=new()
	match id:
		"pupperonies":item.treats(quantity)
		"joint":item.joint()
		"protein":item.protein()
	return item.bake()
