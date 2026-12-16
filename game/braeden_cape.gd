extends MeshInstance3D
## Small Verlet cloth. Shoulders follow the rig; the hem keeps its own inertia.
const W:=12
const H:=18
const STEP:=1./60.
var _points:=PackedVector3Array()
var _old:=PackedVector3Array()
var _rest:=PackedVector3Array()
var _uv:=PackedVector2Array()
var _indices:=PackedInt32Array()
var _links:Array[Vector3i]=[]
var _lengths:=PackedFloat32Array()
var _surface:=ArrayMesh.new()
var _clock:=0.
var _carry:=0.
var _initialized:=false
var _anchor:=Transform3D.IDENTITY
var _prior_origin:=Vector3.ZERO

func _init():
	name="FlowingReaperCape"
	mesh=_surface
	material_override=preload("res://braeden_reaper.gd")._cloth
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for row in H:
		var t:=float(row)/float(H-1)
		var half:=lerpf(.35,.63,smoothstep(0.,1.,t))
		for col in W:
			var u:=float(col)/float(W-1)
			var at:=Vector3((u*2.-1.)*half,.49-t*1.48,.18+.11*t+.035*cos(u*TAU*4.))
			if row==H-1:at.y-=.045*sin(u*PI)*sin(u*PI*3.)
			_rest.append(at)
			_points.append(at)
			_old.append(at)
			_uv.append(Vector2(u,t))
	for row in H:
		for col in W:
			var a:=row*W+col
			if col<W-1:_link(a,a+1)
			if row<H-1:_link(a,a+W)
			if col<W-1 and row<H-1:
				_link(a,a+W+1)
				_link(a+1,a+W)
				for id in [a,a+W,a+1,a+1,a+W,a+W+1]:_indices.append(id)
	custom_aabb=AABB(Vector3(-3.,-2.,-3.),Vector3(6.,6.,6.))

func _link(a:int,b:int):
	_links.append(Vector3i(a,b,_lengths.size()))
	_lengths.append(_rest[a].distance_to(_rest[b]))

func reset():
	_initialized=false
	_carry=0.
	_clock=0.

func follow(anchor:Transform3D,dt:float):
	# Store points in model-local coordinates, but preserve previous world
	# placement when the model moves. This avoids enormous world-space AABBs.
	var motion:=Transform3D.IDENTITY
	if _initialized:motion=anchor.affine_inverse()*_anchor
	if not _initialized or anchor.origin.distance_to(_prior_origin)>4.:
		_points=_rest.duplicate()
		_old=_rest.duplicate()
		_initialized=true
	else:
		for i in _points.size():
			_points[i]=motion*_points[i]
			_old[i]=motion*_old[i]
	_anchor=anchor
	_prior_origin=anchor.origin
	global_transform=anchor
	_clock+=minf(dt,.05)
	_carry+=minf(dt,.05)
	var iterations:=0
	while _carry>=STEP and iterations<3:
		_carry-=STEP
		iterations+=1
		_simulate()
	_pin()
	_draw_mesh()

func _pin():
	for col in W:
		_points[col]=_rest[col]
		_old[col]=_rest[col]

func _simulate():
	var gravity:Vector3=_anchor.basis.inverse()*Vector3(0.,-9.8,0.)
	for i in range(W,_points.size()):
		var p:=_points[i]
		var t:=float(i/W)/float(H-1)
		var wind:=Vector3(.9*sin(_clock*1.4+p.y*3.),.15,2.1+1.25*sin(_clock*2.2+p.x*4.))
		_points[i]+=(p-_old[i])*.975+(gravity+wind*t)*STEP*STEP
		_old[i]=p
	for pass_index in 5:
		_pin()
		for edge in _links:
			var delta:=_points[edge.y]-_points[edge.x]
			var length:=delta.length()
			if length<.000001:continue
			var correction:=delta*(1.-_lengths[edge.z]/length)
			var pinned:=edge.x<W
			if not pinned:_points[edge.x]+=correction*.5
			_points[edge.y]-=correction*(1. if pinned else .5)
		for i in range(W,_points.size()):
			var p:=_points[i]
			# The torso capsule and back plane keep fabric out of the body;
			# the hem's floor follows the rig's standing height.
			var center:=Vector3(0.,clampf(p.y,-.50,.40),0.)
			var from:=p-center
			var radius:=.245 if p.y>-.35 else .19
			if from.length_squared()<radius*radius:p=center+from.normalized()*radius
			p.z=maxf(p.z,.105 if p.y>-.30 else -.04)
			p.y=maxf(p.y,-.94)
			_points[i]=p

func _draw_mesh():
	var normals:=PackedVector3Array()
	normals.resize(_points.size())
	for row in H:
		for col in W:
			var across:=_points[row*W+mini(col+1,W-1)]-_points[row*W+maxi(col-1,0)]
			var down:=_points[mini(row+1,H-1)*W+col]-_points[maxi(row-1,0)*W+col]
			normals[row*W+col]=down.cross(across).normalized()
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=_points
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=_uv
	arrays[Mesh.ARRAY_INDEX]=_indices
	_surface.clear_surfaces()
	_surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
