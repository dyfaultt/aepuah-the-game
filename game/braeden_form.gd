extends Node3D
## Solid hooded Reaper, articulated on Braeden's original animation rig.
## The surrounding insect storm remains instanced and shell-compatible.
const REAPER=preload("res://braeden_reaper.gd")
const COUNTS:=[45,12,12,12,12,12,8,8,6,6,5,5]
static var _fly_mesh:ArrayMesh
static var _samples:Array[PackedVector3Array]=[]
static var _normals:Array[PackedVector3Array]=[]
var _parts:Array[MultiMeshInstance3D]=[]
var _bones:Array[MeshInstance3D]=[]
var _paint:ShaderMaterial
var _headphones:Node3D
var _headphone_material:StandardMaterial3D
var _eyes:Node3D
var _presence:Node3D
var _reaper_parts:Array[Node3D]=[]
var _solid_meshes:Array[MeshInstance3D]=[]
var _last_disperse:=-1.
var _scythe:Node3D
var _cape:MeshInstance3D
var _arrival:=1.

static func insect_mesh()->ArrayMesh:
	if not _fly_mesh:_fly_mesh=_make_fly()
	return _fly_mesh

func bind_rig(bones:Array[MeshInstance3D]):
	_bones.assign(bones)
	if not _fly_mesh:_fly_mesh=_make_fly()
	if _samples.is_empty():_sample_surface(bones)
	_paint=ShaderMaterial.new()
	_paint.shader=preload("res://braeden_form.gdshader")
	var rng:=RandomNumberGenerator.new()
	rng.seed=208914
	for part in bones.size():
		var solid:=REAPER.part(part)
		add_child(solid)
		_reaper_parts.append(solid)
		if part==5:_scythe=solid.get_node("Scythe")
		for piece in solid.find_children("*","MeshInstance3D",true,false):_solid_meshes.append(piece)
		var batch:=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_custom_data=true
		batch.mesh=_fly_mesh
		batch.instance_count=COUNTS[part]
		for i in batch.instance_count:
			var n:=_normals[part][i]
			var along:=n.cross(Vector3.RIGHT if absf(n.y)>.9 else Vector3.UP).normalized()
			var axis:=Basis(along,n,n.cross(along)).rotated(n,rng.randf()*TAU)
			var size:=rng.randf_range(.8,1.3)
			var plating:=.25+rng.randf()*.35
			batch.set_instance_transform(i,Transform3D(axis.scaled(Vector3.ONE*size),_samples[part][i]+n*plating))
			batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
		var cloud:=MultiMeshInstance3D.new()
		cloud.name="FlyBody"+str(part)
		cloud.multimesh=batch
		cloud.material_override=_paint
		cloud.custom_aabb=bones[part].mesh.get_aabb().grow(.85)
		cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(cloud)
		_parts.append(cloud)
	_cape=preload("res://braeden_cape.gd").new()
	add_child(_cape)
	_headphones=Node3D.new()
	add_child(_headphones)
	_eyes=Node3D.new()
	add_child(_eyes)
	_presence=preload("res://braeden_presence.gd").new()
	add_child(_presence)
	_presence.bind_mesh(_fly_mesh)
	reset()

static func _sample_surface(bones:Array[MeshInstance3D]):
	var rng:=RandomNumberGenerator.new()
	rng.seed=72831
	for part in bones.size():
		var data:=bones[part].mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
		var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		var areas:=PackedFloat32Array()
		var total:=0.
		for tri in range(0,indices.size(),3):
			var a:=vertices[indices[tri]]
			var b:=vertices[indices[tri+1]]
			var c:=vertices[indices[tri+2]]
			total+=(b-a).cross(c-a).length()*.5
			areas.append(total)
		var samples:=PackedVector3Array()
		var outward:=PackedVector3Array()
		for i in COUNTS[part]:
			var triangle:=mini(areas.bsearch(rng.randf()*total),areas.size()-1)*3
			var a:=indices[triangle]
			var b:=indices[triangle+1]
			var c:=indices[triangle+2]
			var u:=sqrt(rng.randf())
			var v:=rng.randf()
			var weights:=Vector3(1.-u,u*(1.-v),u*v)
			samples.append(vertices[a]*weights.x+vertices[b]*weights.y+vertices[c]*weights.z)
			outward.append((normals[a]*weights.x+normals[b]*weights.y+normals[c]*weights.z).normalized())
		_samples.append(samples)
		_normals.append(outward)

static func _make_fly()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Thorax, abdomen, and compound eyes are faceted volumes, not billboard dots.
	for shape:Vector4 in [Vector4(0.,0.,-.010,.012),Vector4(0.,0.,.010,.009),Vector4(-.006,.003,.016,.005),Vector4(.006,.003,.016,.005)]:
		var center:=Vector3(shape.x,shape.y,shape.z)
		var rad:=Vector3(shape.w,shape.w*.8,shape.w*1.25)
		var eye:=shape.w<.006
		st.set_uv(Vector2(0.,1. if eye else 0.))
		var corners:=[Vector3.UP,Vector3.DOWN,Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]
		for face in [Vector3i(0,3,4),Vector3i(0,5,3),Vector3i(0,2,5),Vector3i(0,4,2),Vector3i(1,4,3),Vector3i(1,3,5),Vector3i(1,5,2),Vector3i(1,2,4)]:
			for id in [face.x,face.y,face.z]:
				st.set_normal(corners[id])
				st.add_vertex(center+corners[id]*rad)
	for side:float in [-1.,1.]:
		st.set_uv(Vector2(0.,2.))
		st.set_normal(Vector3.UP)
		var wing:=[Vector3(side*.005,.006,.003),Vector3(side*.034,.009,-.014),Vector3(side*.030,.006,-.028),Vector3(side*.009,.004,-.014)]
		for id in [0,1,2,0,2,3]:st.add_vertex(wing[id])
	return st.commit()

func _make_headphones():
	_headphones=Node3D.new()
	add_child(_headphones)
	_headphone_material=StandardMaterial3D.new()
	_headphone_material.albedo_color=Color("17232a")
	_headphone_material.metallic=.62
	_headphone_material.roughness=.29
	# Braeden wears his headset around his neck, not over the crown. Keep
	# its recognizable lime ear rings suspended in the insect shoulders.
	var band:=TorusMesh.new()
	band.inner_radius=.174
	band.outer_radius=.194
	band.rings=20
	band.ring_segments=5
	var hoop:=MeshInstance3D.new()
	hoop.mesh=band
	hoop.material_override=_headphone_material
	hoop.position=Vector3(0.,.58,.025)
	hoop.scale=Vector3(1.,1.,.72)
	_headphones.add_child(hoop)
	var lime:=StandardMaterial3D.new()
	lime.albedo_color=Color("a8cf32")
	lime.emission_enabled=true
	lime.emission=Color("4d6816")
	lime.emission_energy_multiplier=.5
	for side:float in [-1.,1.]:
		var ear:=MeshInstance3D.new()
		var cup:=SphereMesh.new()
		cup.radius=.070
		cup.height=.14
		cup.radial_segments=12
		cup.rings=6
		ear.mesh=cup
		ear.material_override=_headphone_material
		ear.position=Vector3(side*.128,.49,-.145)
		ear.rotation=Vector3(.24,-side*.36,0.)
		ear.scale=Vector3(.94,1.,.45)
		_headphones.add_child(ear)
		var ring:=MeshInstance3D.new()
		var rim:=TorusMesh.new()
		rim.inner_radius=.056
		rim.outer_radius=.065
		rim.rings=20
		rim.ring_segments=5
		ring.mesh=rim
		ring.material_override=lime
		ring.rotation.x=PI*.5
		ring.position.z=-.077
		ear.add_child(ring)

func reset():
	hide()
	_arrival=1.
	if _cape:_cape.reset()
	if _presence:_presence.reset()
	if _paint:
		_paint.set_shader_parameter(&"scatter",0.)
		_paint.set_shader_parameter(&"wake",Vector3.ZERO)
		_paint.set_shader_parameter(&"world_wake",Vector3.ZERO)
		_paint.set_shader_parameter(&"fury",0.)

func erupt():
	_arrival=0.

func _make_eyes():
	_eyes=Node3D.new()
	add_child(_eyes)
	var glow:=StandardMaterial3D.new()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color=Color("c4f444")
	glow.emission_enabled=true
	glow.emission=Color("9cda24")
	glow.emission_energy_multiplier=1.6
	for side:float in [-1.,1.]:
		var slit:=MeshInstance3D.new()
		var shape:=SphereMesh.new()
		shape.radius=.038
		shape.height=.076
		shape.radial_segments=10
		shape.rings=5
		slit.mesh=shape
		slit.material_override=glow
		slit.position=Vector3(side*.064,.184,-.167)
		slit.scale=Vector3(1.15,.28,.30)
		slit.rotation.z=side*.23
		_eyes.add_child(slit)

func follow(rig,mode:String,p:float,dt:=0.):
	if not is_inside_tree():return
	_arrival+=dt
	var inverse:=global_transform.affine_inverse()
	for part in _parts.size():
		_parts[part].transform=inverse*_bones[part].global_transform
		_reaper_parts[part].transform=_parts[part].transform
	_headphones.transform=inverse*_bones[0].global_transform
	_eyes.transform=inverse*_bones[1].global_transform
	if _cape:_cape.follow(_bones[0].global_transform,dt)
	# The shaft stays gripped at the animated wrist while its broad blade
	# faces the action instead of turning edge-on with every forearm roll.
	if _scythe:
		var sweep:=Vector3(-.08,0.,-.15)
		if mode=="hit":
			var wind:=smoothstep(.04,.27,p)*(1.-smoothstep(.32,.46,p))
			var cut:=smoothstep(.30,.48,p)*(1.-smoothstep(.66,.96,p))
			sweep=Vector3(-.25*wind+.45*cut,(-.8*wind+1.7*cut) if rig.combo_stage==1 else -.35*cut,-.15-.5*wind+.75*cut)
		elif mode in ["dodge","airdash"]:sweep.x=-.65*sin(p*PI)
		_scythe.global_transform=Transform3D(rig.global_basis*Basis.from_euler(sweep),rig.limb_global("hand_r"))
	var scatter:=.025
	var wake:=Vector3.ZERO
	var fury:=.15
	var disperse:=0.
	if mode in ["dodge","airdash"]:
		disperse=sin(PI*p)
		scatter=1.1*disperse
		wake=rig.global_basis*(-rig.dodge_vec*.43*disperse)
	elif mode=="cast" and rig.skill==1:
		disperse=sin(PI*p)
		scatter=1.2*disperse
	elif mode=="hit":
		scatter=[.06,.13,.18,.20][clampi(rig.combo_stage,0,3)]*sin(PI*p)
		fury=.65*sin(PI*p)
	elif mode=="run":wake=rig.global_basis*(-rig.step_vec*.004)
	if _arrival<.65:
		scatter=maxf(scatter,(1.-smoothstep(.08,.65,_arrival))*.60)
		fury=1.
	_headphones.scale*=1.-.62*disperse
	_eyes.visible=disperse<.70
	if not is_equal_approx(disperse,_last_disperse):
		for piece in _solid_meshes:piece.transparency=.72*disperse
		if _cape:_cape.transparency=.72*disperse
		_last_disperse=disperse
	_paint.set_shader_parameter(&"scatter",scatter)
	_paint.set_shader_parameter(&"world_wake",wake)
	_paint.set_shader_parameter(&"fury",fury)
	_presence.animate(rig,mode,p,_arrival)
