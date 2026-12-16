extends RefCounted
## Shared solid Reaper geometry for the articulated fighter and city apparition.
## All pieces are authored in the source rig's local limb coordinates.
static var _cloth:ShaderMaterial
static var _armor:StandardMaterial3D
static var _edge:StandardMaterial3D
static var _void:StandardMaterial3D
static var _glow:StandardMaterial3D
static var _meshes:Dictionary={}

static func materials():
	if _cloth:return
	_cloth=ShaderMaterial.new()
	_cloth.shader=preload("res://braeden_reaper_cloth.gdshader")
	_armor=paint(Color("10121c"),.38,.54)
	_edge=paint(Color("78748b"),.74,.31)
	_armor.disable_fog=true
	_edge.disable_fog=true
	_void=paint(Color("020305"),0.,1.)
	_void.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_void.disable_fog=true
	_glow=paint(Color("cfb9f8"),.1,.3)
	_glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow.disable_fog=true
	_glow.emission_enabled=true
	_glow.emission=Color("a579e3")
	_glow.emission_energy_multiplier=1.4

static func paint(color:Color,metal:=0.,rough:=.8)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=color
	m.metallic=metal
	m.roughness=rough
	return m

static func mesh(parent:Node3D,shape:Mesh,material:Material,at:=Vector3.ZERO,size:=Vector3.ONE)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.mesh=shape
	node.material_override=material
	node.position=at
	node.scale=size
	parent.add_child(node)
	return node

static func orb(parent:Node3D,at:Vector3,size:Vector3,material:Material)->MeshInstance3D:
	if not _meshes.has("orb"):
		var s:=SphereMesh.new()
		s.radius=1.
		s.height=2.
		s.radial_segments=20
		s.rings=10
		_meshes.orb=s
	return mesh(parent,_meshes.orb,material,at,size)

static func rod(parent:Node3D,a:Vector3,b:Vector3,radius:float,material:Material,tip:=-1.)->MeshInstance3D:
	var c:=CylinderMesh.new()
	c.top_radius=radius if tip<0. else tip
	c.bottom_radius=radius
	c.height=a.distance_to(b)
	c.radial_segments=10
	var n:=mesh(parent,c,material,(a+b)*.5)
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

static func part(index:int)->Node3D:
	materials()
	var node:=Node3D.new()
	node.name="Reaper"+str(index)
	if index==0:
		if not _meshes.has("robe"):_meshes.robe=_robe()
		mesh(node,_meshes.robe,_cloth)
		orb(node,Vector3(0.,.28,-.015),Vector3(.255,.30,.158),_armor)
		# Overlapping rib plates and an acid seal interrupt the black silhouette.
		for row in 3:
			var y:=.37-float(row)*.095
			for side:float in [-1.,1.]:
				rod(node,Vector3(side*.025,y,-.172),Vector3(side*(.205-.025*row),y+.07,-.115),.009,_edge)
		orb(node,Vector3(0.,.40,-.174),Vector3(.020,.037,.012),_glow)
		_collar(node)
		for side:float in [-1.,1.]:
			rod(node,Vector3(side*.11,.04,-.14),Vector3(side*.17,-.28,-.18),.013,_armor,.006)
	elif index==1:
		if not _meshes.has("hood"):_meshes.hood=_hood()
		mesh(node,_meshes.hood,_cloth)
		orb(node,Vector3(0.,.19,-.065),Vector3(.204,.276,.185),_void)
		for side:float in [-1.,1.]:
			var eye:=orb(node,Vector3(side*.082,.235,-.238),Vector3(.061,.015,.016),_glow)
			eye.rotation.z=side*.25
			rod(node,Vector3(side*.155,.33,-.203),Vector3(side*.226,.065,-.196),.007,_edge)
			rod(node,Vector3(side*.226,.065,-.196),Vector3(side*.13,-.094,-.145),.007,_edge,.004)
	elif index in [2,3]:
		var side:=-1. if index==2 else 1.
		orb(node,Vector3(side*.015,-.035,0.),Vector3(.155,.115,.18),_armor)
		orb(node,Vector3(side*.015,-.18,0.),Vector3(.133,.235,.143),_cloth)
		for k in 2:
			rod(node,Vector3(side*(.11+.03*k),.02,-.06+.12*k),Vector3(side*(.20+.02*k),.105+.025*k,-.07+.12*k),.024,_armor,.004)
	elif index in [4,5]:
		orb(node,Vector3(0.,-.15,0.),Vector3(.107,.20,.12),_armor)
		orb(node,Vector3(0.,-.32,-.045),Vector3(.084,.11,.072),_armor)
		for k in 3:
			rod(node,Vector3((k-1)*.046,-.36,-.07),Vector3((k-1)*.052,-.47,-.12),.017,_edge,.001)
		if index==5:
			var weapon:=scythe()
			weapon.position=Vector3(0.,-.33,-.07)
			weapon.rotation=Vector3(-.35,0.,-.18)
			node.add_child(weapon)
	elif index in [6,7,8,9]:
		orb(node,Vector3(0.,-.15,0.),Vector3(.105,.24,.125),_armor)
	else:
		orb(node,Vector3(0.,-.035,-.09),Vector3(.105,.075,.20),_armor)
	return node

static func scythe()->Node3D:
	materials()
	var n:=Node3D.new()
	n.name="Scythe"
	rod(n,Vector3(0.,-1.04,0.),Vector3(0.,1.40,0.),.032,_armor)
	rod(n,Vector3(0.,-1.12,0.),Vector3(0.,-.94,0.),.012,_edge,.035)
	for y:float in [-.2,0.,.2,.9,1.1]:
		rod(n,Vector3(0.,y-.025,0.),Vector3(0.,y+.025,0.),.044,_edge)
	if not _meshes.has("blade"):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 28:
			var a:=float(k)/28.
			var b:=float(k+1)/28.
			var qa:=Vector3(-1.52*a,1.43+.24*sin(a*PI)-.53*a*a,0.)
			var qb:=Vector3(-1.52*b,1.43+.24*sin(b*PI)-.53*b*b,0.)
			var wa:=.22*pow(1.-a,.60)
			var wb:=.22*pow(1.-b,.60)
			for z:float in [-.026,.026]:
				for p:Vector3 in [qa+Vector3(0.,0.,z),qb+Vector3(0.,0.,z),qb+Vector3(0.,-wb,z),qa+Vector3(0.,0.,z),qb+Vector3(0.,-wb,z),qa+Vector3(0.,-wa,z)]:
					st.add_vertex(p)
		st.generate_normals()
		_meshes.blade=st.commit()
	var blade:=mesh(n,_meshes.blade,_armor)
	blade.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	for k in 18:
		var a:=float(k)/18.
		var b:=float(k+1)/18.
		rod(n,Vector3(-1.52*a,1.43+.24*sin(a*PI)-.53*a*a,-.031),Vector3(-1.52*b,1.43+.24*sin(b*PI)-.53*b*b,-.031),.007*(1.-a)+.002,_edge)
	orb(n,Vector3(0.,1.36,0.),Vector3(.046,.067,.043),_edge)
	return n

static func _robe()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var levels:=[Vector3(.50,.22,.15),Vector3(.31,.28,.18),Vector3(0.,.255,.18),Vector3(-.30,.29,.21),Vector3(-.64,.34,.24),Vector3(-.93,.40,.28)]
	for row in levels.size()-1:
		for k in 48:
			var points:Array[Vector3]=[]
			for pair:Vector2i in [Vector2i(row,k),Vector2i(row,k+1),Vector2i(row+1,k+1),Vector2i(row+1,k)]:
				var a:=float(pair.y)/48.*TAU
				var level:Vector3=levels[pair.x]
				var pleat:=1.+.07*cos(a*12.)
				var hem:=.022*sin(a*6.) if pair.x==5 else 0.
				points.append(Vector3(sin(a)*level.y*pleat,level.x+hem,-cos(a)*level.z*pleat))
			for i in [0,2,1,0,3,2]:
				st.set_uv(Vector2(float(k)/48.,float(row)/5.))
				st.add_vertex(points[i])
	st.generate_normals()
	return st.commit()

static func _collar(parent:Node3D):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 28:
		var points:Array[Vector3]=[]
		for id in [k,k+1]:
			var a:=lerpf(.48,TAU-.48,float(id)/28.)
			points.append(Vector3(sin(a)*.28,.35,-cos(a)*.19))
			points.append(Vector3(sin(a)*.22,.56+.07*(1.-cos(a)),-cos(a)*.20))
		for id in [0,1,3,0,3,2]:st.add_vertex(points[id])
	st.generate_normals()
	mesh(parent,st.commit(),_armor)

static func _hood()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:=[Vector3(-.12,.27,.23),Vector3(.02,.30,.27),Vector3(.24,.285,.28),Vector3(.40,.20,.22),Vector3(.51,.018,.04)]
	for row in rings.size()-1:
		for k in 40:
			if row<3 and (k<5 or k>=35):continue
			var points:Array[Vector3]=[]
			for pair:Vector2i in [Vector2i(row,k),Vector2i(row,k+1),Vector2i(row+1,k+1),Vector2i(row+1,k)]:
				var a:=float(pair.y)/40.*TAU
				var r:Vector3=rings[pair.x]
				points.append(Vector3(sin(a)*r.y,r.x,-cos(a)*r.z+.025))
			for i in [0,2,1,0,3,2]:st.add_vertex(points[i])
	st.generate_normals()
	return st.commit()

static func proxy()->Node3D:
	var root:=Node3D.new()
	root.name="ApocalypseReaper"
	var torso:=part(0)
	root.add_child(torso)
	torso.position.y=.956
	var head:=part(1)
	torso.add_child(head)
	head.position=Vector3(0.,.61,-.01)
	for side in 2:
		var s:=float(side*2-1)
		var arm:=part(2+side)
		torso.add_child(arm)
		arm.position=Vector3(s*.247,.461,0.)
		arm.rotation=Vector3(-.16,0.,s*.35)
		var fore:=part(4+side)
		arm.add_child(fore)
		fore.position=Vector3(s*.04,-.30,.017)
		fore.rotation.x=-.65 if side==0 else -.25
	return root
