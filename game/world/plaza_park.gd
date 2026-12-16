extends RefCounted
## The Circle at Chapman and Glassell. Local +Z faces up Glassell.
## All scenery shares the town batches. Water runs on GPU time.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const WHITE:="fffae8"
const BLUE:="17609a"
const INDIGO:="133563"
const ORANGE:="d75725"
const MOSS:="2e936b"
const GOLD:="ffbe39"
const IRON:="333738"
const BRASS:="b89051"
var c
var base:Transform3D
var rng:=RandomNumberGenerator.new()

func build(town):
	c=town.c
	base=c.frame
	rng.seed=1937
	_materials()
	_paths()
	_pool()
	_beds()
	_trees()
	_soda_mural()
	c.frame=base

func _materials():
	if c.paint.has("plaza_water"):return
	for pair in [["plaza_water",preload("res://world/plaza_water.gdshader")],
			["plaza_tile",preload("res://world/plaza_tile.gdshader")],
			["plaza_splash",preload("res://world/plaza_splash.gdshader")]]:
		var material:=ShaderMaterial.new()
		material.shader=pair[1]
		if pair[0]!="plaza_tile":material.set_shader_parameter("patina",c.paint.plain.get_shader_parameter("patina"))
		c.paint[pair[0]]=material

# A ring is defined by radius, height pairs. Share vertices around each
# circumference, but use separate normals for the top and side of a reveal.
func _lathe(name:String,profile:Array,tint:String,paint:="plain",sides:=88):
	if not c.meshes.has(name):
		var mesh:=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var index:=0
		for i in profile.size()-1:
			var a:=Vector2(profile[i][0],profile[i][1])
			var b:=Vector2(profile[i+1][0],profile[i+1][1])
			var tangent:=a.direction_to(b)
			for j in sides+1:
				var u:=float(j)/sides
				var radial:=Vector3(cos(TAU*u),0,sin(TAU*u))
				mesh.set_normal(radial*tangent.y-U*tangent.x)
				mesh.set_uv(Vector2(u,0.))
				mesh.add_vertex(radial*a.x+U*a.y)
				mesh.set_uv(Vector2(u,1.))
				mesh.add_vertex(radial*b.x+U*b.y)
				if j:
					if a.x>.0001:
						mesh.add_index(index-2)
						mesh.add_index(index)
						mesh.add_index(index-1)
					if b.x>.0001:
						mesh.add_index(index-1)
						mesh.add_index(index)
						mesh.add_index(index+1)
				index+=2
		c.meshes[name]=mesh.commit()
	c._emit(name,Vector3.ZERO,Vector3.ONE,tint,Basis.IDENTITY,paint)

func _disc(y:float,diameter:float,depth:float,tint:String,material:="plain"):
	c._emit("round",U*(y-depth*.5),Vector3(diameter,depth,diameter),tint,Basis.IDENTITY,material)

func _paths():
	# Hold the full inside of the island above the street paint.
	_disc(.052,38.8,.049,"555966","asphalt")
	_disc(.080,28.18,.056,"c09a74","stone")
	_disc(.086,27.65,.056,"87a746","lawn")
	c.gardens.exclude(base.origin+c.position,Vector3(31.,0.,31.))
	_disc(.099,16.76,.044,"bb7557","coping")
	_disc(.111,16.12,.044,"e2aa7f","stone")
	# Fan the paver band and the tactile ramps down each side of the axis.
	for k in 4:
		var b:=Basis(U,k*PI*.5)
		var approach:=b.z*10.88
		c._emit("b",approach+U*.083,Vector3(3.16,.041,6.38),"c76745",b,"coping")
		c._emit("b",approach+U*.092,Vector3(2.81,.039,6.38),"f1c19a",b,"stone")
		for m in 5:c._box(b.z*(8.44+.996*m)+U*.112,Vector3(2.81,.003,.022),"ab795c",b)
		for j in 6:c._box(b.z*(14.47+.834*j)+U*.057,Vector3(2.62,.008,.434),"fff1da",b)
		c._box(b.z*13.74+U*.109,Vector3(2.53,.018,.49),"edaf38",b)
		for d in [-1.,1.]:
			var bollard:Vector3=b.z*13.158+b.x*d*1.42
			# The walk from the shops passes through the north-east ramp.
			if k!=0:_bollard(bollard)
			c._emit("b",b.z*14.05+U*.096+b.x*d*1.405,Vector3(.34,.06,.263),"fce0b4",b,"stone")
		# Four low seating bays with the back of each bench to the trees.
		var a:=k*PI*.5+.785398
		var bench:Vector3=Basis(U,a).z*7.33
		c._bench(base*bench+U*.101,base.basis.get_euler().y+a+PI)
		c.frame=base
	for j in 80:
		var b:=Basis(U,j*TAU/80.)
		if j%20 in [0,1,19]:continue
		c._emit("b",b.z*13.972+U*.062,Vector3(1.081,.098,.226),"e1c49f",b,"stone")
	for j in 112:
		var b:=Basis(U,j*TAU/112.)
		var tone:String="efcfa2" if j%2 else "bd674c"
		c._emit("b",b.z*5.033+U*.104,Vector3(.277,.028,.128),tone,b,"stone")

func _bollard(q:Vector3):
	c._round_solid(q+U*.56,.227,1.1)
	c._emit("c",q+U*.57,Vector3(.221,.937,.221),IRON,Basis.IDENTITY,"bronze")
	c._cyl(q+U*.141,.361,.072,"9e8971")
	c._cyl(q+U*.184,.31,.061,IRON)
	c._cyl(q+U*.951,.226,.056,BRASS)
	c._cyl(q+U*1.042,.254,.103,IRON)
	c._sphere(q+U*1.092,Vector3(.234,.115,.234),IRON)

func _pool():
	# Raised, cobalt plinth, the long terracotta diamond register, jade
	# fillets and curved rollover tile coping. Keep the ledge walkable.
	_lathe("plaza_plinth",[[3.78,.095],[3.87,.163],[3.87,.252],[3.827,.298],[3.79,.309]],INDIGO)
	_lathe("plaza_blue",[[3.869,.172],[3.885,.184],[3.885,.221],[3.869,.23]],BLUE)
	_lathe("plaza_green",[[3.825,.266],[3.833,.282],[3.833,.319],[3.806,.327]],MOSS)
	_lathe("plaza_band",[[3.811,.314],[3.811,.821]],WHITE,"plaza_tile",114)
	_lathe("plaza_lip",[[3.803,.803],[3.857,.828],[3.857,.91],[3.828,.935],[3.617,.935],[3.595,.907],[3.595,.812]],ORANGE)
	_lathe("plaza_bead",[[3.858,.843],[3.858,.865]],GOLD)
	_lathe("plaza_trim",[[3.858,.87],[3.859,.9]],BLUE)
	for j in 86:
		var b:=Basis(U,j*TAU/86.)
		c._box(b.z*3.714+U*.935,Vector3(.013,.003,.213),"f6ca96",b)
	# Porcelain enamel over cast iron. The reeded stem tapers through a
	# waist before opening into the broad scalloped underside of the bowl.
	_lathe("plaza_enamel",[[.86,.84],[.856,.937],[.79,1.012],[.706,1.06],[.667,1.084],[.57,1.119],
		[.557,1.161],[.474,1.18],[.425,1.292],[.367,1.48],[.344,1.709],[.363,1.857],
		[.407,1.988],[.508,2.086],[.534,2.133],[.706,2.166],[.851,2.231],
		[1.019,2.29],[1.264,2.348],[1.363,2.406],[1.401,2.487],[1.392,2.514],[1.31,2.514],[1.281,2.415],[.001,2.415]],WHITE)
	_lathe("plaza_skirt",[[.826,.956],[.829,.981],[.783,1.013],[.742,1.015]],"c0d6ce")
	_lathe("plaza_edge",[[1.331,2.375],[1.389,2.397],[1.389,2.428],[1.37,2.437]],"c6e3dc")
	for j in 24:
		var b:=Basis(U,j*TAU/24.)
		var p:=b.z*.388
		c._beam(p+U*1.354,p+U*1.904,.063,WHITE)
		c._emit("s",b.z*.831+U*2.243,Vector3(.201,.172,.944),"f9f3dc",b*Basis(X,-.261))
		if j%2:continue
		var socket:=b.z*1.15+U*2.268
		c._emit("c",socket,Vector3(.157,.097,.157),BRASS,b,"bronze")
		var color:String=["ff4e28","3fd8ff","ffc637","5debab"][j/2%4]
		c._emit("s",socket-U*.093,Vector3.ONE*.187,color,b,"plaza_water")
	# Two ripple surfaces and the bulbs share a material. The stream mesh follows the
	# increasing velocity of the falling water in its texture coordinates.
	_lathe("plaza_pool",[[3.61,.854],[.85,.854]],WHITE,"plaza_water")
	_lathe("plaza_bowl",[[1.407,2.519],[0.,2.519]],WHITE,"plaza_water")
	_cascade()
	c._round_solid(U*.46,7.724,.954)
	c._round_solid(U*1.558,.893,1.29,false)
	c._round_solid(U*2.366,2.793,.313,false)
	c._anchor(U*2.5)

func _cascade():
	if not c.meshes.has("plaza_cascade"):
		var mesh:=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var index:=0
		for i in 11:
			var t:=i*.1
			for j in 129:
				var u:=j/128.
				var a:=TAU*u
				var d:=Vector3(cos(a),0,sin(a))
				var rim:=1.397+.287*t+sin(a*12.)*(.008+.025*t)
				mesh.set_normal((d*(.12+3.46*t)+U*.29).normalized())
				mesh.set_uv(Vector2(u,t))
				mesh.set_uv2(Vector2.ZERO)
				mesh.add_vertex(d*rim+U*(2.519-1.703*t*t+.005*cos(a*17.)))
				if i and j:_patch(mesh,index,129)
				index+=1
		# Concentric sprays, from the high soft center jet to the short
		# outward arcs near the lip. Each curved trajectory is a narrow tube.
		for j in 30:
			var b:=Basis(U,j*2.39996)
			var height:float=1.096-j*.029+.104*sin(j*4.15)
			var radius:float=.117+j*.032
			for i in 13:
				var t:=i/12.
				var center:=b.z*(.06+radius*t)+U*(2.487+height*4.*t*(1.-t))
				var along:Vector3=(b.z*radius+U*height*4.*(1.-2.*t)).normalized()
				var across:=b.x.cross(along)
				for k in 6:
					var a:=k*TAU/5.
					var n:=b.x*cos(a)+across*sin(a)
					mesh.set_normal(n)
					mesh.set_uv(Vector2(k/53.+j*.037,t))
					mesh.set_uv2(Vector2(1.,j/30.))
					mesh.add_vertex(center+n*(.012+.019*(1.-j/30.)))
					if k and i:_patch(mesh,index,6)
					index+=1
		c.meshes["plaza_cascade"]=mesh.commit()
	c._emit("plaza_cascade",Vector3.ZERO,Vector3.ONE,WHITE,Basis.IDENTITY,"plaza_splash")

func _patch(mesh:SurfaceTool,i:int,stride:int):
	for k in [i-stride-1,i-1,i,i-stride-1,i,i-stride]:
		mesh.add_index(k)

# Trim the roses below the cobalt band and let the diamonds show through.
# The post rhythm and slack arcs run at the outer edge of the flower bed.
func _beds():
	_disc(.116,9.752,.018,"744738","stone")
	for j in 24:
		var angle:=TAU*j/24.
		var b:=Basis(U,angle)
		var post:=b.z*4.784
		c._cyl(post+U*.387,.045,.564,IRON)
		c._cyl(post+U*.16,.093,.094,IRON)
		c._cyl(post+U*.619,.071,.049,BRASS)
		c._sphere(post+U*.682,Vector3.ONE*.083,IRON)
		var prev:=post+U*.62
		for k in range(1,8):
			var t:=k/7.
			var dir:=Basis(U,angle+TAU*t/24.).z
			var next:=dir*4.784+U*(.62-.15*4.*t*(1.-t))
			c._beam(prev,next,.018,IRON,"c","bronze")
			prev=next
		for i in 5:
			var plant:=Basis(U,angle+TAU*i/120.)
			var q:=plant.z*4.27
			var tint:String=["4d8032","266445","659636","3c7d3e","347031"][i]
			c._emit("s",q+U*.225,Vector3(.43,.231,.665),tint,plant)
			for leaf in 4:
				var v:Vector3=q+U*.16+plant.z*(leaf-.5)*.104
				c._emit("lance",v,Vector3(.17,.251,.32),tint,Basis(U,i*3.1+leaf*2.4),"leaf")
			for n in 3:
				var flower:Vector3=q+U*rng.randf_range(.334,.468)+plant.z*(n-1)*.205+plant.x*rng.randf_range(-.106,.106)
				var tone:String=["f94d48","fff8d9","ffc335","ff5943","fffcee","f87355"][int(j/2)%6]
				c._emit("daisy",flower,Vector3.ONE*rng.randf_range(.132,.225),tone,plant*Basis(X,.42+n*.36),"leaf")
				c._sphere(flower+U*.017,Vector3(.053,.035,.053),GOLD)

func _trees():
	for k in 4:
		var a:=k*PI*.5
		var b:=Basis(U,a)
		var oak:=Basis(U,a+.73)
		c._bloomtree(oak.z*10.47,10.42+.3*k,k==1)
		c.frame=base
		c._palm(Basis(U,a+.379).z*12.17,14.13+(k%3)*1.12,.29,.842)
		_cypress(Basis(U,a+1.187).z*11.578,9.49+(k%2)*1.57)
		for d in [-1.,1.]:
			_lamp(Basis(U,a+.461*d).z*6.372)
			var along:Vector3=b.z*9.27+b.x*d*2.54
			c._shade(along,2.52,3.41)
			for j in 3:
				var shrub:Vector3=along+b.z*(j-1)*.788+b.x*.241*d
				c._canopy(shrub+U*.317,Vector3(1.02,.669,1.12),"4d8936")
				for m in 5:
					var p:=shrub+U*rng.randf_range(.581,.7)+b.x*rng.randf_range(-.337,.337)+b.z*rng.randf_range(-.37,.37)
					c._emit("daisy",p,Vector3.ONE*.225,["ffbc31","fff5db","fa7b64","ed6891"][k],b*Basis(X,.64),"leaf")

func _lamp(q:Vector3):
	c._round_solid(q+U*1.735,.197,3.47)
	c._shade(q,1.098,.832)
	for p in [[.172,.53,.173,"bba082"],[.301,.419,.093,IRON],[.46,.291,.287,IRON],[.625,.368,.068,IRON],
			[.706,.247,.09,BRASS],[1.895,.139,2.403,IRON],[2.947,.197,.042,BRASS],[3.041,.242,.136,IRON],[3.147,.349,.087,IRON]]:
		c._emit("c",q+U*p[0],Vector3(p[1],p[2],p[1]),p[3],Basis.IDENTITY,"bronze")
	c._emit("s",q+U*3.413,Vector3(.562,.618,.562),"ffe9bb",Basis.IDENTITY,"light")

func _cypress(q:Vector3,height:float):
	c._shade(q,3.21,2.45)
	c._round_solid(q+U*(height*.41),.478,height*.82)
	c._anchor(q+U*(height*.693))
	c._emit("t",q+U*(height*.348),Vector3(.52,height*.69,.52),"795748")
	for i in 13:
		var t:=i/12.
		var s:=lerpf(1.79,.456,pow(t,2.6))
		var p:=q+Vector3(sin(i*1.96),0,cos(i*1.96))*.138+U*height*(.271+.731*t)
		c._canopy(p,Vector3(s,1.886,s),["204e38","305b32","275131","40743b"][i%4])

func _soda_mural():
	# Paint the west end of the east shop row, over the soda counter wall.
	var quad:=QuadMesh.new()
	quad.size=Vector2(18.7,3.75)
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/plaza_float.gdshader")
	mat.set_shader_parameter("patina",c.paint.plain.get_shader_parameter("patina"))
	var wall:=MeshInstance3D.new()
	c.frame=base*Transform3D(Basis(U,PI*.5),Vector3(-24.089,2.36,-20.25))
	wall.transform=c.frame
	wall.name="Cream soda mural"
	wall.mesh=quad
	wall.material_override=mat
	wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wall.visibility_range_end=115.
	c.add_child(wall)
	var p:=Vector3(-3.642,-.214,.029)
	var start:int=c.get_child_count()
	c._sign(p+Vector3(.054,-.066,-.015),"CITRUS   SODA",1.856,"6a2432")
	c._sign(p,"CITRUS   SODA",1.856,"fff2cd")
	c._sign(p+U*1.275,"ICE   CREAM   FLOATS",.48,"ffda7c")
	c._sign(Vector3(6.943,.325,.033),"25¢",.972,"fff2ca")
	c._sign(Vector3(6.943,-.335,.033),"SINCE   1948",.221,"ffc37e")
	for j in range(start,c.get_child_count()):c.get_child(j).visibility_range_end=115.
