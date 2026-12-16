extends "res://world/residence.gd"
## Chapman Grand. Warm oak, brushed brass and dark teal carry from the
## reception desk through three distinct levels of residential life.
const TEAL:="206163"
const BRASS:="d5ad66"
const POMEGRANATE:="913c36"
const OAK:="86503b"
const IVORY:="f3e3c1"
const PASTELS:=["d8ac57","964949","446482","627852","e4c1a4","6c4c73"]

func build(c):
	open(c,true)
	var ground=public_rooms()
	var suite=preload("res://world/jackson.gd").new().build(c,levels[1],linen)
	route([ground,suite,studio(),games()])
	grand_trim()
	backstage()
	close()

func public_rooms()->Array:
	level(0)
	for x in [-8.42,-2.72,3.395]:
		for z in [-2.30,2.49]:flush(x,z,"ffe1ab",1.93,5.93)
	# Reception desk and slatted wall, split west return to the laundry.
	divide(foot(-2.672,-2.684),foot(4.393,-2.684),"22666c")
	for j in 2:
		for i in 9:
			r.box(p(-2.476+5.44*j+.143*i,1.684,-2.58),Vector3(.092,3.36,.063),OAK,false,0.,"oak")
	r.label(p(.814,2.294,-2.55),"G R A N D",.405,IVORY)
	r.label(p(.814,1.94,-2.552),"R E S I D E N C E   •   0 1",.134,BRASS)
	for j in 2:r.prop("counter",foot(-.083+1.6*j,-.781),0.,OAK,BRASS)
	r.box(p(.709,.988,-.663),Vector3(3.291,.105,.681),"efe0c8",false,0.,"tile")
	r.prop("chair",foot(1.111,-1.719),0.,TEAL,BRASS)
	r.prop("plant",foot(-2.056,-1.734),0.,OAK)
	r.prop("book",p(-.274,1.042,-.623),.14,TEAL)
	r.prop("mug",p(1.798,1.042,-.647),0.,"bd4d32")
	r.box(p(.971,1.191,-.694),Vector3(.083,.30,.117),"372e33")
	r.box(p(.971,1.508,-.694),Vector3(.822,.503,.104),"333143")
	r.box(p(.971,1.497,-.632),Vector3(.275,.084,.034),BRASS)
	r.prop("rug",foot(4.011,1.665),0.,TEAL,BRASS)
	# Package room. The empty slot has one lonely "sorry we missed you" slip.
	r.box(p(.822,1.271,-2.844),Vector3(6.818,2.531,.147),TEAL)
	for j in 9:
		for k in 4:
			var q:=p(-2.076+.73*j,.36+k*.581,-2.942)
			r.box(q,Vector3(.698,.551,.103),"36565b" if k%2==1 else "3d6568",false,0.,"steel")
			r.box(q-Z*.066,Vector3(.214,.093,.05),IVORY)
			r.box(q+X*.218-Z*.067,Vector3(.048,.133,.046),BRASS)
	for i in 5:
		var q:=p(4.59+.063*i,.224+.394*i,-3.908)
		r.box(q,Vector3(.721,.393,.754),"be8758",false,0.,"oak")
		r.box(q-X*.369,Vector3(.014,.391,.103),IVORY)
	g._solid(p(4.752,1.,-3.908),Vector3(.943,2.,.754),false)
	# Reading nook and folding station.
	linen.sofa(foot(-1.22,4.164),PI,"2c7473",BRASS,0)
	r.prop("lamp",foot(-3.051,4.247),0.,OAK,"edd9b8")
	r.prop("rug",foot(-1.184,2.726),0.,"ab684b",IVORY)
	r.prop("chair",foot(-3.232,2.984),1.88,TEAL,BRASS)
	r.prop("plant",foot(1.099,4.321),0.,TEAL)
	divide(foot(-5.161,-5.043),foot(-5.161,-.357),"d4c4ab")
	divide(foot(-5.161,2.449),foot(-5.161,5.043),"d4c4ab")
	r.label(p(-5.067,1.856,3.66),"WASH  &  FOLD",.257,TEAL,PI*.5)
	gallery.grove(p(-5.055,1.679,-1.811),PI*.5,"2e6774",BRASS,0)
	# Front-loading laundry machines, stacked in pairs.
	for i in 4:
		var q:=foot(-10.422,-3.453+1.18*i)
		for k in 2:
			var at:=q+U*(.575+k*1.119)
			r.box(at,Vector3(.986,1.091,1.116),"bbc5bf",true,0.,"steel")
			r.box(at+X*.485+U*.399,Vector3(.058,.186,1.074),TEAL)
			r.box(at+Vector3(.524,.399,-.205),Vector3(.039,.113,.334),"96d4b7",false,0.,"warm")
			r.beam(at+X*.487-U*.041,at+X*.575-U*.041,.724,"3b3846")
			r.beam(at+X*.573-U*.041,at+X*.607-U*.041,.541,"55718a")
			r.ball(at+Vector3(.558,-.202,.061),Vector3(.111,.163,.38),PASTELS[i+k])
	r.prop("table",foot(-7.639,-3.514),PI*.5,OAK,IVORY)
	r.prop("sink",foot(-5.615,-3.876),-PI*.5,TEAL,IVORY)
	for j in 5:r.box(p(-7.661,.834+.098*j,-3.988),Vector3(.514,.097,.59),PASTELS[j],false,.018*j,"fabric")
	linen.sofa(foot(-7.592,4.017),PI,"b37534","dbceab",2)
	r.prop("rug",foot(-7.592,2.871),0.,TEAL,"dbceab")
	return [foot(6.31,1.00),spot("Front desk",1.661,1.721,.781,1.24,-1.961),
		foot(-3.904,1.063),foot(-3.904,-3.853),spot("Parcel room",.921,-3.853,1.953,1.167,-2.792),
		foot(-3.904,-3.853),foot(-3.904,1.063),spot("Wash and fold",-7.298,1.063,-10.031,1.193,-1.452),
		foot(-3.904,1.063),foot(6.31,1.00)]

func studio()->Array:
	level(2)
	entrance(4.5,0.,1.92,"d3c2ad",TEAL,"301   /   SIDE B")
	flush(2.24,.725)
	flush(-3.545,-2.831,"ffd7b3")
	flush(-8.416,-1.615,"ffb783")
	flush(-5.004,3.182,"ffce85")
	divide(foot(-5.54,-4.999),foot(-5.54,-.964),"5b3344")
	divide(foot(-5.54,1.121),foot(-5.54,5.013),"834943")
	# Record library. A pair of workstations face each other through glass.
	divide(foot(-1.42,-.941),foot(-1.42,-4.981),"89503d")
	r.prop("desk",foot(-3.53,-4.359),0.,OAK)
	r.prop("chair",foot(-3.071,-3.254),2.72,"344853")
	r.prop("rug",foot(-3.649,-2.721),0.,"753b41",BRASS)
	r.prop("shelf",foot(-1.818,-2.235),-PI*.5,OAK,BRASS)
	r.prop("shelf",foot(-5.164,-2.235),PI*.5,OAK,BRASS)
	for j in 2:
		var q:=p(-3.924+j*.785,.805,-4.359)
		r.box(q,Vector3(.661,.065,.543),"362737")
		r.cyl(q+U*.048,.444,.033,"1f2334")
		r.cyl(q+U*.071,.182,.021,"d45d36")
		r.beam(q-X*.269+U*.082+Z*.201,q-X*.106+U*.083,.026,IVORY)
	# Live room with a red sofa, ribbon microphone and tiny golden record.
	linen.sofa(foot(-4.21,4.186),PI,"a23d36",BRASS,0)
	linen.sofa(foot(-.74,4.155),PI,"d78a38",TEAL,2)
	r.prop("rug",foot(-2.4,2.901),0.,"3f5967",IVORY)
	r.prop("plant",foot(1.311,4.186),0.,TEAL)
	r.prop("lamp",foot(-2.42,4.405),0.,OAK,IVORY)
	for i in 2:
		r.prop("counter",foot(.473+1.606*i,-4.518),0.,TEAL,IVORY)
	r.prop("fridge",foot(3.593,-4.453),0.,"767a70")
	r.prop("sink",foot(4.03,-2.808),-PI*.5,OAK,IVORY)
	r.prop("table",foot(1.42,-2.173),0.,OAK,IVORY)
	r.prop("chair",foot(.115,-2.16),PI*.5,TEAL)
	r.prop("chair",foot(2.703,-2.16),-PI*.5,TEAL)
	r.prop("mug",p(1.04,.78,-2.265),.312,"d36739")
	r.prop("book",p(1.777,.78,-2.187),.086,TEAL)
	gallery.LP(p(4.383,1.719,2.926),-PI*.5,"643943",BRASS,1)
	r.cyl(p(2.301,.072,3.072),.527,.143,"27273b")
	r.cyl(p(2.301,.805,3.072),.051,1.508,"27273b")
	r.cyl(p(2.301,1.643,3.072),.172,.299,"9b998a")
	for k in 4:r.cyl(p(2.301,1.581+k*.051,3.072),.183,.026,"262337")
	# Bedroom at the back of the sound booth.
	linen.bed(foot(-9.379,-3.658),0.,"935133","e2ac66",2)
	r.prop("lamp",foot(-10.569,-3.766),0.,BRASS,IVORY)
	r.prop("cabinet",foot(-6.787,-4.53),0.,OAK)
	r.prop("rug",foot(-8.186,-1.357),0.,"74506d",IVORY)
	r.prop("desk",foot(-7.66,4.454),PI,OAK)
	gallery.study(p(-7.66,.782,4.454),PI,"922230",true)
	jackets()
	r.prop("chair",foot(-7.415,3.492),0.,TEAL)
	r.prop("shelf",foot(-10.53,3.169),PI*.5,OAK,TEAL)
	for i in 4:
		var q:=p(-11.031,1.724,-2.+i*1.104)
		r.box(q,Vector3(.061,1.286,1.018),PASTELS[i+1],false,0.,"oak")
		var finish:=BRASS if i%2==0 else "bfc2c4"
		for side_i in [-1.,1.]:
			r.box(q+X*.039+U*.618*side_i,Vector3(.116,.058,1.019),finish,false,0.,"steel")
			r.box(q+X*.039+Z*.482*side_i,Vector3(.116,1.189,.058),finish,false,0.,"steel")
		r.box(q+X*.059-U*.493,Vector3(.05,.121,.521),finish)
		r.box(q+X*.086-U*.491,Vector3(.009,.017,.314),"312617")
		q+=U*.087
		r.beam(q,q+X*.064,.752,BRASS if i==2 else "292637")
		r.beam(q+X*.064,q+X*.089,.235,"f6dfbd" if i%2==0 else "c34341")
	var lane:=foot(side,0.)
	return [lane,spot("Side B",1.485,0.,-.321,1.02,3.647),foot(-3.485,0.),
		spot("Mixing desk",-3.485,-1.781,-3.699,1.,-4.298),foot(-3.485,0.),
		spot("Sleeper hit",-7.862,0.,-10.233,1.21,-2.23),lane]

func games()->Array:
	level(3)
	entrance(4.5,0.,1.92,"c7ad95","763f34","401   /   LOOKOUT")
	flush(2.44,-1.2)
	flush(-4.417,2.92,"ffce85",1.76,5.474)
	flush(-8.492,-1.878)
	divide(foot(-5.205,-5.02),foot(-5.205,-1.424),TEAL)
	divide(foot(-5.205,1.24),foot(-5.205,5.013),TEAL)
	# Felt and brass pool table with a half-finished break.
	var center:=p(-1.441,.847,-2.65)
	r.box(center,Vector3(3.491,.292,1.975),OAK,false,0.,"oak")
	r.box(center+U*.15,Vector3(3.284,.024,1.765),"1d805a",false,0.,"fabric")
	g._solid(center-U*.348,Vector3(3.491,.994,1.975),false)
	for d in [-1.,1.]:
		for f in [-1.,1.]:r.box(center+Vector3(1.491*d,-.51,.814*f),Vector3(.181,.701,.181),OAK)
		for j in 3:r.cyl(center+Vector3((j-1)*1.62,.177,.85*d),.14,.041,"272230")
		r.box(center+Z*d*.933+U*.191,Vector3(3.465,.082,.096),BRASS)
		r.box(center+X*d*1.687+U*.191,Vector3(.104,.082,1.828),BRASS)
	for j in 13:
		r.ball(center+Vector3(1.32*sin(1.298*j),.226,.69*cos(.783*j)),Vector3.ONE*.123,PASTELS[j%6])
	r.ball(center+Vector3(-.495,.226,.103),Vector3.ONE*.123,IVORY)
	var light:=center+U*1.68
	r.box(light,Vector3(2.37,.164,.47),TEAL)
	r.box(light-U*.08,Vector3(2.184,.054,.424),"ffd994",false,0.,"warm")
	r.light(light-U*.13,"ffe5ac",1.88,4.282)
	for d in [-1.,1.]:r.beam(light+X*.944*d,p(-1.441+.944*d,ceiling,-2.65),.041,BRASS)
	linen.sofa(foot(1.893,4.155),PI,"7c3436",BRASS,0)
	linen.sofa(foot(-1.589,4.155),PI,"7c3436",BRASS,2)
	r.prop("lamp",foot(.107,4.314),0.,BRASS,IVORY)
	r.prop("rug",foot(.107,2.594),0.,TEAL,BRASS)
	r.prop("plant",foot(3.721,4.246),0.,TEAL)
	for j in 2:r.prop("counter",foot(1.552+j*1.60,-4.52),0.,TEAL,IVORY)
	r.prop("fridge",foot(3.872,-4.562),0.,"c4884a")
	r.prop("sink",foot(4.03,-2.308),-PI*.5,OAK,IVORY)
	r.prop("shelf",foot(-4.839,3.211),PI*.5,OAK,BRASS)
	r.prop("tv",foot(-10.624,1.917),PI*.5,OAK,BRASS)
	linen.sofa(foot(-6.424,1.917),-PI*.5,TEAL,BRASS,0)
	r.prop("rug",foot(-8.501,1.837),0.,"83443e",BRASS)
	r.prop("lamp",foot(-10.393,3.234),0.,BRASS,IVORY)
	linen.bed(foot(-9.323,-3.692),0.,TEAL,IVORY,3)
	r.prop("cabinet",foot(-6.692,-4.54),0.,OAK)
	gallery.reels(p(-5.319,1.643,-2.879),-PI*.5,"ab4b31",BRASS)
	var lane:=foot(side,0.)
	return [lane,spot("The lookout",.276,0.,-1.524,1.03,-2.634),foot(-5.84,0.),
		foot(-5.904,-.958),spot("Film night",-7.879,-.958,-9.761,.914,.651),
		foot(-5.904,-.958),foot(-5.84,0.),lane]

func drapes(x:float,z:float,col:String):
	var h:=ceiling-.152
	r.beam(p(x-1.248,h,z),p(x+1.248,h,z),.044,BRASS)
	for d in [-1.,1.]:
		linen.curtain(p(x+d*.911,h,z),PI,.617,h-.247,col,-d)

func grand_trim():
	level(0)
	drapes(-3.14,4.828,TEAL)
	drapes(.107,4.828,TEAL)
	r.box(p(-9.174,1.779,-4.91),Vector3(2.517,.672,.058),TEAL)
	r.label(p(-9.173,1.781,-4.839),"WASH  $1    /    DRY  75¢",.192,IVORY)
	r.box(p(-9.058,.291,-4.365),Vector3(.618,.586,.642),"b88059",true,0.,"oak")
	for k in 4:r.box(p(-9.058,.632+k*.086,-4.365),Vector3(.584,.086,.578),PASTELS[k],false,.038*k,"fabric")
	r.box(p(1.728,.784,-.413),Vector3(.927,.214,.037),TEAL)
	r.label(p(1.734,.781,-.383),"RECEPTION",.112,IVORY)
	level(2)
	drapes(-3.14,4.815,POMEGRANATE)
	drapes(.101,4.815,POMEGRANATE)
	gallery.LP(p(-5.427,1.408,2.902),PI*.5,TEAL,BRASS,0)
	for j in 2:
		r.box(p(-4.642,.608,1.77+j*2.481),Vector3(.538,1.213,.498),"392b35",true)
		for k in 2:r.beam(p(-4.37,.391+k*.449,1.778+j*2.481),p(-4.351,.391+k*.449,1.778+j*2.481),.358 if k==0 else .181,"1c2432")
	r.prop("table",foot(-2.171,2.304),0.,OAK,BRASS)
	r.prop("book",p(-2.038,.791,2.391),.271,POMEGRANATE)
	r.prop("mug",p(-2.806,.781,2.203),0.,TEAL)
	for d in [-1.,1.]:
		r.box(p(-3.422+d*1.581,1.747,-4.895),Vector3(.822,1.641,.073),"393242",false,0.,"fabric")
		for k in 6:r.box(p(-3.422+d*1.581,1.083+.24*k,-4.842),Vector3(.77,.069,.101),"4f4454",false,0.,"fabric")
	level(3)
	drapes(-9.62,4.773,TEAL)
	drapes(-6.38,4.773,TEAL)
	# Pool rack and chalk score. TV surround doubles as a film library.
	r.box(p(-5.079,1.649,-2.814),Vector3(.078,.751,1.578),"234442",false,0.,"fabric")
	r.label(p(-5.027,1.764,-2.828),"WINNER  STAYS",.135,IVORY,PI*.5)
	r.label(p(-5.027,1.511,-2.828),"JACKSON  0    HOUSE  6",.097,BRASS,PI*.5)
	for j in 5:
		r.beam(p(-4.916,.096,-4.417+j*.106),p(-5.064,1.712,-4.417+j*.106),.038,"ac6b33")
	r.box(p(-5.009,1.049,-4.196),Vector3(.195,.076,.678),OAK)
	r.prop("shelf",foot(-10.711,.155),PI*.5,OAK,TEAL)
	gallery.reels(p(-8.189,1.689,4.928),PI,POMEGRANATE,BRASS)
	r.prop("table",foot(-8.494,1.859),PI*.5,OAK,BRASS)
	r.prop("mug",p(-8.641,.781,1.716),.73,POMEGRANATE)
	r.prop("book",p(-8.392,.788,2.353),.357,TEAL)
	r.prop("plant",foot(-5.932,4.194),0.,TEAL)
	r.prop("lamp",foot(-7.899,-4.169),0.,OAK,IVORY)
	gallery.reels(p(4.371,1.677,2.439),-PI*.5,TEAL,BRASS)
	r.prop("rug",foot(2.621,-2.414),PI*.5,"74543d",BRASS)
	for j in 3:
		var q:=p(2.232+.392*j,.944,-4.476)
		r.cyl(q+U*.117,.234,.234,"aa652e")
		r.cyl(q+U*.252,.216,.073,"f2db98")

# Collectors' loft, laundry, and game-room details. These furnishings keep
# the entry axes clear while catching the eye from the reverse approaches.
func backstage():
	level(0)
	# Laundromat vending recess with transparent drop slot, product spirals
	# and a warm light bleeding onto the tiles. The floor stays walkable.
	var q:=foot(-5.706,3.831)
	r.box(q+U*1.13,Vector3(.78,2.258,1.636),TEAL,true,0.,"steel")
	r.box(q+U*1.264-X*.405,Vector3(.043,1.692,1.372),"233442")
	for j in 4:
		r.box(q+Vector3(-.422,.574+.338*j,.136),Vector3(.1,.031,1.069),IVORY)
		for i in 5:
			var packet:=q+Vector3(-.456,.734+.338*j,-.284+.208*i)
			r.box(packet,Vector3(.105,.212,.169),PASTELS[(j*7+i)%6],false,0.,"fabric")
			r.box(packet-X*.061,Vector3(.024,.079,.143),IVORY)
			r.beam(packet+Vector3(-.087,-.086,.044),packet+Vector3(-.082,-.086,-.061),.036,BRASS)
	r.box(q+Vector3(-.43,.262,.11),Vector3(.133,.193,.901),"251d2a")
	r.box(q+Vector3(-.454,1.425,-.53),Vector3(.06,.281,.153),"9fffe8",false,0.,"warm")
	r.box(q+Vector3(-.484,2.003,.13),Vector3(.075,.064,1.023),"ffdc9f",false,0.,"warm")
	r.light(q+Vector3(-.972,1.83,.131),"94efe6",.821,2.993)
	r.prop("plant",foot(-9.871,4.319),0.,OAK)
	r.prop("table",foot(-7.627,2.758),0.,OAK,IVORY)
	for j in 4:r.prop("book",p(-8.013,.783+j*.051,2.752),j*.193,PASTELS[j])
	r.prop("mug",p(-7.014,.784,2.695),0.,TEAL)
	gallery.grove(p(-5.269,1.5,-1.571),-PI*.5,TEAL,BRASS,2)
	drapes(-6.382,4.761,TEAL)
	# Parcel scale, folded cardboard and safety tape.
	r.box(p(-1.398,.244,-4.59),Vector3(1.098,.451,.689),"637b78",true,0.,"steel")
	r.box(p(-1.398,.495,-4.59),Vector3(1.026,.069,.673),"aeb5ab",false,0.,"steel")
	for j in 4:r.box(p(-1.511,.563+.069*j,-4.541),Vector3(.734,.066,.481),"ac794b",false,.081*j,"oak")
	level(2)
	# Walnut concert guitar with a sound hole, bridge, strings and tuners.
	q=foot(3.889,3.506)
	var b:=Basis(U,-1.281)*Basis(Z,-.107)
	r.piece("s",q+b.y*.429,Vector3(.588,.632,.174),"a14e34",b,"oak")
	r.piece("s",q+b.y*.781,Vector3(.451,.464,.146),"b45b34",b,"oak")
	r.piece("b",q+b.y*1.364,Vector3(.098,1.139,.085),"573434",b,"oak")
	r.piece("b",q+b.y*1.936,Vector3(.151,.288,.085),"492e2c",b,"oak")
	r.beam(q+b.y*.626+b.z*.078,q+b.y*.626+b.z*.098,.207,BRASS)
	r.beam(q+b.y*.626+b.z*.098,q+b.y*.626+b.z*.116,.164,"261f29")
	r.piece("b",q+b.y*.349+b.z*.078,Vector3(.213,.054,.072),"3b2a2e",b,"oak")
	for j in 6:
		var off:=b.z*.115+b.x*(.014*j-.034)
		r.beam(q+off+b.y*.351,q+off+b.y*1.962,.004,IVORY)
		r.beam(q+b.y*(1.849+.038*j),q+b.y*(1.849+.038*j)+b.x*(.111 if j%2==0 else -.111),.043,BRASS)
	for i in 9:r.piece("b",q+b.y*(1.022+i*.081)+b.z*.062,Vector3(.103,.008,.018),BRASS,b,"plain")
	for d in [-1.,1.]:r.beam(q+b.y*.246,q+b.x*.339*d+b.z*.11+U*.036,.054,"312836")
	# Split the kitchenette into espresso station and breakfast counter.
	q=p(-.043,1.169,-4.498)
	r.box(q,Vector3(.629,.462,.483),"9b4137",false,0.,"steel")
	r.box(q+Vector3(0.,.096,.243),Vector3(.547,.156,.077),"2e333e")
	r.box(q+Vector3(0.,-.146,.254),Vector3(.51,.044,.151),BRASS)
	r.prop("mug",q+Vector3(.073,-.122,.29),.07,IVORY)
	for i in 4:
		r.beam(q+Vector3(.11*i-.177,.103,.276),q+Vector3(.11*i-.177,.103,.302),.054,IVORY)
	for i in 2:
		var y0:=1.681+.412*i
		r.box(p(4.241,y0,-2.844),Vector3(.35,.057,1.784),OAK,false,0.,"oak")
		for k in 6:
			q=p(4.16,y0+.038,-3.498+k*.252)
			r.cyl(q+U*.124,.166,.243,PASTELS[(i+k)%6])
			r.cyl(q+U*.231,.181,.044,IVORY)
	r.box(p(3.892,.051,-2.729),Vector3(1.221,.028,2.158),POMEGRANATE,false,0.,"rug")
	r.prop("plant",foot(3.336,-1.615),0.,TEAL)
	# Console and patch cables between the turntables.
	var mix:=p(-3.533,.847,-4.317)
	r.box(mix,Vector3(.166,.147,.463),"242630")
	for j in 5:
		for i in 2:r.cyl(mix+Vector3(-.041+i*.079,.082,-.159+.079*j),.045,.048,PASTELS[j])
	for j in 2:
		r.box(p(-3.934+j*.838,.826,-4.074),Vector3(.49,.029,.048),"f29148",false,0.,"warm")
	r.light(p(-3.391,1.094,-4.071),"9b75ff",.918,2.616)
	level(3)
	# A large board-game night in progress. Individual pieces, cards, dice.
	r.prop("table",foot(.558,2.387),0.,OAK,IVORY)
	q=p(.697,.797,2.401)
	r.box(q,Vector3(.721,.037,.721),IVORY)
	for j in 6:
		for k in 6:
			if (j+k)%2==1:
				r.box(q+Vector3(-.302+.12*j,.026,-.302+.12*k),Vector3(.119,.02,.119),TEAL)
	for coord in [[0,1],[2,1],[1,2],[4,3],[1,4],[2,5],[4,1],[3,4]]:
		var pos:=q+Vector3(-.302+.12*coord[0],.061,-.302+.12*coord[1])
		r.cyl(pos,.084,.039,POMEGRANATE if coord[1]<3 else "efc676")
	r.prop("mug",p(-.072,.783,2.409),-.519,IVORY)
	r.prop("book",p(1.268,.783,2.399),.113,TEAL)
	# Alcove cabinet underlit in turquoise and a steel tap.
	r.box(p(4.351,1.427,-2.511),Vector3(.07,.931,1.671),TEAL,false,0.,"tile")
	r.box(p(4.154,2.062,-2.512),Vector3(.43,.333,1.776),OAK,false,0.,"oak")
	r.box(p(4.066,1.879,-2.511),Vector3(.227,.064,1.573),"ffd391",false,0.,"warm")
	r.light(p(3.824,1.736,-2.438),"ffb876",1.071,2.393)
	for j in 5:
		q=p(1.404+j*.237,.947,-4.678)
		r.cyl(q+U*.153,.146,.307,["6e3b26","315f49","82502b","315f49","8c4821"][j])
		r.cyl(q+U*.139,.153,.103,IVORY)
		r.cyl(q+U*.357,.065,.109,BRASS)
	r.prop("chair",foot(-3.611,2.009),1.731,"9a724b",IVORY)
	r.prop("plant",foot(-4.394,1.267),0.,OAK)
	# Tall storage for film reels and a small projector over the sofa.
	q=p(-6.301,ceiling-.566,1.921)
	r.box(q,Vector3(.547,.231,.653),"2e2936",false,0.,"steel")
	r.box(q+U*.309,Vector3(.088,.572,.088),OAK)
	r.beam(q-X*.281,q-X*.327,.163,IVORY)
	r.light(p(-10.152,1.311,2.124),"6699ff",1.341,3.846)
	for i in 3:
		var at:=p(-5.347,1.337+.272*(i%2),1.892+.89*i)
		r.beam(at,at-X*.069,.654,"41545b")
		for j in 5:
			var hole:=at+Vector3(-.07,.204*sin(j*TAU/5.),.204*cos(j*TAU/5.))
			r.beam(hole,hole-X*.021,.112,BRASS)

# Storage cubbies below the west wall's gold records. Worn, assorted jackets
# file spine out, with a few of the favourites turned to face the bed.
func jackets():
	var q:=p(-10.731,.041,-.315)
	r.box(q+U*.369-X*.221,Vector3(.071,.736,2.685),"392336")
	for i in 3:
		r.box(q+U*(.032+i*.342),Vector3(.492,.061,2.682),OAK,false,0.,"oak")
	for i in 6:
		r.box(q+U*.375+Z*(-1.316+i*.526),Vector3(.483,.681,.041),OAK,false,0.,"oak")
	g._solid(q+U*.36,Vector3(.51,.721,2.662),false)
	r.contact(q-U*.041,.543,2.72,Basis.IDENTITY)
	for i in 10:
		var a:=q+U*(.202+.342*(i/5))+Z*(-1.041+.526*(i%5))
		if i in [1,4,5,7]:
			r.box(a+X*.249,Vector3(.038,.269,.258),PASTELS[i%5])
			r.beam(a+X*.271,a+X*.288,.212,"382140")
			r.beam(a+X*.288,a+X*.297,.081,BRASS)
			continue
		for k in 8:
			var angle:=maxf(0.,(k-4)*.079)
			var top:=a+X*(.061+.023*sin(4.1*k))+Z*(-.182+k*.043)
			r.piece("b",top,Vector3(.283,.271,.037),PASTELS[(i+k)%5],Basis(X,angle),"plain")
