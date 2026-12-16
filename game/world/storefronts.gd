extends RefCounted
## The last pair of one-storey shops on the Plaza approach. Both have an
## independent door, roof and through-glass display. Local +Z faces Chapman.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const WIDTH:=10.94
const FACE:=11.38
const REAR:=-9.88
const FOYER:=1.326
const IVORY:="ffe8c5"
const RED:="b13c36"
const MINT:="4ba799"
const INK:="263842"
const BRASS:="dc9f49"
const OAK:="875137"
const WINE:="732f3d"
const WAX:="efcc94"
const ASH:="65413a"
const TONES:=["bd4633","347677","d89133","512944","718e55","537198"]
var c
var r
var h:float
var ink:String
var paper:String
var oak:String
var soda:bool
var linen

func v(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)
func f(x:float,z:float)->Vector3:return v(x,0.,z)
func stop(title:String,x:float,z:float,tx:float,ty:float,tz:float)->Vector3:
	r.room(title,f(x,z),v(tx,ty,tz))
	return f(x,z)

func build(campus):
	c=campus
	r=c.rooms
	var origin:Transform3D=c.frame
	for i in 2:
		soda=i==1
		ink=RED if soda else "235054"
		paper=IVORY if soda else "f5d59f"
		oak="42887e" if soda else OAK
		h=4.47 if soda else 5.16
		c.frame=origin*Transform3D(Basis.IDENTITY,X*(10.946 if soda else -10.946))
		r.begin("soda" if soda else "antiques",v(-WIDTH,0.,REAR),v(WIDTH,h+.41,FACE))
		linen=preload("res://world/apartment_linen.gd").new(c)
		shell()
		if soda:fountain()
		else:antiques()
		linen.flush()
		r.end()
	c.frame=origin

func shell():
	var col:="ebbc83" if soda else "ac6748"
	var z0:=(FACE+REAR)*.5
	var length:=FACE-REAR
	c._footprint(v(0.,h*.5,z0),v(WIDTH*2.,h+.68,length))
	for d in [-1.,1.]:
		r.wall(v((WIDTH-.093)*d,h*.5,z0),v(.186,h,length-.27),col,"brick")
	service_wall(col)
	r.slab(v(0.,h+.123,z0),v(WIDTH*2.,.246,length),IVORY,"plaster")
	var front:=FACE-.104
	for d in [-1.,1.]:
		for k in 2:
			var x:float=d*(3.738+4.609*k)
			var w:=4.355
			var sill:=.523 if soda else .646
			var head:=3.381
			r.wall(v(x,sill*.5,front),v(w,sill,.207),ink,"plaster")
			r.window(v(x,(sill+head)*.5,front),w,head-sill,0.,ink)
			# Recessed transoms and a continuous brass kick plate.
			for j in 6:
				var offset:float=x+(j-2.5)*w/6.
				c._box(v(offset,3.032,FACE+.009),v(.029,.596,.094),paper)
			c._box(v(x,sill-.033,FACE-.012),v(w+.194,.095,.366),paper)
			c._box(v(x,.138,FACE+.023),v(w,.059,.077),BRASS)
			c._box(v(x,.329,FACE+.013),v(w-.296,.216,.044),oak)
		for x in [1.443,6.0425,10.72725]:
			var pier:float=.235 if x<3. else (.258 if x<8 else .425)
			r.wall(v(d*x,1.689,front),v(pier,3.382,.212),col,"brick")
			c._box(v(d*x,1.729,FACE+.032),v(pier+.092,3.452,.21),paper)
			c._box(v(d*x,3.291,FACE+.067),v(pier+.238,.168,.298),ink)
			c._box(v(d*x,.324,FACE+.046),v(pier+.141,.648,.231),oak)
	r.wall(v(0.,(h+3.38)*.5,front),v(WIDTH*2.,h-3.38,.209),col,"brick")
	r.window(v(0.,3.087,front),2.652,.553,0.,ink)
	r.door(f(0.,front),2.652,2.811,ink,0.,true)
	for d in [-1.,1.]:
		var light:=v(1.45*d,2.269,FACE+.214)
		c._box(light,v(.156,.609,.193),INK)
		c._emit("b",light+Z*.101,v(.118,.469,.063),"ffda8e",Basis.IDENTITY,"light")
		for sign_y in [-1.,1.]:c._box(light+U*.283*sign_y,v(.231,.108,.281),BRASS)
	# Stepped brick cornice, cast-iron brackets and a low traversable roof.
	var parapet:=.737 if soda else 1.023
	r.wall(v(0.,h+.246+parapet*.5,front),v(WIDTH*2.,parapet,.212),col,"brick")
	for d in [-1.,1.]:
		c._box(v((WIDTH-.157)*d,h+.358,z0),v(.291,.295,length),paper)
		c._anchor(v(WIDTH*d,h+.326,REAR))
		c._anchor(v(WIDTH*d,h+parapet,FACE))
	for y in [3.411,h+.167,h+.259+parapet]:
		c._box(v(0.,y,FACE+.094),v(WIDTH*1.999,.134,.431),paper)
	for j in 30:
		c._box(v(-10.502+.724*j,h+.374,FACE+.078),v(.238,.219,.271),paper)
	for j in 3:
		var panel:=v(0.,h+.314+parapet+.187*j,front)
		var extent:float=(7.636 if soda else 11.716)-1.821*j
		r.wall(panel,v(extent,.183,.266),col,"brick")
		c._box(panel+Z*.061+U*.095,v(extent+.143,.067,.348),paper)
	c._anchor(v(0.,h+.886+parapet,FACE))
	for d in [-1.,1.]:
		c._anchor(v(6.22*d,h+.233,REAR))
		var unit:=v(6.748*d,h+.762,-4.953)
		c._box(unit,v(2.443,1.046,2.747),"a69f92")
		c._solid(unit,v(2.443,1.046,2.747),false)
		c._cyl(unit+U*.549,1.693,.086,INK)
		for k in 8:
			c._box(unit+v(.0,.402-.112*k,1.376),v(2.181,.035,.054),"574f56")
			c._box(unit+v(.0,.604,.175*k-.62),v(1.402,.029,.064),"72777b")
	var title:="CITRUS   SODA   FOUNTAIN" if soda else "ORCHARD   ANTIQUE   MALL"
	var board:=v(0.,4.056 if soda else 4.339,FACE+.176)
	c._box(board,v(14.721,1.192 if soda else 1.483,.238),ink)
	var bh:=.527 if soda else .655
	for d in [-1.,1.]:
		c._box(board+Z*.133+U*bh*d,v(14.55,.057,.057),BRASS)
		c._box(board+Z*.131+X*7.264*d,v(.062,bh*2.,.059),BRASS)
		for j in 5:c._emit("s",board+v(7.047*d,.183*j-.362,.145),Vector3.ONE*.087,"ffca69",Basis.IDENTITY,"light")
	c._sign(board+Z*.154,title,.769 if soda else .844,paper)
	c._sign(v(0.,h+parapet+.509,FACE+.036),"EST.   1948" if soda else "VINTAGE    •    ESTATES",.237,ink)
	# Striped awnings retain a clear route over the doors.
	for d in [-1.,1.]:
		shades(d)
		c._solid(v(6.102*d,3.136,FACE+.712),v(8.943,.32,1.419),false)
	# Flooring and low coving. Door apron bridges the curb and lobby.
	r.box(v(0.,.021,z0),v(WIDTH*2.-.29,.039,length-.272),"ebd5bc" if soda else "965e43",false,0.,"tile" if soda else "oak")
	c._box(v(0.,.026,13.036),v(21.888,.097,3.471),"d4ae86")
	for d in [-1.,1.]:
		r.box(v(d*(WIDTH-.213),.102,z0),v(.113,.208,length-.33),oak,false,0.,"oak")
	r.box(v(0.,.106,REAR+.216),v(WIDTH*2.-.313,.219,.113),oak,false,0.,"oak")
	r.prop("rug",f(0.,9.845),0.,ink,paper)
	# Exposed trusses and chain-hung pendant lamps.
	for j in 5:
		var z:float=-7.729+j*4.15
		r.box(v(0.,h-.142,z),v(WIDTH*2.-.235,.284,.263),oak,false,0.,"oak")
		for x in [-7.214,-.018,7.214]:
			var base:=v(x,3.482,z)
			r.beam(base,v(x,h-.161,z),.033,INK)
			r.cyl(base+U*.14,.234,.102,BRASS)
			r.ball(base,v(.562,.422,.561),paper)
			r.box(base-U*.153,v(.331,.096,.322),"ffe5c6",false,0.,"warm")
			r.light(base-U*.341,"fff1bf" if soda else "ffcc94",2.713,6.601)
	# House-painted ceiling bands.
	for d in [-1.,1.]:
		r.box(v(d*10.593,h-.168,z0),v(.349,.387,length-.364),paper,false,0.,"oak")
		r.box(v(d*10.582,h-.397,z0),v(.379,.098,length-.317),ink)

func cash(at:Vector3):
	r.box(at+U*.075,v(.648,.146,.443),INK)
	r.box(at+U*.224,v(.59,.171,.398),BRASS)
	r.box(at+U*.403-Z*.13,v(.483,.297,.143),INK)
	r.box(at+U*.434-Z*.047,v(.375,.157,.044),"9fc47e")
	r.label(at+U*.431-Z*.015,"$  3.75",.096,INK)
	for j in 6:
		for i in 2:r.cyl(at+v(-.221+.089*j,.349,.052+.104*i),.054,.081,IVORY)

func flyer(at:Vector3,angle:float,tag:String,detail:String,col:String):
	var b:=Basis(U,angle)
	r.box(at,v(1.483,1.938,.084),ASH,false,angle,"oak")
	r.box(at+b.z*.052,v(1.373,1.826,.032),col,false,angle,"fabric")
	r.label(at+b.z*.091+U*.638,tag,.207,IVORY,angle)
	r.label(at+b.z*.091-U*.613,detail,.123,WAX,angle)
	r.beam(at+b.z*.068,at+b.z*.121,.846,BRASS)
	r.beam(at+b.z*.131,at+b.z*.162,.684,paper)
	for j in 6:
		var radial:=b*Basis(Z,j*PI/3.)
		r.piece("b",at+b.z*.181+radial.y*.189,v(.159,.217,.042),RED if j%2==1 else BRASS,radial,"plain")

func partition(x1:float,x2:float,z:float,col:String):
	r.box(v((x1+x2)*.5,h*.5,z),v(x2-x1,h,.137),col,true,0.,"plaster")
	r.box(v((x1+x2)*.5,.166,z),v(x2-x1,.325,.186),ASH,false,0.,"oak")
	r.box(v((x1+x2)*.5,2.825,z),v(x2-x1,.162,.198),oak,false,0.,"oak")

func service(x:float,z:float,col:String):
	r.box(v(x,(h+2.52)*.5,z),v(2.118,h-2.52,.137),col,true,0.,"plaster")
	r.door(f(x,z),2.118,2.52,oak,0.,false,false)

func clock_face(at:Vector3,angle:float,s:float,minutes:float):
	var b:=Basis(U,angle)
	r.beam(at,at+b.z*.087*s,.941*s,ASH)
	r.beam(at+b.z*.084*s,at+b.z*.106*s,.875*s,BRASS)
	r.beam(at+b.z*.106*s,at+b.z*.131*s,.791*s,IVORY)
	var face:=at+b.z*.14*s
	for j in 12:
		var radial:=b*Basis(Z,j*TAU/12.)
		r.piece("b",face+radial.y*.349*s,v(.027,.069,.022)*s,INK,radial,"plain")
	r.beam(face,face+b*Basis(Z,minutes/12.-2.1).y*.215*s,.044*s,INK)
	r.beam(face,face+b*Basis(Z,minutes).y*.296*s,.036*s,INK)
	r.beam(face,face+b.z*.027*s,.076*s,RED)

func tall_clock(point:Vector3,yaw:float,k:int):
	var b:=Basis(U,yaw)
	var col:String=[OAK,ASH,WINE][k%3]
	r.box(point+U*1.263,v(.839,2.526,.43),col,true,yaw,"oak")
	r.box(point+U*1.14+b.z*.224,v(.609,1.271,.067),"302835",false,yaw)
	r.beam(point+U*1.729+b.z*.278,point+U*.736+b.z*.278,.041,BRASS)
	r.beam(point+U*.756+b.z*.272,point+U*.756+b.z*.324,.282,BRASS)
	for d in [-1.,1.]:
		r.box(point+U*1.131+b.x*.339*d+b.z*.263,v(.067,1.312,.083),BRASS,false,yaw)
		r.box(point+U*(1.269+d*1.084),v(.991,.182,.581),col,false,yaw,"oak")
	r.beam(point+U*2.341-b.z*.218,point+U*2.341+b.z*.211,1.004,col)
	clock_face(point+U*2.281+b.z*.228,yaw,.975,k*.91)
	r.label(point+U*.407+b.z*.239,"$  %d"%(198+k*20),.102,IVORY,yaw)

func radio(point:Vector3,yaw:float,col:String):
	var b:=Basis(U,yaw)
	r.box(point+U*.226,v(.746,.443,.368),col,false,yaw,"oak")
	r.box(point+U*.262+b.z*.191,v(.613,.291,.061),INK,false,yaw)
	for j in 6:
		r.box(point+U*(.151+.041*j)+b.z*.227-b.x*.093,v(.329,.022,.017),WAX,false,yaw)
	r.box(point+U*.299+b.z*.224+b.x*.197,v(.159,.086,.03),BRASS,false,yaw)
	for d in [-1.,1.]:
		var at:Vector3=point+U*.176+b.z*.211+b.x*(.201+d*.062)
		r.beam(at,at+b.z*.053,.075,IVORY)
	r.beam(point-b.x*.236+U*.402,point-b.x*.362+U*.663,.019,INK)

func records(center:Vector3):
	r.box(center+U*.646,v(1.918,.461,.943),OAK,false,0.,"oak")
	r.box(center+U*.885,v(1.838,.028,.839),INK)
	c._solid(center+U*.471,v(1.917,.927,.934),false)
	for i in 3:
		for j in 11:
			var q:=center+v((i-1)*.588,.988,-.357+j*.061)
			r.piece("b",q,v(.514,.403,.055),TONES[(i*7+j)%6],Basis(X,.36),"fabric")
			if j!=10:continue
			r.beam(q+U*.057+Z*.057,q+U*.057+Z*.089,.224,INK)
			r.beam(q+U*.057+Z*.088,q+U*.057+Z*.099,.081,BRASS)
		r.label(center+v((i-1)*.589,.681,.482),["JAZZ","SOUL","ROCK"][i],.105,IVORY)
	for d in [-1.,1.]:
		for j in [-1.,1.]:r.box(center+v(.797*d,.227,.378*j),v(.089,.446,.089),ASH)

func dealer(at:Vector3,title:String,n:int):
	r.box(at,v(2.881,.691,.127),ink)
	r.label(at+Z*.082-U*.111,title,.211,paper)
	r.label(at+Z*.084+U*.164,"DEALER  %02d"%n,.126,BRASS)
	for d in [-1.,1.]:r.beam(at+X*1.128*d,at+X*1.128*d+U*(h-at.y),.024,INK)

func antiques():
	old_stock()
	instrument_shop()
	for i in 4:
		var x:float=[-8.445,-3.74,3.74,8.445][i]
		var panel:=v(x,1.39,5.614)
		r.box(panel,v(2.923,1.926,.079),WINE if i%2 else ink)
		for j in 2:
			gilt(panel+v((j-.5)*1.39,.021,-.065),.945,(i+j*2)%5,.052*sin(i+j),PI)
	# Independent booths leave two open cross-aisles along the building.
	for j in 3:
		var z:float=7.684-4.849*j
		for d in [-1.,1.]:
			var x:float=d*6.109
			r.box(v(x,.05,z),v(8.11,.017,3.89),["784534","713d45","405759"][(j+(1 if d>0 else 0))%3],false,0.,"rug")
			r.box(v(x,.065,z+1.882),v(8.06,.023,.045),WAX)
			for k in 2:
				r.box(v((3.74+4.705*k)*d,1.292,z-1.956),v(3.211,2.59,.157),oak,true,0.,"oak")
				r.box(v((3.74+4.705*k)*d,2.596,z-1.956),v(3.317,.132,.276),WAX)
	# The clock collector is missing a minute hand every other week.
	dealer(v(-6.168,3.183,7.198),"THE TIMEKEEPER",3)
	for i in 5:
		if i==1:continue
		if i==2:orphan(f(-7.631,6.498))
		else:tall_clock(f(-9.432+1.641*i,6.314+.304*absf(cos(i*2.478))),.403*sin(i*2.286),i)
	for j in 3:
		var z:float=7.11+j*1.201
		clock_face(v(-10.718,1.787,z),PI*.5,.94,2.191*j)
	r.prop("table",f(-5.947,10.084),PI,OAK,WAX)
	radio(v(-6.412,.782,10.081),PI,WINE)
	radio(v(-5.544,.782,10.081),PI,ink)
	r.prop("plant",f(-9.798,10.344),0.,OAK)
	r.prop("lamp",f(-2.511,9.986),0.,OAK,BRASS)
	# A jewelry counter with a vintage till.
	r.prop("counter",f(3.165,7.45),0.,ink,IVORY)
	r.prop("counter",f(4.767,7.45),0.,ink,IVORY)
	cash(v(3.316,.945,7.458))

	r.prop("chair",f(4.453,6.516),0.,OAK,IVORY)
	r.prop("shelf",f(7.947,6.127),0.,OAK,WAX)
	r.prop("shelf",f(9.416,6.127),0.,OAK,WAX)
	dealer(v(8.307,3.181,8.376),"SIGNED EDITIONS",11)
	linen.sofa(f(7.645,9.981),PI,"63826a",WAX,1,.212)
	r.prop("lamp",f(9.287,10.165),0.,ASH,BRASS)
	r.prop("cabinet",f(10.214,8.22),-PI*.5,OAK)
	# Half-height dividers flank a through passage. Price cards face the aisle.
	dealer(v(-6.987,3.176,2.048),"NEEDLE DROP",21)
	for i in 2:records(f(-3.657-4.71*i,3.894))
	r.prop("table",f(-8.334,1.674),0.,OAK,WAX)
	r.prop("desk",f(-4.047,1.674),0.,ASH,BRASS)
	radio(v(-8.838,.784,1.676),0.,ink)
	radio(v(-7.919,.784,1.676),0.,RED)
	radio(v(-4.228,.782,1.658),0.,OAK)
	gilt(v(-3.744,1.715,1.003),.832,2,-.082)
	for j in 3:
		var q:=v(-9.234+j*.893,1.71,.977)
		r.box(q,v(.839,.834,.087),TONES[j])
		r.beam(q+Z*.037,q+Z*.105,.745,INK)
		r.beam(q+Z*.102,q+Z*.109,.146,BRASS)
	dealer(v(6.373,3.171,1.993),"ORANGE RANCH",42)
	linen.sofa(f(8.131,1.698),0.,WINE,BRASS,3,.164)
	r.prop("rug",f(8.101,3.234),0.,ink,IVORY)
	r.prop("lamp",f(9.813,1.398),0.,ASH,IVORY)
	r.prop("chair",f(9.417,4.276),-2.319,OAK)
	r.prop("cabinet",f(2.724,1.634),0.,OAK)
	r.prop("plant",f(4.994,1.772),0.,ink)
	# Back booth, framing and restoration rooms. Broken clocks wait here.
	for i in 2:
		r.prop("shelf",f(-9.079+1.491*i,-3.52),0.,ASH,BRASS)
		r.prop("cabinet",f(9.167-1.497*i,-3.456),0.,OAK,WAX)
	dealer(v(-7.944,3.218,-2.521),"LOCAL HISTORY",58)
	dealer(v(7.844,3.218,-2.532),"CABINETRY",64)
	r.prop("desk",f(-3.703,-2.521),0.,OAK,WAX)
	r.prop("book",v(-4.213,.784,-2.53),-.273,ink)
	r.prop("mug",v(-3.23,.784,-2.618),0.,RED)
	r.prop("table",f(3.42,-2.53),0.,OAK,BRASS)
	for j in 3:r.prop("book",v(3.097,.788+.049*j,-2.436),.077*j,WINE)
	tall_clock(f(4.913,-3.32),0.,6)
	for j in 3:
		var z:float=-3.016+j*3.413
		if j==0:gilt(v(-10.691,1.659,z),1.214,0,.039,PI*.5)
		gilt(v(10.687,1.793,z),1.286-j*.131,4-j,.072*sin(j),-PI*.5)
	partition(-10.772,-6.932,-5.636,ink)
	service(-5.873,-5.636,ink)
	partition(-4.814,10.771,-5.636,ink)
	r.label(v(-5.872,2.966,-5.517),"RESTORATION    /    REPAIRS",.241,IVORY)
	# Rear return passage between the booth dividers and restoration room.
	for j in 4:
		var x:float=-4.011+j*3.532
		flyer(v(x,1.611,-5.514),0.,["POSTERS","CITRUS","ORANGE","RAIL"][j],"LOCAL PRINTS",TONES[j])
	for j in 5:
		var x:float=-8.897+j*4.19
		if j==0 or j==4:
			r.prop("shelf",f(x,-9.153),0.,OAK,WAX)
		else:
			r.prop("desk",f(x,-8.984),0.,OAK)
			r.prop("chair",f(x+.236,-7.976),PI,ink)
			clock_face(v(x,2.019,-9.66),0.,1.093,j*1.278)
			radio(v(x-.372,.784,-8.964),.153,TONES[j])

	for d in [-1.,1.]:
		for j in 3:r.box(v(9.757*d,.307+.551*j,-7.236),v(1.042,.552,.827),OAK,true,0.,"oak")
	r.route([f(0.,16.876),f(0.,10.424),f(0.,8.709),stop("Clock booth",-6.038,8.709,-6.33,1.614,6.281),
		stop("Vinyl",-6.038,3.37,-8.243,1.067,2.502),stop("Record sale",-6.038,1.851,-8.372,.986,2.73),f(-6.038,-.415),
		stop("History",-6.038,-2.099,-8.241,1.116,-3.417),f(-6.038,-4.81),
		stop("Clock repair",-5.873,-7.16,-4.198,1.349,-8.854),f(-5.873,-4.821),
		f(6.007,-4.821),stop("Cabinet booth",6.007,-1.499,8.317,1.145,-3.261),f(6.007,3.002),
		stop("Gramophone",6.007,3.867,3.438,.591,3.573),stop("Vintage den",7.444,3.404,8.114,1.107,1.679),f(6.007,3.002),f(6.007,8.632),
		stop("Books",7.629,8.443,8.131,1.226,6.414),f(6.007,8.671),
		stop("Appraisal",2.164,8.671,3.863,.968,7.427),f(0.,8.671),f(0.,16.876)])

func float_glass(at:Vector3,col:String):
	r.cyl(at+U*.008,.141,.022,INK)
	r.cyl(at+U*.069,.042,.114,IVORY)
	r.cyl(at+U*.227,.146,.227,col)
	r.cyl(at+U*.342,.167,.034,IVORY)
	r.ball(at+U*.364,v(.156,.144,.156),WAX)
	r.ball(at+U*.426-X*.026,Vector3.ONE*.052,RED)
	r.beam(at+U*.344,at+U*.521+X*.083,.019,RED)

func stool(at:Vector3):
	r.cyl(at+U*.07,.474,.089,INK)
	r.cyl(at+U*.351,.112,.601,"9ea1a3")
	r.cyl(at+U*.276,.304,.039,INK)
	r.cyl(at+U*.595,.598,.104,IVORY)
	r.cyl(at+U*.691,.594,.152,RED)
	r.cyl(at+U*.74,.604,.027,"dc7360")
	c._round_solid(at+U*.359,.545,.727,false)

func diner_booth(x:float,z:float,k:int):
	for d in [-1.,1.]:fountain_seat(x,z,d,RED if k%2==0 else MINT)
	r.prop("table",f(x,z),0.,IVORY,MINT)
	float_glass(v(x-.587,.785,z+.134),"e18c87")
	float_glass(v(x+.344,.785,z-.238),"965952")
	r.cyl(v(x+.601,.805,z+.061),.346,.044,IVORY)
	r.cyl(v(x+.601,.852,z+.061),.304,.055,WAX)
	r.cyl(v(x+.601,.917,z+.061),.236,.071,RED)
	r.cyl(v(x+.601,.973,z+.061),.244,.062,"b47539")
	# Small chrome tabletop jukebox.
	r.box(v(x-.109,1.064,z),v(.387,.571,.168),INK)
	r.box(v(x-.108,1.086,z+.084),v(.319,.403,.035),"dba973")
	for j in 4:r.box(v(x-.218+j*.073,1.068,z+.113),v(.056,.281,.034),IVORY if j%2 else MINT)
	r.label(v(x-.116,1.274,z+.121),"25¢",.072,RED)
	if k%2==0:
		var mat:=v(x-.597,.793,z-.237)
		r.cyl(mat,.343,.027,INK)
		r.cyl(mat+U*.027,.314,.039,IVORY)
		for i in 4:r.ball(mat+v(cos(i*1.903)*.087,.084,sin(i*2.222)*.079),v(.063,.044,.069),OAK)
	else:
		r.box(v(x-.582,.897,z-.235),v(.186,.228,.259),INK)
		r.box(v(x-.582,1.01,z-.235),v(.099,.131,.175),IVORY)
		r.cyl(v(x-.791,.891,z-.212),.114,.213,RED)
		r.cyl(v(x-.791,1.026,z-.212),.067,.063,IVORY)

func jukebox(at:Vector3):
	r.box(at+U*.815,v(1.529,1.612,.893),RED,true)
	r.beam(at+v(0.,1.592,-.437),at+v(0.,1.592,.437),1.51,RED)
	r.box(at+U*.723+Z*.44,v(1.133,1.096,.089),INK)
	for j in 8:r.box(at+v(-.487+j*.139,.728,.504),v(.046,.98,.055),BRASS)
	for d in [-1.,1.]:
		r.box(at+v(.642*d,.866,.463),v(.141,1.421,.114),"ffd272",false,0.,"warm")
	for j in 12:
		var a:=j*PI/12.
		var b:=(j+1)*PI/12.
		r.beam(at+v(.645*cos(a),1.574+.645*sin(a),.468),at+v(.645*cos(b),1.574+.645*sin(b),.468),.134,BRASS)
	r.beam(at+v(0.,1.717,.432),at+v(0.,1.717,.484),.862,MINT)
	r.beam(at+v(0.,1.717,.474),at+v(0.,1.717,.521),.686,INK)
	r.beam(at+v(0.,1.717,.516),at+v(0.,1.717,.544),.254,RED)
	r.box(at+v(0.,1.376,.537),v(1.061,.193,.138),IVORY)
	r.label(at+v(0.,1.377,.617),"HITS   45",.137,RED)
	r.light(at+v(0.,1.736,.971),"ff9033",.947,2.438)

func counter():
	# Continuous chrome bar. Customer and server aisles both connect to
	# the kitchen and southwestern corner. No chairs in the middle gap.
	for j in 7:
		var z:float=6.989-1.6*j
		r.prop("counter",f(-3.682,z),PI*.5,MINT,IVORY)
		r.box(v(-3.299,.484,z),v(.062,.781,1.602),MINT,false,0.,"steel")
		r.box(v(-3.284,.847,z),v(.138,.067,1.587),RED)
		r.box(v(-3.281,.11,z),v(.14,.061,1.595),INK)
		if j!=3:stool(f(-2.371,z))
		if j in [0,2,4]:float_glass(v(-3.525,.941,z),"e8925d" if j%3==0 else "a76b4e")
		if j==2 or j==5:
			r.box(v(-3.782,1.146,z-.411),v(.264,.431,.239),INK)
			r.box(v(-3.644,1.171,z-.411),v(.029,.31,.188),IVORY)
	r.prop("counter",f(-4.867,7.464),0.,MINT,IVORY)
	r.prop("counter",f(-6.481,7.464),0.,MINT,IVORY)
	cash(v(-5.172,.947,7.438))
	# Malt taps, syrup pumps, checker strips, pie plates and the back bar.
	for j in 6:
		var z:float=5.484-j*1.601
		r.prop("counter",f(-9.891,z),PI*.5,MINT,IVORY)
		r.box(v(-10.514,1.616,z),v(.123,1.421,1.623),IVORY,false,0.,"tile")
		r.box(v(-10.372,2.363,z),v(.493,.094,1.616),INK)
		for k in 4:
			var q:=v(-10.284,2.412,z+.403*k-.595)
			r.cyl(q+U*.165,.201,.326,TONES[(j+k)%6])
			r.cyl(q+U*.359,.217,.059,BRASS)
			r.cyl(q+U*.168,.205,.129,IVORY)
		if j==1 or j==3:
			for k in 3:
				var at:=v(-9.931,.946,z-.524+k*.541)
				r.cyl(at+U*.253,.287,.501,[RED,MINT,BRASS][k])
				r.beam(at+U*.409,at+U*.409+X*.221,.069,INK)
				r.cyl(at+U*.509,.313,.061,IVORY)
				r.cyl(at+U*.577,.052,.159,INK)
		else:
			for k in 3:
				var q:=v(-9.888,.946,z-.517+.473*k)
				r.cyl(q+U*.061,.381,.128,WAX)
				r.cyl(q+U*.158,.331,.074,RED)
				r.ball(q+U*.207,v(.302,.117,.321),IVORY)
	# Long chrome soda-fountain sign.
	r.box(v(-10.647,3.371,1.576),v(.11,.828,8.276),RED)
	r.label(v(-10.559,3.37,1.576),"S H A K E S    •    P I E    •    M A L T S",.339,IVORY,PI*.5)
	r.light(v(-8.647,2.317,3.279),"ffd99d",1.111,4.01)
	r.light(v(-8.647,2.317,-1.181),"ffd99d",1.111,4.01)

func fountain():
	counter_life()
	pantry()
	# Continuous checker border around a terrazzo-style center aisle.
	for d in [-1.,1.]:
		r.box(v(d*1.111,.05,2.891),v(.087,.017,15.534),RED)
		for k in 45:
			r.box(v(d*1.338,.054,10.518-.346*k),v(.332,.017,.342),INK if k%2==1 else IVORY)
	# Kitchen threshold at the end of the aisle. Order window between doors.
	partition(-10.756,-7.186,-5.044,"edd4ae")
	service(-6.127,-5.044,IVORY)
	partition(-5.068,-2.891,-5.044,"edd4ae")
	partition(2.891,5.068,-5.044,"edd4ae")
	service(6.127,-5.044,IVORY)
	partition(7.186,10.761,-5.044,"edd4ae")
	r.box(v(0.,.584,-5.044),v(5.782,1.169,.159),MINT,true)
	r.box(v(0.,3.452,-5.044),v(5.782,h-2.434,.158),MINT,true)
	r.box(v(0.,1.196,-5.044),v(6.027,.167,.738),IVORY,true,0.,"tile")
	r.label(v(0.,2.981,-4.953),"P I C K   U P   •   H E R E",.36,IVORY)
	r.label(v(-6.127,2.926,-4.941),"KITCHEN",.216,INK)
	r.label(v(6.127,2.926,-4.941),"PANTRY",.216,INK)
	for j in 7:
		var at:=v(-2.228+.678*j,1.273,-5.045)
		r.cyl(at+U*.032,.373,.061,IVORY)
		if j%2==0:float_glass(at+U*.068,"a6653a")
	counter()
	for j in 4:diner_booth(8.721,8.992-3.962*j,j)
	for j in 2:diner_booth(3.784,8.92-6.986*j,1+j)
	for i in 4:
		var q:=v(10.682,2.212,8.831-3.935*i)
		flyer(q,-PI*.5,["FLOATS","LIMES","SUNDAE","CHERRY"][i],["ROOT BEER","FRESH","EXTRA FUDGE","IN SEASON"][i],TONES[i])
	clock_face(v(10.662,2.843,3.121),-PI*.5,1.023,2.171)
	jukebox(f(4.016,-4.282))
	r.prop("plant",f(2.684,-4.16),0.,MINT)
	r.prop("plant",f(-9.973,10.377),0.,MINT)
	linen.sofa(f(-8.233,10.306),PI,RED,IVORY,2)
	linen.sofa(f(-9.981,7.949),PI*.5,MINT,IVORY,0)
	r.prop("rug",f(-8.232,8.875),0.,RED,WAX)
	r.prop("plant",f(-2.215,10.441),0.,MINT)
	# Storage shelves in the back are dominated by pharmacy bottles, a nod
	# to the plaza's former drugstore.
	for x in [-9.113,-7.422,7.321,8.931]:
		r.prop("cabinet",f(x,-9.184),0.,OAK,IVORY)
	for x in [-5.217,-3.605,-1.992,1.993,3.603,5.216]:
		r.prop("counter",f(x,-9.113),0.,MINT,IVORY)
		for j in 5:
			var q:=v(x-.579+j*.286,.944,-9.107)
			var col:String=[ASH,OAK,INK][j%3]
			r.cyl(q+U*.166,.221,.334,col)
			r.cyl(q+U*.388,.116,.137,col)
			r.cyl(q+U*.458,.135,.052,BRASS)
			r.cyl(q+U*.19,.224,.172,IVORY)
	r.prop("sink",f(-.532,-9.081),0.,MINT,IVORY)
	r.prop("fridge",f(.667,-9.089),0.,INK,IVORY)
	r.box(v(0.,2.753,-9.635),v(6.663,.847,.092),ASH)
	r.label(v(0.,2.752,-9.557),"FORMERLY   THE   PLAZA   PHARMACY",.275,IVORY)
	for j in 3:
		var x:float=-3.261+j*2.81
		r.prop("table",f(x,-6.337),0.,MINT,IVORY)
		r.prop("mug",v(x,.787,-6.363),0.,RED)
	r.prop("shelf",f(10.361,-6.516),-PI*.5,OAK,IVORY)
	r.prop("fridge",f(-10.163,-6.725),PI*.5,MINT)
	r.route([f(0.,16.968),f(0.,10.316),stop("Soda counter",-.398,6.061,-5.72,1.249,2.804),stop("Lunch rush",-1.29,4.617,-3.752,.966,4.573),
		f(-.174,5.606),stop("Cherry booths",4.962,5.606,8.829,1.012,4.849),f(6.15,5.606),
		stop("Parlor",6.15,.421,8.681,1.102,-1.213),stop("Hits 45",6.127,-2.598,4.114,1.193,-4.124),
		f(6.127,-7.697),stop("Pharmacy",2.626,-7.675,-.541,1.876,-9.066),f(-6.127,-7.697),
		f(-6.127,-3.328),stop("Back bar",-6.127,1.362,-9.851,1.636,2.211),
		f(-6.127,5.862),f(-8.322,5.862),f(-8.322,8.863),
		stop("Till",-5.014,9.006,-4.417,1.272,7.414),f(0.,9.006),f(0.,16.968)])

# A leaning station clock, incomplete repair, and the seller's optimistic tag.
func orphan(point:Vector3):
	var b:=Basis(Z,.193)
	var center:=point+U*1.239
	r.piece("b",center,v(.643,2.369,.421),ASH,b,"oak")
	r.piece("b",center+Z*.219,v(.451,1.606,.044),WINE,b,"fabric")
	r.piece("b",center+Z*.263,v(.213,1.441,.044),INK,b,"plain")
	for d in [-1.,1.]:
		r.piece("b",center+b.y*1.101*d,v(.84,.19,.49),OAK,b,"oak")
		r.piece("b",center+b.x*.274*d+Z*.233,v(.052,2.07,.052),BRASS,b,"oak")
	var top:=center+b.y*.862
	r.beam(top-Z*.241,top+Z*.22,1.08,ASH)
	clock_face(top+Z*.229,0.,1.059,1.205)
	var pendulum:=center+Z*.311
	r.beam(pendulum+U*.471,pendulum-U*.756,.041,BRASS)
	r.beam(pendulum-U*.651,pendulum-U*.651+Z*.057,.243,BRASS)
	c._slope(center,v(.721,2.402,.496),b)
	ticket(point+v(.192,1.271,.348),"AS IS",.249)
	ticket(point+v(.401,.969,.353),"$19",-.193)

func ticket(at:Vector3,t:String,angle:float,yaw:=0.):
	var b:=Basis(U,yaw)*Basis(Z,angle)
	var wide:=.64 if t.length()<6 else 1.026
	r.piece("b",at,v(wide,.338,.029),"ffdf8b",b,"fabric")
	r.piece("b",at+b.y*.155+b.z*.02,v(wide*.956,.013,.021),RED,b,"plain")
	r.piece("b",at-b.y*.155+b.z*.02,v(wide*.956,.013,.021),RED,b,"plain")
	r.label(at+b.z*.023,t,.138,RED,yaw)
	c.get_child(-1).rotate_object_local(Z,angle)
	r.ball(at+b.y*.149+b.z*.044,Vector3.ONE*.048,INK)

func gilt(at:Vector3,s:float,k:int,tilt:float,yaw:=0.):
	var b:=Basis(U,yaw)*Basis(Z,tilt)
	var frame_col:="c29643" if k%2==1 else "a55d2e"
	r.piece("b",at,v(1.346,1.742,.086)*s,frame_col,b,"oak")
	r.piece("b",at+b.z*.053,v(1.203,1.59,.054)*s,BRASS,b,"steel")
	r.piece("b",at+b.z*.094,v(1.079,1.478,.052)*s,"edc890",b,"fabric")
	r.piece("b",at+b.z*.127,v(.957,1.341,.031)*s,TONES[k%6],b,"plain")
	# Each booth mixes still life, railway posters, landscape, and art deco.
	var face:=at+b.z*.151
	match k%5:
		0:
			for j in 6:
				r.piece("b",face+b*Vector3(.056*sin(j*1.5)*s,(.452-j*.192)*s,.003*j),v(.569-.056*j,.136,.024)*s,[BRASS,WAX,INK,WINE,RED,IVORY][j],b*Basis(Z,.287*j),"plain")
		1:
			for j in 5:
				var center:=face+b*v(.211*s*cos(j*1.26),(.243+.184*sin(j*1.26))*s,.002*j)
				r.piece("s",center,v(.282*s,.224*s,.023),IVORY,b*Basis(Z,j*1.26),"plain")
			r.piece("s",face+b*v(0.,.236*s,.023),v(.211*s,.211*s,.023),BRASS,b,"plain")
			r.piece("b",face-b.y*.141*s,v(.051*s,.418*s,.025),INK,b,"plain")
			r.piece("s",face+b*v(0.,-.313*s,.017),v(.374*s,.364*s,.021),WINE,b,"plain")
		2:
			r.piece("s",face+b*v(.176*s,.248*s,.007),v(.414*s,.408*s,.023),IVORY,b,"plain")
			for i in 4:
				var q:=at+b*v((i-.5)*.166*s-.189*s,-.301*s,.167+.006*i)
				r.piece("b",q,v(.33*s,.28*s,.013),[INK,ASH,INK,OAK][i],b*Basis(Z,.772),"plain")
		3:
			r.piece("s",face+b*v(-.131*s,.241*s,.011),v(.57*s,.569*s,.022),WAX,b,"plain")
			for j in 5:
				var hgt:float=.245+.146*((j*3)%5)
				r.piece("b",face+b*v((j-2)*.161*s,(hgt*.5-.468)*s,.021+j*.004),v(.149*s,hgt*s,.015),[ASH,INK,OAK,WINE,INK][j],b,"plain")
		4:
			for j in 5:
				var shift:=face+b.z*.008*j
				r.piece("s",shift,v(.82*s-.126*s*j,1.061*s-.156*s*j,.015),[BRASS,IVORY,INK,WINE,RED][j],b,"plain")
	for d in [-1.,1.]:
		for e in [-1.,1.]:
			var q:=at+b*v(.592*d*s,.781*e*s,.094)
			r.ball(q,v(.114,.109,.089)*s,"ffd877")
	r.piece("b",at-b.y*.495*s+b.z*.197,v(.916*s,.078*s,.013),WAX,b,"plain")

func luggage(at:Vector3,amount:int):
	for i in amount:
		var q:=at+U*(.178+.302*i)
		var a:=.141*sin(i*2.12)
		var b:=Basis(U,a)
		var col:String=[ASH,WINE,ink,OAK][i%4]
		r.box(q,v(1.143,.304,.666),col,false,a,"oak")
		r.box(q+U*.061,v(1.148,.031,.673),BRASS,false,a)
		for d in [-1.,1.]:
			r.box(q+b.x*.384*d,v(.057,.324,.68),WAX,false,a)
			r.box(q+b.x*.384*d+b.z*.342,v(.068,.089,.039),BRASS,false,a)
		r.box(q+b.z*.371,v(.241,.046,.067),INK,false,a)
	c._solid(at+U*.153*amount,v(1.145,.302*amount,.689),false)

func old_stock():
	# A wall of unsold paintings deliberately piled in front of one another.
	for k in 4:
		gilt(v(-10.614,1.707,3.776-.874*k),.866,k,k*.074-.072,PI*.5)
	gilt(v(-10.376,.836,3.192),.866,1,.162,PI*.5)
	gilt(v(-10.24,.606,2.35),.582,4,-.087,PI*.5)
	r.prop("lamp",f(-9.865,2.437),0.,OAK,IVORY)
	r.prop("lamp",f(-9.196,3.174),0.,INK,BRASS)
	luggage(f(-2.717,-1.281),3)
	ticket(v(-2.687,.603,-.88),"HALF OFF",-.178)
	luggage(f(9.81,-1.28),2)
	radio(v(9.873,.672,-1.211),-.184,ink)
	luggage(f(5.245,5.146),2)
	luggage(f(-2.169,7.169),2)
	gilt(v(-2.475,.676,7.611),.643,1,.147)
	ticket(v(-2.507,.611,7.859),"$14",-.271)
	# Low valve radio and spare gramophone turntable.
	r.box(v(-7.484,.192,2.377),v(.828,.29,.489),ASH,true,0.,"oak")
	radio(v(-7.446,.341,2.382),.18,"8c4223")
	ticket(v(-7.529,.466,2.689),"$ 6",.094)
	r.box(v(3.946,.126,3.949),v(1.126,.193,.821),WINE,true,0.,"oak")
	r.cyl(v(4.087,.245,3.966),.645,.064,INK)
	r.cyl(v(4.087,.283,3.966),.179,.026,BRASS)
	r.beam(v(3.513,.24,3.782),v(3.513,.684,3.782),.097,BRASS)
	for i in 5:
		var q:=v(3.513+i*.073,.684+i*.036,3.782+i*.092)
		r.beam(q,q+v(.082,.041,.106),.096+.104*i,BRASS)
	r.beam(v(3.869,.861,4.219),v(3.937,.891,4.296),.405,ASH)
	ticket(v(3.849,.353,4.431),"CLEARANCE",-.133)
	for x in [-8.981,-7.294]:
		ticket(v(x,1.483,-3.214),"RARE" if x< -8. else "2 FOR $1",.097 if x< -8. else -.118)
	ticket(v(9.072,1.192,6.391),"SIGNED",.184)
	ticket(v(3.416,.483,7.826),"CASH ONLY",-.173)
	ticket(v(8.146,1.478,-3.099),"OAK",.132)
	gilt(v(8.701,1.702,1.048),.851,2,-.069)
	gilt(v(7.311,1.748,1.061),.787,4,.097)
	gilt(v(3.851,1.741,5.839),.894,1,-.124)
	# Showroom mirrors and flowered urns for the previously empty corners.
	for i in 3:
		var x:float=6.972+i*1.118
		gilt(v(x,.878,-2.639+.119*i),.817,1+i,-.13+.097*i)
	r.prop("plant",f(9.612,-2.22),0.,BRASS)
	r.prop("lamp",f(7.158,6.568),0.,OAK,BRASS)
	radio(v(-2.474,.065,2.415),-.66,RED)
	radio(v(-2.714,.066,2.829),-.173,ink)
	for i in 6:r.prop("book",v(-7.642,.785+.051*i,1.932),.25*sin(i),TONES[i])
	# Hanging tags on repair shelves, a bundle of unfinished frames.
	for i in 4:
		gilt(v(7.122,.958,-7.031+.187*i),.936,i,.153-.097*i)
	for j in 5:
		r.prop("book",v(-9.006,.07+.048*j,7.957),.268*j,TONES[j])
	for i in 4:
		var q:=v(-9.973+.041*i,.237+i*.364,-1.91+.038*i)
		r.box(q,v(.825,.357,.701),TONES[i],false,.063*i,"fabric")
		r.box(q+Z*.36,v(.257,.086,.032),IVORY)
	c._solid(v(-9.91,.748,-1.911),v(.867,1.491,.789),false)

func menu(at:Vector3,angle:float,heading:String,items:Array):
	var b:=Basis(U,angle)
	r.box(at,v(2.575,1.888,.117),INK,false,angle)
	r.box(at+b.z*.082,v(2.507,1.788,.067),IVORY,false,angle)
	r.box(at+b.z*.132+U*.586,v(2.444,.486,.061),RED,false,angle)
	r.label(at+b.z*.183+U*.584,heading,.22,IVORY,angle)
	for i in 3:
		var q:=at+b.z*.141+U*(.132-.352*i)
		r.label(q-b.x*.409,items[i],.148,INK,angle)
		r.label(q+b.x*.878,["$ 2.50","$ 3.75","$ 5.00"][i],.152,RED,angle)
		r.box(q-U*.157,v(2.37,.017,.018),MINT,false,angle)

func melt(at:Vector3):
	r.beam(at+v(-.17,.079,.031),at+v(.083,.079,.113),.137,"e58d8a")
	r.beam(at+v(-.188,.079,.029),at+v(-.163,.079,.033),.146,IVORY)
	r.beam(at+v(.081,.079,.111),at+v(.12,.079,.133),.155,IVORY)
	r.ball(at+v(.139,.025,.132),v(.252,.074,.153),"f3ae9f")
	r.ball(at+v(.294,.013,.16),v(.387,.027,.359),"e48685")
	r.ball(at+v(.388,.017,.276),v(.227,.024,.174),"e48685")
	r.ball(at+v(.4,.063,.225),Vector3.ONE*.094,RED)
	r.beam(at+v(.4,.093,.225),at+v(.46,.174,.251),.014,ASH)
	r.beam(at+v(.231,.042,.293),at+v(.539,.043,.129),.019,IVORY)

func counter_life():
	menu(v(8.731,2.147,-4.912),0.,"SODA  /  FLOATS",["ORANGE","ROOT BEER","CHERRY MALT"])
	menu(v(-8.807,2.142,-4.911),0.,"DAILY  SPECIALS",["CHERRY PIE","PEACH MELBA","BANANA SPLIT"])
	menu(v(-10.66,2.277,8.93),PI*.5,"LUNCH  11 – 2",["TOAST","GRILLED CHEESE","TUNA MELT"])
	# Tipped strawberry shake with a cherry still intact. Stacks and
	# crumbs signal that the lunchtime rush has only just ended.
	melt(v(-5.997,.951,7.336))
	melt(v(-3.749,.952,2.977))
	for j in 5:
		var q:=v(-3.726,.949,5.571-.491*j)
		for i in 1+(j%3):
			r.cyl(q+U*(.029+.044*i),.376,.045,"97b8b4" if i%2==0 else IVORY)
		var top:=q+U*(.057+.045*(j%3))
		for k in 4:r.ball(top+v(.079*sin(k*1.961),.012,.087*cos(k*2.03)),v(.072,.038,.046),OAK)
		r.box(top+X*.078+U*.031,v(.042,.028,.296),"b2a89a",false,.454)
	for i in 4:
		var q:=v(-3.692,.947,1.722-i*1.199)
		r.box(q+U*.109,v(.127,.222,.259),INK)
		r.box(q+U*.226,v(.036,.075,.169),IVORY)
		r.cyl(q+U*.109+Z*.201,.092,.218,RED)
		r.cyl(q+U*.244+Z*.201,.052,.063,IVORY)
	# Café tables are tucked under the awnings. Leave the outer pavement open.
	for x in [-7.992,-3.976,4.002,7.95]:
		var q:=v(x,.078,13.552)
		r.cyl(q+U*.058,.637,.097,INK)
		r.cyl(q+U*.374,.106,.727,INK)
		r.cyl(q+U*.716,.984,.079,RED)
		r.cyl(q+U*.773,.992,.061,IVORY)
		c._round_solid(q+U*.417,.978,.786)
		for d in [-1.,1.]:
			r.prop("chair",q+X*.874*d,-PI*.5*d,MINT,IVORY)
			c._footprint(q+X*.874*d+U*.474,v(.634,.927,.667))
		if x<0.:r.prop("mug",q+U*.811,0.,RED)
		else:float_glass(q+U*.811,"c26548")
	for i in 4:
		r.prop("mug",v(-6.736+i*.19,.944,7.419+.109*sin(i)),.159*i,INK if i%2==1 else RED)

# Clerestory windows above the work benches are real openings, with
# translucent glazing and collisions. Keep utility hardware in the 12 cm
# between the rear wall face and the alley property line.
func service_wall(brick:String):
	var z:=REAR+.088
	var sill:=3.16 if soda else 3.382
	var head:=h-.413
	for i in [-1.,1.]:
		var x:float=6.284*i
		var w:=6.751
		r.wall(v(x,sill*.5,z),v(w,sill,.176),brick,"brick")
		r.wall(v(x,(head+h)*.5,z),v(w,h-head,.176),brick,"brick")
		r.window(v(x,(sill+head)*.5,z),w,head-sill,PI,ink)
		var pier:float=WIDTH-6.284-w*.5
		r.wall(v(i*(WIDTH-pier*.5),h*.5,z),v(pier,h,.176),brick,"brick")
		for j in 11:
			c._box(v(x+(j-5)*w/12.,(sill+head)*.5,z),v(.055,head-sill,.141),ink)
		for k in [sill,head]:c._box(v(x,k,z-.134),v(w+.173,.121,.12),paper)
		for k in [2.764,9.783]:
			c._emit("b",v(k*i,h*.5,z-.133),v(.238,h,.107),brick,Basis.IDENTITY,"brick")
		var conduit:=v(10.291*i,0.,REAR-.047)
		c._beam(conduit,conduit+U*(h+.223),.078,INK)
		for j in 4:c._box(conduit+U*(.54+j*1.17),v(.154,.061,.116),"817674")
		for k in 2:
			var at:=v(x+i*(1.846-3.57*k),sill-.683,REAR-.024)
			c._box(at,v(1.594,.267,.067),INK)
			c._emit("b",at-Z*.056,v(1.452,.148,.036),"ffd389",Basis.IDENTITY,"light")
			c._box(at+U*.171,v(1.788,.117,.124),oak)
			c._beam(at,at+U*.613,.035,INK)
		for j in 3:
			var p:=v(x+(j-1)*.427,1.365,REAR-.036)
			c._box(p,v(.359,.584,.095),"747070")
			c._beam(p-Z*.04,p-Z*.078,.202,IVORY)
			c._beam(p,p-U*1.36,.062,INK)
			c._beam(p+U*.216,p+U*.547,.039,INK)
		c._beam(v(x-.439,1.911,REAR-.036),v(10.253*i,1.911,REAR-.036),.051,INK)
		c._box(v(x+i*2.74,1.412,REAR-.031),v(.954,.786,.061),INK)
		for k in 8:c._box(v(x+i*2.74,1.137+.086*k,REAR-.074),v(.884,.045,.06),"818480",Basis(X,.216))
	r.wall(v(0.,h*.5,z),v(5.817,h,.176),brick,"brick")
	for y in [.198,.491,h-.153,h+.189]:
		c._box(v(0.,y,REAR-.037),v(WIDTH*2.,.126,.109),ink if y<.41 else paper)
	# The two halves of a packing-house citrus emblem face the service lane.
	var med:=v(0.,h*.536,REAR)
	c._beam(med,med-Z*.046,3.684,ink)
	c._beam(med-Z*.046,med-Z*.062,3.359,paper)
	c._beam(med-Z*.062,med-Z*.078,3.114,"e87537" if soda else "c5803d")
	for j in 8:
		var a:=PI*.25*j
		c._beam(med-Z*.094,med-Z*.094+v(cos(a)*1.551,sin(a)*1.551,0.),.05,paper)
		c._sphere(med-Z*.085+v(cos(a+.392)*.68,sin(a+.392)*.68,0.),v(.191,.107,.044),IVORY,Basis(Z,a+.392))
	c._beam(med-Z*.093,med-Z*.115,.359,paper)

func shades(d:float):
	if soda:
		# Curved alternating canvas ribs with low scalloped valances.
		for j in 21:
			var x:float=d*(1.834+j*.427)
			var color:=ink if j%2==0 else paper
			c._box(v(x,3.377,FACE+.421),v(.427,.107,.894),color,Basis(X,.121))
			c._box(v(x,3.174,FACE+1.166),v(.427,.107,.772),color,Basis(X,.428))
			c._box(v(x,2.886,FACE+1.486),v(.427,.321,.09),color)
			c._sphere(v(x,2.717,FACE+1.484),v(.427,.242,.094),color)
	else:
		var peak:=v(6.097*d,3.183,FACE+.695)
		c._box(peak,v(8.946,.103,1.589),ink,Basis(X,.313))
		c._box(peak+v(0.,-.362,.706),v(8.946,.289,.096),ink)
		for y in [-.483,-.239]:
			c._box(peak+v(0.,y,.766),v(8.952,.027,.044),BRASS)
		for j in 9:
			var pos:=peak+v((j-4)*1.076,-.336,.765)
			c._beam(pos,pos+Z*.024,.086,BRASS)
			c._beam(pos+Z*.024,pos+Z*.039,.041,INK)
		for x in [1.957,6.018,10.281]:
			var end:=v(x*d,2.747,FACE+1.412)
			c._beam(end,v(x*d,2.34,FACE+.049),.049,INK)
			c._beam(end,v(x*d,3.606,FACE+.066),.046,INK)
			c._sphere(end,Vector3.ONE*.15,BRASS)
	for x in [3.864,8.37]:
		var pos:=v(d*x,3.066,FACE+.688)
		c._box(pos+U*.038,v(2.612,.168,.092),INK)
		c._emit("b",pos-U*.063,v(2.452,.07,.089),"ffe4aa",Basis.IDENTITY,"light")
		r.light(pos-U*.291,"ffdc90" if soda else "ffd48a",1.664,3.697)

# Clock repair is a working shop. The back wall has parts drawers, key
# blanks, replacement gears and wound pendulum springs on display rails.
func instrument_shop():
	for i in 3:
		var x:float=-4.707+4.19*i
		var bench:=v(x,.784,-8.984)
		var peg:=v(x+1.513,1.915,-9.631)
		r.box(peg,v(1.756,1.937,.144),ASH,false,0.,"oak")
		r.box(peg+Z*.088,v(1.623,1.817,.057),WAX)
		for j in 4:
			var place:=peg+v(-.524+j*.351,.62,.166)
			r.beam(place-Z*.068,place+Z*.081,.045,INK)
			r.beam(place,place-U*(.671+.167*sin(1.94*j+i)),.042,INK)
			r.cyl(place-U*.741,.092,.242,[OAK,RED,ink,ASH][j])
		r.box(peg+v(0.,-.694,.217),v(1.689,.073,.405),OAK,false,0.,"oak")
		for j in 3:
			var pos:=peg+v(-.516+j*.502,-.495,.205)
			r.box(pos,v(.471,.294,.261),[OAK,WINE,ink][(i+j)%3])
			r.box(pos+Z*.143,v(.257,.121,.046),BRASS)
			r.box(pos+Z*.174,v(.192,.072,.021),IVORY)
		var mat:=bench+X*.328
		r.box(mat,v(.834,.037,.648),ink)
		var stand:=mat+X*.269-Z*.226
		r.cyl(stand+U*.079,.217,.082,INK)
		r.beam(stand,stand+U*.641,.057,BRASS)
		r.beam(stand+U*.641,stand+U*.641-X*.427,.038,BRASS)
		var shade:=stand+U*.586-X*.427
		r.cyl(shade,.278,.147,WINE)
		r.cyl(shade-U*.089,.334,.048,BRASS)
		r.cyl(shade-U*.118,.267,.036,IVORY)
		r.light(shade-U*.233,"ffd69a",.701,1.528)
		for j in 4:
			var gear:=mat+v(.061+.123*sin(j*1.79)-.058*j,.037,.093-.071*j)
			r.cyl(gear,.131,.031,BRASS)
			r.cyl(gear+U*.017,.048,.023,ink)
		r.beam(mat+v(.062,.044,.218),mat+v(.267,.044,.166),.047,WINE)
		r.beam(mat+v(-.071,.044,.237),mat+v(.071,.044,.218),.018,IVORY)
	# Ornamental cases on the back wall fit above the horizontal aisle.
	for i in 5:
		var x:float=-3.431+i*2.936
		var p:=v(x,1.546,-5.831)
		r.box(p,v(2.426,2.131,.162),OAK,false,0.,"oak")
		r.box(p-Z*.092,v(2.271,1.984,.042),TONES[i])
		for d in [-1.,1.]:
			r.box(p+U*.939*d-Z*.129,v(2.239,.04,.041),WAX)
			var axle:Vector3=p+X*.476*d+U*(.317*sin(d*i))-Z*.144
			r.beam(axle,axle-Z*.038,.83-.178*d,BRASS)
			r.beam(axle-Z*.038,axle-Z*.059,.658-.178*d,ASH)
			r.beam(axle-Z*.059,axle-Z*.094,.221,BRASS)
			for j in 3:
				r.piece("b",axle-Z*.075,v(.083,.764-.178*d,.031),BRASS,Basis(Z,i*.139+PI*j/3.),"steel")
	for col in [-8.445,-3.74,3.74,8.445]:
		# Narrow reverse sides of booths carry shallow brass display rails
		# with pairs of framed railway tickets. Keep the passage open.
		var back:=v(col,1.51,-4.061)
		r.box(back,v(3.012,1.663,.074),ASH,false,0.,"oak")
		for j in 2:
			var pic:=back+X*(j-.5)*1.396
			r.box(pic-Z*.054,v(1.308,1.469,.074),BRASS,false,0.,"steel")
			r.box(pic-Z*.089,v(1.218,1.342,.039),IVORY)
			r.box(pic-Z*.126,v(1.066,.852,.037),TONES[(int(absf(col))+j)%6])
			r.beam(pic-Z*.141,pic-Z*.161,.656,WAX)
			r.box(pic-U*.527-Z*.117,v(.672,.064,.028),ASH)
	# Several box cameras on the appraisal counter and parts shelves.
	for i in 3:
		var q:=v(3.975+i*.473,.948,7.341)
		var b:=Basis(U,-.117+i*.167)
		r.piece("b",q+U*.147,v(.422,.284,.203),INK,b,"plain")
		r.piece("b",q+U*.299,v(.435,.058,.218),WAX,b,"steel")
		r.piece("b",q+U*.358,v(.181,.099,.163),INK,b,"plain")
		var lens:=q+U*.15+b.z*.104
		r.beam(lens,lens+b.z*.067,.236,BRASS)
		r.beam(lens+b.z*.067,lens+b.z*.141,.196,INK)
		r.beam(lens+b.z*.141,lens+b.z*.177,.135,"527c81")
		r.beam(lens+b.z*.174+b.x*.024+U*.027,lens+b.z*.186+b.x*.024+U*.027,.041,IVORY)

func fountain_seat(x:float,z:float,d:float,col:String):
	var q:=v(x,0.,z+d*1.276)
	var b:=Basis(U,PI if d>0 else 0.)
	r.box(q+U*.211,v(2.281,.347,.738),INK)
	r.box(q+U*.134,v(2.298,.047,.76),MINT)
	r.box(q+U*.665+Z*.352*d,v(2.406,.909,.146),INK)
	linen.bolster(q+U*.441-Z*.064*d,b,v(2.396,.243,.837),Color(col),Color(IVORY),.278,.097)
	linen.bolster(q+U*.831+Z*.242*d,b*Basis(X,-.071),v(2.382,.819,.281),Color(col),Color(IVORY),.276,.052)
	for j in 9:
		var pos:=q+v((j-4)*.238,.863,.105*d)
		r.beam(pos,pos-Z*.035*d,.05,IVORY)
	r.beam(q+v(-1.147,1.027,d*.112),q+v(1.147,1.027,d*.112),.04,IVORY)
	for side in [-1.,1.]:
		r.beam(q+v(1.175*side,.141,d*.352),q+v(1.175*side,1.191,d*.352),.063,"cfcec1")
	r.beam(q+v(-1.187,1.192,d*.352),q+v(1.187,1.192,d*.352),.069,"cfcec1")
	c._solid(q+U*.489,v(2.393,.972,.917),false)
	r.contact(q+U*.034,2.316,.861,b)
	r.site.props+=1

func blender(base:Vector3,col:String):
	r.box(base+U*.039,v(.486,.074,.341),INK)
	r.cyl(base+U*.353-X*.146,.134,.621,col)
	r.box(base+U*.69,v(.466,.174,.299),col)
	r.ball(base+U*.69+X*.241,v(.324,.172,.303),col)
	r.box(base+U*.689+X*.355,v(.073,.074,.167),IVORY)
	r.cyl(base+U*.433+X*.13,.031,.379,INK)
	r.cyl(base+U*.237+X*.13,.253,.349,"969a9f")
	r.cyl(base+U*.392+X*.13,.278,.038,IVORY)
	r.cyl(base+U*.404+X*.13,.229,.023,ASH)
	r.cyl(base+U*.782-X*.129,.093,.064,RED)

func pantry():
	# Brass ticket rail and order slips running above the kitchen pass.
	for d in [-1.,1.]:
		r.beam(v(d*2.114,1.964,-5.247),v(d*2.114,2.464,-5.247),.054,INK)
	r.beam(v(-2.211,1.977,-5.248),v(2.211,1.977,-5.248),.056,BRASS)
	for j in 9:
		var point:=v(-1.83+j*.392,1.868,-5.244)
		var b:=Basis(Z,.121*sin(j))
		r.piece("b",point,v(.182,.282,.019),IVORY,b,"plain")
		r.ball(point+U*.122,Vector3.ONE*.065,RED)
		for i in 4:
			r.piece("b",point+b.y*(.052-i*.039)-Z*.013,v(.114-.012*i,.012,.011),INK,b,"plain")
	for x in [-3.26,-.451,2.358]:
		var q:=v(x,.788,-6.337)
		r.box(q+X*.464,v(.704,.046,.671),OAK,false,.08,"oak")
		r.cyl(q-X*.49+U*.091,.407,.182,MINT)
		r.cyl(q-X*.49+U*.184,.442,.04,IVORY)
		for k in 7:
			var fruit:=q+v(-.49+sin(k*1.07)*.145,.245+k*.011,.14*cos(k*1.07))
			r.ball(fruit,Vector3.ONE*.166,"e77b29" if x<1. else "a3b83d")
			r.ball(fruit+U*.079,v(.066,.037,.041),"51552f")
		for k in 4:
			var fruit:=q+v(.311+.256*(k%2),.063,.124-.277*(k/2))
			r.cyl(fruit,.223,.043,"e99524")
			r.cyl(fruit+U*.029,.189,.018,WAX)
			r.cyl(fruit+U*.044,.159,.018,"ea8836")
	# Copper pan rack above the pharmacy bottles.
	for d in [-1.,1.]:
		var center:=v(4.777*d,2.844,-9.391)
		r.beam(center-X*1.309,center+X*1.309,.044,INK)
		for k in [-1.,1.]:
			r.beam(center+X*1.244*k,center+X*1.244*k-Z*.366,.046,INK)
		for j in 4:
			var pan:=center+v(-.946+.619*j,-.571-.201*(j%2),.031)
			r.beam(pan,pan+U*(.571+.201*(j%2)),.064,ASH)
			r.beam(pan,pan+Z*.114,.563,BRASS)
			r.beam(pan+Z*.114,pan+Z*.186,.479,"ad5e34")
			r.beam(pan+Z*.186,pan+Z*.191,.313,"733c2c")
	# Slatted rubber server mats and cabinets provide cues on the staff side.
	for j in 3:
		var mat:=v(-5.021,.066,4.728-j*3.031)
		r.box(mat,v(1.49,.032,2.813),INK)
		for k in 11:
			r.box(mat+v(0.,.021,-1.212+k*.242),v(1.31,.016,.091),"3f5356")
	for j in 7:
		var cabinet:=v(-4.078,.467,6.989-1.6*j)
		r.box(cabinet,v(.097,.673,1.522),INK)
		for d in [-1.,1.]:
			var door:=cabinet+v(-.071,.0,d*.374)
			r.box(door,v(.087,.638,.731),"429685")
			r.box(door+v(-.057,.159,-.259*d),v(.065,.232,.057),IVORY)
	for j in 3:
		blender(v(-3.739,.944,-2.271-.456*j),[WINE,RED,MINT][j])
