extends RefCounted
## Historic center of the campus. Coordinates are local to Williams Mall.
const U:=Vector3.UP
const S:=Vector3.BACK
const X:=Vector3.RIGHT
const WHITE:="fff0dc"
const CREAM:="edcdae"
const SAND:="c58b70"
const COCOA:="512739"
const BRASS:="c3895b"
const MAROON:="57172d"

static var serif:SystemFont

static func build_parts(c):
	serif=SystemFont.new()
	serif.font_names=PackedStringArray(["Georgia","Baskerville","Times New Roman","Times","serif"])
	serif.font_weight=660
	# Each concave groove has an actual curved surface with soft ridges.
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const COUNT:=20
	const STEPS:=6
	for i in COUNT*STEPS:
		for k in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
			var u:float=(float(i)+k.x)/STEPS
			var a:=u*TAU/COUNT
			var rad:=Vector3(cos(a),0,sin(a))
			var tangent:=Vector3(-sin(a),0,cos(a))
			var groove:=.5-.5*cos(u*TAU)
			var radius:float=.76*(1.-k.y*.12)-.045*groove
			tool.set_normal((rad+tangent*sin(u*TAU)*.56+.01*U).normalized())
			tool.set_color(Color.WHITE.darkened(groove*.116))
			tool.set_uv(Vector2(u/COUNT,k.y))
			tool.add_vertex(rad*radius+U*k.y)
	c.meshes["flute"]=tool.commit()
	var ring:=TorusMesh.new()
	ring.rings=14
	ring.ring_segments=5
	ring.inner_radius=.32
	ring.outer_radius=.50
	c.meshes["roll"]=ring
	var globe:=SphereMesh.new()
	globe.rings=10
	globe.radial_segments=18
	c.meshes["pearl"]=globe
	var bell:=CylinderMesh.new()
	bell.height=1.
	bell.rings=0
	bell.radial_segments=18
	bell.top_radius=.5
	bell.bottom_radius=.31
	c.meshes["bell"]=bell
	grow(c)

static func signboard(c,p:Vector3,message:String,size:float,col:String,orient:=Basis.IDENTITY):
	var label:=Label3D.new()
	label.text=message
	label.font=serif
	label.font_size=84
	label.pixel_size=size/84.
	label.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.visibility_range_end=120.
	label.double_sided=false
	label.modulate=Color(col)
	label.outline_size=0
	label.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	label.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	label.transform=c.frame*Transform3D(orient,p)
	c.add_child(label)

static func column(c,x:float):
	var base:=Vector3(x,0,4.47)
	c._solid(base+U*2.28,Vector3(1.92,.37,1.92),false)
	c._round_solid(base+U*7.22,1.52,9.66,false)
	c._box(base+U*2.23,Vector3(1.92,.27,1.92),WHITE)
	c._box(base+U*2.41,Vector3(1.77,.12,1.77),SAND)
	for row in [[2.49,1.91,.17],[2.64,1.69,.14],[2.74,1.76,.09],[2.86,1.58,.18],[11.03,1.46,.105],[11.20,1.63,.21],[11.33,1.58,.10],[11.46,1.8,.12]]:
		c._emit("round",base+U*row[0],Vector3(row[1],row[2],row[1]),WHITE)
	c._emit("flute",base+U*2.89,Vector3(1.,8.17,1.),WHITE)
	for h in [2.59,10.99,11.21]:
		var r:=1.79 if h<5 else 1.58
		c._emit("roll",base+U*h,Vector3(r,1.,r),CREAM)
	c._emit("bell",base+U*11.6,Vector3(1.93,.52,1.93),WHITE)
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			var scroll:=base+Vector3(sx*.739,11.63,sz*.72)
			c._emit("round",scroll,Vector3(.68,.44,.68),CREAM,Basis(X,PI*.5))
			c._emit("roll",scroll+S*sz*.237,Vector3(.607,.68,.607),WHITE,Basis(X,PI*.5))
			c._emit("roll",scroll+S*sz*.24,Vector3(.31,.48,.31),SAND,Basis(X,PI*.5))
			c._emit("bloom",scroll+S*sz*.24,Vector3(.152,.142,.076),WHITE)
	c._box(base+U*11.98,Vector3(2.25,.24,2.12),WHITE)

static func casement(c,at:Vector3,w:float,h:float,door:=false):
	# Projecting surrounds, stepped aprons, inset sash and narrow muntins.
	var rail:="e9c59f" if not door else "915635"
	if at.z>.01:
		for d:float in [-1.,1.]:
			c._box(at+X*d*(w*.5+.08),Vector3(.17,h+.38,.215),CREAM)
	else:
		c._box(at+U*.03,Vector3(w+.34,h+.38,.215),CREAM)
		c._box(at+S*.14,Vector3(w+.16,h+.22,.12),COCOA)
		c._emit("b",at+S*.226,Vector3(w,h,.068),"2a3f63",Basis.IDENTITY,"glass")
	for j in 5:
		c._box(at+Vector3(w*(.25*j-.5),0,.271),Vector3(.075 if j%2==0 else .044,h,.061),rail)
	for j in 4:
		c._box(at+Vector3(0,h*(j/3.-.5),.267),Vector3(w+.06,.078 if j!=1 else .116,.073),rail)
	if door:
		for d in [-1.,1.]:
			var leaf:Vector3=at+X*w*d*.25
			c._box(leaf+S*.29-U*h*.345,Vector3(w*.489,h*.306,.112),"92563c")
			c._box(leaf+S*.36-U*h*.345,Vector3(w*.364,h*.22,.042),"663637")
			c._box(at+Vector3(d*.077,-.28,.38),Vector3(.038,.499,.04),"ffc676")
		for d in [-1,1]:
			c._box(at+X*d*w*.5+S*.30,Vector3(.118,h+.104,.128),rail)
	else:
		c._box(at-U*(h*.5+.144)+S*.17,Vector3(w+.53,.188,.452),WHITE)
		c._box(at+U*(h*.5+.146)+S*.122,Vector3(w+.42,.185,.24),WHITE)

static func memorial(c):
	c.frame=Transform3D(Basis.IDENTITY,Vector3(0,0,-31))
	# Give the portico and auditorium independent heights and pitches.
	preload("res://world/academic.gd").new(c).memorial()
	c._solid(Vector3(0,13.10,2.52),Vector3(18.46,2.04,5.96),false)
	# The player can run up the stairs and between the columns. Keep the
	# raised landing out of ground-level bot paths and loot placements.
	c._footprint(Vector3(0,1.05,3.55),Vector3(18.,2.10,7.1))
	c._solid(Vector3(0,1.05,2.45),Vector3(17.36,2.1,4.90),false)
	var ramp:=PackedVector3Array()
	for x in [-8.68,8.68]:
		ramp.append(Vector3(x,0,4.90))
		ramp.append(Vector3(x,2.1,4.90))
		ramp.append(Vector3(x,0,7.21))
	c._roof_collider(Vector3.ZERO,ramp)
	c._roof_mesh("roof",Vector3(0,15.966,2.53),Vector3(20.46,3.21,7.24))
	for d in [-1.,1.]:
		c._anchor(Vector3(d*23,12,0))
		c._anchor(Vector3(d*7,13.8,5))
	c._box(Vector3(0,.714,-7),Vector3(52.12,1.42,14.12),CREAM)
	# Copper-tile hipped roof and cast-stone belt course.
	for y in [1.46,6.66,11.56,11.746,12.02]:
		var e:=.22 if y<11.7 else .48
		for d in [-1.,1.]:
			c._box(Vector3(0,y,-7.+7.*d),Vector3(52.+e,.14 if y<11. else .22,e),WHITE)
			c._box(Vector3(d*26,y,-7.),Vector3(e,.14 if y<11. else .22,14.+e),WHITE)
	for d in [-1.,1.]:
		c._emit("b",Vector3(0,12.84,-7+d*3.53),Vector3(52.6,.21,7.42),"af4937",Basis(X,d*.225),"shingle")
		c._slope(Vector3(0,12.84,-7+d*3.53),Vector3(52.6,.25,7.42),Basis(X,d*.225))
		for j in range(-50,51):
			c._box(Vector3(j*.521,12.95,-7+d*3.53),Vector3(.093,.091,7.39),"d47755",Basis(X,d*.225))
		c._box(Vector3(d*24.72,6.56,.096),Vector3(.81,10.22,.29),CREAM)
		for x in [10.2,13.33,16.46,19.59,22.72]:
			for y in [4.13,9.15]:casement(c,Vector3(d*x,y,.042),1.655,2.98)
		var old:Transform3D=c.frame
		c.frame=old*Transform3D(Basis(U,d*PI*.5),Vector3(d*26.,0,-7))
		for y in [4.13,9.15]:
			for x in [-4.66,-1.55,1.55,4.66]:casement(c,Vector3(x,y,0),1.62,2.98)
		c.frame=old*Transform3D(Basis(U,PI),Vector3(0,0,-14))
		for y in [4.13,9.15]:
			for x in [1.56,4.68,7.8,10.92,14.04,17.16,20.28,23.4]:casement(c,Vector3(x*d,y,0),1.62,2.98)
		c.frame=old
		for x in [8.92,22.36]:
			c._emit("b",Vector3(x*d,13.49,-7),Vector3(1.53,2.32,1.69),"ac5141",Basis.IDENTITY,"brick")
			c._box(Vector3(x*d,14.64,-7),Vector3(1.76,.24,1.82),CREAM)
			c._solid(Vector3(x*d,13.55,-7),Vector3(1.7,2.42,1.8),false)
	# Auditorium ridge behind the gable, three entrance bays.
	c._box(Vector3(0,14.28,-8.1),Vector3(11.27,1.81,10.98),"dba585")
	c._solid(Vector3(0,13.6,-8.1),Vector3(11.27,3.17,10.98),false)
	c._emit("b",Vector3(0,14.44,-9.33),Vector3(9.12,4.28,9.11),"ac5141",Basis.IDENTITY,"brick")
	c._box(Vector3(0,16.58,-9.33),Vector3(9.44,.26,9.48),WHITE)
	c._solid(Vector3(0,14.5,-9.33),Vector3(9.44,4.42,9.48),false)
	for x in [-4.7,0.,4.7]:
		casement(c,Vector3(x,8.96,.523),2.38,2.93)
		for d in [-1.,1.]:c._box(Vector3(x+1.35*d,3.8,.58),Vector3(.171,3.43,.25),SAND)
		c._box(Vector3(x,6.04,.602),Vector3(2.85,.446,.115),SAND)
		c._box(Vector3(x,6.04,.675),Vector3(2.66,.268,.057),CREAM)
		c._box(Vector3(x,6.486,.65),Vector3(3.33,.163,.38),WHITE)
	for x in [-7.05,-2.35,2.35,7.05]:
		c._box(Vector3(x,7.2,.568),Vector3(1.09,9.6,.349),CREAM)
		column(c,x)
	c._box(Vector3(0,1.052,2.11),Vector3(16.68,2.105,4.34),CREAM)
	for j in 14:
		var z:=7.051-j*.165
		var rise:=.15*(j+1)
		c._box(Vector3(0,rise*.5,z*.5),Vector3(17.36,rise,z),CREAM)
		c._box(Vector3(0,rise-.034,z-.021),Vector3(17.54,.058,.196),WHITE)
	for d in [-1.,1.]:
		c._box(Vector3(d*8.55,1.36,1.673),Vector3(.94,2.72,3.76),WHITE)
		c._solid(Vector3(d*8.55,1.36,1.673),Vector3(.94,2.72,3.76),false)
		for j in 4:
			c._cyl(Vector3(d*8.47,2.64-j*.635,4.75+.73*j),.097,1.24,COCOA)
		c._beam(Vector3(d*8.47,3.23,4.73),Vector3(d*8.47,1.26,7.04),.121,COCOA)
	# Deep cornice, serif inscription, dentils, inset tympanum and gable caps.
	c._box(Vector3(0,13.096,2.52),Vector3(18.46,2.016,5.956),"e8bb94")
	for y in [12.116,12.31,13.62,13.8,14.04]:
		var width:=18.73 if y<13.7 else 19.4
		c._box(Vector3(0,y,2.57),Vector3(width,.158,6.28),WHITE)
	for j in range(-23,24):
		c._box(Vector3(j*.398,13.493,5.637),Vector3(.192,.18,.184),CREAM)
	signboard(c,Vector3(0,12.96,5.59),"MEMORIAL  HALL",.942,"462537")
	c._emit("roof",Vector3(0,15.488,2.55),Vector3(19.15,3.07,5.94),"ebba99")
	c._emit("roof",Vector3(0,15.43,5.579),Vector3(16.898,2.45,.206),"f3c7a9")
	for d in [-1.,1.]:
		for row in [[15.254,.156,9.35,.226,WHITE],[15.508,.214,9.85,6.99,WHITE],[15.737,.299,10.42,7.03,CREAM],[15.939,.109,10.71,7.24,COCOA]]:
			c._box(Vector3(d*row[2]*.481,row[0],5.712 if row[3]<1. else 2.53),Vector3(row[2],row[1],row[3]),row[4],Basis(S,-d*.304))
	c.frame=Transform3D.IDENTITY

static func lamp(c,p:Vector3,s:int,banner:bool):
	var wine:="602133"
	c._shade(p,1.4,1.4)
	c._solid(p+U*2.18,Vector3(.29,4.36,.29),true,false)
	c._anchor(p+U*4.207)
	c._box(p+U*.134,Vector3(.503,.28,.503),CREAM)
	c._box(p+U*.273,Vector3(.54,.044,.54),WHITE)
	c._emit("t",p+U*.739,Vector3(.314,.92,.314),wine,Basis.IDENTITY,"bronze")
	c._emit("round",p+U*2.272,Vector3(.112,2.71,.112),wine,Basis.IDENTITY,"bronze")
	for row in [[.326,.387,.084],[.428,.337,.064],[1.075,.248,.088],[1.177,.213,.049],[3.487,.191,.061],[3.565,.23,.087],[3.675,.309,.058],[4.151,.444,.087]]:
		c._emit("round",p+U*row[0],Vector3(row[1],row[2],row[1]),wine,Basis.IDENTITY,"bronze")
		c._emit("roll",p+U*(row[0]+row[2]*.48),Vector3(row[1]+.006,row[2]*1.8,row[1]+.006),BRASS,Basis.IDENTITY,"bronze")
	c._emit("pearl",p+U*1.133,Vector3(.268,.119,.268),wine,Basis.IDENTITY,"bronze")
	c._emit("pearl",p+U*3.902,Vector3(.458,.569,.458),"fff2d6",Basis.IDENTITY,"light")
	c._emit("pearl",p+U*4.207,Vector3(.421,.179,.421),wine,Basis.IDENTITY,"bronze")
	c._emit("bloom",p+U*4.311,Vector3(.095,.127,.095),BRASS,Basis.IDENTITY,"bronze")
	c._emit("bell",p+U*3.604,Vector3(.284,.168,.284),wine,Basis.IDENTITY,"bronze")
	for i in 8:
		var b:=Basis(U,i*PI*.25)
		c._emit("b",p+U*.727+b.z*.129,Vector3(.037,.625,.023),wine,b*Basis(X,-.042),"bronze")
	if banner:
		var orient:=Basis(U,.106 if s<0 else -.16)
		var dir:=orient.x*s
		var center:=p+dir*.534+U*2.445
		for sign in [-1.,1.]:
			var strap:Vector3=center+U*sign*1.015
			c._beam(strap-dir*.548,strap+dir*.441,.037,wine,"c","bronze")
			c._emit("bloom",strap+dir*.429,Vector3.ONE*.061,BRASS,orient,"bronze")
			c._emit("round",p+U*strap.y,Vector3(.165,.067,.165),wine,orient,"bronze")
			c._box(center+U*sign*.976,Vector3(.696,.014,.093),"e99f77",orient)
			c._box(center+dir*sign*.332,Vector3(.011,1.94,.092),"eda365",orient)
		c._box(center,Vector3(.707,2.003,.082),"8c1430",orient)
		signboard(c,center+orient.z*.06,"CHAPMAN",.314,"fff4d6",orient*Basis(S,-PI*.5))
		signboard(c,center-orient.z*.06,"CHAPMAN",.314,"fff4d6",orient*Basis(U,PI)*Basis(S,-PI*.5))

static func bench(c,p:Vector3,rotation:float):
	c.frame=Transform3D(Basis(U,rotation),p)
	c._shade(Vector3.ZERO,4.24,1.78)
	c._solid(U*.255,Vector3(2.62,.51,.683))
	c._slope(Vector3(0,.811,-.36),Vector3(2.62,.688,.099),Basis(X,-.24))
	const IRON:="302633"
	for i in 6:
		var tilt:float=(i-3)*-.033
		var center:=Vector3(0,.461+pow(i-2.4,2.)*.004,.117*i-.276)
		c._emit("b",center,Vector3(2.623,.067,.102),["bc6e42","c57b4d","b45d39","cb7350"][i%4],Basis(X,tilt),"wood")
	for i in 6:
		var y:float=.598+.107*i
		var z:float=-.287-.011*i-.004*i*i
		var tilt:float=-.079-.074*i
		c._emit("b",Vector3(0,y,z),Vector3(2.62,.093,.066),["b15c41","bc7546","c97757","d08557"][i%4],Basis(X,tilt),"wood")
		for d in [-1,1]:
			c._emit("bloom",Vector3(d*1.13,y+.008,z+.036),Vector3(.028,.028,.012),IRON,Basis.IDENTITY,"bronze")
	for sign in [-1.,1.]:
		var x:float=1.136*sign
		for d in [-1.,1.]:
			c._beam(Vector3(x,.02,d*.264),Vector3(x,.473,d*.192),.065,IRON,"c","bronze")
			c._box(Vector3(x,.021,d*.255),Vector3(.12,.041,.186),IRON)
		var pts:=[Vector2(-.433,1.159),Vector2(-.367,1.058),Vector2(-.327,.849),Vector2(-.298,.525),Vector2(-.239,.438),Vector2(.258,.431),Vector2(.309,.456),Vector2(.326,.506),Vector2(.297,.689),Vector2(.244,.747),Vector2(.159,.769),Vector2(-.217,.785),Vector2(-.264,.815),Vector2(-.304,.884)]
		for i in pts.size()-1:
			var pt:=Vector3(x,pts[i].y,pts[i].x)
			c._beam(pt,Vector3(x,pts[i+1].y,pts[i+1].x),.057,IRON,"c","bronze")
			c._emit("bloom",pt,Vector3.ONE*.058,IRON,Basis.IDENTITY,"bronze")
	c.frame=Transform3D.IDENTITY

static func seed_turf(c):
	# One shared square of individual blades, scattered with a random yaw.
	var turf:=SurfaceTool.new()
	turf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng:=RandomNumberGenerator.new()
	rng.seed=18058
	for i in 155:
		var p:=Vector3(rng.randf()-.5,-.014,rng.randf()-.5)
		var orient:=Basis(U,rng.randf()*TAU)
		var edge:=orient.x*rng.randf_range(.006,.013)
		var height:=rng.randf_range(.064,.152)
		var tip:=p+U*height+orient.z*rng.randf_range(.005,.063)
		var hue:=rng.randf()
		var n:=(U+orient.z*.73).normalized()
		for pt in [p-edge,p+edge,tip]:
			turf.set_uv(Vector2(hue,float(pt==tip)))
			turf.set_normal(n)
			turf.add_vertex(pt)
	c.meshes["blades"]=turf.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://williams_turf.gdshader")
	c.paint["field"]=mat

static func lawns(c):
	var rng:=RandomNumberGenerator.new()
	rng.seed=58144
	for side in [-1.,1.]:
		for z in range(-22,32):
			if z in [-14,-13,-12,-11,-10,-9,13,14,15,16]:continue
			for x in range(3,17):
				var center:=Vector3(side*(x+.55),0,z+.5)
				var orient:=Basis(U,rng.randi_range(0,3)*PI*.5)
				c._emit("blades",center,Vector3(1.,rng.randf_range(.77,1.11),1.),"ffffff",orient,"field")
				# Three cut lengths, interleaved only along the edges of the main promenade.
				if x<8:
					for i in 2:
						orient=orient*Basis(U,PI*.5)
						c._emit("blades",center,Vector3(1.,.853+i*.243,1.),"ffffff",orient,"field")

static func grow(c):
	# Folded curved leaves with a contrasting keel. One shared daisy mesh.
	var t:=SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 4:
		var q:=j*.25
		var r:=q+.25
		var a:=Vector3(0.,1.45*q-.45*q*q,q*q)
		var b:=Vector3(0.,1.45*r-.45*r*r,r*r)
		for d in [-1.,1.]:
			var e:=a+Vector3(sin(q*PI)*.5*d,-.064,.038)
			var f:=b+Vector3(sin(r*PI)*.5*d,-.064,.038)
			var tone:=Color.WHITE.darkened((1.-q)*.33+(.12 if d<0 else 0.))
			c._tri(t,a,e,b,tone)
			c._tri(t,b,e,f,tone)
	c.meshes["lance"]=t.commit()
	t=SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 8:
		var b:=Basis(U,TAU*j/8.)
		var left:=b*Vector3(-.13,.134,.356)
		var right:=b*Vector3(.13,.134,.356)
		var end:=b*Vector3(0.,.176,.51)
		c._tri(t,Vector3.ZERO,right,left,Color(1.,.961,.879))
		c._tri(t,left,right,end,Color.WHITE)
	c.meshes["daisy"]=t.commit()

static func branch(c,fork:Vector3):
	var rng:=RandomNumberGenerator.new()
	rng.seed=88451
	var elbow:=fork+Vector3(1.528,.295,2.463)
	c._beam(fork,elbow,.484,"764034","t","bark")
	for i in 4:
		var tip:=elbow+Vector3(2.16-i*.85,1.19+.4*sin(i*2.3),1.+i*.86)
		c._beam(elbow,tip,.228,"693532","t","bark")
		for j in 10:
			var p:=tip+Vector3(rng.randf_range(-1.23,1.23),rng.randf_range(-.39,.698),rng.randf_range(-1.37,1.37))
			c._beam(tip,p,.069,"854738","t")
			c._canopy(p,Vector3(1.37,1.07,1.46),["9938cb","c045f8","a349dd","dd6dea"][j%4])
			for k in 3:
				var at:=p+Vector3(rng.randf_range(-.618,.618),rng.randf_range(-.465,.718),rng.randf_range(-.488,.488))
				c._canopy(at,Vector3(.445,.375,.416),"fbbdfa" if k==0 else "cd67fa")

static func garlands(c):
	# Seeded separately from campus layout, with no added navigation volumes.
	var rng:=RandomNumberGenerator.new()
	rng.seed=727248
	for d in [-1.,1.]:
		for z in [-19.57,1.67,4.35,11.39,21.41,22.58]:
			if d>0. and z>=9.:continue
			var axis:=Vector3(5.143*d,.267,z)
			c._shade(axis-U*.267,2.68,4.56)
			c._box(axis,Vector3(.89,.536,2.966),"304221")
			c._solid(axis+U*.092,Vector3(1.276,.718,3.29))
			for j in 10:
				for side in [-1.,1.]:
					var at:Vector3=axis+S*(.311*j-1.385)+X*.252*side
					c._canopy(at,Vector3(.964,.886,.692),"568522")
					c._canopy(at+U*.257,Vector3(.744,.487,.654),"91ae22")
			for j in 65:
				var p:Vector3=axis+S*rng.randf_range(-1.5,1.5)-X*d*rng.randf_range(.77,1.54)
				p.y=rng.randf_range(.175,.384)
				var w:=rng.randf_range(.108,.167)
				c._canopy(p-U*.105,Vector3(.419,.358,.412),"78a63b" if j%3 else "458421")
				var tilt:=Basis(U,rng.randf()*TAU)*Basis(X,rng.randf_range(.118,1.511))
				p+=U*.119
				c._emit("daisy",p,Vector3.ONE*w,["fffefa","ffe885","ffffff","fffdeb","ffffff"][j%5],tilt,"leaf")
				c._emit("bloom",p+tilt.y*.011,Vector3.ONE*w*.292,"ffb521")
			for j in 17:
				var basis:=Basis(U,j*2.398)
				var root:=axis-U*.287+basis.z*.305
				c._emit("lance",root,Vector3(.363,rng.randf_range(1.016,1.781),rng.randf_range(.211,.82)),["2e692f","5d8c1e","316437","86a832"][j%4],basis,"leaf")
			for j in 4:
				var root:=axis-U*.102+S*(j-2)*.46
				var tip:=root+U*rng.randf_range(1.335,1.784)
				c._beam(root,tip,.024,"4d7528")
				for k in 3:
					var b:=Basis(U,j*2.41)*Basis(X,k*.505)
					c._emit("lance",tip,Vector3(.102,.326,.132),"ffab1a" if k==1 else "ff5425",b,"leaf")
	for j in 197:
		var p:=Vector3(-2.611+rng.randfn()*.562,.075,rng.randf_range(18.5,26.4))
		c._emit("bloom",p,Vector3(.079,.026,.044),["f798ff","ce40ed","ac46e7","ffb3ef"][j%4],Basis(U,j*2.47))
