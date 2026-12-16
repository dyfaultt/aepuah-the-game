extends RefCounted
## Each weight shares one indexed mesh. Lathed profiles keep both silhouettes
## readable, from the small six-sided bells to the stacked bumper plates.
const CHARCOAL := Color("212138")
const EDGE := Color("101328")
const RUBBER := Color("414365")
const STEEL := Color("b7c8e3")
const SHINY := Color("f4faff")
const ORANGE := Color("fc6125")
const GOLD := Color("ffbe34")
static var _bar: ArrayMesh
static var _bell: ArrayMesh

static func weight(parent:Node3D, long_bar:bool)->MeshInstance3D:
	if long_bar and _bar==null:_bar=_build(true)
	if not long_bar and _bell==null:_bell=_build(false)
	var obj:=MeshInstance3D.new()
	obj.name="SquatBar" if long_bar else "Dumbbell"
	obj.mesh=_bar if long_bar else _bell
	parent.add_child(obj)
	return obj

static func _build(long_bar:bool)->ArrayMesh:
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shaft:float=1.12 if long_bar else .224
	var grip:float=.026 if long_bar else .020
	_span(tool,1.,-shaft,grip,shaft,grip,12,STEEL)
	for s in [-1.,1.]:
		if long_bar:
			# Gold collar, matte grip, titanium shaft.
			for offset in [.20,.26,.52,.55]:
				_span(tool,s,offset,.028,offset+.018,.028,12,CHARCOAL)
			_ring(tool,s,.63,.054,.14,12,STEEL,CHARCOAL)
			_ring(tool,s,.721,.075,.07,12,GOLD,ORANGE)
			_ring(tool,s,.82,.342,.148,20,RUBBER,EDGE)
			_ring(tool,s,.82,.344,.046,20,ORANGE,GOLD)
			_ring(tool,s,.939,.294,.094,20,CHARCOAL,STEEL)
			_ring(tool,s,.991,.237,.025,20,ORANGE,GOLD)
			_ring(tool,s,1.01,.200,.029,20,EDGE,RUBBER)
			_ring(tool,s,1.038,.092,.062,16,GOLD,ORANGE)
			_ring(tool,s,1.087,.052,.068,12,STEEL,SHINY)
			# Three bright bolt heads on the exposed face.
			for j in 3:
				var a:=TAU*j/3.
				var pin:=Vector3(0,.15*cos(a),.15*sin(a))
				_ring(tool,s,1.026,.018,.014,6,STEEL,SHINY,pin)
		else:
			_ring(tool,s,.084,.045,.026,10,ORANGE,GOLD)
			_ring(tool,s,.153,.156,.121,6,CHARCOAL,RUBBER)
			_ring(tool,s,.151,.158,.038,6,ORANGE,GOLD)
			_ring(tool,s,.215,.109,.016,6,EDGE,ORANGE)
			_ring(tool,s,.222,.074,.016,6,GOLD,ORANGE)
			_ring(tool,s,.236,.036,.024,6,EDGE,STEEL)
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.metallic=.22
	material.roughness=.43
	tool.set_material(material)
	tool.index()
	return tool.commit()

static func _ring(st:SurfaceTool,s:float,x:float,r:float,width:float,segments:int,wall:Color,trim:Color,offset:=Vector3.ZERO):
	var bevel:=minf(.14*r,.26*width)
	var lo:=x-.5*width
	var hi:=x+.5*width
	_span(st,s,lo,0.,lo,r-bevel,segments,wall,offset)
	_span(st,s,lo,r-bevel,lo+bevel,r,segments,trim,offset)
	_span(st,s,lo+bevel,r,hi-bevel,r,segments,wall,offset)
	_span(st,s,hi-bevel,r,hi,r-bevel,segments,trim,offset)
	_span(st,s,hi,r-bevel,hi,0.,segments,wall,offset)

static func _span(st:SurfaceTool,s:float,a:float,r:float,b:float,q:float,n:int,tint:Color,offset:=Vector3.ZERO):
	if s<0.:
		_span(st,1.,-b,q,-a,r,n,tint,offset)
		return
	st.set_color(tint)
	for i in n:
		var u:=TAU*float(i)/n
		var v:=TAU*float(i+1)/n
		var d:=Vector3(0,cos(u),sin(u))
		var e:=Vector3(0,cos(v),sin(v))
		var normal:Vector3=((d+e).normalized()*(b-a)+Vector3.RIGHT*(r-q)).normalized()
		st.set_normal(normal)
		var l:=offset+Vector3.RIGHT*a
		var h:=offset+Vector3.RIGHT*b
		if q>.0:
			st.add_vertex(l+d*r)
			st.add_vertex(h+d*q)
			st.add_vertex(h+e*q)
		if r>.0:
			st.add_vertex(l+d*r)
			st.add_vertex(h+e*q)
			st.add_vertex(l+e*r)
