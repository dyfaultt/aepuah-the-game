extends RefCounted
## Ambient students on benches and the Memorial steps. One cached surface
## per seating area, no physics bodies, procedural idle movement on the GPU.
const U=Vector3.UP
const F=Vector3.BACK
const R=Vector3.RIGHT
const TOP=["8f243e","fff3cd","323551","537caf","cc6552","4d7472","efc267","eeded6"]
const HAIR=["412337","b97441","271a22","5a3426","331f24"]
const SKIN=["e5976e","f6c094","ae6446","6b3a36","df855b"]
static var sections:Array[ArrayMesh]=[]
static var material:ShaderMaterial
var builder:=SurfaceTool.new()
var base:Transform3D
var phase:float
var vertices:=0
var index:=0

static func install(campus:Node3D):
	if sections.is_empty():
		var group=new()
		group.arrange()
	for mesh in sections:
		var node:=MeshInstance3D.new()
		node.name="Spectators"
		node.mesh=mesh
		node.visibility_range_end=79.
		node.visibility_range_end_margin=4.
		campus.add_child(node)

func arrange():
	material=ShaderMaterial.new()
	material.shader=Shader.new()
	material.shader.code="""shader_type spatial;
	render_mode cull_disabled;
	void vertex(){
		float beat=TIME*1.59+UV.x;
		VERTEX.xz+=UV.y*vec2(.022*sin(beat),.012*cos(beat*.92));
		VERTEX.y+=UV.y*(.008*sin(beat*1.81)+.002*cos(beat*6.));
	}
	void fragment(){
		ALBEDO=COLOR.rgb;
		ROUGHNESS=.83;
	}"""
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Feet sit on individual treads. Keep open sight lines through each door.
	for pair in [[-6.9,4],[-4.65,15],[-1.46,8],[.88,14],[4.75,3],[5.37,11]]:
		var x:float=pair[0]
		var j:int=pair[1]
		var at:=Vector3(x,.15*mini(j+1,14),-23.949-.165*j)
		student(at-R*.40,1.21,false)
		student(at+R*.40,-.93,false)
		if j==4 or j==11:student(at+U*.30-F*.33,.06,false)
	finish()
	for z in [-16.,-2.,8.]:
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		for signum in [-1.,1.]:
			if signum<0 and z==-2.:continue
			var seat:=Vector3(4.83*signum,.514,z)
			student(seat-F*.47,-signum*1.27,true)
			if z!=8. or signum<0:student(seat+F*.41,-signum*1.99,true)
		finish()

func finish():
	builder.set_material(material)
	sections.append(builder.commit())
	vertices=0

# Smooth tapered, rounded solids with shared rings round the long axis.
func form(a:Vector3,b:Vector3,r:float,t:float,pigment:Color,depth:=1.):
	var up:=(b-a).normalized()
	var xaxis:=up.cross(F if absf(up.z)<.88 else U).normalized()
	var zaxis:=xaxis.cross(up)
	var start:=vertices
	vertices+=32
	builder.set_color(pigment.srgb_to_linear())
	for j in 4:
		var axis:=float(j-1)*.94-.47
		var point:=a if j<=1 else b
		var radius:=r if j<=1 else t
		var cap:=j==0 or j==3
		if cap:point+=up*radius*signf(axis)*.56
		for i in 8:
			var ang:=i*PI*.25
			var side:=xaxis*cos(ang)+zaxis*sin(ang)
			var p:=point+(side+zaxis*sin(ang)*(depth-1.))*radius*(.04 if cap else 1.)
			builder.set_normal((base.basis*(side+up*axis*(4. if cap else .45))).normalized())
			builder.set_uv(Vector2(phase,smoothstep(.87,1.75,p.y)))
			builder.add_vertex(base*p)
			if j==0:continue
			var s:=start+(j-1)*8
			var lo:=s+i
			var hi:=s+(i+1)%8
			for v in [lo,hi,lo+8,hi,hi+8,lo+8]:builder.add_index(v)

func student(at:Vector3,angle:float,sit:bool):
	index+=1
	phase=index*7.541
	var tone:=Color(SKIN[index*3%5])
	var hair:=Color(HAIR[index%5])
	var top:=Color(TOP[index*3%8])
	var jeans:=Color("374567") if index%3!=1 else Color("251e32")
	var size:=.955+.065*sin(phase)
	var lean:=.034*cos(phase)+(.09 if sit else 0.)
	base=Transform3D(Basis(U,angle).scaled(Vector3.ONE*size),at-U*(.803*size if sit else 0.))
	var hip:=U*.933
	var neck:=U*1.46+F*lean
	form(hip-U*.045,hip+U*.049,.153,.154,jeans,.68)
	form(hip+U*.025,neck-U*.103,.174,.197,top,.625)
	form(neck-U*.082,neck+U*.096,.075,.072,tone)
	var face:=neck+U*.16+F*.032
	form(face-U*.067,face+U*.047,.089,.109,tone,1.09)
	form(face+U*.027-F*.016,face+U*.105-F*.02,.121,.096,hair,1.12)
	if index%3==0:form(face-U*.201-F*.11,face+U*.052-F*.082,.149,.123,hair,.6)
	if index%3==1:form(face+F*.075+U*.044,face+F*.17+U*.042,.108,.075,top,.22)
	if not sit and index%2:
		form(hip-F*.171+U*.12,neck-F*.17-U*.135,.165,.137,jeans,.71)
	for side:float in [-1.,1.]:
		var s:=R*side
		var root:=hip+s*.086
		var knee:Vector3=Vector3(.115*side,.461,.095*side*cos(phase)) if not sit else root+F*.398+U*.013+s*.061
		var ankle:=Vector3(side*.15,.104,knee.z-.045) if not sit else knee-U*.454+F*(.084*side*sin(phase))
		form(root,knee,.099,.071,jeans)
		form(knee,ankle,.074,.047,tone if index%4==0 else jeans)
		form(ankle-U*.041-F*.041,ankle-U*.05+F*.137,.068,.063,Color("f7eadc"),.78)
		var arm:=neck+s*.192-U*.092
		var elbow:=arm+s*.056-U*.274+F*(.108 if sit else .018)
		var talk:=side>0 and index%3!=1
		var hand:=elbow+(F*.22+U*.145 if talk else F*.067-U*.253)
		if sit and not talk:hand=knee+U*.112
		form(arm,arm.lerp(elbow,.57),.083,.072,top)
		form(arm.lerp(elbow,.46),elbow,.059,.046,tone)
		form(elbow,hand,.05,.033,tone)
		form(hand,hand+(hand-elbow).normalized()*.083,.044,.039,tone)
		var eye:=face+s*.048+F*.101
		form(eye-U*.02,eye+U*.002,.011,.012,hair)
		if not sit and index%2:form(neck+s*.11+U*.004,arm+F*.081-U*.142,.022,.021,jeans)
