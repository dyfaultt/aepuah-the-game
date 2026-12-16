extends RefCounted
## A plated, articulated knight's gauntlet. Shared by every cosmetic slam.
const ART=preload("res://braeden_reaper.gd")
static var _blocks:Dictionary={}
static var _metal:StandardMaterial3D
static var _trim:StandardMaterial3D

static func materials():
	ART.materials()
	if _metal:return
	_metal=ART.paint(Color("303340"),.58,.42)
	_metal.disable_fog=true
	_trim=ART.paint(Color("9293a3"),.73,.29)
	_trim.disable_fog=true

static func block(parent:Node3D,size:Vector3,at:Vector3,material:Material)->MeshInstance3D:
	var key:=str(size)
	if not _blocks.has(key):_blocks[key]=_beveled_box(size)
	return ART.mesh(parent,_blocks[key],material,at)

static func _beveled_box(size:Vector3)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half:=size*.5
	var bevel:=minf(half.x,minf(half.y,half.z))*.20
	var rings:Array[PackedVector3Array]=[]
	for row in 4:
		var inset:=bevel if row in [0,3] else 0.
		var x:=half.x-inset
		var z:=half.z-inset
		var y:float=[-half.y,-half.y+bevel,half.y-bevel,half.y][row]
		var b:=bevel*.9
		var r:=PackedVector3Array()
		for p:Vector2 in [Vector2(-x+b,-z),Vector2(x-b,-z),Vector2(x,-z+b),Vector2(x,z-b),Vector2(x-b,z),Vector2(-x+b,z),Vector2(-x,z-b),Vector2(-x,-z+b)]:r.append(Vector3(p.x,y,p.y))
		rings.append(r)
	for row in 3:
		for k in 8:
			var n:=(k+1)%8
			for p:Vector3 in [rings[row][k],rings[row+1][n],rings[row][n],rings[row][k],rings[row+1][k],rings[row+1][n]]:st.add_vertex(p)
	for k in 8:
		var n:=(k+1)%8
		for p:Vector3 in [Vector3(0.,-half.y,0.),rings[0][k],rings[0][n],Vector3(0.,half.y,0.),rings[3][n],rings[3][k]]:st.add_vertex(p)
	st.generate_normals()
	return st.commit()

static func _cuff(parent:Node3D,y:float,low:float,high:float,height:float):
	var c:=CylinderMesh.new()
	c.bottom_radius=low
	c.top_radius=high
	c.height=height
	c.radial_segments=12
	ART.mesh(parent,c,_metal,Vector3(0.,y,.5),Vector3(1.,1.,.86))
	for edge:float in [-1.,1.]:
		var ring:=TorusMesh.new()
		var radius:=low if edge<0. else high
		ring.inner_radius=radius-.075
		ring.outer_radius=radius+.075
		ring.rings=12
		ring.ring_segments=5
		ART.mesh(parent,ring,_trim,Vector3(0.,y+edge*height*.5,.5),Vector3(1.,1.,.86))

static func fist()->Node3D:
	materials()
	var root:=Node3D.new()
	root.name="KnightGauntlet"
	# The palm is a broad beveled shield, with a raised central ridge.
	block(root,Vector3(5.9,4.3,3.3),Vector3(0.,4.9,.35),_metal)
	block(root,Vector3(4.8,3.5,.34),Vector3(0.,5.05,2.03),_trim)
	block(root,Vector3(4.45,3.22,.40),Vector3(0.,5.05,2.18),_metal)
	block(root,Vector3(.23,3.2,.24),Vector3(0.,5.05,2.43),_trim)
	for side:float in [-1.,1.]:
		var ridge:=block(root,Vector3(.16,2.5,.16),Vector3(side*1.20,5.0,2.42),_trim)
		ridge.rotation.z=side*.16
	var fingers:=Node3D.new()
	fingers.name="Fingers"
	root.add_child(fingers)
	for k in 4:
		var finger:=Node3D.new()
		finger.name="Finger"+str(k)
		fingers.add_child(finger)
		finger.position=Vector3((k-1.5)*1.48,4.55,-1.60)
		# Three distinct armored phalanges curl around the dark glove core.
		block(finger,Vector3(1.32,1.42,1.51),Vector3(0.,-.28,-.17),_metal)
		block(finger,Vector3(1.24,.30,1.58),Vector3(0.,.34,-.16),_trim)
		block(finger,Vector3(1.34,1.55,1.45),Vector3(0.,-1.52,-.05),_metal)
		block(finger,Vector3(1.20,.18,1.52),Vector3(0.,-.86,-.03),_trim)
		var tip:=block(finger,Vector3(1.29,1.43,1.44),Vector3(0.,-2.61,.48),_metal)
		tip.rotation.x=-.44
		block(finger,Vector3(.86,.19,.13),Vector3(0.,-1.5,-.84),_trim)
		# Rivets sit proud of the knuckle cap, without glowing like particles.
		for side:float in [-1.,1.]:
			ART.rod(finger,Vector3(side*.41,.31,-.89),Vector3(side*.41,.31,-.99),.085,_trim)
	var thumb:=Node3D.new()
	thumb.name="Thumb"
	root.add_child(thumb)
	thumb.position=Vector3(3.,4.3,.45)
	thumb.rotation=Vector3(.15,0.,-.39)
	block(thumb,Vector3(1.60,2.0,1.65),Vector3.ZERO,_metal)
	var tip:=block(thumb,Vector3(1.45,1.8,1.55),Vector3(-.15,-1.56,-.55),_metal)
	tip.rotation.x=.45
	block(thumb,Vector3(1.65,.20,1.7),Vector3(0.,-.64,0.),_trim)
	# A flared cuff and overlapping greaves prevent a featureless pipe arm.
	_cuff(root,8.1,2.8,3.8,2.2)
	for level in 5:
		var y:=11.4+level*3.65
		_cuff(root,y,3.05,2.80,3.7)
		for side:float in [-1.,1.]:
			block(root,Vector3(.18,2.6,.23),Vector3(side*1.5,y,2.98),_trim)
	return root

static func foot()->Node3D:
	materials()
	var root:=Node3D.new()
	root.name="KnightSabatons"
	block(root,Vector3(5.8,3.6,7.1),Vector3(0.,2.3,-.9),_metal)
	for row in 4:
		var plate:=block(root,Vector3(5.55,1.1,1.65),Vector3(0.,3.65,-3.35+float(row)*1.35),_trim)
		plate.rotation.x=.07*row
		block(plate,Vector3(5.23,.76,1.3),Vector3(0.,.20,0.),_metal)
	for row in 5:_cuff(root,7.+row*3.8,2.8,3.1,4.0)
	return root
