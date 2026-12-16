extends RefCounted
## West of Plaza Square. Each bay uses the same sidewalk datum and its own
## structure, roof line, lighting and fit-out. Local +Z faces the sidewalk.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const Q:=PI*.5
const FRONT:=10.96
const BACK:=-10.18
const BAY:=44./3.
const W:=BAY*.5
const PAPER:="ffeace"
const BRASS:="e4ac5c"
const BLACK:="252332"
const OAK:="8b4d32"
const HONEY:="bd7146"
const SWATCHES:=["e95446","438e8f","f1a439","ffdfa2","694875","4484bc","bd4940","4d6675"]
const SHOPS:=["books","bakery","records"]
const NAMES:=["PLAZA  BOOKS","VALENCIA  BAKERY","SIDE  B  RECORDS"]
const TRIM:=["174643","a43734","202740"]
const FACADE:=["ad513b","ffcf8a","31969a"]
const ACCENT:=["ffc761","ffebbe","ff8263"]
const HEIGHT:=[7.25,4.62,5.22]
var c
var r
var i:int
var trim:String
var face:String
var accent:String
var h:float
func v(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)
func ground(x:float,z:float)->Vector3:return v(x,0,z)
func build(campus):
	c=campus
	r=c.rooms
	var base:Transform3D=c.frame
	for k in 3:
		i=k
		c.frame=base*Transform3D(Basis.IDENTITY,X*BAY*(i-1))
		trim=TRIM[i]
		face=FACADE[i]
		accent=ACCENT[i]
		h=HEIGHT[i]
		r.begin(SHOPS[i],v(-W,0.,BACK),v(W,h+.23,FRONT))
		shell()
		frontage()
		lights()
		match i:
			0:
				bookshop()
				grove_mural()
			1:bakery()
			2:records()
		# Keep all interior batches through the same distance as the glass.
		# A camera across Chapman can see three shop windows at once.
		var first:int=c.get_child_count()
		r.end()
		for index in range(first,c.get_child_count()):
			var node=c.get_child(index)
			if node is MultiMeshInstance3D:node.visibility_range_end=52.
	c.frame=base

func shell():
	var depth:=FRONT-BACK
	var z0:=(FRONT+BACK)*.5
	var cladding:="brick" if i==0 else "plaster"
	c._footprint(v(0.,h*.5,z0),v(BAY,h+.39,depth))
	# The room floor is a thin finish above the city's continuous slab.
	r.box(v(0.,.023,z0),v(BAY-.23,.04,depth-.22),["996341","ebdfba","7b5576"][i],false,0.,["oak","tile","rug"][i])
	r.slab(v(0.,h+.11,z0),v(BAY-.003,.22,depth),PAPER,"plaster")
	for s in [-1.,1.]:
		r.wall(v((W-.094)*s,h*.5,z0),v(.18,h,depth-.1),face,cladding)
		r.box(v((W-.204)*s,1.83,z0),v(.048,3.62,depth-.25),["d6a575","fff3d5","453954"][i],false,0.,"plaster")
		for y in [.14,1.16,3.52]:
			r.box(v((W-.24)*s,y,z0),v(.102,.11 if y>1. else .18,depth-.21),trim,false,0.,"oak")
		r.wall(v(s*(W+1.11)*.5,h*.5,BACK+.105),v(W-1.11,h,.21),face,cladding)
		c._box(v(s*(W-.124),h+.31,z0),v(.226,.18,depth),PAPER)
		for k in 3:c._anchor(v(s*(W-.124),h+.39,k*9.-8.7))
	r.door(ground(0.,BACK+.11),2.22,2.58,trim,PI)
	r.wall(v(0.,(h+2.58)*.5,BACK+.105),v(2.22,h-2.58,.21),face,cladding)
	# Sloped loading apron along the rear lane, flush with the asphalt.
	c._emit("b",v(0.,.012,-11.138),v(BAY-.002,.081,2.148),"b8a98f",Basis.IDENTITY,"stone")
	for j in 6:
		c._box(v((j-2.5)*2.443,.053,-11.138),v(.021,.007,2.148),"826e61")
	# Roll-up deliveries, service lamps and numbered doors on the back lane.
	c._box(v(0.,2.873,BACK-.16),v(2.94,.57,.14),trim)
	c._sign(v(0.,2.87,BACK-.241),["BOOK  RETURNS","FLOUR  DOCK","STAGE  DOOR"][i],.296,PAPER,PI)
	for s in [-1.,1.]:
		var wall:=v(4.29*s,0.,BACK-.087)
		c._box(wall+U*1.59,v(3.3,3.15,.17),"796862")
		for j in 14:c._box(wall+v(0.,.121+j*.206,-.121),v(3.06,.185,.081),"aaa199" if j>0 else BLACK)
		c._box(wall+U*3.29-Z*.09,v(3.67,.299,.368),trim)
		c._box(wall+U*3.22-Z*.28,v(2.87,.096,.046),BRASS)
		c._cyl(wall+U*h*.5+s*X*2.298,.138,h,"82756d")
		c._emit("b",wall+U*3.8-Z*.09,v(.76,.129,.221),"ffdc91",Basis.IDENTITY,"light")
	var unit:=v(4.87,h+.688,-5.23)
	c._box(unit,v(2.528,.936,2.64),"b2a58f")
	c._solid(unit,v(2.528,.936,2.64),false)
	c._cyl(unit+U*.467,1.8,.076,BLACK)
	for j in 9:
		c._box(unit+v(.166*(j-4),.519,0.),v(.043,.048,1.518),"908687")
		c._box(unit+v(0.,.087*(j-4),1.339),v(2.137,.049,.056),"625158")
	# Sidewalk apron, tiled inset, deep jambs and recessed glazed doors.
	c._emit("b",v(0.,.034,12.03),v(BAY-.013,.055,4.59),"dcc8a9",Basis.IDENTITY,"stone")
	c._emit("b",v(0.,.043,10.92),v(3.04,.048,2.41),trim,Basis.IDENTITY,"tile")
	for s in [-1.,1.]:
		c._box(v(s*1.392,.069,10.978),v(.043,.006,2.175),BRASS)
		r.wall(v(1.321*s,1.696,10.385),v(.156,3.392,1.15),trim,"oak")
		c._box(v(s*.686,.068,11.99),v(1.394,.008,.041),BRASS)
	r.door(ground(0.,9.891),2.496,2.72,trim,0.,true)
	r.window(v(0.,3.051,9.891),2.496,.66,0.,trim)
	r.wall(v(0.,3.419,10.403),v(2.786,.101,1.128),PAPER)
	r.prop("rug",ground(0.,8.99),0.,trim,accent)
	for s in [-1.,1.]:
		var a:=v(4.12*s,0.,FRONT-.114)
		r.wall(a+U*.26,v(5.44,.52,.229),trim,"oak")
		r.window(a+U*1.955,5.435,2.875,0.,trim)
		for j in 7:
			c._box(a+v((j-3)*.756,3.011,.093),v(.038,.68,.091),trim)
		for j in 5:
			c._box(a+v((j-2)*1.046,.257,.136),v(.991,.346,.057),accent)
			c._box(a+v((j-2)*1.046,.257,.172),v(.946,.301,.031),trim)
		c._box(a+Z*.137+U*.506,v(5.48,.1,.275),accent)
		for x in [1.403,W-.254]:
			var width:=.242 if x<2. else .51
			var pier:=v(x*s,0.,FRONT-.087)
			r.wall(pier+U*1.691,v(width,3.382,.262),trim,"oak")
			for y in [.18,.436,3.203,3.353]:c._box(pier+U*y+Z*.043,v(width+.128,.125,.394),accent if y>.41 and y<3.3 else trim)
			c._box(pier+U*1.812+Z*.151,v(width*.418,2.603,.07),PAPER)
		var p:=v(1.46*s,2.278,FRONT+.211)
		c._emit("b",p,v(.148,.523,.163),"ffe7ab",Basis.IDENTITY,"light")
		for y in [-.279,.279]:c._box(p+U*y,v(.232,.088,.244),BLACK)
		c._box(p-Z*.158,v(.116,.616,.139),BLACK)
	r.wall(v(0.,(h+3.36)*.5,FRONT-.109),v(BAY-.002,h-3.36,.221),face,cladding)
	r.wall(v(0.,h+.577,FRONT-.107),v(BAY-.002,.724,.219),face,cladding)
	for x in [-6.94,0.,6.94]:c._anchor(v(x,h+.91,FRONT))
	for y in [3.46,h+.241,h+.91]:
		c._box(v(0.,y,FRONT+.075),v(BAY-.016,.157,.422),PAPER)
		c._box(v(0.,y-.118,FRONT+.068),v(BAY-.023,.081,.291),trim)
	for j in 32:c._box(v(.448*(j-15.5),h+.061,FRONT+.072),v(.21,.205,.278),PAPER)
	for s in [-1.,1.]:
		# Three-point canopy braces beside the display glazing.
		for x in [1.583,6.71]:
			c._beam(v(x*s,3.26,FRONT),v(x*s,2.828,12.476),.047,trim)
			c._beam(v(x*s,2.828,12.476),v(x*s,2.692,FRONT),.034,trim)
		if i==2:
			c._box(v(s*4.148,3.102,11.713),v(5.47,.159,1.523),trim)
			c._emit("b",v(s*4.148,3.033,12.498),v(5.494,.067,.087),accent,Basis.IDENTITY,"light")
			c._solid(v(s*4.148,3.102,11.713),v(5.47,.159,1.523),false)
			continue
		var slope:=Basis(X,.318)
		var center:=v(4.151*s,3.093,11.692)
		c._slope(center,v(5.472,.088,1.579),slope)
		for j in 15:
			var panel:=center+X*(j-7)*.3646
			var shade:=PAPER if j%2==1 and i==1 else ("296862" if i==0 and j%2==1 else trim)
			c._emit("b",panel,v(.365,.063,1.579),shade,slope,"fabric")
			c._box(panel+v(0.,-.331,.737),v(.365,.234,.068),shade)
			c._box(panel+v(0.,-.382,.778),v(.365,.026,.019),BRASS)
			if i==1:c._beam(panel+v(0.,-.407,.702),panel+v(0.,-.407,.768),.365,shade)

func frontage():
	var y:float=[4.09,4.125,4.318][i]
	var board:=v(0.,y,FRONT+.191)
	var sign_w:float=[10.9,10.4,11.27][i]
	var sign_h:float=[1.069,1.136,1.349][i]
	c._box(board,v(sign_w,sign_h,.19),trim)
	for s in [-1.,1.]:
		c._box(board+X*s*(sign_w*.5-.078)+Z*.105,v(.04,sign_h-.138,.046),accent)
		c._box(board+U*s*(sign_h*.5-.079)+Z*.105,v(sign_w-.139,.043,.046),accent)
		var seal:Vector3=board+X*s*(sign_w*.5-.71)+Z*.13
		if i==1:
			c._beam(seal,seal+Z*.042,.638,"ff9c1d","round")
			for j in 7:
				var b:=Basis(Z,TAU*j/7.)
				c._box(seal+b.y*.155+Z*.06,v(.021,.283,.023),PAPER,b)
			c._box(seal+v(.144,.312,.047),v(.318,.103,.083),"539961",Basis(Z,.25))
		elif i==0:
			for d in [-1.,1.]:
				var b:=Basis(Z,d*.19)
				c._box(seal+X*d*.186,v(.373,.492,.036),accent,b)
				c._box(seal+X*d*.173+Z*.026+U*.049,v(.354,.463,.022),PAPER,b)
		else:
			for k in 3:c._beam(seal+Z*.035*k,seal+Z*(.035*k+.038),[.852,.656,.295][k],[accent,"141322","fcb347"][k],"round")
	c._sign(board+Z*.153,NAMES[i],[.938,.832,.898][i],PAPER)
	c._sign(v(0.,h+.643,FRONT+.025),["EST.   1923","BREAD    •    CAKES    •    PASTRIES","BUY    •    SELL    •    TRADE"][i],.267,PAPER if i!=1 else trim)
	c._sign(v(0.,3.053,10.056),str(118+14*i),.269,accent)
	if i==0:
		# Individual hood moulds, dark sash frames and pane reflections.
		for j in 6:
			var p:=v((j-2.5)*2.197,5.917,FRONT+.074)
			c._box(p,v(1.58,1.941,.171),PAPER)
			c._box(p+Z*.083,v(1.425,1.831,.097),trim)
			c._box(p+Z*.139,v(1.276,1.728,.032),"3c555e" if j%2 else "415369")
			for s in [-1.,1.]:
				c._box(p+Z*.19+U*.967*s,v(1.782,.147,.255),PAPER)
				c._box(p+Z*.174+X*.217*s,v(.044,1.777,.039),trim)
			c._box(p+Z*.185,v(1.328,.075,.054),PAPER)
			c._box(p+v(0.,1.068,.137),v(1.935,.09,.333),PAPER)
		for x in [-6.92,6.92]:
			c._box(v(x,5.429,FRONT+.121),v(.532,3.62,.257),"7c4839")
			for y2 in [4.795,6.941]:c._box(v(x,y2,FRONT+.184),v(.59,.185,.292),PAPER)
	elif i==1:
		for j in 3:
			var w:=7.2-j*1.27
			var beam:=v(0.,h+1.086+j*.182,FRONT-.092)
			r.wall(beam,v(w,.191,.208),face,"plaster")
			c._box(beam+Z*.083+U*.063,v(w+.197,.078,.32),PAPER)
			c._anchor(beam+U*.092)
	else:
		# Streamlined sign bands and a pair of fluted piers.
		for s in [-1.,1.]:
			var axis:=v(s*6.463,4.8,FRONT+.116)
			for j in 5:
				var top:=axis+X*(j-2)*.199
				c._box(top,v(.161,3.078-.3*abs(j-2),.272),PAPER)
				c._box(top+Z*.144,v(.055,2.942-.3*abs(j-2),.039),BRASS)
			for y2 in [5.64,5.89]:c._box(v(s*4.12,y2,FRONT+.084),v(3.513,.081,.142),PAPER)
	# Planters sit between the posts, away from the public door swing.
	for s in [-1.,1.]:
		var p:=v(s*5.48,.07,11.68)
		c._cyl(p+U*.318,.642,.604,"b3623f")
		c._cyl(p+U*.606,.774,.118,"e19866")
		c._cyl(p+U*.664,.681,.043,"603c32")
		c._round_solid(p+U*.319,.719,.653)
		for j in 8:
			var d:=Basis(U,2.399*j)
			c._emit("bloom",p+d.z*.201+U*.889,v(.27,.677,.218),["688752","82ab55","3f8064"][j%3],d*Basis(X,.66))
			c._sphere(p+d.z*.281+U*(1.032+.081*(j%3)),v(.174,.161,.163),["ff6059","f7c940","fff1cc"][j%3])

func lights():
	# A second ceiling under the bookshop attic, lit by milk-glass globes.
	var height:=minf(h,4.426)
	if h>5.8:r.box(v(0.,height,0.),v(BAY-.26,.121,20.801),PAPER,false,0.,"plaster")
	for z in [-7.62,-3.62,.29,4.49,8.363]:
		r.box(v(0.,height-.156,z),v(BAY-.258,.234,.161),trim,false,0.,"oak")
		for x in [-4.813,0.,4.813]:
			var p:=v(x,3.26,z)
			r.beam(p,v(x,height-.186,z),.031,BLACK)
			r.cyl(p+U*.202,.239,.119,BRASS)
			r.piece("s",p,v(.438,.429,.438),"ffe2a3",Basis.IDENTITY,"warm")
			r.cyl(p-U*.224,.164,.056,BRASS)
			r.light(p-U*.262,["ffdc9f","ffe5ba","ffdad6"][i],2.76,6.6)
	for s in [-1.,1.]:
		var at:=v(4.224*s,.14,BACK+.277)
		r.box(at+U*1.685,v(5.39,3.593,.148),trim,false,0.,"oak")
		r.box(at+U*3.243+Z*.09,v(5.389,.045,.059),accent)
		r.label(at+U*2.871+Z*.091,[["STAFF PICKS","LOCAL HISTORY"],["BAKED TODAY","LUNCH MENU"],["LISTEN HERE","USED VINYL"]][i][int(s>0.)],.431,PAPER)
	for edge in [-1.,1.]:
		r.label(v(0.,2.87,9.782 if edge<0 else BACK+.279),"EXIT",.224,"fff5c6",PI if edge<0 else 0.)
		r.box(v(0.,2.87,9.812 if edge<0 else BACK+.249),v(.768,.33,.049),"b9293e")
	# Street displays have a low plinth and stepped risers behind the glass.
	for s in [-1.,1.]:
		var p:=v(4.174*s,.03,10.139)
		r.box(p+U*.362,v(4.933,.689,.928),trim,true,0.,"oak")
		r.box(p+U*.706,v(5.046,.081,1.011),accent,false,0.,"oak")
		r.box(p+U*.825-Z*.203,v(4.868,.204,.441),PAPER,false,0.,"oak")

func stop(title:String,x:float,z:float,look:Vector3)->Vector3:
	r.room(title,ground(x,z),look)
	return ground(x,z)

func framed(at:Vector3,angle:float,plate:String,hue:String,width:float):
	var b:=Basis(U,angle)
	r.piece("b",at,v(width*1.072,width*.792,.091),OAK,b,"oak")
	r.piece("b",at+b.z*.057,v(width*1.04,width*.759,.036),PAPER,b,"plain")
	r.piece("litho",at+b.z*.087,v(width,width*.706,.026),hue,b,plate)

func till(at:Vector3):
	r.box(at+U*.069,v(.633,.144,.492),BLACK,false,0.,"steel")
	r.box(at+U*.203,v(.555,.143,.456),trim)
	r.box(at+v(0.,.313,-.161),v(.521,.28,.171),BLACK)
	r.box(at+v(0.,.332,-.067),v(.421,.137,.036),"7eb39d")
	r.label(at+v(0.,.324,-.036),["$ 12.95","$  3.50","$ 15.00"][i],.084,"162a31")
	for j in 6:
		for k in 2:r.cyl(at+v((j-2.5)*.078,.286,.048+k*.118),.051,.049,PAPER)

func counter(at:Vector3,span:float):
	r.contact(at,span,.91,Basis.IDENTITY)
	r.box(at+U*.542,v(span,1.032,.919),trim,true,0.,"oak")
	for d in [-1.,1.]:
		r.box(at+U*.178+d*Z*.455,v(span,.094,.068),accent)
		r.box(at+U*.933+d*Z*.455,v(span,.036,.063),accent)
	r.box(at+U*1.074,v(span+.125,.097,1.063),HONEY,false,0.,"oak")
	r.box(at+U*1.139,v(span+.114,.043,1.054),PAPER)

func hardcover(at:Vector3,angle:float,k:int,s:=1.):
	var b:=Basis(U,angle)
	var hue:String=SWATCHES[k%8]
	r.piece("b",at+b.y*.232*s,v(.34,.468,.092)*s,hue,b,"fabric")
	r.piece("b",at+b.y*.232*s+b.x*.011*s,v(.329,.444,.068)*s,PAPER,b,"plain")
	r.piece("litho",at+(b.y*.236+b.z*.05)*s,v(.286,.23,.012)*s,hue,b,["plain","oak","tile","rug","plaster","fabric"][k%6])
	for j in 2:r.piece("b",at+(b.y*(.416-.021*j)+b.z*.052)*s,v(.241-j*.106,.013,.009)*s,PAPER,b,"plain")

func bookshop():
	# The street window alternates books propped open with small stacks.
	for s in [-1.,1.]:
		for j in 8:
			var p:=v(s*4.174+(j-3.5)*.576,.966,9.948)
			hardcover(p,(j%3-1)*.196,j+int(s)*3+8,1.38)
			for k in (j%3+1):r.prop("book",p+v(0.,-.187+.067*k,.402),.18*sin(j+k),SWATCHES[(j+k)%8])
		for j in 9:
			var z:float=(j-4)*1.537
			r.prop("shelf",ground(s*6.743,z),-Q*s,OAK,SWATCHES[(j+5)%8])
		for j in 3:
			var z:=4.64-j*4.606
			var p:=v(s*6.958,2.522,z)
			r.box(p,v(3.816,.51,.134),trim,false,-Q*s,"oak")
			r.label(p-X*.092*s,[["FICTION","POETRY","TRAVEL"],["CINEMA","ART","HISTORY"]][int(s>0.)][j],.319,PAPER,-Q*s)
		for j in 3:r.prop("shelf",ground(s*4.258+(j-1)*1.535,-9.344),0.,OAK,"54797b")
		# Free-standing shelves with a back aisle and a low display table.
		for j in 3:
			r.prop("shelf",ground(s*3.481+(j-1)*1.513,-2.11),0.,OAK,"967556")
		var p:=ground(s*3.528,2.81)
		r.prop("table",p,0.,HONEY,BRASS)
		for j in 4:
			hardcover(p+v((j-1.5)*.424,.79,-.228),.1,j+int(s)+3)
			for k in 3:r.prop("book",p+v((j-1.5)*.429,.79+.067*k,.154),.07*sin(j+k),SWATCHES[(j+6)%8])
		r.prop("plant",ground(6.415*s,7.506),0.,OAK)
		r.prop("plant",ground(6.38*s,-7.959),0.,OAK)
	counter(ground(-3.64,6.467),3.474)
	till(v(-3.046,1.159,6.516))
	r.prop("lamp",v(-4.896,1.165,6.456),0.,BRASS,trim)
	for j in 3:r.prop("book",v(-4.115,1.159+.081*j,6.451),.231*j,SWATCHES[j])
	r.label(v(-3.64,.586,6.956),"PLAZA    BOOKS",.254,accent)
	r.prop("sofa",ground(3.673,6.119),.19,"bd5340","f5b956")
	r.prop("rug",ground(3.636,7.375),0.,trim,accent)
	r.prop("table",ground(3.713,7.546),0.,OAK,BRASS)
	for j in 3:r.prop("book",v(3.383,.799+.074*j,7.593),.31*j,SWATCHES[6-j])
	r.prop("mug",v(4.145,.791,7.441),0.,"dc512e")
	# The book club reads under a pair of brass lamps at the back.
	for s in [-1.,1.]:
		var at:=ground(3.937*s,-6.441)
		r.prop("rug",at,0.,"a03e36",PAPER)
		r.prop("table",at,0.,HONEY,BRASS)
		r.prop("lamp",at+v(.551,.791,-.067),0.,BRASS,trim)
		r.prop("mug",at+v(.131,.795,.05),0.,"fbce6c")
		r.prop("book",at+v(-.512,.794,.024),.67,"8b3540")
		for d in [-1.,1.]:r.prop("chair",at+Z*.819*d,0. if d<0 else PI,trim,PAPER)
	r.route([ground(0,16.638),ground(0,10.162),
		stop("Book club",0,8.05,v(3.768,1.022,6.93)),stop("Counter",0,6.578,v(-3.748,1.259,6.476)),
		stop("Plaza Books",0,4.796,v(2.916,1.337,-.71)),stop("New fiction",0,1.545,v(-3.491,1.48,-2.168)),
		stop("Staff picks",0,-4.257,v(-3.534,1.38,-8.667)),stop("Reading tables",0,-6.289,v(4.387,1.32,-6.494)),
		ground(0,-9.157),ground(0,-14.126)])

func pastry(at:Vector3,k:int):
	match k%4:
		0: # Loaf with pale cross-cuts
			r.ball(at+U*.121,v(.466,.249,.262),"cb6b2b")
			for j in 3:
				var p:=at+v((j-1)*.106,.217,0.)
				r.piece("s",p,v(.053,.023,.128),"ffcb77",Basis(U,-.506),"plain")
		1: # Sticky bun, frosting and berry
			r.cyl(at+U*.066,.249,.129,"d88740")
			r.ball(at+U*.134,v(.24,.163,.24),PAPER)
			r.ball(at+U*.213,v(.084,.082,.084),"b3253d")
		2: # Braided roll
			for j in 5:r.ball(at+v((j-2)*.065,.078,.023*cos(PI*j)),v(.122,.167,.223),"ed9f48" if j%2 else "d57733")
		3: # Chocolate glaze
			r.ball(at+U*.083,v(.335,.166,.301),"c8662d")
			r.ball(at+U*.133,v(.338,.103,.306),"5f312a")
			r.cyl(at+U*.182,.081,.013,BLACK)

func cake(at:Vector3,k:int):
	var glaze:String=["fff1c9","ffac93","7e4439"][k%3]
	r.cyl(at+U*.027,.856,.052,PAPER)
	r.cyl(at+U*.11,.32,.166,BRASS)
	r.cyl(at+U*.193,.96,.063,PAPER)
	for j in 3:
		r.cyl(at+U*(.29+j*.154),.77,.128,"ad613c")
		r.cyl(at+U*(.366+j*.154),.789,.073,glaze)
	for j in 12:
		var here:=at+Basis(U,j*TAU/12.).z*.297
		r.ball(here+U*.70,v(.145,.125,.146),PAPER)
		r.ball(here+U*.775,v(.076,.094,.072),"d62d38")

func bakery():
	for s in [-1.,1.]:
		for j in 4:cake(v(s*4.174+(j-1.5)*1.133,.966,10.033),j+int(s)+3)
		# A pair of chalk menus and stacks of bread behind the pastry case.
		var back:=v(s*4.185,0.,-9.554)
		r.box(back+U*1.786,v(4.93,1.853,.099),"253839",false,0.,"plaster")
		var menu:Array=[["ORANGE  ROLL      3.50","BERRY  TART         5.25","MORNING  BUN     4.00"],["RYE  &  CHEDDAR     7.00","TOMATO  SOUP          4.00","LEMON  SODA            3.00"]][int(s>0.)]
		for j in 3:r.label(back+U*(2.277-j*.492)+Z*.062,menu[j],.276,PAPER)
		counter(ground(s*4.222,-8.642),4.98)
		for j in 9:
			var p:=v(s*4.218+(j-4)*.508,1.163,-8.652)
			for k in (j%3+1):pastry(p+U*.198*k,0)
		var counter_at:=ground(s*4.192,-4.743)
		counter(counter_at,5.197)
		till(counter_at+v(-s*1.927,1.165,0.))
		for j in 3:
			var p:=counter_at+v(.522*s,1.164+j*.371,0.)
			r.box(p,v(3.553,.043,.795),BRASS,false,0.,"steel")
			for k in 7:pastry(p+v((k-3)*.479,.021,.174),j+1)
		for d in [-1.,1.]:
			r.box(counter_at+v(.522*s+d*1.738,1.722,0.),v(.071,1.141,.791),trim,false,0.,"oak")
		r.box(counter_at+v(.522*s,2.271,0.),v(3.579,.066,.806),trim,true)
		c._solid(counter_at+v(.522*s,1.722,0.),v(3.548,1.143,.785),false)
		r.label(counter_at+v(.521*s,.58,.499),"VALENCIA",.426,accent)
		# Three bistro tables set beside each side wall.
		for j in 3:
			var z:float=6.642-j*3.778
			var p:=ground(s*4.623,z)
			r.prop("table",p,0.,OAK,accent)
			for d in [-1.,1.]:
				r.prop("chair",p+Z*d*.807,PI if d>0 else 0.,trim,PAPER)
				var q:=p+v(.328*d,.793,.061*d)
				r.cyl(q,.409,.021,PAPER)
				pastry(q+U*.017,j)
				r.prop("mug",q+X*d*.336,0.,trim)
			r.cyl(p+U*.948,.093,.342,"709995")
			for k in 3:r.ball(p+U*1.163+Basis(U,k*Q).z*.053,v(.109,.121,.107),"f67544")
			framed(v(s*6.943,2.151,z),-Q*s,["tile","plain","rug"][j],SWATCHES[j+2],2.394)
		r.prop("plant",ground(6.244*s,8.425),0.,trim)
		r.prop("plant",ground(6.342*s,-2.662),0.,trim)
		# Black and white tile border follows the edge of the clear aisle.
		for j in 46:r.box(v(1.27*s,.048,8.935-j*.397),v(.276,.009,.271),trim,false,Q*.5)
	r.route([ground(0.,16.639),ground(0.,10.619),stop("Window cakes",0.,8.524,v(4.34,1.154,10.084)),
		stop("Bistro",0.,6.497,v(-4.226,1.18,5.839)),stop("Bakery",0.,1.114,v(2.174,1.54,-5.37)),
		stop("Pastries",0.,-2.165,v(-4.792,1.507,-4.539)),stop("Behind the counter",0.,-6.52,v(4.205,1.501,-8.847)),ground(0.,-8.89),ground(0.,-14.17)])

func vinyl(at:Vector3,yaw:float,dia:float,index:int):
	var b:=Basis(U,yaw)
	r.beam(at,at+b.z*.036,dia,BLACK)
	var hue:String=SWATCHES[index%8]
	r.beam(at+b.z*.035,at+b.z*.051,dia*.389,hue)
	r.beam(at+b.z*.046,at+b.z*.057,dia*.082,BLACK)
	for side in [-1.,1.]:
		var q:Vector3=at+b.z*.019+b.y*dia*.168*side
		r.beam(q+b.x*dia*.274*side,q+b.x*dia*.391*side+b.y*dia*.079*side,.019,"77708b")

func deck(at:Vector3):
	r.box(at+U*.064,v(.872,.123,.716),BLACK)
	r.box(at+U*.125,v(.852,.029,.702),"958c8f",false,0.,"steel")
	r.cyl(at+v(-.088,.157,0.),.611,.043,BLACK)
	r.cyl(at+v(-.088,.189,0.),.193,.034,"ea583b")
	r.cyl(at+v(-.088,.204,0.),.032,.066,PAPER)
	r.cyl(at+v(.336,.218,-.184),.124,.154,trim)
	r.beam(at+v(.336,.294,-.184),at+v(.097,.201,.088),.026,PAPER)
	r.box(at+v(.091,.209,.101),v(.068,.046,.113),BRASS,false,-.76)
	for j in 4:r.cyl(at+v(.311,.152,-.023+j*.086),.052,.049,BLACK)

func speaker(p:Vector3):
	r.box(p+U*.851,v(.832,1.68,.601),OAK,true,0.,"oak")
	r.box(p+U*.851+Z*.3,v(.786,1.627,.048),BLACK)
	for item in [[.419,.575],[1.034,.398],[1.461,.211]]:
		var a:Vector3=p+U*item[0]+Z*.32
		for k in 3:r.beam(a+Z*.028*k,a+Z*(k+1)*.028,item[1]*[1.,.828,.331][k],["878088","161728",BRASS][k])

func bins(p:Vector3,s:int):
	r.contact(p,2.767,1.023,Basis.IDENTITY)
	r.box(p+U*.523,v(2.746,1.024,1.003),HONEY,true,0.,"oak")
	r.box(p+U*.483+Z*.508,v(2.638,.932,.038),trim)
	r.label(p+U*.568+Z*.546,["SOUL","NEW ARRIVALS","JAZZ","ROCK","IMPORTS","LOCAL"][s],.264,PAPER)
	for d in [-1.,1.]:
		r.box(p+v(0.,1.112,d*.492),v(2.769,.171,.07),OAK,false,0.,"oak")
		r.box(p+v(d*1.341,1.13,0.),v(.071,.189,1.029),OAK,false,0.,"oak")
	for k in 6:
		var b:=Basis(X,-.115)
		for j in 17:
			var sleeve:=p+v((k-2.5)*.429,1.243+j*.005,.389-j*.051)
			r.piece("b",sleeve,v(.411,.411,.046),SWATCHES[(j+5*k+s)%8],b,"plain")
			if j==0:r.piece("litho",sleeve+b.z*.025,v(.38,.354,.012),"273246",b,["plain","oak","tile","rug","plaster","fabric"][(s+k)%6])

func records():
	for s in [-1.,1.]:
		for k in 7:
			var p:=v(4.174*s+(k-3)*.655,1.245,10.069)
			r.box(p,v(.652,.639,.097),SWATCHES[k],false,0.,"fabric")
			vinyl(p+Z*.05,0.,.536,k+2)
		for j in 3:
			var z:=5.44-j*3.611
			bins(ground(3.335*s,z),j+int(s>0.)*3)
			var p:=v(6.909*s,2.452,z)
			framed(p,-Q*s,["oak","plaster","rug"][j],"22223f",2.162)
			for k in 4:vinyl(p+v(-.029*s,-1.379,(k-1.5)*.748),-Q*s,.592,j+k)
		r.prop("plant",ground(6.398*s,8.097),0.,trim)
		var p:=ground(4.103*s,-8.452)
		counter(p,3.595)
		for d in [-1.,1.]:
			speaker(p+X*2.234*d)
			deck(p+v(.913*d,1.162,0.))
		for k in 6:r.box(p+v(0.,1.181+.062*k,0.),v(.511,.054,.514),SWATCHES[k],false,k*.047)
	counter(ground(-3.547,-5.116),3.434)
	till(v(-2.578,1.164,-5.017))
	deck(v(-4.496,1.163,-5.053))
	r.label(v(-3.557,.609,-4.607),"SIDE   B",.484,accent)
	r.prop("sofa",ground(4.366,-5.471),-.18,"965ca0","f79159")
	r.prop("rug",ground(4.191,-4.458),0.,trim,accent)
	for k in 5:
		var pos:=v(0.,3.356,6.621-k*3.32)
		for s in [-1.,1.]:
			r.box(pos+X*s*3.193,v(2.269,.05,.06),"f88abd",false,0.,"warm")
			for end in [-1.,1.]:r.beam(pos+X*(s*3.193+end),pos+X*(s*3.193+end)+U*1.871,.019,BLACK)
	r.route([ground(0.,16.75),ground(0.,10.021),
		stop("Record wall",0.,7.645,v(-4.72,1.684,4.493)),stop("Local bands",0.,4.37,v(3.777,1.26,1.813)),
		stop("Listening stations",0.,.318,v(-1.873,1.483,-6.717)),stop("Turntables",0.,-3.414,v(-3.635,1.089,-4.938)),
		stop("Side B",0.,-5.658,v(4.269,1.172,-8.512)),ground(0.,-8.865),ground(0.,-14.19)])

func grove_mural():
	var quad:=QuadMesh.new()
	quad.size=Vector2(18.73,5.85)
	var ink:=ShaderMaterial.new()
	ink.shader=preload("res://world/citrus_label.gdshader")
	ink.set_shader_parameter("patina",c.paint.plain.get_shader_parameter("patina"))
	var wall:=MeshInstance3D.new()
	var p:=v(-W-.023,3.718,.435)
	wall.name="OrchardLabel"
	wall.mesh=quad
	wall.material_override=ink
	wall.transform=c.frame*Transform3D(Basis(U,-Q),p)
	wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wall.visibility_range_end=122.
	c.add_child(wall)
	var label:=p+Z*3.392-X*.022
	c._sign(label+U*1.902,"FRESH   FROM   THE   GROVE",.551,"ffbf51",-Q)
	c._sign(label-U*.087,"VALENCIAS",2.132,PAPER,-Q)
	c._sign(label-U*1.947,"ORANGE     •     CALIFORNIA",.62,"ffbe55",-Q)

