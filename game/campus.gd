extends Node3D
## Chapman, condensed for one arena. Coordinates in the layout are x/z.
const MALL=preload("res://williams.gd")
const ART=preload("res://orange_art.gd")
var gardens:=preload("res://street_gardens.gd").new()
const LIMIT:=192
const NEIGHBORHOOD=preload("res://neighborhood.gd")
var neighborhood
var rooms
var _boxes:Dictionary={}
var _cylinders:Dictionary={}
var fleet:=preload("res://world/fleet.gd").new()
var layout_id:int
var sites:Array[Vector2]=[]
var transforms:Array[Transform3D]=[]
var walks:Array[Rect2]=[]
var district:=false
var skyline:=false
var perimeter:=false
var obstacles: Array[Rect2] = []
var obstacle_heights: Array[float] = []
var swing_points: Array[Vector3] = []

const U := Vector3.UP
const S := Vector3.BACK
const R := Vector3.RIGHT
const IVORY := "fff0d6"
const BRICK := "c96548"
const COPPER := "9b402e"
const SLATE := "30314a"
const WINE := "ae1838"
const GOLD := "ffbd37"
const STONE := "e5ae83"
const TRUNK := "855141"
var rng := RandomNumberGenerator.new()
var meshes := {}
var car_shapes:Array[ConvexPolygonShape3D]=[]
var instances := {}
var solids: StaticBody3D
var frame := Transform3D.IDENTITY
var paint := {}
var roadmat: ShaderMaterial
var lawnmat: ShaderMaterial
var campus_font:Font=preload("res://art/Anton.ttf")

func _surf(source: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type spatial;
	varying vec3 w; varying vec3 norm;
	void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; norm=MODEL_NORMAL_MATRIX*NORMAL;}
	float hash(vec2 a){return fract(sin(dot(a,vec2(19.719,43.271))) * 4123.63);}
	void fragment(){
		ROUGHNESS=.84;
		""" + source + "\n}"
	return m

func _init_materials() -> void:
	roadmat = _surf("""
		vec2 p=w.xz*vec2(.9,1.15);
		vec2 d=abs(fract(p)-.5);
		vec2 aa=clamp(fwidth(p),vec2(.001),vec2(.22));
		vec2 joints=smoothstep(vec2(.489)-aa*.5,vec2(.49)+aa*.5,d);
		float line=max(joints.x,joints.y)*(1.-smoothstep(0.,.17,aa.y));
		float grain=hash(floor(w.xz*52.));
		float tile=hash(floor(p));
		float variation=.82+.12*tile+.045*grain;
		vec3 paving=mix(vec3(.88,.547,.385),vec3(.94,.652,.45),tile);
		ALBEDO=mix(paving*variation,vec3(.33,.125,.075),line*.66);
		ROUGHNESS=.58;
		""")
	var shade:=ShaderMaterial.new()
	shade.shader=Shader.new()
	shade.shader.code="""shader_type spatial;
	render_mode unshaded, blend_mix, depth_draw_never;
	void fragment(){
		float r=length(UV-.5);
		ALBEDO=vec3(.036,.015,.093);
		ALPHA=.41*(1.-smoothstep(.0,.495,r));
	}
	"""
	var shadow_mesh:=PlaneMesh.new()
	shadow_mesh.size=Vector2.ONE
	meshes["contact"]=shadow_mesh
	paint["contact"]=shade
	var cube := BoxMesh.new()
	meshes["b"]=cube
	meshes["detail"]=cube
	var cyl := CylinderMesh.new()
	cyl.height=1
	cyl.radial_segments=12
	cyl.rings=0
	meshes["c"]=cyl
	var smooth := CylinderMesh.new()
	smooth.height=1
	smooth.radial_segments=48
	smooth.rings=0
	meshes["round"]=smooth
	var tree := CylinderMesh.new()
	tree.height=1
	tree.top_radius=.39
	tree.bottom_radius=.54
	tree.radial_segments=9
	tree.rings=0
	meshes["t"]=tree
	var bark:=tree.duplicate() as CylinderMesh
	bark.top_radius=.487
	bark.bottom_radius=.50
	bark.radial_segments=13
	meshes["palmwood"]=bark
	var cone := CylinderMesh.new()
	cone.height=1
	cone.top_radius=0
	cone.radial_segments=6
	cone.rings=0
	meshes["cone"]=cone
	var ball := SphereMesh.new()
	ball.radial_segments=8
	ball.rings=4
	meshes["s"]=ball
	var bloom:=SphereMesh.new()
	bloom.radial_segments=5
	bloom.rings=1
	meshes["bloom"]=bloom
	var prism := PrismMesh.new()
	prism.size=Vector3.ONE
	meshes["roof"]=prism
	ART.prepare(self)
	# Share a pair of hulls across every parked car. Separate the raked cabin
	# from the body so the hood and trunk retain their own low landing areas.
	for parts in [["body"],["cabin","car_top"]]:
		var points:=PackedVector3Array()
		for part in parts:points.append_array(meshes[part].get_faces())
		var hull:=ConvexPolygonShape3D.new()
		hull.points=points
		car_shapes.append(hull)
	fleet.setup(self)
	MALL.build_parts(self)
	MALL.seed_turf(self)

func set_dusk(amount:float) -> void:
	if not paint.has("glass"): return
	var a:=clampf(amount,.0,1.)
	paint["glass"].set_shader_parameter("dusk",a)
	paint["light"].emission_energy_multiplier=.45+a*1.7
	paint["water"].set_shader_parameter("dusk",a)
	if paint.has("plaza_water"):paint["plaza_water"].set_shader_parameter("dusk",a)

func _emit(kind:String, at:Vector3, size:Vector3, color:String, rot:=Basis.IDENTITY, mat:="plain") -> void:
	if gardens.mask and kind=="b" and at.y<.16 and size.y<.24 and size.x*size.z>.095:
		var b:=frame.basis*rot
		gardens.exclude(frame*at+position,b.x.abs()*size.x+b.z.abs()*size.z)
	if mat=="plain":
		if kind=="t" and color!=IVORY:mat="bark"
		elif "shingles" in kind or kind=="cambridge_wing":mat="shingle"
	# Small trim uses the same cube but leaves the draw list beyond the
	# nearest block and skips both directional shadow passes.
	if district and kind=="b" and mat=="plain" and size.length_squared()<1.81:
		kind="detail"
	var key := kind+"_"+mat
	if district or skyline:
		var center:=frame*at+position
		key+="_block_%d_%d"%[floori((center.x+165.)/66.),floori((center.z+165.)/66.)]
	# Split only the heavy tree batches. A camera on the quad can skip
	# distant quadrants without thousands of per-plant scene nodes.
	elif kind=="blades":
		key+="_%d_%d"%[floori(at.x/11.),floori(at.z/13.)]
	elif kind in ["s","bloom","grass","spray"] and mat in ["plain","leaf","crown"]:
		var center:=frame*at
		key+=str(clampi(floori((center.x+26.)/52.),-1,1))+"_"+str(clampi(floori((center.z+26.)/52.),-1,1))
	if not instances.has(key):
		instances[key]=[kind,mat,[],[]]
	var entry:Array=instances[key]
	entry[2].append(frame*Transform3D(rot*Basis.from_scale(size),at))
	entry[3].append(Color(color))

func _flush() -> void:
	for key in instances:
		var entry:Array=instances[key]
		var mm := MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=meshes[entry[0]]
		mm.instance_count=entry[2].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,entry[2][i])
			mm.set_instance_color(i,entry[3][i])
		var group := MultiMeshInstance3D.new()
		group.multimesh=mm
		group.name=key
		# Always keep road surfaces, building shells and roofs in the distance.
		if not skyline and entry[0] not in ["b","roof","c","cone","t","frond","palmwood"]:
			group.visibility_range_end=136. if district else 154.
		if district and entry[0] in ["c","cone","s","round","stop","body","cabin","car_top"] or district and str(entry[0]).begins_with("auto"):
			group.visibility_range_end=94.
			group.visibility_range_end_margin=6.
		if perimeter:
			# City-edge sets first resolve as a skyline. Small trim behind
			# the next block can skip material and shadow passes entirely.
			group.visibility_range_end=144. if entry[0] in ["b","roof","frond","palmwood"] else 96.
			group.visibility_range_end_margin=8.
		if entry[0]=="detail":group.visibility_range_end=60.
		if entry[0] in ["bloom","grass","contact","blades","daisy","lance"]:
			group.visibility_range_end=42. if entry[0]!="blades" else 43.
			group.visibility_range_end_margin=4.
		group.material_override=paint[entry[1]]
		if (district and entry[0] in ["c","s","cone"]) or skyline or entry[0] in ["bloom","grass","contact","detail","blades","daisy","lance","roll"] or entry[1] in ["water","glass","light","paint","stone","asphalt"]:
			group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif entry[1] in ["leaf","crown"]:
			group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		add_child(group)
	instances.clear()

func _box(p:Vector3,size:Vector3,col:String,rot:=Basis.IDENTITY) -> void:
	_emit("b",p,size,col,rot)

func _custom(p:Vector3,size:Vector3,m:Material) -> void:
	var inst := MeshInstance3D.new()
	inst.mesh=meshes["b"]
	inst.material_override=m
	inst.transform=frame*Transform3D(Basis.from_scale(size),p)
	add_child(inst)

func _canopy(p:Vector3,size:Vector3,col:String) -> void:
	# Vary the leaf angles at each branch without consuming the layout RNG.
	_emit("spray",p,size,col,Basis(U,sin(p.x*4.33+p.z*7.64)*3.1),"crown")

func _sphere(p:Vector3,size:Vector3,col:String,rot:=Basis.IDENTITY) -> void:
	# The existing landmark builders use green ellipsoids for hedge crowns
	# and cypress. Keep their individual silhouettes and local dimensions.
	var tone:=Color(col)
	if tone.g>tone.r*1.08 and tone.g>tone.b*1.12:
		if size.y>size.x*3.5:
			for j in 6:
				var d:=1.12-j*.101
				_canopy(p+U*size.y*(j-2.5)*.147,size*Vector3(d,.289,d),col)
		else:
			_canopy(p,size,col)
		return
	_emit("bloom" if size.length_squared()<1.08 else "s",p,size,col,rot)

func _cyl(p:Vector3,dia:float,h:float,col:String) -> void:
	_emit("c",p,Vector3(dia,h,dia),col)

func _beam(a:Vector3,b:Vector3,dia:float,col:String,kind:="c",mat:="plain") -> void:
	_emit(kind,(a+b)*.5,Vector3(dia,a.distance_to(b),dia),col,Basis(Quaternion(U,a.direction_to(b))),mat)

func _sign(p: Vector3, text: String, height: float, col:String, angle:=0.0) -> void:
	var label := Label3D.new()
	label.text=text
	label.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.visibility_range_end=41. if district else 98.
	label.font=campus_font
	label.double_sided=false
	label.line_spacing=-20
	label.font_size=72
	label.pixel_size=height/72.0
	label.modulate=Color(col)
	label.outline_size=0
	label.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	label.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	label.transform=frame*Transform3D(Basis(U,angle),p)
	add_child(label)

# Physics uses the same local frames as the batched scenery. Only footprints
# at street level belong in the path grid and the ground-loot exclusion list.
func _footprint(p:Vector3,size:Vector3) -> void:
	var v := frame*p+position
	var ext := frame.basis.x.abs()*size.x+frame.basis.y.abs()*size.y+frame.basis.z.abs()*size.z
	obstacles.append(Rect2(v.x-ext.x*.5,v.z-ext.z*.5,ext.x,ext.z))
	obstacle_heights.append(v.y+size.y*.5)

func _collider(shape:Shape3D,p:Vector3,rot:=Basis.IDENTITY,web_surface:=true) -> CollisionShape3D:
	var collision:=CollisionShape3D.new()
	collision.shape=shape
	collision.transform=frame*Transform3D(rot,p)
	# Navigation proxies such as the straight footprint of a leaning palm
	# should never be picked as precise web attachments.
	if not web_surface:collision.set_meta(&"web_proxy",true)
	solids.add_child(collision)
	return collision

# The town contains thousands of repeated windows, chairs, lights, etc.
# Keep one immutable physics resource for each exact section, independent of
# the rotation/position of the individual collision node using it.
func _box_shape(size:Vector3) -> BoxShape3D:
	if _boxes.has(size):return _boxes[size]
	var box:=BoxShape3D.new()
	box.size=size
	_boxes[size]=box
	return box

func _solid(p:Vector3,size:Vector3,register:=true,web_surface:=true) -> CollisionShape3D:
	var box:=_box_shape(size)
	var solid:=_collider(box,p,Basis.IDENTITY,web_surface)
	if web_surface and size.y>=3. and maxf(size.x,size.z)>2.5:
		# Sample the roof perimeter in local space, before rotating the lot.
		# This also makes the backs and sides of generated houses targetable.
		var roof:=p+U*(size.y*.5-.02)
		var nx:=ceili(size.x/5.)
		var nz:=ceili(size.z/5.)
		for side in [-1.,1.]:
			for i in nx:
				_anchor(roof+Vector3(size.x*(float(i)/nx-.5),0.,size.z*.5)*side)
			for i in nz:
				_anchor(roof+Vector3(size.x*.5,0.,size.z*(.5-float(i)/nz))*side)
	if register:_footprint(p,size)
	return solid

func _slope(p:Vector3,size:Vector3,rot:Basis) -> void:
	_collider(_box_shape(size),p,rot)

func _round_solid(p:Vector3,diameter:float,h:float,register:=true) -> void:
	var key:=Vector2(diameter,h)
	if not _cylinders.has(key):
		var drum:=CylinderShape3D.new()
		drum.radius=diameter*.5
		drum.height=h
		_cylinders[key]=drum
	_collider(_cylinders[key],p)
	if register:_footprint(p,Vector3(diameter,h,diameter))

func _roof_collider(center:Vector3, points:PackedVector3Array) -> void:
	var shape:=ConvexPolygonShape3D.new()
	shape.points=points
	_collider(shape,center)

# Use the primitive's actual vertices to keep ridges and eaves in sync.
func _roof_mesh(kind:String,at:Vector3,size:Vector3,rot:=Basis.IDENTITY) -> void:
	var vertices:PackedVector3Array=meshes[kind].get_faces()
	_roof_collider(at,Transform3D(rot*Basis.from_scale(size),Vector3.ZERO)*vertices)

func _shade(p:Vector3,width:float,depth:float) -> void:
	_emit("contact",p+U*.121,Vector3(width,1.,depth),"ffffff",Basis.IDENTITY,"contact")

func _anchor(p:Vector3) -> void:
	swing_points.append(frame*p+position)

func _range(a:float,b:float) -> float:
	return rng.randf_range(a,b)

# Facade kit. Positive local Z is always the street.
func _window(x:float,y:float,z:float,w:float,h:float) -> void:
	_box(Vector3(x,y,z+.045),Vector3(w+.22,h+.24,.13),IVORY)
	_box(Vector3(x,y,z+.12),Vector3(w+.06,h+.06,.08),SLATE)
	var n:=rng.randi_range(0,3)
	_emit("b",Vector3(x,y,z+.17),Vector3(w,h,.045),["366187","5a8fc4","3f7099","31567e"][n],Basis.IDENTITY,"plain" if n==0 else "glass")
	_box(Vector3(x,y+h*.34,z+.2),Vector3(w,.20*h,.02),"7fb1d3")
	_box(Vector3(x,y,z+.22),Vector3(.055,h,.04),IVORY)
	for t in [-.19,.21]:
		_box(Vector3(x,y+h*t,z+.22),Vector3(w,.06,.04),IVORY)
	_box(Vector3(x,y-h*.5-.12,z+.1),Vector3(w+.4,.17,.37),"dfbda2")
	
# Eight spokes per pane form the distinctive Chapman window lattice.
func _chapman_glass(x:float,y:float,z:float,cols:int,rows:int,cell:float) -> void:
	var center:=Vector3(x,y,z)
	var w:=cols*cell
	var h:=rows*cell
	_box(center,Vector3(w+.22,h+.24,.19),IVORY)
	_emit("b",center+S*.12,Vector3(w,h,.07),"365475",Basis.IDENTITY,"glass")
	for i in cols+1:
		_box(center+Vector3(i*cell-w*.5,0,.185),Vector3(.07,h,.08),IVORY)
	for j in rows+1:
		_box(center+Vector3(0,j*cell-h*.5,.185),Vector3(w,.07,.08),IVORY)
	for i in cols:
		for j in rows:
			var pane:=center+Vector3((i+.5)*cell-w*.5,(j+.5)*cell-h*.5,.18)
			for k in 4:
				_box(pane,Vector3(.048,cell*(1.38 if k%2 else 1.),.052),"ffe4bd",Basis(S,k*PI*.25))

# A separate batch per site lets Godot cull the close-up trim across the arena.
# x/z are arena coordinates. The real houses are not placed on a street map.
const SITES := [
	[preload("res://locations/bibber.gd"),Vector3(43,0,-40),0.,"BIBBER","23577f",-6.62],
	[preload("res://locations/villa.gd"),Vector3(-40,0,54),PI,"VILLA","ae3630",7.36],
	[preload("res://locations/cambridge.gd"),Vector3(38,0,54),PI,"CAMBRIDGE","6b338d",6.73],
	[preload("res://locations/hell_house.gd"),Vector3(26,0,1),0.,"HELL HOUSE","b52d47",-4.09],
	[preload("res://locations/chapman_grand.gd"),Vector3(14,0,54),PI],
	[preload("res://locations/chapman_court.gd"),Vector3(-14,0,54),PI]
]

func _locations() -> void:
	_flush()
	for i in SITES.size():
		var site:Array = SITES[i]
		var world:Transform3D=neighborhood.chosen[i]
		transforms.append(world*Transform3D(Basis(U,site[2]),site[1]).inverse())
		sites.append(Vector2(world.origin.x,world.origin.z))
		frame=Transform3D(world.basis,world.origin-position)
		rng.seed=4619+i
		site[0].new().build(self)
		gardens.landmark(self,i)
		if i in [4,5]:fleet.residents(i==4)
		if site.size()>3:
			_yard_sign(Vector3(site[5],0,10.22),site[3],site[4])
		_flush()
		frame=Transform3D.IDENTITY

func _yard_sign(p:Vector3, title:String, accent:String) -> void:
	var w := 2.44+title.length()*.143
	for d in [-1.,1.]:
		var post:Vector3 = p+R*d*(w*.5-.24)
		_box(post+U*.666,Vector3(.142,1.33,.142),SLATE)
		_box(post+U*1.365,Vector3(.184,.114,.184),GOLD)
	_box(p+U*.896,Vector3(w,.846,.152),IVORY)
	_box(p+U*.896,Vector3(w-.094,.741,.174),accent)
	_sign(p+U*.914+S*.098,title,.56,"fff9d9")
	_sign(p+U*.914-S*.098,title,.56,"fff9d9",PI)
	_solid(p+U*.68,Vector3(w,1.36,.17))
	_shade(p,w+1.,1.15)

func _tri(tool:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,clr:Color) -> void:
	var normal := (c-a).cross(b-a).normalized()
	tool.set_normal(normal)
	tool.set_color(clr)
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)

# Folded, serrated tapered palm leaflet. Bend starts high and hangs down.
func _blade_mesh(curvature:float, n:int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in n:
		var t0 := float(j)/n
		var t1 := float(j+1)/n
		var a := Vector3(0,1.03*t0-curvature*t0*t0,t0)
		var b := Vector3(0,1.03*t1-curvature*t1*t1,t1)
		var r0 := pow(sin(PI*t0),.68)*.155
		var r1 := pow(maxf(sin(PI*t1),0.),.68)*.155
		for side in [-1.0,1.0]:
			var c:=a+Vector3(side*r0,-r0*.63,r0*.29)
			var d:=b+Vector3(side*r1,-r1*.85,r1*.32)
			var tone:=Color.WHITE.darkened(.04+(.1 if side<0 else .0)+.085*float(j%2))
			if j!=0: _tri(tool,a,c,b,tone)
			if j!=n-1: _tri(tool,c,d,b,tone)
	return tool.commit()

func _palm(at:Vector3,h:float,lean:float, girth:=1.) -> void:
	var first_grip:=swing_points.size()
	_shade(at,3.8,3.)
	var top := at+Vector3(lean,h,_range(-.55,.55))
	var start := at
	var dia := _range(.58,.76)*girth
	for j in 9:
		var t:=float(j+1)/9.
		var finish := at+Vector3(lean*t*t,h*t,(top.z-at.z)*t)
		if j in [3,5]:_anchor(finish)
		_beam(start,finish+U*.06,dia*(1.-.21*t),["9a6451","9b6754","96634f"][j%3],"palmwood","bark")
		start=finish
	for j in 6:
		var a := TAU*j/6
		var base := top+Vector3(cos(a),0,sin(a))*.36*girth
		_emit("cone",base-U*.49,Vector3(.67*girth,1.85*girth,.63*girth),"a35c32",Basis(Vector3(sin(a),0,-cos(a)),2.83))
	for j in 20:
		var angle := j*2.4
		var pitch := _range(-.26,.14)+(int(j/7)-1)*.46
		var f := _range(2.4,4.2) * (.76 if j>=14 else 1.)
		var tone:String=["5e5d21","737123","52832b","7b9625","95ad2a","b4bf21","b8bc22","d3be16"][int(j/3)]
		_emit("frond",top+U*j*.026,Vector3(f*.88,f,f),tone,Basis(U,angle)*Basis(R,-pitch),"leaf")
	var trunk:=_solid(at+U*h*.48,Vector3(dia,h*.96,dia),true,false)
	_anchor(top)
	# The straight navigation box can sit in front of the curved mesh.
	# It should only block points belonging to other objects.
	trunk.set_meta(&"web_grips",swing_points.slice(first_grip))

func _bloomtree(at:Vector3,h:float,lilac:bool,playable:=true) -> void:
	if playable:_shade(at,5.88,4.3)
	var fork := at+Vector3(_range(-.65,.65),h*.44,0)
	_beam(at,fork,.94,TRUNK,"t")
	var dark := "63347f" if lilac else "185946"
	var mid := "a453ba" if lilac else "408643"
	var lite := "d276d9" if lilac else "80ae40"
	var sun := "ffbbe3" if lilac else "a8c53d"
	for i in 6:
		var a := i*2.41
		var ext := Vector3(cos(a),0,sin(a)) * h*_range(.17,.34)
		if i==5:ext=U*h*.23
		var crown := fork+ext+U*h*_range(.28,.47)
		var knot := fork+ext*.74+U*h*.165
		_beam(fork,knot,.51,TRUNK,"t")
		_beam(knot,crown,.34,"875445","t")
		var f := h*_range(.34,.54)
		_canopy(crown,Vector3(1.13,.83,1.)*f,dark)
		for j in 7:
			var ang := j*2.4
			var p := crown+Vector3(cos(ang)*.375,_range(-.15,.30),sin(ang)*.36)*f
			var s := _range(.37,.7)*f
			_canopy(p,Vector3(1.08,.79,.95)*s,mid if p.y<crown.y+.06*f else lite)
			if playable and lilac:
				# Sample all four offsets to preserve the position of later
				# colliders for each seed. Two accent sprays fill the canopy.
				for k in 4:
					var point := p+Vector3(_range(-.42,.42),_range(.0,.39),_range(-.44,.44))*s
					var diameter:=_range(.18,.51)
					if k<2:_canopy(point,Vector3.ONE*diameter,sun if k==1 else lite)
	if playable and lilac and at.x<0 and at.z>7. and at.z<10. and not district:
		MALL.branch(self,fork)
	if playable:
		_solid(at+U*h*.29,Vector3(1.,h*.58,1.),true,false)
		_anchor(fork+U*h*.22)

func _flowerbed(p:Vector3,hw:float,hd:float,count:int) -> void:
	for i in count:
		var base := p+Vector3(_range(-hw,hw),0,_range(-hd,hd))
		var h := _range(.35,.88)
		for j in 5:
			var angle := j*TAU/5.
			var a := base+Vector3(cos(angle)*.25,h*_range(.48,.92),sin(angle)*.25)
			_emit("lance",base,Vector3(.157,a.y-base.y,.312),["397c37","78ad31","236847","63a637","8dc936"][j],Basis(U,angle),"leaf")
		var stemtip:=base+U*h*.88
		_beam(base,stemtip,.019,"327749")
		var tone:String=["fd542b","ffd647","ff74a9","fff7e4","f63b81"][i%5]
		_emit("daisy",stemtip,Vector3.ONE*.215,tone,Basis(U,i*1.6)*Basis(R,.59),"leaf")
		_sphere(stemtip+U*.018,Vector3(.065,.053,.065),GOLD)

func _planter(p:Vector3) -> void:
	_shade(p,5.2,2.3)
	_solid(p+U*.3,Vector3(3.91,.6,1.58))
	_box(p+U*.24,Vector3(3.72,.48,1.38),COPPER)
	_box(p+U*.51,Vector3(3.91,.14,1.58),IVORY)
	_box(p+U*.58,Vector3(3.69,.05,1.34),"613849")
	_flowerbed(p+U*.58,1.74,.55,22)

func _lawndetail(p:Vector3,sx:float,sz:float,n:int) -> void:
	for i in n:
		var base := p+Vector3(_range(-sx,sx),0,_range(-sz,sz))
		var scale_ := _range(.28,.7)
		var tone:String=["68a537","b7df52","5f9d33","79ac36"][i%4]
		_emit("grass",base,Vector3(scale_,scale_*.53,scale_),tone,Basis(U,_range(0,TAU)),"leaf")
		if i%21==0:
			_sphere(base+U*.17,Vector3(.13,.09,.13),"ffe599" if i%2 else "fff9cf")

func _lamp(p:Vector3,s:int,banner:bool) -> void:
	MALL.lamp(self,p,s,banner)

func _bench(p:Vector3,rot:float) -> void:
	MALL.bench(self,p,rot)

func _fountain(at:Vector3) -> void:
	frame=Transform3D(Basis.IDENTITY,at)
	_shade(Vector3.ZERO,15.2,15.2)
	for j in 3:
		_emit("round",U*(.10+.18*j),Vector3(11-j*.38,.20,11-j*.38),"ffdead" if j!=1 else "b96d47")
	_emit("round",U*.555,Vector3(9.57,.03,9.57),"51c5ca",Basis.IDENTITY,"water")
	# Each side of the Halfacre fountain carries one of the four pillars.
	var words:=["INTELLECTUAL","PHYSICAL","SOCIAL","SPIRITUAL"]
	var home:=frame
	for i in 4:
		var a:=TAU*i*.25+PI*.25
		var facing:=Basis(U,a)
		var h:=4.05-.19*i
		frame=home*Transform3D(facing,facing*S*1.75)
		_box(U*h*.5,Vector3(1.78,h,.98),"d3a078")
		_solid(U*(h*.5+.02),Vector3(1.89,h+.04,1.05),false)
		_box(U*.67,Vector3(1.96,.5,1.13),STONE)
		# Thin bands of contrasting stone, with water spilling down both ends.
		for j in 13:
			var y:=.92+j*(h-.92)/13.
			_box(U*y,Vector3(1.81,.043 if j%3 else .086,1.01),"f0c994" if j%2 else "bc815f")
		_emit("b",U*h,Vector3(1.89,.09,1.05),"98e8f0",Basis.IDENTITY,"water")
		for d in [-1.,1.]:
			_emit("b",U*h*.5+R*.932*d,Vector3(.052,h,.87),"74d9e4",Basis.IDENTITY,"water")
			_emit("s",Vector3(.936*d,.59,0),Vector3(.57,.35,1.46),"ecffff",Basis.IDENTITY,"water")
		_box(Vector3(0,h-.69,.51),Vector3(1.61,.45,.037),"f4d1a2")
		_sign(Vector3(0,h-.69,.541),words[i],.216,"43303d")
	frame=home
	for j in 3:
		_round_solid(U*(.10+.18*j),11.-j*.38,.2,j==0)
	for i in 16:
		var a:=TAU*i/16.
		var v := Vector3(cos(a),0,sin(a))
		var height := 1.8 if i%2==0 else 2.65
		var b := v*4.45+U*.54
		for j in 12:
			var t := float(j+1)/12.
			var d := v*(4.45-3.55*t)+U*(.53+4.*t*(1.-t)*height)
			_beam(b,d,.095,"bcf9ff","c","water")
			b=d
		for j in 4:
			_emit("s",b+Vector3(_range(-.32,.32),.1,_range(-.32,.32)),Vector3(.58,_range(.32,.65),.39),"dcffff",Basis.IDENTITY,"water")
	# Glints travel down the fountain in a single GPU pass.
	var droplets := MultiMesh.new()
	droplets.transform_format=MultiMesh.TRANSFORM_3D
	droplets.use_custom_data=true
	droplets.mesh=meshes["s"]
	droplets.instance_count=16*10
	for i in droplets.instance_count:
		var a := TAU*(i%16)/16.
		var v := Vector3(cos(a),0,sin(a))
		var phase := rng.randf()
		var deviation := Vector3(_range(-.09,.09),_range(-.09,.09),_range(-.09,.09))
		droplets.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*_range(.07,.15)),at+v*4.45+U*.54+deviation))
		droplets.set_instance_custom_data(i,Color(.5+v.x*.5,.5+v.z*.5,phase,0. if i%2==0 else 1.))
	var shimmer:=MultiMeshInstance3D.new()
	shimmer.multimesh=droplets
	shimmer.extra_cull_margin=5.
	var mat := ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
		void vertex(){
			float t=fract(TIME*.81+INSTANCE_CUSTOM.z);
			vec3 v=vec3(INSTANCE_CUSTOM.x*2.-1.,0.,INSTANCE_CUSTOM.y*2.-1.);
			vec3 p= -v*3.55*t+vec3(0.,4.*t*(1.-t)*(1.8+.85*INSTANCE_CUSTOM.w),0.);
			VERTEX+=p/max(.00001,length(MODEL_MATRIX[0].xyz));
		}
		void fragment(){ALBEDO=vec3(.84,.98,1.); EMISSION=vec3(.63,.83,1.); ROUGHNESS=.1;}
	"""
	shimmer.material_override=mat
	shimmer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shimmer)
	frame=Transform3D.IDENTITY

func _library_window(x:float,y:float,z:float,w:float,h:float) -> void:
	var p:=Vector3(x,y,z)
	_box(p+S*.035,Vector3(w+.1,h+.12,.14),SLATE)
	_emit("b",p+S*.12,Vector3(w,h,.06),"497799",Basis.IDENTITY,"glass")
	_box(p+S*.176,Vector3(.083,h,.07),"9dabb1")
	_box(p+S*.176+U*h*.24,Vector3(w,.085,.074),"9dabb1")
	_box(p+S*.1+U*(h*.5+.1),Vector3(w+.16,.15,.3),IVORY)

func _rotunda() -> void:
	# The left corner curves out into the piazza. Radial window frames
	# follow three bands of brick up to the metal cap and its skylight.
	var p:=Vector3(-10.72,0,2.79)
	var home:=frame
	var metal:="59747b"
	_emit("round",p+U*11.11,Vector3(6.54,2.96,6.54),"b96846")
	for y in [9.71,11.48,12.32]:
		_emit("round",p+U*y,Vector3(6.76,.155,6.76),IVORY)
	for j in range(-4,3):
		frame=home*Transform3D(Basis(U,j*TAU/12.),p)
		_library_window(0,10.86,3.26,1.26,1.92)
	frame=home
	_emit("round",p+U*12.59,Vector3(7.19,.33,7.19),metal)
	_emit("cone",p+U*13.28,Vector3(7.06,1.12,7.06),"74949b")
	_emit("round",p+U*13.64,Vector3(2.57,.32,2.57),metal)
	_emit("cone",p+U*14.01,Vector3(2.63,.44,2.63),"91b4ba",Basis.IDENTITY,"glass")
	_round_solid(p+U*12.59,7.19,.33,false)
	_roof_mesh("cone",p+U*13.28,Vector3(7.06,1.12,7.06))
	_round_solid(p+U*13.64,2.57,.32,false)
	_roof_mesh("cone",p+U*14.01,Vector3(2.63,.44,2.63))
	_anchor(p+Vector3(0,12.75,3.53))

func _library() -> void:
	frame=Transform3D(Basis.IDENTITY,Vector3(-43,0,-37))
	var entry:=-1.43
	preload("res://world/academic.gd").new(self).library()
	_rotunda()
	for y in [.56,3.55,4.83,5.46,7.99,9.77]:
		_box(Vector3(0,y,-6.44),Vector3(28.16,.16,.18),IVORY)
		for d in [-1.,1.]:
			_box(Vector3(14.*d,y,-2.18),Vector3(.19,.16,8.71),IVORY)
		_box(Vector3(9.06,y,5.13),Vector3(10.02,.16,.21),IVORY)
	_box(Vector3(3.,12.29,3.605),Vector3(21.9,.22,.22),IVORY)
	_box(Vector3(3.,13.05,-1.43),Vector3(22.17,.23,10.26),"78878a")
	var home:=frame
	for d in [-1.,1.]:
		frame=home*Transform3D(Basis(U,d*PI*.5),Vector3(d*14.,0,-.65))
		for j in [-3.93,-1.31,1.31,3.93]:
			if d<0 and j>0:continue
			for y in [2.03,6.71]:_library_window(j,y,0.,1.84,2.28)
	# Paired columns inside a stepped limestone entrance surround.
	frame=home*Transform3D(Basis.IDENTITY,R*entry)
	for j in 4:
		_box(Vector3(0,.08+.147*j,6.34-j*.14),Vector3(11.88,.162,2.48-.28*j),"e3c69e")
	for d in [-1.,1.]:
		for x in [2.54,3.37]:
			_cyl(Vector3(d*x,3.38,6.24),.64,5.65,IVORY)
		var banner:=Vector3(2.96*d,3.53,6.76)
		_box(banner,Vector3(1.31,3.52,.064),WINE)
		for y in [-1.72,1.72]:
			_box(banner+U*y,Vector3(1.56,.084,.13),IVORY)
		MALL.signboard(self,banner+S*.059,"CHAPMAN",.488,IVORY,Basis(S,-PI*.5))
		_box(Vector3(d*5.05,3.76,5.98),Vector3(1.37,7.52,1.78),IVORY)
		_emit("b",Vector3(d*5.11,3.53,6.99),Vector3(.14,2.38,.22),"ffdfae",Basis.IDENTITY,"light")
		for j in 3:
			var x:float=d*(4.22+j*.17)
			_box(Vector3(x,3.41,6.53+j*.11),Vector3(.16,5.77,.57),"e7c599")
	for j in 3:
		_box(Vector3(0,6.14+j*.17,6.53+j*.11),Vector3(8.5+j*.34,.15,.57),IVORY)
	_box(Vector3(0,6.95,6.),Vector3(11.49,1.36,1.8),IVORY)
	_sign(Vector3(0,7.04,6.935),"L E A T H E R B Y   L I B R A R I E S",.749,"4e3342")
	frame=home
	_anchor(Vector3(11.,12.9,3.54))
	_box(Vector3(9.19,.42,5.79),Vector3(8.57,.72,.96),"347342")
	_solid(Vector3(9.19,.42,5.79),Vector3(8.57,.84,.96))
	for x in [6.74,9.14,11.54]:
		var p:=Vector3(x,0,5.77)
		_cyl(p+U*1.18,.19,2.32,TRUNK)
		_sphere(p+U*3.6,Vector3(.95,5.48,.95),"24664d")
		_emit("cone",p+U*5.74,Vector3(.88,4.19,.88),"39864c")
	frame=Transform3D.IDENTITY

func _umbrella(at:Vector3,red:bool) -> void:
	_shade(at,3.6,3.1)
	_round_solid(at+U*.4,1.65,.8)
	_round_solid(at+U*1.55,.085,1.5,false)
	_roof_mesh("cone",at+U*2.88,Vector3(3.83,1.16,3.83))
	_cyl(at+U*1.45,.079,2.93,SLATE)
	_cyl(at+U*.75,1.65,.095,"7f4c3d")
	_cyl(at+U*.14,.65,.18,SLATE)
	for i in 4:
		var angle:=i*PI*.5
		var off:=Vector3(cos(angle),0,sin(angle))*1.31
		_cyl(at+off+U*.26,.11,.48,SLATE)
		_cyl(at+off+U*.49,.57,.08,"bb6851")
		_round_solid(at+off+U*.265,.57,.53)
	_emit("cone",at+U*2.88,Vector3(3.83,1.16,3.83),WINE if red else "ff9541")
	for i in 6:
		var a:=i*TAU/6.
		_beam(at+U*3.46,at+Vector3(cos(a)*1.95,2.3,sin(a)*1.95),.034,"ffe3a5")
	_cyl(at+U*3.48,.19,.096,GOLD)

func _piazza() -> void:
	var p := Vector3(-37,0,-11)
	_library()
	_box(p+U*.033,Vector3(31.5,.081,31.5),"b36142")
	var terracotta:=_surf("""
		vec2 q=w.xz-MODEL_MATRIX[3].xz;
		float radius=length(q);
		float bands=abs(fract((radius-.43)/1.76)-.5);
		vec2 uv=q*vec2(1.9,3.8);
		uv.x+=mod(floor(uv.y),2.)*.5;
		float tint=hash(floor(uv));
		vec2 seams=smoothstep(vec2(.466),vec2(.5),abs(fract(uv)-.5));
		float details=1.-smoothstep(.04,.48,length(fwidth(uv)));
		vec3 tile=mix(vec3(.49,.157,.081),vec3(.78,.36,.204),tint);
		tile*=1.-max(seams.x,seams.y)*.4*details;
		tile=mix(tile,vec3(.24,.075,.05),smoothstep(.412,.43,bands));
		tile=mix(tile,vec3(.86,.55,.25),1.-smoothstep(.003,.012,abs(bands-.396)));
		ALBEDO=tile;
		ROUGHNESS=.31;
		""")
	_custom(p+U*.044,Vector3(30.7,.082,30.7),terracotta)
	_fountain(p)
	for i in 4:
		var angle := PI*.25+i*PI*.5
		var dir := Vector3(sin(angle),0,cos(angle))
		_umbrella(p+dir*16.5,i%2==0)
		_lamp(p+dir*13.99,1,false)
		# Segmented, layered stone seating on the ring around the fountain.
		frame=Transform3D(Basis(U,angle),p+dir*9.9)
		_shade(Vector3.ZERO,4.42,1.83)
		_solid(U*.34,Vector3(2.57,.68,.74))
		for j in [-1.,0.,1.]:
			var base:=Vector3(j*.878,0,-.044*j*j)
			for k in 5:
				_box(base+U*(.15+k*.118),Vector3(.85,.122,.74),["c88d69","eaba92","d9976c","efc49e",IVORY][k],Basis(U,j*.089))
		frame=Transform3D.IDENTITY
	for d in [-1,1]:
		_bloomtree(p+Vector3(-17,0,d*8.42),8.4,true)
		_palm(p+Vector3(16.96,0,d*10.61),11.3,d)
		_planter(p+Vector3(d*6.61,0,-14.94))
	var marker:=p+Vector3(-6.61,.63,-14.23)
	_box(marker,Vector3(3.88,1.08,.21),IVORY)
	_sign(marker+S*.125,"ATTALLAH PIAZZA",.389,SLATE)
	_solid(marker,Vector3(3.88,1.08,.21))

const PERIPHERAL_BUILDERS:={
	"dodge":preload("res://world/dodge.gd"),
	"market":preload("res://world/market.gd"),
	"park":preload("res://world/park.gd"),
	"depot":preload("res://world/depot.gd"),
	"storefronts":preload("res://world/storefronts.gd"),
	"plaza_west":preload("res://world/plaza_west.gd")
}
func _orange():
	_flush()
	for business in [["dodge",-167.,-122.,PI*.5],["market",35.,-167.,0.],["depot",-168.,53.,PI*.5],["storefronts",46.,21.,PI],["plaza_west",-46.,21.,PI],["park",169.,0.,-PI*.5]]:
		frame=Transform3D(Basis(U,business[3]),Vector3(business[1],0,business[2])-position)
		PERIPHERAL_BUILDERS[business[0]].new().build(self)
		if business[0]=="dodge":
			for i in [0,1,3,5]:fleet.at(Vector3(30.5,.027,-10.+3.2*i),PI*.5 if i==1 else -PI*.5,[1,0,1,4,7,5][i])
		elif business[0]=="market":
			fleet.at(Vector3(-11.2,.025,8.8),0.,3,"812b30")
			fleet.at(Vector3(-4.8,.025,8.8),PI,2,"c3be98")
			fleet.at(Vector3(8.,.025,8.8),0.,1,"387794")
		_flush()
		frame=Transform3D.IDENTITY

func _horizon() -> void:
	preload("res://world/foothills.gd").build(self)
	for i in 4:
		var rot:=i*PI*.5
		var side:=Basis(U,rot)
		# Match roadway limits with a real edge, leaving the low hills visible.
		frame=Transform3D(side,side*Vector3(0,0,-192.61)-position)
		_box(U*.61,Vector3(385.,.131,.107),"9a938c")
		_box(U*.359,Vector3(385.,.091,.086),"755644")
		for j in range(-40,41):
			_box(Vector3(j*4.8,.377,0.),Vector3(.133,.754,.176),"6d5743")
			if j%3==0:_box(Vector3(j*4.8,.688,.098),Vector3(.15,.067,.026),"ffbd46")
		frame=Transform3D.IDENTITY
		for j in 41:
			var p:=side*Vector3(j*10.-200,0,-_range(198.,206.))-position
			var base:=p+U*_range(2.8,5.6)
			_emit("t",p+U*base.y*.47,Vector3(.524,base.y,.524),"8e614b")
			for k in 6:
				var crown:=base+Vector3(cos(k*2.4)*1.68,(k%3)*.85,sin(k*2.4)*1.68)
				_canopy(crown,Vector3(4.9,4.33,4.2),["216844","428340","73a03d"][k%3])

func _walk(center:Vector3,width:float,depth:float,layer:int) -> void:
	walks.append(Rect2(center.x+position.x-width*.5,center.z+position.z-depth*.5,width,depth))
	var y:=layer*.008
	var surface:=Vector3(width,.028,depth)
	if layer==4:surface.x=5.25
	if layer==2:surface.z=2.85
	_emit("b",center+U*(.012+y),surface+Vector3(.86,0.,.86),"993e30",Basis.IDENTITY,"coping")
	_emit("b",center+U*(.017+y),surface+Vector3(.089,0.,.089),IVORY,Basis.IDENTITY,"stone")
	_emit("b",center+U*(.022+y),surface,"e7bb99",Basis.IDENTITY,"mall")

func _plantgrounds() -> void:
	for d in [-1.,1.]:
		for i in 5:
			var z:float=[-20.,-6.,4.,12.,22.][i]
			var offset:float=d*(7.33+_range(-.34,.34))
			_palm(Vector3(offset,0,z),_range(11.4,15.6),d*_range(.14,1.31))
			if i>0:
				_lamp(Vector3(7.17 if d>0 and z>=12. else d*4.67,0,z-1.89),int(d),d<0 or i<3)
		for z in [-16.,-2.,8.,18.,26.]:
			_bench(Vector3(7.37 if d>0 and z==18. else d*4.87,0,z),-d*PI/2)
		for z in [-16.,.76,10.1,20.2,24.7]:
			_flowerbed(Vector3(8.942 if d>0 and z>9. else d*6.391,0,z),.553,1.34,14)
		for i in 3:
			var z:float=[-17.7,8.7,22.96][i]
			_bloomtree(Vector3(d*(_range(10.1,12.1)+(2.6 if (d<0 and i==2) else .0)),0,z),_range(8.3,10.3),true)
		for z in [-16.,-2.,8.]:
			_lawndetail(Vector3(d*11.,0,z),6.25,4.,115)
		_lawndetail(Vector3(d*19.7,0,22.2),9.,4.1,150)
		_lamp(Vector3(d*15.1,0,-14.8),int(d),true)
		_planter(Vector3(d*9.91,0,-22.06))
		_lamp(Vector3(d*10.2,0,-22.88),int(d),false)
		for j in range(-2,2):
			_palm(Vector3(30. if d>0 else -58.,0,j*20.+_range(-2.3,2.3)),_range(7.,15.),d*.76)
		_palm(Vector3(d*21.5,0,26.),_range(10.,12.),.68*d)
		_lamp(Vector3(d*23.5,0,19.),int(d),false)
	for x in [-52.,-31.,21.,-14.]:
		_bloomtree(Vector3(x,0,26.),_range(6.6,9.4),x<0)
	for z in [-20.,4.]:
		_bloomtree(Vector3(23.,0,z),_range(6.,8.),z>0)
		_umbrella(Vector3(16.,0,z+1.),z>0)
	_lawndetail(Vector3(-40.,0,20.6),14.,3.,160)

func build(_id:=0) -> void:
	if neighborhood:
		for child in get_children():
			remove_child(child)
			# Rapid rematches can rebuild a dozen times before a frame is
			# delivered. Retire the detached physics world immediately.
			if child is StaticBody3D:child.free()
			else:child.queue_free()
		_boxes.clear()
		_cylinders.clear()
		obstacles.clear()
		obstacle_heights.clear()
		swing_points.clear()
		sites.clear()
		transforms.clear()
		walks.clear()
	else:
		_init_materials()
		meshes["grass"]=_blade_mesh(.86,3)
	layout_id=NEIGHBORHOOD.PLAN_ID
	neighborhood=NEIGHBORHOOD.new()
	neighborhood.plan(layout_id)
	position=neighborhood.xyz(neighborhood.offset)
	frame=Transform3D.IDENTITY
	rng.seed=43781
	solids=StaticBody3D.new()
	solids.collision_layer=1
	add_child(solids)
	rooms=preload("res://world/rooms.gd").new()
	rooms.setup(self)
	_solid(Vector3(0,-.47,0)-position,Vector3(410,.94,410),false)
	_custom(Vector3(0,-.12,0)-position,Vector3(420,.24,420),lawnmat)
	fleet.cars.clear()
	gardens.begin()
	neighborhood.draw(self)
	_walk(Vector3(0,0,5.15),7.18,56.7,4)
	_walk(Vector3(-14.,0,-11),94.6,4.6,1)
	_walk(Vector3(-14.,0,15),94.4,5.14,2)
	_walk(Vector3(-39.,0,18.),4.1,29.6,3)
	_walk(Vector3(28.,0,-9.),3.6,47.66,3)
	MALL.memorial(self)
	_piazza()
	_locations()
	transforms.append(Transform3D(Basis.IDENTITY,position))
	sites.append(neighborhood.offset+Vector2(0,-38))
	sites.append_array(preload("res://locations/tour.gd").OUTLYING)
	rng.seed=43781
	_plantgrounds()
	MALL.garlands(self)
	MALL.lawns(self)
	perimeter=true
	_orange()
	preload("res://world/town.gd").new().build(self)
	preload("res://world/wilson.gd").new().build(self)
	preload("res://world/picture_show.gd").new().build(self)
	preload("res://world/pool.gd").new().build(self)
	perimeter=false
	preload("res://world/city_detail.gd").new().build(self)
	gardens.grass(self)
	_flush()
	skyline=true
	_horizon()
	_abyss_sign(Vector3(13.,0,199.)-position,PI,"NOW HIRING","Entry level. Five years required.","2b638f")
	_abyss_sign(Vector3(199.,0,8.)-position,-PI*.5,"UNEMPLOYED ABYSS","Welcome, class of 2026.",WINE)
	_abyss_sign(Vector3(-199.,0,22.)-position,PI*.5,"UNPAID INTERNSHIP","Outstanding exposure.","714a92")
	_abyss_sign(Vector3(36.,0,-199.)-position,0.,"WE WILL CALL YOU","Please stop following up.","2b638f")
	_flush()
	skyline=false
	ART.breeze(self)

func _abyss_sign(p:Vector3,angle:float,heading:String,note:String,ink:String) -> void:
	frame=Transform3D(Basis(U,angle),p)
	for d in [-1,1]:
		_box(Vector3(4.74*d,4.45,0),Vector3(.32,8.9,.35),SLATE)
		_beam(Vector3(4.74*d,3.82,0),Vector3(0,6.,0),.21,SLATE)
	_box(U*7.5,Vector3(15.5,5.7,.52),SLATE)
	_box(U*7.5+S*.3,Vector3(15.,5.2,.07),IVORY)
	_box(U*8.34+S*.37,Vector3(14.71,3.27,.13),ink)
	_sign(U*8.39+S*.47,heading,1.3,"fff5ce")
	_sign(U*5.87+S*.39,note,.83,"292139")
	for i in range(-2,3):
		_beam(Vector3(i*3,10.3,0),Vector3(i*3,10.66,1.),.067,SLATE)
		_box(Vector3(i*3,10.66,1.),Vector3(.65,.19,.5),SLATE)
		_emit("b",Vector3(i*3,10.53,1.),Vector3(.55,.05,.34),IVORY,Basis.IDENTITY,"light")
	frame=Transform3D.IDENTITY
