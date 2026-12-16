extends RefCounted
## Nine flies share a single surface. UV identifies the fly and its moving parts.
const COUNT:=9
enum { BODY, EYES, WINGS }
static var swarm:ArrayMesh

static func _build()->ArrayMesh:
	var ball:=SphereMesh.new()
	ball.radius=1.
	ball.height=2.
	ball.radial_segments=7
	ball.rings=3
	var data:=ball.get_mesh_arrays()
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var offset:=0
	for fly in COUNT:
		for part in [BODY,EYES,WINGS]:
			st.set_uv(Vector2(fly,part))
			for side:float in [-1.,1.]:
				var center:=Vector3.ZERO
				var radius:=Vector3(.018,.020,.033)
				var tilt:=Basis.IDENTITY
				if part==EYES:
					center=Vector3(.010*side,.003,.024)
					radius=Vector3(.009,.010,.010)
				elif part==WINGS:
					center=Vector3(.031*side,.011,-.015)
					radius=Vector3(.030,.005,.016)
					tilt=Basis(Vector3.UP,.51*side)
				for p in points:
					st.set_normal(tilt*(p/radius).normalized())
					st.add_vertex(center+tilt*(p*radius))
				for i in indices:st.add_index(offset+i)
				offset+=points.size()
				if part==BODY:break
	var material:=ShaderMaterial.new()
	material.shader=preload("res://braeden_swarm.gdshader")
	st.set_material(material)
	return st.commit()

static func create(parent:Node3D)->MeshInstance3D:
	if not swarm:swarm=_build()
	var obj:=MeshInstance3D.new()
	obj.mesh=swarm
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.visibility_range_end=32.
	# Include the full flight volume in the bounds, even though the CPU mesh
	# contains only the insects at their local origins.
	obj.custom_aabb=AABB(Vector3(-1.,0.,-1.),Vector3(2.,2.,2.))
	parent.add_child(obj)
	return obj
