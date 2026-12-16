extends Node3D
## The match camera and fighters stay in place while the podium's private
## camera views a separate, reusable set on layer 20.
const MASK:=1<<19
const CAST=preload("res://podium_cast.gd")
const ACCENT:=[Color("ffbe24"),Color("9ce0ff"),Color("fe8756")]
const PADS:=[Vector3(0,1.35,.13),Vector3(-3.34,1.017,0),Vector3(3.34,.903,0)]
const FONT:=preload("res://art/Anton.ttf")

var camera:=Camera3D.new()
var cup:=Node3D.new()
var models:Array[Node3D]=[]
var sky:=ShaderMaterial.new()
var glitter:=ShaderMaterial.new()
var gold:=ShaderMaterial.new()
var materials:={}
var cube:=BoxMesh.new()
var previous:Camera3D
var sun:DirectionalLight3D
var old_light_mask:int
var old_shadow_mask:int

func _ready():
	position=Vector3(0,-90,0)
	camera.cull_mask=MASK
	camera.fov=35.5
	camera.far=26.
	add_child(camera)
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f2ebff")
	env.ambient_light_energy=.52
	env.adjustment_enabled=true
	env.adjustment_saturation=1.12
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=4.0
	env.glow_enabled=true
	env.glow_strength=.69
	env.glow_intensity=.42
	camera.environment=env
	_light(Vector3(-32.,-34.,0.),Color("ffeacd"),2.08,true)
	_light(Vector3(-21.,115.,0.),Color("ffc771"),3.11)
	_light(Vector3(-12.,-136.,0.),Color("a29aff"),1.67)
	sky.shader=preload("res://podium_back.gdshader")
	var back:=_piece(self,QuadMesh.new(),Vector3(0,2,-6),sky)
	back.extra_cull_margin=26.
	back.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_palm(-1.,1.)
	_palm(1.,1.14)
	for i in 3:
		_pedestal(i)
		var actor:=CAST.new()
		add_child(actor)
		models.append(actor)
	_trophy()
	_confetti()
	_set_layer()
	hide()

func _light(angle:Vector3,c:Color,energy:float,shadows:=false):
	var lamp:=DirectionalLight3D.new()
	lamp.rotation_degrees=angle
	lamp.light_cull_mask=MASK
	lamp.shadow_caster_mask=MASK
	lamp.light_color=c
	lamp.light_energy=energy
	lamp.shadow_enabled=shadows
	lamp.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	lamp.directional_shadow_max_distance=14.
	lamp.shadow_bias=.035
	lamp.shadow_normal_bias=.58
	add_child(lamp)

func _set_layer():
	for obj in find_children("*","VisualInstance3D",true,false):obj.layers=MASK

func begin(g,rows:Array):
	previous=g.cam
	sun=g.fx.sun
	old_light_mask=sun.light_cull_mask
	old_shadow_mask=sun.shadow_caster_mask
	sun.light_cull_mask&=~MASK
	sun.shadow_caster_mask&=~MASK
	show()
	for i in 3:
		var model=models[i]
		model.dress(rows[i])
		model.position=PADS[i]
		model.rotation.y=PI+[0.,.26,-.26][i]
	_set_layer()
	camera.current=true
	animate(0.)

func finish():
	if is_instance_valid(previous):previous.current=true
	if is_instance_valid(sun):
		sun.light_cull_mask=old_light_mask
		sun.shadow_caster_mask=old_shadow_mask
	previous=null
	sun=null
	hide()

func animate(t:float):
	sky.set_shader_parameter("clock",t)
	glitter.set_shader_parameter("clock",t)
	for i in 3:models[i].present(i,t)
	cup.global_position=models[0].hand_global()
	# Reveal from just off the trophy's shoulder to the full podium.
	var approach:=1.-smoothstep(.33,2.09,t)
	cup.rotation=Vector3(.055*sin(t*3.),.40*approach+.094*sin(t),.05+.06*sin(t*2.31))
	camera.position=Vector3(1.05*approach,3.55-.87*approach,10.3-7.11*approach)
	var focus:=Vector3(-.102*approach,1.32+(1.47+.39*smoothstep(.5,1.37,t))*approach,0.)
	camera.look_at(global_transform*focus)

func _paint(color:Color,glow:=0.)->Material:
	var key:=Vector2i(color.to_rgba32(),roundi(glow*100.))
	if materials.has(key):return materials[key]
	var m:=StandardMaterial3D.new()
	m.albedo_color=color
	m.roughness=.54
	if glow>0.:
		m.emission_enabled=true
		m.emission=color
		m.emission_energy_multiplier=glow
	materials[key]=m
	return m

func _piece(parent:Node3D,shape:Mesh,p:Vector3,mat:Material)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.mesh=shape
	part.position=p
	part.material_override=mat
	parent.add_child(part)
	return part

func _box(parent:Node3D,p:Vector3,dims:Vector3,c:Color,glow:=0.)->MeshInstance3D:
	var part:=_piece(parent,cube,p,_paint(c,glow))
	part.scale=dims
	return part

func _pedestal(i:int):
	var node:=Node3D.new()
	add_child(node)
	node.position=PADS[i]
	var dark:=Color("121833")
	var border:=Color("34315d")
	var c:Color=ACCENT[i]
	var y:=Vector3.UP
	var z:=Vector3.BACK
	_box(node,-y*1.60,Vector3(3.20,3.17,1.81),dark)
	_box(node,-y*.06,Vector3(3.31,.12,1.90),border)
	_box(node,-y*.024,Vector3(3.27,.022,1.89),c,.29)
	_box(node,-y*.004,Vector3(3.02,.02,1.69),dark)
	_box(node,-y*.118,Vector3(3.26,.033,1.867),c,1.8)
	var plaque:=Label3D.new()
	plaque.font=FONT
	plaque.font_size=82
	plaque.text=str(i+1)
	plaque.pixel_size=.0053 if i==0 else .0038
	plaque.outline_size=8
	plaque.modulate=c
	plaque.billboard=BaseMaterial3D.BILLBOARD_DISABLED
	plaque.position=Vector3(0,-.369 if i==0 else -.30,.979)
	plaque.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(plaque)
	for d in [-1.,1.]:
		for k in 5:
			var x:float=d*(.41+k*.196)
			_box(node,Vector3(x,-.333,.914),Vector3(.064,.348,.04),border).rotation.z=-.53*d
		for k in 3:
			var x:float=d*(1.109+k*.148)
			_box(node,Vector3(x,-.258,.944),Vector3(.082,.151,.043),c,.76).rotation.z=-.53*d
		_box(node,Vector3(d*1.48,-.63,.919),Vector3(.029,.917,.02),c,.61)
		_box(node,Vector3(d*1.1,.006,.67),Vector3(.52,.012,.032),c,1.25)
	var shadow:=StandardMaterial3D.new()
	shadow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.albedo_color=Color(.004,.005,.017,.58)
	var disk:=CylinderMesh.new()
	disk.height=.006
	disk.top_radius=.57
	disk.bottom_radius=.57
	var contact:=_piece(node,disk,y*.008+z*.01,shadow)
	contact.scale.z=.56
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _turn(points:Array,mat:Material):
	# A single revolved profile includes the inside of the bowl and rolled lip.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in points.size()-1:
		var a:Vector2=points[j]
		var b:Vector2=points[j+1]
		var slope:Vector2=(b-a).normalized()
		for k in 40:
			for step in [0,1,2,1,3,2]:
				var u:float=TAU*(k+step%2)/40.
				var v:=Vector3(cos(u),0,sin(u))
				var p:Vector2=b if step>1 else a
				st.set_normal((v*slope.y-Vector3.UP*slope.x).normalized())
				st.add_vertex(v*p.x+Vector3.UP*p.y)
	_piece(cup,st.commit(),Vector3.ZERO,mat)

func _rod(a:Vector3,b:Vector3,r:float):
	var shape:=CylinderMesh.new()
	shape.top_radius=r
	shape.bottom_radius=r
	shape.radial_segments=10
	shape.rings=0
	shape.height=a.distance_to(b)+r*.24
	var piece:=_piece(cup,shape,(a+b)*.5,gold)
	piece.quaternion=Quaternion(Vector3.UP,a.direction_to(b))

func _trophy():
	add_child(cup)
	gold.shader=preload("res://podium_metal.gdshader")
	_turn([Vector2(.0,-.23),Vector2(.176,-.23),Vector2(.187,-.22),Vector2(.177,-.19),
		Vector2(.144,-.139),Vector2(.142,-.118),Vector2(.10,-.094),Vector2(.051,-.081),
		Vector2(.045,.075),Vector2(.083,.104),Vector2(.085,.139),Vector2(.052,.153),
		Vector2(.079,.185),Vector2(.131,.21),Vector2(.179,.246),Vector2(.229,.311),
		Vector2(.256,.427),Vector2(.269,.498),Vector2(.291,.511),Vector2(.291,.533),
		Vector2(.28,.546),Vector2(.255,.539),Vector2(.249,.503),Vector2(.228,.382),
		Vector2(.202,.313),Vector2(.118,.26),Vector2(0,.228)],gold)
	_turn([Vector2(.188,-.209),Vector2(.164,-.161)],_paint(Color("172046")))
	_turn([Vector2(.272,.473),Vector2(.275,.484)],_paint(Color("bd661b")))
	for side in [-1.,1.]:
		var start:=Vector3(.249*side,.445,0)
		for k in range(1,13):
			var u:=k/12.
			var point:=Vector3(side*(.248+.165*sin(u*PI)-.133*u*u),.445+.088*sin(PI*1.59*u)-.127*u,0)
			_rod(start,point,.026)
			start=point
	_laurels()
	var medallion:=CylinderMesh.new()
	medallion.height=.041
	medallion.top_radius=.104
	medallion.bottom_radius=.104
	_piece(cup,medallion,Vector3(0,.369,.245),_paint(Color("182041"))).rotation.x=PI*.5+.208
	var badge:=Label3D.new()
	badge.font=FONT
	badge.font_size=78
	badge.text="1"
	badge.outline_size=0
	badge.pixel_size=.00198
	badge.modulate=Color("ffde45")
	badge.position=Vector3(0,.364,.269)
	badge.rotation.x=.208
	cup.add_child(badge)

# Folded leaves hug the front of the bowl around the embossed number.
func _laurels():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.,1.]:
		for j in 6:
			var theta:float=.08+j*.245
			var p:=Vector2(.155*sin(theta),.391-.136*cos(theta))
			var axis:=Vector2(cos(theta),sin(theta))
			var shape:=[p,p+axis*.05+axis.orthogonal()*.036,p+axis*.032,p+axis*.052-axis.orthogonal()*.028]
			for index in [0,1,2,0,2,3]:
				var v:Vector2=shape[index]
				var r:=.256+(v.y-.40)*.243+(.018 if index==2 else 0.)
				var point:=Vector3(side*v.x,v.y,sqrt(r*r-v.x*v.x))
				st.set_color(Color("ffed73") if index in [1,2] else Color("aa4d0b"))
				st.add_vertex(point)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	_piece(cup,st.commit(),Vector3.ZERO,mat)

func _confetti():
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.use_colors=true
	mm.mesh=QuadMesh.new()
	mm.instance_count=298
	mm.custom_aabb=AABB(Vector3(-10,-2,-5),Vector3(20,10,7))
	var palette:=[Color("ffe056"),Color("fff3c0"),Color("ff2866"),Color("66e2ff"),Color("f18b40")]
	var rng:=RandomNumberGenerator.new()
	rng.seed=5624
	for i in mm.instance_count:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_color(i,palette[i%palette.size()].srgb_to_linear())
		mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	glitter.shader=preload("res://podium_confetti.gdshader")
	var drawer:=MultiMeshInstance3D.new()
	drawer.multimesh=mm
	drawer.material_override=glitter
	drawer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drawer)

func _palm(side:float,s:float):
	# Hand-shaped serrated palm silhouettes frame the concert lights.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top:=Vector3(6.55*side,3.5*s,-4.)
	var base:=top+Vector3(.96*side,-5.,0)
	for p in [base-Vector3.RIGHT*.20,top-Vector3.RIGHT*.08,base+Vector3.RIGHT*.20,base+Vector3.RIGHT*.20,top-Vector3.RIGHT*.08,top+Vector3.RIGHT*.08]:st.add_vertex(p)
	for k in 11:
		var angle:=k*2.4
		var len_:float=1.6+.53*cos(1.2*k)
		for j in 19:
			var f:=j/19.
			var v:=Vector3(cos(angle)*f,sin(angle)*.78*f+.75*f-.92*f*f,0)
			var p:=top+v*len_
			var along:=Vector3(cos(angle),sin(angle)*.78+.75-1.84*f,0)
			var b:=p+along*len_/18.
			var width:=.227*pow(sin(PI*f),.79)
			for d in [-1.,1.]:
				var tip:Vector3=p+Vector3(-along.y,along.x,0).normalized()*width*d+along*.17
				st.add_vertex(p)
				st.add_vertex(b)
				st.add_vertex(tip)
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("341d60")
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	_piece(self,st.commit(),Vector3.ZERO,mat).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
