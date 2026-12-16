extends RefCounted
## Each site has permanent walls plus a compact, distance-limited set of
## interior MultiMeshes. Doors retain a world collider when closed. Lights are
## selected locally so walking into a shop doesn't light up the entire block.
const U:=Vector3.UP
const F:=Vector3.BACK
const X:=Vector3.RIGHT
const FINISH=preload("res://world/finish.gdshader")
const KIT=preload("res://world/furniture.gd")
const KIND:={"plain":0,"oak":1,"wood":1,"tile":2,"rug":3,"plaster":4,"fabric":5,"steel":6,"warm":7,"light":7,"brick":8,"glass":9,"bronze":6,"stone":4}
var c
var sites:Dictionary={}
var doors:Array=[]
var door_body:StaticBody3D
var lights:Array=[]
var pool:Array[OmniLight3D]=[]
var active_site:=""
var site:Dictionary
var batches:Dictionary={}
var mat:ShaderMaterial
var glass:StandardMaterial3D
var door_focus:=Vector3.INF
var group_focus:Array[Vector3]=[]
var close_doors:=[]
var last_focus:=Vector3.INF
var dark:=Color("302636")
var current:Transform3D
var serial:=0

func setup(campus):
	c=campus
	# Opening a door must never touch the body's permanent slabs.
	door_body=StaticBody3D.new()
	door_body.name="Doorways"
	door_body.collision_layer=1
	c.add_child(door_body)
	if not c.paint.has("fitted"):
		for name in ["fitted","oak","tile","rug","plaster","fabric","steel","warm"]:
			var shader:=ShaderMaterial.new()
			shader.shader=FINISH
			shader.set_shader_parameter("patina",c.paint.plain.get_shader_parameter("patina"))
			if name!="fitted":shader.set_shader_parameter("override_kind",KIND[name])
			c.paint[name]=shader
	mat=c.paint.fitted
	if not c.paint.has("litho"):
		var print_mat:=ShaderMaterial.new()
		print_mat.shader=preload("res://world/print.gdshader")
		c.paint["litho"]=print_mat
		c.meshes["litho"]=c.meshes.b
	glass=StandardMaterial3D.new()
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode=BaseMaterial3D.CULL_DISABLED
	glass.albedo_color=Color(.42,.72,.88,.16)
	glass.roughness=.17
	glass.metallic=.14
	for i in 10:
		var light_node:=OmniLight3D.new()
		light_node.visible=false
		light_node.shadow_enabled=false
		light_node.omni_attenuation=1.37
		c.add_child(light_node)
		pool.append(light_node)

func begin(id:String,lo:Vector3,hi:Vector3):
	assert(not sites.has(id),"Duplicate door registry: "+id)
	current=c.frame
	var world:=Transform3D(current.basis,current.origin+c.position)
	site={"id":id,"frame":world,"aabb":world*AABB(lo,hi-lo),"rooms":[],"routes":[],"doors":[],"stairs":[],"lights":[],"props":0,"pieces":0}
	sites[id]=site
	serial=0

func end():
	for k in batches:
		var node:=MultiMeshInstance3D.new()
		node.name=site.id+"_"+k
		node.multimesh=_pack(batches[k],c.meshes[k])
		node.transform=current
		node.material_override=c.paint[k] if k in ["litho","contact"] else mat
		node.visibility_range_end=maxf(31.,site.aabb.size.length()*.63+11.)
		node.visibility_range_end_margin=3.
		if k in ["s","c","bloom","contact","litho"] or site.id.begins_with("home"):node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.add_child(node)
	batches.clear()
	site={}

func room(title:String,at:Vector3,look:Vector3):
	site.rooms.append({"name":title,"at":at,"look":look})

func route(points:Array):
	site.routes.append(PackedVector3Array(points))

func _pack(batch:Array,mesh:Mesh)->MultiMesh:
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=mesh
	m.use_colors=true
	m.use_custom_data=true
	m.instance_count=batch.size()
	for i in batch.size():
		var b:Array=batch[i]
		m.set_instance_transform(i,b[0])
		m.set_instance_color(i,b[1])
		m.set_instance_custom_data(i,Color(float(b[2]),0,0))
	return m

func piece(mesh:String,center:Vector3,size:Vector3,col:String,rot:Basis,material:String):
	if not batches.has(mesh):batches[mesh]=[]
	batches[mesh].append([Transform3D(rot*Basis.from_scale(size),center),Color(col),KIND.get(material,0)])
	site.pieces+=1

func box(center:Vector3,size:Vector3,col:String,solid:=false,yaw:=0.,material:="plain"):
	var rot:=Basis(U,yaw)
	piece("b",center,size,col,rot,material)
	if solid:c._slope(center,size,rot)

func ball(center:Vector3,size:Vector3,col:String):
	piece("s",center,size,col,Basis.IDENTITY,"plain")

func cyl(center:Vector3,diameter:float,height:float,col:String,yaw:=0.):
	piece("c",center,Vector3(diameter,height,diameter),col,Basis(U,yaw),"plain")

func beam(a:Vector3,b:Vector3,diameter:float,col:String):
	if a.distance_squared_to(b)<.00001:return
	piece("c",(a+b)*.5,Vector3(diameter,a.distance_to(b),diameter),col,Basis(Quaternion(U,a.direction_to(b))),"plain")

func label(at:Vector3,text:String,height:float,col:String,yaw:=0.):
	c._sign(at,text,height,col,yaw)
	c.get_child(-1).visibility_range_end=clampf(height*125.,9.,38.)

func wall(center:Vector3,size:Vector3,col:String,material:="plain"):
	c._emit("b",center,size,col,Basis.IDENTITY,material)
	c._solid(center,size,false)

func slab(center:Vector3,size:Vector3,col:String,material:="wood"):
	wall(center,size,col,material)

func contact(at:Vector3,w:float,d:float,b:Basis):
	# Only the floor near each object is shaded, including mezzanines.
	piece("contact",at+U*.024,Vector3(w*1.49+.34,1.,d*1.52+.34),"ffffff",b,"plain")

func prop(type:String,at:Vector3,yaw:=0.,tint:="b9754b",accent:="ffe1b0"):
	serial+=1
	site.props+=1
	KIT.make(self,type,at,yaw,tint,accent)

func stair(at:Vector3,width:float,run:float,rise:float,yaw:=0.,tint:="a57758"):
	site.stairs.append([at,width,run,rise,yaw])
	var b:=Basis(U,yaw)
	var pitch:=atan2(rise,run)
	var ramp:=b*Basis(X,pitch)
	var middle:=at+b*Vector3(0,rise*.5,-run*.5)-ramp.y*.063
	c._slope(middle,Vector3(width,.126,Vector2(rise,run).length()),ramp)
	var count:=ceili(rise/.166)
	var dy:=rise/count
	var dz:=run/count
	for i in count:
		var edge:=at+b*Vector3(0.,dy*(i+1),-dz*i)
		box(edge-b.z*dz*.5-U*(dy+.048)*.5,Vector3(width,dy+.048,dz+.003),tint,false,yaw,"oak")
		box(edge-b.z*dz*.5-U*.017,Vector3(width+.016,.035,dz+.035),"e6bd87",false,yaw,"oak")
		box(edge-U*.047+b.z*.003,Vector3(width,.016,.011),"4f4144",false,yaw)
	for side in [-1.,1.]:
		piece("b",middle+b.x*(width*.5-.038)*side,Vector3(.077,.172,Vector2(rise,run).length()),"493e41",ramp,"oak")

func light(at:Vector3,tint:String,energy:=1.4,radius:=5.):
	var info:=[site.frame*at,Color(tint),energy,radius]
	lights.append(info)
	site.lights.append(info)

func window(center:Vector3,width:float,height:float,yaw:=0.,trim:="f1dfbd"):
	var b:=Basis(U,yaw)
	var size:=Vector3(width,height,.042)
	c._slope(center,size,b)
	var pane:=MeshInstance3D.new()
	pane.mesh=c.meshes.b
	pane.transform=current*Transform3D(b*Basis.from_scale(Vector3(width,height,.01)),center)
	pane.material_override=glass
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.visibility_range_end=54.
	c.add_child(pane)
	for d in [-1.,1.]:
		c._emit("b",center+b.x*(width-.069)*.5*d,Vector3(.078,height,.21),trim,b)
		c._emit("b",center+U*(height-.082)*.5*d,Vector3(width,.092,.25),trim,b)
	if width>1.27:c._emit("b",center,Vector3(.041,height,.115),trim,b)
	c._emit("b",center+U*height*.22,Vector3(width,.039,.114),trim,b)

func _leaf_part(parts:Array,p:Vector3,size:Vector3,col:String,kind:=0):
	parts.append([Transform3D(Basis.from_scale(size),p),Color(col),kind])

func door(at:Vector3,width:float,height:float,tint:String,yaw:=0.,glazed:=false,exterior:=true):
	var b:=Basis(U,yaw)
	var center:=at+U*height*.5
	var shape=c._box_shape(Vector3(width,height,.094))
	var collider:=CollisionShape3D.new()
	collider.shape=shape
	collider.transform=current*Transform3D(b,center)
	collider.set_meta(&"web_proxy",true)
	door_body.add_child(collider)
	var entry:={"at":site.frame*at,"local":at,"yaw":yaw,"outside":exterior,"width":width,"height":height,"node":collider,"open":0.,"leaves":[]}
	doors.append(entry)
	site.doors.append(entry)
	var paired:=width>2.01
	var frame_col:="f9ebd2" if not glazed else "374755"
	for d in [-1.,1.]:
		c._emit("b",center+b.x*d*(width-.067)*.5,Vector3(.08,height,.271),frame_col,b)
	c._emit("b",at+U*(height-.05),Vector3(width+.087,.106,.285),frame_col,b)
	for i in (2 if paired else 1):
		var side:=1. if i==0 else -1.
		var span:=(width-.14)/(2 if paired else 1)
		var pivot:=current*Transform3D(b,at-b.x*side*(width-.14)*.5)
		var mid:=X*span*.5*side
		var parts:=[]
		if glazed:
			for j in [-1.,1.]:
				_leaf_part(parts,mid+U*(height-.093)*.5+X*j*(span-.103)*.5,Vector3(.093,height-.106,.09),tint,6)
			_leaf_part(parts,mid+U*.158,Vector3(span,.316,.095),tint,6)
			_leaf_part(parts,mid+U*(height-.164),Vector3(span,.144,.09),tint,6)
			_leaf_part(parts,mid+U*.971,Vector3(span,.048,.09),frame_col,6)
		else:
			_leaf_part(parts,mid+U*(height-.093)*.5,Vector3(span-.007,height-.106,.072),tint,1)
		for d in [-1.,1.]:
			var h:=height*(.73 if not glazed else .58)
			var off:Vector3=F*d
			var pane_h:=height*(.246 if not glazed else .616)
			if not glazed:
				_leaf_part(parts,mid+U*h+off*.045,Vector3(span*.805,pane_h+.08,.043),frame_col)
				_leaf_part(parts,mid+U*h+off*.069,Vector3(span*.758,pane_h,.018),"395b73",9)
				for t in [-1.,1.]:
					_leaf_part(parts,mid+X*t*span*.204+U*height*.31+off*.048,Vector3(span*.351,height*.439,.036),Color(tint).darkened(.16).to_html(false),1)
				_leaf_part(parts,mid+U*h+off*.084,Vector3(.035,pane_h,.024),frame_col)
				_leaf_part(parts,mid+U*h+off*.084,Vector3(span*.77,.036,.025),frame_col)
			var handle:Vector3=X*side*(span-.125)+U*1.09+off*.108
			_leaf_part(parts,handle,Vector3(.056,.35 if glazed else .188,.115),"d3ac60",6)
			if not glazed:_leaf_part(parts,handle-X*side*.066+off*.074,Vector3(.192,.042,.054),"f8d281",6)
		var leaf:=MultiMeshInstance3D.new()
		leaf.multimesh=_pack(parts,c.meshes.b)
		leaf.material_override=mat
		leaf.transform=pivot
		leaf.visibility_range_end=64.
		leaf.visibility_range_end_margin=4.
		c.add_child(leaf)
		if glazed:
			var pane:=MeshInstance3D.new()
			pane.mesh=c.meshes.b
			pane.transform=Transform3D(Basis.from_scale(Vector3(span-.105,height-.47,.013)),mid+U*height*.5)
			pane.material_override=glass
			pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pane.visibility_range_end=42.
			leaf.add_child(pane)
		entry.leaves.append([leaf,pivot,side])

func _animate(entry:Dictionary,open:bool,dt:float):
	var amount:=move_toward(float(entry.open),1. if open else 0.,dt*(5.7 if open else 2.7))
	if amount==entry.open:return
	entry.open=amount
	var swung:=smoothstep(0.,1.,amount)
	var disable:=amount>.25
	if entry.node.disabled!=disable:entry.node.disabled=disable
	for leaf in entry.leaves:
		leaf[0].transform=leaf[1]*Transform3D(Basis(U,leaf[2]*1.61*swung),Vector3.ZERO)

func focus(at:Vector3,force:=false):
	if not force and last_focus.distance_squared_to(at)<.101:return
	last_focus=at
	active_site=""
	var options:=[]
	for s in sites.values():
		var bounds:AABB=s.aabb
		if not bounds.grow(8.).has_point(at):continue
		if bounds.grow(.24).has_point(at):active_site=s.id
		for l in s.lights:
			var ds:=at.distance_squared_to(l[0])
			if ds<169.:options.append([ds,l])
	options.sort_custom(func(a,b):return a[0]<b[0])
	# Approach zero energy before a fixture loses its pooled light to
	# a nearer one, including dense floors in the apartment towers.
	var edge:float=sqrt(options[pool.size()][0]) if options.size()>pool.size() else 13.
	var start:float=maxf(1.2,edge-minf(3.65,edge*.354))
	for i in pool.size():
		var l:=pool[i]
		l.visible=i<options.size()
		if not l.visible:continue
		var info:Array=options[i][1]
		l.global_position=info[0]
		l.light_color=info[1]
		l.light_energy=info[2]*(1.-smoothstep(start,edge,sqrt(options[i][0])))
		l.omni_range=info[3]

func reset_doors():
	for door_info in doors:
		if door_info.open>0.:_animate(door_info,false,1.)
	door_focus=Vector3.INF
	group_focus.clear()
	last_focus=Vector3.INF
	active_site=""
	close_doors.clear()
	for l in pool:l.hide()

func update(player,dt:float):
	if not is_instance_valid(player):return
	var feet:Vector3=player.position
	focus(feet+U*1.2)
	# Only re-query the door set after traversing a metre. Close doors
	# left behind by a respawn even if the next address is across town.
	if feet.distance_squared_to(door_focus)>1.:
		door_focus=feet
		close_doors.clear()
		for door_info in doors:
			if door_info.open>0. or feet.distance_squared_to(door_info.at)<30.:close_doors.append(door_info)
	for d in close_doors:
		if d.open<=0. and feet.distance_squared_to(d.at)>17.:continue
		var near:=absf(feet.y-d.at.y)<1.83 and feet.distance_squared_to(d.at)<pow(2.48+minf(d.width,3.)*.22,2.)
		_animate(d,near,dt)

# A shared door stays open for any living fighter, even when the host
# is spectating someone on the other side of town. Lights remain local.
func update_group(fighters:Array,viewed,dt:float):
	focus(viewed.position+U*1.2)
	# Rebuild the shortlist only after a fighter moves a metre. The search
	# radius exceeds the widest opening threshold (3.14 m) by over a metre.
	var rebuild:=group_focus.size()!=fighters.size()
	if not rebuild:
		for i in fighters.size():
			if fighters[i].alive and group_focus[i].distance_squared_to(fighters[i].position)>1.:
				rebuild=true
				break
	if rebuild:
		group_focus.clear()
		for actor in fighters:group_focus.append(actor.position)
		close_doors.clear()
		for d in doors:
			if d.open>0.:
				close_doors.append(d)
				continue
			for feet in group_focus:
				if feet.distance_squared_to(d.at)<30.:
					close_doors.append(d)
					break
	for d in close_doors:
		var near:=false
		for actor in fighters:
			if not actor.alive:continue
			var feet:Vector3=actor.position
			if absf(feet.x-d.at.x)>3.2 or absf(feet.y-d.at.y)>=1.83:continue
			if feet.distance_squared_to(d.at)<pow(2.48+minf(d.width,3.)*.22,2.):
				near=true
				break
		if near or d.open>0.:_animate(d,near,dt)
