extends "res://world/orange_site.gd"
## Palm and Cypress. The circular lobby leads to a cross-country passage
## between the double-height stages and the three-storey teaching wing.
const ORIGIN:=Vector3(-17,0,6)
const SAND:="dba779"
const BUFF:="efcf9d"
const CREAM:="fbe5b9"
const SLATE:="34536b"
const FASCIA:="ab9480"
const FILM:="933347"
const GALLERY:="ede0cc"
const SEATS:="aa403e"

func build(campus):
	c=campus
	r=c.rooms
	r.begin("dodge",v(-23.2,0,-11.2),v(23.2,13.7,12.1))
	c._footprint(v(0,4.6,-2.5),v(46.3,9.2,17.3))
	c._footprint(v(-17,4.6,9),v(11.6,9.2,5.6))
	grounds()
	rotunda()
	wings()
	transit()
	lobby()
	theater()
	stage(-9.,6.,false)
	stage(6.,23.,true)
	education()
	festival()
	occupancy()
	walkthrough()
	finish_site()

func grounds():
	paving(-28.5,0,11.,30.,"d8c6b1")
	paving(-17.,9.1,12.,11.8,"e1d2c0",.016)
	# Low fan steps at the apron, with a flush path round either side.
	for i in 3:
		facade(v(-18.76,.031+i*.021,14.58-i*.5),v(6.27,.048,.529),"ddcbbb")
		floor_trim(v(-18.76,.059+i*.021,14.79-i*.50),6.27,.052,"b6a28b")
	for d in [-1.,1.]:
		var urn:=v(-18.36+2.14*d,.03,12.)
		c._round_solid(urn+U*.321,.71,.638)
		c._sphere(urn+U*.328,v(.883,.732,.883),"f3dfb5")
		c._cyl(urn+U*.613,.732,.102,"ead1ab")
		c._cyl(urn+U*.674,.625,.049,"684945")
		c._flowerbed(urn+U*.7,.161,.138,5)
	paving(6,13.7,34,2.6,"d8c9b5")
	paving(25.,.2,4,28.5,"c8bcaa")
	paving(0,-13.,46,4.,"bfb6a9")
	facade(v(30.5,.021,0),v(7.,.068,30.),"53545d")
	parking(v(30.5,.062,-10.),-Q,6)
	c._palm(v(-27.725,0,3.116),8.52,-.41,.98)
	c._palm(v(-9.123,0,9.014),9.35,.41,1.09)
	c._palm(v(-29.,0,-9.),6.9,-.2)
	c._planter(v(-26,0,10.97))
	c._planter(v(-9.,0,10.85))
	# Grass verge, open at the drip lines and beneath the window bays.
	for k in 4:
		var x:float=[-3.18,4.39,11.45,19.48][k]
		street_tree(v(x,0,9.91+.33*cos(k)),[5.92,5.18,6.01,5.37][k],k)
		c._emit("round",v(x,.009,9.91+.33*cos(k)),v(1.63,.035,1.54),"7b553d")
	for bed in [[-8.86,3.41],[-2.08,5.04],[6.62,4.78],[14.55,4.05],[20.73,3.59]]:
		for i in 3:
			var h:=.59+.13*sin(i*4.+bed[0])
			var p:=v(bed[0]+(i-1)*bed[1]*.319,h*.444,6.98)
			c._canopy(p,v(bed[1]*.426,h,1.19),"4f6733" if i%2 else "678241")
		c._solid(v(bed[0],.264,6.98),v(bed[1],.528,1.02))
	# Keep plant counts stable across world seeds. These patches use the
	# same number of flower stems as the earlier continuous planting.
	c._flowerbed(v(-7.53,.04,7.31),1.55,.33,9)
	c._flowerbed(v(6.92,.04,7.36),2.34,.39,12)
	c._flowerbed(v(20.81,.04,7.23),1.39,.32,9)
	for i in 43:
		var p:=v(-9.93+i*.758,.009,11.957+.227*sin(i*3.97))
		c._emit("grass",p,v(.373,.203,.329),["64a131","8eab2f","74a739"][i%3],Basis(U,i*2.9),"leaf")
	cypress_bins()
	c._lamp(v(-32.8,0,9.55),1,false)
	c._lamp(v(24.8,0,10.),-1,false)
	for x in [-29.6,-27.8]:
		facade(v(x,.28,6.56),v(.158,.43,.54),INK)
	for j in range(4):
		facade(v(-28.7,.49,6.34+j*.149),v(2.62,.07,.121),"ba754c",0.,false,"wood")
	c._solid(v(-28.7,.29,6.56),v(2.62,.52,.596))
	# Stainless loop racks and wheel channels by the bicycle approach.
	for i in 5:
		var p:=v(-26.9,.055,-5.3+i*.89)
		for d in [-.45,.45]:c._cyl(p+v(d,.41,0),.063,.82,METAL)
		c._beam(p+v(-.45,.82,0),p+v(.45,.82,0),.067,METAL)
	c._solid(v(-26.9,.46,-3.52),v(.93,.92,3.68))
	bicycle(v(-26.93,.066,-3.653))
	for x in [-26.,-24.,-22.,-20.,-18.,-16.,-14.,-12.]:
		floor_trim(v(x,.068,14.65),1.9,.081,"ada18e")

func bicycle(p:Vector3):
	# Student commuter parked through the frame at the Palm entrance.
	var center:=p+v(0,.327,0)
	for dx in [-.542,.542]:
		var hub:Vector3=center+X*dx
		c._emit("c",hub,v(.071,.109,.071),METAL,Basis(X,Q))
		for i in 14:
			var ptr:=Basis(Z,i*TAU/14.).x
			var next:=Basis(Z,(i+1)*TAU/14.).x
			c._beam(hub+ptr*.324,hub+next*.324,.049,INK)
			if i%2==0:c._beam(hub,hub+ptr*.31,.012,"bdb1a0")
	var front:=center+v(.354,.449,0)
	var seat:=center+v(-.254,.469,0)
	for pair in [[seat,front],[seat,center-X*.542],[seat,center],[center,center-X*.542],[center,front],[front,center+X*.542],[front,front+U*.159]]:
		c._beam(pair[0],pair[1],.047,"cc5637")
	c._box(seat+U*.058,v(.238,.083,.153),INK)
	c._beam(front+v(0,.154,-.187),front+v(0,.154,.187),.037,INK)
	c._emit("c",center,v(.153,.066,.153),METAL,Basis(X,Q))
	c._solid(center+U*.134,v(1.775,.943,.295))

func street_tree(at:Vector3,h:float,k:int):
	# Use the canopy kit's six branch clusters and its random sequence so
	# that the changes here do not rearrange plantings in the next lot.
	var dia:float=[.489,.356,.612,.427][k]
	var bark:String=["80624c","927158","654937","8f6c50"][k]
	var fork:=at+v(c._range(-.417,.417),h*[.406,.485,.354,.451][k],.124*sin(k))
	var bend:=at.lerp(fork,.493)+X*.079*cos(k*3.)
	c._shade(at,4.9,3.27)
	c._beam(at,bend,dia,bark,"t")
	c._beam(bend,fork,dia*.834,bark,"t")
	for i in 4:
		var root:=Basis(U,k*.61+i*1.58).z
		c._beam(at+root*dia*.635,at.lerp(bend,.386),dia*.416,bark,"t")
	for j in 6:
		var d:=Basis(U,j*2.405+k*.827).z
		var ext:Vector3=d*h*c._range(.155,.384)
		if j==5:ext=U*h*.209
		var crown:Vector3=fork+ext+U*h*c._range(.28,.47)
		var knot:=fork+ext*.606+U*h*(.157+.043*sin(j*2.393+k))
		c._beam(fork,knot,dia*.509,bark,"t")
		c._beam(knot,crown,dia*.359,bark,"t")
		var size:float=h*c._range(.325,.486)
		c._canopy(crown,v(1.083,.91,1.)*size,["2e683d","365b3d","1f6745","3a7132"][k])
		for l in 7:
			var p:=crown+v(cos(l*2.41)*.368,c._range(-.196,.319),sin(l*2.41)*.358)*size
			var scale:float=c._range(.406,.773)*size
			if j%3==k%3 and l%3==2:continue
			c._canopy(p,v(1.07,.863,.95)*scale,["88a839","769c37","87b54a","9cad35"][k] if p.y>crown.y+.037*size else "42813b")
	c._solid(at+U*h*.271,v(dia+.144,h*.542,dia+.124),true,false)
	c._anchor(fork+U*h*.22)

func cypress_bins():
	# Two sorting streams in a shared enamel housing, recessed mouths
	# and front pull-outs. A single collider keeps the pavement smooth.
	var p:=v(-12.81,.062,13.33)
	c._solid(p+U*.569,v(1.616,1.139,.683))
	c._box(p+U*.065,v(1.603,.104,.683),"3f4141")
	for d in [-1.,1.]:
		var q:Vector3=p+X*d*.395
		var bin:String="15589d" if d<0 else "ece8da"
		var trim:String="ecf0ea" if d<0 else "47474a"
		facade(q+U*.544,v(.782,.923,.648),bin,0.,false,"steel")
		c._box(q+v(0,.47,.33),v(.696,.663,.025),bin)
		c._box(q+U*1.021,v(.803,.086,.703),bin)
		c._emit("b",q+v(0,1.123,.017),v(.775,.074,.685),bin,Basis(X,.26),"steel")
		c._box(q+v(0,1.203,-.29),v(.778,.138,.083),bin)
		c._emit("b",q+v(0,1.141,.112),v(.428,.027,.253),INK,Basis(X,.26))
		c._box(q+v(0,.815,.342),v(.596,.167,.025),trim)
		c._sign(q+v(0,.82,.36),"RECYCLE" if d<0 else "LANDFILL",.118,bin)
		c._box(q+v(0,.612,.353),v(.233,.041,.041),trim)

func rotunda():
	# Six chord bays with clear glazing and a projecting central blade.
	var w:=12.*sin(PI/12.)
	var ap:=6.*cos(PI/12.)
	for i in 6:
		var yaw:=(i-2.5)*PI/6.
		var b:=Basis(U,yaw)
		var p:=ORIGIN+b.z*ap
		var entry:=i==2 or i==0
		var gap:=2.52 if entry else 2.18
		var strip:=(w-gap)*.5
		for d in [-1.,1.]:
			facade(p+b.x*d*(w-strip)*.5+U*1.8,v(strip+.083,3.6,.31),SAND,yaw,true)
			facade(p+b.x*d*(w-.49)*.5+U*6.26,v(.58,5.32,.31),SAND,yaw,true)
		if entry:
			r.door(p,gap,3.15,"ccc0a0",yaw,true)
			c._sign(p+b.x*1.48+U*2.714+b.z*.205,"283",.271,"564846",yaw)
		else:
			r.window(p+U*1.575,gap,3.15,yaw,"b9ae9e")
		facade(p+U*3.375,v(gap,.45,.3),SAND,yaw,true)
		facade(p+U*4.12,v(w-1.,1.04,.30),BUFF,yaw,true)
		r.window(p+U*6.01,w-1.,2.74,yaw,"afaba4")
		facade(p+U*8.15,v(w-1.,1.54,.30),SAND,yaw,true)
		facade(p+U*7.52+b.z*.15,v(w-.57,.363,.64),"eee1ca",yaw)
		facade(p+U*7.33+b.z*.26,v(w-.65,.052,.37),"948673",yaw)
		facade(p+U*4.522+b.z*.13,v(w-.84,.219,.32),"e9dbca",yaw)
		for corner in [-1.,1.]:
			var jamb:Vector3=p+b.x*corner*(gap*.5+.047)+b.z*.143
			facade(jamb+U*1.579,v(.08,3.158,.074),"b59e87",yaw)
			facade(jamb+U*.135,v(.11,.269,.119),"968472",yaw)
		facade(p+U*6.01+b.z*.12,v(.127,2.76,.24),"9e876e",yaw)
		for h in [5.56,6.46]:
			facade(p+U*h+b.z*.095,v(w-1.,.039,.081),METAL,yaw)
		facade(p+U*8.1+b.z*.16,v(w+.125,.044,.048),"a47f5e",yaw)
		for j in 3:
			var tilt:=yaw+(j-1)*PI/18.
			var z:=Basis(U,tilt).z
			# Deep stepped marquee, lined with warm recessed spots.
			facade(ORIGIN+U*3.62+z*6.48,v(1.33,.36,1.69),FASCIA,tilt,true)
			facade(ORIGIN+U*3.938+z*7.256,v(1.302,.539,.12),"f4dcb9",tilt)
			facade(ORIGIN+U*3.638+z*7.259,v(1.309,.066,.145),"c0a589",tilt)
			facade(ORIGIN+U*3.481+z*7.29,v(1.318,.082,.126),"a68d7c",tilt)
			c._emit("c",ORIGIN+U*3.434+z*6.77,v(.218,.036,.218),"604c41")
			facade(ORIGIN+U*4.225+z*7.275,v(1.316,.066,.166),"a58b74",tilt)
			c._emit("c",ORIGIN+U*3.43+z*6.77,v(.123,.037,.123),"ffcb6c",Basis.IDENTITY,"light")
		c._anchor(p+U*9.)
	# Cast metal letters wrap the drum without drifting off the canopy.
	inscription()
	blade()
	for item in [[9.,12.54,.34,FASCIA],[9.47,9.94,.61,SLATE],[9.82,11.72,.19,"a19186"],[10.482,9.27,1.158,FASCIA],[11.13,9.46,.172,"d9c8ac"],[11.31,9.22,.201,"af957b"],[11.465,9.62,.149,"f2dcb7"]]:
		var top:Vector3=ORIGIN+U*item[0]
		c._emit("round",top,v(item[1],item[2],item[1]),item[3],Basis.IDENTITY,"plaster")
		c._round_solid(top,item[1],item[2],false)
	for i in 16:
		var p:=ORIGIN+Basis(U,i*PI/8.).z*5.24
		c._cyl(p+U*9.45,.17,.62,"817667")
		c._emit("c",p+U*9.217,v(.205,.088,.205),"ffa44f",Basis.IDENTITY,"light")
	for i in 24:
		var angle:=i*PI/12.
		var out:=Basis(U,angle).z
		facade(ORIGIN+out*4.659+U*10.468,v(.056,1.064,.109),"dfc9a7",angle)
	# Ceiling and floor discs trimmed around the central stair hall.
	r.piece("round",ORIGIN+U*.021,v(12.,.051,12.),"9f9e9a",Basis.IDENTITY,"rug")
	r.piece("round",ORIGIN+U*8.778,v(11.7,.128,11.7),GALLERY,Basis.IDENTITY,"plaster")
	r.piece("round",ORIGIN+U*8.673,v(8.82,.118,8.82),"c8b292",Basis.IDENTITY,"plaster")
	r.piece("round",ORIGIN+U*8.56,v(8.35,.126,8.35),IVORY,Basis.IDENTITY,"plaster")
	for i in 14:
		r.cyl(ORIGIN+U*8.48+Basis(U,i*TAU/14.).z*3.77,.103,.044,"fffcd5")

func inscription():
	# Bake both runs into one curved mesh with physical depth. A tangent
	# plane clips the last letters when viewed obliquely along Cypress.
	var positions:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var indices:=PackedInt32Array()
	var text:=TextMesh.new()
	text.font=c.campus_font
	text.font_size=48
	text.pixel_size=.01
	text.depth=.048
	text.curve_step=4.
	for row in [["CHAPMAN UNIVERSITY",-68.4,4.47,.313],["DODGE   COLLEGE   OF   FILM   AND   MEDIA   ARTS",-4.,8.74,.341]]:
		text.text=row[0]
		var arrays:=text.get_mesh_arrays()
		var extent:=text.get_aabb()
		var origin:=extent.get_center()
		var start:=positions.size()
		for i in arrays[Mesh.ARRAY_VERTEX].size():
			var point:Vector3=arrays[Mesh.ARRAY_VERTEX][i]-origin
			var angle:=deg_to_rad(row[1])+float(row[2])*point.x/(extent.size.x*7.375)
			var rotation:=Basis(U,angle)
			positions.append(rotation.z*(7.366+point.z)+U*point.y*row[3]/extent.size.y)
			normals.append(rotation*arrays[Mesh.ARRAY_NORMAL][i])
		for index in arrays[Mesh.ARRAY_INDEX]:indices.append(start+index)
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=positions
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_INDEX]=indices
	var letters:=ArrayMesh.new()
	letters.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var metal:=StandardMaterial3D.new()
	metal.albedo_color=Color("382e31")
	metal.metallic=.23
	metal.roughness=.69
	letters.surface_set_material(0,metal)
	var sign_mesh:=MeshInstance3D.new()
	sign_mesh.mesh=letters
	sign_mesh.name="MarionKnottMarquee"
	sign_mesh.transform=c.frame*Transform3D(Basis.IDENTITY,ORIGIN+U*3.945)
	sign_mesh.visibility_range_end=53.
	sign_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(sign_mesh)

func blade():
	var b:=Basis(U,-PI/4.)
	var p:=ORIGIN+b.z*6.
	for panel in [[.48,1.87,14.75,"bb875f"],[1.26,1.,15.79,"ffe0a8"],[1.83,.14,16.23,"bdc4c5"]]:
		facade(p+b.z*panel[0]+U*panel[2]*.5,v(.52,panel[2],panel[1]),panel[3],-PI/4.,true)
	for side in [-1.,1.]:
		var sign_base:Vector3=p+b.x*.45*side+b.z*1.16+U*4.27
		var angle:float=-PI/4.+side*Q
		for t in [-.48,.48]:
			c._beam(sign_base+b.z*t,sign_base+b.z*t+U*10.15,.081,"afa59a")
		for i in 12:
			var a:=sign_base+U*i*.844
			for t in [-.47,.47]:
				c._beam(a+b.z*t,a-b.z*t+U*.844,.046,"ac9e8c")
		facade(sign_base-b.x*.081*side+U*5.065,v(1.016,10.27,.07),"554842",angle)
		# Dark bronze backplate separates the light letters from the bracing.
		facade(sign_base+b.x*.041*side+U*5.065,v(.425,10.12,.039),"403436",angle)
		for level in [.081,10.06]:
			facade(sign_base+b.x*.055*side+U*level,v(1.10,.065,.158),METAL,angle)
		c._sign(sign_base+b.x*.089*side+U*5.154,"M\nA\nR\nI\nO\nN\nK\nN\nO\nT\nT\nS\nT\nU\nD\nI\nO\nS",.465,"ffefd1",angle)
		c.get_child(-1).line_spacing=-25
	c._anchor(p+b.z*1.83+U*16.2)
	r.light(p+b.z*1.97+U*4.59,"ffca72",2.6,4.72)

func wings():
	# Ten-foot teaching bays at the street. Alternating warm recessed
	# massing, paired windows and the ribbon under the metal roof.
	for i in 10:
		var x:=-9.3+3.4*i
		for h in [0.,4.]:
			var col:=SAND if h==0 else BUFF
			var width:=1.88
			if h==0 or i>=8:
				r.wall(v(x,h+2.,6),v(3.4,4.,.31),col,"plaster")
				for y in [1.68,2.76]:
					facade(v(x,h+y,6.16),v(3.4,.041,.024),"997457")
			else:
				r.wall(v(x,4.526,6),v(3.4,1.052,.31),BUFF,"plaster")
				r.wall(v(x,7.68,6),v(3.4,.64,.31),BUFF,"plaster")
				for d in [-1.,1.]:
					r.wall(v(x+d*1.32,6.206,6),v(.76,2.308,.31),BUFF,"plaster")
				r.window(v(x,6.206,6),width,2.308,0.,"ac9780")
				facade(v(x,7.548,6.241),v(2.22,.341,.536),"f2e4c9")
				facade(v(x,7.364,6.262),v(2.09,.046,.408),"9c876f")
				facade(v(x,4.871,6.18),v(2.17,.351,.349),"f7e7cb")
				facade(v(x,4.681,6.192),v(2.17,.042,.254),"b49879")
				facade(v(x,6.21,6.12),v(.159,2.31,.19),"937b62")
		if i<8:
			r.wall(v(x,8.374,6),v(3.4,.748,.31),"ada08d","plaster")
			r.wall(v(x,11.49,6),v(3.4,1.02,.31),"c9b293","plaster")
			r.window(v(x,9.864,6),3.4,2.232,0.,"8e9aa2")
			facade(v(x,8.328,6.143),v(3.351,.741,.078),"ece4d3" if i%2 else "decdaf")
			facade(v(x,11.425,6.143),v(3.351,.853,.078),"ece4d3" if i%2 else "decdaf")
			facade(v(x,8.709,6.245),v(3.402,.078,.258),"948778")
			facade(v(x,10.962,6.245),v(3.402,.078,.258),"948778")
			facade(v(x,11.844,7.382),v(3.402,.157,.163),"ad9f92")
			for d in [-1.,1.]:
				c._beam(v(x+d*1.42,8.76,6.16),v(x+d*1.42,11.85,7.29),.145,"9e9c99","b","steel")
	# West and north lobby return, roof below the circular cap.
	for j in 3:
		var z:=-.25+j*2.5
		for y in [0.,4.]:
			r.window(v(-23,y+1.75,z),2.5,3.5,-Q,"aa9b86")
			r.wall(v(-23,y+3.75,z),v(.30,.5,2.5),BUFF,"plaster")
			facade(v(-23.09,y+2.,z-1.24),v(.42,4.,.29),SAND,0.,true)
	r.wall(v(-23,8.43,2.25),v(.30,.86,7.5),BUFF,"plaster")
	r.slab(v(-17,8.697,2.19),v(12.,.24,7.62),GALLERY,"plaster")
	r.wall(v(-11,10.,2.25),v(.24,4.,7.5),BUFF,"plaster")
	# Outer return and an operable second street entrance.
	for side in [[-1.5,-1.08],[1.58,6.]]:
		r.wall(v(23,4.,(side[0]+side[1])*.5),v(.30,8.,side[1]-side[0]),SAND,"plaster")
	r.door(v(23,0,.25),2.66,3.12,SLATE,Q,true)
	r.wall(v(23,5.56,.25),v(.30,4.88,2.66),BUFF,"plaster")
	r.slab(v(19.6,8.04,2.25),v(7.1,.25,7.86),BUFF,"plaster")
	r.wall(v(16.2,10.,2.25),v(.28,4.,7.5),BUFF,"plaster")
	r.wall(v(2.6,10.,-1.5),v(27.2,4.,.26),BUFF,"plaster")
	# Fill the haunch under the curved metal roof at each spring line.
	for z in [-1.5,6.]:
		r.wall(v(2.6,12.245,z),v(27.2,.493,.299),"c9b293","plaster")
		facade(v(2.6,11.937,z),v(27.4,.14,.39),FASCIA)
	r.wall(v(7.,9.98,-11.001),v(32.,.369,.284),CREAM,"plaster")
	facade(v(20.,7.78,6.17),v(6.8,.199,.28),FASCIA)
	facade(v(23.67,3.28,.24),v(2.13,.22,3.69),FASCIA,0.,true)
	c._sign(v(20.3,3.44,6.21),"283",.46,"60534a")
	# Deep rooms toward Lemon, flat plant strip between the two vaults.
	r.wall(v(0,4.9,-11.),v(46.,9.8,.32),SAND,"plaster")
	for d in [-1.,1.]:
		r.wall(v(23*d,4.9,-6.25),v(.3,9.8,9.5),SAND,"plaster")
		for h in ([1.91,3.35,7.16,9.62] if d<0 else [7.16,9.62]):
			facade(v(23.16*d,h,-6.25),v(.08,.11,9.5),FASCIA)
		facade(v(23.17*d,8.36,-6.25),v(.068,2.27,9.5),CREAM)
		c._sign(v(23.23*d,6.1,-6.4),"KNOTT   /   283",.45,"704d43",d*Q)
	for i in 8:
		var x:=-20.125+i*5.75
		facade(v(x,8.29,-11.22),v(5.75,2.71,.18),BUFF)
		facade(v(x+2.72,4.91,-11.2),v(.35,9.82,.5),FASCIA)
		facade(v(x,5.85,-11.19),v(3.2,.80,.11),SLATE)
		for j in 4:
			facade(v(x,5.54+j*.205,-11.25),v(3.19,.072,.13),"ab9986")
		if i%2==0:
			facade(v(x,3.8,-11.27),v(.84,.17,.44),"4e4b51")
			facade(v(x,3.696,-11.27),v(.67,.048,.27),"fce0a0",0.,false,"light")
	service()
	r.slab(v(-16,9.8,-6.23),v(14.29,.26,9.93),FASCIA,"plaster")
	r.slab(v(7,9.8,-2.4),v(32.2,.26,2.15),FASCIA,"plaster")
	barrel(2.6,2.25,11.94,28.42,10.40,1.05)
	barrel(7.,-7.25,9.83,33.15,8.61,1.02)
	for x in [-18.,-12.,-6.,0.,6.,12.,18.]:
		var p:=v(x,10.47,-2.32)
		facade(p,v(2.23,1.1,1.31),"b6aba1",0.,true,"steel")
		for d in [-.51,.51]:
			c._cyl(p+v(d,.573,0),.86,.075,"52494f")
			c._cyl(p+v(d,.634,0),.22,.062,METAL)
		c._anchor(p+U*.65)
	# The upper floor has a dedicated static body. Keeping it separate
	# from thousands of door shapes prevents intermittent loss of floor
	# contact in a long free-roam session.
	var floors:=StaticBody3D.new()
	floors.name="KnottGallery"
	floors.transform=c.frame
	floors.collision_layer=1
	c.add_child(floors)
	upper_floor(floors,v(6.,3.897,2.25),v(34.,.206,7.49),"c7b397")
	# Top floor wraps a 2.8 metre stair opening.
	for cut in [[-11.,5.45,-1.5,6.],[5.45,11.6,-1.5,2.6],[5.45,11.6,5.4,6.],[11.6,16.2,-1.5,6.]]:
		upper_floor(floors,v((cut[0]+cut[1])*.5,7.897,(cut[2]+cut[3])*.5),v(cut[1]-cut[0],.206,cut[3]-cut[2]),"cfbaa3")

func upper_floor(floors:StaticBody3D,center:Vector3,size:Vector3,tint:String):
	c._emit("b",center,size,tint,Basis.IDENTITY,"tile")
	var slab:=CollisionShape3D.new()
	slab.shape=c._box_shape(size)
	slab.position=center
	floors.add_child(slab)

func service():
	# The smaller wing stops short of the stage. Set a narrow shadow joint
	# and a rainwater leader where the two stucco walls change height.
	facade(v(23.184,4.006,-1.502),v(.114,8.01,.324),"705747")
	facade(v(23.241,4.006,-1.7),v(.213,8.018,.146),"e5c294")
	facade(v(23.202,4.006,1.718),v(.155,8.011,.169),"e7cea8")
	for z in [-1.967,5.726]:
		c._cyl(v(23.306,4.062,z),.141,7.984,"907b66")
		c._beam(v(23.306,.238,z),v(23.469,.084,z),.154,"806a56")
		for y in [.528,3.815,7.612]:c._cyl(v(23.306,y,z),.184,.108,"63594d")
	for bay in [[3.775,3.686,"d4a073"],[-3.761,3.03,"d89c72"],[-6.969,3.132,"dba17a"],[-10.053,1.797,"d69e77"]]:
		var width:float=bay[1]
		var z:float=bay[0]
		# Thin wall panels stop at the expansion joints and the skirting.
		facade(v(23.157,3.452,z),v(.012,6.345,width),bay[2])
		facade(v(23.173,.161,z),v(.064,.285,width),"a9876a")
		for y in [1.912,3.35,6.598]:
			facade(v(23.191,y,z),v(.073,.119,width),"cea882")
			facade(v(23.176,y-.066,z),v(.052,.019,width),"826956")
	# Tension rods and a soffit light above the glass doors.
	for z in [-1.182,1.694]:
		c._beam(v(24.59,3.403,z),v(23.181,4.783,z),.041,METAL)
		facade(v(23.215,4.773,z),v(.138,.266,.185),"7d6d5d")
		facade(v(23.976,3.153,z*.59),v(.618,.034,.112),"ffe7ab",0.,false,"light")
	facade(v(24.751,3.316,.239),v(.086,.297,3.722),"e5ccab")
	facade(v(23.248,3.967,.249),v(.095,.567,2.571),"f1dabc")
	c._sign(v(23.309,3.975,.248),"STUDIO   ENTRANCE",.197,"775048",Q)
	facade(v(23.272,1.564,2.66),v(.193,1.015,.86),"7b5b46")
	facade(v(23.373,1.566,2.66),v(.036,.91,.794),"b78a4e")
	c._sign(v(23.397,1.608,2.659),"MKS\n283",.209,"fff0d3",Q)
	for z in [-3.373,-10.148]:
		facade(v(23.283,3.536,z),v(.317,.21,.692),"5a4540")
		facade(v(23.289,3.416,z),v(.228,.036,.553),"ffd694",0.,false,"light")
	# Cabinet, disconnects and conduit near the service bay.
	var box:=v(23.449,.963,-8.026)
	facade(box,v(.581,1.874,2.15),"97998e",0.,true,"steel")
	facade(box+U*.981,v(.647,.133,2.205),"7b796c")
	for side in [-1.,1.]:
		var q:Vector3=box+v(.296,0,.531*side)
		facade(q,v(.04,1.693,.992),"aaa993",0.,false,"steel")
		facade(q+v(.061,-.007,-side*.393),v(.071,.24,.044),INK)
		for i in 5:c._box(q+v(.039,-.741+i*.055,0),v(.032,.026,.691),"4d4e4c")
		c._cyl(v(23.275,2.622,q.z),.073,1.145,"8e8375")
		facade(v(23.275,3.149,q.z),v(.25,.257,.225),"645e55")
	facade(box+v(.338,.472,.544),v(.058,.199,.433),"efc763")
	# Break up the long elevation at the back with grouped equipment.
	for i in [1,3,6]:
		var p:=v(-20.125+i*5.75,.736,-11.751)
		facade(p,v(2.91,1.318,1.059),"887f73",0.,true,"steel")
		facade(p+U*.669,v(3.038,.097,1.207),"bdb29c")
		for d in [-.714,.714]:
			var fan:Vector3=p+v(d,.028,-.536)
			c._emit("c",fan,v(1.062,.103,1.062),"514c4a",Basis(X,Q))
			for k in 9:
				c._box(fan+v(0,(k-4)*.102,-.067),v(.99,.025,.051),"c7baa4")
		for d in [-1.,1.]:
			var top:Vector3=p+v(d*1.176,.73,.279)
			c._beam(top,top+U*2.731,.064,"806451")
			c._beam(top+U*2.731,top+U*2.731+Z*.37,.064,"806451")
		for d in [-1.,1.]:
			var bollard:Vector3=p+v(d*1.727,-.193,-.58)
			c._cyl(bollard,.195,.95,"e5a339")
			c._cyl(bollard+U*.381,.2,.072,IVORY)
			c._round_solid(bollard,.196,.951)

func barrel(x:float,z:float,y:float,width:float,span:float,rise:float):
	var count:=10
	var dz:=span/count
	for i in count:
		var z0:=(i-5)*dz
		var z1:=z0+dz
		var y0:=rise*(1.-pow(z0*2./span,2.))
		var y1:=rise*(1.-pow(z1*2./span,2.))
		var center:=v(x,y+(y0+y1)*.5,z+(z0+z1)*.5)
		var size:=v(width,.193,Vector2(dz,y1-y0).length()+.036)
		var b:=Basis(X,atan2(y0-y1,dz))
		c._emit("b",center,size,"c1b7ab",b,"steel")
		c._slope(center,size,b)
		for d in [-1.,1.]:
			c._emit("b",center+X*width*.5*d,size*v(.0065,2.28,1.),"958778",b)
			c._anchor(center+X*width*.5*d)
		for j in 12:
			c._emit("b",center+b.y*.103+X*(j-5.5)*width/12.,v(.046,.052,size.z),"887c73",b)
		# A dark clerestory facing each gable closes the curved roof profile.
		for side in [-1.,1.]:
			var side_x:float=x+side*(width-1.22)*.5
			var h:=(y0+y1)*.5
			facade(v(side_x,y+h*.5-.10,center.z),v(.12,h+.143,dz+.02),SLATE,0.,true,"glass")
			facade(v(side_x,y+h*.5-.10,center.z),v(.19,h+.143,.054),METAL)

func transit():
	doorway(-23.,-9.,-17.,-1.5,0.,9.8,GALLERY,3.)
	doorway(-9.,6.,-3.,-1.5,0.,9.8,GALLERY,2.64)
	doorway(6.,23.,14.,-1.5,0.,9.8,GALLERY,2.64)
	for x in [-9.,6.]:
		r.box(v(x,4.85,-6.25),v(.21,9.7,9.5),"4b454c",true)
	r.box(v(0,.015,-2.5),v(46.,.033,17.),"c6baab",false,0.,"tile")
	for passage in [[-3.,0.,"STAGE  01     /     CAMERA"],[14.,0.,"STAGE  02     /     VFX"]]:
		r.box(v(passage[0],3.185,-1.31),v(3.59,.574,.25),FILM)
		r.label(v(passage[0],3.19,-1.175),passage[2],.233,IVORY)
	for x in [-7.,-.5,8.,15.,21.]:
		fluorescent(v(x,3.699,.17),"ffe7c7",1.96,1.69)
		fluorescent(v(x,7.699,.17),"ffecd4",1.96,1.37)
	for x in [-9.,-4.,0.,6.,12.,15.93]:
		r.box(v(x,10.86,.1),v(1.72,.088,.24),GALLERY,false,0.,"warm")
		r.beam(v(x,10.86,.1),v(x,12.62,.1),.017,METAL)
		r.light(v(x,10.71,.1),"ffd399",1.62,5.4)
	for q in [[-16.6,0.],[6.,4.]]:
		var p:=v(q[0],q[1],4.)
		# Up toward camera right. Two open flights with continuous handrails.
		r.stair(p,2.64,5.6,4.,-Q,"ba9d83")
		r.piece("b",p+v(2.8,1.874,0),v(6.88,.20,2.61),GALLERY,Basis(Z,atan2(4.,5.6)),"plaster")
		for d in [-1.,1.]:
			var at:Vector3=p+Z*d*1.29
			for j in 9:
				r.cyl(at+v(j*.7,.5+j*.5,0),.051,1.0,METAL)
			for h in [.22,.481,.74,.974]:
				r.beam(at+U*h,at+v(5.6,h+4.,0),.063 if h>.9 else .033,METAL)
			# Keep the slanted collision box between the end posts. The
			# rotated lower corner otherwise projects into the turn.
			c._slope(at+v(2.8,2.45,0),v(6.21,.91,.071),Basis(Z,atan2(4.,5.6)))
	guard(v(-11,4,-1.44),v(-11,4,2.66))
	guard(v(-11,4,5.28),v(-11,4,5.91))
	guard(v(5.45,8,2.6),v(5.45,8,5.4))
	for z in [2.61,5.39]:guard(v(5.45,8,z),v(11.56,8,z))
	# Trim, poster lightboxes and two-tone corridor wainscot.
	for y in [0.,4.,8.]:
		for x in ([-9.75,-7.15,-.31,3.6,6.65,9.65,16.94,20.25] if y==0. else [-9.,-4.,1.,6.,11.,15.]):
			poster(v(x,1.84+y,-1.34),int(absf(x*2.2+y))%4)
		if y>0:
			r.box(v(2.6,y+.103,-1.34),v(27.1,.21,.115),"866957")
			r.box(v(2.6,y+1.16,-1.34),v(27.1,.092,.115),"ac8765")
	for x in [3.6,8.6,19.6]:
		r.box(v(x,.415,-.938),v(2.14,.139,.60),"c49066",true,0.,"oak")
		for d in [-1.,1.]:
			r.box(v(x+d*.78,.173,-.938),v(.14,.349,.48),INK)

func guard(a:Vector3,b:Vector3):
	var count:=ceili(a.distance_to(b)/1.36)
	for j in count+1:r.cyl(a.lerp(b,float(j)/count)+U*.49,.059,.98,METAL)
	for h in [.22,.481,.74,.974]:r.beam(a+U*h,b+U*h,.068 if h>.9 else .031,METAL)
	c._slope((a+b)*.5+U*.5,(b-a).abs()+v(.057,1.,.057),Basis.IDENTITY)

func poster(p:Vector3,i:int):
	var ink:String=["50b7ba","e39955","c26889","899ed5"][i]
	r.box(p,v(1.116,1.66,.091),"52434b",false,0.,"steel")
	r.box(p+Z*.049,v(1.022,1.56,.032),ink)
	r.piece("c",p+v(-.085,.194,.077),v(.632,.022,.632),"ffe7ae",Basis(X,Q),"plain")
	# Four in-world student films, including a campus parking saga.
	for k in 6:
		var h:=.093+absf(sin(k+i))*.38
		r.box(p+v(-.412+k*.166,-.28+h*.5,.10),v(.168,h,.029),INK)
	r.box(p+v(0,-.50,.105),v(1.,.45,.018),INK)
	r.label(p+v(0,-.465,.119),["THE LAST STALL","REWIND","ROLL CALL","LOT 41"][i],.124 if i==0 else .157,IVORY)
	for j in [-.25,.25]:r.box(p+v(j,-.638,.119),v(.351,.023,.018),ink)
	r.box(p+v(0,.815,.112),v(.93,.031,.072),"ffdc98",false,0.,"warm")

func lobby():
	var p:=v(-17,4.21,.65)
	for x in [-21.34,-20.,-14.,-12.64]:
		r.box(v(x,4.263,.08),v(.561,8.53,.55),GALLERY,true,0.,"plaster")
		r.box(v(x,1.92,.394),v(.105,1.04,.077),"ffefbd",false,0.,"warm")
	guard(v(-21.2,4.7,.09),v(-12.68,4.7,.09))
	for side in [-1.,1.]:
		r.box(p+v(side*3.66,0,0),v(.53,1.67,.37),FILM)
		for k in [-.11,0.,.11]:
			r.box(p+v(side*3.66+k,0,.196),v(.032,1.34,.056),"ce78f1",false,0.,"warm")
	r.box(p,v(6.91,1.48,.346),"eee5d7",false,0.,"warm")
	for h in [-.83,.83]:
		r.box(p+U*h,v(7.82,.226,.396),"b74131")
		for i in 43:
			r.piece("b",p+v((i-21)*.18,h,.21),v(.05,.05,.043),"ffbd63",Basis(Z,.799),"warm")
	r.label(p+v(0,.01,.184),"W E L C O M E    T O\nD O D G E    C O L L E G E\nO F    F I L M   A N D   M E D I A   A R T S",.269,INK)
	r.label(p+v(0,1.35,.222),"C H A P M A N   F I L M",.614,"cf54df")
	r.light(p+v(0,1.24,1.),"efa2ff",1.27,5.8)
	for d in [-1.,1.]:
		r.light(v(-17+2.3*d,5.72,6.),"ffdfbc",3.5,9.8)
		r.light(v(-17+2.31*d,2.62,9.),"ffd8a0",1.6,4.5)
	# Red carpet splits to meet both exterior doors.
	for data in [[-17.,3.43,9.64,.0,.062],[-19.18,6.69,6.7,-1.17,.069],[-18.15,9.19,5.10,-.280,.077]]:
		r.box(v(data[0],data[4],data[1]),v(2.69,.008,data[2]),"bd382f",false,data[3],"rug")
	# The festival lobby displays flank the open passage. The two floor
	# circles turn the carpet into a continuous fork toward the glass doors.
	for paver in [v(-17.54,.073,6.26),v(-17.97,.074,8.66)]:
		r.piece("round",paver,v(3.07,.004,3.07),"bd382f",Basis.IDENTITY,"rug")
	premiere()
	for k in 4:
		var a:=.23+k*.27
		var seat:=ORIGIN+Basis(U,a).z*4.59
		r.box(seat+U*.25,v(1.32,.462,.845),"b9875c",true,a,"oak")
		r.box(seat+U*.499,v(1.34,.08,.91),"e6b789",false,a,"oak")
	for k in 3:
		var seat:=v(-22.31+k*.57,.427-k*.14,3.73)
		r.box(seat,v(.62,seat.y*1.96,4.27),"c98f61",true,0.,"oak")
	r.prop("book",v(-22.27,.858,4.21),.33,"323457")
	r.prop("mug",v(-22.12,.86,4.52))
	r.prop("plant",v(-12.18,0,6.33))
	# A planted ficus in the lobby window.
	r.cyl(v(-12.57,.44,7.21),1.08,.89,"e8c9ab")
	c._round_solid(v(-12.57,.44,7.21),1.07,.89,false)
	for i in 7:
		var crown:=v(-12.69+sin(i*5.)*.62,2.76+i*.227,7.24+cos(i*3.)*.509)
		r.beam(v(-12.58,.82,7.21),crown,.082,"725447")
		r.ball(crown,v(1.23,1.139,1.174),"4c743c" if i%2 else "70934f")
		for j in 3:
			var axis:=Basis(U,j*2.39+i).z
			var end:=crown+axis*.649
			r.piece("s",end,v(.439,.819,.611),"718b43" if j%2 else "557038",Basis(U,j*2.39+i)*Basis(X,1.121),"plain")

func theater():
	r.box(v(-16,.054,-6.16),v(13.82,.039,9.28),"3f3141",false,0.,"rug")
	r.box(v(-16,3.19,-10.55),v(12.83,6.46,.45),INK)
	r.box(v(-16,3.363,-10.29),v(10.99,4.94,.11),"e9dcc1",false,0.,"warm")
	# A projected countdown leader above the seats.
	r.piece("c",v(-16,3.38,-10.21),v(3.92,.071,3.92),"7f9eae",Basis(X,Q),"plain")
	r.piece("c",v(-16,3.38,-10.162),v(3.799,.035,3.799),"f9eed5",Basis(X,Q),"warm")
	r.label(v(-16,3.42,-10.127),"3",3.24,INK)
	r.box(v(-16,3.38,-10.134),v(10.96,.027,.012),INK)
	r.box(v(-16,3.38,-10.134),v(.027,4.9,.012),INK)
	r.box(v(-16,.28,-9.56),v(13.58,.36,1.48),"5d4140",true,0.,"oak")
	for side in [-1.,1.]:
		for i in 10:
			r.cyl(v(-16+side*(5.66+i*.129),3.49,-10.+sin(i)*.205),.34,6.98,"873348" if i%2 else "651938")
		for i in 6:
			var p:=v(-16+side*6.697,3.87,-9.2+i*1.27)
			r.box(p,v(.263,7.68,1.13),"653346" if i%2 else "813945",false,0.,"fabric")
			r.box(p+v(-side*.14,-1.32,0),v(.11,1.3,.097),"ffb955",false,0.,"warm")
		r.light(v(-16+side*4.5,3.7,-7.),"e2947e",2.5,7.8)
	for row in 4:
		for bank in [-1.,1.]:
			var p:=v(-17.+bank*3.,.05,-7.72+row*1.29)
			if bank>0:p.x+=1.02
			c._solid(p+U*.54,v(3.83,1.08,.805),false)
			for k in 5:
				var s:=p+X*(k-2)*.778
				r.box(s+U*.26,v(.398,.43,.43),INK)
				r.box(s+U*.47,v(.661,.187,.684),SEATS,false,0.,"fabric")
				r.piece("b",s+v(0,.846,.26),v(.68,.783,.18),"a53743",Basis(X,.121),"fabric")
				r.box(s+v(-.349,.63,0),v(.091,.18,.713),INK)
				r.cyl(s+v(-.349,.722,-.255),.082,.023,"785250")
	r.box(v(-16,6.74,-2.1),v(1.48,.67,1.1),"3d3640")
	r.box(v(-16,6.76,-2.69),v(.38,.26,.15),"a7d9ed",false,0.,"warm")
	r.box(v(-16,6.73,-6.32),v(13.5,.12,7.26),"342b39")
	for j in 4:r.box(v(-16,6.6,-8.78+j*1.98),v(11.68,.19,.138),"7e644e")
	r.light(v(-16,4.36,-9.),"aacaff",2.41,8.19)
	r.label(v(-17,3.32,-1.654),"FOLINO   THEATER",.384,"ffd490",PI)

func fixture(p:Vector3,yaw:float,orientation:float):
	var b:=Basis(U,yaw)*Basis(X,orientation)
	r.piece("c",p,v(.445,.622,.445),INK,b*Basis(X,Q),"steel")
	r.piece("c",p+b.z*.328,v(.401,.048,.401),"ffd488",b*Basis(X,Q),"warm")
	for side in [-1.,1.]:
		r.piece("b",p+b*v(side*.282,0,.47),v(.036,.43,.407),INK,b*Basis(U,.413*side),"steel")
		r.piece("b",p+b*v(0,side*.299,.47),v(.43,.036,.407),INK,b*Basis(X,-.539*side),"steel")

func camera_rig(p:Vector3,yaw:float):
	var b:=Basis(U,yaw)
	for k in 3:
		var axis:=(b*Basis(U,k*TAU/3.)).z
		r.beam(p+axis*.42,p+U*1.36+axis*.084,.043,METAL)
		r.beam(p+axis*.088+U*1.05,p+U*1.36+axis*.084,.073,INK)
		r.beam(p+axis*.291+U*.48,p+U*.43,.027,INK)
	r.cyl(p+U*1.391,.259,.139,INK)
	r.box(p+U*1.613,v(.371,.334,.599),"534f53",false,yaw,"steel")
	r.box(p+U*1.85,v(.213,.151,.219),INK,false,yaw)
	r.box(p+b*v(-.27,1.8,-.021),v(.207,.147,.054),INK,false,yaw)
	r.box(p+b*v(-.27,1.8,-.054),v(.173,.116,.02),"65bbd7",false,yaw,"warm")
	r.piece("c",p+b*v(0,1.621,.456),v(.228,.349,.228),INK,b*Basis(X,Q),"steel")
	r.piece("c",p+b*v(0,1.621,.639),v(.191,.038,.191),SLATE,b*Basis(X,Q),"glass")
	r.piece("c",p+b*v(0,1.621,.53),v(.237,.039,.237),"b74836",b*Basis(X,Q),"plain")
	r.beam(p+U*1.36,p+b*v(.261,1.07,-.612),.038,INK)
	c._round_solid(p+U*.83,.771,1.66,false)

func cart(p:Vector3,col:String):
	for d in [-1.,1.]:
		for f in [-1.,1.]:
			var at:=p+v(.588*d,.109,.336*f)
			r.ball(at,v(.162,.19,.126),INK)
			r.box(at+U*.459,v(.057,.722,.057),METAL)
	r.box(p+U*.551,v(1.207,.686,.719),col,true,0.,"steel")
	r.box(p+U*.745,v(1.228,.058,.73),METAL)
	r.box(p+v(0,.502,.367),v(.266,.147,.038),INK)
	r.box(p+v(0,.51,.387),v(.192,.04,.038),METAL)
	for k in [-1.,1.]:r.box(p+v(k*.41,.731,.386),v(.092,.176,.022),METAL)

func stage(a:float,b:float,fx:bool):
	var x:=(a+b)*.5
	var w:=b-a-.32
	r.box(v(x,.049,-6.26),v(w,.031,9.31),"414149",false,0.,"plaster")
	r.box(v(x,8.64,-6.23),v(w,.141,9.36),"322f3a")
	for z in [-9.23,-6.7,-4.29,-2.22]:
		for h in [6.51,6.91]:r.beam(v(a,h,z),v(b,h,z),.078,METAL)
		for k in 12:
			var end:=v(w/12.,.4,0)
			r.piece("b",v(a+k*w/12.,6.51,z)+end*.5,v(end.length(),.04,.04),METAL,Basis(Z,atan2(.4,end.x)),"steel")
		for d in [-1.,1.]:
			r.beam(v(x+d*w*.39,6.51,z),v(x+d*w*.39,8.63,z),.054,INK)
			fixture(v(x+d*w*.246,6.39,z),PI+d*.395,-.932)
	for k in 3:
		r.light(v(x+(k-1)*4.,4.9,-6.87),"cfeac9" if fx else "fff0da",3.82,8.94)
	for d in [-1.,1.]:
		var case_pos:=v(x+d*w*.401,.066,-3.09)
		cart(case_pos,SLATE)
		slate(case_pos+U*.898,"FX  /  2" if fx else "SET  /  1",d*.292)
		r.box(v(x+d*w*.46,3.24,-7.19),v(.582,6.4,6.5),"353440",true,0.,"fabric")
		for j in 16:
			r.box(v(x+d*(w*.46-.261),3.24,-10.22+.4*j),v(.354,6.44,.328),"302c38" if j%2==0 else "242535",false,.603*d,"fabric")
		camera_rig(v(x+d*3.,.055,-4.24),PI+.52*d)
	# Power leads stay at the edge of the taped working area.
	for side in [-1.,1.]:
		var j:=0
		var last:=v(x+side*3.,.079,-4.24)
		for offset in [v(3.883,.079,-4.916),v(4.07,.079,-4.978),v(4.942,.079,-4.43),v(w*.374,.079,-4.09),v(w*.398,.079,-3.099)]:
			var end:=v(x+side*offset.x,offset.y,offset.z)
			r.beam(last,end,.026,INK)
			if j in [1,3]:
				r.box((last+end)*.5+U*.011,v(.122,.008,.199),"736e63",false,-side*.464)
			last=end
			j+=1
		for i in 3:
			var m:=v(x+side*(2.82+.497*i),.073,-5.917)
			r.box(m,v(.294,.009,.059),"d6a650",false,-.228*side)
	# A two-wall apartment flat on one stage and a chroma cove next door.
	if fx:
		var green:="52c665"
		r.box(v(x,3.34,-10.354),v(10.46,6.59,.29),green,true)
		r.box(v(x,.094,-8.51),v(10.46,.071,3.78),green)
		for i in 6:
			var angle:=(i+.5)*PI/12.
			r.piece("b",v(x,1.135-cos(angle),-9.22-sin(angle)),v(10.46,.035,.277),green,Basis(X,angle),"plain")
		for i in 5:
			for j in 2:
				var at:=v(x+(i-2)*1.88,2.66+j*1.88,-10.198)
				r.box(at,v(.27,.039,.013),"307349")
				r.box(at,v(.042,.27,.015),"307349")
		r.box(v(x+2.,.48,-8.24),v(1.091,.726,1.),"449f53",true)
		r.prop("chair",v(x-1.84,.139,-8.26),.76,"436853","417049")
		# The saucer is a hand-built miniature suspended on monofilament
		# between two lighting trusses for a forced-perspective VFX test.
		var toy:=v(x+.284,3.139,-8.314)
		r.piece("s",toy+U*.167,v(.925,.858,.925),"317b89",Basis.IDENTITY,"glass")
		r.piece("s",toy-U*.164,v(1.05,.537,1.05),"52596b",Basis.IDENTITY,"steel")
		r.piece("s",toy,v(2.166,.402,2.166),"aeb1b2",Basis.IDENTITY,"steel")
		r.cyl(toy-U*.336,.713,.103,INK)
		r.piece("c",toy-U*.401,v(.531,.103,.531),"d28d39",Basis.IDENTITY,"warm")
		for i in 12:
			var p:=toy+Basis(U,i*TAU/12.).z*1.079
			r.piece("s",p,v(.119,.081,.119),"e35547" if i%2 else "fee07b",Basis.IDENTITY,"warm")
		for d in [-1.,1.]:
			r.beam(toy+X*d*.743+U*.093,v(toy.x+d*.79,6.51,-9.23 if d>0 else -6.7),.009,"71757b")
		r.light(toy-U*.449,"f3ae56",.833,3.069)
		for row in [[-1.24,-7.713],[1.736,-7.234]]:
			var dot:=v(x+row[0],.139,row[1])
			r.box(dot,v(.319,.009,.041),"176841",false,.76)
			r.box(dot,v(.319,.009,.041),"176841",false,-.76)
	else:
		r.box(v(x,2.09,-9.66),v(9.46,4.,.16),"55828a",true,0.,"plaster")
		r.box(v(x-4.71,2.09,-8.22),v(.18,4.,3.06),"51838c",true)
		r.box(v(x,.105,-8.11),v(9.46,.063,3.),"aa724f",false,0.,"oak")
		r.prop("sofa",v(x,.12,-8.82),0.,"b35442")
		r.prop("lamp",v(x+1.98,.12,-8.97))
		r.prop("shelf",v(x-3.32,.12,-9.21))
		r.prop("art",v(x,2.325,-9.52))
		# Painted window, half-drawn blinds and an amber cyc behind the
		# practical furniture give the flat a time of day.
		var window:=v(x+3.393,2.074,-9.513)
		r.box(window,v(1.793,2.31,.124),IVORY)
		r.box(window+Z*.064,v(1.598,2.144,.044),"f78b4b",false,0.,"warm")
		r.piece("round",window+v(-.331,-.282,.094),v(.567,.028,.567),"ffe68c",Basis(X,Q),"warm")
		for i in 8:
			var h:=.26+.061*(i%3)
			r.box(window+v(-.697+i*.198,-1.069+h*.5,.13),v(.206,h,.046),"7d484c")
		r.box(window+Z*.166,v(.074,2.156,.091),"decdae")
		r.box(window+Z*.168,v(1.617,.077,.093),"ebd1af")
		for i in 6:
			r.piece("b",window+v(0,.909-i*.142,.243),v(1.77,.071,.17),"e5c9ae",Basis(X,.411),"oak")
		r.box(window+v(0,-1.179,.144),v(1.97,.102,.365),IVORY)
		r.light(window+Z*.46,"ffac66",1.94,4.19)
		for h in [.228,3.871]:
			r.box(v(x,h,-9.539),v(9.382,.178,.096),"e8d3b5")
			r.box(v(x-4.6,h,-8.183),v(.067,.178,2.922),"e8d3b5")
		r.box(v(x+4.659,2.091,-9.549),v(.107,3.978,.097),"eedec9")
		r.box(v(x-4.618,2.091,-9.498),v(.106,3.978,.106),"eedec9")
		r.box(v(x-.04,.427,-7.379),v(1.728,.092,.692),"744637",true,0.,"oak")
		for d in [-1.,1.]:
			r.box(v(x-.04+d*.653,.268,-7.379),v(.087,.317,.593),"5c3933")
		r.prop("mug",v(x+.552,.472,-7.368),0.,FILM)
		r.prop("book",v(x-.377,.474,-7.307),.256,SLATE)
		r.prop("plant",v(x+3.98,.142,-8.87))
		# A boom with a windscreen dips just above the playing area.
		r.beam(v(x-4.314,4.183,-7.158),v(x-.817,3.53,-7.635),.042,INK)
		r.beam(v(x-.826,3.513,-7.636),v(x-.653,3.197,-7.687),.137,"3f4047")
		r.prop("rug",v(x,.149,-7.35),0.,FILM)
		for j in 8:
			r.box(v(x-4.57+j*1.29,2.09,-9.77),v(.09,3.99,.104),"935f42")
	r.label(v(x,4.626,-1.652),"STAGE  02   /   VFX" if fx else "STAGE  01   /   SET B",.47,IVORY,PI)
	r.box(v(x+2.,.153,-7.04),v(.476,.012,.081),"e7ae43")
	r.box(v(x+2.,.153,-7.04),v(.081,.012,.476),"e7ae43")

func slate(p:Vector3,title:String,yaw:float):
	var b:=Basis(U,yaw)
	r.piece("b",p+U*.178,v(.511,.356,.044),INK,b,"plain")
	r.label(p+b*v(0,.126,.024),title,.085,IVORY,yaw)
	var arm:=b*Basis(Z,.258)
	for j in 6:
		r.piece("b",p+b*v((j-2.5)*.086,.316,0),v(.085,.063,.051),IVORY if j%2 else INK,b,"plain")
		r.piece("b",p+b*v(-.261,.377,0)+arm.x*(j+.5)*.086,v(.085,.069,.051),INK if j%2 else IVORY,arm,"plain")

func monitor(p:Vector3,k:int):
	r.box(p+U*.024,v(.391,.05,.244),INK)
	r.box(p+U*.303,v(.068,.56,.081),INK)
	r.box(p+U*.555,v(1.13,.665,.063),"20202a")
	r.box(p+v(0,.555,-.036),v(1.08,.61,.013),"272845")
	# The desks cover three points in the same student film pipeline.
	# From left to right in the room: grading scopes, assembly, titles.
	match k:
		0:
			r.box(p+v(0,.56,-.05),v(1.012,.443,.015),"d36f49",false,0.,"warm")
			r.piece("c",p+v(.302,.605,-.063),v(.258,.012,.258),"ffd676",Basis(X,Q),"warm")
			for i in 9:
				var h:=.063+.119*absf(cos(i*.515))
				r.box(p+v(-.439+.11*i,.34+h*.5,-.073),v(.111,h,.011),INK)
			r.label(p+v(-.165,.652,-.081),"LOT  41",.137,IVORY,PI)
			r.box(p+v(0,.296,-.056),v(.91,.012,.018),"ae7699")
		1:
			r.box(p+v(.201,.691,-.05),v(.561,.252,.012),"5a9cb8",false,0.,"warm")
			for i in 4:
				r.box(p+v(-.153+.071*cos(i),.336+i*.054,-.052),v(.438+.028*i,.033,.013),"71beb2" if i%2 else "e47560",false,0.,"warm")
				r.box(p+v(.272,.336+i*.054,-.052),v(.207,.033,.013),"8da4f3",false,0.,"warm")
			for j in 3:
				r.box(p+v(-.246,.735-j*.065,-.052),v(.308-j*.051,.027,.013),"857e9e")
			r.box(p+v(.08,.414,-.061),v(.011,.247,.009),"fff0aa",false,0.,"warm")
			r.piece("c",p+v(.197,.695,-.061),v(.179,.016,.179),INK,Basis(X,Q),"plain")
			r.label(p+v(.197,.695,-.071),"3",.131,IVORY,PI)
		2:
			for j in 3:
				var at:=p+v(.31-j*.31,.658,-.058)
				for i in 6:
					var d:=Basis(Z,i*TAU/6.).y
					r.piece("b",at+d*.077,v(.074,.088,.011),["d94753","de9d4b","95c541","36b991","5c88e1","7c357c"][i],Basis(Z,i*TAU/6.),"warm")
			for i in 15:
				var height:=.032+.156*absf(sin(i*.627))
				r.box(p+v((i-7)*.06,.315+height*.5,-.063),v(.034,height,.012),["d87048","8eb458","64b5d9"][floori(i/5.)],false,0.,"warm")
	r.box(p+v(.394,.264,-.043),v(.12,.027,.021),"deddd0")
	r.box(p+v(.519,.024,-.092),v(.172,.035,.166),["ffc395","f9b550","8ba78b"][k],false,.09*k)
	r.box(p+v(0,.039,-.335),v(.491,.047,.199),"312a37")
	r.ball(p+v(-.389,.046,-.361),v(.087,.05,.133),INK)

func grip_rack():
	# A rack of primes and matte boxes above the rolling cases. All
	# faces point back toward the checkout door.
	r.box(v(19.51,1.997,5.721),v(6.37,1.733,.117),"625b59",false,0.,"steel")
	r.box(v(19.51,2.579,5.62),v(6.104,.426,.104),FILM)
	r.label(v(19.51,2.583,5.541),"LENS   &   GRIP      /      CHECKOUT",.229,IVORY,PI)
	for d in [-1.,1.]:
		r.box(v(19.51+d*3.086,2.01,5.621),v(.049,1.639,.128),METAL)
	for j in 2:
		var h:=1.214+j*.548
		r.box(v(19.51,h,5.374),v(6.086,.071,.594),"999897",false,0.,"steel")
		for i in 6:
			var p:=v(21.754-i*.909,h+.051,5.362)
			var dia:=.261+i*.019-j*.024
			r.box(p+U*.043,v(.653,.078,.388),"3f3c46")
			if j:
				var hub:=p+U*(dia*.5+.082)
				for part in [[.07,.378,1.,INK],[-.14,.096,1.06,"474550"],[-.199,.023,1.04,"de9041"],[-.226,.045,1.,INK],[-.249,.018,.766,"49859a"]]:
					r.piece("c",hub+Z*part[0],v(dia*part[2],part[1],dia*part[2]),part[3],Basis(X,Q),"glass" if part[0]<-.244 else "plain")
				r.label(v(p.x,h-.017,5.055),["18","24","35","50","85","105"][i]+" mm",.094,IVORY,PI)
			else:
				var tint:String=["7e403b","3a464e","3d525d","6c4048","353340","806141"][i]
				r.box(p+U*.219,v(.613,.254,.406),tint,false,0.,"fabric")
				r.box(p+U*.302,v(.636,.041,.423),INK)
				r.box(p+v(0,.246,-.219),v(.207,.061,.022),IVORY)
	slate(v(21.538,.958,5.313),"GRIP",-2.81)

func education():
	# Open commons at the stair, then glass classroom and camera checkout.
	r.prop("sofa",v(-6.,.02,5.33),PI,"446675")
	r.prop("sofa",v(-2.2,.02,5.33),PI,FILM)
	r.prop("rug",v(-3.96,.032,3.96),0.,"c5a379")
	r.prop("table",v(-4.06,.02,3.24),0.,"c59167")
	r.prop("book",v(-4.53,.8,3.16),.4,SLATE)
	r.prop("mug",v(-3.57,.8,3.23))
	r.prop("plant",v(-.32,.038,5.26))
	for x in [1.,15.53]:r.box(v(x,1.91,3.75),v(.136,3.82,4.51),GALLERY,true)
	doorway(1.,15.53,8.,1.54,0.,3.82,GALLERY,2.,true)
	doorway(15.53,23.,19.5,1.54,0.,3.82,GALLERY,2.)
	for i in range(2):
		for j in range(2):
			var x:=3.12+i*8.23+j*1.944
			r.prop("table",v(x,.04,4.77),0.,"a46945")
			r.prop("chair",v(x,.04,3.962),0.,SLATE)
			r.prop("book",v(x,.82,4.67),.22,FILM if i==j else SLATE)
		fluorescent(v(4.+i*8.,3.67,3.77))
	r.box(v(8,1.9,5.79),v(4.53,2.32,.068),INK)
	r.box(v(8,1.9,5.73),v(4.34,2.159,.065),"e9e2d3")
	lighting_class()
	for x in [16.73,18.12,20.93,22.09]:cart(v(x,.054,5.23),FILM if x>20. else SLATE)
	camera_rig(v(17.42,.044,3.18),PI)
	camera_rig(v(21.58,.044,3.47),2.73)
	grip_rack()
	fluorescent(v(19.36,3.67,4.2))
	fluorescent(v(-4.23,3.67,4.2))
	# Two editing rooms at the second level and faculty beyond the stairs.
	for cut in [[-8.45,-2.42,-5.42],[-2.42,4.55,1.12],[14.56,23.,18.65]]:
		doorway(cut[0],cut[1],cut[2],1.51,4.,3.806,"b7a199",1.92,true)
		fluorescent(v(cut[2],7.68,3.85),"ffeac3",1.31)
	for x in [-8.45,-2.42,4.55,14.56]:
		r.box(v(x,5.904,3.74),v(.163,3.808,4.48),"c2afa3",true)
	foley()
	for k in 3:
		var x:=-7.36+k*1.91
		r.prop("desk",v(x,4.,5.26),PI,"694343")
		r.prop("chair",v(x,4.,4.312),0.,INK,SLATE)
		monitor(v(x,4.78,5.34),k)
		if k%2:r.prop("mug",v(x+.61,4.78,5.241))
	for x in [16.39,20.9]:
		r.prop("desk",v(x,4.,4.56),PI,"6a4e45" if x>18 else "8d6548")
		r.prop("chair",v(x,4.,5.399),PI if x>18 else PI-.162,"71554e" if x>18 else "273944")
		r.prop("chair",v(x,4.,3.524),0.,"596879")
		r.prop("book",v(x,4.78,4.49),-.13,"c64339")
		r.prop("mug",v(x+.51,4.78,4.56))
	r.prop("shelf",v(18.55,4.,5.57),PI)
	r.prop("art",v(21.374,6.03,5.771),PI,FILM)
	r.prop("plant",v(22.24,4.,2.41))
	# The upper suite has a small screening classroom and writers' table.
	r.box(v(-2.061,9.97,3.76),v(.24,3.94,4.5),GALLERY,true)
	doorway(-11.,-2.061,-6.56,1.51,8.,3.94,GALLERY,2.21)
	for d in [-1.,1.]:
		r.prop("sofa",v(-6.56+2.21*d,8.,3.23),0.,SLATE)
	r.box(v(-6.56,9.84,5.768),v(5.217,2.646,.12),INK)
	projection()
	r.prop("table",v(1.311,8.,4.39),0.,"814424")
	for d in [-1.,1.]:
		r.prop("chair",v(1.39+d*1.33,8.,4.39),-d*Q,FILM)
	r.prop("mug",v(.91,8.78,4.39))
	r.prop("book",v(.761,8.78,4.655),.214)
	r.prop("sofa",v(14.,8.,5.27),PI,SEATS)
	r.prop("plant",v(15.64,8.,4.91))
	for x in [-6.,1.,13.]:
		fluorescent(v(x,11.5,4.),"ffdbae",2.1,1.99)
		for d in [-.85,.85]:r.beam(v(x+d,11.53,4.),v(x+d,12.735,4.),.027,INK)

func occupancy():
	# Folded screening programs, a sign-in table and a pair of ropes line
	# the festival queue. Preserve both lines of travel to the stair.
	var post1:=v(-19.394,.049,2.607)
	var post2:=v(-19.394,.049,4.638)
	for p in [post1,post2]:
		r.cyl(p+U*.026,.375,.056,"93723d")
		r.cyl(p+U*.444,.071,.891,"c89a51")
		r.ball(p+U*.917,v(.163,.159,.163),"d69746")
		c._round_solid(p+U*.452,.226,.955,false)
	var prev:=post1+U*.866
	for j in range(1,7):
		var next:=post1.lerp(post2,j/6.)+U*(.866-.26*sin(j*PI/6.))
		r.beam(prev,next,.071,"923046")
		prev=next
	for k in 3:
		var step:=v(-21.714,.584,2.597+.366*k)
		r.box(step,v(.226,.024,.296),IVORY,false,.174*k)
		r.box(step+U*.015,v(.174,.009,.217),[SLATE,FILM,"d2963a"][k],false,.174*k)
	var award:=v(-12.647,.047,3.953)
	r.box(award+U*.435,v(.977,.865,1.483),"945c41",true,0.,"oak")
	r.box(award+U*.908,v(1.082,.089,1.558),INK)
	r.box(award+U*1.844,v(1.082,.096,1.558),"a87842")
	for d in [-1.,1.]:
		for e in [-1.,1.]:
			r.box(award+v(.471*d,1.381,.706*e),v(.041,.948,.041),"bc996b")
		var prize:Vector3=award+Z*.357*d
		r.box(prize+U*1.014,v(.378,.139,.377),"ab8058")
		r.cyl(prize+U*1.216,.061,.327,"d7b155")
		r.piece("c",prize+U*1.438,v(.349,.071,.349),"eac269",Basis(X,Q),"steel")
		for i in 4:
			r.piece("c",prize+v(cos(i*Q)*.097,1.438+sin(i*Q)*.097,.042),v(.101,.018,.101),"604534",Basis(X,Q),"plain")
	r.label(award+v(0,.662,.749),"STUDENT   FILMS",.104,IVORY)
	# A project timeline at the daylit writers' table.
	var board:=v(-1.913,9.72,3.936)
	r.box(board,v(.072,1.413,2.884),"86694e")
	r.box(board+X*.041,v(.025,1.313,2.782),"c5a17b")
	for j in 3:
		var head:=board+v(.066,.479,(j-1)*-.878)
		r.box(head,v(.027,.217,.81),[SLATE,FILM,INK][j])
		r.label(head+X*.016,["ACT  I","ACT  II","ACT  III"][j],.127,IVORY,Q)
		for i in 4:
			var card:=head+v(.002,-.356-.463*floori(i/2.),.196-.4*(i%2))
			var tilt:=Basis(X,.103*cos(j*3+i))
			r.piece("b",card,v(.021,.349,.321),["f3d677","f5e8d2","c1ded7","d59a93"][(j+i)%4],tilt,"plain")
			for k in 3:
				r.piece("b",card+tilt*v(.013,.059-k*.053,0),v(.011,.013,.156+.058*sin(j+i+k)),INK,tilt,"plain")
	# Two faculty desks, one occupied with a grading list and the other
	# with a salvaged 16 mm reel and school citations.
	for j in 2:
		var p:=v(19.893-j*2.635,6.401,5.753)
		r.box(p,v(.732,.982,.093),"764731")
		r.box(p-Z*.053,v(.639,.888,.019),IVORY)
		r.box(p+v(0,.277,-.073),v(.429,.038,.021),FILM)
		for k in 4:
			r.box(p+v(0,.119-k*.074,-.07),v(.412+.043*sin(k),.018,.013),"94694e")
		r.piece("c",p+v(.129,-.255,-.078),v(.164,.013,.164),"bf923f",Basis(X,Q),"steel")
	# A second draft with corrections and a reference photo propped up
	# against the lamp. The other desk belongs to the camera instructor.
	marked_script(v(20.462,4.781,4.531),-.166)
	marked_script(v(2.044,8.781,4.503),.039)
	photo(v(21.321,4.781,4.819),PI-.298)
	photo(v(.517,8.781,4.57),PI+.325)
	var lamp:=v(16.918,4.791,4.743)
	r.cyl(lamp,.252,.041,"313948")
	r.beam(lamp,lamp+v(0,.507,-.125),.041,"785643")
	r.beam(lamp+v(0,.507,-.125),lamp+v(-.247,.615,-.178),.036,"92674c")
	r.cyl(lamp+v(-.247,.578,-.178),.298,.179,"466672")
	r.piece("c",lamp+v(-.247,.469,-.178),v(.273,.041,.273),"ffd58f",Basis.IDENTITY,"warm")
	r.light(lamp+v(-.247,.421,-.178),"ffd58f",.733,1.521)
	var rug:=v(1.203,8.018,4.148)
	r.box(rug,v(3.934,.017,2.424),"68536c",false,0.,"rug")
	for d in [-1.,1.]:
		r.box(rug+v(0,.011,.987*d),v(3.67,.005,.083),"e7ab7a")
		r.box(rug+v(d*1.738,.011,0),v(.076,.005,2.23),"e7ab7a")
	# A short film club highlights wall and the lobby stage timbers.
	var club:=v(.877,1.994,3.654)
	r.box(club,v(.082,1.868,3.05),FILM)
	r.label(club-X*.06+U*.651,"STUDENT     SHOWCASE",.213,IVORY,-Q)
	for i in 5:
		var frame_pos:=club+v(-.058,-.146,(i-2)*.575)
		r.box(frame_pos,v(.044,.999,.499),INK)
		r.box(frame_pos-X*.033,v(.041,.904,.38),["c88751","638980","443458","915358","467894"][i])
		for dy in [-.381,.381]:
			r.box(frame_pos+v(-.068,dy,0),v(.027,.048,.327),INK)
		r.piece("round",frame_pos+v(-.076,.18*cos(i),0),v(.238,.013,.238),IVORY,Basis(Z,Q),"plain")
	for side in [-1.,1.]:
		var x:float=-17.+side*2.173
		for i in 8:
			r.box(v(x+(i-3.5)*.139,1.619,-1.32),v(.085,3.124,.214),"9f7055" if i%2 else "b7805e",false,0.,"oak")
		r.box(v(x,1.791,-1.129),v(.428,.843,.241),"c69b60")
		r.box(v(x,1.821,-.979),v(.303,.645,.119),"ffd991",false,0.,"warm")
		for i in 4:
			r.box(v(-17.+side*3.702,6.212+.235*i,.391),v(.459,.071,.117),"a98f82")
	r.box(v(-17.,3.072,-1.239),v(3.047,.418,.243),"532637")
	r.label(v(-17.,3.06,-1.091),"F O L I N O    T H E A T E R",.183,"f7d49b")
	var reel:=v(16.01,4.824,4.624)
	r.cyl(reel,.391,.095,"6c7072")
	r.cyl(reel+U*.058,.377,.023,"b8b6aa")
	for i in 5:
		r.cyl(reel+Basis(U,i*TAU/5.).z*.114+U*.071,.087,.009,"47424a")
	# The project pitched in the lounge and seen on the grading screen.
	var pitch:=v(-3.994,2.303,5.742)
	r.box(pitch,v(3.247,1.17,.118),INK)
	r.box(pitch-Z*.061,v(3.063,1.033,.023),"466574")
	r.piece("round",pitch+v(.993,.031,-.095),v(.602,.028,.602),"ffba61",Basis(X,Q),"plain")
	r.label(pitch+v(-.361,.101,-.097),"LOT   41",.449,IVORY,PI)
	r.label(pitch+v(-.361,-.243,-.097),"ONE   CAR   /   FIVE   PERMITS",.115,IVORY,PI)
	for i in 4:
		var mat:=v(-2.969+i*.663,1.216,5.775)
		r.box(mat,v(.457,.227,.057),["6c3935","5c3a32","6c3935","5c3a32"][i])
		r.box(mat-Z*.038,v(.337,.088,.016),"d4b771")
	# A drive and coiled leads beside edit station three.
	r.box(v(-3.079,4.849,5.379),v(.246,.139,.308),"755b61")
	r.box(v(-3.078,4.878,5.218),v(.148,.022,.021),"65b4c8",false,0.,"warm")
	for j in 6:
		var start:=v(-3.282,4.799,5.53)
		var a:=j*.94
		r.beam(start+v(.169*cos(a),0,.112*sin(a)),start+v(.169*cos(a+.94),0,.112*sin(a+.94)),.022,INK)

func marked_script(p:Vector3,yaw:float):
	var b:=Basis(U,yaw)
	for i in 3:
		r.piece("b",p+U*(.008+i*.015),v(.317,.015,.417),IVORY,b*Basis(U,.066*(2-i)),"plain")
	for i in 9:
		var y:=.047+i*.0002
		var col:String="59505a" if i>0 else INK
		r.box(p+b*v(.015,y,-.158+i*.033),v(.107+.113*absf(cos(i*4.3)),.003,.009),col,false,yaw)
	for i in [1,4,7]:
		r.box(p+b*v(.032,.052,-.164+i*.033),v(.181,.003,.009),"b62835",false,yaw-.073)
	r.box(p+b*v(-.161,.038,.076),v(.049,.008,.061),"efb445",false,yaw)
	r.box(p+b*v(-.091,.056,-.049),v(.018,.016,.203),"ae2734",false,yaw+.303)
	r.box(p+b*v(-.121,.057,-.149),v(.018,.018,.036),METAL,false,yaw+.303)

func photo(p:Vector3,yaw:float):
	var b:=Basis(U,yaw)
	r.box(p+U*.016,v(.166,.032,.129),INK,false,yaw)
	r.box(p+U*.143,v(.219,.243,.029),"79513a",false,yaw)
	r.box(p+b*v(0,.139,.016),v(.191,.214,.011),IVORY,false,yaw)
	r.box(p+b*v(0,.151,.023),v(.162,.165,.013),"5a819a",false,yaw)
	r.piece("c",p+b*v(-.027,.177,.031),v(.061,.007,.061),"f9b656",b*Basis(X,Q),"plain")
	r.box(p+b*v(0,.093,.032),v(.16,.054,.01),"69435d",false,yaw)

func walkthrough():
	var path:=[]
	var door:=Basis(U,-PI/12.).z
	path.append_array([ORIGIN+door*9.,ORIGIN+door*5.839])
	review(path,"lobby",v(-18,0,9.),v(-16.58,3.081,.57))
	path.append_array([v(-17.85,0,4),v(-17.55,0,1.33),v(-17,0,-1.5)])
	review(path,"Folino",v(-17,0,-3.6),v(-16,2.87,-10.3))
	path.append_array([v(-17,0,.57),v(-17.6,0,.71),v(-17.6,0,4.),v(-16.69,0,4.),v(-11.,4.,4.),v(-9.86,4.,4.)])
	review(path,"gallery",v(-9.73,4.,1.22),v(-18.,2.44,6.42))
	for item in [[-5.42,"edit A"],[1.12,"Foley"],[18.65,"faculty"]]:
		path.append(v(item[0],4.,.27))
		review(path,item[1],v(item[0],4.,2.57),v(item[0]+.23,5.415,5.57))
		if item[1]=="edit A":
			review(path,"assembly",v(-5.767,4.,3.393),v(-5.404,5.242,5.364))
		if item[1]=="faculty":
			review(path,"grading",v(19.863,4.,3.408),v(20.753,4.873,4.533))
			path.append(v(18.697,4.,2.61))
		path.append(v(item[0],4.,.27))
	path.append_array([v(5.376,4.,.27),v(5.376,4.,4.),v(5.94,4.,4.),v(11.68,8.,4.)])
	review(path,"upstairs",v(13.,8.,3.88),v(1.,9.21,3.))
	review(path,"student lounge",v(13.047,8.,2.782),v(14.187,8.923,4.953))
	path.append(v(13.,8.,.36))
	review(path,"submissions",v(8.512,8.,1.543),v(8.489,9.734,-1.288))
	path.append(v(1.35,8.,.36))
	review(path,"writers",v(1.35,8.,2.36),v(.95,8.91,4.41))
	review(path,"screenplay",v(1.883,8.,3.439),v(1.561,8.869,4.436))
	review(path,"storyboard",v(.658,8.,2.435),v(-1.931,9.71,3.966))
	path.append_array([v(1.35,8.,.36),v(-6.56,8.,.36)])
	review(path,"dailies",v(-6.56,8.,2.71),v(-6.56,9.54,5.64))
	path.append_array([v(-6.56,8.,.23),v(12.86,8.,.23),v(12.86,8.,4.),v(11.6,8.,4.),v(6.,4.,4.),v(5.37,4.,4.),v(5.37,4.,.33),v(-9.92,4.,.33),v(-9.92,4.,4.),v(-11.,4.,4.),v(-16.66,0,4.),v(-17.59,0,4.),v(-17.59,0,1.35),v(-11.,0,.32),v(-8.19,0,.34)])
	review(path,"study",v(-8.14,0,2.91),v(-4.,1.,4.33))
	for data in [[-3.,"set",-.08,-2.72],[8.,"class",8.,2.172],[14.,"chroma",14.5,-2.87],[19.5,"grip",17.6,2.83]]:
		path.append(v(data[0],0,.24))
		var look_z:=-8.4 if data[3]<0 else 5.234
		review(path,data[1],v(data[0],0,data[3]),v(data[2],1.58,look_z))
		if data[1]=="set":
			review(path,"flat",v(-1.639,0,-5.817),v(-.67,1.477,-9.259))
		if data[1]=="chroma":
			review(path,"miniature",v(14.667,0,-5.62),v(14.852,2.715,-8.279))
		if data[1]=="grip":
			review(path,"lenses",v(19.587,0,3.467),v(19.426,1.819,5.384))
		path.append(v(data[0],0,.24))
	path.append(v(26.46,0,.24))
	r.route(path)
	var side:=Basis(U,-5.*PI/12.).z
	r.route([ORIGIN+side*9.,ORIGIN+side*5.80,ORIGIN+side*3.46,ORIGIN+door*2.88,ORIGIN+door*9.])

	# Walk between the two closely parked cars, across the free bay and
	# around the rest of the row. Both ends of this loop are outdoors.
	r.route([v(26.01,0,8.91),v(27.035,0,5.01),v(27.035,0,-12.476),
		v(33.898,0,-12.476),v(33.898,0,-8.4),v(27.07,0,-8.4),
		v(27.07,0,-5.2),v(33.898,0,-5.2),v(33.898,0,1.2),
		v(27.07,0,1.2),v(27.07,0,8.544),v(33.898,0,8.544)])

	# Walk around three exterior faces, keeping to the rear sidewalk
	# behind the equipment stops and beside the Palm bicycle racks.
	var perimeter:=[v(25.817,0,5.474)]
	review(perimeter,"service door",v(26.218,0,1.541),v(23.22,2.1,.229))
	review(perimeter,"switchgear",v(25.661,0,-6.93),v(23.281,1.463,-7.842))
	perimeter.append_array([v(25.644,0,-13.779),v(20.668,0,-13.91)])
	review(perimeter,"rear walk",v(17.328,0,-13.861),v(9.624,1.627,-11.35))
	review(perimeter,"condensers",v(-16.342,0,-13.978),v(-14.316,1.417,-11.218))
	perimeter.append_array([v(-25.482,0,-13.96),v(-25.482,0,-7.041)])
	review(perimeter,"Palm racks",v(-25.112,0,-1.211),v(-26.791,.629,-3.664))
	perimeter.append(v(-25.167,0,7.25))
	r.route(perimeter)

func review(path:Array,title:String,at:Vector3,look:Vector3):
	r.room(title,at,look)
	path.append(at)

func premiere():
	# Freestanding display and sign-in table. Frame and title card echo
	# the rough cut in the screening classroom on the third floor.
	var p:=v(-19.81,.057,1.142)
	r.box(p+U*.053,v(1.128,.093,.694),INK,true)
	r.box(p+U*1.332,v(1.18,2.462,.08),FILM,true)
	r.box(p+v(0,1.366,.05),v(1.083,2.263,.032),IVORY)
	r.box(p+v(0,1.569,.087),v(.949,.893,.047),"315678")
	r.piece("round",p+v(0,1.604,.119),v(.641,.039,.641),"ffa652",Basis(X,Q),"plain")
	for i in 6:
		var h:=.175+absf(cos(i*.77))*.233
		r.box(p+v(-.39+i*.156,1.108+h*.5,.147),v(.154,h,.018),INK)
	r.label(p+v(0,2.231,.081),"SENIOR FILMS",.149,INK)
	r.label(p+v(0,.886,.08),"LOT 41",.257,"af4537")
	r.label(p+v(0,.527,.08),"FRIDAY   /   7 PM",.122,INK)
	var table:=v(-14.27,.037,-.847)
	r.prop("table",table,0.,"67463f")
	r.box(table+U*.418,v(1.931,.764,.925),FILM,true,0.,"fabric")
	r.label(table+v(0,.528,.479),"GUEST LIST",.213,"ffdb91")
	for j in 4:
		r.box(table+v(-.546,.819+j*.023,.103),v(.493,.023,.326),IVORY,false,j*.034)
	r.prop("mug",table+v(.593,.801,-.177))
	for i in 5:
		r.box(table+v(-.333+i*.175,.835,-.24),v(.147,.057,.081),"e4c477")
	r.label(table+v(0,2.297,-.474),"SCREENINGS    →",.227,FILM)
	# Warm lights soften the marble at floor level.
	r.light(v(-19.1,2.8,2.08),"ffbe7a",1.42,4.26)

func lighting_class():
	r.label(v(7.936,2.643,5.667),"LIGHTING   101    /    THREE POINT SETUP",.197,"214369",PI)
	r.box(v(8,2.474,5.673),v(3.71,.033,.021),SLATE)
	var subject:=v(8.18,1.692,5.677)
	r.piece("round",subject,v(.223,.032,.223),"344459",Basis(X,Q),"plain")
	r.box(subject-U*.384,v(.426,.143,.04),INK)
	r.label(subject-U*.535-Z*.035,"CAM  A",.132,INK,PI)
	for q in [[-1.12,.451,"RIM","843f43"],[-1.044,-.363,"FILL","276676"],[1.023,-.373,"KEY","353589"]]:
		var p:=subject+v(q[0],q[1],-.01)
		r.label(p+v(q[0]*.382,0,-.026),q[2],.14,q[3],PI)
		r.box(p,v(.119,.141,.021),q[3])
		for d in [-1.,1.]:
			r.beam(p,subject+v(q[0]*.162,d*.111,0),.022,q[3])
	for i in 3:
		r.box(v(6.48+i*.186,.789,5.621),v(.149,.044,.045),["393e5a","ab4429","2a6548"][i])
	r.box(v(8,.755,5.637),v(4.611,.051,.197),METAL)
	# Live demonstration off the central aisle.
	camera_rig(v(6.463,.053,4.196),.49)
	var tripod:=v(9.812,.044,3.985)
	for i in 3:
		r.beam(tripod+U*.433,tripod+Basis(U,i*TAU/3.).z*.366,.047,INK)
	r.cyl(tripod+U*.996,.064,2.04,METAL)
	fixture(tripod+U*2.15,-1.86,.36)
	c._round_solid(tripod+U*1.066,.516,2.16,false)

func foley():
	# Treated walls, twin nearfields, a mixer and a boom with a pop screen
	# distinguish the sound room from the neighboring picture edit.
	r.box(v(1.081,6.19,5.731),v(6.66,2.427,.122),"343041",true,0.,"fabric")
	for j in 4:
		var p:=v(-1.452+j*1.652,6.15,5.605)
		r.box(p,v(1.511,2.088,.167),"453951",false,0.,"fabric")
		for i in 9:
			r.piece("b",p+v((i-4)*.151,0,-.108),v(.115,1.94,.115),"594865",Basis(U,PI/4.),"fabric")
	r.box(v(.963,6.927,5.412),v(3.543,.336,.036),INK)
	r.label(v(.963,6.91,5.368),"F O L E Y    /    S T A G E     B",.21,"ffe1aa",PI)
	var center:=v(.211,4.,4.985)
	for d in [-1.,1.]:
		var desk:Vector3=center+X*.925*d
		r.prop("table",desk,PI,"4f3e37")
		var cab:=desk+v(.505*d,1.253,.079)
		r.box(cab,v(.524,.956,.509),DARK_WOOD)
		for i in [-1.,1.]:
			r.piece("round",cab+v(0,.201*i,-.266),v(.368,.077,.368),INK,Basis(X,Q),"steel")
			r.piece("round",cab+v(0,.201*i,-.321),v(.213,.053,.213),SUNFLOWER if i<0 else METAL,Basis(X,Q),"plain")
	r.box(center+v(0,.871,-.144),v(1.926,.189,.586),"323141")
	for j in 15:
		var channel:=center+v((j-7)*.112,.977,-.183)
		r.box(channel,v(.036,.024,.326),"615e65")
		r.box(channel+Z*sin(j*1.382)*.122+U*.031,v(.071,.052,.031),IVORY)
		r.cyl(channel+Z*.263,.059,.085,FILM if j%3==0 else "68b4a4")
	# One wide sound editor with waveform and a yellow play head.
	var display:=center+v(0,1.51,.221)
	r.box(display,v(1.91,.823,.091),INK)
	r.box(display-U*.47,v(.113,.310,.085),INK)
	r.box(display-Z*.057,v(1.841,.715,.031),"183841")
	for j in 31:
		r.box(display+v((j-15)*.056,0,-.086),v(.033,.071+absf(sin(j*.761)*sin(j*1.762))*.532,.018),"69cdb1",false,0.,"warm")
	r.box(display+v(.251,0,-.103),v(.021,.693,.024),SUNFLOWER)
	r.prop("chair",v(.39,4.,4.07),0.,INK)
	var mic:=v(2.823,4.,4.225)
	for j in 3:
		r.beam(mic+U*.329,mic+Basis(U,j*TAU/3.).z*.373,.036,INK)
	r.cyl(mic+U*.842,.045,1.72,INK)
	r.beam(mic+v(-.477,1.416,0),mic+v(.584,2.067,0),.053,INK)
	r.cyl(mic+v(.573,1.943,0),.136,.39,METAL)
	r.piece("c",mic+v(.565,1.823,-.174),v(.262,.025,.262),INK,Basis(X,Q),"fabric")
	c._round_solid(mic+U*.914,.754,1.833,false)
	r.box(v(3.252,4.027,3.738),v(1.92,.037,2.087),"91363b",false,0.,"rug")

const DARK_WOOD:="493844"
const SUNFLOWER:="ffc750"

func projection():
	# Original rough-cut artwork. The parallax gap from frame to picture
	# keeps each layer distinct at gameplay distance.
	var p:=v(-6.56,9.84,5.663)
	r.box(p,v(4.942,2.431,.101),"2b2652")
	for i in 6:
		r.box(p+v(0,-1.093+i*.254,-.063),v(4.92,.257,.024),["eb713f","ef8451","eb6049","cc535a","843d63","503561"][i])
	r.piece("round",p+v(1.184,.115,-.106),v(1.581,.045,1.581),"ffb03a",Basis(X,Q),"warm")
	for j in 21:
		var h:=.381+absf(sin(j*.875)*.432)
		var at:=p+v((j-10)*.233,-1.19+h*.5,-.159)
		r.box(at,v(.235,h,.027),"19192d")
		if j%3==1:r.box(at+v(0,h*.219,-.021),v(.092,.072,.018),SUNFLOWER,false,0.,"warm")
	r.label(p+v(-.823,.326,-.151),"LOT  41",.718,IVORY,PI)
	r.label(p+v(-.855,-.139,-.151),"A  FILM  ABOUT  FINDING  PARKING",.131,IVORY,PI)
	r.label(p+v(0,-1.031,-.188),"ROUGH    CUT     /     032",.135,IVORY,PI)
	r.light(p-Z*.417,"ff8561",1.26,4.572)

func festival():
	# A submission board by the upper landing. A few tear-offs are already
	# gone and two entries reference projects elsewhere in the neighborhood.
	var board:=v(8.507,9.848,-1.265)
	r.box(board,v(3.647,1.992,.145),"593d34",true,0.,"oak")
	r.box(board+Z*.09,v(3.51,1.866,.052),"af855d",false,0.,"fabric")
	r.box(board+v(0,.693,.136),v(3.428,.406,.041),FILM)
	r.label(board+v(0,.706,.173),"FESTIVAL   /   OPEN CALL",.239,IVORY)
	var flyers:=[
		[-1.184,-.169,-.083,"LOT 41","SENIOR  FILM","f5c87b"],
		[-.407,-.196,.046,"CREW","CALL   7 AM","c0b8eb"],
		[.418,-.224,-.093,"CITRUS","STILLS","f1dcbd"],
		[1.206,-.109,.116,"SHORTS","DUE   FRIDAY","a5d8c6"]]
	for i in flyers.size():
		var f:Array=flyers[i]
		var p:=board+v(f[0],f[1],.185)
		var rot:=Basis(Z,f[2])
		r.piece("b",p,v(.693,1.043,.021),f[5],rot,"plain")
		r.label(p+v(0,.265,.029),f[3],.151,INK)
		r.label(p+v(0,-.243,.029),f[4],.099,INK)
		r.ball(p+v(0,.462,.032),v(.066,.066,.051),FILM)
		r.piece("b",p+Z*.026,v(.516,.255,.021),[INK,SLATE,"dc7741",FILM][i],rot,"plain")
		for j in 4:
			r.piece("b",p+rot*v((j-1.5)*.107,-.014,.038),v(.038,.177-.035*j,.019),IVORY,rot,"plain")
			if i==1 and j!=2:
				r.piece("b",p+rot*v((j-1.5)*.123,-.491,.026),v(.063,.192,.018),IVORY,rot,"plain")
	# Daylight writers' table. An open laptop shows a student screenplay.
	var desk:=v(1.515,8.793,4.484)
	r.box(desk,v(.581,.031,.371),INK)
	r.piece("b",desk+v(0,.201,.179),v(.59,.389,.032),INK,Basis(X,.156),"steel")
	r.piece("b",desk+v(0,.201,.157),v(.517,.303,.034),SLATE,Basis(X,.156),"warm")
	for i in 6:
		r.box(desk+v(-.014,.304-i*.038,.139-i*.005),v(.312+.11*cos(i),.013,.018),IVORY)
	r.box(v(1.121,8.794,4.273),v(.247,.016,.036),FILM,false,.627)
	r.box(v(14.712,8.254,3.886),v(1.505,.059,.644),"ae7648",false,0.,"oak")
	c._solid(v(14.712,8.144,3.886),v(1.51,.283,.641),false)
	for d in [-1.,1.]:
		r.box(v(14.712+d*.561,8.114,3.886),v(.114,.235,.498),"513d35")
	r.prop("mug",v(14.336,8.285,3.955))
	r.prop("book",v(14.883,8.286,3.754),.276,FILM)
	for i in 4:
		r.box(v(15.102,8.296+i*.009,3.968),v(.293,.008,.341),IVORY,false,i*.041)
	# Slouching canvas bag with two shoulder straps and a small ticket stub.
	var bag:=v(15.741,8.264,4.097)
	r.ball(bag,v(.462,.562,.41),SLATE)
	r.box(bag-Z*.183,v(.365,.232,.097),INK)
	r.box(bag-Z*.241,v(.131,.065,.021),IVORY)
	for d in [-1.,1.]:
		r.beam(bag+v(d*.118,.216,0),bag+v(d*.11,.078,.256),.044,INK)
		r.beam(bag+v(d*.11,.078,.256),bag+v(d*.11,-.199,.083),.044,INK)
	# Public wayfinding, using the film school's colors.
	for row in [[-5.42,4.,"PICTURE   EDIT"],[1.12,4.,"SOUND   /   FOLEY"],[18.65,4.,"FACULTY"],[8.,0.,"LIGHTING   101"],[19.5,0.,"LENS   &   GRIP"],[-6.56,8.,"SCREENING"]]:
		var p:=v(row[0],row[1]+3.173,1.389)
		r.box(p,v(2.381,.417,.091),FILM)
		r.label(p-Z*.061,row[2],.181,IVORY,PI)
	for row in [[-10.53,0.,"01   /   STAGES"],[3.4,4.,"02   /   EDIT"],[13.341,8.,"03   /   WRITERS"]]:
		var p:=v(row[0],row[1]+3.164,-1.31)
		r.box(p,v(2.446,.419,.154),SLATE)
		r.label(p+Z*.107,row[2],.198,IVORY)
