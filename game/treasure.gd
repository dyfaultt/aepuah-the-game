extends RefCounted
## A single indexed shell and lid shared by the whole neighborhood.
## Each foil strip, latch stud and stave is part of one of the two surfaces.
const GOLD=Color("fdaa12")
const LEMON=Color("ffe166")
const BRASS=Color("aa500f")
const RUSSET=Color("58232b")
const INK=Color("250f23")
const ROSE=Color("a12c49")
const WINE=Color("671830")
const CHERRY=Color("89233f")
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
static var _body:ArrayMesh
static var _cover:ArrayMesh
static var _metal:ShaderMaterial
static var _marks:Dictionary
static var _unit=BoxMesh.new().get_mesh_arrays()
var st=SurfaceTool.new()

func _init():
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func ink(c:Color,foil:float):
	st.set_color(Color(c.srgb_to_linear(),foil))

func box(at:Vector3,size:Vector3,c:Color,foil:=0.,b:=Basis.IDENTITY):
	var pts:PackedVector3Array=_unit[Mesh.ARRAY_VERTEX]
	var ns:PackedVector3Array=_unit[Mesh.ARRAY_NORMAL]
	var ids:PackedInt32Array=_unit[Mesh.ARRAY_INDEX]
	ink(c,foil)
	for i in ids:
		st.set_normal(b*ns[i])
		st.add_vertex(at+b*(size*pts[i]))

func patch(a:Vector3,b:Vector3,c:Vector3,d:Vector3,normal:Vector3,tone:Color,foil:=0.):
	ink(tone,foil)
	st.set_normal(normal)
	for point in [a,b,c,a,c,d]:st.add_vertex(point)

# Low chamfered octagons. One primitive for rivets, coin faces and lock.
func rivet(origin:Vector3,r:float,out:Vector3,face=LEMON,sides:=7,base=BRASS):
	var a=U.cross(out).normalized() if absf(out.y)<.9 else X
	var b=out.cross(a)
	var prev=a*r
	for i in sides:
		var angle=TAU*(i+1)/sides
		var edge=(cos(angle)*a+sin(angle)*b)*r
		var row=origin+out*r*.34
		var outer=row+edge*.76
		var old=row+prev*.76
		patch(origin+prev,origin+edge,outer,old,((prev+edge).normalized()+out*.74).normalized(),base,.56)
		ink(face,.64)
		st.set_normal(out)
		for v in [row,old,outer]:st.add_vertex(v)
		prev=edge

func bake()->ArrayMesh:
	if _metal==null:
		_metal=ShaderMaterial.new()
		_metal.shader=preload("res://treasure_finish.gdshader")
	st.set_material(_metal)
	st.index()
	return st.commit()

func base()->ArrayMesh:
	# Pickups sit at .11 above the lane. Recess the plinth into the
	# varied paving and lawn heights so no gap opens under the corners.
	box(-U*.064,Vector3(1.23,.188,.797),INK)
	box(-U*.011,Vector3(1.25,.045,.814),RUSSET)
	box(U*.304,Vector3(1.21,.515,.76),INK)
	for k in 4:
		var y=.12+.119*k
		var wood=[WINE,CHERRY,ROSE,CHERRY][k]
		for sign_ in [-1.,1.]:
			box(Vector3(0,y,sign_*.38),Vector3(1.23,.113,.036),wood)
			box(Vector3(sign_*.606,y,0),Vector3(.034,.113,.778),wood.darkened(.14))
			box(Vector3(0,y+.052,sign_*.399),Vector3(1.23,.007,.003),wood.lightened(.125))
	# Milled bottom rail and top rim with a bright inner edge.
	for y in [.067,.564]:
		box(U*y,Vector3(1.274,.09,.828),GOLD,.52)
		box(U*(y-.046),Vector3(1.281,.021,.839),BRASS,.43)
		box(U*(y+.04),Vector3(1.28,.014,.84),LEMON,.63)
	for side in [-1.,1.]:
		for sign_ in [-1.,1.]:
			var arm=Vector3(side*.544,.311,sign_*.412)
			box(arm,Vector3(.106,.602,.041),GOLD,.58)
			box(arm-X*side*.047,Vector3(.012,.591,.043),LEMON,.68)
			box(arm+X*side*.048,Vector3(.011,.591,.044),BRASS,.52)
			var brace=Vector3(side*.633,.312,sign_*.373)
			box(brace,Vector3(.024,.593,.101),GOLD,.56)
			for y in [.132,.485]:
				rivet(Vector3(arm.x,y,sign_*.435),.028,Z*sign_)
				rivet(Vector3(side*.645,y,sign_*.373),.025,X*side)
			box(Vector3(arm.x,-.028,sign_*.365),Vector3(.173,.265,.157),BRASS,.49)
			box(Vector3(arm.x,.092,sign_*.365),Vector3(.173,.018,.158),GOLD,.62)
		# Side lifting handles
		box(Vector3(side*.636,.34,0),Vector3(.042,.13,.244),RUSSET,.28)
		box(Vector3(side*.671,.292,0),Vector3(.038,.031,.217),BRASS,.54)
		for v in [-.1,.1]:box(Vector3(side*.667,.342,v),Vector3(.046,.12,.033),GOLD,.56)
	# Escutcheon and working hinge.
	box(Vector3(0,.481,.431),Vector3(.284,.25,.068),BRASS,.54)
	box(Vector3(0,.497,.445),Vector3(.245,.233,.061),GOLD,.57)
	box(Vector3(0,.578,.482),Vector3(.251,.036,.03),LEMON,.72)
	rivet(Vector3(0,.503,.477),.044,Z,INK,10,BRASS)
	box(Vector3(0,.461,.491),Vector3(.033,.059,.013),INK)
	for x in [-.096,.096]:rivet(Vector3(x,.424,.476),.013,Z)
	box(U*.607,Vector3(1.12,.023,.682),BRASS,.31)
	for i in 12:
		var x=-.426+float(i%4)*.275+.041*cos(i*6.4)
		var z=-.19+float(i/4)*.204
		rivet(Vector3(x,.606,z),.086+.013*sin(i*2.71),U,GOLD if i%2==0 else LEMON,8,GOLD)
	return bake()

func cover()->ArrayMesh:
	var mid=Vector3(0,.043,.4)
	box(U*.027+Z*.4,Vector3(1.246,.061,.792),RUSSET)
	box(U*.012+Z*.4,Vector3(1.15,.047,.72),INK)
	for j in 9:
		var a=PI*j/9.
		var b=PI*(j+1)/9.
		var v=Z*cos(a)*.399+U*sin(a)*.304
		var w=Z*cos(b)*.399+U*sin(b)*.304
		var normal=(U*(v.z-w.z)+Z*(w.y-v.y)).normalized()
		var rot=Basis(X,normal,X.cross(normal))
		var center=mid+(v+w)*.5
		var chord=v.distance_to(w)
		var wood=[ROSE,CHERRY,WINE,CHERRY][j%4]
		box(center,Vector3(1.216,.035,chord-.004),wood,0.,rot)
		for side in [-1.,1.]:
			var x=X*side
			var rail=center+x*.548+normal*.01
			box(rail,Vector3(.116,.056,chord+.012),GOLD,.6,rot)
			box(rail-x*.05+normal*.028,Vector3(.013,.005,chord+.011),LEMON,.73,rot)
			if j%3==1:rivet(rail+normal*.031,.023,normal)
			var cap=mid+x*.612
			patch(cap,cap+v,cap+w,cap,x,wood)
			patch(cap+x*.005+v*.825,cap+x*.005+v,cap+x*.005+w,cap+x*.005+w*.825,x,GOLD,.57)
	for end in [-1.,1.]:
		box(mid+Z*end*.4,Vector3(1.27,.085,.05),GOLD,.58)
		box(mid-U*.046+Z*end*.4,Vector3(1.274,.014,.055),LEMON,.66)
		box(mid+X*end*.593-U*.026,Vector3(.071,.058,.828),GOLD,.58)
	return bake()

static func marker(style:int)->QuadMesh:
	if _marks.has(style):return _marks[style]
	var plane=QuadMesh.new()
	var m=ShaderMaterial.new()
	m.shader=preload("res://treasure_aura.gdshader")
	m.set_shader_parameter("state",style)
	m.set_shader_parameter("powers",preload("res://art/powers.svg"))
	m.render_priority=1
	plane.size=Vector2(2.75,2.5)
	plane.material=m
	_marks[style]=plane
	return plane

static func pieces()->Array:
	if _body==null:
		_body=new().base()
		_cover=new().cover()
	return [_body,_cover,marker(0)]
