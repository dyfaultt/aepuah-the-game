extends RefCounted
## Hart Park Plunge, compressed along the south edge of the playable map.
## The open colonnade, deck and shallow water share the walkable world slab.
const CENTER:=Vector3(45.5,0.,168.5)
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const CREAM:="fff3ce"
const WHITE:="ffffee"
const CORAL:="f44029"
const SUN:="ffaa1a"
const TIDE:="0989a3"
const INK:="163953"
const TILE:="c4522f"
const STEEL:="cddbe1"
var c
var fabric:SurfaceTool
static var surface:PlaneMesh

func build(campus):
	c=campus
	var old:Transform3D=c.frame
	var district:bool=c.district
	var state:int=c.rng.state
	c.frame=Transform3D(Basis.IDENTITY,CENTER-c.position)
	c.district=true
	c.gardens.exclude(CENTER,Vector3(57.,0.,23.))
	fabric=SurfaceTool.new()
	fabric.begin(Mesh.PRIMITIVE_TRIANGLES)
	basin()
	arcade()
	for side in [-1.,1.]:
		flags(side)
		ladder(side)
		for j in 3:
			var p:Vector3=Vector3(23.5*side,0.,(j-1)*6.27)
			parasol(p,[CORAL,TIDE,SUN][j if side<0. else 2-j])
			for d in [-1.,1.]:chair(p+Z*1.28*d,side,TIDE if j==1 else CORAL)
		for j in [-1.,1.]:
			c._palm(Vector3(side*26.96,0.,8.77*j),9.23+j*1.13,side*1.17,.84)
			c._palm(Vector3(side*17.82,0.,9.93*j),8.33-side*1.06,-side*.74,.72)
		rescue(side)
		gear(side)
	finish_canvas()
	c._flush()
	c.rng.state=state
	c.frame=old
	c.district=district

# Pennants, canvas, arches and signage trim are a single two-sided mesh.
func tri(a:Vector3,b:Vector3,d:Vector3,tone:String):
	fabric.set_color(Color(tone))
	fabric.set_normal((d-a).cross(b-a).normalized())
	fabric.add_vertex(a)
	fabric.add_vertex(b)
	fabric.add_vertex(d)

func panel(a:Vector3,b:Vector3,d:Vector3,e:Vector3,tone:String):
	tri(a,b,d,tone)
	tri(a,d,e,tone)

func finish_canvas():
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	fabric.set_material(mat)
	var node:=MeshInstance3D.new()
	node.name="PlungeCanvas"
	node.mesh=fabric.commit()
	node.transform=c.frame
	node.visibility_range_end=103.
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	c.add_child(node)

func basin():
	c._emit("b",U*.019,Vector3(56.99,.08,22.99),"e8cfaf",Basis.IDENTITY,"stone")
	for k in range(-12,13):
		for side:float in [-1.,1.]:
			c._box(Vector3(k*2.25,.06,9.95*side),Vector3(.019,.003,3.09),"c6ae9e")
	for j in range(-4,5):
		for side:float in [-1.,1.]:
			c._box(Vector3(22.76*side,.06,j*2.29),Vector3(11.39,.003,.019),"c6ae9e")
	c._box(U*.05,Vector3(33.76,.039,16.16),TIDE)
	c._box(U*.064,Vector3(33.54,.04,15.94),WHITE)
	c._box(U*.075,Vector3(32.28,.04,14.68),INK)
	for s in [-1.,1.]:
		for i in range(-16,17):
			c._box(Vector3(i,.084,7.65*s),Vector3(.014,.009,.612),"acb4b0")
		c._box(Vector3(0.,.07,s*8.337),Vector3(33.99,.02,.13),"889699")
		for j in 6:
			var k:=Vector3(16.791*s,0.,(j-2.5)*2.4)
			c._box(k+U*.22,Vector3(.564,.32,.56),WHITE)
			c._box(k+U*.407,Vector3(.695,.096,.694),TIDE)
			c._solid(k+U*.228,Vector3(.695,.456,.694))
			c._sign(k+U*.223-X*.295*s,str(j+1),.242,INK,-s*PI*.5)
	# Five floating lane dividers. No separate collision under the feet.
	for j in 5:
		var a:=Vector3(0.,.163,2.4*(j-2))
		c._beam(a-X*16.,a+X*16.,.066,WHITE)
		for n in 40:
			var q:Vector3=a+X*((n-19.5)*.8)
			c._beam(q-X*.28,q+X*.28,.123,CORAL if absf(q.x)>12. else "124f94" if j%2 else SUN)
	if not surface:
		surface=PlaneMesh.new()
		surface.size=Vector2(32.,14.4)
		surface.subdivide_width=95
		surface.subdivide_depth=47
		var water:=ShaderMaterial.new()
		water.shader=preload("res://world/plunge.gdshader")
		water.set_shader_parameter("grain",preload("res://fibres/pigment.png"))
		surface.material=water
	var waterline:=MeshInstance3D.new()
	waterline.name="HartParkWater"
	waterline.mesh=surface
	waterline.position=c.frame*(U*.149)
	waterline.visibility_range_end=163.
	waterline.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(waterline)

func flags(side:float):
	var mid:=X*11.47*side
	for s in [-1.,1.]:
		var p:Vector3=mid+Z*7.61*s
		c._cyl(p+U*1.89,.068,3.78,STEEL)
		c._cyl(p+U*.211,.166,.337,INK)
		c._round_solid(p+U*1.89,.105,3.78)
		c._anchor(p+U*3.78)
	for j in 20:
		var z:=(j-10)*.761
		var a:=mid+Vector3(0.,3.01+z*z*.012,z)
		z+=.761
		var b:=mid+Vector3(0.,3.01+z*z*.012,z)
		c._beam(a,b,.016,CREAM)
		tri(a.lerp(b,.12),b.lerp(a,.12),(a+b)*.5-U*.5+X*.106,[CORAL,WHITE,SUN,TIDE,WHITE][j%5])

func arcade():
	# Public arcade with paired arches, Spanish roof tiles and dark wood rafters.
	var p:Vector3=Z*9.946
	for j in 9:
		var pier:=p+X*((j-4)*3.8)
		c._box(pier+U*1.85,Vector3(.48,3.7,.63),CREAM)
		c._solid(pier+U*1.85,Vector3(.51,3.7,.65))
		for y in [.35,2.256]:
			c._box(pier+U*y,Vector3(.593,.142,.74),TILE)
			c._box(pier+U*(y+.103),Vector3(.645,.071,.803),CREAM)
		c._box(pier+U*.178,Vector3(.575,.339,.715),TIDE)
		if j==8:break
		var center:=pier+X*1.9+U*2.23
		for k in 16:
			var a:=PI*k/16.
			var b:=PI*(k+1)/16.
			var left:=center+Vector3(cos(a)*1.664,sin(a)*1.189,0.)
			var right:=center+Vector3(cos(b)*1.664,sin(b)*1.189,0.)
			panel(left-Z*.31,right-Z*.31,right+Z*.31,left+Z*.31,CREAM)
			for d in [-1.,1.]:
				var a0:Vector3=left+Z*.31*d
				var b0:Vector3=right+Z*.31*d
				panel(a0,b0,Vector3(b0.x,3.81,b0.z),Vector3(a0.x,3.81,a0.z),CREAM)
		if j in [0,1,6,7]:
			var bench:=center-U*1.789+Z*.81
			c._box(bench,Vector3(2.65,.101,.51),TIDE)
			for d in [-1.,1.]:c._box(bench+X*.98*d-U*.189,Vector3(.181,.36,.465),INK)
			c._solid(bench-U*.194,Vector3(2.65,.488,.51))
		var bulb:=center-Z*.481+U*.961
		c._cyl(bulb+U*.244,.054,.52,INK)
		c._emit("c",bulb,Vector3(.257,.351,.257),"ffdf85",Basis.IDENTITY,"light")
		c._cyl(bulb+U*.196,.302,.07,INK)
		c._cyl(bulb-U*.196,.302,.07,INK)
	c._box(p+U*3.761,Vector3(31.31,.219,2.846),"844332")
	c._solid(p+U*3.76,Vector3(31.31,.22,2.846),false)
	for d in [-1.,1.]:
		var pos:Vector3=p+U*4.036+Z*.746*d
		var slope:=Basis(X,.318*d)
		c._box(pos,Vector3(31.6,.142,1.59),TILE,slope)
		c._slope(pos,Vector3(31.6,.228,1.59),slope)
		for k in 123:
			var q:Vector3=pos+X*(k-61)*.257+U*.057
			c._beam(q-slope.z*.812,q+slope.z*.812,.157,["d66637","df7443","b94e2a"][k%3])
		c._anchor(p+X*d*15.+U*4.36)
	c._beam(p+U*4.31-X*15.78,p+U*4.31+X*15.78,.211,TILE)
	var sign:=p+U*4.474-Z*1.535
	c._box(sign,Vector3(12.77,1.68,.323),CREAM)
	c._box(sign-Z*.17,Vector3(12.433,1.41,.073),TIDE)
	c._box(sign-Z*.225,Vector3(12.32,1.284,.055),INK)
	c._solid(sign,Vector3(12.77,1.68,.396),false)
	c._box(sign+U*.856,Vector3(13.,.139,.644),TILE)
	c._anchor(sign+U*.94)
	c.district=false
	c._sign(sign-Z*.267,"H A R T   P A R K   P L U N G E",.886,CREAM,PI)
	c._sign(sign+Z*.178,"C I T Y   O F   O R A N G E",.746,INK)
	c.district=true

func parasol(base:Vector3,color:String):
	c._cyl(base+U*1.491,.076,2.982,INK)
	c._cyl(base+U*.14,.731,.16,WHITE)
	c._cyl(base+U*.696,.936,.078,WHITE)
	c._round_solid(base+U*.365,.936,.732)
	c._round_solid(base+U*1.689,.082,2.44,false)
	c._shade(base,4.48,3.76)
	var apex:=base+U*3.13
	c._anchor(apex)
	var points:=PackedVector3Array([apex])
	for i in 12:
		var t:=TAU*i/12.
		var s:=TAU*(i+1)/12.
		var a:=base+Vector3(cos(t)*1.955,2.472,sin(t)*1.955)
		var b:=base+Vector3(cos(s)*1.955,2.472,sin(s)*1.955)
		var tone:String=color if i%2 else WHITE
		tri(apex,a,b,tone)
		panel(a,b,b-U*.149,a-U*.149,tone)
		tri(a-U*.146,b-U*.146,(a+b)*.5-U*.236,tone)
		c._beam(apex-U*.031,a-U*.04,.027,CREAM)
		points.append(a)
	c._roof_collider(Vector3.ZERO,points)
	c._cyl(apex,.129,.176,INK)

func chair(p:Vector3,d:float,tone:String):
	var foot:=p-X*.43*d
	var head:=p+X*.664*d+U*.325
	var rot:=Basis(Z,.73*d)
	for side in [-1.,1.]:
		c._box(foot+U*.362+Z*.368*side,Vector3(1.488,.056,.049),WHITE)
		c._box(head+U*.362+Z*.368*side,Vector3(.989,.056,.049),WHITE,rot)
		c._box(foot+U*.192+X*.596*side*d,Vector3(.081,.351,.727),WHITE)
	for i in 7:
		var offset:Vector3=Z*(i-3)*.099+U*.39
		var color:=tone if i%2 else CREAM
		c._box(foot+offset,Vector3(1.492,.056,.1),color)
		c._box(head+offset,Vector3(.989,.056,.1),color,rot)
	c._solid(foot+U*.21,Vector3(1.488,.42,.759))
	c._slope(head+U*.38,Vector3(.99,.101,.751),rot)
	c._footprint(head+U*.375,Vector3(.82,.117,.75))

func rescue(side:float):
	var p:Vector3=Vector3(side*19.5,0.,side*3.22)
	for d in [-1.,1.]:
		var offset:Vector3=Z*.449*d
		for s in [-1.,1.]:
			c._beam(p+offset+X*.731*s,p+offset+X*.421*s+U*1.96,.096,WHITE)
		c._box(p+offset+U*2.23,Vector3(.974,.078,.089),CORAL)
		c._cyl(p+offset-X*.392*side+U*2.031,.09,.4,WHITE)
	for j in 5:
		c._box(p+X*side*(.729-.058*j)+U*(.3+j*.33),Vector3(.189,.085,.909),CORAL)
	c._box(p+U*1.894,Vector3(1.02,.158,1.06),CORAL)
	c._solid(p+U*.989,Vector3(1.052,1.978,1.04))
	var back:=p+U*2.285+X*.489*side
	c._box(back,Vector3(.107,.854,1.01),CORAL)
	c._solid(back,Vector3(.107,.854,1.01),false)
	c._sign(back-X*.062*side,"GUARD",.311,WHITE,-side*PI*.5)
	var ring:=p+U*1.018-X*.739*side
	for i in 16:
		var a:=TAU*i/16.
		var b:=TAU*(i+1)/16.
		c._beam(ring+Vector3(0.,sin(a),cos(a))*.483,ring+Vector3(0.,sin(b),cos(b))*.483,.171,WHITE if i%4==0 else CORAL)

func ladder(side:float):
	var base:=Vector3(8.91*side,0.,-7.447)
	for s:float in [-1.,1.]:
		var foot:=base+X*.417*s
		c._cyl(foot+U*.129-Z*.391,.18,.085,STEEL)
		for d:float in [-1.,1.]:
			c._cyl(foot+U*.391+Z*.391*d,.076,.665,STEEL)
		c._solid(foot+U*.493,Vector3(.099,.986,.814))
		for k in 9:
			var a:=PI*k/9.
			var b:=PI*(k+1)/9.
			c._beam(foot+Vector3(0.,.72+sin(a)*.366,cos(a)*.391),foot+Vector3(0.,.72+sin(b)*.366,cos(b)*.391),.077,STEEL)
	c._box(base+Z*.39+U*.208,Vector3(.819,.045,.139),STEEL)

func gear(side:float):
	# A striped towel and a thermos mark each occupied table.
	for j in 3:
		var p:=Vector3(23.5*side,0.,(j-1)*6.27)
		var bottle:=p+X*.249*side+Z*.113
		c._cyl(bottle+U*.891,.147,.311,TIDE if j%2 else CORAL)
		c._cyl(bottle+U*1.058,.118,.061,INK)
		c._cyl(bottle+U*.846,.153,.033,WHITE)
		var towel:=p-X*.859*side+Z*1.28*side+U*.436
		c._box(towel,Vector3(.475,.041,.779),SUN if j%2 else TIDE)
		for d:float in [-1.,1.]:
			c._box(towel+X*d*.156+U*.022,Vector3(.044,.007,.784),WHITE)

