extends "res://world/orange_site.gd"
## Open-air courts and skate plaza. The rooms registry is only used to drive
## the walkthrough, local light pool and small-detail batches. No POI pin.
const DEEP:="143954"
const BLUE:="2a7894"
const WATER:="339896"
const POP:="f37932"
const SUNNY:="ffc851"
const CONCRETE:="bdb2a5"
const PINK:="ae4263"
const WHITE:="fff7da"
const ASPHALT:="646571"
const COURT_Z:=-1.71
var mesh_tool:=SurfaceTool.new()

func build(campus):
	c=campus
	r=c.rooms
	r.begin("park",v(-51.,0,-13.92),v(51.,.16,12.78))
	mesh_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	greenway()
	courts()
	plaza()
	skating()
	park_details()
	# One draw for the fabric sails and all ramp sides. The upper running
	# surfaces and the collision hulls share vertices computed in bank().
	mesh_tool.generate_normals()
	var skin:=MeshInstance3D.new()
	skin.mesh=mesh_tool.commit()
	skin.transform=c.frame
	var canvas:=StandardMaterial3D.new()
	canvas.vertex_color_use_as_albedo=true
	canvas.cull_mode=BaseMaterial3D.CULL_DISABLED
	canvas.roughness=.81
	skin.material_override=canvas
	skin.name="SailsAndBanks"
	c.add_child(skin)
	survey()
	finish_site()

func tri(a:Vector3,b:Vector3,d:Vector3,col:String):
	mesh_tool.set_color(Color(col))
	mesh_tool.add_vertex(a)
	mesh_tool.add_vertex(b)
	mesh_tool.add_vertex(d)

func greenway():
	paving(0.,10.78,103.92,4.2,"d8c6ae",.045)
	for x in [-48.,-26.,-8.,10.,27.,48.]:
		c._lamp(v(x,0,12.37),-1,false)
	for x in [-44.,-32.,-17.,4.1,18.,39.,45.]:
		c._palm(v(x,0,8.06),6.47+absf(sin(x))*1.74,sin(x)*.52,.837)
	for x in [-40.,-20.,5.,21.,44.]:
		c._shade(v(x,.02,8.18),2.51,1.22)
		c._flowerbed(v(x,.04,8.09),1.29,.304,6)
	for x in [-14.,3.93,35.]:refuse(v(x,.041,9.326),DEEP)
	for x in [-50.5,-15.21,2.7,49.8]:
		var at:=v(x,0,-12.592)
		c._cyl(at+U*4.85,.171,9.7,METAL)
		c._cyl(at+U*.548,.42,1.096,DEEP)
		c._round_solid(at+U*4.86,.344,9.72)
		c._anchor(at+U*9.62)
		for d in [-1.,1.]:
			c._beam(at+U*9.41,at+v(d*.613,9.41,0),.083,DARK_GREY)
			var head:=at+v(d*.374,9.56,0)
			c._box(head,v(.679,.397,.186),DARK_GREY,Basis(X,.667))
			c._emit("b",head+v(0,-.073,.086),v(.586,.293,.04),"fff6d5",Basis(X,.667),"light")
		r.light(at+v(0,8.94,.76),"f6f9ff",1.7,11.2)
	# Amber mile ticks and a double rim help separate the pedestrian path
	# from the exterior circulation shared with the main map.
	for d in [-1.,1.]:
		floor_trim(v(0,.052,10.78+d*1.972),103.87,.098,"c67e55")
	for i in 25:
		floor_trim(v((i-12)*4.02,.053,9.211),1.25,.065,WHITE)

const DARK_GREY:="384252"

func courts():
	# Full court and a half court. Open run-off and two distinct paint schemes.
	for item in [[-32.,32.,BLUE],[-6.08,16.6,WATER]]:
		facade(v(item[0],.014,COURT_Z),v(item[1],.068,17.039),DEEP)
		facade(v(item[0],.031,COURT_Z),v(item[1]-1.137,.042,15.94),item[2])
		var w:float=28. if item[0]<-20 else 13.9
		for d in [-1.,1.]:
			floor_trim(v(item[0],.059,COURT_Z+d*7.43),w+.08,.079,WHITE)
			floor_trim(v(item[0]+w*.5*d,.059,COURT_Z),.078,14.891,WHITE)
	# Inbound lines, colored key, lane ticks and restricted-area arcs.
	for item in [[-46.,1.],[-18.,-1.],[-13.03,1.]]:
		var x:float=item[0]
		var direction:float=item[1]
		var at:=v(x,.061,COURT_Z)
		floor_trim(at+X*direction*2.846,5.632,4.329,DEEP)
		for d in [-1.,1.]:
			floor_trim(at+v(direction*2.872,.005,d*2.171),5.774,.065,WHITE)
			floor_trim(at+v(direction*1.34,.005,d*6.492),2.701,.065,WHITE)
			for j in 4:floor_trim(at+v(direction*(2.046+j*.793),.005,d*2.314),.079,.273,WHITE)
		floor_trim(at+v(5.724*direction,.005,0),.077,4.391,WHITE)
		stripe_arc(at+v(5.724*direction,.006,0),2.17,0.,TAU,32,.067,WHITE)
		stripe_arc(at+v(2.66*direction,.008,0),6.49,-Q,Q,32,.066,WHITE,direction)
		stripe_arc(at+v(1.11*direction,.01,0),1.25,-Q,Q,16,.063,WHITE,direction)
		hoop(v(x,0,COURT_Z),direction)
	var p:=v(-32,.064,COURT_Z)
	floor_trim(p,.073,14.828,WHITE)
	c._emit("round",p+U*.003,v(4.02,.021,4.02),POP)
	stripe_arc(p+U*.02,2.073,0.,TAU,36,.12,WHITE)
	for j in 8:
		var a:=TAU*j/8.
		floor_trim(p+v(cos(a),.025,sin(a))*.947,1.883,.07,WHITE,-a)
	c._cyl(p+U*.022,.427,.019,WHITE)
	bleachers(-33.91)
	bleachers(-6.27)
	backstop(-49.591,-44.74)
	backstop(-22.33,-16.642)
	# Two runners' benches and a bag of practice balls.
	bench(v(-47.23,.031,7.65),PI,"b7704c")
	bench(v(-22.19,.031,7.65),PI,"ba8055")
	ball(v(-25.38,.19,6.684),.29)
	ball(v(-25.62,.19,6.36),.273)
	r.box(v(-24.79,.21,6.354),v(.799,.308,.413),INK,true,.1,"fabric")
	for d in [-1.,1.]:r.beam(v(-24.79+d*.117,.357,6.35),v(-24.79,.472,6.35),.035,WHITE)

func stripe_arc(p:Vector3,radius:float,from:float,to:float,n:int,width:float,col:String,direction:=1.):
	var step:=(to-from)/n
	for i in n:
		var a:=from+(i+.5)*step
		floor_trim(p+v(direction*cos(a),0,sin(a))*radius*cos(step*.5),width,radius*2.*sin(step*.5)+.012,col,-a*direction)

func ball(p:Vector3,size:float):
	r.ball(p,Vector3.ONE*size,POP)
	for d in [0.,Q]:
		var dir:=Basis(U,d).x
		for j in 12:
			var a:=j*TAU/12.
			var b:=(j+1)*TAU/12.
			r.beam(p+(dir*cos(a)+U*sin(a))*size*.507,p+(dir*cos(b)+U*sin(b))*size*.507,.012,INK)

func hoop(p:Vector3,d:float):
	var post:=p-X*.918*d
	c._solid(post+U*1.631,v(.296,3.27,.312))
	facade(post+U*1.631,v(.281,3.27,.297),DARK_GREY)
	facade(post+U*.867,v(.373,1.684,.392),DEEP)
	c._beam(post+U*3.173,p+v(.515*d,3.211,0),.152,DARK_GREY,"b","steel")
	c._beam(post+U*2.345,p+v(.257*d,3.191,0),.119,DARK_GREY,"b","steel")
	var board:=p+v(.53*d,3.437,0)
	facade(board,v(.08,1.126,1.927),WHITE,0.,true)
	for side in [-1.,1.]:
		facade(board+v(.054*d,side*.516,0),v(.035,.064,1.842),DEEP)
		facade(board+v(.051*d,0,.892*side),v(.034,1.06,.067),DEEP)
		facade(board+v(.057*d,-.201+side*.202,0),v(.035,.046,.629),POP)
		facade(board+v(.056*d,-.201,.295*side),v(.034,.448,.051),POP)
	var rim:=board+v(.424*d,-.396,0)
	facade(board+v(.144*d,-.396,0),v(.284,.077,.178),POP)
	for i in 12:
		var a:=i*TAU/12.
		var b:=(i+1)*TAU/12.
		var root:=rim+v(cos(a)*.271,0,sin(a)*.271)
		c._beam(root,rim+v(cos(b)*.271,0,sin(b)*.271),.039,POP)
		for side in [-1.,1.]:
			r.beam(root,rim+v(cos(a+side*.981)*.16,-.381,sin(a+side*.981)*.16),.014,WHITE)
	c._anchor(board+U*.553)

func bench(p:Vector3,yaw:float,tint:String):
	var b:=Basis(U,yaw)
	for d in [-1.,1.]:
		facade(p+b.x*d*.903+U*.241,v(.11,.474,.491),DARK_GREY,yaw)
	for i in 4:
		facade(p+U*.476+b.z*(i-1.5)*.15,v(2.397,.075,.12),tint,yaw,false,"wood")
	c._slope(p+U*.255,v(2.397,.51,.587),b)

func bleachers(x:float):
	for i in 4:
		var p:=v(x,i*.331,-10.571-i*.791)
		for d in [-1.,1.]:
			var seat:Vector3=p+X*d*2.678
			var h:=.497+p.y
			facade(seat+U*.434,v(3.68,.119,.432),"bcc3c8",0.,false,"steel")
			facade(seat+v(0,.432,.231),v(3.67,.096,.046),SUNNY if i==0 else BLUE)
			facade(seat+v(0,.161,.446),v(3.71,.068,.37),DARK_GREY)
			c._solid(v(seat.x,h*.5,seat.z),v(3.676,h,.462))
			for end in [-1.,1.]:
				facade(v(seat.x+1.433*end,h*.5,seat.z),v(.073,h,.346),METAL)
	# Middle steps let a character walk up without having to jump each row.
	r.stair(v(x,0,-9.953),1.729,2.656,1.31,0.,ASPHALT)
	facade(v(x,.647,-13.07),v(1.737,1.314,.897),ASPHALT,0.,true)
	c._beam(v(x-4.76,2.34,-13.315),v(x+4.76,2.34,-13.315),.075,METAL)
	c._solid(v(x,1.174,-13.315),v(9.52,2.353,.084))
	var peaks:=[]
	for d in [-1.,1.]:
		var top:=v(x+d*4.72,4.475,-13.273)
		c._cyl(v(top.x,top.y*.5,top.z),.136,top.y,METAL)
		c._round_solid(v(top.x,top.y*.5,top.z),.163,top.y)
		var end:=top+v(0,-.38,-.12)
		var lip:=top+v(0,.31*d,3.844)
		c._beam(end,lip,.106,DARK_GREY)
		c._beam(top-U*1.35,end.lerp(lip,.686),.082,DARK_GREY)
		peaks.append(end)
		peaks.append(lip)
	# Twisted tensile sails. One triangular surface per face.
	tri(peaks[0],peaks[1],peaks[3],BLUE)
	tri(peaks[0],peaks[3],peaks[2],WATER)
	for face in [[0,1,3],[0,3,2]]:
		var shape:=PackedVector3Array()
		for corner in face:
			shape.append(peaks[corner])
			shape.append(peaks[corner]-U*.069)
		c._roof_collider(Vector3.ZERO,shape)
	c._beam(peaks[1],peaks[3],.097,WHITE)
	c._beam(peaks[0],peaks[2],.081,METAL)
	c._anchor(peaks[1])
	c._anchor(peaks[3])

func backstop(x0:float,x1:float):
	var width:=x1-x0
	for j in 3:
		c._cyl(v(x0+j*width*.5,1.78,-10.189),.102,3.56,DARK_GREY)
	for h in [.148,1.763,3.491]:
		c._beam(v(x0,h,-10.189),v(x1,h,-10.189),.071,DARK_GREY)
	# Diamond mesh tapers into the frame without a solid-looking wall.
	for i in 25:
		for d in [-1.,1.]:
			var start:=clampf((i-9.)*.325,0.,width)
			var end:=clampf((i+1.)*.325,0.,width)
			if end-start<.024:continue
			var y0:=.174+maxf(0.,(9.-i)*.325)
			var y1:=y0+end-start
			var x:=x0 if d>0 else x1
			r.beam(v(x+d*start,y0,-10.189),v(x+d*end,y1,-10.189),.013,DARK_GREY)
	c._solid(v((x0+x1)*.5,1.75,-10.189),v(width,3.5,.084))

func plaza():
	paving(6.71,-2.41,8.54,21.91,"d2b793")
	for x in [4.41,9.24]:
		c._bloomtree(v(x,0,-7.71),6.8,x<7.)
		c._bloomtree(v(x,0,4.83),6.231,x>7.)
		facade(v(x,.196,-7.71),v(2.71,.391,2.89),CAP_STONE,0.,true)
		facade(v(x,.4,-7.71),v(2.48,.047,2.62),"715548")
		c._flowerbed(v(x,.414,-7.71),1.12,1.18,12)
		bench(v(x,.055,-4.85),0.,"b17b55")
		picnic(v(x,.063,-1.205))
	for i in 3:
		var p:=v(3.968,.056,1.827+i*.626)
		c._beam(p+v(-.421,.79,0),p+v(.421,.79,0),.057,DEEP)
		for d in [-1.,1.]:c._cyl(p+v(d*.421,.387,0),.057,.774,DEEP)
	c._solid(v(3.968,.437,2.453),v(.863,.88,1.341))
	# Drinking fountain with two bowl heights.
	var center:=v(9.328,.062,2.789)
	facade(center+U*.586,v(.337,1.174,.295),DEEP,0.,true)
	for side in [-1.,1.]:
		var h:float=.833+side*.145
		facade(center+v(side*.383,h,0),v(.536,.15,.388),METAL)
		c._cyl(center+v(side*.398,h+.077,0),.307,.047,DARK_GREY)
		c._cyl(center+v(side*.601,h+.14,0),.038,.142,METAL)
	# Small civic entrance marker rather than a gameplay pin.
	facade(v(7.11,.817,7.448),v(4.768,1.576,.435),DEEP,0.,true)
	facade(v(7.11,1.635,7.448),v(4.93,.082,.566),SUNNY)
	for d in [-1.,1.]:
		var yaw:=0. if d>0 else PI
		c._sign(v(7.11,1.089,7.682 if d>0 else 7.21),"ORANGE   /   REC",.474,WHITE,yaw)
		c._sign(v(7.11,.552,7.682 if d>0 else 7.21),"COURTS    •    SKATE   PLAZA",.241,SUNNY,yaw)

const CAP_STONE:="cc9674"

func picnic(p:Vector3):
	for d in [-1.,1.]:
		c._beam(p+v(.701*d,.003,-.841),p+v(.701*d,.811,.22),.061,DARK_GREY)
		c._beam(p+v(.701*d,.003,.841),p+v(.701*d,.811,-.22),.061,DARK_GREY)
		facade(p+v(0,.455,d*.819),v(1.932,.074,.321),BLUE)
		c._solid(p+v(0,.237,d*.819),v(1.94,.473,.336))
	for i in 5:facade(p+v(0,.793,(i-2)*.167),v(1.986,.089,.151),DEEP)
	c._solid(p+U*.429,v(1.971,.85,.834))
	r.prop("mug",p+v(.627,.841,-.186))
	if p.x>5.:
		# A snack in a paper tray, two sauce cups, and half a notebook page.
		var tray:=p+v(.201,.847,.094)
		r.box(tray,v(.381,.039,.28),IVORY)
		for i in 7:
			r.box(tray+v((i-3)*.033,.047,.027*cos(i)),v(.028,.031,.194),SUNNY,false,.08*sin(i))
		for x in [-.461,-.624]:
			r.cyl(tray+v(x,.041,-.21),.096,.063,IVORY)
			r.cyl(tray+v(x,.074,-.21),.083,.013,"b53027")
		r.box(p+v(-.538,.851,.223),v(.231,.019,.222),WHITE,false,.324)
	else:
		bottle(p+v(.736,.842,.174),PINK)
		bag(p+v(.546,.475,.827),.17,"913c4d")
	if p.x>5.:r.prop("book",p+v(-.191,.843,-.031),.341,"975858")
	else:skateboard(p+v(-.226,.836,.055),.027)

func skateboard(p:Vector3,yaw:float):
	var b:=Basis(U,yaw)
	r.box(p+U*.118,v(.612,.045,.212),INK,false,yaw)
	for d in [-1.,1.]:
		var q:Vector3=p+b.x*(.325*d)
		r.piece("b",q+U*.148,v(.173,.035,.212),POP,b*Basis(Z,.288*d),"oak")
		for side in [-1.,1.]:
			r.piece("c",p+b*v(.22*d,.049,.097*side),v(.089,.062,.089),IVORY,b*Basis(X,Q),"plain")
	r.box(p+U*.146,v(.055,.018,.212),SUNNY,false,yaw)

func skating():
	facade(v(31.38,.011,-2.796),v(40.061,.086,21.637),"afa699")
	paving(31.38,-2.796,39.44,21.01,"c5b7aa",.076)
	# Two flared transitions, a flat bottom, raised decks and matching
	# approach banks. The steepest chord stays below player floor_max_angle.
	for side in [-1.,1.]:
		var lip:float=20.1+side*5.4
		var deck:float=lip+side*1.25
		pad(v(deck,1.942,-8.75),2.5,7.74,BLUE)
		bank(v(deck,.077,.27),v(deck,1.942,-4.88),2.5,BLUE,WATER)
		for j in 7:
			var t:=float(j)/7.
			var u:=float(j+1)/7.
			var p:=v(lip-side*4.2*(1.-t),.077+1.865*t*t,-8.75)
			var q:=v(lip-side*4.2*(1.-u),.077+1.865*u*u,-8.75)
			bank(p,q,7.74,BLUE,"cdbfae")
			# Pairs of faded wheel streaks follow the exact bank planes.
			var axis:=p.direction_to(q)
			var right:=U.cross(axis).normalized()
			var normal:=axis.cross(right)
			var basis:=Basis(right,normal,axis)
			for k in 3:
				if (k+j)%5==0:continue
				for offset in [-.084,.084]:
					var pos:Vector3=(p+q)*.5+normal*.006+right*((k-1)*2.181+offset+.013*j)
					r.piece("b",pos,v(.023,.007,p.distance_to(q)+.006),"ad9f94" if j<5 else "b49987",basis,"plain")
			if j in [1,4,6]:
				var pos:=p.lerp(q,.53)+normal*.006
				r.piece("b",pos,v(7.71,.006,.016),"b9ab99",basis,"plain")
			if j==6:
				var pos:=p.lerp(q,.812)+normal*.007
				r.piece("b",pos,v(7.73,.007,.094),BLUE,basis,"plain")
				for mark in 8:
					r.piece("b",pos+right*((mark-3.5)*.883)+normal*.003,v(.25,.006,.096),SUNNY,basis,"plain")
		c._beam(v(lip,1.947,-12.61),v(lip,1.947,-4.89),.081,METAL)
		rail(v(deck+side*1.18,1.94,-12.48),v(deck+side*1.18,1.94,-5.18),.961)
		rail(v(deck-1.158,1.94,-12.482),v(deck+1.158,1.94,-12.482),.961)
		c._sign(v(deck,1.072,-12.658),"714",.51,IVORY,PI)
	# Long sun deck above the street line. The central set has a handrail,
	# and each end has an unobstructed alternate approach for traversal.
	pad(v(40.75,1.369,-9.41),12.5,5.043,"bb6040")
	bank(v(30.12,.077,-9.41),v(34.5,1.369,-9.41),5.04,"c85e39",CONCRETE)
	bank(v(50.16,.077,-9.41),v(47.,1.369,-9.41),5.04,"bd684b",CONCRETE)
	r.stair(v(40.78,0,-3.427),5.378,3.461,1.369,0.,"b99f85")
	bank(v(36.274,.077,-3.427),v(36.274,1.369,-6.888),3.546,"bd684b",CONCRETE)
	bank(v(45.235,.077,-3.427),v(45.235,1.369,-6.888),3.526,"bd684b",CONCRETE)
	rail(v(40.76,0,-3.132),v(40.76,1.369,-7.31),.895)
	rail(v(35.36,1.369,-11.71),v(46.091,1.369,-11.71),.84)
	# A bank-to-bank funbox and split-level ledges.
	pad(v(32.18,.937,2.316),3.181,5.936,PINK)
	bank(v(27.265,.077,2.316),v(30.591,.937,2.316),5.937,PINK,"c3bcb5")
	bank(v(37.364,.077,2.316),v(33.77,.937,2.316),5.937,PINK,"c3bcb5")
	rail(v(27.752,.194,.465),v(30.615,.937,.465),.466)
	rail(v(30.615,.937,.465),v(33.773,.937,.465),.466)
	rail(v(33.773,.937,.465),v(36.88,.194,.465),.466)
	for item in [[17.98,2.436,.417,5.87],[23.41,5.656,.632,3.882],[42.42,1.853,.52,5.642]]:
		pad(v(item[0],item[2],item[1]),item[3],.979,BLUE)
		c._beam(v(item[0]-item[3]*.5,item[2],item[1]+.477),v(item[0]+item[3]*.5,item[2],item[1]+.477),.078,METAL)
	rail(v(40.59,.089,5.708),v(46.43,.089,5.708),.476)
	skateboard(v(18.127,.417,2.417),.312)
	skateboard(v(44.106,.523,1.858),-.331)
	# Low color bands and recessed steel coping at heavily worn edges.
	floor_trim(v(20.1,.082,-8.75),1.876,.242,WATER)
	for x in [17.21,23.,41.,45.]:
		for j in 3:
			floor_trim(v(x+j*.059,.086,4.296),.022,.842,"867e75",.427)
	facade(v(20.1,.846,-12.891),v(10.86,1.671,.268),DEEP,0.,true)
	c._sign(v(20.1,.943,-12.738),"KEEP   THE   LINE   CLEAR",.461,WHITE)
	for x in [16.,24.2]:
		for i in 4:
			facade(v(x+i*.171,.945,-12.738),v(.108,.794,.138),[WATER,SUNNY,POP,PINK][i])

func pad(p:Vector3,width:float,depth:float,tint:String):
	facade(v(p.x,p.y*.5,p.z),v(width,p.y,depth),tint,0.,true)
	facade(p-U*.041,v(width+.022,.101,depth+.019),"d8cbbc")
	c._footprint(v(p.x,p.y*.5,p.z),v(width,p.y,depth))
	c._anchor(p)

func bank(start:Vector3,end:Vector3,width:float,edge:String,finish:String):
	# Each wedge is one convex shape, with its side triangles taken from the
	# same corners. No thin boxes poking out of a curved deck or side holes.
	var right:=U.cross(end-start).normalized()
	var axis:=start.direction_to(end)
	var normal:=axis.cross(right)
	var half:=right*width*.5
	var hull:=PackedVector3Array()
	for side in [-1.,1.]:
		var a:Vector3=start+half*side
		var b:Vector3=end+half*side
		var a0:=v(a.x,-.021,a.z)
		var b0:=v(b.x,-.021,b.z)
		for point in [a,b,a0,b0]:hull.append(point)
		tri(a,b,b0,edge)
		tri(a,b0,a0,edge)
		c._beam(a-U*.015,b-U*.015,.053,METAL)
	var rot:=Basis(right,normal,axis)
	c._emit("b",(start+end)*.5-normal*.043,v(width,.086,start.distance_to(end)+.007),finish,rot,"plaster")
	c._roof_collider(Vector3.ZERO,hull)

func rail(a:Vector3,b:Vector3,h:float):
	var count:=ceili(a.distance_to(b)/2.326)
	var top:=(a+b)*.5+U*h
	var axis:=a.direction_to(b)
	var right:=U.cross(axis).normalized()
	var rot:=Basis(right,axis.cross(right),axis)
	for j in count+1:
		c._cyl(a.lerp(b,float(j)/count)+U*h*.5,.057,h,DARK_GREY)
	c._beam(a+U*h,b+U*h,.092,METAL)
	c._slope(top-U*h*.471,v(.081,h,a.distance_to(b)),rot)

func survey():
	var route:=[v(-38.,0,15.72),v(-38.,0,9.4)]
	checkpoint(route,"court",v(-38.,0,5.987),v(-32.,1.19,-3.8))
	checkpoint(route,"basket",v(-41.7,0,-2.09),v(-45.43,2.565,-1.66))
	checkpoint(route,"practice",v(-43.908,0,-6.817),v(-46.975,1.484,-9.783))
	checkpoint(route,"scoreboard",v(-35.7,0,-5.121),v(-42.467,1.653,-11.006))
	route.append_array([v(-33.91,0,-5.21),v(-33.91,0,-9.91)])
	checkpoint(route,"bleachers",v(-33.91,1.31,-12.75),v(-32.,1.37,-1.71))
	route.append_array([v(-33.91,0,-9.87),v(-29.,0,-5.)])
	checkpoint(route,"half court",v(-6.05,0,-4.578),v(-12.5,1.51,-1.67))
	route.append_array([v(-6.27,0,-9.91),v(-6.27,1.31,-12.752),v(-6.27,0,-9.91),v(-6.27,0,-4.578)])
	route.append_array([v(.072,0,5.17),v(6.76,0,2.96)])
	checkpoint(route,"plaza",v(6.755,0,.96),v(8.631,1.188,-1.219))
	checkpoint(route,"picnic",v(6.788,0,3.755),v(4.47,.818,-1.31))
	route.append_array([v(12.064,0,3.755),v(13.45,0,.284)])
	checkpoint(route,"west deck",v(13.45,1.94,-7.78),v(20.1,.35,-8.61))
	route.append_array([v(14.7,1.94,-7.78),v(18.9,0,-7.78)])
	checkpoint(route,"transition",v(20.1,0,-7.78),v(25.4,2.,-8.395))
	route.append_array([v(21.3,0,-7.78),v(25.5,1.94,-7.78),v(26.75,1.94,-7.78),v(26.75,0,.327),v(27.182,0,2.89)])
	checkpoint(route,"funbox",v(32.,.937,2.89),v(41.161,1.371,-4.758))
	route.append_array([v(37.39,0,2.89),v(39.379,0,-3.364)])
	checkpoint(route,"street",v(39.36,1.369,-8.806),v(40.76,.661,-2.609))
	route.append_array([v(42.16,1.369,-8.3),v(42.16,1.369,-6.957),v(42.16,0,-3.217),v(42.16,0,-2.28),
		v(36.34,0,-2.28),v(36.34,0,-3.381),v(36.34,1.369,-8.485)])
	route.append_array([v(45.23,1.369,-7.75),v(45.23,0,-3.365)])
	checkpoint(route,"mural",v(46.718,0,-.263),v(50.159,1.462,-.962))
	route.append_array([v(48.322,0,.37),v(48.33,0,8.41),v(50.41,0,15.44)])
	r.route(route)

func checkpoint(path:Array,title:String,p:Vector3,look:Vector3):
	r.room(title,p,look)
	path.append(p)

func practice():
	# Saturday pickup sign and two-shelf practice cart just outside the
	# playing line. Casters, ball rails and side handles share one collider.
	var p:=v(-47.397,.058,-9.423)
	var notice:=p+v(.002,2.307,-.654)
	r.box(notice,v(2.142,1.149,.081),WHITE)
	r.box(notice+Z*.052,v(1.992,1.032,.039),DEEP)
	r.box(notice+v(0,.342,.081),v(1.989,.161,.015),BLUE)
	r.label(notice+v(0,.322,.097),"O R A N G E      /      R E C",.133,WHITE)
	r.label(notice+v(0,.004,.097),"PICKUP    GAMES",.229,SUNNY)
	r.label(notice+v(0,-.295,.097),"SATURDAY      •      9 AM",.162,WHITE)
	for side in [-1.,1.]:
		for f in [-1.,1.]:
			var foot:=p+v(.741*side,.047,.172*f)
			r.piece("c",foot,v(.133,.048,.133),INK,Basis(X,Q),"plain")
			r.box(foot+U*.63,v(.044,1.188,.046),METAL,false,0.,"steel")
		for h in [.26,.871,1.263]:
			r.box(p+v(.741*side,h,0),v(.065,.063,.401),METAL,false,0.,"steel")
			r.box(p+v(0,h,.172*side),v(1.497,.047,.051),METAL,false,0.,"steel")
	for j in 2:
		for i in 4-j:
			var center:=p+v((i-1.5)*.363,.424+.611*j,0)
			r.ball(center,v(.279,.279,.279),POP if i!=2 else "c75c32")
			# Painted bands face the court.
			r.piece("s",center,v(.285,.017,.285),INK,Basis(Z,.42*(i-2)),"plain")
			r.piece("s",center,v(.018,.287,.287),INK,Basis(Z,.42*(i-2)),"plain")
		for f in [-1.,1.]:
			r.box(p+v(0,.293+.611*j,.073*f),v(1.515,.036,.032),DARK_GREY)
	c._solid(p+U*.613,v(1.533,1.259,.442))
	# Worn arcs at the full court keys.
	for x in [-40.654,-23.357]:
		for i in 18:
			var a:=i*.627
			var q:=v(x+.746*cos(a),.068,-1.748+1.393*sin(a))
			r.box(q,v(.025,.004,.139+absf(sin(i))*.121),"29506f",false,a*.75)
	for x in [-43.612,-21.128]:
		for i in 9:
			var q:=v(x+.476*sin(i*1.45),.073,-.847+cos(i*.86)*.547)
			r.box(q,v(.03,.004,.113),"204358",false,i*.444)

func park_details():
	practice()
	# Shade and a planted rear border leave a clear exit at either end.
	for x in [-50.667,-45.93,-27.583,-18.389,0.,11.13,29.691,37.97,46.831]:
		c._bloomtree(v(x,0,-12.891),5.861+absf(sin(x))*.988,x>42. or x<-47.)
	for x in [-46.2,-24.,18.07,32.528,43.444]:
		for j in 5:
			c._canopy(v(x+(j-2)*.921,.418,-13.26),v(1.739,.967,1.269),"4f753f" if j%2 else "6e9948")
		c._solid(v(x,.387,-13.26),v(5.119,.769,.869))
	for z in [-7.42,.261,5.349]:
		c._bloomtree(v(-50.756,0,z),5.88,false)
	c._bloomtree(v(50.749,0,5.627),6.68,false)
	facade(v(50.039,.179,2.346),v(.784,.291,4.819),CONCRETE,0.,true)
	facade(v(50.039,.338,2.346),v(.598,.037,4.67),"76503d")
	c._flowerbed(v(50.039,.359,2.346),.201,2.16,12)
	# Park sign-in schedule and flip scoreboard bolted to two galvanized
	# uprights. It belongs to the court, with no link to match scoring.
	var board:=v(-41.884,2.324,-11.473)
	for d in [-1.,1.]:
		c._cyl(board+v(d*1.688,-.999,0),.139,2.723,METAL)
		c._round_solid(board+v(d*1.688,-.999,0),.154,2.723)
	facade(board,v(4.328,2.206,.221),DEEP,0.,true)
	c._sign(board+v(0,.769,.132),"ORANGE    /    REC",.353,WHITE)
	for d in [-1.,1.]:
		var q:=board+v(d*.939,-.279,.141)
		facade(q,v(1.67,.998,.092),INK)
		c._sign(q+v(0,.581,.073),"HOME" if d<0 else "AWAY",.266,WHITE)
		c._sign(q+v(0,-.017,.061),"21" if d<0 else "18",.714,SUNNY)
		for i in 5:
			facade(q+v((i-2)*.213,-.593,.03),v(.149,.05,.042),POP if i<3 else WATER)
	bag(v(-46.866,.554,7.552),-.219,DEEP)
	bottle(v(-47.816,.554,7.641),WATER)
	# Towel over the bleacher seat with stripes wrapped over the edge.
	var towel:=v(-31.75,.524,-10.565)
	r.box(towel,v(.587,.046,.436),WHITE,false,.056,"fabric")
	r.box(towel+v(0,-.131,.261),v(.581,.311,.026),WHITE,false,0.,"fabric")
	for d in [-1.,1.]:
		r.box(towel+v(d*.199,.031,0),v(.043,.027,.409),PINK,false,.056,"fabric")
		r.box(towel+v(d*.199,-.12,.277),v(.044,.265,.009),PINK)
	bag(v(-32.628,.513,-10.57),-.2,"234883")
	bottle(v(-32.172,.511,-10.585),POP)
	bag(v(-4.138,.844,-11.338),.267,"b86340")
	# Student designed side panels and scuffed manual pads.
	for x in [17.5,18.128,23.4,24.169,41.954,43.01]:
		var z:=2.94 if x<20 else (6.164 if x<35 else 2.355)
		var h:=.273 if x<20 else .355
		var tilt:=Basis(Z,.12*sin(x*6.))
		r.piece("b",v(x,h,z),v(.437,.168,.017),SUNNY if x<23.9 else WHITE,tilt,"plain")
		r.label(v(x,h,z+.016),"O C" if x<20. else "7 1 4",.118,INK)
		c.get_child(-1).transform.basis=c.frame.basis*tilt
	for j in 26:
		var x:=22.61+1.684*cos(j*4.328)
		var z:=4.457+2.584*sin(j*3.257)
		var spot:=.033+.046*absf(sin(x))
		r.cyl(v(x,.08,z),spot,.011,"806b69" if j%3 else "a79b96")
	for j in 9:
		var p:=v(16.+.45*j,.432,2.873)
		r.box(p,v(.137+absf(sin(j))*.207,.013,.023),ASPHALT,false,.098*sin(j))
	mural()

func bag(p:Vector3,yaw:float,tint:String):
	var b:=Basis(U,yaw)
	r.piece("s",p+U*.292,v(.481,.625,.322),tint,b,"fabric")
	r.box(p+U*.232,v(.425,.365,.274),tint,false,yaw,"fabric")
	r.box(p+b*v(0,.164,.149),v(.316,.198,.138),INK,false,yaw,"fabric")
	r.box(p+b*v(0,.181,.231),v(.14,.072,.017),SUNNY,false,yaw)
	for side in [-1.,1.]:
		var a:=p+b*v(side*.121,.499,-.037)
		var end:=p+b*v(side*.175,.216,-.232)
		r.beam(a,end,.051,INK)
		r.beam(end,p+b*v(side*.163,.133,-.093),.049,INK)
	r.beam(p+v(-.049,.576,0),p+v(.049,.576,0),.055,INK)

func bottle(p:Vector3,tint:String):
	r.cyl(p+U*.164,.129,.312,tint)
	r.cyl(p+U*.154,.134,.127,IVORY)
	r.cyl(p+U*.326,.081,.051,METAL)
	r.cyl(p+U*.369,.093,.047,INK)

func mural():
	# Original California sunset mural on the far return. Its stripes and
	# citrus emblem link the student skate graphics to the park logo.
	var p:=v(50.838,1.473,-1.634)
	facade(p,v(.315,2.948,8.24),DEEP,0.,true)
	c._footprint(p,v(.315,2.948,8.24))
	facade(p+U*1.479,v(.411,.138,8.369),CONCRETE)
	for i in 5:
		facade(p+v(-.172,-.905+i*.347,0),v(.04,.351,8.123),[POP,"e3594e","b64258","743a65","403752"][i])
	c._emit("round",p+v(-.218,.195,-1.38),v(2.031,.078,2.031),SUNNY,Basis(Z,Q))
	for j in 23:
		var h:=.204+absf(cos(j*.652))*.581
		facade(p+v(-.276,-1.276+h*.5,(j-11)*.349),v(.056,h,.353),DEEP)
	for z in [-2.1,-.915]:
		var root:=p+v(-.347,-.816,z)
		var crown:=root+v(0,1.54,cos(z*4.)*.194)
		c._beam(root,crown,.071,DEEP,"b")
		for i in 7:
			var tip:=crown+v(0,sin(i*.897)*.272,cos(i*.897)*.441)
			c._beam(crown,tip,.057,DEEP,"b")
			c._beam(tip,tip+v(0,-.12,cos(i*.897)*.075),.048,DEEP,"b")
	c._sign(p+v(-.317,.328,1.607),"7 1 4",1.09,WHITE,-Q)
	c._sign(p+v(-.318,-.301,1.69),"SKATE   /   ORANGE",.246,WHITE,-Q)
