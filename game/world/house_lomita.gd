extends "res://world/house_detail.gd"
## The house band rehearses here. Their only record went up in smoke.
const COAL:="302433"
const BRASS:="e6a259"
const ASH:="513239"
const BERRY:="a12336"

func build():
	ceiling_panel(-9,9,-6.22,2.81,"cb9680")
	ceiling_panel(.94,9,2.81,6.74,"725157")
	floor_panel(-9,0,-6.22,-1.55,"b47c58","tile")
	floor_panel(-9,0,-1.55,2.81,"935336")
	floor_panel(0,3.55,-6.22,-2.31,"8d796f","tile")
	floor_panel(3.55,9,-6.22,.26,"7b4532")
	floor_panel(0,3.55,-2.31,.26,"824b3a")
	floor_panel(0,.94,.26,2.81,"824b3a")
	floor_panel(.94,9,.26,6.74,"65545a","tile")
	face(2.81,-9,.94,[[-4.658,1.462,1.55,2.44],[-1.017,1.77,0.,2.59,"e8ddc5",false]])
	face(6.74,.94,9,[],false,"47303a")
	side(.94,2.81,6.56,-1.,[[4.39,1.48,1.1,2.6]],"633039")
	face(-6.22,-9,9,[[-5.89,2.01,1.22,2.63],[-1.46,1.82,0.,2.59,"903539"],[2.59,1.18,1.85,2.63],[7.32,1.62,1.08,2.69]],true,"bc775a")
	side(-9,-6.04,2.63,-1.,[[-3.8,1.64,1.25,2.62],[.02,1.79,1.15,2.66]])
	side(9,-6.04,6.56,1.,[[-2.4,1.75,1.1,2.68],[3.35,1.96,1.81,2.63]],"703144")
	divider(false,-1.55,-8.83,0,[[-3.53,1.96],[-1.32,1.99]],"873740")
	divider(true,0,-6.05,.26,[[-1.02,1.94]],"9d534a")
	divider(false,-2.31,0,3.55,[[1.67,1.82,"692e3b"]],"85404a")
	divider(true,3.55,-6.05,.26,[[-1.04,1.92,"592b34"]],"67303d")
	divider(false,.26,.94,8.82,[],"4d2433")
	divider(true,.94,.26,2.63,[[1.53,1.86,"621c31"]],"873740")
	_listening_room()
	_pantry()
	_night()
	_rehearsal()
	_blackened_range()
	_after_show()
	_odds()
	wall_light(Vector3(-.131,2.064,-4.912),-PI*.5,ASH)
	flier(Vector3(-.124,1.838,-3.918),-PI*.5,ASH,"OPEN  MIC","SATURDAY")
	_street_details()
	_patio()
	_listening_details()
	_walk()
	r.end()

func _candle(at:Vector3,size:float):
	r.cyl(at+Y*.018,.141,.043,BRASS)
	r.cyl(at+Y*size*.5,.085,size,"ffe1ae")
	r.beam(at+Y*size,at+Y*(size+.04),.015,COAL)
	r.ball(at+Y*(size+.063),Vector3(.057,.095,.058),"ff9a40")
	r.box(at+Y*(size+.06),Vector3(.033,.067,.036),"ffb346",false,0.,"warm")

func _listening_room():
	var hearth:=Vector3(-6.51,0.,-1.207)
	r.box(hearth+Y*.117+Z*.164,Vector3(2.48,.203,.84),"673b39",true,0.,"brick")
	r.box(hearth+Y*.671-Z*.097,Vector3(1.86,.91,.221),"211c24")
	for d in [-1.,1.]:
		r.box(hearth+X*d*.91+Y*.713,Vector3(.384,1.11,.65),"924c3f",true,0.,"brick")
		r.box(hearth+X*d*.91+Y*.38,Vector3(.473,.227,.729),"542e2c")
	r.box(hearth+Y*1.297,Vector3(2.41,.209,.756),ASH,true,0.,"oak")
	r.box(hearth+Y*1.207,Vector3(2.34,.031,.729),BRASS)
	for i in 5:
		var p:=hearth+Vector3((i-2)*.26,.315,.19)
		r.beam(p-Z*.12-X*.183,p+X*.195+Y*.211,.142,"2c1e21")
		r.box(p+Y*.063+Z*.066,Vector3(.167,.055,.059),"ff691c",false,.21*i,"warm")
		r.beam(p+Z*.205-Y*.11,p+Z*.228+Y*.242,.022,COAL)
	r.beam(hearth+Vector3(-.57,.475,.42),hearth+Vector3(.57,.475,.42),.034,COAL)
	r.light(hearth+Vector3(.12,.61,.531),"ff5313",2.45,3.32)
	for i in 3:
		for d in [-1.,1.]:_candle(hearth+Vector3(d*(.692+i*.152),1.402,.15-.1*(i%2)),.19+i*.102)
	# Plaque commemorating the record, ringed in gold and recolored like a red moon.
	var disk:=hearth+Vector3(0,2.194,-.194)
	r.box(disk-Z*.037,Vector3(1.364,1.518,.097),BRASS)
	r.box(disk+Z*.013,Vector3(1.284,1.45,.035),"341529")
	for i in 6:
		var p:=disk+Z*(.044+.017*i)+Y*.104
		r.beam(p,p+Z*.023,[1.076,1.018,.96,.865,.404,.078][i],["d76b34","c62d31","9f1a37","54152c","fa652c","31162c"][i])
	r.label(disk-Y*.552+Z*.04,"IN LOVING STEREO",.097,"f3cf94")
	r.prop("sofa",Vector3(-5.714,0,1.973),PI,"462532","dc833a")
	r.prop("lamp",Vector3(-7.383,0,1.98),0.,BRASS,"f69745")
	r.prop("plant",Vector3(-8.254,0,-.876),0.,ASH)
	rug(Vector3(-6.02,0,.567),4.32,1.831,"9b1530",BRASS)
	r.prop("shelf",Vector3(-3.246,0,2.348),PI,ASH,BRASS)
	r.prop("cabinet",Vector3(-8.446,0,1.724),PI*.5,ASH,BRASS)
	pendant(-4.6,.35,.448,COAL,"ffb558",1.63,6.)
	pendant(-1.21,-2.497,.239,BRASS,"ff8041",1.19,4.37)

func _pantry():
	r.prop("fridge",Vector3(-8.364,0,-5.55),0.,"544349",BRASS)
	r.prop("counter",Vector3(-7.125,0,-5.646),0.,ASH,"dec9ac")
	r.prop("sink",Vector3(-5.751,0,-5.646),0.,ASH,"e5c59f")
	r.prop("counter",Vector3(-4.382,0,-5.646),0.,ASH,"dec9ac")
	r.prop("cabinet",Vector3(-2.974,0,-5.65),0.,ASH,BRASS)
	r.prop("table",Vector3(-6.29,0,-3.1),0.,"764839","e6c096")
	r.prop("chair",Vector3(-7.743,0,-3.12),PI*.5,ASH,"873a35")
	r.prop("chair",Vector3(-5.19,0,-2.45),-PI*.79,ASH,"8d4540")
	# Another failed test batch. The recipe is tucked behind the refrigerator door.
	_last_slice(Vector3(-6.29,.788,-3.101))
	r.box(Vector3(-8.18,1.449,-5.15),Vector3(.473,.407,.009),"eedbb2")
	r.label(Vector3(-8.18,1.457,-5.137),"350°\nNOT 666°",.075,"a2212e")


func _night():
	shower(1.021,-5.419,"4b2c3e","c65039")
	r.prop("toilet",Vector3(2.756,0,-5.525),0.,"ffead2",BRASS)
	r.prop("sink",Vector3(2.927,0,-3.348),-PI*.5,ASH,"e5c59f")
	pendant(1.592,-3.732,.216,BRASS,"fed09c")
	quilts(Vector3(5.336,0,-4.797),0.,"4b3456","851737",2,.32)
	r.prop("shelf",Vector3(8.373,0,-5.236),-PI*.5,COAL,BRASS)
	r.prop("lamp",Vector3(4.07,0,-5.28),0.,BRASS,"ef783a")
	rug(Vector3(6.126,0,-2.47),4.17,1.844,"693247","eb9946")
	r.prop("desk",Vector3(7.647,0,-.396),PI,ASH,BRASS)
	r.prop("chair",Vector3(7.246,0,-1.24),-.411,COAL,BERRY)
	awning(7.26,-5.72,1.61,2.871,"782137")
	r.prop("book",Vector3(8.068,.795,-.478),.19,"e49c49","85313a")
	print_frame(Vector3(5.268,2.054,-5.939),0.,"night",1.697,1.123,COAL)
	pendant(6.605,-2.679,.399,"351626","ff8758",1.57)
	_candle(Vector3(7.035,.788,-.472),.33)
	r.light(Vector3(7.17,1.282,-.662),"ff7f28",1.33,2.61)

func _rehearsal():
	# Insulated garage door scrolls overhead on the two steel tracks.
	r.box(Vector3(5,.031+1.245,6.522),Vector3(5.658,2.49,.09),"96776c",false,0.,"steel")
	for i in 5:r.box(Vector3(5,.452+i*.489,6.465),Vector3(5.74,.046,.045),COAL)
	for d in [-1.,1.]:
		r.box(Vector3(5+2.864*d,1.39,6.469),Vector3(.094,2.734,.136),COAL)
		r.box(Vector3(5+2.864*d,2.73,3.71),Vector3(.095,.078,5.476),COAL)
		for z in [1.05,5.976]:r.beam(Vector3(5+2.864*d,2.725,z),Vector3(5+2.864*d,ceiling,z),.033,COAL)
	for i in 14:
		r.box(Vector3(4.845+i*.268,1.706,.404),Vector3(.215,2.446,.157),"391c2b" if i%2 else "692c38",false,0.,"fabric")
	for i in 2:
		var p:=Vector3(4.25+i*4.038,0.,.871)
		r.box(p+Y*.715,Vector3(1.017,1.43,.743),COAL,true)
		for j in 2:
			var a:=p+Vector3(0,.39+j*.651,.396)
			r.beam(a,a+Z*.044,.58,"815253")
			r.beam(a+Z*.011,a+Z*.066,.499,"281722")
			r.beam(a+Z*.069,a+Z*.134,.222,"c57e46")
	var stage:=Vector3(6.248,0,1.907)
	rug(stage,3.02,2.67,"7b112b","e5803e")
	r.box(stage+Y*.402,Vector3(2.208,.751,.565),COAL,true,0.,"fabric")
	var kick:=stage+Y*.548+Z*.239
	r.beam(kick-Z*.27,kick+Z*.424,.97,BERRY)
	r.beam(kick+Z*.415,kick+Z*.47,.964,BRASS)
	r.beam(kick+Z*.466,kick+Z*.478,.909,"211625")
	r.label(kick+Z*.488,"LAST\nSLICE",.195,"f2945d")
	for d in [-1.,1.]:
		var snare=stage+X*d*.612+Y*.978
		r.cyl(snare,.613,.405,BERRY)
		for i in [-1.,1.]:r.cyl(snare+Y*i*.201,.65,.046,"d5bd97")
		var cymbal=stage+X*d*1.163+Z*.25
		r.beam(cymbal,cymbal+Y*1.632,.033,"c6bcaa")
		r.cyl(cymbal+Y*1.522,.653,.031,BRASS)
		r.cyl(cymbal+Y*1.545,.146,.051,BRASS)
		for i in 3:r.beam(cymbal+Y*.293,cymbal+Vector3(.27*cos(i*2.095),.065,.27*sin(i*2.095)),.032,COAL)
	r.box(Vector3(6.209,2.117,.529),Vector3(2.844,.631,.035),COAL)
	r.label(Vector3(6.209,2.119,.568),"HELL  HOUSE",.318,"ff734d")
	r.prop("sofa",Vector3(4.843,0,5.819),PI,"432534","d65334")
	r.prop("shelf",Vector3(1.383,0,5.799),PI*.5,ASH,"d56543")
	pendant(3.245,3.086,.241,BRASS,"ffba71",1.42)
	r.box(Vector3(6.302,2.836,.553),Vector3(3.3,.071,.073),"fe4633",false,0.,"warm")
	r.light(Vector3(6.,2.569,1.76),"ff3623",2.02,4.)

func _walk():
	r.room("record",Vector3(-5.778,0.,.441),Vector3(-7.868,.876,1.211))
	r.room("strings",Vector3(5.379,0.,-1.737),Vector3(4.983,1.641,.066))
	r.room("porch",Vector3(-1.46,0.,-7.339),Vector3(-5.337,1.321,-7.151))
	r.room("hearth",Vector3(-3.058,0,.441),Vector3(-6.6,1.411,-.713))
	r.room("kitchen",Vector3(-3.53,0,-2.491),Vector3(-6.7,1.082,-4.361))
	r.room("pie",Vector3(-4.949,0,-4.047),Vector3(-6.391,.991,-3.074))
	r.room("menu",Vector3(-4.383,0,-3.899),Vector3(-6.447,1.534,-1.703))
	r.room("bath",Vector3(1.72,0,-3.194),Vector3(1.735,1.537,-5.137))
	r.room("bedroom",Vector3(4.541,0,-1.051),Vector3(6.258,1.237,-4.151))
	r.room("vanity",Vector3(1.011,0,-4.102),Vector3(3.281,1.383,-3.397))
	r.room("tickets",Vector3(4.541,0,-2.415),Vector3(3.719,1.661,-3.967))
	r.room("rehearsal",Vector3(2.906,0,4.957),Vector3(6.237,1.32,1.491))
	r.route([Vector3(-1.017,0,6.719),Vector3(-1.017,0,1.532),Vector3(2.913,0,1.532),Vector3(2.913,0,4.947),Vector3(2.913,0,1.532),Vector3(-1.261,0,1.532),Vector3(-1.261,0,-1.051),Vector3(4.541,0,-1.051),Vector3(4.541,0,-2.883),Vector3(5.379,0.,-1.737),Vector3(4.541,0,-1.051),Vector3(1.673,0,-1.051),Vector3(1.673,0,-3.9),Vector3(1.011,0,-4.102),Vector3(1.673,0,-3.9),Vector3(1.673,0,-1.051),Vector3(-1.261,0,-1.051),Vector3(-1.261,0,.441),Vector3(-5.857,0,.441),Vector3(-3.53,0,.441),Vector3(-3.53,0,-3.6),Vector3(-4.383,0,-3.899),Vector3(-4.949,0,-4.047),Vector3(-4.383,0,-3.899),Vector3(-1.46,0,-3.6),Vector3(-1.46,0,-8.562)])

func _blackened_range():
	var p:=Vector3(-4.382,0.,-5.646)
	range_top(p,BRASS)
	splash(Vector3(-4.062,1.247,-5.984),1.548,"94524b","632d36")
	plates(Vector3(-7.273,.95,-5.691),5,"803333")
	outlet(Vector3(-7.418,1.331,-6.005))
	r.prop("mug",Vector3(-6.91,.957,-5.529),.71,BERRY)
	r.prop("mug",Vector3(-6.521,.957,-5.74),-.38,"c27942")
	# Plume of grease behind the pan and over the extractor.
	for i in 16:
		var size:=.025+.008*(i%7)
		var start:=Vector3(-4.372+sin(3.61*i)*.288,1.512+.039*i,-5.961)
		r.beam(start,start+Z*.018,size,["67342c","783327","984c33"][i%3])
	var pan:=p+Vector3(.197,1.07,.131)
	r.cyl(pan,.396,.09,COAL)
	r.cyl(pan+Y*.059,.317,.018,"a04725")
	r.beam(pan+X*.124,pan+Vector3(.44,.024,-.055),.059,COAL)
	for i in 6:
		r.ball(pan+Vector3(.095*cos(1.56*i),.078,.103*sin(2.172*i)),Vector3(.058,.057,.053),"3d2322")
	# One tarnished skillet hung over a charred menu board.
	var board:=Vector3(-6.071,1.861,-1.692)
	r.box(board,Vector3(2.062,1.322,.083),ASH)
	r.box(board-Z*.049,Vector3(1.944,1.207,.028),COAL)
	r.label(board+Vector3(0.,.31,-.081),"TODAY’S  SPECIAL",.175,"f3986a",PI)
	r.label(board+Vector3(0.,-.064,-.081),"BLACK CHERRY PIE",.134,"ffe099",PI)
	r.label(board+Vector3(0.,-.362,-.081),"..again",.123,"e7b19a",PI)
	var skillet:=Vector3(-7.627,2.01,-1.719)
	r.beam(skillet+Y*.256,skillet-Y*.074,.063,BRASS)
	r.beam(skillet-Y*.27,skillet-Y*.27-Z*.086,.472,"1e1720")
	r.beam(skillet-Y*.27-Z*.083,skillet-Y*.27-Z*.111,.392,"452931")
	for i in 7:
		r.ball(Vector3(-6.876+.199*i,.805,-2.78-.051*sin(3.6*i)),Vector3(.043,.022,.041),ASH)
	var dates:=Vector3(-8.228,1.082,-5.121)
	album_photo(dates,0.,.163,"ce6f4a","542d3a")

func _handbill(p:Vector3,yaw:float,name:String,day:String,tint:String):
	var b:=Basis(Y,yaw)
	r.box(p,Vector3(.829,1.139,.021),"381928",false,yaw)
	r.box(p+b.z*.014,Vector3(.768,1.063,.013),tint,false,yaw)
	r.label(p+b.y*.376+b.z*.032,name,.123,"fee6ad",yaw)
	r.label(p-b.y*.399+b.z*.039,day,.12,"ffcd93",yaw)
	for i in 4:
		var a:=p+b.z*(.031+.013*i)
		r.beam(a,a+b.z*.021,[.517,.45,.267,.069][i],[COAL,ASH,"ffaa43",BERRY][i])
	for d in [-1.,1.]:
		r.piece("b",p+b*Vector3(.329*d,.539,.034),Vector3(.211,.076,.013),"b39265",b*Basis(Z,.371*d),"plain")

func _after_show():
	garage_opener(5.033,6.467,2.884,COAL)
	# Amp, radio head and a spare lead with two turns left on the floor.
	var amp:=Vector3(8.323,0.,3.597)
	r.box(amp+Y*.521,Vector3(.692,1.032,1.194),COAL,true,0.,"steel")
	r.box(amp-X*.349+Y*.444,Vector3(.044,.681,1.046),ASH,false,0.,"fabric")
	r.box(amp-X*.353+Y*.882,Vector3(.043,.145,1.069),BRASS)
	for i in 7:
		var knob:=amp+Vector3(-.376,.881,(i-3)*.129)
		r.beam(knob,knob-X*.039,.063,COAL)
	r.label(amp-X*.388+Y*.579,"DOOM",.155,"fdc27a",-PI*.5)
	for d in [-1.,1.]:
		r.beam(amp+Vector3(-.073,.039,.492*d),amp+Vector3(-.073,1.05,.492*d),.04,BRASS)
	cord(Vector3(7.155,.058,3.676),.224,"271d24")
	r.beam(Vector3(7.379,.057,3.676),Vector3(7.784,.073,3.348),.025,COAL)
	r.beam(Vector3(7.784,.073,3.348),Vector3(7.946,.852,3.216),.025,COAL)
	for i in 3:
		var note:=Vector3(4.387+.297*i,.104,2.152+.103*i)
		paper(note,.176*i,"764034")
	_handbill(Vector3(2.894,1.829,.391),0.,"LAST SLICE","SAT 09",BERRY)
	_handbill(Vector3(8.776,1.766,5.891),-PI*.5,"PIT STOP","FRI 13","9c4722")
	_handbill(Vector3(8.776,1.831,4.886),-PI*.5,"ALL AGES","THU 06","875434")
	r.prop("mug",Vector3(8.113,1.058,3.253),.721,BERRY)
	# A mic and stand aimed at the stool, off the player's cross-room line.
	var mic:=Vector3(5.188,.071,3.018)
	r.cyl(mic,.352,.041,COAL)
	r.beam(mic,mic+Y*1.423,.038,COAL)
	r.beam(mic+Y*1.423-X*.226,mic+Y*1.653+X*.437,.032,COAL)
	r.beam(mic+Y*1.652+X*.358,mic+Y*1.731+X*.58,.069,"462c3c")
	r.ball(mic+Y*1.731+X*.58,Vector3.ONE*.106,"b9afa9")
	r.beam(mic+Y*.024,Vector3(4.518,.084,2.737),.024,COAL)
	r.beam(Vector3(4.518,.084,2.737),Vector3(4.029,.101,1.21),.024,COAL)

func _odds():
	bath_shelf(Vector3(2.724,1.359,-5.877),0.,ASH,"ba4935")
	towel(Vector3(.255,1.936,-3.63),PI*.5,"731c3d")
	vanity(Vector3(2.927,0,-3.348),-PI*.5,ASH,"da8346",BRASS)
	rug(Vector3(1.359,0,-3.881),1.361,1.631,"762536",BRASS)
	var sink_cab:=Vector3(3.392,1.674,-3.348)
	r.box(sink_cab,Vector3(.174,.963,.968),ASH,false,0.,"oak")
	# The bedside set list, and the one gig whose date is circled.
	_handbill(Vector3(3.684,1.677,-3.088),PI*.5,"UNDER","SAT 13",BERRY)
	_handbill(Vector3(3.684,1.871,-4.11),PI*.5,"THE HILL","SAT 13","764337")
	paper(Vector3(7.482,.798,-.324),PI-.141,"804434")
	outlet(Vector3(8.767,.396,-3.744),-PI*.5)
	cord(Vector3(8.271,.066,-3.891),.164,"403343")
	var pad:=Vector3(7.35,1.718,.127)
	r.box(pad,Vector3(2.341,1.316,.058),"2d1b29")
	r.box(pad-Z*.04,Vector3(2.244,1.232,.048),"84503c")
	for i in 4:
		album_photo(pad+Vector3((i-1.311)*.459,.256+.071*sin(i*2.2),-.078),PI,.152*cos(i*2.25),"ffba49",BERRY)
	r.label(pad-Vector3(.0,.304,.085),"REHEARSAL    /    6 PM",.163,"ffdd94",PI)
	# Front entry gets a coat rack and three keys. Keep the passage free.
	hall_mat(Vector3(-1.17,0.,2.099),BERRY)
	hall_mat(Vector3(-1.5,0.,-5.5),ASH)
	_handbill(Vector3(.437,1.697,-2.184),0.,"SOLD OUT","ONE NIGHT","a8502b")
	r.box(Vector3(-2.391,1.668,2.579),Vector3(.842,.204,.062),ASH)
	for i in 3:
		var hook:=Vector3(-2.675+i*.264,1.669,2.544)
		r.beam(hook,hook-Z*.121,.037,BRASS)
		r.beam(hook-Z*.111,hook-Z*.111-Y*.165,.025,BRASS)
		r.box(hook-Z*.111-Y*.171,Vector3(.077,.037,.027),BRASS)

func _guitar(at:Vector3,angle:float,roll:float,stain:String,inlay:String):
	# A hand-drawn double cutaway, 24.75 inch scale and a hanging yoke.
	# Rear hook stays on the wall while the body tilts loosely from it.
	carve("lomita_body",PackedVector2Array([
		Vector2(-.06,-.266),Vector2(-.126,-.237),Vector2(-.174,-.188),
		Vector2(-.189,-.13),Vector2(-.179,-.064),Vector2(-.139,.013),
		Vector2(-.137,.076),Vector2(-.157,.124),Vector2(-.151,.197),
		Vector2(-.117,.249),Vector2(-.089,.262),Vector2(-.078,.247),
		Vector2(-.096,.199),Vector2(-.079,.163),Vector2(-.041,.151),
		Vector2(.034,.145),Vector2(.079,.114),Vector2(.109,.131),
		Vector2(.123,.175),Vector2(.144,.169),Vector2(.15,.121),
		Vector2(.128,.056),Vector2(.121,.009),Vector2(.159,-.053),
		Vector2(.18,-.126),Vector2(.165,-.184),Vector2(.126,-.232),
		Vector2(.051,-.261),Vector2(-.021,-.27)]),.067)
	var b:=Basis(Y,angle)*Basis(Z,roll)
	r.piece("lomita_body",at,Vector3.ONE,stain,b,"plain")
	r.piece("lomita_body",at+b.z*.069,Vector3(.682,.813,.092),inlay,b,"plain")
	r.piece("b",at+b*Vector3(0.,.408,.055),Vector3(.063,.708,.044),"382331",b,"oak")
	r.piece("b",at+b*Vector3(.013,.826,.061),Vector3(.081,.191,.043),stain,b*Basis(Z,-.137),"oak")
	for j in 16:
		var fret:=.732-.733*(1.-pow(2.,-j/12.))
		r.piece("b",at+b*Vector3(0.,fret,.079),Vector3(.059,.006,.003),"decba5",b,"steel")
	for j in 3:
		r.piece("b",at+b*Vector3(0.,j*.067-.076,.082),Vector3(.091,.036,.017),COAL,b,"steel")
	for j in 4:
		var wire:=at+b*Vector3((j-1.5)*.013,0.,.095)
		r.beam(wire-b.y*.132,wire+b.y*.866,.003,"d2bf98")
	r.piece("b",at+b*Vector3(.0,-.134,.096),Vector3(.107,.023,.021),BRASS,b,"steel")
	for d in [-1.,1.]:
		for j in 3:
			var key:=at+b*Vector3(.013+.01*j+.044*d,.778+.047*j,.065)
			r.beam(key,key+b.x*.024*d,.021,BRASS)
		var peg:Vector3=at+b*Vector3(.046*d,.703,.074)
		r.beam(peg,peg-b.z*.166,.027,COAL)
	r.piece("b",at+b*Vector3(.0,.709,-.08),Vector3(.187,.127,.091),ASH,b,"oak")
	for j in 2:
		var knob:=at+b*Vector3(.089+j*.031,-.109+j*.049,.077)
		r.beam(knob,knob+b.z*.025,.032,BRASS)

func _listening_details():
	# Tongue-and-groove dado wraps the listeners' corner.
	panels(Vector3(-5.47,0.,2.585),PI,6.64,1.027,12,"722f38",ASH)
	panels(Vector3(-8.767,0.,.514),PI*.5,4.026,.925,8,"6d3633",ASH)
	curtain_rod(Vector3(-8.633,2.796,.021),PI*.5,1.826,2.346,"6a182d",BRASS)
	_guitar(Vector3(-6.741,1.456,2.482),PI,.081,"d06328","f8d49e")
	# Embers under split logs. The polished face reflects a few hot points.
	var base:=Vector3(-6.501,.251,-.988)
	r.box(base+Y*.026,Vector3(1.336,.057,.458),"322431",false,0.,"stone")
	for i in 16:
		var p:=base+Vector3(.541*sin(i*2.366),.085+.024*sin(1.471*i),.15*cos(1.933*i))
		r.piece("s",p,Vector3(.112,.039,.1),["f56c23","b13016","ff8a22"][i%3],Basis.IDENTITY,"warm")
	for i in 18:
		var p:=base+Vector3(.541*cos(i*2.419),.651+.221*sin(i*.87),-.391)
		r.ball(p,Vector3(.223,.242,.038),"2c1d22")
	# Small cast and brass details break up the large planar mantel wall.
	for d in [-1.,1.]:
		for j in 3:
			var pipe:=Vector3(-6.518+d*(1.188+j*.058),.201,-1.222)
			r.cyl(pipe+Y*.452,.039,.904,BRASS if j==1 else ASH)
			r.cyl(pipe+Y*.925,.081,.083,BRASS)
		var ring:=Vector3(-6.51+d*1.024,2.162,-1.35)
		r.box(ring,Vector3(.112,.745,.065),ASH,false,0.,"oak")
		r.ball(ring-Z*.056+Y*.373,Vector3(.073,.122,.081),BRASS)
	# A battered portable turntable on claw feet. The player can look
	# down onto the cartridge and the last record still on its spindle.
	var player:=Vector3(-7.79,.622,1.16)
	r.box(player-Y*.064,Vector3(.945,.115,.639),ASH,true,0.,"oak")
	for d in [-1.,1.]:
		for s in [-1.,1.]:
			var foot:=player+Vector3(.367*d,-.573,.245*s)
			r.beam(foot,foot+Y*.488,.052,ASH)
			r.cyl(foot+Y*.028,.081,.072,BRASS)
	r.box(player+Y*.076,Vector3(.836,.163,.546),BERRY,false,0.,"fabric")
	r.piece("b",player+Vector3(.0,.374,.263),Vector3(.822,.477,.044),ASH,Basis(X,.136),"oak")
	r.piece("b",player+Vector3(.0,.371,.234),Vector3(.75,.406,.021),"914333",Basis(X,.136),"fabric")
	var top:=player+Vector3(.042,.163,-.017)
	r.cyl(top,.443,.021,"1c1722")
	r.cyl(top+Y*.013,.162,.018,"e87529")
	r.cyl(top+Y*.036,.017,.049,BRASS)
	r.cyl(top-X*.357+Y*.026+Z*.171,.061,.087,BRASS)
	r.beam(top+Vector3(-.357,.071,.171),top+Vector3(-.174,.058,-.067),.018,BRASS)
	r.box(top+Vector3(-.174,.043,-.067),Vector3(.041,.034,.049),ASH)
	# The guitarists share a case. Metal corner protectors, latches, handles.
	var flight:=Vector3(1.696,.396,3.83)
	r.box(flight,Vector3(.743,.691,1.483),COAL,true,0.,"fabric")
	for d in [-1.,1.]:
		r.box(flight+Y*.331*d,Vector3(.781,.067,1.492),"a57964",false,0.,"steel")
		r.box(flight+Vector3(.37,.0,.688*d),Vector3(.061,.733,.083),"a57964",false,0.,"steel")
		r.box(flight+Vector3(.39,.201,.449*d),Vector3(.042,.163,.107),BRASS)
	r.box(flight+Y*.151,Vector3(.764,.023,1.493),"a57964")
	r.box(flight+X*.406-Y*.017,Vector3(.078,.049,.369),ASH)
	_guitar(Vector3(4.574,1.349,.116),PI,-.102,"d0422e","eab571")
	_guitar(Vector3(5.406,1.367,.118),PI,.091,"332733","f5d6aa")
	r.prop("mug",Vector3(1.696,.759,3.517),.966,ASH)
	paper(Vector3(1.636,.753,4.161),.356,ASH)

func _patio():
	# The concrete pad, low projecting shade and yard follow the Lomita
	# reference. Leave the path from kitchen to lawn entirely unobstructed.
	var at:=Vector3(-5.246,.0,-7.242)
	c._round_solid(at+Y*.447,1.115,.771)
	r.cyl(at+Y*.131,.572,.121,COAL)
	r.cyl(at+Y*.454,.092,.699,COAL)
	r.cyl(at+Y*.835,1.136,.097,ASH)
	r.cyl(at+Y*.89,1.062,.032,"c07b4c")
	for d in [-1.,1.]:
		var seat:Vector3=at+X*1.179*d
		r.prop("chair",seat,-PI*.5*d,ASH,"cc643a")
		c._footprint(seat+Y*.512,Vector3(.761,1.02,.732))
		r.prop("mug",at+Y*.91+X*d*.338,PI*d*.5,BERRY if d>0 else COAL)
		for i in 4:
			var p:Vector3=Vector3(-4.915+(1.883+i*.32)*d,2.716,-7.163)
			r.box(p,Vector3(.067,.073,1.931),"c2a58c",false,0.,"wood")
	_candle(at+Y*.914,.196)
	paper(at+Y*.909+Z*.304,.361,ASH)
	var edge:=Vector3(-7.715,2.677,-8.119)
	run_lights(edge,Vector3(-3.817,2.661,-8.106),.237,11,["ffa64b","ed5734","ffd690"])
	run_lights(Vector3(-3.817,2.661,-8.106),Vector3(-.216,2.686,-8.072),.119,10,["ff9c42","ffd897"])
	r.light(Vector3(-5.262,2.287,-7.661),"ff9f49",1.294,3.927)
	# Distinctive raised planters on the opposite side of the back lawn.
	for q in [[-7.201,-7.621,.976],[-3.032,-6.862,.758],[.461,-6.834,1.142]]:
		var base:=Vector3(q[0],.041,q[1])
		garden_tub(base,q[2],"85402d","375938","da4635")
		c._round_solid(base+Y*.296*q[2],.714*q[2],.641*q[2])
	r.box(Vector3(-3.91,2.616,-8.064),Vector3(7.691,.146,.098),"f1d4b0",false,0.,"wood")

func _street_details():
	# Small stepped plinth, rain chain, meter and vents seen on the stucco wall.
	stucco_skirt(Vector3(-5.48,0.,2.812),7.04,0.,"b56d68","dea595")
	stucco_skirt(Vector3(1.52,0.,6.744),1.109,0.,"b56d68","eeb199")
	stucco_skirt(Vector3(8.437,0.,6.744),1.126,0.,"b56d68","eeb199")
	stucco_skirt(Vector3(9.006,0.,.224),12.916,PI*.5,"ba7a6f","dda08d")
	stucco_skirt(Vector3(-9.006,0.,-1.706),8.976,-PI*.5,"ba7a6f","dda08d")
	stucco_skirt(Vector3(4.133,0.,-6.222),9.731,PI,"ba7a6f","dda08d")
	eaves(Vector3(-9.329,3.307,3.229),Vector3(-2.577,3.307,3.229),"ffeccc")
	eaves(Vector3(-9.298,3.335,-6.643),Vector3(9.37,3.335,-6.643),"ffeccc")
	downpipe(Vector3(-8.691,.0,2.909),0.,3.312,"e9cfbc",.302)
	downpipe(Vector3(8.687,.0,-6.318),PI,3.328,"f4ddc0",.311)
	vent(Vector3(-6.012,.221,2.869),0.,"875454",.653)
	vent(Vector3(8.474,.195,6.798),0.,"93575a")
	vent(Vector3(9.039,.215,-3.576),PI*.5,"8d574f")
	var point:=Vector3(-3.982,.736,2.901)
	r.box(point,Vector3(.317,.376,.126),"a69c91",false,0.,"steel")
	r.beam(point+Z*.071,point+Z*.144,.222,"6c7276")
	r.beam(point+Z*.144,point+Z*.153,.173,"e6d9c5")
	r.beam(point+Z*.156,point+Z*.161+Vector3(.041,.049,.0),.014,"4b3e44")
	for d in [-1.,1.]:
		r.beam(point+X*.089*d,point+X*.089*d-Y*.566,.037,"7b7471")
		r.cyl(point+X*.089*d-Y*.504,.059,.086,"b28c62")
	var mat:=Vector3(-1.092,.114,3.629)
	r.box(mat,Vector3(1.293,.028,.722),ASH,false,0.,"fabric")
	for i in 13:r.box(mat+Y*.019+X*(i-6)*.089,Vector3(.043,.019,.571),"a86537")
	var red:=Vector3(-3.039,.063,3.548)
	garden_tub(red,.91,"794335","345838","eee7b4")
	c._round_solid(red+Y*.311,.692,.598)
	# Roof over the garage steps up by 6 cm from the lounge section.
	c._box(Vector3(4.978,3.316,6.692),Vector3(8.109,.135,.215),"f5dcc7")

func _last_slice(p:Vector3):
	# The band has just left for rehearsal. One cherry slice remains on
	# its plate and one chair is pushed away from the scorched lattice.
	var cream:="ffe8bb"
	var red:="af1d32"
	var steel:="c4aa8b"
	r.box(p,Vector3(.832,.012,.878),BERRY,false,0.,"fabric")
	for d in [-1.,1.]:
		r.box(p+Vector3(.0,-.122,.444*d),Vector3(.831,.248,.013),BERRY,false,0.,"fabric")
		for side in [-1.,1.]:
			var x:float=d*.349+side*.025
			r.box(p+X*x+Y*.008,Vector3(.022,.008,.885),BRASS,false,0.,"fabric")
			for edge in [-1.,1.]:
				r.box(p+Vector3(x,-.122,.452*edge),Vector3(.022,.245,.007),BRASS)
	lathe("pie_dish",[[.0,.0],[.149,.0],[.198,.025],[.202,.034],[.183,.033],[.148,.019],[0.,.019]],20)
	r.piece("pie_dish",p+Y*.016,Vector3(1.395,1.376,1.395),COAL,Basis.IDENTITY,"steel")
	for i in range(3,20):
		var turn:=Basis(Y,(i+.5)*TAU/20.)
		var base:=p+turn.z*.135
		r.piece("b",base+Y*.093,Vector3(.068,.089,.208),red,turn,"plain")
		r.ball(base+turn.z*.082+Y*.135,Vector3(.086,.073,.086),"a65f2f")
		r.piece("s",base+Y*.136,Vector3(.079,.034,.212),"741e2c",turn,"plain")
	for j in 5:
		var x:float=(j-2)*.076
		var limit:=sqrt(.0516-x*x)
		var front:=limit if x<0 else minf(limit,x*.729)
		var left:=limit if x<0. else minf(limit,x*1.371)
		r.box(p+Vector3(x,.154,(front-limit)*.5),Vector3(.039,.022,front+limit),"cc813a")
		r.box(p+Vector3((left-limit)*.5,.162,x),Vector3(left+limit,.023,.041),"8d442a")
	for d in [-1.,1.]:
		var foot:Vector3=p+Vector3(.628*d,0.,.059*d)
		r.piece("pie_dish",foot,Vector3.ONE,cream,Basis.IDENTITY,"plain")
		var fork:Vector3=foot+Z*.244*d
		r.beam(fork-X*.122*d,fork+X*.067*d,.022,steel)
		for j in 3:
			var q:Vector3=fork+X*.047*d+Z*(j-1)*.013
			r.beam(q,q+X*.064*d,.007,steel)
		for i in 6:
			r.ball(foot+Vector3(.047*cos(2.28*i),.027,.099*sin(1.84*i)),Vector3(.028,.014,.039),"8c2b26")
		var jar:Vector3=p+Vector3(.542*d,.0,-.271)
		r.prop("mug",jar,.59*d,BERRY)
		r.cyl(jar+Y*.151,.095,.013,"492535")
		for i in 3:
			var at:Vector3=p+Vector3(.784*d,.009,-.287)
			r.box(at+Y*.011*i,Vector3(.146,.013,.212),cream,false,d*.211*i,"fabric")
	for i in 3:
		var slice:=p+Vector3(.607,.064+.003*i,.032*i)
		r.box(slice+X*.041*i,Vector3(.183-.066*i,.076,.047),red)
		r.box(slice+X*.041*i+Y*.042,Vector3(.19-.066*i,.016,.052),"cd6f2c")
	r.cyl(p+Vector3(.604,.124,.038),.064,.059,cream)
	r.ball(p+Vector3(.602,.166,.041),Vector3.ONE*.048,red)
	_candle(p+Vector3(-.284,.013,-.268),.354)
	r.light(p+Vector3(-.284,.456,-.268),"ffac45",1.624,1.932)
	var lamp:=Vector3(-6.292,ceiling-.773,-3.101)
	lathe("spun_brass",[[.366,.0],[.392,.0],[.39,.035],[.316,.069],[.289,.125],[.258,.224],[.173,.301],[.094,.323],[.082,.43],[.0,.431]],20)
	r.piece("spun_brass",lamp,Vector3.ONE,"9c552c",Basis.IDENTITY,"steel")
	r.cyl(lamp+Y*.014,.721,.025,BRASS)
	r.cyl(lamp+Y*.315,.276,.043,BRASS)
	r.cyl(lamp+Y*.744,.216,.066,ASH)
	r.beam(lamp+Y*.396,lamp+Y*.776,.034,COAL)
	r.piece("s",lamp,Vector3(.252,.23,.25),"ffec9f",Basis.IDENTITY,"warm")
	r.light(lamp-Y*.138,"ffbf7d",1.72,4.855)
	panels(Vector3(-8.783,.021,-3.801),PI*.5,4.155,.941,7,ASH,"814136")
	var rail:=Vector3(-8.698,2.236,-2.263)
	r.box(rail,Vector3(.21,.078,1.014),ASH,false,0.,"oak")
	for j in 3:
		var hook:=rail+Z*(j-1)*.283+X*.059
		r.beam(hook,hook-Y*.193,.036,BRASS)
		r.beam(hook-Y*.159,hook-Y*.303,.067,"995423")
		r.beam(hook-Y*.292,hook-Y*.57,.035,steel)
		r.piece("s",hook-Y*.621,Vector3(.034,.204,.143),"bf9763" if j==1 else steel,Basis(X,.124*j),"steel")
