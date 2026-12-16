extends "res://world/house_detail.gd"
## A home run preserving business shares space with a disused model railway.
const OAK:="a36a35"
const GREEN:="467055"
const MILK:="ffe6bb"

func build():
	ceiling_panel(4.58,10.74,-13.41,-7.35,"c6956b")
	floor_panel(4.58,10.74,-13.41,-7.35,"937e6b","tile")
	face(-7.35,4.58,10.74)
	face(-13.41,4.58,10.74,[[7.62,2.499,1.424,2.53]],true)
	side(10.74,-13.23,-7.53,1.,[[-10.191,1.758,0.,2.488,GREEN,false]])
	side(4.58,-13.23,-7.53,-1.,[[-11.104,1.682,1.217,2.501]])
	var panel:=Vector3(7.681,1.214,-7.556)
	r.box(panel,Vector3(5.042,2.412,.049),"90786b",false,0.,"steel")
	for i in 5:r.box(panel+Y*(i-2)*.474-Z*.045,Vector3(5.139,.053,.072),"56484a")
	for d in [-1.,1.]:
		r.box(panel+X*d*2.539,Vector3(.073,2.544,.115),trim)
		r.box(panel+Vector3(d*2.539,1.422,-1.843),Vector3(.091,.089,3.78),trim)
	r.prop("shelf",Vector3(5.096,0,-8.476),PI*.5,trim,MILK)
	r.prop("cabinet",Vector3(9.732,0,-12.815),0.,GREEN,MILK)
	r.prop("table",Vector3(7.416,0,-12.572),0.,OAK,MILK)
	r.prop("chair",Vector3(6.095,0,-11.81),2.05,GREEN,MILK)
	# Half laid tracks for a toy tram. An overturned freight wagon spills oranges.
	var p:=Vector3(7.415,.815,-12.563)
	r.box(p,Vector3(1.721,.036,.717),"8d994e")
	for i in 14:r.box(p+X*(i-6.5)*.119+Y*.034,Vector3(.052,.025,.265),trim)
	for d in [-1.,1.]:r.box(p+Y*.057+Z*d*.084,Vector3(1.682,.029,.022),"423941")
	_train(p)
	_blueprints()
	_side_porch()
	for i in 7:r.ball(p+Vector3(.392+i*.038,.056,.237+.063*sin(i*2.2)),Vector3.ONE*.048,"ea751d")
	for i in 3:
		var at:=Vector3(5.316+(i%2)*.741,floorf(i*.5)*.62+.348,-9.907)
		r.box(at,Vector3(.691,.596,.781),"b5703c",true,0.,"oak")
		r.box(at+Y*.264,Vector3(.724,.115,.812),"d2934f",false,0.,"oak")
		r.box(at+Z*.392,Vector3(.517,.286,.019),MILK)
		r.label(at+Z*.413,"CITRUS",.1,"77392b")
	pendant(7.198,-10.513,.224,trim,"ffe499",1.485)
	hall_mat(Vector3(9.904,0,-10.186),GREEN,1.42,PI*.5)
	_bike()
	_bench()
	r.room("depot",Vector3(7.415,0,-11.294),Vector3(7.355,.998,-12.536))
	r.room("bike",Vector3(7.881,0,-10.191),Vector3(7.333,1.023,-7.905))
	r.room("railway",Vector3(8.922,0,-10.69),Vector3(7.102,1.155,-12.518))
	r.route([Vector3(12.35,0,-10.191),Vector3(7.36,0,-10.191),Vector3(7.36,0,-11.31),Vector3(8.929,0,-11.31),Vector3(8.929,0,-10.191),Vector3(12.35,0,-10.191)])
	r.end()

func _bike():
	# A citrus courier's bicycle under the door opener, tire against the
	# side wall. Horizontal axes here are X along the frame and -Z out.
	var p:=Vector3(7.378,0.,-7.92)
	for d in [-1.,1.]:
		var hub:Vector3=p+Vector3(.634*d,.409,.0)
		for i in 18:
			var a:=float(i)*TAU/18.
			var b:=float(i+1)*TAU/18.
			var av:=Vector3(cos(a),sin(a),0)
			var bv:=Vector3(cos(b),sin(b),0)
			r.beam(hub+av*.348,hub+bv*.348,.061,"2e2a34")
			r.beam(hub+av*.317,hub+bv*.317,.019,"948a7e")
			if i%2==0:r.beam(hub,hub+av*.317,.013,"b5a493")
		r.beam(hub-Z*.075,hub+Z*.075,.082,"837978")
	var crank:=p+Vector3(-.066,.409,0.)
	var seat:=p+Vector3(-.193,1.05,0.)
	var stem:=p+Vector3(.469,1.016,0.)
	r.beam(p+Vector3(-.634,.408,0.),crank,.052,GREEN)
	r.beam(p+Vector3(-.634,.408,0.),seat,.051,GREEN)
	r.beam(seat,crank,.057,GREEN)
	r.beam(seat-Y*.17,stem-Y*.065,.048,GREEN)
	r.beam(crank,stem-Y*.133,.047,GREEN)
	r.beam(stem,p+Vector3(.634,.409,0.),.054,GREEN)
	r.beam(stem,stem+Y*.204,.044,"a9927a")
	r.beam(stem+Y*.203-Z*.236,stem+Y*.203+Z*.239,.052,"382333")
	r.box(seat+Y*.014,Vector3(.29,.073,.141),"512428")
	r.beam(crank-Z*.068,crank+Z*.046,.231,"8c7948")
	r.beam(crank-Z*.086,crank-Z*.086-Y*.172,.035,"46303b")
	r.box(crank-Z*.121-Y*.162,Vector3(.075,.034,.139),"343039")
	r.box(p+Y*.966+X*.669,Vector3(.462,.229,.338),OAK,false,0.,"oak")
	for j in 3:r.box(p+Vector3(.671,.906+.068*j,-.176),Vector3(.479,.039,.025),MILK)
	r.c._solid(p+Y*.584,Vector3(1.971,1.063,.385),false)

func _bench():
	garage_opener(7.665,-7.526,2.612,"423e4d")
	for i in 4:
		r.box(Vector3(5.711+i*1.308,1.295,-7.636),Vector3(.051,2.388,.061),"674e46")
	var board:=Vector3(5.769,1.955,-13.156)
	r.box(board,Vector3(1.849,1.329,.078),trim,false,0.,"oak")
	r.box(board+Z*.043,Vector3(1.721,1.208,.029),"b07841")
	for i in 9:
		for j in 6:
			r.box(board+Vector3((i-4)*.18,(j-2.5)*.187,.063),Vector3(.022,.022,.008),"593831")
	# A small builder's square, paint brushes, half-used tins and a roll of masking tape.
	for i in 3:
		var brush:=board+Vector3(-.67+i*.229,.074,.083)
		r.box(brush,Vector3(.072,.357,.033),["d65732",GREEN,"316a99"][i])
		r.box(brush-Y*.211,Vector3(.143,.107,.054),"bfb9a9")
		r.box(brush-Y*.344,Vector3(.149,.179,.033),MILK)
		r.box(brush+Y*.196,Vector3(.044,.036,.099),trim)
	for i in 2:
		var ruler:=board+Vector3(.139+i*.21,.338,.096)
		r.box(ruler-Y*.334,Vector3(.083,.668,.034),GREEN if i else "dab254")
		r.box(ruler+X*.187,Vector3(.451,.087,.034),GREEN if i else "dab254")
	r.box(Vector3(5.715,.926,-12.944),Vector3(1.441,.082,.471),OAK,true,0.,"oak")
	for i in 4:
		var p:=Vector3(5.144+.338*i,.968,-12.917)
		r.cyl(p+Y*.117,.242,.225,[GREEN,"dc7942","416e83","ab3d45"][i])
		r.cyl(p+Y*.231,.251,.056,MILK)
		r.cyl(p+Y*.103,.251,.048,"ba9761")
	var sign:=Vector3(7.535,2.657,-13.152)
	r.box(sign,Vector3(2.11,.275,.066),GREEN)
	r.label(sign+Z*.041,"SANTA   ANA   LINE",.154,MILK)
	pendant(5.753,-11.66,.22,GREEN,"ffdc8e",1.11,3.667)

func _train(p:Vector3):
	var red:="b93622"
	var charcoal:="201e2b"
	var brass:="e59c32"
	var body:=p+Vector3(-.389,.172,0.)
	r.box(body,Vector3(.491,.046,.226),red)
	var cab:=body+Vector3(-.136,.119,0.)
	r.box(cab,Vector3(.161,.228,.214),red)
	r.box(cab+Y*.111,Vector3(.208,.032,.247),charcoal)
	r.box(cab+Y*.042,Vector3(.103,.071,.222),"90bbc7")
	r.box(cab+Y*.041,Vector3(.014,.092,.228),MILK)
	r.beam(body+Vector3(-.056,.104,.0),body+Vector3(.191,.104,0.),.158,GREEN)
	for x in [.022,.123,.192]:
		var band:=body+Vector3(x,.104,0.)
		r.beam(band,band+X*.017,.171,brass)
	r.cyl(body+Vector3(.133,.208,0.),.052,.134,charcoal)
	r.cyl(body+Vector3(.133,.273,0.),.084,.026,brass)
	for i in 3:
		r.box(body+Vector3(.208+i*.023,-.008-i*.022,0.),Vector3(.088,.034,.186+i*.013),red)
	var trailer:=p+Vector3(.049,.179,0.)
	r.box(trailer,Vector3(.251,.117,.211),OAK)
	for j in 2:r.box(trailer+Y*(j-.5)*.066,Vector3(.252,.022,.219),MILK)
	for d in [-1.,1.]:
		for x in [-.542,-.421,-.284,-.018,.113]:
			var hub:=p+Vector3(x,.121,.099*d)
			r.beam(hub-Z*.019,hub+Z*.019,.104,charcoal)
			r.beam(hub-Z*.023,hub+Z*.023,.053,brass)
		r.beam(p+Vector3(-.552,.141,.127*d),p+Vector3(-.274,.141,.127*d),.017,red)
	var tilt:=Basis(X,1.14)
	var spill:=p+Vector3(.362,.13,.116)
	r.piece("b",spill,Vector3(.261,.042,.217),OAK,tilt,"oak")
	for d in [-1.,1.]:
		r.piece("b",spill+tilt*Vector3(.0,.04,d*.101),Vector3(.261,.104,.023),OAK,tilt,"oak")
		r.piece("b",spill+tilt*Vector3(d*.12,.04,.0),Vector3(.019,.104,.217),OAK,tilt,"oak")
	for i in 8:
		var tree:=p+Vector3(.848-.087*i,.034,-.236+.031*sin(i*3.87))
		var scale_t:=.774+.521*sin(i*2.4)
		r.cyl(tree+Y*.112*scale_t,.03,.209*scale_t,"653f30")
		for j in 3:
			var size:=.161-.042*j
			r.piece("s",tree+Y*(.163+.079*j)*scale_t,Vector3(size,.199,size)*scale_t,["234b3a","376730","589840"][j],Basis.IDENTITY,"plain")
	var stop:=p+Vector3(-.052,.105,-.263)
	r.box(stop,Vector3(.305,.142,.124),MILK)
	r.box(stop+Y*.072,Vector3(.388,.037,.18),red)
	r.box(stop+Z*.066,Vector3(.066,.132,.022),GREEN)
	for d in [-1.,1.]:
		r.box(stop+X*.096*d+Z*.061,Vector3(.061,.061,.024),"29444c")

func _side_porch():
	for j in 4:
		c._emit("b",Vector3(12.031,.024,-7.993-j*1.187),Vector3(2.536,.047,1.165),"c1ae94",Basis.IDENTITY,"stone")
	var roof:=Vector3(11.275,2.721,-10.191)
	c._box(roof,Vector3(1.182,.104,2.688),GREEN,Basis(Z,-.109))
	for j in 8:
		c._box(roof+Z*(j-3.5)*.33+Y*.053,Vector3(1.173,.051,.029),"789278",Basis(Z,-.109))
	for d in [-1.,1.]:
		var brace:=Vector3(10.776,2.049,-10.191+d*1.192)
		c._beam(brace,brace+Y*.663+X*.748,.092,MILK,"b")
		c._beam(brace,brace+Y*.666,.126,MILK,"b")
	wall_light(Vector3(10.851,1.8,-8.718),PI*.5,GREEN)
	garden_tub(Vector3(11.228,.012,-8.387),.854,GREEN,"326641","e7aca1")
	c._solid(Vector3(11.228,.285,-8.387),Vector3(.591,.562,.594))
	vent(Vector3(10.792,.46,-12.246),PI*.5,MILK,.893)
	for d in [-1.,1.]:
		c._box(Vector3(10.699,1.476,-10.379+d*2.991),Vector3(.156,2.948,.156),MILK)

func _blueprints():
	# Months of work still left on the second carriage. Materials from
	# the paint trials have collected beneath the pegboard.
	var panel:=Vector3(5.707,1.139,-12.392)
	var brown:="704939"
	r.box(panel,Vector3(1.182,.063,.591),OAK,true,0.,"oak")
	for d in [-1.,1.]:
		var q:Vector3=panel+X*.477*d
		r.box(q-Y*.566,Vector3(.062,1.11,.441),brown,false,0.,"oak")
	var card:=panel+Vector3(.168,.038,.073)
	r.box(card,Vector3(.609,.014,.327),"436c7c")
	for j in 7:r.box(card+X*(j-3)*.087+Y*.01,Vector3(.008,.005,.318),"81aaa6")
	for j in 4:r.box(card+Z*(j-1.5)*.089+Y*.01,Vector3(.604,.005,.007),"81aaa6")
	for i in 6:
		var tip:=card+Vector3(-.143+.095*sin(i*2.334),.013+.013*i,.019*cos(i*.992))
		r.box(tip,Vector3(.261,.013,.027),MILK,false,.51*i,"oak")
	for i in 5:
		var p:=card+Vector3(.11+.119*cos(2.113*i),.027,-.024+.089*sin(2.13*i))
		r.cyl(p,.072,.028,"272037")
		r.cyl(p+Y*.019,.023,.014,MILK)
	var cup:=panel+Vector3(-.381,.118,-.083)
	r.cyl(cup,.209,.18,"ae493a")
	r.cyl(cup+Y*.095,.214,.016,MILK)
	r.cyl(cup+Y*.106,.181,.024,"615236")
	for j in 4:r.beam(cup,cup+Vector3(.114*cos(1.76*j),.266+.056*j,.12*sin(j*1.76)),.026,OAK)
	for i in 11:
		var q:=Vector3(5.7+.616*cos(i*2.73),.038+.001*i,-12.214+.52*sin(i*4.743))
		r.box(q,Vector3(.177+.082*sin(i),.009,.103),["cd7f50",MILK,"74a3aa"][i%3],false,.428*i)
	for i in 8:
		var q:=Vector3(5.825+.488*cos(i*.965),.911,-12.706)
		r.box(q,Vector3(.045+.024*sin(i),.032,.012),["d59a67",MILK,"6e9a83"][i%3])
