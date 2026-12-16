extends MeshInstance3D
## Every pooled fighter keeps one hidden mesh. Three spotted caps, tapered
## orbit trails and the airborne spores share one draw and one shader.
const NAME:=&"ShroomWake"
const SHADER=preload("res://trip_effect.gdshader")
static var shared:ArrayMesh
var _age:=0.
var _after:=0.
var _outcome:=0.
var _seed:=0.

static func bind(actor:Node3D):
	var wake=actor.get_node_or_null(NodePath(NAME))
	if not wake:
		wake=new()
		wake.name=NAME
		actor.add_child(wake)
	wake.clear()
	wake._seed=actor.number*.381966
	return wake

func _init():
	if not shared:shared=_wake_mesh()
	mesh=shared
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_range_end=64.
	hide()

func begin():
	_age=0.
	_after=0.
	_outcome=0.
	_update()
	show()

func clear():
	hide()
	_age=0.
	_after=0.
	_outcome=0.

func resolve(roll:float):
	# The normal effect ends with immunity. Gold blooms briefly when the
	# lasting boost is granted. Red lasts throughout the double-hit window.
	if roll>=.20:
		clear()
		return
	_outcome=-1. if roll<.10 else 1.
	_after=0.
	_update()
	show()

func step(dt:float,trip:float,nightmare:float):
	_age+=dt
	if _outcome==0.:
		if trip<=0.:clear()
	elif _outcome<0.:
		if nightmare<=0.:clear()
	else:
		_after+=dt
		if _after>=1.15:clear()
	if visible:_update()

func _update():
	set_instance_shader_parameter(&"phase",Vector4(_age,_outcome,_after,_seed))

static func _wake_mesh()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# UV2 holds (primitive family, index within family). Each triangle is
	# assembled only once. Animation runs on a simulation clock in the shader.
	for family in 3:
		var n:=27 if family==2 else 3
		var segments:=24 if family==0 else 1
		for id in n:
			st.set_uv2(Vector2(family,id))
			for j in segments:
				for uv in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
					var coords:=Vector2((j+uv.x)/segments,uv.y)
					st.set_uv(coords)
					st.add_vertex(Vector3(coords.x,coords.y,id*.01))
	var material:=ShaderMaterial.new()
	material.shader=SHADER
	var result:=st.commit()
	result.custom_aabb=AABB(Vector3(-1.7,-.5,-1.7),Vector3(3.4,4.,3.4))
	result.surface_set_material(0,material)
	return result
