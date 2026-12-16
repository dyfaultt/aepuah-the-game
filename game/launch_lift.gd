extends Node3D
## All structure is local to the spawn. Static hardware is batched by mesh.
## The elevator, outer ratchet and upper collar move independently of the shaft.
const Y:=Vector3.UP
const WHITE:="e7fcff"
const GOLD:="ffb735"
const CYAN:="41deff"
const STEEL:="677b9f"
const GUN:="273455"
const DARK:="0c1123"
const INK:="05091b"
const HEIGHT:=34.
var platform:=Node3D.new()
var chamber:=Node3D.new()
var drive:=Node3D.new()
var dock:=Node3D.new()
var iris:=Node3D.new()
var shutters:=Node3D.new()
var beam:=MeshInstance3D.new()
var motes:=MultiMeshInstance3D.new()
var metal:=ShaderMaterial.new()
var mist:=ShaderMaterial.new()
var dust:=ShaderMaterial.new()
var fill:=OmniLight3D.new()
var back:=OmniLight3D.new()
var overhead:=SpotLight3D.new()
var dark:=Environment.new()
var bucket:={}
var forms:={}
var seed_rng:=RandomNumberGenerator.new()

func _ready():
	hide()
	seed_rng.seed=77291
	add_child(platform)
	add_child(chamber)
	add_child(dock)
	platform.add_child(drive)
	chamber.add_child(iris)
	chamber.add_child(shutters)
	metal.shader=preload("res://launch_metal.gdshader")
	forms["box"]=BoxMesh.new()
	for segments in [8,20,96]:
		var cylinder:=CylinderMesh.new()
		cylinder.height=1.
		cylinder.radial_segments=segments
		cylinder.rings=0
		forms[segments]=cylinder
	_build_platform()
	_build_chamber()
	_build_lights()
	_build_fx()

func _add(shape,at:Vector3,sz:Vector3,col:String,brightness:=0.,basis:=Basis.IDENTITY):
	if not bucket.has(shape):bucket[shape]=[]
	var instance:Transform3D=Transform3D(basis*Basis.from_scale(sz),at)
	bucket[shape].append([instance,Color(Color(col).srgb_to_linear(),brightness)])

func _submit(parent:Node3D):
	for shape in bucket:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=forms[shape]
		mm.use_colors=true
		mm.instance_count=bucket[shape].size()
		for i in mm.instance_count:
			var slot:Array=bucket[shape][i]
			mm.set_instance_transform(i,slot[0])
			mm.set_instance_color(i,slot[1])
		var group:=MultiMeshInstance3D.new()
		group.multimesh=mm
		group.material_override=metal
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(group)
	bucket.clear()

func _disc(y:float,r:float,h:float,col:String,light:=0.):
	_add(96,Y*y,Vector3(2.*r,h,2.*r),col,light)

func _arc(y:float,r:float,w:float,col:String,light:=0.,flatten:=1.):
	var key:=Vector2(r,w)
	if not forms.has(key):
		var hoop:=TorusMesh.new()
		hoop.inner_radius=r-w*.5
		hoop.outer_radius=r+w*.5
		hoop.rings=96
		hoop.ring_segments=8
		forms[key]=hoop
	_add(key,Y*y,Vector3(1.,flatten,1.),col,light)

func _radial(a:float,y:float,r:float,sz:Vector3,col:String,light:=0.,tilt:=0.):
	var axis:=Basis(Y,a)
	_add("box",axis*Vector3(0.,y,r),sz,col,light,axis*Basis(Y,tilt))

func _build_platform():
	# Flush ceramic deck, bronze trim, recessed light pipes, chevrons and studs.
	_disc(-.18,1.79,.30,GUN)
	_disc(-.112,1.62,.178,DARK)
	_disc(-.027,1.38,.048,STEEL)
	_disc(-.011,.966,.016,GUN)
	_disc(-.006,.73,.011,DARK)
	_arc(-.002,1.74,.08,STEEL,.0,.34)
	_arc(-.009,1.665,.05,GOLD,.79,.48)
	_arc(-.001,1.405,.082,CYAN,.81,.31)
	_arc(-.002,1.32,.037,DARK,.0,.31)
	_arc(.002,1.043,.015,DARK)
	_arc(-.001,.974,.043,DARK,.0,.25)
	_arc(.001,.919,.022,WHITE,.59,.4)
	_arc(.002,.723,.013,STEEL,.12,.34)
	for j in 72:
		var a:=j*TAU/72.
		if j%9<7:
			_radial(a,-.006,1.535,Vector3(.068,.026,.167),GOLD,.25,.31)
		else:
			_radial(a,-.006,1.535,Vector3(.087,.026,.134),STEEL)
		if j%3==0:
			_radial(a,.001,1.205,Vector3(.014,.01,.292),DARK)
			_add(8,Basis(Y,a)*Vector3(.089,.005,1.267),Vector3(.046,.024,.046),GUN)
			_add(8,Basis(Y,a)*Vector3(-.089,.005,1.267),Vector3(.046,.024,.046),GUN)
		_radial(a,.001,.823,Vector3(.012,.012,.064 if j%3==0 else .033),CYAN if j%3==0 else STEEL,.46)
	# A small four-point compass rose lies beneath the player's boots.
	for j in 4:
		var a:=j*PI*.5
		_radial(a,.001,.497,Vector3(.082,.013,.314),STEEL)
		for d in [-1.,1.]:
			_radial(a+d*.102,.003,.592,Vector3(.046,.014,.181),WHITE,.23,-d*.68)
	for j in 12:
		var a:=j*TAU/12.
		_radial(a,-.175,1.773,Vector3(.74,.26,.045),DARK)
		_radial(a,-.149,1.801,Vector3(.53,.055,.021),GOLD,.8)
		_radial(a,-.312,1.693,Vector3(.62,.135,.198),GUN)
		_radial(a,-.42,1.337,Vector3(.398,.366,.55),STEEL)
		_radial(a,-.56,1.401,Vector3(.236,.443,.119),DARK)
	_disc(-.52,1.34,.45,DARK)
	_disc(-.79,1.13,.15,STEEL)
	_disc(-.926,.86,.18,GUN)
	_disc(-1.31,.655,.86,STEEL)
	_disc(-12.,.525,22.5,DARK)
	_arc(-.47,1.39,.041,CYAN,.93)
	_arc(-.694,1.29,.099,GOLD,.84)
	_submit(platform)
	for j in 32:
		var a:=j*TAU/32.
		_radial(a,-.368,1.785,Vector3(.21,.127,.178),STEEL)
		_radial(a,-.367,1.893,Vector3(.14,.083,.063),CYAN if j%4==0 else GUN,.95 if j%4==0 else 0.)
	_arc(-.47,1.797,.115,GUN)
	_submit(drive)
	# Fixed annular street socket masks the seam as the platform locks in.
	_disc(-.063,1.91,.057,INK)
	_arc(-.021,1.891,.122,STEEL,.0,.29)
	_arc(-.024,1.813,.043,GOLD,.68,.31)
	for i in 24:
		_radial(i*TAU/24.,-.013,1.887,Vector3(.062,.027,.14),GUN)
	_submit(dock)

func _build_chamber():
	# Separate ribs, cable runs and repeating collars make the climb readable.
	# Dark gaps between the industrial ribs carry the eye down into the abyss.
	for j in 32:
		var a:=j*TAU/32.
		_radial(a,-22.,7.9,Vector3(1.61,71.,.36),INK)
		_radial(a,-22.,7.51,Vector3(.36,72.,.44),GUN)
		_radial(a,-22.,7.25,Vector3(.12,71.,.082),DARK)
		if j%4==0:
			for d in [-1.,1.]:
				var pos:=Basis(Y,a)*Vector3(.32*d,-22.,5.78)
				_add(8,pos,Vector3(.061,65.,.061),STEEL)
		if j%4==2:
			_radial(a,-22.,6.91,Vector3(.097,54.,.11),CYAN,.38)
		for k in 11:
			var y:=float(-5*k)
			var near:=j%4==0
			_radial(a,y,7.24,Vector3(1.46,.71,.57),DARK)
			_radial(a,y+.234,6.9,Vector3(1.47,.076,.21),STEEL)
			_radial(a,y-.22,6.92,Vector3(1.46,.063,.21),GUN)
			_radial(a,y-.02,6.874,Vector3(1.085 if near else .644,.073,.213),GOLD if near else CYAN,.86 if near else .24)
			_radial(a,y-1.56,7.315,Vector3(1.28,1.845,.43),GUN if near else DARK)
			if near:
				_radial(a,y-.384,6.29,Vector3(1.05,.12,1.66),STEEL)
				for d in [-1.,1.]:
					_radial(a+d*.064,y-1.27,6.61,Vector3(.097,1.54,.097),GOLD,.36)
			elif j%2==1:
				_radial(a,y-2.71,7.045,Vector3(.083,3.91,.135),CYAN,.29)
	for j in 8:
		var a:=j*TAU/8.
		_add(8,Basis(Y,a)*Vector3(0,-26.,4.96),Vector3(.105,61.,.105),GUN)
		for k in 14:
			var y:=-float(k)*4.2
			_radial(a,y,4.96,Vector3(.167,.29,.17),STEEL)
			_radial(a,y+.055,4.96,Vector3(.175,.033,.178),GOLD,.91)
	_disc(-59.,8.,1.,INK)
	_disc(1.34,8.2,.29,DARK)
	_disc(1.12,2.39,.24,WHITE,1.)
	_arc(.83,2.63,.35,STEEL)
	_arc(.72,2.31,.11,WHITE,.98)
	_arc(.75,3.08,.12,CYAN,.92)
	_arc(.68,4.288,.35,GUN)
	_submit(chamber)
	for j in 28:
		var a:=j*TAU/28.
		_radial(a,.71,3.71,Vector3(.56,.203,1.645),GUN,0.,.18)
		_radial(a,.559,3.46,Vector3(.27,.102,.451),WHITE,.93,.18)
	_submit(iris)
	# The last shot looks up through retracting steel iris blades.
	for j in 16:
		var a:=j*TAU/16.
		_radial(a,.576,2.42,Vector3(.93,.165,1.508),GUN if j%2 else STEEL,0.,-.37)
		_radial(a-.095,.485,1.93,Vector3(.38,.043,.505),DARK,0.,-.37)
		_radial(a-.065,.471,1.87,Vector3(.18,.057,.109),GOLD,.79,-.37)
	_submit(shutters)

func _build_lights():
	dark.background_mode=Environment.BG_COLOR
	dark.background_color=Color("030615")
	dark.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	dark.ambient_light_color=Color("889dcc")
	dark.ambient_light_energy=.22
	dark.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	dark.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	dark.tonemap_white=4.25
	dark.fog_enabled=true
	dark.fog_density=.041
	dark.fog_light_color=Color("093456")
	dark.fog_light_energy=.32
	dark.fog_height=-30.
	dark.fog_height_density=.17
	dark.glow_enabled=true
	dark.glow_strength=1.41
	dark.glow_intensity=.88
	dark.glow_bloom=.045
	dark.adjustment_enabled=true
	dark.adjustment_contrast=1.13
	dark.adjustment_saturation=1.13
	platform.add_child(fill)
	fill.light_color=Color("ffe4ca")
	fill.omni_range=4.9
	fill.position=Vector3(-1.,2.13,-1.41)
	platform.add_child(back)
	back.position=Vector3(.81,1.65,1.03)
	back.light_color=Color("59dfff")
	back.omni_range=4.36
	platform.add_child(overhead)
	overhead.position=Vector3(0.,5.,-.338)
	overhead.rotation.x=-PI*.5
	overhead.spot_angle=24.
	overhead.spot_range=8.5
	overhead.spot_attenuation=1.1
	overhead.shadow_enabled=true
	overhead.shadow_bias=.044
	overhead.light_color=Color("d3f8ff")
	overhead.light_energy=17.

func _build_fx():
	beam.mesh=QuadMesh.new()
	beam.mesh.size=Vector2(2,2)
	beam.extra_cull_margin=512.
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist.shader=preload("res://launch_beam.gdshader")
	mist.render_priority=-32
	beam.material_override=mist
	chamber.add_child(beam)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.instance_count=684
	mm.custom_aabb=AABB(Vector3(-7,-5,-7),Vector3(14,21,14))
	for i in mm.instance_count:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_custom_data(i,Color(seed_rng.randf(),seed_rng.randf(),seed_rng.randf(),seed_rng.randf()))
	motes.multimesh=mm
	dust.shader=preload("res://launch_motes.gdshader")
	motes.material_override=dust
	motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	platform.add_child(motes)

func animate(t:float,lift:float,outside:bool):
	platform.transform=Transform3D(Basis.IDENTITY,Y*lift)
	chamber.visible=not outside
	dock.visible=outside
	drive.rotation.y=t*.49
	iris.rotation.y=-t*.26
	var retract:=smoothstep(5.49,6.78,t)
	var aperture:=.52+1.12*retract
	shutters.rotation.y=t*.12+retract*.43
	shutters.scale=Vector3(aperture,1.,aperture)
	overhead.visible=not outside
	fill.light_energy=.71 if outside else 1.61+smoothstep(2.,4.,t)*.24
	back.light_energy=.33 if outside else 2.32-1.78*smoothstep(5.54,5.82,t)
	mist.set_shader_parameter("deck",platform.global_position)
	mist.set_shader_parameter("opening",1.02-lift)
	mist.set_shader_parameter("lift_time",t)
	dust.set_shader_parameter("lift_time",t)
	dust.set_shader_parameter("height",lift)
	dust.set_shader_parameter("surface",1. if outside else 0.)
	motes.visible=t<8.3
