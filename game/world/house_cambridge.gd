extends "res://world/house_detail.gd"
## Two roommates share a bill. One runs a late-night college station, the
## other has a dawn exam. The games room doubles as their broadcast booth.
const BLUE:="234577"
const PEACH:="ec9550"
const INK:="272340"
const DENIM:="425682"
const LINEN:="ffeac1"
const HOT:="ff4f71"

func build():
	ceiling_panel(-9.59,2.17,-5.33,5.74,"f7d6b8")
	h=3.33
	ceiling=h-.13
	ceiling_panel(2.17,9.59,-5.33,4.75,"fae5cb")
	ceiling_panel(4.35,9.59,4.75,5.92,"fae5cb")
	floor_panel(-9.59,-3.245,-5.33,-.447,"ecbc87","tile")
	floor_panel(-9.59,-3.245,-.447,5.74,"816770","tile")
	floor_panel(-3.245,.214,-5.33,-.447,"6ca5b2","tile")
	floor_panel(.214,4.26,-5.33,-.447,"b5784f")
	floor_panel(-3.245,2.17,-.447,5.74,"a55e42")
	floor_panel(2.17,4.26,-.447,4.75,"b5784f")
	floor_panel(4.26,9.59,-5.33,4.75,"c38861")
	floor_panel(4.35,9.59,4.75,5.92,"c38861")
	face(4.75,2.17,4.35,[[3.23,1.818,0.,2.64,"fff3df",false]])
	side(4.35,4.75,5.74,-1.)
	face(5.92,4.35,9.59,[[6.98,1.7,1.411,2.973]])
	face(-5.33,3.129,9.59,[[6.983,1.923,1.098,2.743]],true,"a3c4bd")
	side(9.59,-5.15,5.74,1.,[[-3.109,1.71,1.123,2.72],[.714,1.32,1.612,2.651],[3.53,1.685,1.101,2.721]],"c6896b")
	# One opening straddles the eave step. Keep the strip above its lintel.
	r.wall(Vector3(1.587,3.37,-5.24),Vector3(1.166,.08,.18),paint,"plaster")
	h=3.41
	ceiling=h-.13
	face(5.74,-9.59,2.17,[[.011,3.57,1.225,3.035]],false,"4b5482")
	for d in [-1.,1.]:c._box(Vector3(d*.884,2.13,5.716),Vector3(.051,1.809,.131),"ffffe4")
	side(2.17,4.75,5.56,1.)
	side(-9.59,-5.15,5.56,-1.,[[-2.809,1.902,1.192,2.741],[1.114,1.576,1.584,2.657]],"565481")
	# Center the rear door under the right eave by making the join at x=1.
	face(-5.33,-9.59,1.004,[[-6.722,1.849,1.122,2.793],[-.681,1.127,1.901,2.721]],true,"d68a6e")
	h=3.33
	ceiling=h-.13
	face(-5.33,1.004,3.129,[[1.991,1.826,0.,2.603,DENIM]],true)
	divider(false,-.447,-9.41,4.26,[[-4.676,1.889,"614356"],[-1.616,1.976,DENIM],[2.997,2.148]],"493756")
	divider(true,-3.245,-.447,5.56,[[2.754,2.129]],"4b5173")
	divider(true,-3.245,-5.15,-.447,[],"87ada3")
	divider(true,.214,-5.15,-.447,[],"a2c1b7")
	divider(true,4.26,-5.15,4.75,[[-2.468,1.842,"39695f"],[1.283,1.857,"6e513e"]],"ba7358")
	divider(false,-.447,4.26,9.41,[],"8eb6ac")
	_radio()
	_games()
	_kitchen()
	_bath()
	_study()
	_cramming()
	_midnight()
	_breakfast_mess()
	_night_market()
	_mixer()
	_after_hours()
	_match_point()
	_crunch()
	_apron()
	_tour()
	r.end()

func _record(p:Vector3,tint:String):
	r.beam(p,p+Z*.029,.657,"170f2b")
	r.beam(p+Z*.021,p+Z*.042,.517,"23203a")
	r.beam(p+Z*.041,p+Z*.061,.222,tint)
	r.beam(p+Z*.054,p+Z*.071,.037,LINEN)

func _radio():
	hall_mat(Vector3(3.22,0,4.118),PEACH)
	r.prop("sofa",Vector3(-.397,0,4.859),PI,"2d5489","ef9746")
	r.prop("shelf",Vector3(-2.748,0,4.733),PI*.5,INK,"f5c957")
	r.prop("plant",Vector3(1.41,0,5.03),0.,HOT)
	rug(Vector3(.011,0,2.418),4.162,2.816,"794084",PEACH)
	# Hand-painted sound wave through the middle of the rug.
	for i in 23:
		var dz:=.09+absf(cos(i*1.525)*sin(i*.345))*.914
		r.box(Vector3((i-11)*.139,.083,2.392),Vector3(.084,.02,dz),PEACH if i%3 else LINEN)
	var deck:=Vector3(.806,.824,.257)
	r.prop("table",deck-Y*.824,0.,INK,"b61f64")
	for i in 2:
		var p:=deck+X*(i-.5)*1.116
		r.box(p,Vector3(.667,.104,.668),INK)
		r.cyl(p+Y*.069,.524,.041,"f7e1b9")
		r.cyl(p+Y*.089,.48,.029,"12162b")
		r.cyl(p+Y*.11,.161,.016,HOT if i else "41cdd5")
		r.beam(p+Vector3(.28,.158,-.23),p+Vector3(.143,.134,.078),.026,"bbbece")
		r.cyl(p+Vector3(.277,.094,-.235),.043,.121,"b9bdcc")
		r.box(p+Y*.035+Z*.341,Vector3(.575,.027,.01),HOT,false,0.,"warm")
		_record(p+Vector3(0.,1.366,-.61),HOT if i else PEACH)
	for i in 5:
		var p:=deck+X*(i-2)*.073
		r.box(p,Vector3(.068,.141,.481),DENIM)
		r.box(p+Vector3(0.,.093,.117*cos(i*2.)),Vector3(.057,.038,.064),LINEN)
	for d in [-1.,1.]:
		var s:Vector3=deck+X*d*1.157
		r.box(s-Y*.191,Vector3(.414,1.254,.6),INK,true,0.,"steel")
		for j in 3:
			var a:=s+Y*(j-1.56)*.365+Z*.3
			r.beam(a,a+Z*.031,.321,PEACH)
			r.beam(a+Z*.018,a+Z*.043,.267,"101326")
			r.beam(a+Z*.041,a+Z*.073,.113,"8b5977")
	r.box(Vector3(.805,1.581,-.317),Vector3(2.589,.485,.093),INK)
	r.label(Vector3(.808,1.591,-.245),"CAMBRIDGE  FM",.255,"fce3b0")
	r.box(Vector3(.801,1.877,-.302),Vector3(2.678,.037,.041),HOT,false,0.,"warm")
	r.light(Vector3(.812,1.674,.412),"f43d95",1.854,3.363)
	pendant(.551,2.713,.276,INK,"e493ee",1.382)
	pendant(3.164,-1.331,.319,BLUE,"ffe2b6",1.217)
	rug(Vector3(2.272,0,-2.763),1.318,3.431,"aa6753",PEACH)
	r.prop("plant",Vector3(.797,0,-1.175),0.,BLUE)
	print_frame(Vector3(1.035,1.885,-.597),PI,"radio",1.212,1.487,INK)
	r.box(Vector3(-3.642,3.226,-.447),Vector3(11.651,.121,.217),DENIM)
	r.box(Vector3(-3.245,3.226,.198),Vector3(.211,.119,10.672),DENIM)
	r.box(Vector3(.214,3.226,-2.787),Vector3(.209,.123,4.681),DENIM)

func _games():
	# The last point before the broadcast. The loser left their paddle.
	r.box(Vector3(-6.432,1.292,5.511),Vector3(5.653,2.523,.071),"8d7e8e",false,0.,"steel")
	for i in 6:r.box(Vector3(-6.432,.229+i*.442,5.449),Vector3(5.737,.056,.077),INK)
	for d in [-1.,1.]:
		r.box(Vector3(-6.432+d*2.831,1.333,5.418),Vector3(.081,2.652,.096),INK)
		r.box(Vector3(-6.432+d*2.831,2.669,2.793),Vector3(.081,.076,5.348),INK)
	var p:=Vector3(-7.136,.809,2.619)
	r.box(p,Vector3(1.657,.089,2.931),"086785",true,0.,"fabric")
	r.box(p+Y*.05,Vector3(.021,.017,2.933),LINEN)
	for d in [-1.,1.]:
		r.box(p+Z*1.435*d+Y*.05,Vector3(1.667,.021,.039),LINEN)
		r.box(p+X*.815*d+Y*.05,Vector3(.037,.021,2.931),LINEN)
		r.box(p+X*.871*d+Y*.111,Vector3(.065,.338,.061),INK)
		for t in [-1.,1.]:
			r.box(p+Vector3(.684*d,-.405,1.129*t),Vector3(.071,.807,.079),INK)
			r.box(p+Vector3(.372*d,-.569,1.129*t),Vector3(.717,.054,.058),PEACH)
		var racket:Vector3=p+Vector3(d*.318,.072,d*.861) if d<0. else Vector3(-6.516,.066,4.357)
		r.cyl(racket,.238,.024,HOT if d<0. else INK)
		r.box(racket+Z*.166*d,Vector3(.066,.029,.209),"d08a5e")
	r.ball(Vector3(-5.723,.084,3.446),Vector3.ONE*.081,LINEN)
	r.box(p+Y*.258,Vector3(1.753,.029,.032),LINEN)
	for i in 24:r.beam(p+Vector3((i-11.5)*.073,.062,0),p+Vector3((i-11.5)*.073,.255,0),.012,INK)
	for j in 3:r.box(p+Y*(.084+j*.06),Vector3(1.753,.011,.017),INK)
	r.box(Vector3(-7.253,1.779,-.317),Vector3(2.655,1.282,.112),INK)
	r.label(Vector3(-7.253,2.102,-.235),"VINYL   •   DIGITAL",.212,"f3a850")
	r.label(Vector3(-7.253,1.577,-.235),"11      09",.527,"f8d896")
	r.prop("sofa",Vector3(-8.843,0,2.651),PI*.5,INK,HOT)
	r.prop("cabinet",Vector3(-4.184,0,4.951),PI,"394666",PEACH)
	r.box(Vector3(-7.113,2.93,2.695),Vector3(2.667,.12,.24),INK)
	r.box(Vector3(-7.113,2.86,2.695),Vector3(2.585,.037,.189),"72f4fa",false,0.,"warm")
	for d in [-1.,1.]:r.beam(Vector3(-7.113+d,2.969,2.695),Vector3(-7.113+d,3.281,2.695),.032,INK)
	r.light(Vector3(-7.113,2.603,2.695),"7ccfff",1.584,4.842)
	r.light(Vector3(-7.111,2.01,.596),"ff629a",1.211,3.056)

func _kitchen():
	r.prop("fridge",Vector3(-8.857,0,-4.553),0.,"c16c42",LINEN)
	r.prop("counter",Vector3(-7.573,0,-4.757),0.,BLUE,LINEN)
	r.prop("sink",Vector3(-6.211,0,-4.757),0.,BLUE,LINEN)
	r.prop("counter",Vector3(-4.839,0,-4.757),0.,BLUE,LINEN)
	range_top(Vector3(-4.839,0.,-4.757),"40354a")
	r.prop("table",Vector3(-7.557,0,-2.117),0.,"9e6d41",PEACH)
	for i in 2:r.prop("chair",Vector3(-8.968+i*2.778,0,-2.142),PI*(.5-i),INK,PEACH)
	# Takeout breakfast. Two open cartons and four cold paper cups.
	for j in 2:
		var p:=Vector3(-8.066+.657*j,.813,-2.273)
		r.box(p,Vector3(.532,.097,.481),"f0c697")
		r.cyl(p+Y*.051,.419,.048,"b76e34")
		r.cyl(p+Y*.077,.363,.019,"e6bd5d")
		for i in 6:r.cyl(p+Vector3(.119*cos(i*PI/3.),.086,.119*sin(i*PI/3.)),.076,.026,"ac3829")
		r.box(p+Z*.237+Y*.21,Vector3(.536,.468,.026),"f2d1a1")
	for i in 4:
		var p:=Vector3(-6.932+.147*(i%2),.889,-2.243+floorf(i*.5)*.183)
		r.cyl(p,.108,.21,INK if i%2 else HOT)
		r.cyl(p+Y*.112,.121,.022,LINEN)
	print_frame(Vector3(-7.661,1.917,-.59),PI,"diner",1.283,1.468,INK)
	pendant(-6.989,-2.53,.589,BLUE,"ffdfb1",1.41)

func _bath():
	shower(-2.224,-4.499,"397f86","275071")
	r.prop("toilet",Vector3(-.582,0,-4.507),0.,LINEN,DENIM)
	r.prop("sink",Vector3(-.257,0,-2.427),-PI*.5,BLUE,LINEN)
	towel(Vector3(-3.033,1.728,-2.794),PI*.5,PEACH)
	rug(Vector3(-1.873,0,-2.583),1.354,1.981,"efac60",BLUE)
	pendant(-1.561,-2.951,.285,BLUE,"e1faff")

func _study():
	r.prop("desk",Vector3(7.108,0,-4.636),0.,"b27c48","dab57a")
	r.prop("chair",Vector3(6.91,0,-3.831),2.81,BLUE,LINEN)
	r.prop("shelf",Vector3(8.984,0,-1.401),-PI*.5,INK,PEACH)
	paper(Vector3(6.503,.798,-4.522),-.14,INK)
	r.prop("book",Vector3(7.685,.798,-4.492),.328,BLUE,LINEN)
	var p:=Vector3(7.149,.827,-4.755)
	r.box(p,Vector3(.583,.031,.41),INK)
	r.box(p-Z*.173+Y*.19,Vector3(.591,.397,.038),INK)
	r.box(p-Z*.146+Y*.191,Vector3(.53,.334,.022),"6fbcdd",false,0.,"warm")
	for i in 7:r.box(p+Vector3(-.024,.081+i*.037,-.122),Vector3(.183+.218*absf(cos(i*2.)),.012,.014),BLUE)
	var cork:=Vector3(6.737,1.876,-.585)
	r.box(cork,Vector3(2.626,1.352,.081),INK)
	r.box(cork-Z*.054,Vector3(2.503,1.219,.041),"bf7950")
	for i in 7:
		var a:=cork+Vector3((i%4-1.51)*.588,(floorf(i*.25)-.5)*.541,-.089)
		r.piece("b",a,Vector3(.465,.396,.014),[LINEN,"edf6b1","ef968a"][i%3],Basis(Z,sin(i*2.38)*.091),"plain")
		for j in 4:r.box(a+Vector3(0.,.063-j*.054,-.013),Vector3(.296,.009,.008),INK)
		r.ball(a-Y*.146-Z*.021,Vector3(.047,.052,.049),HOT)
	r.label(cork+Vector3(.917,.258,-.113),"FINALS\n  7 AM",.124,"fff1c4",PI)
	pendant(6.819,-2.711,.244,INK,"e3f8ee")
	quilts(Vector3(7.324,0,1.064),0.,"285d82","d0a862",4)
	r.prop("lamp",Vector3(5.993,0,.343),0.,INK,LINEN)
	r.prop("cabinet",Vector3(4.982,0,3.831),PI*.5,BLUE,PEACH)
	r.prop("plant",Vector3(8.817,0,5.017),0.,BLUE)
	awning(6.98,5.579,1.81,3.075,BLUE)
	print_frame(Vector3(7.275,2.137,-.318),0.,"cassette",1.271,1.418,INK)
	rug(Vector3(7.349,0,3.745),2.783,2.336,"4d6484","d6cc90")
	pendant(7.153,3.297,.444,INK,"ffd398")

func _tour():
	r.room("decks",Vector3(1.329,0,2.754),Vector3(.799,1.409,.127))
	r.room("terrace",Vector3(1.991,0,-7.123),Vector3(-4.576,1.411,-6.456))
	r.room("radio",Vector3(-1.337,0,2.754),Vector3(.749,1.273,.189))
	r.room("games",Vector3(-4.676,0,1.207),Vector3(-7.442,1.187,2.155))
	r.room("point",Vector3(-4.676,0,.632),Vector3(-7.045,.811,4.379))
	r.room("laundry",Vector3(-4.676,0,3.612),Vector3(-8.711,1.09,4.257))
	r.room("breakfast",Vector3(-4.67,0,-3.059),Vector3(-7.112,1.011,-2.287))
	r.room("bath",Vector3(-1.616,0,-2.127),Vector3(-1.207,1.382,-4.222))
	r.room("bedroom",Vector3(6.044,0,3.561),Vector3(7.739,1.179,.442))
	r.room("hall",Vector3(2.216,0,-2.468),Vector3(.49,1.626,-3.692))
	r.room("study",Vector3(6.16,0,-2.468),Vector3(6.889,1.469,-4.413))
	r.route([Vector3(3.23,0,8.731),Vector3(3.23,0,2.754),Vector3(-4.676,0,2.754),Vector3(-4.676,0,3.96),Vector3(-4.676,0,-3.244),Vector3(-4.676,0,2.754),Vector3(-1.616,0,2.754),Vector3(-1.616,0,-2.937),Vector3(-1.616,0,2.754),Vector3(3.221,0,2.754),Vector3(3.221,0,1.283),Vector3(6.044,0,1.283),Vector3(6.044,0,3.71),Vector3(6.044,0,1.283),Vector3(3.221,0,1.283),Vector3(3.221,0,-2.468),Vector3(6.718,0,-2.468),Vector3(1.991,0,-2.468),Vector3(1.991,0,-7.277)])

func _cramming():
	# The night before finals. Deadlines also show up on the pinboard
	# across the room, visible from the bedroom side of the study.
	var month:=Vector3(5.294,1.938,-5.092)
	r.box(month,Vector3(1.358,1.408,.055),INK)
	r.box(month+Z*.04,Vector3(1.29,1.332,.042),LINEN)
	r.box(month+Y*.502+Z*.062,Vector3(1.297,.308,.02),HOT)
	r.label(month+Y*.509+Z*.08,"FINALS   /   MAY",.152,LINEN)
	for i in 6:r.box(month+Vector3(0.,.317-.188*i,.067),Vector3(1.25,.016,.014),DENIM)
	for i in 8:r.box(month+Vector3((i-3.5)*.175,-.151,.067),Vector3(.012,.946,.012),DENIM)
	for j in 17:
		var at:=month+Vector3((j%7-3)*.174,.222-floorf(j*.143)*.188,.079)
		if j==16:
			r.beam(at,at+Z*.015,.16,HOT)
			r.beam(at+Z*.013,at+Z*.026,.113,LINEN)
		else:
			for d in [-1.,1.]:r.beam(at+Vector3(-.054,d*.051,0.),at+Vector3(.056,-d*.052,0.),.021,INK)
	var notes:=Vector3(8.433,1.812,-5.094)
	for i in 7:
		var pin:=notes+Vector3((i%3-1)*.258,.261-floorf(i/3.)*.252,.018)
		r.piece("b",pin,Vector3(.218,.218,.018),["fae462","d16b7c","86ccc9"][i%3],Basis(Z,.115*sin(3.44*i)),"plain")
		for j in 3:r.box(pin+Vector3(0.,.048-.047*j,.016),Vector3(.105+.033*cos(i*3.45),.016,.009),INK)
	r.prop("mug",Vector3(6.538,.793,-4.852),-.648,HOT)
	r.cyl(Vector3(6.536,.944,-4.845),.092,.011,"552b2d")
	var keyboard:=Vector3(7.134,.849,-4.679)
	for i in 8:
		r.box(keyboard+X*(i-3.5)*.058,Vector3(.042,.017,.121),DENIM)
	r.box(keyboard+Z*.086,Vector3(.166,.012,.031),"b1b9ce")
	r.prop("plant",Vector3(8.755,0,-4.435),0.,INK)
	for i in 4:
		var row:=Vector3(5.732,.085+i*.107,-4.569)
		r.box(row,Vector3(.446,.101,.342),[INK,HOT,PEACH,DENIM][i],false,.071*i)
		r.box(row+Z*.013,Vector3(.441,.063,.342),LINEN,false,.071*i)
	# Left-open binder, marked quizzes, a neglected drink and a study lamp.
	var binder:=Vector3(7.358,.75,1.37)
	r.box(binder,Vector3(.783,.059,.473),INK,false,0.,"fabric")
	for d in [-1.,1.]:
		paper(binder+X*d*.18+Y*.047,.11*d,BLUE)
		r.box(binder+Vector3(.175*d,.067,.028),Vector3(.191,.008,.018),HOT,false,.063*d)
	for j in 4:r.cyl(binder+Z*(j-1.5)*.089+Y*.071,.02,.051,"b1b9ce")
	for i in 4:
		var at:=Vector3(6.618+.362*i,.748+.005*i,1.847-.163*sin(i*.93))
		paper(at,.21*cos(i*2.57)-.245,INK)
	r.prop("book",Vector3(6.756,.814,.932),.504,INK,LINEN)
	r.prop("book",Vector3(7.942,.797,1.277),.325,HOT,LINEN)
	var stack:=Vector3(8.756,.354,.459)
	r.box(stack,Vector3(.688,.621,.673),DENIM,true,0.,"oak")
	r.box(stack+Z*.341+Y*.139,Vector3(.633,.242,.039),PEACH,false,0.,"oak")
	r.prop("mug",stack+Y*.343,0.,BLUE)
	for i in 5:
		var p:=Vector3(8.753+.126*sin(i*3.),.069+i*.022,1.326+i*.233)
		r.ball(p,Vector3(.152,.145,.176),LINEN)
	outlet(Vector3(9.354,.446,1.966),-PI*.5)
	cord(Vector3(8.853,.054,2.398),.205,"372e42")
	r.beam(Vector3(9.055,.057,2.399),Vector3(9.31,.429,1.966),.024,"372e42")
	r.box(Vector3(9.318,.429,1.966),Vector3(.055,.074,.073),INK)
	# A radio under the window on a very short muted setting.
	var radio:=Vector3(7.121,1.428,5.612)
	r.box(radio,Vector3(.537,.324,.159),INK)
	r.box(radio-Z*.082,Vector3(.274,.212,.035),DENIM)
	r.label(radio-Z*.107,"03:17",.079,HOT,PI)

func _midnight():
	# Blue tile dado and striped college towels, with mark-out tape for
	# the roommate's night show. Keep the door clear beside the sink.
	for side in [-1.,1.]:
		var x:=.112 if side>0. else -3.13
		r.box(Vector3(x,.729,-2.843),Vector3(.066,1.439,4.588),INK,false,0.,"tile")
		r.box(Vector3(x,1.481,-2.843),Vector3(.078,.111,4.588),DENIM)
		r.box(Vector3(x,1.556,-2.843),Vector3(.084,.052,4.588),PEACH)
	r.box(Vector3(-1.548,.774,-5.109),Vector3(3.231,1.498,.071),INK,false,0.,"tile")
	r.box(Vector3(-1.548,1.536,-5.109),Vector3(3.237,.078,.081),PEACH)
	for i in 12:
		r.piece("b",Vector3(-3.026+i*.269,1.38,-5.063),Vector3(.101,.101,.026),HOT if i%2 else PEACH,Basis(Z,PI*.25),"plain")
	vanity(Vector3(-.257,0,-2.427),-PI*.5,INK,HOT,PEACH)
	bath_shelf(Vector3(-.723,1.559,-4.947),0.,INK,HOT)
	towel(Vector3(-.094,1.81,-3.664),-PI*.5,PEACH)
	# A damp shirt hanging to dry, two mismatched socks.
	var hanger:=Vector3(-2.814,2.391,-3.861)
	for d in [-1.,1.]:r.beam(hanger,hanger+Vector3(.243*d,-.116,0.),.025,LINEN)
	r.box(hanger-Y*.389,Vector3(.458,.539,.038),HOT,false,0.,"fabric")
	for d in [-1.,1.]:r.piece("b",hanger+Vector3(.281*d,-.234,0.),Vector3(.198,.247,.041),HOT,Basis(Z,.348*d),"fabric")
	r.label(hanger-Y*.317+Z*.039,"560",.131,LINEN)
	var basket:=Vector3(-8.856,0.,4.628)
	r.box(basket+Y*.296,Vector3(.634,.554,.659),DENIM,true,0.,"fabric")
	for j in 5:r.box(basket+Y*(.163+j*.089),Vector3(.669,.033,.714),LINEN)
	for j in 7:
		var col:String=[PEACH,DENIM,LINEN,HOT,INK][j%5]
		var pc:=basket+Vector3(.169*cos(j*2.31),.503+j*.031,.174*sin(j*1.772))
		r.piece("s",pc,Vector3(.461,.182,.281),col,Basis.from_euler(Vector3(.29*sin(j*1.38),j*1.57,-.078)),"fabric")
	for j in 5:
		var pc:=basket+Vector3(.293*j,.069,.205*sin(j*2.649))
		r.piece("s",pc,Vector3(.399,.149,.315),[PEACH,HOT,LINEN,INK,DENIM][j],Basis(Y,j*1.414),"fabric")
	r.box(Vector3(-9.329,1.967,4.703),Vector3(.048,.981,1.306),INK)
	r.label(Vector3(-9.274,1.981,4.703),"LOSER DOES\nLAUNDRY",.174,LINEN,PI*.5)

func _breakfast_mess():
	splash(Vector3(-4.817,1.251,-5.099),1.581,"6986ab",INK)
	album_photo(Vector3(-8.877,1.043,-4.143),0.,-.291,"f79b61","54678f")
	var side:=Vector3(-8.399,1.356,-4.536)
	for i in 3:
		r.piece("b",side+Vector3(.004*i,.174*i,-.091*i),Vector3(.016,.349,.241),[LINEN,PEACH,HOT][i],Basis(X,.139*i),"plain")
		r.beam(side+Vector3(.0,.17*i+.13,-.09*i),side+Vector3(.041,.17*i+.13,-.09*i),.042,BLUE)
	plates(Vector3(-7.925,.95,-4.809),6,DENIM)
	plates(Vector3(-7.499,.951,-4.684),3,INK)
	r.prop("mug",Vector3(-7.091,.948,-4.716),-.581,HOT)
	r.prop("mug",Vector3(-6.541,.99,-4.653),.114,BLUE)
	for i in 4:
		var at:=Vector3(-5.634+.136*i,.949,-4.762)
		r.cyl(at+Y*.094,.108,.188,[HOT,PEACH,BLUE,INK][i])
		r.cyl(at+Y*.191,.113,.017,LINEN)
	r.box(Vector3(-7.862,2.042,-4.954),Vector3(.989,.894,.371),BLUE,false,0.,"oak")
	for d in [-1.,1.]:
		r.box(Vector3(-7.862+d*.245,2.042,-4.762),Vector3(.457,.816,.026),DENIM,false,0.,"oak")
		r.box(Vector3(-7.862+d*.058,1.804,-4.714),Vector3(.026,.184,.04),PEACH)
	outlet(Vector3(-7.148,1.141,-5.099))

func _night_market():
	wall_light(Vector3(.333,2.042,-1.937),PI*.5,INK)
	wall_light(Vector3(4.11,2.011,-4.124),-PI*.5,BLUE)
	flier(Vector3(.327,1.778,-3.116),PI*.5,BLUE,"VINYL  FAIR","FRIDAY")
	flier(Vector3(.327,1.639,-3.986),PI*.5,"9d4025","OPEN  MIC","SATURDAY")

func _vinyl_crate(p:Vector3):
	r.box(p+Y*.195,Vector3(.598,.359,.437),INK)
	for d in [-1.,1.]:
		r.box(p+Y*.371+Z*d*.227,Vector3(.627,.044,.033),HOT)
		r.box(p+Y*.357+X*d*.293,Vector3(.053,.051,.472),HOT)
		for i in 5:
			r.box(p+Vector3((i-2)*.105,.181,.231*d),Vector3(.044,.19,.018),DENIM)
	for i in 8:
		var turn:=Basis(Z,.156+.059*sin(i*.965))
		r.piece("b",p+Vector3((i-3.5)*.057,.338+.032*cos(2.11*i),.0),Vector3(.029,.447,.376),[LINEN,BLUE,HOT,"49838c",PEACH][i%5],turn,"plain")

func _mixer():
	curtain_rod(Vector3(.014,3.092,5.418),PI,3.558,1.849,"6b71b8","d99456")
	# The reel is still running after the students left the studio.
	var deck:=Vector3(.806,.824,.257)
	for i in 21:
		var a:=Vector3((i-10)*.119+.807,2.831,-.341)
		r.box(a,Vector3(.091,.501,.064),DENIM if i%2 else INK,false,0.,"fabric")
		var height:=.073+.308*absf(sin(i*3.57)*cos(i*2.891))
		r.box(a+Vector3(0.,height*.5-.211,.033),Vector3(.054,height,.025),[HOT,"36c6bc","ff9547"][i%3],false,0.,"warm")
	for j in 5:
		for d in [-1.,1.]:
			var knob:=deck+Vector3((j-2)*.073,.093,d*.183)
			r.cyl(knob,.046,.043,PEACH if j%2 else "5df6e1")
	# A wall mic, a pair of padded headphones on their own stand and a
	# length of cable curving back to the mixer.
	var hook:=Vector3(-.351,1.286,.236)
	r.cyl(hook,.244,.056,DENIM)
	r.beam(hook,hook+Y*.41,.033,INK)
	r.beam(hook+Y*.411,hook+Y*.411+Z*.159,.047,INK)
	var hub:=hook+Vector3(0.,.227,.116)
	for j in 14:
		var a:=float(j)*PI/14.
		var b:=float(j+1)*PI/14.
		var left:=Vector3(.159*cos(a),.199*sin(a),0.)
		var right:=Vector3(.159*cos(b),.199*sin(b),0.)
		r.beam(hub+left,hub+right,.047,INK)
		r.beam(hub+left*1.114,hub+right*1.114,.024,PEACH)
	for d in [-1.,1.]:
		var ear:Vector3=hub+X*.156*d
		r.beam(ear-X*.067*d,ear,.197,"131322")
		r.beam(ear,ear+X*.034*d,.176,HOT)
		r.beam(ear+X*.034*d,ear+X*.061*d,.12,DENIM)
	var cable:=[hub+X*.173,Vector3(-.153,1.271,.461),Vector3(-.071,.996,.545),Vector3(.044,.886,.561),Vector3(.657,.914,.499)]
	for j in cable.size()-1:r.beam(cable[j],cable[j+1],.017,INK)
	var pivot:=Vector3(1.991,1.299,.109)
	r.cyl(pivot,.176,.06,INK)
	r.beam(pivot,pivot+Vector3(.0,.351,.372),.038,INK)
	r.beam(pivot+Vector3(.0,.351,.372),pivot+Vector3(-.45,.17,.45),.035,DENIM)
	r.beam(pivot+Vector3(-.432,.205,.436),pivot+Vector3(-.483,.064,.492),.103,INK)
	r.ball(pivot+Vector3(-.483,.064,.492),Vector3(.131,.181,.131),"23314a")
	_vinyl_crate(Vector3(.375,.048,.368))
	_vinyl_crate(Vector3(1.154,.048,.309))

func _after_hours():
	# Foldout radio-club picnic. The last handful of cups and an empty
	# crate have yet to return to the garage.
	var table:=Vector3(-4.557,.759,-6.193)
	r.box(table,Vector3(2.043,.093,.857),"f1d8ac",true,0.,"steel")
	c._footprint(table-Y*.373,Vector3(2.021,.748,.834))
	for d in [-1.,1.]:
		for i in [-1.,1.]:
			var leg:Vector3=table+X*.787*d+Z*.342*i
			r.beam(leg,leg+Vector3(0.,-.712,-.653*i),.049,"50495a")
	r.prop("chair",Vector3(-5.899,.029,-6.382),1.211,"57432d",PEACH)
	r.prop("chair",Vector3(-3.41,.029,-6.868),-.761,"57432d",DENIM)
	for a in [Vector3(-5.899,.412,-6.382),Vector3(-3.41,.405,-6.868)]:
		c._footprint(a,Vector3(.576,.812,.62))
	var speaker:=table+Vector3(.496,.213,.081)
	r.box(speaker,Vector3(.677,.341,.308),INK)
	for d in [-1.,1.]:
		var m:Vector3=speaker+X*.198*d-Z*.157
		r.beam(m,m-Z*.031,.217,HOT)
		r.beam(m-Z*.032,m-Z*.046,.172,"221a30")
		r.beam(m-Z*.048,m-Z*.055,.116,DENIM)
	r.beam(speaker+Y*.163,speaker+Y*.57+X*.321,.021,INK)
	lathe("paper_cup",[[0.,0.],[.049,.0],[.069,.157],[.073,.162],[.068,.169],[.063,.154],[.041,.02],[.0,.02]],12)
	for j in 5:
		var p:=table+Vector3(-.657+.157*(j%3),.05,.172-.197*floorf(j*.34))
		r.piece("paper_cup",p,Vector3.ONE,"bb2a43",Basis.IDENTITY,"plain")
		r.cyl(p+Y*.151,.144,.019,LINEN)
		r.cyl(p+Y*.16,.124,.024,"774336")
	var pack:=Vector3(-2.642,.232,-6.035)
	r.box(pack,Vector3(.826,.437,.611),DENIM)
	r.box(pack+Y*.24,Vector3(.871,.104,.669),LINEN)
	r.box(pack+Vector3(.0,.14,-.327),Vector3(.209,.076,.061),INK)
	c._solid(pack,Vector3(.849,.521,.618))
	var chain:=[Vector3(-7.481,3.199,-5.444),Vector3(-7.364,2.997,-8.211),Vector3(-.336,2.997,-8.196),Vector3(-.34,3.177,-5.394)]
	for j in 3:run_lights(chain[j],chain[j+1],.327,12 if j==1 else 5,[HOT,"41cdd5","f69e4c"])
	for i in [1,2]:
		var p:Vector3=chain[i]
		r.cyl(p-Y*1.456,.094,3.083,"49303c")
		r.cyl(p-Y*2.846,.437,.274,"8f6546")
		c._round_solid(p-Y*1.472,.233,2.971)
	var unit:=Vector3(-8.563,.498,-5.987)
	r.box(unit,Vector3(1.121,.876,1.064),"78858a")
	c._solid(unit,Vector3(1.147,.966,1.079))
	r.box(unit+Y*.477,Vector3(1.142,.091,1.1),"c4bdb0")
	r.cyl(unit+Y*.527,.818,.029,"323845")
	for i in 11:
		r.box(unit+Vector3(0.,(i-5)*.066,-.547),Vector3(.981,.033,.039),"343544")
		r.box(unit+Vector3(.55,(i-5)*.066,0.),Vector3(.039,.032,.972),"343544")
		r.box(unit+Vector3((i-5)*.071,.551,0.),Vector3(.033,.017,.861),"9da2a3")

func _apron():
	# The irrigation pipe and looped hose at the right end of the frontage.
	var iron:="706966"
	var ivory:="eee2c7"
	stucco_skirt(Vector3(6.936,0.,5.947),5.185,0.,"858785","b0aba2")
	stucco_skirt(Vector3(9.619,0.,.265),11.107,PI*.5,"858785","b0aba2")
	stucco_skirt(Vector3(-4.279,0.,-5.351),10.393,PI,"858785","b0aba2")
	for x in [5.723,8.202]:
		r.box(Vector3(x,1.81,5.935),Vector3(.025,2.896,.026),"948777")
	for z in [-4.211,2.303]:
		vent(Vector3(9.604,.666,z),PI*.5,ivory,.697)
	downpipe(Vector3(9.663,.0,-4.933),PI*.5,3.377,ivory,.417)
	var p:=Vector3(8.896,.0,6.121)
	r.beam(p,p+Y*.721,.073,iron)
	r.beam(p+Y*.704,p+Y*.704-X*.706,.069,ivory)
	r.beam(p+Y*.704-X*.699,p-X*.699+Y*.021,.063,ivory)
	r.beam(p+Y*.663,p+Vector3(.0,.659,-.226),.082,"af6337")
	r.cyl(p+Y*.754,.135,.051,"993a3d")
	var hub:=p+Vector3(-.311,.771,.086)
	r.beam(hub+Y*.317-Z*.298,hub+Y*.317+Z*.109,.061,iron)
	for i in 35:
		var a:=float(i)*TAU/17.
		var b:=float(i+1)*TAU/17.
		var left:=Vector3(.264*cos(a+.732),.353*sin(a+.732),.002*i)
		var right:=Vector3(.264*cos(b+.732),.353*sin(b+.732),.002*(i+1))
		r.beam(hub+left,hub+right,.037,"286455")
	r.beam(hub+Vector3(.201,.238,.0),p+Y*.735,.046,"286455")
	r.box(Vector3(9.655,1.708,-.539),Vector3(.42,.785,.121),"b7b4ad",false,PI*.5,"steel")

func _soda(p:Vector3,tone:String):
	r.cyl(p+Y*.093,.104,.187,tone)
	r.cyl(p+Y*.179,.108,.021,"c6b5a3")
	r.cyl(p+Y*.189,.094,.009,"655762")
	r.cyl(p+Vector3(.016,.195,.0),.033,.007,"d5cbbf")
	r.cyl(p+Y*.113,.11,.037,LINEN)

func _match_point():
	# Borrowed spectator chairs stack against the shutter. No rigid seats
	# intrude on the lane between the garage door and the kitchen.
	var base:=Vector3(-6.984,0.,4.797)
	for row in 3:
		var tint:String=[INK,PEACH,"53b9ae"][row]
		var p:=base+Vector3(.0,.463+.103*row,-.075*row)
		r.box(p,Vector3(.531,.053,.506),tint)
		r.piece("b",p+Vector3(0.,.359,.289),Vector3(.528,.257,.044),tint,Basis(X,.124),"plain")
		for d in [-1.,1.]:
			var top:Vector3=p+Vector3(d*.211,0.,.189)
			r.beam(top,p+Vector3(d*.211,.424,.289),.037,"b3a39c")
			for j in [-1.,1.]:
				r.beam(p+Vector3(d*.221,0.,.194*j),p+Vector3(d*.247,-.426,.244*j),.036,"9c8d87")
	c._solid(base+Y*.559,Vector3(.57,1.099,.716),false)
	var a:=Vector3(-7.851,.871,3.412)
	r.box(a,Vector3(.376,.038,.536),HOT,false,0.,"fabric")
	r.box(a+Vector3(-.185,-.245,.0),Vector3(.041,.529,.535),HOT,false,0.,"fabric")
	for z in [-.18,.191]:
		r.box(a+Vector3(-.207,-.245,z),Vector3(.011,.514,.042),LINEN)
		r.box(a+Vector3(.0,.024,z),Vector3(.366,.011,.04),LINEN)
	for i in 3:_soda(Vector3(-7.44+.183*i,.86,3.725+.139*cos(i*2.133)),[HOT,BLUE,HOT][i])
	var can:=Vector3(-6.742,.911,3.657)
	r.beam(can,can+X*.197,.106,"40786a")
	r.beam(can+X*.131,can+X*.161,.109,LINEN)
	r.beam(can-X*.009,can,.111,"b3a797")
	for i in 8:
		var q:=can+Vector3(-.106+.031*cos(i*1.346),-.052,-.121+.026*i)
		r.ball(q,Vector3(.082,.009,.104),"573838")
	for d in [-1.,1.]:
		var shoe:=Vector3(-5.878,.102,4.774+d*.211)
		var turn:=Basis(Y,1.77+.282*d)
		r.piece("s",shoe,Vector3(.196,.089,.391),LINEN,turn,"plain")
		r.piece("s",shoe+Y*.062,Vector3(.188,.129,.37),INK,turn,"fabric")
		r.piece("s",shoe+Y*.098-turn.z*.091,Vector3(.165,.137,.173),HOT,turn,"fabric")
		r.piece("s",shoe+Y*.151-turn.z*.091,Vector3(.124,.06,.117),INK,turn,"fabric")
		for j in 3:r.piece("b",shoe+Y*.126+turn.z*j*.038,Vector3(.126,.013,.018),LINEN,turn,"plain")

func _crunch():
	# Cold drinks, abandoned drafts, a calculator and the lamp left on.
	var at:=Vector3(7.804,.792,-4.859)
	r.cyl(at,.201,.034,PEACH)
	var turn:=Basis(X,.551)
	r.beam(at,at+Y*.512,.033,INK)
	r.beam(at+Y*.512,at+Vector3(-.139,.523,.159),.033,INK)
	var shade:=at+Vector3(-.166,.51,.174)
	lathe("desk_shade",[[.037,.0],[.137,.0],[.132,.032],[.059,.127],[0.,.137]],12)
	r.piece("desk_shade",shade-turn.y*.13,Vector3.ONE,PEACH,turn,"steel")
	r.piece("s",shade-turn.y*.129,Vector3.ONE*.108,"ffe488",Basis.IDENTITY,"warm")
	r.light(shade-Y*.164,"ffd395",.626,1.733)
	var calc:=Vector3(7.458,.812,-4.41)
	r.box(calc,Vector3(.131,.041,.207),INK)
	r.box(calc+Vector3(.0,.023,-.061),Vector3(.115,.016,.047),"8bcfb8")
	for j in 12:
		r.box(calc+Vector3((j%3-1)*.039,.024,-.012+.032*floorf(j/3.)),Vector3(.029,.015,.024),PEACH if j%3==0 else LINEN)
	var bin:=Vector3(8.356,.043,-3.996)
	lathe("draft_bin",[[0.,0.],[.184,0.],[.243,.45],[.253,.46],[.25,.48],[.218,.477],[.204,.365],[0.,.323]],10)
	r.piece("draft_bin",bin,Vector3.ONE,INK,Basis.IDENTITY,"steel")
	c._round_solid(bin+Y*.236,.436,.472,false)
	for j in 13:
		var q:=bin+Vector3(.121*cos(j*2.743),.423+j*.017,.124*sin(j*1.888))
		if j>8:q=bin+Vector3(-.341+.211*cos(j*1.294),.043,.395+.131*sin(j*2.335))
		r.piece("s",q,Vector3(.167,.107,.128),LINEN if j%3 else "f5c067",Basis(X,j*1.618),"plain")
		r.piece("b",q,Vector3(.112,.09,.071),LINEN,Basis(Y,j*2.412)*Basis(Z,.562),"plain")
	_soda(Vector3(6.48,.789,-4.926),INK)
	_soda(Vector3(5.601,.462,-4.563),HOT)
	_soda(Vector3(5.849,.462,-4.478),BLUE)
	var power:=Vector3(6.231,.316,-5.114)
	outlet(power)
	r.beam(power,power+Vector3(.311,-.196,.288),.026,INK)
	r.beam(power+Vector3(.311,-.196,.288),Vector3(6.836,.785,-4.985),.024,INK)
