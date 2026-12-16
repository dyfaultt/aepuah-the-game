extends "res://world/residence.gd"
## Chapman Court. Painted tile and the citrus insignia reappear in five
## different settings, from the student-run tea arcade to the seed exchange.
const CREAM:="ffe8bc"
const CLAY:="b44b2e"
const HONEY:="eda33e"
const LAKE:="167476"
const COBALT:="2c4665"
const POME:="7a2e3d"
const NUT:="734333"
const FLOWERS:=["ee8b30","f8cb41","d74365","ef7d8a","ffecd5"]

func build(c):
	open(c,false)
	wheel()
	c._box(Vector3(0.,.031,5.458),Vector3(2.579,.075,1.278),CREAM)
	route([arcade(),pottery(),recital(),casa(),garden()])
	extras()
	last_details()
	home_touch()
	close()

func medallion(x:float,z:float,scale:float):
	var at:=p(x,.055,z)
	r.cyl(at,scale,.017,COBALT)
	r.cyl(at+U*.013,scale*.881,.016,CREAM)
	r.cyl(at+U*.026,scale*.794,.022,CLAY)
	for j in 8:
		var rot:=Basis(U,j*TAU/8.)
		r.piece("s",at+rot.z*scale*.241+U*.037,Vector3(.108,.018,.277)*scale,HONEY if j%2==1 else CREAM,rot,"tile")
	r.cyl(at+U*.038,scale*.199,.024,LAKE)

func crock(at:Vector3,s:float,col:String,flowered:=false):
	var k:=absi(hash(at))%4
	ceramic(at,s,col,0 if flowered else k)
	if not flowered:return
	for j in 5:
		var q:=at+Vector3(.21*cos(j*2.409),.837+.174*sin(j*1.702),.198*sin(j*2.409))*s
		r.beam(at+U*.428*s,q,.022*s,"497944")
		r.ball(q,Vector3(.177,.162,.182)*s,FLOWERS[j])
		r.ball(q+U*.046*s,Vector3(.137,.145,.131)*s,"f2b04b")

func arch(x:float,z:float,col:String):
	# Through-opening and painted voussoirs, sized for the 2.45 m ceiling.
	for d in [-1.,1.]:
		var at:=foot(x,z+1.514*d)
		r.box(at+U*1.17,Vector3(.398,2.34,.342),CREAM,true)
		r.box(at+U*.154,Vector3(.481,.306,.49),col)
		r.box(at+U*1.881,Vector3(.469,.217,.459),col)
	for j in 15:
		var a:=PI*j/15.
		var b:=PI*(j+1)/15.
		var q:=p(x,1.969,z)
		r.beam(q+Vector3(0,.377*sin(a),1.503*cos(a)),q+Vector3(0,.377*sin(b),1.503*cos(b)),.209,col if j%2==0 else CREAM)

func kitchen_run():
	r.prop("fridge",foot(3.547,-4.345),0.,LAKE,CREAM)
	r.prop("counter",foot(2.248,-4.404),0.,NUT,CREAM)
	r.prop("sink",foot(.886,-4.404),0.,NUT,CREAM)
	r.prop("counter",foot(-.48,-4.404),0.,NUT,CREAM)
	crock(p(-.714,.941,-4.346),.71,LAKE,true)
	r.prop("mug",p(1.788,.943,-4.298),.492,CLAY)
	r.prop("mug",p(2.003,.943,-4.396),-.37,COBALT)
	r.box(p(2.588,.986,-4.352),Vector3(.421,.074,.343),"c3814b",false,.131,"oak")
	for j in 4:r.ball(p(2.448+.084*j,1.069,-4.359+.071*sin(j*2.31)),Vector3.ONE*.122,"f18b22")

func arcade()->Array:
	level(0)
	for x in [-8.349,-2.326,3.609]:
		flush(x,-2.24,"ffe0a9",1.46,4.75)
		flush(x,2.21,"ffbc80",1.49,4.714)
	medallion(0.,1.678,3.199)
	# Reception with the citrus crest suspended over the lacquered desk.
	divide(foot(-2.183,-3.018),foot(2.361,-3.018),LAKE)
	r.label(p(.092,1.951,-2.904),"C H A P M A N    C O U R T",.212,CREAM)
	r.label(p(.086,1.531,-2.903),"WELCOME  /  BIENVENIDOS",.102,HONEY)
	for i in [-1.,1.]:
		r.prop("counter",foot(.812*i,-1.235),0.,COBALT,CREAM)
		r.prop("plant",foot(2.51*i,-1.986),0.,CLAY)
		for j in 4:
			r.box(p(.211*i+.397*i*j,.485,-.893),Vector3(.213,.183,.025),HONEY if j%2==0 else LAKE,false,0.,"tile")
		r.prop("chair",foot(.778*i,-2.284),0.,POME,HONEY)
	crock(p(-1.17,.944,-1.218),.848,CLAY,true)
	r.prop("book",p(.87,.946,-1.15),-.212,POME)
	# Courtyard mailbox cubbies. A key to 501 has been returned by mistake.
	for j in 8:
		for k in 3:
			var q:=p(-1.844+.548*j,.761+.404*k,-3.153)
			r.box(q,Vector3(.516,.382,.102),NUT)
			r.box(q-Z*.058,Vector3(.247,.031,.023),"2a2631")
			r.box(q-Z*.066-U*.087,Vector3(.118,.051,.025),HONEY)
	r.box(p(1.211,.431,-3.164),Vector3(1.744,.251,.103),COBALT)
	r.label(p(1.211,.434,-3.231),"501  •  FOUND IN LIME TREE",.073,CREAM,PI)
	# Lemon tea bar in the west arcade. The mugs are made upstairs.
	arch(-4.862,.096,COBALT)
	divide(foot(-4.862,-4.84),foot(-4.862,-1.438),"cf9466")
	divide(foot(-4.862,1.611),foot(-4.862,4.82),"cf9466")
	gallery.grove(p(-4.749,1.42,3.21),PI*.5,LAKE,HONEY,2)
	gallery.plate(p(-4.749,1.42,-2.95),PI*.5,POME,HONEY,1)
	for j in 3:
		r.prop("counter",foot(-10.841,-2.854+j*1.611),PI*.5,CLAY,CREAM)
	r.box(p(-11.177,1.648,-1.291),Vector3(.09,.973,2.191),COBALT)
	r.label(p(-11.112,1.753,-1.291),"LEMON   /   TEA",.213,CREAM,PI*.5)
	r.label(p(-11.11,1.432,-1.288),"BRING A MUG   •   75¢",.124,HONEY,PI*.5)
	for j in 5:
		crock(p(-10.823,.94,-3.383+.69*j),.846,[LAKE,POME,HONEY,CLAY,COBALT][j],j==0)
		r.prop("mug",p(-10.638,.94,-3.064+.69*j),.716,CREAM)
	for z in [-2.718,2.928]:
		r.prop("table",foot(-7.533,z),0.,NUT,HONEY)
		for d in [-1.,1.]:
			r.prop("chair",foot(-8.015,z+.939*d),PI if d>0 else 0.,LAKE,HONEY)
			r.prop("chair",foot(-7.07,z+.939*d),PI if d>0 else 0.,LAKE,HONEY)
			r.prop("mug",p(-7.97,.781,z+.212*d),.05,CLAY)
		crock(p(-7.177,.782,z),.534,COBALT,true)
	r.prop("plant",foot(-10.698,4.182),0.,COBALT)
	linen.sofa(foot(4.239,-1.978),PI*.5,CLAY,CREAM,1)
	r.prop("rug",foot(5.421,-1.808),PI*.5,COBALT,CREAM)
	r.prop("plant",foot(4.571,-3.983),0.,COBALT)
	return [foot(6.31,.001),spot("Orange desk",.11,1.666,.01,1.146,-2.122),
		foot(-3.541,.001),foot(-3.541,-3.926),spot("Returned keys",-.843,-3.926,.678,1.334,-3.07),
		foot(-3.541,-3.926),foot(-3.541,.001),spot("Tea arcade",-7.279,.001,-10.984,1.353,-1.09),spot("Counter seats",-8.546,-.075,-9.889,.86,-2.492),foot(6.31,.001)]

func pottery()->Array:
	level(1)
	entrance(4.461,0.,1.886,"d99c66",LAKE,"201  •  CLAY CLUB")
	medallion(1.155,-.621,2.103)
	flush(2.073,2.347)
	flush(-2.577,-1.537)
	flush(-7.349,2.461)
	flush(-9.165,-2.036)
	kitchen_run()
	r.prop("table",foot(1.723,2.898),0.,NUT,CREAM)
	r.prop("chair",foot(.498,2.867),PI*.5,LAKE)
	r.prop("chair",foot(2.954,2.867),-PI*.5,LAKE)
	r.prop("rug",foot(1.716,2.949),0.,POME,CREAM)
	for i in 3:crock(p(1.066+.598*i,.781,2.846+.064*i),[.69,.82,1.073][i],[POME,COBALT,CLAY][i])
	r.box(p(4.344,1.451,2.686),Vector3(.057,.908,2.333),POME)
	r.label(p(4.296,1.602,2.682),"WET PAINT",.235,CREAM,-PI*.5)
	r.label(p(4.296,1.288,2.682),"PLS DON'T LICK THE GLAZE",.098,HONEY,-PI*.5)
	# Twin kick wheels, padded stools and hot kiln.
	for q in [foot(-2.364,-2.942),foot(-3.163,2.782)]:
		r.cyl(q+U*.401,.534,.796,"856046")
		r.cyl(q+U*.138,.957,.087,COBALT)
		r.cyl(q+U*.834,.715,.109,CREAM)
		crock(q+U*.89,1.076,CLAY)
		g._round_solid(q+U*.446,.83,.886,false)
		r.prop("chair",q+X*.921,-PI*.5,CLAY,CREAM)
	var k:=foot(-4.13,-3.67)
	r.cyl(k+U*.721,1.246,1.416,CLAY)
	r.cyl(k+U*1.443,1.332,.124,NUT)
	r.cyl(k+U*1.64,.421,.314,"5c4140")
	r.cyl(k+U*2.112,.221,.681,"5c4140")
	r.box(k+U*.695+Z*.601,Vector3(.804,.733,.156),COBALT)
	r.box(k+U*.686+Z*.693,Vector3(.643,.527,.052),"f27439",false,0.,"warm")
	for i in 4:r.box(k+Vector3(-.277+i*.18,.683,.724),Vector3(.035,.569,.033),NUT)
	r.light(k+Z*1.047+U*.689,"ff7025",1.1,2.528)
	g._round_solid(k+U*.801,1.362,1.603,false)
	divide(foot(-5.821,-4.801),foot(-5.821,-1.372),POME)
	divide(foot(-5.821,1.558),foot(-5.821,4.891),POME)
	arch(-5.821,.081,CLAY)
	# Artist's bedroom with a shelf of test glazes and a sleeping cat pillow.
	linen.bed(foot(-9.81,-3.395),0.,POME,"efbc75",3)
	r.prop("lamp",foot(-8.502,-3.986),0.,NUT,HONEY)
	r.prop("cabinet",foot(-6.846,-4.426),0.,NUT)
	r.prop("rug",foot(-8.858,-.639),0.,LAKE,CREAM)
	r.prop("desk",foot(-7.682,4.228),PI,NUT)
	gallery.study(p(-7.682,.782,4.228),PI,LAKE)
	r.prop("chair",foot(-7.348,3.202),0.,POME)
	gallery.plate(p(-7.713,1.714,4.785),PI,LAKE,HONEY,0)
	r.prop("book",p(-7.775,.781,4.204),.36,LAKE)
	crock(p(-8.274,.782,4.192),.808,CLAY,true)
	for j in 3:
		r.box(p(-11.047,.468+.593*j,1.87),Vector3(.482,.062,3.058),NUT)
		for i in 6:
			crock(p(-11.046,.503+.593*j,.652+i*.48),.524+.345*absf(sin(i*2.354+j)),[LAKE,CLAY,POME,HONEY,COBALT][(i+2*j)%5])
	g._solid(p(-11.056,1.,1.87),Vector3(.54,2.,3.118),false)
	var lane:=foot(side,0.)
	return [lane,spot("Glaze tests",1.098,0.,1.997,1.15,3.081),
		spot("Kiln",-2.221,0.,-3.517,1.076,-3.125),
		spot("Potters room",-8.254,0.,-10.728,1.15,1.814),lane]

func recital()->Array:
	level(2)
	entrance(4.461,0.,1.886,"d6ac7b",POME,"301  •  RECITAL")
	for x in [1.811,-2.811,-8.123]:
		flush(x,-2.271,"ffc290")
		flush(x,2.379,"ffce91")
	r.prop("rug",foot(2.387,0.),0.,POME,HONEY)
	# An upright lacquered piano. Leave the aisle downstage unobstructed.
	var q:=foot(-4.878,-3.568)
	r.box(q+U*.803,Vector3(2.588,1.612,.668),"381f29",true,0.,"oak")
	r.box(q+U*1.629,Vector3(2.751,.084,.712),"241c25")
	r.box(q+U*1.296+Z*.342,Vector3(2.409,.482,.036),"653533",false,0.,"oak")
	r.box(q+U*.853+Z*.534,Vector3(2.725,.124,.486),"311e24",true)
	for d in [-1.,1.]:
		r.box(q+Vector3(1.207*d,.411,.633),Vector3(.137,.824,.141),"381f29")
		r.box(q+Vector3(.137*d,.094,.436),Vector3(.047,.086,.198),HONEY)
	for j in 35:
		r.box(q+Vector3(-1.19+.068*j,.946,.558),Vector3(.063,.066,.402),CREAM)
		if j%7 not in [2,6]:r.box(q+Vector3(-1.156+.068*j,.997,.466),Vector3(.047,.065,.214),"211b23")
	for i in [-1.,1.]:
		r.box(q+Vector3(.163*i,1.272,.392),Vector3(.316,.411,.032),CREAM)
		for j in 6:r.box(q+Vector3(.166*i,1.386-.046*j,.414),Vector3(.257,.013,.009),NUT)
	r.box(q+Vector3(0.,.315,1.304),Vector3(1.19,.621,.439),POME,true,0.,"fabric")
	r.prop("rug",q+Z*1.172,0.,POME,CREAM)
	r.prop("lamp",q-X*2.027+Z*.087,0.,COBALT,HONEY)
	r.prop("lamp",q+X*2.027+Z*.087,0.,COBALT,HONEY)
	linen.curtain(p(-4.875,2.427,-4.678),0.,5.141,2.385,POME)
	r.label(p(-4.874,1.977,-4.547),"THE  COURT  SESSIONS",.251,CREAM)
	# Paired seats, one forgotten programme.
	for j in 2:
		for x in [-7.02,-6.155,-5.31,-3.29,-2.43,-1.56]:
			r.prop("chair",foot(x,1.281+j*1.362),PI,POME,"c97949")
	r.prop("book",p(-3.28,.493,2.674),.351,CLAY)
	r.prop("plant",foot(-8.185,-3.791),0.,LAKE)
	# Dressing station and props.
	divide(foot(-8.567,-4.806),foot(-8.567,-.757),"d1966e")
	divide(foot(-8.567,1.644),foot(-8.567,4.819),"d1966e")
	r.prop("cabinet",foot(-9.793,-4.453),0.,NUT)
	r.prop("desk",foot(-10.284,4.235),PI,NUT)
	r.prop("chair",foot(-10.584,3.168),0.,POME,CREAM)
	r.box(p(-10.284,1.541,4.766),Vector3(1.564,1.037,.131),NUT)
	r.box(p(-10.284,1.541,4.688),Vector3(1.284,.828,.036),"529597",false,0.,"glass")
	for j in 8:r.box(p(-10.979+.197*j,2.016,4.679),Vector3(.108,.108,.106),CREAM,false,0.,"warm")
	flush(-9.768,.981)
	r.prop("plant",foot(3.542,-4.152),0.,POME)
	linen.sofa(foot(1.216,-4.085),0.,COBALT,CLAY,3)
	r.prop("table",foot(1.305,3.739),PI,NUT)
	crock(p(1.847,.78,3.766),1.038,POME,true)
	for j in 4:r.prop("book",p(.929,.781+j*.051,3.723),.113*j,"884433")
	gallery.masks(p(4.344,1.627,2.784),-PI*.5,POME,HONEY)
	var lane:=foot(side,0.)
	return [lane,spot("Performance",-.779,0.,-4.884,1.14,-3.37),
		spot("Keyboard",-4.981,-.247,-4.8,1.198,-3.147),foot(-7.971,.145),
		spot("Dressing room",-9.826,.145,-10.127,1.284,4.28),foot(-7.971,.145),lane]

func casa()->Array:
	level(3)
	entrance(4.461,0.,1.886,"d7b89a",COBALT,"401  •  CASA")
	kitchen_run()
	flush(1.713,-2.515)
	flush(-2.58,2.366)
	flush(-8.561,-2.503)
	flush(-7.301,2.371)
	flush(-3.355,-2.042)
	r.prop("table",foot(.957,-2.273),0.,NUT,CREAM)
	for d in [-1.,1.]:
		r.prop("chair",foot(.957+1.332*d,-2.182),-PI*.5*d,CLAY,CREAM)
		r.prop("mug",p(.957+.593*d,.781,-2.193),.231,POME)
	crock(p(.833,.785,-2.46),.507,LAKE,true)
	divide(foot(-1.724,-4.819),foot(-1.724,-1.08),LAKE)
	divide(foot(-5.992,-4.819),foot(-5.992,-1.08),LAKE)
	divide(foot(-5.992,-1.08),foot(-5.019,-1.08),LAKE)
	divide(foot(-3.207,-1.08),foot(-1.724,-1.08),LAKE)
	r.door(foot(-4.113,-1.08),1.812,2.341,"825244",0.,false,false)
	r.box(p(-4.113,2.395,-1.08),Vector3(1.812,.11,.16),LAKE,true)
	r.prop("toilet",foot(-4.166,-4.323),0.,CREAM,"d2b183")
	r.prop("sink",foot(-2.162,-2.542),-PI*.5,NUT,CREAM)
	r.box(p(-1.852,1.617,-2.542),Vector3(.071,.961,1.051),COBALT)
	r.box(p(-1.895,1.617,-2.542),Vector3(.023,.812,.939),"69a3a5",false,0.,"glass")
	r.box(p(-5.339,.202,-3.421),Vector3(1.002,.417,2.33),CREAM,true,0.,"tile")
	r.box(p(-5.339,.416,-3.421),Vector3(.874,.067,2.123),LAKE)
	for j in 7:r.box(p(-4.812,1.232,-4.427+.163*j),Vector3(.083,1.943,.168),CREAM if j%2==1 else COBALT,false,0.,"fabric")
	# The patio home of the students running Sunday's produce exchange.
	r.prop("rug",foot(.937,2.901),0.,LAKE,CREAM)
	linen.sofa(foot(.825,4.146),PI,POME,HONEY,1)
	linen.sofa(foot(3.577,2.648),-PI*.5,POME,HONEY,3)
	r.prop("lamp",foot(2.914,4.329),0.,NUT,HONEY)
	r.prop("tv",foot(-1.863,2.899),PI*.5,NUT,HONEY)
	r.prop("plant",foot(-1.691,4.241),0.,COBALT)
	r.prop("shelf",foot(-4.396,4.508),PI,NUT,LAKE)
	r.prop("chair",foot(-4.115,2.986),.197,CLAY)
	divide(foot(-5.992,1.407),foot(-5.992,4.818),CLAY)
	arch(-5.992,.166,HONEY)
	linen.bed(foot(-9.912,-3.255),0.,LAKE,HONEY,1)
	linen.bed(foot(-9.912,3.255),PI,COBALT,CREAM,4)
	r.prop("cabinet",foot(-7.167,4.346),PI,NUT)
	r.prop("desk",foot(-7.427,-4.343),0.,NUT,HONEY)
	gallery.study(p(-7.427,.782,-4.343),0.,POME)
	r.prop("book",p(-7.193,.784,-4.275),.367,CLAY)
	r.prop("chair",foot(-7.191,-3.282),2.935,POME)
	r.prop("lamp",foot(-8.517,3.917),0.,NUT,HONEY)
	r.prop("rug",foot(-8.038,.146),0.,POME,HONEY)
	r.box(p(-6.117,1.533,2.768),Vector3(.104,1.239,2.157),LAKE)
	r.label(p(-6.189,1.733,2.768),"SWAP   /   SUNDAY",.173,CREAM,-PI*.5)
	r.label(p(-6.189,1.344,2.768),"5TH FLOOR   •   10 AM",.128,HONEY,-PI*.5)
	var lane:=foot(side,0.)
	return [lane,spot("Casa living",.396,0.,.484,1.03,3.673),foot(-4.113,0.),
		spot("Casa bath",-4.113,-2.265,-3.402,1.03,-4.007),foot(-4.113,0.),
		spot("Roommates",-8.31,.113,-10.98,1.37,-.54),lane]

func tree(q:Vector3,k:int):
	r.cyl(q+U*.25,.614,.524,CLAY)
	r.cyl(q+U*.51,.724,.109,NUT)
	r.cyl(q+U*.561,.598,.031,"412e2b")
	r.cyl(q+U*.936,.134,.816,NUT)
	for j in 8:
		var a:=j*2.392+k
		var d:=Vector3(cos(a),0.,sin(a))
		var end:=q+U*(1.365+.537*j/8.)+d*.452
		r.beam(q+U*(1.057+.357*j/8.),end,.051,NUT)
		r.ball(end,Vector3(.623,.628,.598),["34714c","618338","729433","41784c"][j%4])
		r.ball(end+d*.267-U*.083,Vector3.ONE*.176,"f57022" if k%2==1 else "f5c831")
	r.ball(q+U*1.942,Vector3(.901,.56,.826),"588b48")
	g._round_solid(q+U*.653,.671,1.31,false)

func garden()->Array:
	level(4)
	entrance(4.461,0.,1.886,"cb9c68","2d7258","501  •  GARDEN")
	flush(1.705,2.258)
	flush(-1.285,-2.219)
	flush(-6.782,2.341)
	flush(-9.116,-2.58)
	medallion(-4.173,0.,3.602)
	# A winter garden behind the public room. Grow lights skim the ceiling.
	for x in [-9.532,-5.793,-2.537,1.692]:
		r.box(p(x,ceiling-.073,-2.906),Vector3(2.366,.146,.389),LAKE)
		r.box(p(x,ceiling-.153,-2.906),Vector3(2.163,.036,.242),"f8ffce",false,0.,"warm")
	for j in 4:
		tree(foot(-10.154+3.482*j,-3.241),j)
		tree(foot(-10.154+3.482*j,3.514),j+1)
	r.prop("sink",foot(3.552,-4.334),0.,LAKE,CREAM)
	r.prop("cabinet",foot(4.012,-2.509),-PI*.5,NUT)
	r.prop("desk",foot(2.936,3.944),PI,NUT)
	r.prop("chair",foot(3.216,2.957),0.,POME)
	r.prop("book",p(3.283,.781,3.976),.12,LAKE)
	crock(p(2.472,.785,3.965),.826,COBALT,true)
	# Seed packets and folded shelf cards.
	r.prop("table",foot(-9.306,0.),PI*.5,NUT,HONEY)
	for j in 5:
		var q:=p(-9.306,.818,-.619+.301*j)
		r.box(q,Vector3(.652,.087,.262),NUT)
		for d in [-1.,1.]:
			r.piece("b",q+X*.166*d+U*.146,Vector3(.237,.247,.042),FLOWERS[j],Basis(U,.466*d)*Basis(X,-.15),"fabric")
			r.ball(q+X*.163*d+U*.186+Z*.031,Vector3(.099,.101,.035),CREAM)
	r.box(p(-11.257,1.451,0.),Vector3(.076,1.541,2.213),LAKE)
	r.label(p(-11.193,1.716,0.),"SEED   SWAP",.243,CREAM,PI*.5)
	r.label(p(-11.193,1.367,0.),"TAKE A PACKET",.147,HONEY,PI*.5)
	r.label(p(-11.193,1.13,0.),"BRING BACK FRUIT",.145,HONEY,PI*.5)
	for j in 3:
		var x:float=-8.481+3.47*j
		r.prop("counter",foot(x,-3.762),0.,NUT,CREAM)
		r.prop("counter",foot(x,3.776),PI,NUT,CREAM)
		for k in 3:
			crock(p(x-.554+k*.532,.942,-3.716),.823,[LAKE,POME,HONEY][k],true)
			var q:=p(x-.554+k*.532,.943,3.776)
			r.box(q+U*.073,Vector3(.451,.129,.457),CLAY,false,0.,"oak")
			for i in 5:
				r.ball(q+Vector3(.133*cos(i*2.45),.174+.057*(i%2),.124*sin(i*2.45)),Vector3.ONE*.172,[HONEY,"ef6924","90af38"][k])
	var lane:=foot(side,0.)
	return [lane,spot("Court grove",-1.094,0.,-4.517,1.145,-3.227),spot("Seed exchange",-6.693,0.,-10.812,1.31,.2),lane]

func playbill(at:Vector3,yaw:float,top:String,subline:String,col:String):
	var b:=Basis(U,yaw)
	r.box(at,Vector3(1.075,1.386,.06),NUT,false,yaw,"oak")
	r.box(at+b.z*.043,Vector3(.992,1.291,.041),col,false,yaw,"fabric")
	r.label(at+b.z*.072+U*.467,top,.148,CREAM,yaw)
	r.label(at+b.z*.072-U*.441,subline,.103,HONEY,yaw)
	for i in 7:
		var q:=at+b*Vector3((i-3)*.117,-.01,.075)
		r.box(q,Vector3(.076,.163+.427*absf(sin(i*1.85)),.019),HONEY if i%2==0 else CREAM,false,yaw)

func case_at(at:Vector3):
	r.box(at+U*.521,Vector3(.296,1.034,.428),"472d30",true)
	r.ball(at+U*.436,Vector3(.372,.802,.752),"452b2d")
	r.ball(at+U*.911,Vector3(.367,.62,.606),"452b2d")
	r.box(at+U*1.335,Vector3(.217,.886,.192),"452b2d")
	for i in 3:r.box(at+U*(.288+.332*i)+X*.181,Vector3(.036,.089,.108),HONEY)
	r.box(at+Z*.296+U*.992,Vector3(.064,.172,.078),NUT)

func bath_detail():
	# Towel racks, decanted soap, linen cupboard and woven floor mat.
	r.beam(p(-3.162,1.58,-4.553),p(-2.218,1.58,-4.553),.049,HONEY)
	for i in 2:
		var x:float=-3.083+.438*i
		r.box(p(x,1.263,-4.506),Vector3(.367,.691,.074),CLAY if i==0 else COBALT,false,0.,"fabric")
		r.box(p(x,1.021,-4.46),Vector3(.363,.074,.028),CREAM)
		r.beam(p(x,1.58,-4.574),p(x,1.58,-4.819),.033,HONEY)
	for i in 4:
		var q:=p(-5.568+.123*i,.457,-4.211)
		r.cyl(q+U*.101,.094,.194,FLOWERS[i])
		r.cyl(q+U*.21,.062,.038,CREAM)
	for i in 2:
		var q:=p(-2.121+.139*i,.953,-2.133)
		r.cyl(q+U*.112,.098,.223,CLAY if i==1 else LAKE)
		r.cyl(q+U*.243,.047,.049,CREAM)
	r.box(p(-3.342,.042,-2.492),Vector3(1.363,.052,1.506),CLAY,false,0.,"rug")
	for d in [-1.,1.]:r.box(p(-3.342+.538*d,.075,-2.492),Vector3(.032,.014,1.492),CREAM)

func extras():
	level(0)
	# Tea menu lettering, storage and a bowl of sugared citrus.
	playbill(p(-11.234,1.599,-3.401),PI*.5,"CITRUS","TODAY   75¢",CLAY)
	r.prop("shelf",foot(-10.892,1.652),PI*.5,NUT,LAKE)
	r.prop("book",p(-7.351,.785,2.667),.356,POME)
	r.prop("plant",foot(-6.168,4.211),0.,LAKE)
	for j in 6:
		var col:String=HONEY if j%2==1 else CLAY
		r.ball(p(-10.828+.116*cos(2.396*j),1.018+.07*(j%2),-.025+.103*sin(2.396*j)),Vector3.ONE*.151,col)
	r.box(p(-10.816,.984,-.021),Vector3(.399,.088,.406),LAKE)
	level(1)
	# Paint station, numbered glaze cards, thrown test rings and a drying rack.
	for j in 4:
		var q:=p(-5.701,1.682+(j%2)*.132,-3.889+j*.713)
		r.box(q,Vector3(.065,.832,.581),CREAM)
		r.beam(q+X*.028,q+X*.063,.386,[HONEY,COBALT,CLAY,LAKE][j])
		r.label(q+X*.054-U*.284,"#0%d"%(j+1),.084,NUT,PI*.5)
	r.prop("shelf",foot(-5.448,3.266),PI*.5,NUT,LAKE)
	for j in 3:
		var x:float=-10.629+j*.821
		r.box(p(x,1.723,4.734),Vector3(.579,.742,.076),CLAY if j%2==0 else LAKE)
		r.box(p(x,1.723,4.689),Vector3(.477,.622,.053),CREAM)
		r.beam(p(x,1.806,4.651),p(x,1.806,4.615),.278,FLOWERS[j+1])
		r.label(p(x,1.57,4.628),"0%d"%(j+1),.095,NUT,PI)
	r.prop("plant",foot(-10.621,4.142),0.,HONEY)
	r.prop("rug",foot(-9.214,2.114),PI*.5,POME,CREAM)
	r.prop("chair",foot(-9.084,3.998),PI,LAKE,CREAM)
	gallery.plate(p(-6.112,1.562,2.863),-PI*.5,CLAY,HONEY,1)
	gallery.plate(p(.197,1.689,4.723),PI,LAKE,CREAM,3)
	level(2)
	playbill(p(-8.444,1.594,-2.897),PI*.5,"QUARTET","FRI    7 PM",COBALT)
	playbill(p(-8.444,1.49,3.264),PI*.5,"THE ENCORE","SUNDAY",POME)
	playbill(p(-11.193,1.464,1.581),PI*.5,"TOSCA","SOLD OUT",POME)
	playbill(p(-11.193,1.464,2.913),PI*.5,"CARMEN","LAST NIGHT",LAKE)
	case_at(foot(-7.586,-3.719))
	case_at(foot(-10.861,-2.782))
	gallery.masks(p(-8.682,1.545,3.127),-PI*.5,POME,HONEY)
	r.prop("shelf",foot(-8.961,-2.023),-PI*.5,NUT,POME)
	r.prop("rug",foot(-10.019,2.511),PI*.5,POME,CREAM)
	crock(p(-10.814,.786,4.195),.667,LAKE,true)
	r.prop("book",p(-9.862,.784,4.063),.123,POME)
	for j in 4:
		var q:=p(-10.192+.12*j,.788,4.463)
		r.cyl(q+U*.05,.096,.097,FLOWERS[j])
		r.cyl(q+U*.124,.084,.052,HONEY)
	level(3)
	bath_detail()
	gallery.grove(p(.762,1.646,4.733),PI,COBALT,HONEY,1)
	gallery.plate(p(4.338,1.717,2.836),-PI*.5,LAKE,CREAM,0)
	gallery.grove(p(-6.108,1.649,-2.778),-PI*.5,POME,CREAM,3)
	r.prop("shelf",foot(-11.002,.449),PI*.5,NUT,CREAM)
	r.prop("plant",foot(-8.599,-3.821),0.,LAKE)
	r.prop("lamp",foot(-6.694,3.161),0.,CLAY,HONEY)
	r.prop("table",foot(.921,2.476),0.,NUT,CREAM)
	r.prop("mug",p(1.394,.781,2.483),0.,POME)
	r.prop("book",p(.411,.781,2.472),.119,LAKE)
	level(4)
	gallery.grove(p(-11.202,1.638,-2.672),PI*.5,LAKE,HONEY,5)
	gallery.plate(p(-11.202,1.638,2.858),PI*.5,POME,HONEY,2)
	r.prop("rug",foot(-8.271,.02),PI*.5,LAKE,HONEY)
	r.prop("shelf",foot(4.116,2.113),-PI*.5,NUT,HONEY)
	for i in 3:
		var x:float=-9.49+3.387*i
		r.beam(p(x,2.287,3.231),p(x+1.86,2.287,3.231),.044,NUT)
		for j in 4:
			var q:=p(x+.271+j*.447,2.194,3.231)
			r.cyl(q,.105,.243,NUT)
			r.ball(q-U*.156,Vector3.ONE*.185,HONEY)

func last_details():
	level(0)
	var n:=0
	for z in [-3.257,-2.128,-1.074,.003]:
		var q:=foot(-9.704,z)
		r.cyl(q+U*.076,.437,.091,NUT)
		r.cyl(q+U*.332,.114,.468,HONEY)
		r.cyl(q+U*.276,.251,.041,NUT)
		r.cyl(q+U*.561,.543,.14,COBALT if n%2==0 else CLAY)
		r.cyl(q+U*.582,.566,.028,CREAM)
		g._round_solid(q+U*.337,.518,.604,false)
		n+=1
	level(3)
	# Linen blinds stop just below the top row of transom glass.
	r.box(p(-2.166,2.229,-4.735),Vector3(.806,.092,.07),NUT)
	for i in 13:
		r.piece("b",p(-2.163,2.156-.102*i,-4.741),Vector3(.788,.121,.083),CREAM if i%2==1 else "c49e6b",Basis(X,.443),"fabric")
	var q:=foot(-2.244,-3.889)
	r.cyl(q+U*.342,.572,.657,NUT)
	for i in 5:r.cyl(q+U*(.077+i*.138),.591,.041,"be854e")
	for i in 9:
		var a:=i*TAU/9.
		r.box(q+Vector3(cos(a)*.29,.344,sin(a)*.29),Vector3(.029,.671,.026),HONEY)
	for j in 4:
		var b:=Basis(U,1.63*j)*Basis(Z,.166*sin(j))
		r.piece("s",q+U*(.674+.058*j),Vector3(.527,.142,.394),[COBALT,CLAY,CREAM,LAKE][j],b,"fabric")
	r.piece("b",q+U*.593-X*.293,Vector3(.052,.492,.244),COBALT,Basis(Z,-.11),"fabric")
	g._round_solid(q+U*.324,.569,.658,false)
	r.prop("lamp",foot(-10.847,-1.419),0.,NUT,HONEY)
	gallery.plate(p(-11.233,1.723,-2.112),PI*.5,COBALT,HONEY,4)
	gallery.grove(p(-11.233,1.723,2.671),PI*.5,LAKE,CLAY,0)

# Revolved profiles keep the silhouettes of the kiln pieces distinct. Four
# meshes serve all tables and shelves. Each carries a foot and folded rim.
const PROFILE:=[
	[[.07,0.],[.108,.019],[.122,.107],[.204,.297],[.196,.361],[.117,.419],[.124,.464],[.115,.492],[.087,.492],[.089,.429]],
	[[.149,.0],[.174,.023],[.176,.318],[.162,.383],[.179,.403],[.143,.403],[.14,.346]],
	[[.083,.0],[.139,.033],[.201,.159],[.168,.296],[.067,.407],[.063,.554],[.102,.59],[.072,.61],[.039,.601],[.042,.532]],
	[[.081,.0],[.109,.034],[.132,.067],[.23,.204],[.231,.246],[.207,.267],[.184,.253],[.189,.211],[.096,.084],[.0,.076]]
]

func wheel():
	for k in PROFILE.size():
		var key:="court_clay_%d"%k
		if g.meshes.has(key):continue
		var tool:=SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 14:
			var a:=float(i)*TAU/14.
			var b:=float(i+1)*TAU/14.
			var da:=Vector3(cos(a),0.,sin(a))
			var db:=Vector3(cos(b),0.,sin(b))
			for j in PROFILE[k].size()-1:
				var from:Array=PROFILE[k][j]
				var to:Array=PROFILE[k][j+1]
				var l:Vector3=da*from[0]+U*from[1]
				var m:Vector3=db*from[0]+U*from[1]
				var n:Vector3=da*to[0]+U*to[1]
				var o:Vector3=db*to[0]+U*to[1]
				g._tri(tool,l,m,n,Color.WHITE)
				if to[0]>.0:g._tri(tool,m,o,n,Color.WHITE)
		g.meshes[key]=tool.commit()

func ceramic(at:Vector3,s:float,col:String,kind:int):
	var key:="court_clay_%d"%kind
	r.piece(key,at,Vector3.ONE*s,col,Basis.IDENTITY,"plain")
	var band:Vector3=[Vector3(.329,.408,.058),Vector3(.265,.365,.043),Vector3(.163,.4,.043),Vector3(.212,.474,.031)][kind]
	r.cyl(at+U*band.x*s,band.y*s,band.z*s,CREAM)
	r.cyl(at+U*(band.x+.042)*s,(band.y-.012)*s,.016*s,HONEY)
	if kind==3:return
	var top:float=[.447,.358,.577][kind]
	var lip:float=[.189,.288,.104][kind]
	r.cyl(at+U*top*s,lip*s,.018*s,"50362f")
	if kind==1:
		for i in 8:
			var a:=i*PI/8.
			var b:=(i+1)*PI/8.
			var q:=at+U*.22*s+Z*.168*s
			r.beam(q+Vector3(0.,.111*cos(a),.102*sin(a))*s,q+Vector3(0.,.111*cos(b),.102*sin(b))*s,.044*s,col)

func home_touch():
	level(0)
	# Tea tins and the curved gooseneck of a communal samovar.
	r.box(p(-11.114,1.67,3.228),Vector3(.331,.071,1.758),NUT,false,0.,"oak")
	r.box(p(-11.10,1.381,3.174),Vector3(.377,.457,1.874),LAKE,false,0.,"tile")
	for j in 5:
		var q:=p(-11.026,1.714,2.584+.321*j)
		r.cyl(q+U*.127,.21,.251,[HONEY,LAKE,CLAY,POME,COBALT][j])
		r.cyl(q+U*.27,.229,.074,NUT)
		r.cyl(q+U*.143,.215,.043,CREAM)
	for z in [-2.721,2.823]:
		var lamp:=p(-7.521,1.886,z)
		r.beam(lamp,p(-7.521,ceiling,z),.027,NUT)
		r.cyl(lamp,.376,.169,COBALT)
		r.cyl(lamp-U*.074,.457,.063,HONEY)
		r.box(lamp-U*.118,Vector3(.23,.084,.239),"ffd97e",false,.754,"warm")
		r.light(lamp-U*.251,"ffd197",.809,2.279)
	# Framed vertical mosaic inset along the café wall.
	for d in [-1.,1.]:
		var pos:=p(-4.978,1.292,3.177*d)
		r.box(pos,Vector3(.069,1.702,1.968),NUT)
		r.box(pos-X*.043,Vector3(.038,1.612,1.865),CREAM)
		for i in 4:
			for j in 3:
				var q:=pos+Vector3(-.074,.481*(j-1),.46*(i-1.5))
				var b:=Basis(X,PI*.25)
				r.piece("b",q,Vector3(.051,.302,.302),[LAKE,CLAY,HONEY,COBALT][(i+3*j)%4],b,"plain")
				r.beam(q-X*.023,q-X*.077,.167,CREAM)
				r.beam(q-X*.079,q-X*.088,.092,CLAY if i%2==0 else LAKE)
	level(1)
	# Easel, study of the citrus trees, and glazing station.
	easel(foot(-10.717,-.782))
	r.box(p(-11.223,1.615,-3.441),Vector3(.113,1.338,1.964),NUT,false,0.,"oak")
	r.box(p(-11.14,1.613,-3.441),Vector3(.089,1.213,1.834),"9e6642",false,0.,"fabric")
	for i in 5:
		var q:=p(-11.077,1.561+.224*sin(i*4.43),-4.057+.318*i)
		r.piece("b",q,Vector3(.034,.612,.39),CREAM,Basis(X,.115*sin(i*3.86)),"fabric")
		r.beam(q+X*.027,q+X*.052,.261,[LAKE,HONEY,POME,CLAY,COBALT][i])
		r.ball(q+X*.043+U*.217,Vector3.ONE*.047,NUT)
	for d in [-1.,1.]:
		linen.curtain(p(-9.447+d*.786,2.318,-4.659),0.,.581,1.935,CLAY,d)
	r.prop("plant",foot(-6.552,-2.23),0.,COBALT)
	r.prop("plant",foot(-9.998,3.111),0.,CLAY)
	r.box(p(-6.218,.392,1.973),Vector3(.542,.73,.618),NUT,true,0.,"oak")
	crock(p(-6.259,.762,1.973),.912,COBALT,true)
	# A small platform with matching clay bowl, bench and drying sponge.
	r.prop("rug",foot(-3.201,-2.905),0.,CLAY,HONEY)
	r.box(p(-3.514,.142,-1.969),Vector3(.631,.286,.53),NUT,true,0.,"oak")
	r.ball(p(-3.527,.333,-1.861),Vector3(.274,.093,.208),HONEY)
	r.cyl(p(-3.507,.352,-2.111),.217,.106,LAKE)
	level(2)
	# Heavy velvet and faceted acoustic paneling frame the seated audience.
	for i in 5:
		var x:float=-7.743+i*1.821
		var c0:="5d3242" if i%2==0 else POME
		var q:=p(x,1.204,4.661)
		if i==2:
			for d in [-1.,1.]:linen.curtain(q+Vector3(.67*d,1.141,-.047),PI,.71,2.201,POME,-d)
			continue
		r.box(q,Vector3(1.752,2.293,.134),c0,false,0.,"fabric")
		for j in 7:
			var x0:float=(j-3)*.23
			r.box(q+Vector3(x0,0.,-.101),Vector3(.119,2.161,.088),NUT,false,.24*sin(j*1.517),"oak")
		var lamp:=q-Z*.216+U*.426
		r.box(lamp,Vector3(.168,.562,.152),HONEY)
		r.box(lamp-Z*.089,Vector3(.12,.453,.059),"ffac66",false,0.,"warm")
		r.light(lamp-Z*.251,"ffc474",.612,2.172)
	for i in 3:
		var z:float=1.961+i*.569
		r.box(p(-4.344,.043,z),Vector3(1.309,.055,.578),POME,false,0.,"rug")
		for d in [-1.,1.]:
			r.box(p(-4.344+d*.529,.079,z),Vector3(.057,.019,.563),HONEY)
	r.box(p(-4.901,ceiling-.069,-2.211),Vector3(6.141,.113,.127),NUT)
	for j in 3:
		var q:=p(-6.757+1.681*j,ceiling-.17,-2.212)
		r.beam(q,q+Vector3(0.,-.198,-.162),.207,"37232c")
		r.beam(q+Vector3(0.,-.195,-.156),q+Vector3(0.,-.212,-.179),.162,CREAM)
		r.light(q-U*.297-Z*.233,"ffb26e" if j!=1 else "f9ecac",.876,2.94)
	level(3)
	# Dorm trunks with contrasting straps, bags and a wicker pot.
	for d in [-1.,1.]:
		var q:=foot(-8.589,d*2.891)
		r.box(q+U*.226,Vector3(.714,.417,.979),NUT,true,0.,"oak")
		r.box(q+U*.427,Vector3(.736,.138,.997),CLAY if d<0 else LAKE,false,0.,"fabric")
		for k in [-1.,1.]:
			r.box(q+U*.268+Z*.342*k,Vector3(.741,.463,.064),HONEY)
			r.box(q+U*.421+Z*.342*k+X*.38,Vector3(.032,.083,.082),NUT)
		r.prop("book",q+U*.502,.351*d,CLAY if d<0 else COBALT)
		r.prop("mug",q+U*.501+Z*.312,0.,CREAM)
	r.prop("plant",foot(-9.467,1.518),0.,COBALT)
	linen.curtain(p(-9.423,2.349,-4.642),0.,1.476,1.431,"c88351",.923)
	level(4)
	# Cedar trellises make the planted alcoves read as a working grow room.
	for d in [-1.,1.]:
		for k in 3:
			var x:float=-9.527+3.518*k
			for j in 5:
				r.box(p(x+j*.518,1.224,d*4.651),Vector3(.061,2.379,.067),NUT)
			for j in 4:
				var q:=p(x+1.018,.631+.411*j,d*4.605)
				r.box(q,Vector3(2.166,.059,.074),HONEY)
				for i in 3:
					var stem:=q+Vector3(-.764+.727*i,.018,-.063*d)
					r.piece("s",stem,Vector3(.156,.29,.102),["448344","74a538","588546"][(i+j)%3],Basis(Z,.694*sin(i+j*1.631)),"plain")

func easel(q:Vector3):
	for d in [-1.,1.]:r.beam(q+Z*.416*d+X*.151+U*.039,q+Z*.097*d+U*1.767,.069,NUT)
	r.beam(q-X*.308,q+U*1.688,.054,NUT)
	r.box(q+U*.81+X*.171,Vector3(.211,.081,1.018),NUT)
	r.box(q+U*1.324+X*.164,Vector3(.088,1.041,.818),CREAM)
	r.box(q+U*1.321+X*.217,Vector3(.034,.932,.709),"498983",false,0.,"fabric")
	r.beam(q+U*1.582+X*.231+Z*.116,q+U*1.582+X*.273+Z*.116,.219,HONEY)
	for j in 3:
		var stem:=q+X*.26+Z*(.211*j-.217)+U*(1.086+j*.074)
		r.box(stem-U*.076,Vector3(.021,.262,.03),NUT)
		r.beam(stem,stem+X*.024,.209,["40633d","6a923c","94af39"][j])
	g._solid(q+U*.807,Vector3(.488,1.612,.761),false)
