extends Skeleton3D
## The rookie rigs have one palette and twelve rigid parts. Join those parts
## once per jersey so a crowd costs one surface per actor in each render pass.
## Each vertex is already in its bone's local space, so bind matrices are
## identity. The original hierarchy remains available for hands and trails.
static var _jerseys:Dictionary[int,ArrayMesh]={}
const LOD_EDGES:=[.015,.045,.12,.3]
# Keep the four original helmets and use related shades for later waves.
const KITS:=[
	["c51f49","159792","ecb629","7c4dd8"],
	["fe5940","087eaf","ef8829","b748b6"],
	["97254e","35ba83","c98b22","5241ac"],
	["e43a78","36bfd5","f2ce47","9964ed"],
	["c73926","1b7969","ea6828","535cea"]
]
const DIGITS:=[63,6,91,79,102,109,125,7,127,111]
static var _kit_material:ShaderMaterial
var _style:int
var display:MeshInstance3D

func set_variant(index:int):
	index=clampi(index,0,KITS.size()-1)
	var color:=Color(KITS[index][_style]).srgb_to_linear()
	var number:=5+index*4+_style
	var bits:int=DIGITS[number/10]|(DIGITS[number%10]<<7)
	display.set_instance_shader_parameter(&"kit",Vector4(color.r,color.g,color.b,bits))

func bind_rig(jersey:int,bones:Array[MeshInstance3D]):
	_style=jersey-4
	var skin:=Skin.new()
	for part in bones:
		var i:=add_bone(part.name)
		if part.get_parent() is MeshInstance3D:set_bone_parent(i,bones.find(part.get_parent()))
		set_bone_rest(i,part.transform)
		set_bone_pose(i,part.transform)
		skin.add_bind(i,Transform3D.IDENTITY)
		part.hide()
	if not _jerseys.has(jersey):
		_jerseys[jersey]=_combine(bones,Color(KITS[0][_style]).srgb_to_linear())
	display=MeshInstance3D.new()
	display.mesh=_jerseys[jersey]
	display.skin=skin
	display.skeleton=NodePath("..")
	# Cover the full arm span and all authored kicks, including the roll.
	display.custom_aabb=AABB(Vector3(-1.6,-.7,-1.6),Vector3(3.2,3.6,3.2))
	add_child(display)

func _combine(bones:Array[MeshInstance3D],jersey:Color)->ArrayMesh:
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var colors:=PackedColorArray()
	var tags:=PackedVector2Array()
	var weave:=PackedVector2Array()
	var indices:=PackedInt32Array()
	var ids:=PackedInt32Array()
	var weights:=PackedFloat32Array()
	var lods:Dictionary={}
	for edge in LOD_EDGES:lods[edge]=PackedInt32Array()
	for i in bones.size():
		var mesh:ArrayMesh=bones[i].mesh
		var arrays:=mesh.surface_get_arrays(0)
		var base:=vertices.size()
		vertices.append_array(arrays[Mesh.ARRAY_VERTEX])
		normals.append_array(arrays[Mesh.ARRAY_NORMAL])
		colors.append_array(arrays[Mesh.ARRAY_COLOR])
		# Preserve the authored shading when tinting the jersey. Store
		# the projected knit coordinates BEFORE skinning, so the yarn
		# keeps its direction while the body bends and turns.
		var fingers:=i in [4,5] and arrays[Mesh.ARRAY_TEX_UV2]!=null
		var dye:=Vector3(jersey.r,jersey.g,jersey.b)
		for v in range(base,vertices.size()):
			var c:=colors[v]
			var pos:=vertices[v]
			var rgb:=Vector3(c.r,c.g,c.b)
			var gain:=clampf(rgb.dot(dye)/dye.length_squared(),0.,1.4)
			if gain<.30 or (rgb-dye*gain).length_squared()>.00045:gain=0.
			if fingers and arrays[Mesh.ARRAY_TEX_UV2][v-base].x>1.5:
				var z:float=arrays[Mesh.ARRAY_TEX_UV2][v-base].x-2.
				tags.append(Vector2(0.,-12.-float(i-4)-z))
				weave.append(arrays[Mesh.ARRAY_TEX_UV][v-base])
				continue
			var marker:=0.
			if i==0:
				# Carry all three bind coordinates continuously over each
				# triangle. A discrete front/back tag would split the weave.
				marker=-1.25-pos.y
			elif i==1:
				marker=-4.
				if _style==2 and pos.y>.255:marker=-9.-smoothstep(.365,.476,pos.y)
				if _style==3 and pos.y>.228 and c.r<.1 and absf(pos.x)<.06 and pos.z>-.165:marker=-10.-smoothstep(.29,.48,pos.y)
				if c.r>.84 and pos.z<-.132 and absf(pos.y-.164)<.045 and absf(pos.x)<.085:
					marker=-6.-(pos.y-.164)
			elif i<6:
				marker=-2.5-.38*sin(PI*clampf(-pos.y/.30,0.,1.))
			elif i<10:
				marker=-3.-.27*sin(PI*clampf(-pos.y/.44,0.,1.))
			tags.append(Vector2(gain,marker))
			weave.append(Vector2(pos.x,pos.z) if i==0 else Vector2(pos.x+pos.z*.78,pos.y+pos.z*.21))
		ids.resize(vertices.size()*4)
		weights.resize(vertices.size()*4)
		for v in range(base*4,vertices.size()*4,4):
			ids[v]=i
			weights[v]=1.
			for j in range(v+1,v+4):
				ids[j]=0
				weights[j]=0.
		var original:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		for j in original.size():original[j]+=base
		indices.append_array(original)
		# Godot 4.5 stores each imported part's LODs as edge size, then
		# packed 16-bit indices. Keep only four common levels per body.
		var surfaces=mesh.get("_surfaces")
		var levels:Array=[]
		if surfaces is Array and not surfaces.is_empty() and arrays[Mesh.ARRAY_VERTEX].size()<65536:
			levels=surfaces[0].get("lods",[])
		var level:=0
		var current:=original
		for edge in LOD_EDGES:
			var start:=level
			while level<levels.size() and levels[level]<=edge:level+=2
			if start!=level:
				var bytes:PackedByteArray=levels[level-1]
				current=PackedInt32Array()
				current.resize(bytes.size()>>1)
				for j in current.size():current[j]=base+bytes.decode_u16(j*2)
			lods[edge].append_array(current)
	# If there was no imported simplification, omit duplicate index buffers.
	for edge in LOD_EDGES:
		if lods[edge].size()==indices.size():lods.erase(edge)
	# Two digits on each side of the shirt. The GPU hides unused segments.
	# Torso is bone zero, so each panel follows the original chest pivot.
	var numerals:=PackedInt32Array()
	for side in [-1.,1.]:
		for digit in 2:
			for k in 7:
				var x:float=(digit*2-1)*.053+[0.,.034,.034,0.,-.034,-.034,0.][k]
				var y:float=.299+[.082,.043,-.043,-.082,-.043,.043,0.][k]
				var h:=.01 if k in [0,3,6] else .036
				var w:=.043 if k in [0,3,6] else .009
				var start:=vertices.size()
				for corner in [Vector2(-w,h),Vector2(w,h),Vector2(w,-h),Vector2(-w,-h)]:
					var horizontal:float=x+corner.x
					vertices.append(Vector3(horizontal*side,y+corner.y,(.157-1.12*horizontal*horizontal)*side))
					normals.append(Vector3(0,0,side))
					colors.append(Color("fff7ee").srgb_to_linear())
					tags.append(Vector2(0.,1<<(digit*7+k)))
					weave.append(Vector2.ZERO)
					ids.append_array([0,0,0,0])
					weights.append_array([1.,0.,0.,0.])
				numerals.append_array([start,start+1,start+2,start,start+2,start+3])
	indices.append_array(numerals)
	for edge in lods:lods[edge].append_array(numerals)
	var joined:=[]
	joined.resize(Mesh.ARRAY_MAX)
	joined[Mesh.ARRAY_VERTEX]=vertices
	joined[Mesh.ARRAY_NORMAL]=normals
	joined[Mesh.ARRAY_COLOR]=colors
	joined[Mesh.ARRAY_TEX_UV]=tags
	joined[Mesh.ARRAY_TEX_UV2]=weave
	joined[Mesh.ARRAY_INDEX]=indices
	joined[Mesh.ARRAY_BONES]=ids
	joined[Mesh.ARRAY_WEIGHTS]=weights
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,joined,[],lods)
	if not _kit_material:
		_kit_material=ShaderMaterial.new()
		_kit_material.shader=preload("res://crowd_kit.gdshader")
	mesh.surface_set_material(0,_kit_material)
	return mesh
