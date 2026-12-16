extends "res://world/residence.gd"
## Unit 201. The same three-act cleaning disaster runs through the entrance,
## fridge, and bathroom. Scatter is deterministic and kept outside walking lanes.
const AGED:="b88f64"
const PEA:="98963f"
const BONE:="ddcd99"
const JAM:="924333"
const CLOTHES:=["526695","b37335","55514c","9d3534","83864e","bdaa7e"]
const SODAS:=["149787","cf4229","395596","dc981b","c75234"]
const E:=-1.06
const EAST:=4.50

func build(c,y:float,shared_fabric)->Array:
	linen=shared_fabric
	gallery=preload("res://world/apartment_gallery.gd").new(c)
	g=c
	r=c.rooms
	floor_y=y
	ceiling=2.90
	depth=5.20
	entrance(EAST,0.,1.93,"e5c89f","32515a","Jackson's Shithole")
	# Door memo and scratched brass plate face the landing.
	r.label(p(4.664,1.37,2.035),"2 0 1   •   KNOCK LOUD",.062,"f2b766",PI*.5)
	r.box(p(4.61,1.64,-1.52),Vector3(.036,.54,.43),"fff2ae")
	r.label(p(4.635,1.67,-1.52),"FINAL\nNOTICE",.074,"a63732",PI*.5)
	r.box(p(4.64,1.93,-1.52),Vector3(.014,.075,.16),"b6a270")
	for cut in [-5.53,-.05]:
		divide(foot(cut,-5.05),foot(cut,E),"d2b286")
	var start:=-11.12
	for cut in [[-7.25,"53688d","PLAYER 1"],[-2.03,"843833","SIDE B"],[1.55,"547163","WASH"]]:
		var x:float=cut[0]
		divide(foot(start,E),foot(x-.865,E),AGED)
		r.door(foot(x,E),1.73,2.41,cut[1],0.,false,false)
		r.box(p(x,2.655,E),Vector3(1.73,.49,.16),AGED,true)
		r.box(p(x,2.622,E+.09),Vector3(1.2,.23,.036),cut[1])
		r.label(p(x,2.618,E+.118),cut[2],.125,"fff4c8")
		start=x+.865
	divide(foot(start,E),foot(EAST,E),AGED)
	flush(1.90,-.09,"ffe797",.87,3.46)
	flush(-4.32,-.12,"ffd780",.74,3.69)
	var plaque:=p(-4.12,1.55,E+.10)
	r.box(plaque,Vector3(1.53,.90,.04),"5e342f")
	r.box(plaque+Z*.03,Vector3(1.43,.80,.03),"ebd89b")
	r.label(plaque+Z*.06+U*.254,"DAYS SINCE LAST CLEAN",.09,JAM)
	r.label(plaque+Z*.06-U*.065,"8 4 1",.33,"622d30")
	for j in 6:
		r.box(plaque+Vector3(.52+j*.025,-.225,.061),Vector3(.014,.107,.014),JAM)
	# An unfortunate leak along the bottom of the hall.
	for j in 8:drip(p(-10.41+.44*j,.54+.15*sin(j),E+.081),.15+.06*cos(j))
	kitchen()
	living()
	bath()
	bedrooms()
	laundry_day()
	leftovers()
	weather()
	var start_at=foot(6.31,0.)
	return [spot("Unit 201",6.31,1.138,4.587,1.385,1.043),start_at,spot("Jackson's Shithole",3.19,0.,-3.,1.4,0.),foot(1.55,0.),
		spot("Mildew bath",1.55,-2.15,2.23,1.03,-4.42),spot("Basin",1.65,-2.831,4.22,1.20,-2.107),foot(1.55,0.),foot(1.40,1.45),
		spot("Expired kitchen",1.40,2.36,3.72,.95,3.64),spot("Dish pile",1.54,3.28,1.811,1.05,4.491),foot(1.4,2.21),foot(1.40,.03),foot(-2.03,.03),
		spot("Tape collector",-2.03,-2.43,-1.77,1.23,-4.35),spot("World tour",-2.11,-3.08,-1.361,1.395,-4.351),foot(-2.03,.03),
		foot(-3.18,.03),spot("Couch surf",-3.18,1.83,-6.82,.95,3.62),
		foot(-3.18,.03),foot(-7.25,.03),spot("Respawn room",-7.25,-2.42,-8.11,1.03,-4.5),spot("Gamers bed",-7.373,-3.171,-9.516,.98,-3.749),
		foot(-7.25,.03),foot(-9.01,.03),spot("Static TV",-9.01,2.53,-6.24,.84,1.94),
		foot(-9.01,.03),start_at]

# Irregular tide lines, drips and sticky pools. Keep these on their surface.
func spill(at:Vector3,w:float,col:=JAM):
	if w>.293:
		grime(at+U*.001,w*1.231,w*.924,col,.849)
		return
	r.ball(at,Vector3(w,.014,w*.63),col)
	for j in 5:
		var a:=2.46*j
		var d:=w*(.246 if j<2 else .118)
		r.ball(at+Vector3(sin(a)*w*.51,.002,cos(a)*w*.402),Vector3(d,.011,d*1.15),col)

func drip(at:Vector3,w:float,col:="895131"):
	r.ball(at,Vector3(w,w*.59,.016),col)
	for j in 3:
		var h:=w*(.43+.59*absf(sin(j*2.2+at.x)))
		r.ball(at+Vector3(w*.263*(j-1),-h*.55,0.),Vector3(w*.107,h*1.19,.013),col)

func odor(at:Vector3):
	for j in 2:
		var last:Vector3=at+X*(j-.5)*.22
		for i in range(1,8):
			var next:=at+Vector3((j-.5)*.22+.047*sin(i*.91),.070*i,.019*cos(i*.76))
			r.beam(last,next,.029-.002*i,"b8c851" if j==1 else "98b442")
			last=next
	for i in 5:
		var fly:=at+Vector3(cos(i*2.79)*.253,.128+i*.080,sin(i*2.79)*.20)
		r.ball(fly,Vector3(.046,.037,.037),"27192c")
		for d in [-1.,1.]:
			r.ball(fly+Vector3(d*.019,.024,0),Vector3(.035,.023,.019),"cdcfa9")

func can(at:Vector3,k:int,crushed:=false):
	contact(at,.256,.223)
	var h:=.083 if crushed else .173
	var col:String=SODAS[k%5]
	r.cyl(at+U*h*.5,.085,h,col)
	r.cyl(at+U*h,.080,.015,"cbc3ac")
	r.cyl(at+U*(h+.01),.038,.009,"3a2b32")
	r.cyl(at+U*(h*.48),.088,h*.17,"f1d48a")
	if crushed:r.ball(at+Vector3(.022,.037,.023),Vector3(.086,.073,.062),col)

func bottle(at:Vector3,k:int):
	contact(at,.256,.219)
	var col:="487049" if k%2==0 else "703f1c"
	r.cyl(at+U*.109,.101,.219,col)
	r.cyl(at+U*.123,.104,.109,"e3ab4b" if k%3==0 else "efe4b5")
	r.ball(at+U*.219,Vector3(.103,.072,.103),col)
	r.cyl(at+U*.264,.049,.106,col)
	r.cyl(at+U*.321,.061,.023,"995739")

func crumple(at:Vector3,k:int):
	contact(at,.322,.292)
	var b:=Basis(U,k*1.1)
	r.piece("b",at+U*.026,Vector3(.18,.049,.112),SODAS[k%5],b*Basis(X,.23),"plain")
	for d in [-1.,1.]:r.piece("b",at+b.x*.096*d+U*.043,Vector3(.05,.025,.14),BONE,b*Basis(Z,.27*d),"plain")

func rag(at:Vector3,k:int,size:=1.):
	var b:=Basis(U,k*2.14)
	var col:String=CLOTHES[k%6]
	for j in 3:
		r.piece("s",at+b.x*(j-1)*.109*size+U*.061*size,Vector3(.22,.127+.076*(j%2),.426+.091*sin(j))*size,col,b*Basis(U,.32*sin(j)),"fabric")
	for d in [-1.,1.]:
		r.piece("b",at+(b.x*d*.215+b.z*.159+U*.067)*size,Vector3(.224,.119,.156)*size,col,b*Basis(U,.46*d),"fabric")

func hamper(at:Vector3):
	r.cyl(at+U*.279,.55,.56,"ac8853")
	for j in 4:r.cyl(at+U*(.143+.13*j),.574,.04,"e3c891")
	for i in 10:
		var a:=TAU*i/10.
		r.box(at+Vector3(cos(a)*.275,.281,sin(a)*.275),Vector3(.044,.56,.046),"e3c891")
	for i in 4:rag(at+U*(.516+.106*i),i,.82)
	r.piece("b",at+Vector3(.05,.63,.272),Vector3(.209,.42,.11),"984337",Basis(X,-.135),"fabric")

func sack(at:Vector3,k:int):
	contact(at,.917,.833)
	var col:="302831" if k%2==0 else "403937"
	r.ball(at+U*.28,Vector3(.622,.59,.57),col)
	r.ball(at+U*.434,Vector3(.467,.409,.431),col)
	r.cyl(at+U*.62,.124,.047,"d67b3c")
	for j in [-1.,1.]:r.ball(at+U*.69+X*.057*j,Vector3(.114,.138,.13),col)
	crumple(at+X*.274+Z*.23,k)

func overflow(at:Vector3):
	contact(at,.835,.814)
	r.cyl(at+U*.297,.532,.586,"635d51")
	r.cyl(at+U*.584,.582,.097,"362b36")
	r.ball(at+U*.645,Vector3(.521,.25,.561),"463833")
	for i in 8:
		var q:=at+Vector3(.176*cos(2.4*i),.679+i%3*.037,.176*sin(2.4*i))
		if i%2==1:can(q,i,true)
		else:crumple(q,i)
	r.box(at+U*.814,Vector3(.241,.183,.227),"d9bb83",false,.61)
	odor(at+U*.942)

func pizza(at:Vector3,n:int):
	for j in n:
		r.box(at+U*(j*.068+.035),Vector3(.534,.068,.491),"a16b39" if j%2==0 else "dcb36f",false,sin(j)*.16)
	var top:=at+U*(n*.068+.005)
	r.box(top,Vector3(.501,.015,.465),"dfb378")
	r.piece("b",top+Vector3(0,.189,-.344),Vector3(.531,.435,.038),"d29961",Basis(X,-.55),"oak")
	r.cyl(top+U*.023,.398,.037,"be6930")
	r.cyl(top+U*.049,.332,.027,"f4ac39")
	for i in 7:
		var q:=top+Vector3(cos(.82*i)*.129,.067,sin(.82*i)*.10)
		r.cyl(q,.074,.018,"a73c26" if i%3!=0 else PEA)
	r.box(top+Vector3(.10,.052,.109),Vector3(.175,.067,.161),"dfb378")

func meal(at:Vector3,n:int):
	for i in n:
		var q:=at+Vector3(.025*sin(i*2.42),.024+.046*i,.013*cos(i))
		r.cyl(q,.314,.037,"c8bb98")
		r.cyl(q+U*.021,.339,.018,"e6d5b7")
	var top:=at+U*(.046*n+.013)
	spill(top,.208,"904126")
	for j in 4:r.ball(top+Vector3(.065*cos(j*2.1),.034,.081*sin(j)),Vector3(.073,.065,.085),PEA if j%2 else "bb6633")

func fork(at:Vector3,angle:float):
	var b:=Basis(U,angle)
	r.box(at+U*.012,Vector3(.024,.025,.207),"b5a890",false,angle)
	for j in 3:r.box(at+b.x*.022*(j-1)+b.z*.12+U*.019,Vector3(.013,.021,.079),"dfd5b1",false,angle)

func kitchen():
	flush(1.87,2.84,"ebe960",1.36,4.88)
	r.box(p(1.39,.017,3.03),Vector3(5.92,.033,3.90),"986b40",false,0.,"tile")
	r.prop("sink",foot(1.82,4.64),PI,"816545","d1ac76")
	r.prop("counter",foot(.459,4.64),PI,"816545","cfac75")
	r.prop("counter",foot(3.183,4.64),PI,"816545","d1ac76")
	r.prop("counter",foot(4.066,3.423),-PI*.5,"7f6550","463e35")
	r.prop("counter",foot(-.364,2.516),-.5*PI,"887153","b09a6c")
	r.prop("cabinet",foot(-1.112,4.577),PI,"a38059")
	for one in [[.025,4],[.47,2],[.87,7],[1.404,6],[1.83,3],[2.247,10],[2.703,1]]:
		meal(p(one[0],.942,4.563+.094*sin(one[0]*6.8)),one[1])
	for j in 4:can(p(.122+.422*j,.944,4.854),j)
	spill(p(3.252,.948,4.54),.575,"8d3d28")
	fork(p(3.09,.952,4.478),.827)
	fork(p(2.85,.951,4.744),2.43)
	odor(p(1.501,1.389,4.512))
	# Cast-iron griddle with cooked-on spills and a forgotten saucepan.
	r.box(p(4.066,.968,3.423),Vector3(.62,.058,1.25),"292434")
	for j in 3:
		var z:=2.991+.414*j
		r.cyl(p(4.058,1.,z),.37,.041,"723826")
		r.cyl(p(4.058,1.027,z),.286,.024,"392b29")
		r.box(p(3.707,.797,z),Vector3(.089,.064,.103),"26212c")
		r.ball(p(3.731,.681,z),Vector3(.02,.231,.113),"744133")
	r.cyl(p(4.05,1.169,3.05),.441,.242,"5f5551")
	r.cyl(p(4.05,1.293,3.05),.38,.018,"97a345")
	r.beam(p(3.89,1.211,3.),p(3.501,1.211,2.904),.069,"292532")
	r.cyl(p(3.982,1.083,3.724),.44,.089,"49302c")
	r.beam(p(3.94,1.052,3.74),p(3.435,1.073,3.74),.057,"30252b")
	for j in 9:
		grime(p(4.398,1.15+.35*sin(j*1.64),3.076+.118*j),.17+.139*absf(cos(j)),.291,"77442a",.882,-PI*.5,true)
	# Fridge carcass and an open door with condiment pockets.
	g._solid(p(4.0,1.04,1.97),Vector3(.77,2.08,1.16),false)
	r.box(p(4.325,1.04,1.97),Vector3(.09,2.08,1.16),"c4baa0")
	for d in [-1.,1.]:
		r.box(p(4.,1.04,1.97+d*.55),Vector3(.77,2.08,.085),"e1dbbe",false,0.,"steel")
	for j in 6:
		var h:=.079+.39*j
		r.box(p(4.,h,1.97),Vector3(.76,.068,1.13),"c4c4a9")
		if j==5:break
		var q:=p(3.92,h+.034,1.72)
		if j==4:
			takeout(q,.263,false)
			meal(q+Z*.456,3)
			continue
		elif j==2:
			for n in 4:can(q+Z*.17*n,n)
			takeout(q+Z*.642,.701,false)
			continue
		elif j==0:
			meal(q,2)
			crumple(q+Z*.33,3)
			can(q+Z*.646,4,true)
			continue
		bottle(q,j)
		if j==1:bottle(q+Z*.17,4)
		r.cyl(q+Vector3(0,.084,.432),.302,.167,"8e884b")
		r.cyl(q+Vector3(0,.18,.432),.334,.037,"c3b371")
		r.ball(q+Vector3(0,.212,.432),Vector3(.214,.118,.224),PEA)
	r.box(p(4.,2.053,1.97),Vector3(.79,.092,1.17),"daceb3")
	r.box(p(3.064,1.026,1.4),Vector3(1.09,2.05,.11),"b6c7af",true,0.,"steel")
	for j in 3:
		var q:=p(3.07,.187+j*.442,1.546)
		r.box(q,Vector3(.972,.135,.235),"b4a789")
		for k in 4:
			var base:=q+Vector3(.22*k-.324,.066,0.)
			if j==1 and k<2:can(base,k)
			elif j==0 and k==2:crumple(base,k)
			elif j+k!=4:bottle(base,j+k)
	r.box(p(3.07,1.735,1.478),Vector3(.83,.35,.032),"f1d276")
	r.label(p(3.07,1.743,1.51),"DO NOT FEED\nAFTER MIDNIGHT",.079,"702936")
	odor(p(3.419,1.204,2.19))
	r.light(p(3.46,1.472,2.106),"baed52",.72,2.41)
	pizza(p(-.34,.94,2.17),4)
	spill(p(-.32,.945,2.82),.549)
	meal(p(-.379,.952,3.045),2)
	fork(p(-.182,.955,2.737),.7)
	r.prop("mug",p(-.421,.941,2.68),0.,"52848c")
	overflow(p(-1.347,.032,3.45))
	sack(p(-1.121,.033,2.84),1)
	sack(p(-1.642,.033,2.937),2)
	for j in 10:
		var q:=p(-.51+.42*j,.044,3.63+.441*sin(j*2.11))
		if j%3==0:spill(q,.43+.27*absf(cos(j)),"784d2c")
		elif j%3==1:crumple(q,j)
		else:can(q,j,true)
	# A second stain on the wall to the left of the sink.
	for j in 4:drip(p(1.19+j*.191,1.579+.21*sin(j),5.026),.289)

func living():
	flush(-6.19,2.62,"ffc978",1.21,5.66)
	divide(foot(-7.62,1.055),foot(-5.24,1.055),"896044")
	r.prop("tv",foot(-6.42,1.426),0.,"604132","9ed5ec")
	r.label(p(-6.42,1.337,1.524),"STILL WATCHING?",.108,"e8ebec")
	r.light(p(-6.42,1.24,1.85),"938aff",.59,2.41)
	for j in 2:
		var last:=p(-5.54,.24+j*.045,1.51)
		for k in 14:
			var q:=p(-5.39+.042*k+.255*sin(k*.85),.035+j*.011,1.51+.234*cos(k*.85)+j*.058)
			r.beam(last,q,.025,"332533")
			last=q
	for j in 6:can(p(-6.88+.197*j,.569,1.59),j,j%3==1)
	linen.sofa(foot(-6.42,4.245),PI,"966039","817345",2,.721)
	for i in 4:
		spill(p(-7.023+.37*i,.493,4.069+.088*cos(i)),.31,"533831")
		r.ball(p(-7.151+.442*i,.69+.137*cos(i),4.402),Vector3(.239,.224,.045),"743c26")
	rag(p(-7.001,.503,3.994),3)
	rag(p(-6.236,.51,3.961),2,.731)
	r.prop("rug",foot(-6.39,2.833),0.,"855341","a67a3c")
	spill(p(-7.208,.071,3.416),.791,"4b382a")
	spill(p(-6.03,.069,2.711),1.04,"5c432c")
	r.box(p(-6.38,.407,2.745),Vector3(2.01,.123,.886),"73452f",false,0.,"oak")
	g._solid(p(-6.38,.242,2.745),Vector3(1.985,.463,.87),false)
	for dx in [-.87,.87]:
		for dz in [-.34,.34]:
			r.box(p(-6.38+dx,.222,2.745+dz),Vector3(.11,.375,.11),"513530")
	pizza(p(-6.883,.469,2.641),2)
	meal(p(-6.307,.47,2.571),2)
	bottle(p(-5.73,.47,2.479),3)
	bottle(p(-5.86,.47,2.593),2)
	can(p(-6.023,.47,2.964),2)
	spill(p(-6.426,.475,3.016),.532)
	crumple(p(-6.45,.482,2.834),1)
	r.box(p(-5.614,.481,2.889),Vector3(.112,.036,.239),"241e29",false,.71)
	for i in 7:crumple(p(-7.68+.44*i,.071,3.435+.092*sin(i*2.6)),i)
	r.prop("chair",foot(-4.526,3.733),-2.18,"6f6564","a49876")
	linen.sofa(foot(-10.406,2.262),PI*.5,"5c7863","d2a239",2,.721)
	rag(p(-10.401,.481,2.325),3,1.34)
	spill(p(-10.301,.49,1.547),.43,"453329")
	r.prop("lamp",foot(-10.48,.46),0.,"834231","a57937")
	gallery.LP(p(-11.065,1.726,2.075),PI*.5,"9d3e27","db9b3a",0)
	overflow(foot(-10.49,4.457))
	for i in 3:sack(foot(-10.10+i*.424,3.94+.288*(i%2)),i)
	sack(foot(-7.922,1.425),3)
	overflow(foot(-4.61,1.335))
	can(foot(-4.76,2.18),0,true)
	bottle(foot(-4.27,1.497),2)
	for j in 10:
		var q:=p(-10.+.214*j,.017,1.16+.282*j)
		if j%2==0:can(q,j,true)
		else:crumple(q,j)
	rag(p(-3.521,.022,4.182),4,1.56)
	rag(p(-3.016,.021,4.34),0,1.47)
	rag(foot(-4.11,2.84),2)
	r.prop("shelf",foot(-2.44,4.685),PI,"744f45","738434")
	# A dead houseplant replaced by air fresheners.
	r.cyl(p(-8.156,.242,4.32),.459,.492,"8a4941")
	r.cyl(p(-8.156,.48,4.32),.535,.087,"b36844")
	for j in 4:
		var q:=p(-8.33+j*.11,.522,4.296+.078*sin(j))
		r.cyl(q+U*.11,.089,.226,SODAS[j])
		r.cyl(q+U*.24,.06,.056,"ede2bc")

func bath():
	flush(2.17,-2.69,"bece83",1.44,4.654)
	r.box(p(2.227,.017,-3.103),Vector3(4.385,.034,3.84),"7f885e",false,0.,"tile")
	# Tile wainscot with out-of-place replacements after a plumbing repair.
	for x in [.052,4.398]:
		r.box(p(x,.647,-3.10),Vector3(.047,1.22,3.791),"87a08a",false,0.,"tile")
		r.box(p(x,1.258,-3.10),Vector3(.059,.058,3.791),"445953")
	r.prop("sink",foot(4.017,-2.061),-PI*.5,"7a7b60","c3b077")
	r.prop("toilet",foot(3.42,-4.442),.025,"c1b586","a2a168")
	r.prop("cabinet",foot(.437,-2.178),PI*.5,"6b714a")
	r.prop("rug",foot(2.594,-2.693),0.,"736947","717c45")
	spill(p(2.453,.072,-2.014),.84,"574334")
	spill(p(1.814,.075,-3.074),.71,"464e3d")
	spill(p(3.97,.979,-2.07),.346,"7a5233")
	r.ball(p(3.43,.527,-4.363),Vector3(.315,.04,.435),"72752e")
	r.cyl(p(3.454,.984,-4.693),.121,.15,"c5bd88")
	r.box(p(4.341,1.806,-2.051),Vector3(.077,1.025,1.091),"534733")
	r.box(p(4.289,1.806,-2.051),Vector3(.046,.931,.98),"729795",false,0.,"glass")
	for i in 12:
		r.ball(p(4.264,1.698+.231*sin(i*3.35),-2.453+i*.069),Vector3(.017,.17+.18*absf(cos(i)),.03),"b7bf9c" if i%3==2 else "6a7f65")
	for i in 6:
		var q:=p(3.781+.039*i,.949,-1.637-.027*sin(i))
		r.ball(q,Vector3(.076,.034,.065),"ddd9b1")
	r.box(p(3.81,.985,-1.684),Vector3(.124,.054,.243),"d7bd93",false,.37)
	for j in 4:
		var q:=p(3.957+.11*(j%2),.949,-2.438+.753*floori(j/2.))
		r.cyl(q+U*.107,.103,.214,CLOTHES[j])
		r.cyl(q+U*.225,.061,.047,BONE)
	overflow(p(4.039,.035,-3.466))
	# Tub with one partially closed, mildew-streaked pleated curtain.
	r.box(p(1.242,.201,-4.326),Vector3(2.256,.398,1.22),"b8ab7c",true,0.,"tile")
	r.box(p(1.242,.404,-4.326),Vector3(2.009,.047,.946),"687357")
	r.beam(p(.138,2.26,-3.81),p(2.63,2.26,-3.81),.047,"5f6259")
	for j in 11:
		var x:=.193+j*.134
		r.cyl(p(x,2.241,-3.81),.062,.127,"905f39")
		var q:=p(x,1.297,-3.795-.062*(j%2))
		r.box(q,Vector3(.152,1.805,.054),"b3b07a" if j%2==0 else "819477",false,.35 if j%2==0 else -.35,"fabric")
		r.box(q-U*.613+Z*.031,Vector3(.146,.18,.047),"667c63",false,0.,"fabric")
		grime(q+Z*.053+U*(.24*sin(j*6.63)-.458),.179,.467,"565d38",.973,0.,true)
	r.beam(p(.096,1.18,-4.271),p(.096,2.01,-4.271),.076,"865536")
	r.beam(p(.096,2.01,-4.271),p(.471,2.01,-4.271),.086,"865536")
	r.cyl(p(.471,1.965,-4.271),.265,.089,"79745c")
	for j in 6:
		var q:=p(2.181+.104*sin(j*2.5),.419,-4.689+j*.139)
		r.cyl(q+U*.107,.112,.223,CLOTHES[j])
		r.cyl(q+U*.234,.064,.038,BONE)
	r.beam(p(2.72,1.936,-1.266),p(4.16,1.936,-1.266),.054,"624334")
	for j in 2:
		var q:=p(3.04+j*.664,1.521,-1.273)
		r.box(q,Vector3(.496,.904,.104),"94994e" if j==0 else "bd8a5f",false,0.,"rug")
		r.box(q-U*.361-Z*.057,Vector3(.496,.093,.022),"7b7144")
	# A tiny memorial over the long-dead toilet brush.
	r.box(p(2.03,1.39,-4.979),Vector3(.74,.359,.054),"443832")
	r.label(p(2.03,1.39,-4.938),"R.I.P.  SCRUBBY\n2022 – 2022",.078,"f7db92")

func bedrooms():
	for i in 2:
		var x:float=-9.762+5.446*i
		var col:String="435676" if i==0 else "ad523c"
		var sheets:String="bd9a64" if i==0 else "9c995f"
		var desk:float=x+2.826
		flush(x+1.574,-2.84,"b3cbeb" if i==0 else "f7ac79",1.38,4.67)
		linen.bed(foot(x,-3.794),0.,col,sheets,i+1,.973 if i==0 else .871)
		r.prop("rug",foot(x+1.273,-2.631),0.,"46516c" if i==0 else "6b4137","be9d56")
		r.prop("cabinet",foot(x,-1.569),PI,"856042")
		r.prop("desk",foot(desk,-4.493),0.,"725139","c2875d")
		r.prop("chair",foot(desk+.546,-3.79),2.89,col,"7c6a57")
		hamper(foot(x+1.374,-4.367))
		rag(foot(x+1.128,-3.462),i+2,.93)
		rag(p(x+1.497,.07,-2.098),i+1,1.26)
		rag(foot(desk+.753,-1.746),i+3,1.26)
		for j in 3:
			var q:=p(x+1.967+.356*j,.074,-2.88+.181*sin(j*2.6))
			r.box(q,Vector3(.092,.043,.237),"d5bc8d",false,.77)
			r.box(q+Vector3(.082,0.,.039),Vector3(.109,.038,.142),"b1a16e",false,.18)
		for j in 5:
			var q:=p(x+1.053+.311*j,.05,-3.147+.41*sin(j*5.22))
			if j==0:bottle(q,i)
			else:can(q,j,true)
		meal(p(desk-.496,.784,-4.324),1+i)
		can(p(desk-.606,.783,-4.754),i+1)
		crumple(p(desk+.663,.788,-4.273),5)
		# The first roommate has a permanently losing streak, the second
		# has a cassette wall and the remains of a recording session.
		if i==0:
			r.box(p(desk+.174,.976,-4.708),Vector3(.083,.4,.121),"352831")
			r.box(p(desk+.174,1.27,-4.71),Vector3(.961,.571,.094),"271f2d")
			r.box(p(desk+.174,1.27,-4.656),Vector3(.891,.498,.026),"36347a",false,0.,"warm")
			r.label(p(desk+.174,1.27,-4.625),"DEFEAT\n0 – 84",.134,"ff9c85")
			r.light(p(desk+.174,1.37,-4.278),"669dff",1.12,2.39)
			r.box(p(desk+.128,.798,-4.348),Vector3(.622,.033,.196),"322339")
			for j in 7:r.box(p(desk-.123+j*.085,.818,-4.342),Vector3(.067,.015,.123),"7c78cc",false,0.,"warm")
			r.box(p(-11.076,1.73,-3.35),Vector3(.062,1.35,1.274),"343972")
			r.label(p(-11.033,1.75,-3.35),"NO SLEEP\nTIL I WIN",.182,"ffd496",PI*.5)
			pizza(p(x+1.167,.069,-2.761),3)
			odor(p(x+1.167,.411,-2.761))
		else:
			r.box(p(desk+.223,.848,-4.523),Vector3(.845,.126,.547),"3f3733")
			r.cyl(p(desk+.193,.941,-4.57),.427,.044,"231f25")
			r.cyl(p(desk+.193,.973,-4.57),.146,.011,"ff9d39")
			r.beam(p(desk+.518,.971,-4.742),p(desk+.31,.979,-4.519),.024,"dbbf93")
			for j in 12:
				var q:=p(-5.411,1.432+(j%3)*.29,-4.37+floori(j/3.)*.417)
				r.box(q,Vector3(.064,.24,.367),CLOTHES[j%6])
				r.box(q+X*.043+U*.052,Vector3(.034,.068,.31),"eddbad")
				for d in [-1.,1.]:r.ball(q+X*.049-U*.036+Z*.071*d,Vector3(.023,.053,.053),"362b34")
			r.label(p(-5.411,2.412,-3.699),"MIXTAPES   •   $1",.158,"69382d",PI*.5)
			r.prop("lamp",foot(-.62,-1.974),0.,"492e2e","c86c32")
			sack(foot(-.604,-3.12),6)

# One alpha batch, 0 colliders. Horizontal marks are centered on the actual
# table, floor or counter surfaces. Wall marks carry a vertical drip bias.
var smears:Array=[]
const MOSS:="4d4d1d"
const GREASE:="482715"
const OIL:="2c201a"
const RUST:="812e15"
func grime(at:Vector3,w:float,h:float,col:String,opacity:float,yaw:float=0.,wall:bool=false):
	var b:=Basis(U,yaw)
	if not wall:b*=Basis(X,-PI*.5)
	var tr:=Transform3D(b.scaled_local(Vector3(w,h,1.)),at)
	smears.append([tr,Color(col),Color(fposmod(smears.size()*.618033,1.),opacity,1. if wall else 0.)])

func weather():
	# Traffic paths darken the boards. Spills overlap the ragged edges.
	for i in 26:
		var x:float=-10.58+i*.575
		var h:=.62+.83*absf(cos(i*2.83))
		grime(p(x,.003,.07+.427*sin(i*2.101)),1.038,h,GREASE,.63,i*1.34)
	for j in 14:
		var q:=p(-10.54+j*.66,.005,2.666+.94*sin(j*1.831))
		grime(q,1.621,2.101,OIL,.644,1.36*j)
	for j in 11:
		var q:=p(-1.067+.464*j,.039,2.898+.873*cos(j*1.423))
		grime(q,1.614,2.012,GREASE,.818,1.413*j)
	for j in 6:
		grime(p(.754+j*.578,.041,-3.16+.58*cos(j*2.308)),1.364,2.4,MOSS,.828)
	for q in [p(-6.39,.07,2.833),p(2.594,.07,-2.693),p(-8.489,.07,-2.631),p(-3.043,.07,-2.631)]:
		grime(q-X*.491,1.533,1.649,OIL,.832)
		grime(q+X*.541,1.691,1.764,MOSS,.862)
	# Raised sills, water tracks in the bottom corners, grime on the glass.
	for d in [-1.,1.]:
		for i in 5:
			var x:float=-9.6+3.21*i
			var a:=PI if d>0 else 0.
			r.box(p(x,.49,d*4.994),Vector3(2.114,.112,.195),"a28a60",false,0.,"oak")
			grime(p(x,.553,d*4.933),2.082,.167,MOSS,.891)
			var h:=2.314 if d>0 else 2.187
			r.box(p(x,h+.014,d*4.998),Vector3(2.116,.097,.104),"7e633e",false,0.,"oak")
			for k in 2+(i*3)%5:
				r.piece("b",p(x,h-.053-.072*k,d*4.971),Vector3(1.877,.054,.083),"a39874" if k%2==0 else "bba878",Basis(Z,.017*(i%3))*Basis(X,-.311*d),"fabric")
			for k in [-1.,1.]:
				grime(p(x+.872*k,.901,d*4.98),.467,1.216,MOSS,.773,a,true)
				grime(p(x+.618*k,1.674,d*5.018),.614,1.42,GREASE,.473,a,true)
			grime(p(x,.331,d*5.019),2.201,.611,OIL,.798,a,true)
	# Grimy backsplash, doors and grease tracks from the hob and sink.
	for i in 7:
		var x:float=-.069+i*.629
		grime(p(x,1.423,5.006),.911,1.001,MOSS if i%3==0 else RUST,.899,PI,true)
		grime(p(x,.497,4.304),.705,.802,GREASE,.934,PI,true)
		grime(p(x,.948,4.621),.742,.673,OIL,.981)
	for i in 5:
		grime(p(4.402,1.469+.174*sin(i),2.836+.312*i),.838,1.591,GREASE,.934,-PI*.5,true)
		grime(p(3.723,.472,2.836+.312*i),.58,.748,OIL,.867,-PI*.5,true)
	for i in 5:
		grime(p(3.921,.118+.39*i,1.951),.605,.977,MOSS,.986)
	grime(p(-.354,.948,2.522),.665,1.521,RUST,.891)
	grime(p(-6.384,.474,2.731),1.949,.814,OIL,.893)
	grime(p(-6.476,.49,4.068),2.027,.604,OIL,.963)
	grime(p(-6.476,.743,4.376),1.806,.513,OIL,.954,PI,true)
	# Bathroom. Water under the vanity and a leak around the ventilation fan.
	for j in 8:
		grime(p(4.353,.681,-1.494-.427*j),.68,1.19,MOSS,.907,-PI*.5,true)
	grime(p(4.249,1.806,-2.051),.98,.97,MOSS,.902,-PI*.5,true)
	grime(p(4.003,.982,-2.051),.612,1.127,RUST,.911)
	grime(p(.881,1.161,-3.688),1.432,1.332,MOSS,.817,0.,true)
	grime(p(1.997,2.89,-3.203),2.021,1.71,MOSS,.951)
	for i in 2:
		var x:float=-9.762+5.446*i
		grime(p(x+2.85,.792,-4.466),1.56,.697,GREASE,.881)
		grime(p(x+.461,.632,-4.156),.61,.681,GREASE,.887)
		grime(p(x+.323,.634,-3.821),.574,.662,MOSS,.831)
		for k in 2:grime(p(x+1.336+.22*k,.007,-3.386+.43*k),1.706,2.014,OIL,.823)
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=QuadMesh.new()
	batch.use_colors=true
	batch.use_custom_data=true
	batch.instance_count=smears.size()
	for i in smears.size():
		batch.set_instance_transform(i,smears[i][0])
		batch.set_instance_color(i,smears[i][1])
		batch.set_instance_custom_data(i,smears[i][2])
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/apartment_grime.gdshader")
	mat.set_shader_parameter("patina",g.paint.plain.get_shader_parameter("patina"))
	var layer:=MultiMeshInstance3D.new()
	layer.name="Jackson_weathering"
	layer.transform=g.frame
	layer.multimesh=batch
	layer.material_override=mat
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layer.visibility_range_end=24.
	g.add_child(layer)

func takeout(at:Vector3,angle:float,open_carton:bool):
	contact(at,.362,.296)
	var b:=Basis(U,angle)
	r.box(at+U*.08,Vector3(.174,.162,.164),"d6c89c",false,angle)
	r.box(at+U*.162,Vector3(.186,.042,.189),"e1d1a3",false,angle)
	r.piece("b",at+U*.081+b.z*.084,Vector3(.058,.06,.009),JAM,b*Basis(Z,.782),"plain")
	if open_carton:
		for d in [-1.,1.]:
			r.piece("b",at+U*.223+b.x*.114*d,Vector3(.017,.125,.178),BONE,b*Basis(Z,-d*.44),"plain")
		r.ball(at+U*.177,Vector3(.151,.077,.144),PEA)
		r.beam(at+U*.189,at+U*.421+b.x*.097,.011,"b17b39")
		r.beam(at+U*.193,at+U*.424+b.x*.13,.011,"b17b39")

func leftovers():
	# The occupants wrote dates on the fridge, years later.
	r.box(p(3.181,1.452,1.47),Vector3(.406,.184,.034),"eecc89",false,0.,"fabric")
	r.label(p(3.188,1.452,1.507),"EXPIRED 2021",.048,"711d1b")
	takeout(p(.256,.942,4.179),-.509,true)
	takeout(p(.754,.946,4.782),.139,false)
	takeout(p(.77,1.133,4.782),-.16,true)
	takeout(p(2.575,.947,4.851),.447,true)
	takeout(p(2.786,.944,4.811),-.111,false)
	# Multiple directions of staining and utensils around an overflowing sink.
	for j in 5:
		var q:=p(1.276+.24*j,1.044+.127*(j%3),4.383)
		r.beam(q,q+Vector3(-.167*cos(j),.291+.143*sin(j*1.32),-.069),.017,"9e957d")
		r.ball(q+Vector3(-.167*cos(j),.291+.143*sin(j*1.32),-.069),Vector3(.082,.114,.046),"b8aea2")
		grime(p(1.28+.223*j,.49,4.304),.446,.827,MOSS,.943,PI,true)
	r.ball(p(1.58,1.021,4.321),Vector3(.639,.206,.194),"7b6624")
	odor(p(1.829,1.116,4.221))
	# One garbage sack has split by the stove. No collision on its contents.
	sack(p(3.417,.033,3.934),1)
	sack(p(3.609,.034,3.282),3)
	takeout(p(3.111,.039,3.817),-.424,true)
	crumple(p(3.143,.041,3.682),0)
	crumple(p(3.397,.042,3.382),4)
	can(p(3.303,.04,3.211),2,true)
	odor(p(3.384,.832,3.84))
	r.box(p(3.077,1.677,4.612),Vector3(.882,.371,.226),"5e3729",false,0.,"oak")
	r.box(p(3.077,1.641,4.489),Vector3(.856,.221,.045),"c8b17e")
	r.label(p(3.081,1.642,4.456),"FREE RANGE MOLD",.082,"64231c",PI)
	for d in [-1.,1.]:r.beam(p(3.067+.281*d,1.797,4.63),p(3.067+.281*d,2.883,4.63),.018,"5a413a")
	# Vinyl roommate's glorious chart history, cracked composer award and
	# tower of rejected dinner leftovers.
	r.box(p(-1.076,1.834,-4.946),Vector3(1.553,.804,.049),"5c2636",false,0.,"oak")
	r.box(p(-1.076,1.834,-4.908),Vector3(1.463,.731,.034),"e5bb75")
	r.label(p(-1.076,2.039,-4.88),"WORLD TOUR",.157,"5c2636")
	r.label(p(-1.076,1.825,-4.88),"SOLD OUT   •   1 TICKET",.099,"9d3125")
	r.label(p(-1.076,1.643,-4.88),"thanks mom",.101,"502329")
	r.box(p(-1.081,.818,-4.349),Vector3(.286,.067,.181),"6e3424")
	r.cyl(p(-1.081,.968,-4.351),.054,.259,"cb9036")
	r.beam(p(-1.077,1.181,-4.383),p(-1.077,1.181,-4.314),.265,"dba143")
	r.beam(p(-1.077,1.181,-4.32),p(-1.077,1.181,-4.302),.084,"723227")
	for j in 3:takeout(p(-1.132,.781+j*.185,-4.708),.07*j,j==2)
	rag(p(-4.947,.773,-3.815),4,.973)
	# Food footprints and discarded laundry in the common areas.
	for q in [foot(-1.948,2.495),foot(-2.531,3.5),foot(-4.363,2.62),foot(-5.843,.628),foot(-8.484,3.521)]:
		crumple(q,2)
		can(q+X*.183+Z*.12,5,true)
		grime(q+U*.006,.531,.427,GREASE,.852)
	takeout(p(-7.28,.476,2.919),-.971,true)
	takeout(p(-9.478,.023,1.252),.517,true)
	# Peeling wall around the dead shower brush and soggy paperwork.
	grime(p(1.964,1.44,-5.005),.986,1.621,MOSS,.922,0.,true)
	for j in 4:
		r.piece("b",p(3.737+.07*j,.048,-3.371+.112*j),Vector3(.151,.017,.304),"c7c694",Basis(U,.57*j),"fabric")

# Shadows under the small non-colliding pieces stay in the same grime batch.
func contact(at:Vector3,w:float,d:float):
	if at.y-floor_y>.087:return
	var h:=.004
	if at.y-floor_y>.023:h=.042
	if at.y-floor_y>.06:h=.072
	var tr:=Transform3D(Basis(X,-PI*.5).scaled_local(Vector3(w,d,1.)),p(at.x,h,at.z))
	smears.append([tr,Color("241411"),Color(.0,.91,-1.)])

func laundry_day():
	# Unwashed jerseys on a sagging clothesline across the bedroom window.
	var left:=p(-10.904,2.174,-4.789)
	var mid:=p(-9.544,1.996,-4.699)
	var right:=p(-8.286,2.243,-4.841)
	r.beam(left,mid,.022,"594234")
	r.beam(mid,right,.022,"594234")
	r.beam(left,p(-11.098,2.175,-4.834),.033,ASH_RED)
	r.beam(right,p(-8.291,2.243,-5.011),.033,ASH_RED)
	for j in 3:
		var q:=left.lerp(mid,.342+j*.466) if j<2 else mid.lerp(right,.55)
		var col:String=["725846","30445e","96542e"][j]
		var b:=Basis(Z,.121 if j==2 else -.114)
		r.piece("b",q-U*.336,Vector3(.372,.667,.037),col,b,"fabric")
		for d in [-1.,1.]:
			var shoulder:Vector3=q-U*.172+X*.204*d
			r.piece("b",shoulder,Vector3(.175,.243,.071),col,Basis(Z,.28*d),"fabric")
			r.box(q+X*.103*d+Z*.021,Vector3(.039,.107,.048),"ca9e66")
		r.label(q-U*.316+Z*.042,["08","17","23"][j],.142,"d7c18e")
		grime(q-U*.537+Z*.026,.311,.254,OIL,.961,0.,true)
	for k in 3:
		rag(p(-8.621-.027*k,.079+k*.113,-3.434+.06*k),k+2,1.137)
	contact(p(-8.641,.078,-3.414),1.083,.911)

const ASH_RED:="723b29"
