extends "res://world/house_detail.gd"
## The former car bay is a potter's workshop. A glaze recipe travels from
## the workbench to the shelves beside the arch and the family table.
const AZUL:="236982"
const SEA:="3fa497"
const SUN:="ffbe53"
const CLAY:="b45030"
const WOOD:="814831"
const BONE:="f9e5c3"
const IRON:="443238"

func build():
	for x in [-10.,3.3]:
		ceiling_panel(x,x+6.7,-4.84,6.5,"fdd6a5")
		var left:bool=x<0.
		var rear:= -6.74 if left else 5.023
		face(-4.84,x,x+6.7,[[rear,2.33,1.12,2.811]] if left else [[rear,1.738,1.151,2.791],[9.042,1.017,1.934,2.817]],true)
		face(6.5,x,x+6.7,[] if left else [[6.65,2.111,.856,2.825]],false,"c1724a" if left else "e4b475")
		side(-10 if left else 10,-4.66,6.32,-1. if left else 1.,[[-3.27,1.71,1.746 if not left else 1.112,2.732],[.57,1.26,1.504,2.418],[4.423,1.87,1.112,2.734]],"db955f" if left else "ecc78b")
		var inner:float=-3.3 if left else 3.3
		side(inner,-4.661,-3.349,1. if left else -1.)
		side(inner,2.5,6.32,1. if left else -1.,[[4.48,1.29,.86,2.8]])
		for j in 4:
			var p:=Vector3(x+3.35,ceiling-.119,-3.51+j*2.771)
			r.box(p,Vector3(6.42,.246,.218),WOOD,false,0.,"oak")
			for d in [-1.,1.]:r.beam(p+Vector3(3.23*d,-.721,0.),p+X*d*2.385,.167,WOOD)
	ceiling_panel(-3.3,3.3,-3.35,2.5,"ffdfb1")
	ceiling_panel(-1.575,1.575,2.5,3.32,"cf8853")
	floor_panel(-3.3,3.3,-3.35,2.5,"d69a60","tile")
	floor_panel(-1.575,1.575,2.5,3.32,"b65842","tile")
	floor_panel(-10.,-3.3,-4.84,.71,"e49d69","tile")
	floor_panel(-10.,-3.3,.71,6.5,"987157","tile")
	floor_panel(3.3,6.41,-4.84,1.268,"cd8557")
	floor_panel(6.41,10.,-4.84,1.268,"59a6a8","tile")
	floor_panel(3.3,10.,1.268,6.5,"bc744e")
	face(2.5,-3.3,-1.575,[[-2.32,.79,.986,2.777]])
	face(2.5,1.575,3.3,[[2.32,.79,.986,2.777]])
	face(-3.35,-3.3,3.3,[[-2.237,1.325,.739,2.752],[0.,2.413,0.,2.705,AZUL],[2.237,1.325,.739,2.752]],true,"dc8456")
	side(-1.575,2.5,3.14,-1.)
	side(1.575,2.5,3.14,1.)
	face(3.32,-1.575,1.575,[[0.,2.04,0.,2.579,IRON]])
	c._box(Vector3(0.,3.039,3.354),Vector3(2.027,.917,.047),"355f6b")
	divider(true,-3.3,-3.35,2.5,[[-1.055,2.72]],"ebb370")
	divider(false,.71,-9.82,-3.3,[[-4.738,1.93,AZUL]],"c77a51")
	divider(true,3.3,-3.35,2.5,[[-1.055,2.72]],"ebb370")
	divider(true,6.41,-4.66,1.268,[[-.65,1.865,AZUL]],"efcb88")
	divider(false,1.268,3.3,9.82,[[4.882,1.962,WOOD]],"efcf9e")
	_salon()
	_dining()
	_pottery()
	_night()
	_glaze_studies()
	_courtyard_tiles()
	_breakfast()
	_textiles()
	_sale()
	_kiln()
	_court()
	_tour()
	r.end()

# Four silhouettes pulled from the same clay. Profiles turn back just
# inside the lip so the neck remains open from the player's eye level.
const PROFILES:=[
	[[.0,.0],[.128,.0],[.144,.024],[.13,.057],[.2,.146],[.24,.225],[.251,.313],[.232,.361],[.154,.42],[.103,.488],[.112,.548],[.133,.566],[.127,.594],[.084,.585],[.074,.481],[.136,.388],[.0,.346]],
	[[.0,.0],[.146,.0],[.151,.054],[.177,.112],[.204,.312],[.205,.358],[.157,.411],[.078,.443],[.064,.56],[.087,.568],[.084,.611],[.041,.601],[.041,.435],[.125,.386],[.0,.324]],
	[[.0,.0],[.111,.0],[.131,.045],[.198,.077],[.234,.166],[.238,.229],[.203,.319],[.141,.376],[.157,.43],[.192,.45],[.192,.485],[.122,.475],[.108,.355],[.157,.287],[.0,.156]],
	[[.0,.0],[.129,.0],[.146,.044],[.159,.109],[.151,.202],[.225,.303],[.224,.354],[.151,.389],[.141,.476],[.164,.56],[.187,.601],[.17,.618],[.127,.588],[.106,.451],[.103,.359],[.0,.241]]
]
const LINES:=[[[.25,.318],[.228,.367],[.121,.567]],[[.2,.308],[.205,.346],[.08,.579]],[[.237,.212],[.228,.25],[.181,.469]],[[.216,.295],[.222,.352],[.166,.582]]]

func _urn(at:Vector3,scale:float,color:String,trim_color:String):
	var variant:=posmod(roundi(at.x*6.71+at.z*9.556+at.y*2.51),4)
	var key:="fired_glaze_"+str(variant)
	lathe(key,PROFILES[variant],18)
	lathe("slip_band",[[.952,-.43],[1.,-.51],[1.025,-.36],[1.025,.37],[1.,.51],[.95,.44]],18)
	r.piece(key,at,Vector3.ONE*scale,color,Basis.IDENTITY,"steel")
	for layer in 3:
		var ring:Array=LINES[variant][layer]
		r.piece("slip_band",at+Y*ring[1]*scale,Vector3(ring[0],.024 if layer else .038,ring[0])*scale,trim_color,Basis.IDENTITY,"plain")
	if variant==2:
		var turn:=Basis(Y,PI*.471 if at.x>1.8 and at.y>.8 else .14)
		for d in [-1.,1.]:
			var prev:=at+turn*Vector3(.169*d,.421,0.)*scale
			for j in 7:
				var a:float=(j+1)*PI/7.
				var next:=at+turn*Vector3((.2+.086*sin(a))*d,.346+.087*cos(a),0.)*scale
				r.beam(prev,next,.037*scale,color)
				prev=next

func _salon():
	# The glazed door and diamond tile inlays lead from arch to patio.
	hall_mat(Vector3(0.,0.,2.445),AZUL,1.792)
	rug(Vector3(0.,0.,-.394),2.132,4.102,"bb5429","f5bf63")
	for i in 6:
		var p:=Vector3(0.,.079,-1.768+i*.573)
		for d in [-1.,1.]:
			r.box(p+X*.398*d,Vector3(.295,.011,.291),AZUL,false,PI*.25)
			r.box(p+X*.398*d+Y*.009,Vector3(.152,.012,.152),BONE,false,PI*.25)
	r.prop("sofa",Vector3(-2.494,0,.947),PI*.5,"a34830","ecb657")
	r.prop("plant",Vector3(-2.759,0,-2.634),0.,AZUL)
	var niche:=Vector3(2.813,1.721,1.292)
	r.box(niche+X*.277,Vector3(.099,2.432,1.778),"9d4f39",false,0.,"plaster")
	for j in 3:
		var ledge:=niche+Y*(j-1)*.839
		r.box(ledge,Vector3(.642,.088,1.881),WOOD,true,0.,"oak")
		for k in 3:_urn(ledge+Z*(k-1)*.534+Y*.044,.659+.116*((k+2*j)%3),[AZUL,CLAY,SEA][(k+j)%3],BONE)
	print_frame(Vector3(-3.183,1.973,1.312),PI*.5,"pottery",1.382,1.612,WOOD)
	for d in [-1.,1.]:
		r.box(Vector3(1.642*d,ceiling-.124,-.413),Vector3(.172,.245,5.547),WOOD,false,0.,"oak")
	# A suspended ring of six amber lanterns.
	var base:=Vector3(0.,2.886,-.447)
	r.beam(base+Y*.183,base+Y*.648,.054,IRON)
	r.cyl(base+Y*.19,.178,.206,IRON)
	for i in 6:
		var p:=base+Vector3(.63*cos(i*PI/3.),0.,.63*sin(i*PI/3.))
		r.beam(base+Y*.183,p,.045,IRON)
		r.box(p,Vector3(.19,.317,.189),SUN,false,PI*.25,"warm")
		r.cyl(p+Y*.173,.276,.089,IRON)
		r.cyl(p-Y*.166,.273,.067,IRON)
	r.light(base-Y*.273,"ffce83",1.374,5.861)

func _dining():
	r.prop("fridge",Vector3(-9.281,0,-4.133),0.,AZUL,SUN)
	r.prop("counter",Vector3(-7.919,0,-4.293),0.,WOOD,BONE)
	r.prop("sink",Vector3(-6.557,0,-4.293),0.,WOOD,BONE)
	r.prop("counter",Vector3(-5.183,0,-4.293),0.,WOOD,BONE)
	range_top(Vector3(-5.183,0,-4.293),IRON)
	r.prop("counter",Vector3(-3.878,0,-3.588),-PI*.5,WOOD,BONE)
	_urn(Vector3(-3.868,.968,-3.837),.821,AZUL,SUN)
	r.prop("table",Vector3(-7.489,0,-1.612),0.,WOOD,BONE)
	for d in [-1.,1.]:
		r.prop("chair",Vector3(-7.81,0,-1.612+d*.901),PI if d>0. else 0.,WOOD,AZUL)
		r.cyl(Vector3(-7.811,.812,-1.612+d*.251),.283,.023,BONE)
		r.cyl(Vector3(-7.811,.827,-1.612+d*.251),.208,.014,AZUL)
	basket(Vector3(-6.998,.802,-1.611),"f55528")
	r.prop("plant",Vector3(-9.118,0,-.248),0.,AZUL)
	pendant(-7.39,-1.639,.824,IRON,"ffe29b",1.5,5.43)
	pendant(-4.976,-1.689,.473,IRON,"ffce91",.837,4.02)

func _pottery():
	# Folding door, sealed while the kiln is in use.
	r.box(Vector3(-6.653,1.369,6.279),Vector3(5.384,2.735,.097),WOOD,false,0.,"oak")
	for i in 5:r.box(Vector3(-6.653,.196+i*.592,6.214),Vector3(5.412,.057,.049),IRON)
	r.prop("table",Vector3(-7.385,0,1.551),0.,WOOD,BONE)
	for i in 4:_urn(Vector3(-8.079+i*.423,.79,1.607+.093*sin(i*2.)),.63+.128*(i%2),[CLAY,AZUL,SEA,CLAY][i],BONE)
	for i in 2:
		var board:=Vector3(-7.403,1.889+i*.445,.949)
		r.box(board,Vector3(2.354,.065,.263),WOOD,false,0.,"oak")
		for j in 7:
			var tile:=board+Vector3((j-3)*.311,.161,.022)
			r.box(tile,Vector3(.251,.25,.04),[SEA,AZUL,CLAY,SUN,BONE][(j+2*i)%5])
			r.piece("b",tile+Z*.023,Vector3(.124,.124,.015),BONE if i==1 else AZUL,Basis(Z,PI*.25),"plain")
	# The hand wheel, a pot still on it, a low stool and a wire cutter.
	var center:=Vector3(-7.432,0.,4.009)
	r.box(center+Y*.193,Vector3(1.025,.379,.99),WOOD,true,0.,"oak")
	r.cyl(center+Y*.516,.362,.371,IRON)
	r.cyl(center+Y*.703,.866,.097,"b9b4a5")
	_urn(center+Y*.752,1.129,"ce673e","c8663f")
	r.prop("chair",Vector3(-8.439,0.,4.252),1.719,WOOD,AZUL)
	r.prop("shelf",Vector3(-3.785,0,5.412),-PI*.5,WOOD,BONE)
	r.prop("cabinet",Vector3(-9.383,0,2.089),PI*.5,AZUL,WOOD)
	r.box(Vector3(-7.452,2.825,.885),Vector3(2.173,.276,.033),IRON)
	r.label(Vector3(-7.452,2.831,.911),"PINE   ST   POTTERY",.171,BONE)
	pendant(-6.33,3.324,.499,IRON,"ffdda0",1.642,6.373)
	r.light(Vector3(-6.974,1.772,2.15),"ffbc7d",.718,3.492)

func _night():
	r.prop("desk",Vector3(4.892,0,-4.111),0.,WOOD,SUN)
	r.prop("chair",Vector3(4.471,0,-3.263),PI*.942,WOOD,AZUL)
	paper(Vector3(4.762,.795,-4.087),.13,"764439")
	r.prop("book",Vector3(4.341,.791,-4.221),-.38,AZUL,BONE)
	_urn(Vector3(5.476,.787,-4.077),.548,SEA,CLAY)
	pendant(4.778,-1.599,.423,IRON,"ffe2b5",1.113)
	shower(7.396,-4.01,AZUL,BONE)
	r.prop("toilet",Vector3(8.972,0,-4.049),0.,BONE,CLAY)
	r.prop("sink",Vector3(9.38,0,-1.211),-PI*.5,AZUL,BONE)
	towel(Vector3(8.188,1.581,1.038),PI,"ba5034")
	rug(Vector3(8.259,0.,-1.253),1.237,1.849,"e2b674",CLAY)
	pendant(8.027,-1.947,.309,IRON,"fff2c9",1.47)
	quilts(Vector3(7.712,0,2.718),0.,"bd633c",SEA,0)
	r.prop("lamp",Vector3(6.473,0,1.999),0.,IRON,SUN)
	r.prop("cabinet",Vector3(4.067,0,5.783),PI,AZUL,WOOD)
	r.prop("plant",Vector3(9.226,0,5.667),0.,CLAY)
	print_frame(Vector3(7.773,2.195,1.406),0.,"terrace",1.41,1.622,WOOD)
	rug(Vector3(6.918,0.,4.997),3.98,1.882,"b34729","ffecb5")
	awning(6.65,6.136,2.18,2.951,AZUL)
	pendant(6.5,4.232,.619,IRON,"ffdf98",1.33)

func _tour():
	r.room("kiln",Vector3(-4.81,0,3.443),Vector3(-6.416,1.231,5.582))
	r.room("salon",Vector3(0.,0.,.548),Vector3(2.814,1.722,1.33))
	r.room("gate",Vector3(0.,0.,6.424),Vector3(0.,1.406,3.314))
	r.room("sale",Vector3(3.321,0,11.871),Vector3(3.721,1.04,9.36))
	r.room("lanterns",Vector3(0.,0.,1.993),Vector3(.881,1.749,-2.514))
	r.room("dining",Vector3(-5.361,0,-1.055),Vector3(-7.222,1.201,-2.74))
	r.room("wheel",Vector3(-5.06,0,4.618),Vector3(-7.51,1.413,2.28))
	r.room("study",Vector3(4.872,0,-1.055),Vector3(5.473,1.531,-4.047))
	r.room("sketches",Vector3(4.882,0,-2.416),Vector3(6.117,1.782,-3.32))
	r.room("bath",Vector3(8.033,0,-.65),Vector3(8.18,1.464,-3.661))
	r.room("bedroom",Vector3(4.882,0,4.629),Vector3(7.973,1.334,2.651))
	r.route([Vector3(9.376,0.,11.871),Vector3(0.,0.,11.871),Vector3(0.,0.,7.772),Vector3(0.,0.,-1.055),Vector3(-5.6,0,-1.055),Vector3(-4.73,0,-1.055),Vector3(-4.73,0,3.196),Vector3(-5.06,0,4.865),Vector3(-4.73,0,3.196),Vector3(-4.73,0,-1.055),Vector3(4.882,0,-1.055),Vector3(4.882,0,-2.54),Vector3(4.882,0,-.65),Vector3(8.033,0,-.65),Vector3(4.882,0,-.65),Vector3(4.882,0,4.629),Vector3(4.882,0,-1.055),Vector3(0.,0.,-1.055),Vector3(0.,0.,-6.24)])

func _glaze_studies():
	# Ceramic silhouettes pattern the sample board. Hand-drawn clay forms
	# on tracing paper face the desk so the occupant can compare swatches.
	var board:=Vector3(6.282,1.917,-3.286)
	r.box(board,Vector3(.097,1.327,1.941),WOOD)
	r.box(board-X*.053,Vector3(.038,1.226,1.832),"ad744c")
	for i in 3:
		var at:=board+Vector3(-.087,.123,(i-1)*.58)
		r.piece("b",at,Vector3(.019,.653,.523),BONE,Basis(X,sin(i*2.03)*.074),"plain")
		var profile:Array=[[.071,.134,.157,.137,.084,.061,.099],[.086,.119,.153,.143,.107,.102,.121],[.067,.093,.102,.088,.077,.067,.071]][i]
		for d in [-1.,1.]:
			for j in 6:
				var a:=at+Vector3(-.023,-.213+j*.068,d*profile[j])
				var b:=at+Vector3(-.023,-.213+(j+1)*.068,d*profile[j+1])
				r.beam(a,b,.016,IRON)
		r.beam(at+Vector3(-.024,.193,-.092),at+Vector3(-.024,.193,.092),.014,IRON)
		r.beam(at+Vector3(-.024,-.215,-.093),at+Vector3(-.024,-.215,.093),.015,IRON)
		r.ball(at+Vector3(-.026,.264,0.),Vector3.ONE*.047,CLAY)
		for j in 3:r.box(at+Vector3(-.029,-.513,(j-1)*.179),Vector3(.022,.187,.149),[SEA,BONE,CLAY,AZUL,SUN,SEA,CLAY,SUN,BONE][i*3+j])
	r.label(board+Vector3(-.102,.539,0.),"GLAZE   TESTS",.112,BONE,-PI*.5)
	var rail:=Vector3(3.483,2.177,-3.871)
	r.box(rail,Vector3(.085,.146,1.383),WOOD)
	for i in 2:
		var hook:=rail+X*.074+Z*(i-.5)*.661
		var tone:String=AZUL if i else "ca6735"
		r.beam(hook-X*.087,hook+X*.077,.054,IRON)
		for d in [-1.,1.]:
			r.beam(hook,hook+Vector3(.036,-.358,d*.137),.024,BONE)
			r.beam(hook+Vector3(.022,-.821,d*.156),hook+Vector3(.052,-1.085,d*.273),.022,BONE)
		r.box(hook+Vector3(.037,-.619,0.),Vector3(.044,.563,.324),tone,false,0.,"fabric")
		r.box(hook+Vector3(.042,-1.082,0.),Vector3(.053,.649,.513),tone,false,0.,"fabric")
		r.box(hook+Vector3(.079,-1.016,0.),Vector3(.045,.228,.365),WOOD if i else SEA,false,0.,"fabric")
		r.box(hook+Vector3(.084,-.81,0.),Vector3(.048,.037,.531),BONE,false,0.,"fabric")
	r.prop("mug",Vector3(5.114,.794,-3.976),.281,AZUL)
	for i in 4:
		var a:=Vector3(5.092+.015*i,.84,-3.984)
		var b:=a+Vector3((i-1.5)*.053,.315,.053*sin(i*2.))
		r.beam(a,b,.021,[CLAY,SEA,WOOD,SUN][i])
		r.beam(b,b+Y*.061,.029,"af6636")

func _courtyard_tiles():
	# Geometric frieze wrapping three walls above the copper basin.
	for wall in [[Vector3(9.777,1.333,-1.786),-PI*.5,17],[Vector3(8.162,1.333,-4.625),0.,10],[Vector3(8.156,1.333,1.129),PI,10]]:
		var b:=Basis(Y,wall[1])
		var count:int=wall[2]
		var p:Vector3=wall[0]
		r.box(p,Vector3(count*.312,.331,.043),AZUL,false,wall[1],"tile")
		for d in [-1.,1.]:r.box(p+Y*.164*d,Vector3(count*.312,.043,.054),"d7a049",false,wall[1])
		for i in count:
			var at:=p+b*Vector3((i-float(count-1)*.5)*.312,0.,.026)
			r.piece("b",at,Vector3(.176,.176,.018),SEA if i%2 else BONE,b*Basis(Z,PI*.25),"plain")
			r.box(at+b.z*.015,Vector3(.086,.086,.019),CLAY if i%2 else SUN,false,wall[1])
	vanity(Vector3(9.38,0.,-1.211),-PI*.5,WOOD,CLAY,AZUL)
	r.box(Vector3(9.766,1.727,-1.211),Vector3(.094,1.042,1.097),WOOD)
	towel(Vector3(6.634,1.967,-2.358),PI*.5,CLAY)
	towel(Vector3(9.681,1.953,-2.941),-PI*.5,AZUL)
	bath_shelf(Vector3(9.073,1.583,-4.476),0.,WOOD,AZUL)
	r.box(Vector3(8.242,.611,1.153),Vector3(3.17,1.205,.031),"e2ba79",false,0.,"tile")
	r.box(Vector3(9.779,.611,-1.86),Vector3(.039,1.205,5.812),"d3b684",false,0.,"tile")

func _breakfast():
	splash(Vector3(-5.125,1.252,-4.612),1.214,AZUL,BONE)
	plates(Vector3(-8.144,.944,-4.271),4,AZUL)
	outlet(Vector3(-8.059,1.284,-4.606))
	album_photo(Vector3(-9.249,.985,-3.721),0.,-.066,"79a7bb","bf7a3d")
	r.prop("mug",Vector3(-7.589,.95,-4.292),-.51,SEA)
	r.prop("mug",Vector3(-7.237,.95,-4.342),-.09,CLAY)
	var pan:=Vector3(-5.388,1.102,-4.107)
	r.cyl(pan,.337,.225,"974724")
	r.cyl(pan+Y*.132,.367,.052,"c37745")
	r.cyl(pan+Y*.182,.083,.052,IRON)
	for d in [-1.,1.]:r.beam(pan+X*.153*d,pan+X*.256*d+Y*.041,.038,IRON)
	for d in [-1.,1.]:
		var p:=Vector3(-7.811,.846,-1.612+d*.243)
		r.beam(p+X*.216-Z*.089,p+X*.216+Z*.091,.015,IRON)
		r.cyl(p+X*.216+Z*.088,.064,.023,IRON)
	var spot:=Vector3(-7.39,2.677,-1.639)
	for j in 3:r.cyl(spot+Y*(j-.21)*.123,.706-.142*j,.084,AZUL if j%2 else CLAY)
	r.cyl(spot-Y*.079,.511,.111,"ffc665")
	r.light(spot-Y*.267,"ffbe57",.85,2.731)
	# Read through the hallway from the back patio.
	_urn(Vector3(-2.411,.088,-4.167),1.361,SEA,CLAY)
	_urn(Vector3(-1.895,.088,-4.119),.833,CLAY,BONE)

func _textiles():
	# A woven runner and a pair of glazed bead posts framing the bed.
	var at:=Vector3(7.712,.769,3.157)
	r.box(at,Vector3(1.726,.027,.526),AZUL,false,0.,"fabric")
	for i in 6:
		var p:=at+X*(i-2.5)*.276
		r.box(p+Y*.021,Vector3(.145,.016,.142),SUN if i%2 else CLAY,false,PI*.25)
	for d in [-1.,1.]:
		for j in 2:r.box(at+Z*(.163+.061*j)*d+Y*.018,Vector3(1.729,.013,.021),BONE)
		var post:=Vector3(7.712+.872*d,0.,1.657)
		r.cyl(post+Y*.718,.108,1.429,WOOD)
		r.ball(post+Y*1.449,Vector3.ONE*.157,AZUL)
		r.cyl(post+Y*1.53,.129,.079,SUN)
	var stand:=Vector3(8.979,.594,1.917)
	r.box(stand,Vector3(.616,.627,.614),WOOD,true,0.,"oak")
	r.box(stand+Y*.326,Vector3(.687,.061,.696),CLAY,false,0.,"tile")
	for d in [-1.,1.]:r.box(stand+Y*.128*d+Z*.31,Vector3(.527,.197,.051),"ab6043")
	for d in [-1.,1.]:r.cyl(stand-Y*.407+X*d*.172,.105,.334,WOOD)
	r.prop("book",stand+Y*.391,.228,AZUL)
	_urn(stand+Vector3(.165,.367,-.129),.417,SEA,SUN)
	# Several clay tests and one visibly collapsed pot.
	for i in 10:
		var p:=Vector3(-7.511+.673*cos(i*1.49),.042,4.017+.617*sin(i*2.343))
		r.ball(p,Vector3(.123,.026,.078) if i%3 else Vector3(.221,.033,.137),"db8755")
	r.box(Vector3(-7.373,.192,1.561),Vector3(.995,.344,.681),"8d563e",true,0.,"oak")
	r.box(Vector3(-7.373,.202,1.911),Vector3(.462,.18,.023),BONE)
	r.label(Vector3(-7.373,.202,1.93),"BISQUE",.106,IRON)

func _sale():
	# The street-side hedge is a natural backstop for the weekend display.
	var p:=Vector3(3.42,.0,9.313)
	r.prop("table",p,0.,WOOD,SUN)
	c._footprint(p+Y*.4,Vector3(1.858,.803,.881))
	r.box(p+Y*.781,Vector3(1.896,.049,.912),AZUL,false,0.,"fabric")
	r.box(p+Y*.658+Z*.448,Vector3(1.892,.299,.038),AZUL,false,0.,"fabric")
	for i in 3:
		var at:=p+Vector3((i-1)*.552,.807,.064*sin(i))
		_urn(at,[.746,1.099,.884][i],[SEA,CLAY,SUN][i],BONE)
		var top:=at+Vector3(0.,[.746,1.099,.884][i]*.395,.147)
		r.beam(top,at+Vector3(.097,.279,.258),.013,IRON)
		r.box(at+Vector3(.097,.212,.254),Vector3(.153,.184,.019),BONE,false,0.,"fabric")
		r.label(at+Vector3(.097,.219,.271),["$8","$14","$9"][i],.086,IRON)
	r.label(p+Vector3(0.,.654,.488),"SATURDAY   POT   SALE",.132,BONE)
	_urn(Vector3(4.873,.052,9.351),1.78,CLAY,AZUL)
	c._round_solid(Vector3(4.873,.511,9.351),.77,1.015)
	wall_light(Vector3(-3.141,2.189,-2.8),PI*.5,CLAY)
	wall_light(Vector3(3.141,2.189,-2.8),-PI*.5,AZUL)

func _kiln():
	var p:=Vector3(-6.694,0.,5.622)
	var casing:="6d6a6c"
	var trim_iron:="352e38"
	c._round_solid(p+Y*.659,1.07,1.32,false)
	for d in [-1.,1.]:
		r.box(p+X*d*.328+Y*.116,Vector3(.126,.218,.731),trim_iron)
	r.cyl(p+Y*.743,1.001,1.114,casing)
	for i in 3:
		var y:=i*.352+.229
		r.cyl(p+Y*y,1.036,.044,trim_iron)
		r.cyl(p+Y*(y+.045),1.027,.052,"c2aca0")
		r.cyl(p+Y*(y+.309),1.031,.039,"b9ad9c")
	r.cyl(p+Y*1.327,1.052,.091,"c8a07c")
	r.cyl(p+Y*1.388,.937,.039,"ffdbac")
	var knobs:=p+Vector3(.446,.766,-.246)
	var side:=Basis(Y,2.08)
	r.piece("b",knobs,Vector3(.306,.714,.161),"8e392a",side,"steel")
	for j in 3:
		var at:=knobs+Y*(j-1)*.182+side.z*.08
		r.beam(at,at+side.z*.096,.129,trim_iron)
		r.piece("b",at+side.z*.096,Vector3(.016,.071,.012),BONE,side*Basis(Z,j*.683),"plain")
	var gauge:=p+Vector3(.0,1.071,-.515)
	r.beam(gauge,gauge-Z*.049,.222,trim_iron)
	r.beam(gauge-Z*.053,gauge-Z*.067,.193,BONE)
	r.beam(gauge-Z*.069,gauge+Vector3(-.06,.061,-.07),.016,CLAY)
	for d in [-1.,1.]:
		r.beam(p+Vector3(d*.122,1.325,-.458),p+Vector3(d*.122,1.328,-.612),.048,trim_iron)
	r.beam(p+Vector3(-.141,1.328,-.613),p+Vector3(.141,1.328,-.613),.063,WOOD)
	var hood:=p+Y*1.941
	lathe("kiln_fan",[[.503,.0],[.549,.0],[.55,.046],[.149,.387],[0.,.387]],16)
	r.piece("kiln_fan",hood,Vector3.ONE,casing,Basis.IDENTITY,"steel")
	r.cyl(hood-Y*.018,1.,.039,"372933")
	r.beam(hood+Y*.311,p+Y*ceiling,.249,casing)
	for j in 6:r.cyl(hood+Y*(.431+.191*j),.269,.036,"beada1")
	for j in 3:
		var block:=p+Vector3(-1.312,.185+j*.256,.021)
		r.piece("s",block,Vector3(1.107,.38,.647),"af763f",Basis(Y,.25*j),"fabric")
		r.piece("s",block,Vector3(.441,.39,.675),"6f3925",Basis(Y,.25*j),"fabric")
	c._solid(p+Vector3(-1.312,.422,.021),Vector3(.942,.812,.582),false)
	for i in 8:
		var chip:=p+Vector3(-.736+.29*sin(i*1.443),.044,-.531+.129*sin(i*3.82))
		r.box(chip,Vector3(.078,.023,.112),[CLAY,SEA,"c47757"][i%3],false,i*.772)

func _court():
	# A pair of wrought grilles moves with the actual glass doors.
	for part in r.site.doors[1].leaves:
		var pieces:=[]
		for j in 4:
			var lo:=.388+j*.491
			var x:float=.472*part[2]
			var at:=Vector3(x,lo+.244,.054)
			for a in [-1.,1.]:
				for b in [-1.,1.]:
					pieces.append([at+Vector3(a*.142,b*.125,0.),Vector3(.029,.392,.032),Basis(Z,-a*b*.848),IRON,6])
			pieces.append([at,Vector3(.185,.186,.041),Basis(Z,PI*.25),IRON,6])
			pieces.append([at+Z*.022,Vector3(.103,.103,.038),Basis(Z,PI*.25),"af6b34",6])
		door_trim(part[0],"b",pieces)
	for at in [Vector3(6.65,2.988,6.561),Vector3(-6.74,2.927,-4.913),Vector3(5.023,2.928,-4.913)]:
		c._box(at,Vector3(2.806,.139,.272),WOOD)
		c._box(at+Y*.084,Vector3(2.914,.069,.29),"a95638")
		for d in [-1.,1.]:
			c._box(at+Vector3(d*1.263,-.144,0.),Vector3(.114,.233,.233),WOOD,Basis(X,.248))
	for x in [-9.847,-3.463,3.463,9.847]:
		var tab:=Vector3(x,3.356,6.642)
		c._box(tab,Vector3(.161,.188,.489),WOOD)
		c._box(tab-Y*.139,Vector3(.124,.125,.322),"9f653e")
	for x in [-6.646,6.643]:
		stucco_skirt(Vector3(x,0.,-4.872),6.67,PI,"b06644","da964e")
	# The original shallow covered gallery opens onto a long timber arbor.
	for d in [-1.,1.]:
		var p:=Vector3(d*2.82,0.,-6.989)
		c._box(p+Y*1.728,Vector3(.165,3.458,.165),WOOD)
		c._solid(p+Y*1.728,Vector3(.231,3.452,.231))
		c._box(p+Y*.278,Vector3(.321,.556,.321),"b76c4c")
		c._box(p+Vector3(0.,3.374,1.112),Vector3(.212,.177,2.859),WOOD)
		c._beam(p+Y*2.719,p+Y*3.378+Z*.652,.109,WOOD,"b")
		c._beam(p+Y*2.719,p+Y*3.371-X*.648*d,.111,WOOD,"b")
		var lantern:=p+Vector3(-.639*d,2.736,.707)
		r.beam(lantern,lantern+Y*.824,.032,IRON)
		r.piece("b",lantern,Vector3(.242,.355,.244),SUN,Basis(Y,.781),"warm")
		for end in [-1.,1.]:
			r.cyl(lantern+Y*.192*end,.352,.055,IRON)
			r.box(lantern+X*.168*end,Vector3(.021,.377,.021),IRON)
			r.box(lantern+Z*.168*end,Vector3(.021,.377,.021),IRON)
		garden_tub(p+X*d*.588,.861,AZUL,"38854f","fff5d7")
		c._round_solid(p+X*d*.588+Y*.282,.521,.566)
	for i in 8:
		c._box(Vector3(0.,3.518,-5.073-.292*i),Vector3(6.314,.131,.168),WOOD)
	for i in 3:
		for j in 4:
			c._emit("b",Vector3((i-1)*1.269,.018,-5.399-j*.609),Vector3(1.244,.045,.589),["cd7149","be663f","d88450"][(i+j*2)%3],Basis.IDENTITY,"stone")
