extends "res://world/house_detail.gd"
## A cataloguer of the old orange groves, now down to one tree and a
## year-round supply of marmalade for the neighbors.
const SHAKER:="347069"
const MINT:="88ba9e"
const HONEY:="d68f45"
const PAPER:="fbefcf"
const NUT:="79412d"
const RED:="b52c3b"

func build():
	ceiling_panel(-9.25,9.25,-5.7,5.35,"ffe1bc")
	ceiling_panel(-9.25,-2.57,5.35,6.56,"ffe1bc")
	floor_panel(-9.25,-2.57,5.35,6.56,"c7834f")
	floor_panel(-9.25,9.25,-.837,5.35,"c7834f")
	floor_panel(-9.25,-5.65,-5.7,-.837,"7bafab","tile")
	floor_panel(-5.65,.041,-5.7,-.837,"bf784c")
	floor_panel(.041,9.25,-5.7,-.837,"e3b383","tile")
	face(6.56,-9.25,-2.57,[[-5.28,1.56,1.145,2.835]])
	face(5.35,-2.57,9.25,[[-1.37,1.738,0.,2.64,RED,false],[2.95,3.854,.677,2.973,""],[7.68,1.56,1.145,2.835]])
	side(-2.57,5.35,6.38,1.)
	side(-9.25,-5.52,6.38,-1.,[[-3.216,1.2,1.974,2.73],[.642,1.84,1.185,2.72],[3.664,1.87,1.185,2.72]],"97b998")
	side(9.25,-5.52,5.17,1.,[[-3.113,1.991,1.216,2.71],[2.133,2.24,1.185,2.72]],"8eaf97")
	face(-5.7,-9.25,9.25,[[-7.063,1.283,1.913,2.718],[-1.408,1.473,1.131,2.76],[1.576,1.74,0.,2.58,SHAKER,true],[5.956,1.942,1.234,2.751]],true,"95beae")
	divider(true,-5.65,-5.52,-.837,[],"71a29b")
	divider(true,.041,-5.52,-.837,[],"9cbca1")
	divider(false,-.837,-9.07,9.07,[[-7.146,1.82,MINT],[-2.392,1.814,"a55f42"],[1.58,2.355],[6.971,2.67]],"dca670")
	_bay()
	_lounge()
	_citrus()
	_collection()
	_keepsakes()
	_nursery()
	_porch()
	_sketches()
	_grove()
	_marmalade()
	_circuit()
	r.end()

func _bay():
	# The diamond grille in bibber.gd is flush against the forward pane.
	# Both cheeks are glazed down to the built-in reading seat.
	var p:=Vector3(2.95,1.823,6.115)
	r.window(p,2.064,2.299,0.,"fceec5")
	r.slab(p-Y*1.502-Z*.456,Vector3(2.117,.724,1.081),paint,"plaster")
	r.box(p-Y*1.11-Z*.752,Vector3(2.747,.143,1.42),SHAKER,true,0.,"fabric")
	r.box(p-Y*1.47-Z*1.21,Vector3(2.693,.644,.477),NUT,true,0.,"oak")
	for d in [-1.,1.]:
		var a:Vector3=p+X*1.017*d
		var b:=Vector3(2.95+1.912*d,1.823,5.278)
		var yaw:=atan2(.837*d,.895)
		r.window((a+b)*.5,a.distance_to(b),2.301,yaw,"fff1ce")
		r.box((a+b)*.5-Y*1.508,Vector3(a.distance_to(b),.739,.179),paint,true,yaw,"plaster")
		c._box(a,Vector3(.161,2.36,.166),"faf1d9")
		c._box(b,Vector3(.167,2.372,.186),"faf1d9")
		var cushion:=Vector3(2.95+d*.869,.964,5.578)
		var turn:=Basis.from_euler(Vector3(.071,-d*.592,d*.19))
		r.piece("s",cushion,Vector3(.592,.482,.204),HONEY,turn,"fabric")
		for j in 8:
			var q:=float(j)*TAU/8.
			r.piece("s",cushion+turn*Vector3(.136*cos(q),.109*sin(q),-.084),Vector3(.058,.171,.021),PAPER,turn*Basis(Z,q+PI*.5),"fabric")
		r.ball(cushion-turn.z*.108,Vector3.ONE*.064,RED)
	c._footprint(Vector3(2.95,1.58,5.72),Vector3(3.11,3.16,1.06))
	r.prop("book",Vector3(2.746,.806,5.109),.366,"20394a",PAPER)
	r.prop("plant",Vector3(4.962,0,4.568),0.,RED)
	r.prop("shelf",Vector3(5.994,0,4.873),PI,NUT,HONEY)
	r.prop("lamp",Vector3(1.12,0.,4.627),0.,HONEY,"e7c97f")
	rug(Vector3(3.235,0,3.202),3.481,1.606,"316663","debf78")
	pendant(3.414,3.278,.326,SHAKER,"ffedb6",1.137)
	awning(7.68,4.932,1.529,2.923,"d07b49")
	r.prop("desk",Vector3(8.378,0,2.564),-PI*.5,NUT,HONEY)
	r.prop("chair",Vector3(7.546,0,2.867),PI*.471,SHAKER,PAPER)
	paper(Vector3(8.245,.792,2.636),1.43,"526167")
	r.prop("mug",Vector3(8.31,.792,2.063),.39,HONEY,PAPER)
	# A pressed flower, sandwiched between album pages.
	r.prop("book",Vector3(8.231,.793,3.129),.084,"337269",PAPER)
	r.beam(Vector3(8.175,.878,3.045),Vector3(8.219,.877,3.217),.012,"485e3a")
	for i in 6:r.ball(Vector3(8.212+.041*cos(i*PI/3.),.89,3.206+.038*sin(i*PI/3.)),Vector3(.046,.023,.046),"ffcf4a")
	pendant(7.286,1.113,.453,"b87345","ffe5be",1.26)

func _lounge():
	hall_mat(Vector3(-1.362,0.,4.612),SHAKER)
	awning(-5.28,6.189,1.664,2.98,"43777e")
	r.prop("tv",Vector3(-8.706,0,2.265),PI*.5,NUT,"9d7350")
	r.prop("sofa",Vector3(-4.141,0,3.395),-PI*.5,"246470","f9be59")
	rug(Vector3(-6.452,0,3.196),3.274,4.206,"f2c781","943d37")
	r.prop("shelf",Vector3(-8.644,0,5.609),PI*.5,NUT,"ddb65f")
	r.prop("cabinet",Vector3(-3.471,0,5.96),PI,SHAKER,PAPER)
	r.prop("plant",Vector3(-6.995,0,5.881),0.,RED)
	r.prop("lamp",Vector3(-3.879,0,1.676),0.,NUT,"ffbd56")
	r.prop("chair",Vector3(-6.973,0,4.821),2.437,"894c31",MINT)
	# Short turned table, one upside-down paperback and tea gone cold.
	var coffee:=Vector3(-5.922,.47,3.253)
	r.box(coffee,Vector3(.768,.127,1.592),"915433",true,0.,"oak")
	for i in [-1.,1.]:
		var base:Vector3=coffee+Z*.512*i
		r.cyl(base-Y*.209,.177,.413,NUT)
		r.cyl(base-Y*.389,.421,.083,NUT)
	r.prop("book",coffee+Y*.075+Z*.243,.157,RED,PAPER)
	r.prop("mug",coffee+Y*.075-Z*.494,.496,SHAKER,PAPER)
	pendant(-6.3,2.747,.446,NUT,"ffddac",1.355)
	pendant(-1.411,1.779,.31,SHAKER,"ffedc0",.916)

func _citrus():
	# A low rack of preserves above the prep counter.
	r.prop("counter",Vector3(3.759,0,-5.131),0.,SHAKER,PAPER)
	r.prop("counter",Vector3(5.361,0,-5.131),0.,SHAKER,PAPER)
	r.prop("sink",Vector3(6.722,0,-5.131),0.,SHAKER,PAPER)
	r.prop("counter",Vector3(8.087,0,-5.131),0.,SHAKER,PAPER)
	range_top(Vector3(8.087,0,-5.131),"a58157")
	r.prop("fridge",Vector3(.54,0,-2.611),PI*.5,"c3753b",PAPER)
	var rack:=Vector3(3.797,1.752,-5.236)
	for j in 2:
		r.box(rack+Y*.409*j,Vector3(1.72,.081,.342),NUT,false,0.,"oak")
		for d in [-1.,1.]:r.beam(rack+Vector3(.631*d,.411*j-.32,-.183),rack+Vector3(.631*d,.411*j-.034,.081),.041,NUT)
		for i in 6:
			var p:=rack+Vector3((i-2.5)*.243,.071+.412*j,0.)
			r.cyl(p+Y*.084,.189,.213,["ef8c24","de6021","bc471a"][(i+j)%3])
			r.cyl(p+Y*.097,.192,.089,PAPER)
			r.cyl(p+Y*.207,.202,.051,"d1b45e")
	r.label(rack+Y*.659-Z*.181,"BITTER  •  SWEET",.154,NUT)
	r.prop("table",Vector3(4.523,0,-2.511),0.,"aa633c",PAPER)
	for d in [-1.,1.]:
		r.prop("chair",Vector3(4.523+d*1.367,0,-2.44),-PI*.5*d,"336758",HONEY)
	basket(Vector3(4.608,.792,-2.527),"e67725")
	paper(Vector3(3.939,.793,-2.512),-.13,"754635")
	r.prop("mug",Vector3(5.194,.793,-2.691),0.,RED)
	pendant(4.515,-2.448,.682,"58705b","fff1b4",1.38,5.9)
	hall_mat(Vector3(1.568,0,-4.946),NUT)

func _collection():
	quilts(Vector3(-3.941,0,-4.212),0.,"378579","5c988e",1)
	r.prop("lamp",Vector3(-2.654,0,-5.02),0.,NUT,"fae0af")
	r.prop("cabinet",Vector3(-.585,0,-2.448),-PI*.5,SHAKER,HONEY)
	print_frame(Vector3(-3.924,2.163,-5.452),0.,"citrus",1.286,1.523,NUT)
	awning(-1.408,-5.284,1.524,2.899,"deb54e")
	rug(Vector3(-3.002,0,-2.133),3.893,1.557,"e3b675","8c502c")
	r.prop("plant",Vector3(-4.994,0,-1.457),0.,NUT)
	pendant(-2.397,-3.64,.394,NUT,"f9dfbe")
	shower(-8.171,-4.88,"3d7274","f3c073")
	r.prop("toilet",Vector3(-6.425,0,-4.906),0.,PAPER,SHAKER)
	r.prop("sink",Vector3(-8.577,0,-2.149),PI*.5,SHAKER,PAPER)
	towel(Vector3(-5.841,1.723,-3.421),-PI*.5,PAPER)
	pendant(-7.438,-2.796,.182,SHAKER,"fff4c9")

func _circuit():
	r.room("seedlings",Vector3(-1.37,0,8.769),Vector3(-4.923,.997,6.898))
	r.room("archive",Vector3(-3.855,0,-2.401),Vector3(-5.445,1.713,-3.432))
	r.room("den",Vector3(-7.278,0,.419),Vector3(-4.361,1.264,3.92))
	r.room("grove",Vector3(1.576,0,-7.514),Vector3(-4.643,1.334,-6.09))
	r.room("pressed",Vector3(5.701,0,2.231),Vector3(8.419,1.11,2.625))
	r.room("reading",Vector3(5.701,0,1.092),Vector3(2.73,1.411,5.113))
	r.room("kitchen",Vector3(7.041,0,-1.54),Vector3(4.254,1.344,-4.325))
	r.room("bedroom",Vector3(-2.392,0,-2.201),Vector3(-3.758,1.42,-4.318))
	r.room("bath",Vector3(-7.146,0,-2.581),Vector3(-7.931,1.445,-4.218))
	r.route([Vector3(-1.37,0,9.731),Vector3(-1.37,0,.419),Vector3(-7.146,0,.419),Vector3(-7.146,0,-3.15),Vector3(-7.146,0,.419),Vector3(-2.392,0,.419),Vector3(-2.392,0,-2.401),Vector3(-3.855,0,-2.401),Vector3(-2.392,0,-2.401),Vector3(-2.392,0,.419),Vector3(2.81,0,.419),Vector3(2.81,0,3.651),Vector3(5.701,0,3.651),Vector3(5.701,0,.414),Vector3(7.041,0,.414),Vector3(7.041,0,-3.913),Vector3(1.576,0,-3.913),Vector3(1.576,0,-7.627)])

func _keepsakes():
	splash(Vector3(8.074,1.266,-5.476),1.747,"788979",MINT)
	splash(Vector3(3.872,1.256,-5.477),1.99,"78a599","fef0c9")
	plates(Vector3(3.322,.945,-5.096),6,SHAKER)
	plates(Vector3(3.813,.946,-5.023),3,HONEY)
	outlet(Vector3(4.539,1.201,-5.444))
	album_photo(Vector3(.949,.995,-2.477),PI*.5,.148,"79bde2","df8032")
	album_photo(Vector3(.957,1.583,-2.849),PI*.5,-.176,"eead46","478e61")
	var stock:=Vector3(5.661,1.039,-5.127)
	r.cyl(stock,.326,.191,"bc773d")
	r.cyl(stock+Y*.095,.349,.032,"825029")
	r.cyl(stock+Y*.119,.299,.038,"ed801d")
	r.beam(stock+Y*.081,stock+Vector3(.214,.417,-.067),.031,NUT)
	for i in 3:
		var a:=Vector3(7.273+i*.118,.94,-5.201)
		r.cyl(a+Y*.103,.093,.206,["ed9b31","bc4932","819241"][i])
		r.cyl(a+Y*.216,.069,.054,NUT)
	r.prop("mug",Vector3(5.24,.949,-5.11),.615,SHAKER)
	# The cottage owner's seed archive, dated and arranged by color.
	var pin:=Vector3(-5.495,1.857,-3.427)
	r.box(pin,Vector3(.076,1.459,1.622),NUT)
	r.box(pin+X*.056,Vector3(.042,1.36,1.523),"c58654")
	for j in 3:
		album_photo(pin+Vector3(.096,.207,-.486+j*.487),PI*.5,.219*sin(j*2.082),"8fc8b2",["5d7935","e68929","b55332"][j])
		var packet:=pin+Vector3(.089,-.288,-.486+j*.487)
		r.box(packet,Vector3(.027,.349,.276),PAPER)
		r.beam(packet,packet+X*.032,.197,["ffd05c","df7622","c94935"][j])
	r.label(pin+Y*.529+X*.122,"SEED  LIBRARY",.132,"693728",PI*.5)
	outlet(Vector3(-5.542,.412,-2.921),PI*.5)
	vanity(Vector3(-8.577,0,-2.149),PI*.5,NUT,"649b72","d38449")
	bath_shelf(Vector3(-6.527,1.467,-5.37),0.,NUT,"85c5bd")
	print_frame(Vector3(-5.761,1.665,-4.521),-PI*.5,"blossom",.892,1.085,NUT)

func _nursery():
	# A shelf of cuttings just to the left of the porch, with a watering
	# can and hose. Its entire depth sits outside the straight entry lane.
	var potting:=Vector3(-4.985,.521,6.928)
	r.box(potting,Vector3(1.793,.098,.541),NUT,false,0.,"oak")
	c._solid(potting-Y*.218,Vector3(1.76,.557,.488))
	for d in [-1.,1.]:
		r.box(potting+Vector3(.714*d,-.275,0.),Vector3(.092,.511,.394),NUT,false,0.,"oak")
	for i in 4:
		var a:=potting+Vector3(i*.265-.826,.051,0.)
		r.cyl(a+Y*.126,.204,.238,"b95933")
		r.cyl(a+Y*.231,.232,.072,"d88347")
		r.cyl(a+Y*.274,.187,.016,"492d21")
		for j in 3:
			var tip:=a+Vector3(.089*cos(j*2.1),.432+.12*cos(i+j*1.97),.086*sin(j*2.1))
			r.beam(a+Y*.256,tip,.017,"33753b")
			r.piece("s",tip+Y*.055,Vector3(.056,.18,.109),"5b9a42",Basis(Z,sin(j*2.42)),"plain")
	var can:=potting+X*.356+Y*.196
	r.cyl(can,.31,.289,SHAKER)
	r.cyl(can+Y*.151,.343,.051,MINT)
	r.beam(can+X*.131,can+Vector3(.356,.224,.027),.071,SHAKER)
	r.beam(can+Vector3(.356,.224,.027),can+Vector3(.391,.281,.031),.135,MINT)
	for i in 7:
		var a:=PI*i/7.
		var b:=PI*(i+1)/7.
		r.beam(can+Vector3(.129*cos(a),.148+.166*sin(a),0.),can+Vector3(.129*cos(b),.148+.166*sin(b),0.),.029,SHAKER)
	cord(Vector3(-4.546,.088,7.62),.288,SHAKER,3)
	r.beam(Vector3(-4.271,.095,7.632),Vector3(-4.017,.078,7.178),.033,SHAKER)
	r.beam(Vector3(-4.017,.078,7.178),Vector3(-4.271,.578,6.593),.033,SHAKER)
	r.beam(Vector3(-4.271,.578,6.593),Vector3(-4.271,.663,6.567),.082,HONEY)
	r.box(potting+Z*.29,Vector3(.889,.218,.027),SHAKER)
	r.label(potting+Z*.311,"FREE   SEEDLINGS",.103,PAPER)
	wall_light(Vector3(-3.465,2.146,-.741),0.,NUT)
	wall_light(Vector3(3.556,2.217,-.741),0.,SHAKER)
	flier(Vector3(-3.697,1.387,6.327),PI,"984334","SEED  SWAP","SUNDAY")
	var poster:=Vector3(-4.763,1.75,-.725)
	r.box(poster,Vector3(1.781,1.331,.078),NUT,false,0.,"oak")
	r.box(poster+Z*.046,Vector3(1.665,1.211,.041),PAPER)
	r.box(poster+Z*.073,Vector3(1.526,1.117,.017),SHAKER)
	r.label(poster+Z*.097+Y*.362,"ORANGE  GROVES",.168,PAPER)
	for i in 4:
		var q:=poster+Vector3((i-1.5)*.329,-.128,.099)
		r.beam(q,q+Z*.04,.316,["ffa240","da7922","de5721","de4740"][i])
		r.beam(q+Y*.157,q+Vector3(-.116,.216,.061),.056,"9bbb48")
	r.label(poster+Z*.106-Y*.431,"FAMILY   PACKING   CO.",.093,PAPER)
	# The hall carries an old painted branch emblem instead of a duplicate landscape.
	var badge:=Vector3(4.461,1.723,-.729)
	r.beam(badge,badge+Z*.099,1.41,NUT)
	r.beam(badge+Z*.101,badge+Z*.119,1.318,SHAKER)
	r.beam(badge+Z*.121,badge+Z*.15,1.177,PAPER)
	r.label(badge+Z*.166+Y*.258,"VAN   BIBBER",.145,SHAKER)
	r.label(badge+Z*.166-Y*.344,"1909",.134,SHAKER)
	for d in [-1.,1.]:
		var a:Vector3=badge+Vector3(.149*d,-.053,.154)
		r.beam(a,a+Z*.027,.296,HONEY)
		r.beam(a+Y*.096,a+Vector3(.147*d,.209,.033),.037,"638d43")

func _porch():
	# An orange-leaf wreath on the moving red door. Anchor all pieces in
	# the door's own coordinate frame so its swing never leaves them behind.
	var door=r.site.doors[0]
	var center:=Vector3((door.width-.14)*.5,1.816,.146)
	var wreath:=[]
	for i in 24:
		var a:=TAU*float(i)/24.
		var at:=center+Vector3(.294*cos(a),.297*sin(a),0)
		wreath.append([at,Vector3(.145,.201,.094),Basis(Z,a+.79),["20564a","387238","548d3a"][i%3],0])
		if i%3==0:
			wreath.append([at+Z*.045,Vector3.ONE*.092,Basis.IDENTITY,"ff9023",0])
			wreath.append([at+Z*.047+X*.044+Y*.063,Vector3.ONE*.067,Basis.IDENTITY,"feb93c",0])
	door_trim(door.leaves[0][0],"s",wreath)
	var ribbon:=[]
	for d in [-1.,1.]:
		ribbon.append([center+Vector3(d*.075,.329,.087),Vector3(.154,.124,.073),Basis(Z,.327*d),"a92135",4])
		ribbon.append([center+Vector3(d*.056,.213,.08),Vector3(.071,.216,.04),Basis(Z,.261*d),"d43f27",4])
	door_trim(door.leaves[0][0],"b",ribbon)
	for q in [Vector3(-9.214,1.68,6.519),Vector3(-2.602,1.68,6.519),Vector3(9.211,1.68,5.311),Vector3(9.211,1.68,-5.669),Vector3(-9.211,1.68,-5.669)]:
		c._box(q,Vector3(.178,3.359,.176),PAPER)
	for pair in [[-5.28,6.56],[7.68,5.35]]:
		var base:=Vector3(pair[0],2.746,pair[1]-.187)
		for j in 8:
			c._box(base-Y*j*.067,Vector3(1.509,.032,.091),"e9dab2",Basis(X,-.586))
		for d in [-1.,1.]:
			r.box(base+Y*-.227+X*.532*d,Vector3(.026,.563,.067),"b89064")
		c._box(base-Y*.526,Vector3(1.516,.042,.091),PAPER)
	eaves(Vector3(-9.531,3.442,-6.152),Vector3(9.499,3.442,-6.152),"9bafad")
	downpipe(Vector3(-8.983,0,-5.784),PI,3.443,PAPER,.37)
	downpipe(Vector3(9.343,0,4.941),PI*.5,3.44,PAPER,.366)

func _sketches():
	for i in 3:
		var at:=Vector3(2.95+(i-1)*.862,.402,4.658)
		r.box(at,Vector3(.816,.498,.033),"a65b3a",false,0.,"oak")
		r.box(at-Z*.02,Vector3(.703,.393,.021),NUT,false,0.,"oak")
		r.box(at-Z*.037,Vector3(.633,.334,.024),"9d5534",false,0.,"oak")
		r.beam(at+Y*.102,at-Z*.092+Y*.102,.063,"d09745")
		r.ball(at-Z*.092+Y*.102,Vector3(.095,.096,.047),"ecb055")
	var base:=Vector3(8.613,.816,1.821)
	var elbow:=base+Vector3(.147,.407,-.123)
	var neck:=elbow+Vector3(-.288,.298,.293)
	r.cyl(base,.285,.06,NUT)
	r.cyl(base+Y*.038,.258,.044,HONEY)
	for d in [-1.,1.]:
		r.beam(base+X*.051*d,elbow+X*.051*d,.028,NUT)
		r.beam(elbow+X*.051*d,neck+X*.051*d,.033,SHAKER)
	r.beam(elbow-X*.093,elbow+X*.093,.076,HONEY)
	lathe("writing_light",[[.127,0.],[.145,.0],[.145,.028],[.082,.137],[.061,.149],[.061,.216],[0.,.216]],12)
	var tilt:=Basis(X,-.521)*Basis(Z,-.209)
	r.piece("writing_light",neck-tilt.y*.192,Vector3.ONE,SHAKER,tilt,"steel")
	r.ball(neck-tilt.y*.166,Vector3.ONE*.107,"fff6b2")
	var box:=Vector3(8.882,1.744,.268)
	r.box(box,Vector3(.298,1.424,1.14),NUT,false,0.,"oak")
	for j in 4:
		for k in 3:
			var drawer:=box+Vector3(-.176,.344*(j-1.5),.367*(k-1))
			r.box(drawer,Vector3(.068,.306,.334),HONEY,false,0.,"oak")
			r.box(drawer-X*.04,Vector3(.022,.104,.198),PAPER)
			r.beam(drawer-Y*.091,drawer-Y*.091-X*.082,.064,SHAKER)

func _grove():
	for i in 5:
		c._emit("b",Vector3(1.572+i*1.306,.019,-6.51),Vector3(1.282,.043,1.579),"cbb594",Basis.IDENTITY,"stone")
	var tub:=Vector3(-4.244,.249,-6.176)
	c._solid(tub,Vector3(3.46,.462,.741))
	c._box(tub,Vector3(3.439,.452,.732),NUT)
	c._box(tub+Y*.245,Vector3(3.42,.051,.635),"483028")
	for d in [-1.,1.]:
		c._box(tub+Vector3(.0,.245,d*.333),Vector3(3.557,.099,.095),"bb7236")
		c._box(tub+Vector3(d*1.727,.245,0.),Vector3(.092,.101,.728),"bb7236")
	# Fan-trained fruiting espalier carried on three horizontal wires.
	var root:=tub+Vector3(0.,.26,.124)
	for d in [-1.,1.]:
		c._box(root+Vector3(d*1.625,1.039,.117),Vector3(.081,2.278,.081),HONEY)
		c._beam(root,root+Vector3(.255*d,.597,0.),.081,NUT)
		c._beam(root+Vector3(.255*d,.597,0.),root+Vector3(.255*d,1.982,0.),.057,NUT)
	for row in 3:
		var height:=.491+.664*row
		c._beam(root+Vector3(-1.626,height,.112),root+Vector3(1.626,height,.112),.026,SHAKER)
		for d in [-1.,1.]:
			c._beam(root+Vector3(.243*d,height,0.),root+Vector3(1.469*d,height+.151,0.),.046,NUT)
			for j in 6:
				var p:=root+Vector3((.336+j*.234)*d,height+.029*j,-.016)
				for k in [-1.,1.]:
					r.piece("s",p+Vector3(.061*d,.124*k,0.),Vector3(.147,.343,.099),["307c48","88a933","508431"][(row+j+int(k+1))%3],Basis(Z,-.719*d*k),"plain")
				if j%2==row%2:
					r.ball(p+Vector3(0.,-.084,-.113),Vector3(.161,.198,.161),"fe9419")
	garden_tub(Vector3(.092,.01,-6.18),.818,"b95533","37783a","ffe3a2")

func _marmalade():
	# A preserve jar midway through labeling, a loose strip of backing,
	# and sticky footprints where the customer dropped a taste spoon.
	var tray:=Vector3(4.622,.948,-5.111)
	r.box(tray,Vector3(.731,.042,.546),NUT,false,-.043,"oak")
	for i in 2:
		var jar:=tray+Vector3(.116+.156*i,.124,-.064+.148*i)
		r.cyl(jar,.172,.209,"e7761d")
		r.cyl(jar+Y*.105,.18,.033,HONEY)
		if i==0:
			r.cyl(jar,.176,.079,PAPER)
			r.beam(jar,jar+Z*.096,.039,RED)
	for i in 4:
		var corner:=tray+Vector3(-.174+.019*i,.029+.009*i,.065+.057*cos(i))
		r.box(corner,Vector3(.204,.011,.116),PAPER,false,.172*i)
		r.cyl(corner+Y*.008,.076,.009,RED)
	for i in 9:
		var at:=Vector3(4.024+.312*cos(i*3.48),.038,-4.467+.167*sin(i*2.631))
		r.ball(at,Vector3(.042+.039*sin(i),.007,.058+.023*cos(i*1.442)),"9c532d")
	var spoon:=Vector3(4.172,.054,-4.278)
	r.beam(spoon,spoon+Vector3(-.209,0.,.154),.023,"827a70")
	r.piece("s",spoon,Vector3(.094,.021,.15),HONEY,Basis(Y,-.83),"steel")
	for j in 10:
		var at:=Vector3(3.278+.24*j,.185+.029*sin(j),-4.811)
		r.box(at,Vector3(.073+.039*sin(j*.744),.022,.018),["63856a","a16c4c","bf8366"][j%3])
