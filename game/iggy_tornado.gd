extends Node3D
## One shared surface for the funnel, wind trails and airborne debris.
## The victim's spin drives the shader, including pauses and the launch burst.
static var _mesh:ArrayMesh
var _wind:=ShaderMaterial.new()

func _init():
	if not _mesh:_mesh=_build()
	_wind.shader=preload("res://iggy_tornado.gdshader")
	var funnel:=MeshInstance3D.new()
	funnel.mesh=_mesh
	funnel.material_override=_wind
	funnel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	funnel.custom_aabb=AABB(Vector3(-6.,-.5,-6.),Vector3(12.,10.,12.))
	add_child(funnel)

# The vertex shader unfolds each grid from UVs, layer and copy number.
# Each row gives copies, columns and rows of quads.
const GRIDS:=[
	Vector3i(1,48,24), # Funnel
	Vector3i(18,24,1), # Loose wind trails
	Vector3i(15,1,1),  # Ground dust
	Vector3i(38,1,1),  # Chips and glints
]

static func _build()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var i:=0
	for layer in GRIDS.size():
		var grid:Vector3i=GRIDS[layer]
		var stride:=grid.y+1
		for copy in grid.x:
			for y in grid.z+1:
				for x in stride:
					st.set_uv(Vector2(float(x)/grid.y,float(y)/grid.z))
					st.add_vertex(Vector3(layer,copy,0.))
					if x>0 and y>0:
						for index in [i-stride-1,i-stride,i,i,i-1,i-stride-1]:
							st.add_index(index)
					i+=1
	return st.commit()

func sample(progress:float):
	_wind.set_shader_parameter("progress",clampf(progress,0.,1.25))
