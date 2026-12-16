extends "res://world/orange_site.gd"
## Citrus Liquor, an original corner market. Merchandise is instanced in the
## same batches as the fixtures. Collision follows each case or shelf run.
const MINT:="008287"
const SEA:="155360"
const TILE:="24878a"
const RED:="c74632"
const FLAME:="ff6a32"
const SUN:="ffc545"
const MILK:="fff0bb"
const WALL:="e3c398"
const CAP:="bd9870"
const DARK:="2d3440"
const SODA:=["d13b37","4d77af","da8026","32836a","e4b84e","bd4570","695b99"]
const STOCK:=["d8452a","eeb220","a0a950","436bb5","1c886a","a64547","d78242","a64b77"]

func build(campus):
	c=campus
	r=c.rooms
	r.begin("market",v(-11.4,0,-11.32),v(11.4,5.09,3.19))
	c._footprint(v(0,2.61,-4.),v(22.62,5.22,14.3))
	forecourt()
	envelope()
	shopfront()
	yard()
	interior()
	stock()
	counter()
	board()
	fountain()
	impulse()
	weather()
	receiving()
	survey()
	finish_site()

func forecourt():
	facade(v(0,.02,9.7),v(35.97,.064,10.59),"56555e")
	parking(v(-11.2,.058,8.8),0.,3)
	parking(v(4.8,.058,8.8),0.,3)
	paving(0.,4.31,28.6,2.58,"d5bda2",.081)
	for d in [-1.,1.]:
		paving(d*12.78,-4.03,3.,14.14,"c0b39d",.069)
		facade(v(15.96*d,.015,-2.71),v(3.72,.064,16.6),"68676c")
		for j in 9:
			floor_trim(v(d*(2.05+j*1.45),.091,5.5),1.384,.124,"e5b64d" if j%4 else "c69e49")
		for x in [1.79,9.98]:
			var pole:=v(x*d,.079,5.09)
			c._cyl(pole+U*.486,.154,.98,"d19c33")
			c._cyl(pole+U*.944,.177,.093,INK)
			c._cyl(pole+U*.206,.185,.11,INK)
			c._round_solid(pole+U*.49,.18,.986)
		for i in 4:
			floor_trim(v(d*(2.35+.08*sin(i)),.06,6.57+i*1.44),.106 if i>1 else .078,1.151,"bab4a0")
	for i in 7:
		floor_trim(v(0,.061,6.48+i*.813),3.04,.341,"c4bfa5" if i%2 else "cdc5b2")
	for i in 9:
		floor_trim(v(-12.15+.559*i,.06,13.3+sin(i)*.12),.62,.052,"3d3e46",-.29*cos(i))
	# Service covers, gutter, patch and two discarded flyers.
	floor_trim(v(8.43,.057,13.22),3.571,2.11,"595762",-.072)
	floor_trim(v(12.9,.061,13.371),1.148,.72,DARK)
	for i in 9:
		floor_trim(v(12.38+i*.129,.067,13.371),.061,.72,"82818b")
	for p in [v(-3.1,.064,8.73),v(12.52,.068,13.668)]:
		floor_trim(p,.187,.29,"ecdbb4",.38)
		floor_trim(p+U*.005,.152,.037,RED,.38)
	c._palm(v(-16.12,0,2.97),7.3,-.43,.90)
	c._bloomtree(v(15.88,0,.87),6.96,false)
	c._lamp(v(15.94,0,11.57),1,false)
	c._planter(v(15.59,0,6.21))
	refuse(v(-2.69,.078,4.41),"396e77")
	refuse(v(12.88,.08,4.03),"635f56")
	post()

func post():
	var p:=v(-15.41,.05,11.06)
	c._solid(p+U*.234,v(2.79,.48,1.12))
	facade(p+U*.234,v(2.79,.48,1.12),CAP)
	for x in [-.77,.77]:
		facade(p+v(x,3.81,0),v(.244,7.08,.32),SEA,0.,true,"steel")
		facade(p+v(x,.706,0),v(.329,.462,.386),"a77e59")
	facade(p+U*5.07,v(3.54,3.11,.48),SEA,0.,true)
	facade(p+U*6.34,v(3.81,1.02,.72),RED,0.,true)
	facade(p+U*4.04,v(3.17,.792,.65),MILK)
	for sign in [-1.,1.]:
		var yaw:=0. if sign>0 else PI
		c._sign(p+v(0,6.34,sign*.381),"LIQUOR",.928,"fff6c6",yaw)
		c._sign(p+v(0,5.17,sign*.261),"CITRUS",.646,MILK,yaw)
		c._sign(p+v(0,4.04,sign*.343),"ICE  •  LOTTO  •  ATM",.286,SEA,yaw)
		for d in [-1.,1.]:
			facade(p+v(1.61*d,5.15,sign*.253),v(.058,1.124,.039),"71ffda",0.,false,"light")
		for j in 12:
			c._emit("s",p+v((j-5.5)*.313,6.825,sign*.366),v(.092,.094,.094),"ffbe35",Basis.IDENTITY,"light")
	c._anchor(p+U*6.92)
	fruit(p+U*7.53,1.02)

func fruit(p:Vector3,sc:float):
	c._emit("round",p,v(1.73,.167,1.73)*sc,RED,Basis(X,Q))
	c._emit("round",p+Z*.108*sc,v(1.57,.063,1.57)*sc,SUN,Basis(X,Q),"light")
	c._emit("round",p+Z*.157*sc,v(1.39,.061,1.39)*sc,FLAME,Basis(X,Q))
	for i in 7:
		var dir:=Basis(Z,TAU*i/7.).x
		c._beam(p+Z*.197*sc,p+Z*.197*sc+dir*.7*sc,.041*sc,MILK,"c","light")
	c._sphere(p+v(.443,.842,0)*sc,v(.963,.36,.23)*sc,"468542",Basis(Z,.465))

func envelope():
	r.wall(v(-11.2,2.3,-4.),v(.284,4.6,14.26),WALL,"plaster")
	r.wall(v(11.2,2.3,-4.),v(.284,4.6,14.26),WALL,"plaster")
	r.wall(v(-2.345,2.3,-11),v(17.71,4.6,.285),CAP,"plaster")
	r.wall(v(9.955,2.3,-11),v(2.49,4.6,.285),CAP,"plaster")
	r.wall(v(7.61,3.74,-11),v(2.2,1.72,.285),CAP,"plaster")
	r.door(v(7.61,0,-11),2.2,2.88,MINT,PI,false)
	r.door(v(0,0,3),2.36,2.92,"444555",0.,true)
	r.wall(v(0,3.76,3),v(2.36,1.68,.291),WALL,"plaster")
	for d in [-1.,1.]:
		r.wall(v(d*6.19,.233,3),v(10.02,.466,.28),TILE,"tile")
		r.wall(v(d*6.19,3.839,3),v(10.02,1.522,.28),WALL,"plaster")
		r.wall(v(d*10.746,1.772,3),v(.908,2.612,.28),WALL,"plaster")
		for j in 3:
			var x:float=d*(2.708+j*3.04)
			r.window(v(x,1.772,3),3.04,2.612,0.,"383d46")
			facade(v(x,2.296,3.068),v(3.04,.034,.14),SEA)
		facade(v(d*6.19,.451,3.155),v(10.02,.115,.14),CAP)
	r.slab(v(0,4.592,-4.),v(22.93,.274,14.52),"b29984","plaster")
	for d in [-1.,1.]:
		facade(v(11.286*d,4.86,-4.),v(.314,.47,14.58),WALL,0.,true)
		facade(v(0,4.86,-4.+7.132*d),v(22.9,.47,.301),WALL,0.,true)
		facade(v(d*11.31,5.109,-4),v(.409,.085,14.68),"b9b8a3")
		facade(v(0,5.109,-4.+7.15*d),v(22.96,.085,.416),"b9b8a3")
		c._anchor(v(d*11.15,5.16,3.25))
		c._anchor(v(d*11.15,5.16,-11.11))
		for j in 3:
			facade(v(d*11.36,3.354+.273*j,-4.),v(.064,.265,14.2),[RED,SUN,SEA][j])
		facade(v(d*11.36,.421,-4.),v(.059,.85,14.2),TILE,0.,false,"tile")
		for k in 7:
			var h:=.35+absf(cos(k*3.3))*.53
			facade(v(d*11.354,3.2-h*.5,-10.2+k*1.79),v(.038,h,.027+.04*sin(k)*sin(k)),"c2a476")
		# Sun-faded hand-lettered delivery wall.
		facade(v(11.348*d,1.997,-3.44),v(.044,1.713,8.314),"f5d298")
		c._sign(v(11.417*d,2.36,-3.44),"ICE  COLD  DRINKS",.702,"a54535",d*Q)
		c._sign(v(11.417*d,1.523,-3.44),"AT  THE  CORNER    •    SINCE   1978",.36,SEA,d*Q)
	for p in [v(-6.27,5.15,-8.77),v(2.96,5.15,-5.68)]:
		facade(p,v(2.91,.87,1.788),"baa997",0.,true,"steel")
		for j in 4:
			facade(p+v(0,j*.113-.17,.916),v(2.64,.039,.08),DARK)
		for d in [-1.,1.]:
			c._cyl(p+v(.65*d,.485,0),1.137,.145,DARK)
			c._cyl(p+v(.65*d,.58,0),.406,.089,METAL)
		c._anchor(p+U*.596)

func shopfront():
	# Deep aluminum valance, striped fascia and fluorescent underside.
	facade(v(0,3.34,3.98),v(23.66,.218,2.12),CAP,0.,true)
	for i in 3:
		facade(v(0,3.3+.174*i,5.045),v(23.66,.179,.135),[RED,SUN,MINT][i])
	facade(v(0,3.244,5.13),v(23.72,.038,.122),"ff935b",0.,false,"light")
	for x in [-10.793,10.793]:
		facade(v(x,1.629,4.61),v(.313,3.268,.313),WALL,0.,true)
		facade(v(x,.65,4.61),v(.469,1.172,.465),RED,0.,false,"brick")
		facade(v(x,1.27,4.61),v(.533,.115,.521),MILK)
	for x in [-9.,-4.5,0.,4.5,9.]:
		facade(v(x,3.198,4.27),v(1.988,.071,.179),"ffe69d",0.,false,"light")
		r.light(v(x,3.031,4.27),"ffcf83",1.41,4.93)
	# Retro panel stands proud of the canopy.
	facade(v(0,4.64,4.29),v(18.91,1.966,.346),SEA,0.,true)
	for d in [-1.,1.]:
		facade(v(0,4.64+.92*d,4.48),v(18.79,.061,.072),"54dcba",0.,false,"light")
		for i in 4:
			facade(v(d*(9.94+.42*i),4.45,3.33),v(.25,1.41,.28),[MINT,SEA,SUN,RED][i])
	fruit(v(-8.31,4.65,4.557),.846)
	c._sign(v(-5.57,4.7,4.486),"CITRUS",1.109,"ffed99")
	c._sign(v(-.789,4.65,4.49),"LIQUOR",1.527,"ff825a")
	c._sign(v(4.77,4.65,4.49),"&  MARKET",1.208,"fff4cc")
	for i in 4:
		facade(v(7.748+i*.372,4.67,4.485),v(.139,1.031,.054),[MINT,SUN,RED,FLAME][i])
	for i in 9:
		facade(v(-8.52+i*2.13,5.121,3.614),v(.071,.1,1.194),DARK)
	for i in 19:
		var x:=-11.1+i*1.23
		facade(v(x,3.494+sin(i)*.09,5.117),v(.043+.081*absf(cos(i*4.5)),.046,.009),"bea175")
	decal(v(-8.79,1.81,3.135),"LOTTO","PLAY  HERE",RED,SUN)
	decal(v(-5.768,1.32,3.135),"99¢","FOUNTAIN",MINT,IVORY)
	sunburst(v(8.777,1.697,3.169))
	tube(v(2.821,2.185,3.172),"O P E N",2.366,"fe4640")
	# The neon slice fills the narrow opening beside the entrance.
	var neon:=v(-2.721,2.26,3.197)
	c._emit("round",neon,v(1.212,.061,1.212),SEA,Basis(X,Q))
	for i in 18:
		var a:=Basis(Z,i*PI/9.).x
		var b:=Basis(Z,(i+1)*PI/9.).x
		var p:=neon+Z*.062
		c._beam(p+a*.514,p+b*.514,.05,"ff9354","c","warm")
		if i%3==0:c._beam(p+a*.068,p+a*.429,.046,"ffdb4f","c","warm")
	c._beam(neon+v(.067,.526,.064),neon+v(.522,.681,.064),.066,"95ff88","c","warm")
	c._beam(neon+v(.277,.489,.064),neon+v(.522,.681,.064),.066,"95ff88","c","warm")
	for d in [-1.,1.]:c._beam(neon+X*d*.224,neon+v(.224*d,.921,0),.024,INK)
	tube(v(5.846,2.13,3.164),"COLD BEER",2.62,"5efbea")
	# Insulated ice locker, hinged lid and hardware.
	var p:=v(-8.521,.699,4.06)
	facade(p,v(2.094,1.246,.893),"efe0bb",0.,true)
	facade(p+U*.629,v(2.121,.111,.943),"c4c3b9")
	for d in [-1.,1.]:
		var q:=p+v(.516*d,0,.46)
		facade(q,v(.901,.981,.036),METAL)
		facade(q+Z*.028,v(.816,.906,.021),"eae6cc")
		c._sign(q+Z*.061,"ICE",.465,"287993")
		facade(q+v(d*.284,-.29,.09),v(.197,.062,.098),DARK)
	c._sign(v(0,3.099,3.187),"7 1 4",.203,DARK)

func decal(p:Vector3,headline:String,line:String,bg:String,ink:String):
	facade(p,v(1.744,1.13,.04),IVORY)
	facade(p+Z*.025,v(1.679,1.071,.023),bg)
	c._sign(p+v(0,.142,.061),headline,.493,ink)
	c._sign(p+v(0,-.276,.061),line,.186,ink)

func tube(p:Vector3,title:String,w:float,col:String):
	facade(p,v(w,.874,.074),INK)
	for d in [-1.,1.]:
		facade(p+v(0,.356*d,.053),v(w-.19,.039,.081),col,0.,false,"warm")
		facade(p+v((w*.5-.089)*d,0,.053),v(.034,.724,.081),col,0.,false,"warm")
		c._beam(p+X*d*w*.34,p+v(d*w*.34,3.121-p.y,0),.019,DARK)
	c._sign(p+Z*.073,title,.475,col)
	r.light(p+Z*.269,col,.651,1.52)

func yard():
	paving(0,-13.,28.4,3.83,"afa294")
	facade(v(7.61,.043,-11.038),v(2.16,.037,.331),METAL,0.,false,"steel")
	for edge in [[-2.345,17.71],[9.955,2.49]]:
		facade(v(edge[0],.679,-11.17),v(edge[1],1.31,.082),"b3926b")
	for i in 5:
		var meter:=v(-10.+i*.64,2.1,-11.39)
		facade(meter,v(.445,.794,.257),"959386",0.,true,"steel")
		c._emit("c",meter-Z*.14,v(.367,.09,.367),DARK,Basis(X,Q))
		c._emit("c",meter-Z*.19,v(.287,.031,.287),"c3cbb3",Basis(X,Q))
		c._box(meter-Z*.213,v(.15,.061,.021),INK)
		c._box(meter+v(0,-.31,-.142),v(.223,.089,.019),SUN)
		c._beam(v(-10.+i*.64,.057,-11.314),v(-10.+i*.64,4.574,-11.314),.073,DARK)
	for j in 2:
		var p:=v(-4.79+j*3.6,.797,-12.35)
		facade(p,v(2.69,1.262,1.372),["3d624d","395b8d"][j],0.,true)
		for i in 2:
			facade(p+v(-.659+i*1.318,.701,0),v(1.275,.14,1.433),DARK,0.,true)
			for k in 4:
				facade(p+v(-1.207+i*1.311+k*.29,.804,0),v(.074,.088,1.36),INK)
		for d in [-1.,1.]:
			for f in [-1.,1.]:
				c._sphere(p+v(1.128*d,-.631,.457*f),v(.228,.228,.208),DARK)
		c._sign(p-Z*.708,["TRASH","RECYCLE"][j],.241,IVORY,PI)
	facade(v(7.61,3.17,-11.52),v(3.18,.157,1.047),DARK,0.,true)
	facade(v(7.61,3.052,-11.67),v(1.55,.104,.123),"ffde80",0.,false,"warm")
	r.light(v(7.61,2.851,-11.83),"ffdd99",1.49,4.57)
	c._sign(v(4.86,2.12,-11.19),"RECEIVING",.271,INK,PI)
	for i in 3:
		c._canopy(v(-15.47,.436,-8.2+i*1.28),v(1.78,.958,1.835),"638c47")
	c._solid(v(-15.47,.337,-6.92),v(1.385,.691,4.04))
	c._flowerbed(v(-16.67,.04,-6.919),.334,1.67,8)

func interior():
	r.box(v(0,.019,-4.),v(22.31,.032,13.922),"c4bcaa",false,0.,"tile")
	r.box(v(0,.041,2.112),v(2.18,.019,1.372),SEA,false,0.,"rug")
	# Dropped ceiling with a channel at the top of each freezer.
	r.box(v(0,3.715,-4.),v(22.13,.129,13.738),"d6cfbb",false,0.,"plaster")
	for i in 14:r.box(v(-10.33+i*1.595,3.646,-4.),v(.026,.027,13.79),"8f877d")
	for i in 10:r.box(v(0,3.646,-10.58+1.49*i),v(22.141,.027,.028),"ada899")
	for z in [-8.34,-4.327,.376]:
		for x in [-8.12,-2.85,2.86,8.12]:
			fluorescent(v(x,3.559,z),"fff5d8" if z>0 else "e8f5f3",2.68,1.613)
	for j in 7:
		cooler(v(-9.76+2.186*j,.04,-10.317),j)
	# One thin transparent panel spans all seven door faces.
	var pane:=MeshInstance3D.new()
	pane.mesh=c.meshes.b
	pane.material_override=r.glass
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.transform=c.frame*Transform3D(Basis.from_scale(v(15.30,2.11,.009)),v(-3.196,1.38,-9.552))
	pane.visibility_range_end=28.
	c.add_child(pane)
	for i in 4:
		gondola(v([-7.7,-3.82,2.75,5.89][i],.038,-3.83),i)
	for i in 2:
		loaves(v(-10.589,.039,-5.244+i*4.08),i)
	# Hand-lettered coupons clipped inside the front glass.
	for pair in [[-8.84,"TAKE ONE"],[-5.852,"FREE REFILLS"],[8.788,"2 / $3"]]:
		r.box(v(pair[0],1.346,2.868),v(1.471,.806,.028),MILK)
		r.label(v(pair[0],1.361,2.842),pair[1],.22,RED,PI)

func cooler(p:Vector3,k:int):
	# Inset blue freezer door with display stock behind a stainless frame.
	r.box(p+U*1.347,v(2.159,2.694,.923),DARK,false,0.,"steel")
	c._solid(p+v(0,1.347,.16),v(2.173,2.694,1.277),false)
	# Sealed twin doors, inset gasket and ticket rails.
	for j in 4:
		var x:=-.711+(j%2)*1.439
		var y:=.337+2*.51*floori(j/2.)
		r.box(p+v(x,y,.784),v(.249,.089,.031),SUN)
		if j==1 or j==2:
			r.label(p+v(x,y,.807),["1.79","1.29","1.09","1.39","1.99","2.99","2.49"][k],.067,DARK)
	for d in [-1.,1.]:
		r.box(p+v(d*.987,1.341,.776),v(.069,2.094,.051),INK)
		r.box(p+v(0,1.34+d*1.021,.754),v(2.014,.045,.045),INK)
		r.box(p+v(d*.055,1.324,.764),v(.035,2.076,.043),INK)
	r.box(p+v(0,1.357,.477),v(1.992,2.089,.041),"365364",false,0.,"glass")
	r.box(p+v(0,2.593,.49),v(2.124,.335,.171),SEA if k%2 else RED)
	r.label(p+v(0,2.598,.583),["JUICE","ICED TEA","SODA","COLA","SPARKLING","LAGER","COLD BREW"][k],.213,IVORY)
	for side in [-1.,1.]:
		r.box(p+v(side*1.02,1.33,.625),v(.064,2.111,.235),METAL,false,0.,"steel")
		r.box(p+v(side*.966,1.33,.584),v(.042,1.954,.047),"a3ecfa",false,0.,"warm")
		r.box(p+v(side*.11,1.368,.811),v(.066,.608,.086),METAL,false,0.,"steel")
	r.box(p+v(0,1.342,.716),v(.054,2.128,.069),METAL,false,0.,"steel")
	for h in [.103,.176,.247]:
		r.box(p+v(0,h,.468),v(1.843,.037,.063),"796a64")
	for row in 4:
		var y:=.335+.51*row
		r.box(p+v(0,y,.616),v(2.059,.054,.276),METAL,false,0.,"steel")
		for j in 8:
			var col:String=SODA[(k*3+row+floori(j/4.))%7]
			if k==6 and row==2 and j>=5:continue
			var q:=p+v((j-3.5)*.231,y+.036,.604)
			r.cyl(q+U*.145,.165,.291,col)
			var hero:bool=k in [1,2,3] and row==2
			r.cyl(q+U*.17,.169,.124 if hero else .077,IVORY if j%4 else SUN)
			if hero:
				r.label(q+v(0,.17,.091),["TEA","POP","OC"][k-1],.062,INK)
				r.cyl(q+U*.231,.172,.021,RED if k==3 else SEA)
			if k!=2:
				r.cyl(q+U*.308,.078,.103,col)
				r.cyl(q+U*.365,.091,.025,SUN if k%2 else RED)
			else:r.cyl(q+U*.294,.17,.033,METAL)

func gondola(p:Vector3,k:int):
	r.box(p+U*.15,v(1.103,.274,4.427),DARK)
	c._solid(p+U*.911,v(1.104,1.824,4.43),false)
	r.box(p+U*.972,v(.157,1.674,4.409),"8d9092",false,0.,"steel")
	for d in [-1.,1.]:
		r.box(p+v(0,1.03,d*2.17),v(1.095,1.562,.087),SEA)
		r.box(p+v(0,1.25,d*2.23),v(.982,.829,.043),[RED,SUN,MINT,FLAME][k])
		r.label(p+v(0,1.39,d*2.263),["2 / $4","$1.99","2 / $5","99¢"][k],.227,IVORY if k!=1 else DARK,0. if d>0 else PI)
		r.label(p+v(0,1.117,d*2.263),["CHIPS","COOKIES","NOODLES","SODA"][k],.155,IVORY if k!=1 else DARK,0. if d>0 else PI)
		r.beam(p+v(0,2.574,1.16*d),p+v(0,3.65,1.16*d),.018,DARK)
	r.box(p+U*2.623,v(.143,.377,2.817),[RED,SEA,RED,SEA][k])
	for side in [-1.,1.]:
		r.label(p+v(side*.09,2.624,0),["01   SNACKS","02   BAKERY","03   PANTRY","04   DRINKS"][k],.267,IVORY,side*Q)
	for row in 5:
		var h:=.275+.382*row
		r.box(p+U*h,v(1.131,.044,4.426),"c9c5b7")
		if row==4:break
		for d in [-1.,1.]:
			for j in 12:
				var n:=k*13+j+row*7
				if n%31==11 or n%41==10:continue
				var col:String=STOCK[(k*6+row+floori(j/3.))%8]
				var q:=p+v(.331*d,h+.028,(j-5.5)*.342)
				if k==3:
					if row in [0,2] and j<9:
						r.cyl(q+U*.112,.192,.221,col)
						r.cyl(q+U*.245,.096,.083,col)
						r.cyl(q+U*.303,.107,.031,RED if j%3 else METAL)
						r.cyl(q+U*.128,.196,.093,MILK)
						continue
					r.cyl(q+U*.128,.247,.262,col)
					r.cyl(q+U*.264,.248,.027,METAL)
					r.cyl(q+U*.146,.251,.057,MILK)
				elif k==0:
					# Pinched chip bags. Each flavor travels in a short run.
					var shape:=Basis(X,.135*sin(n))
					r.piece("s",q+U*.145,v(.332,.334,.299),col,shape,"fabric")
					r.piece("b",q+U*.14,v(.107,.329,.266),col,shape,"fabric")
					r.piece("c",q+v(.163*d,.168,0),v(.121,.024,.121),SUN if j%2 else MILK,Basis(Z,Q),"plain")
				elif k==1:
					r.box(q+U*.071,v(.399,.134,.309),col,false,.027*cos(n))
					r.box(q+U*.208,v(.399,.137,.312),col,false,.047*sin(n))
					r.box(q+v(.206*d,.141,0),v(.03,.252,.083),MILK)
				else:
					var ht:=.219+absf(sin(n))*.098
					r.box(q+U*ht*.5,v(.398,ht,.304),col,false,.034*cos(n))
					r.box(q+v(.206*d,ht*.62,0),v(.02,.074,.209),MILK if n%3 else SUN)
				if j%3==1:
					r.box(q+v(.237*d,-.020,0),v(.035,.066,.155),"fff5b4")
				if k==2 and row==2 and j in [1,4,7,10] and d<0:
					r.label(q+v(-.219,.167,0),"RICE" if j<6 else "SOUP",.059,INK,-Q)
				if k==0 and row==2 and j in [1,4,7,10] and d>0:
					r.label(q+v(.182,.171,0),"OC",.053,INK,Q)
				if k==1 and j%4==1:
					r.box(q+v(.216*d,.217,0),v(.011,.053,.189),RED if row%2 else DARK)

func loaves(p:Vector3,k:int):
	r.box(p+U*1.14,v(.742,2.231,4.066),CAP,true,0.,"oak")
	for row in 4:
		r.box(p+v(.431,.202+row*.491,0),v(.478,.061,4.054),"b68252")
		for j in 10:
			var q:=p+v(.538,.247+row*.491,(j-4.5)*.361)
			if k:
				r.box(q+U*.174,v(.206,.352,.31),STOCK[(j+row)%8])
				r.box(q+v(.114,.187,0),v(.027,.158,.219),IVORY)
			else:
				r.ball(q+U*.173,v(.246,.28,.317),"c9873e")
				r.box(q+v(.112,.182,0),v(.054,.296,.098),RED)
	r.label(p+v(.391,2.11,0),"FRESH BREAD" if not k else "LOCAL COFFEE",.289,IVORY,Q)

func stock():
	doorway(5.39,11.17,8.27,-6.8,0.,3.66,"a38c76",2.139)
	r.box(v(5.39,1.837,-8.9),v(.142,3.674,4.213),WALL,true)
	r.label(v(8.26,3.16,-6.666),"STOCK   /   STAFF",.278,INK)
	# Uneven pallet heights leave sight of the wall paint and delivery
	# tickets, while a single collider covers each load.
	for j in 2:
		for i in 3:
			var origin:=v(10.171-j*3.99,.041,-9.981+i*1.112)
			var tier:int=[[3,1,2],[2,2,1]][j][i]
			var bottles:=i==1 or (j==1 and i==2)
			for side in [-1.,1.]:
				r.box(origin+v(.386*side,.059,0),v(.113,.121,.961),"846042",false,0.,"oak")
			for k in 5:
				r.box(origin+v(0,.138,.2*(k-2)),v(1.04,.042,.164),"ac7547",false,0.,"oak")
			var high:=.157+tier*.536+(.518 if bottles else .0)
			c._solid(origin+U*high*.5,v(1.057,high,1.068),false)
			for k in tier:
				var q:=origin+U*(.425+.536*k)
				var yaw:=.076*sin(k*3.37+j*4.132+i)
				var b:=Basis(U,yaw)
				r.box(q,v(.979,.532,.931),["bc8a5d","d6ae83","ba8459","c8a16c"][(i+k+j)%4],false,yaw,"plaster")
				for d in [-1.,1.]:
					r.box(q+b*v(.338*d,0,.468),v(.046,.532,.021),"967249",false,yaw)
					r.box(q+b*v(.338*d,.266,0),v(.046,.012,.946),"916346",false,yaw)
					r.box(q+b*v(.491*d,0,-.112),v(.019,.536,.051),"996344",false,yaw)
				r.box(q+b*v(0,.266,-.112),v(.996,.017,.059),"dbb17d",false,yaw)
				var side:=1. if j==1 else -1.
				var label_at:=q+b*v(.498*side,.006,.17)
				r.box(label_at,v(.022,.186,.331),IVORY,false,yaw)
				r.label(label_at+b.x*side*.014,["CHIPS","COLA","TEA"][i],.091,DARK,side*Q+yaw)
				for bar in 3:
					r.box(q+b*v(.498*side,-.152,.246-.045*bar),v(.018,.051,.02),INK,false,yaw)
			if bottles:
				tray(origin+U*(.16+tier*.536),i+j)
	# Staff notes, clock, delivery schedule and worn lower wall bumpers.
	var schedule:=v(10.979,2.508,-8.926)
	r.box(schedule,v(.123,.882,2.671),CAP)
	r.box(schedule-X*.069,v(.046,.803,2.554),DARK)
	r.label(schedule-X*.103+U*.19,"DELIVERIES    /    6 AM",.225,IVORY,-Q)
	r.label(schedule-X*.103-U*.145,"WED     •     CITRUS     •     FRI",.154,SUN,-Q)
	for k in 2:
		var sheet:=v(5.499,2.21,-8.474-k*.643)
		r.box(sheet,v(.031,.766,.555),IVORY)
		r.box(sheet+v(.019,.281,0),v(.03,.128,.473),RED if k else SEA)
		for j in 4:r.box(sheet+v(.034,.158-j*.103,0),v(.018,.032,.319+sin(j)*.113),INK)
		r.ball(sheet+v(.033,.33,0),v(.046,.058,.06),DARK)
	var clock:=v(5.496,2.366,-9.934)
	r.piece("c",clock,v(.617,.139,.617),SEA,Basis(Z,Q),"steel")
	r.piece("c",clock+X*.077,v(.523,.039,.523),MILK,Basis(Z,Q),"plain")
	r.beam(clock+X*.118,clock+v(.118,.089,.128),.028,INK)
	r.beam(clock+X*.118,clock+v(.118,-.193,.03),.022,INK)
	for j in 2:
		var x:=10.961-j*5.387
		r.box(v(x,.248,-8.882),v(.133,.439,3.908),"725a4e")
	for i in 19:
		var x:=7.778+.763*sin(i*3.378)
		var z:=-7.331-i*.184
		r.box(v(x,.038,z),v(.021+.013*(i%3),.004,.142+sin(i)*.106),"93846f",false,.275*sin(i*.473))
	# A receiving dolly against the stock wall.
	for side in [-1.,1.]:
		var p:=v(9.219+side*.23,.179,-10.31)
		r.ball(p,v(.14,.235,.235),DARK)
		r.beam(p,p+v(0,1.198,-.18),.052,RED)
	r.beam(v(8.989,1.377,-10.49),v(9.449,1.377,-10.49),.053,RED)
	r.box(v(9.219,.084,-10.045),v(.719,.075,.638),RED,true)
	r.light(v(8.2,3.257,-8.75),"ffeec5",1.2,5.5)

func tray(p:Vector3,k:int):
	# Open return crates. Bottles are grouped by color, with the occasional
	# empty slot and a filling line visible above the label.
	var tint:String=[MINT,RED,SEA,FLAME][k%4]
	r.box(p+U*.063,v(.971,.113,.921),tint)
	for d in [-1.,1.]:
		r.box(p+v(.466*d,.196,0),v(.047,.178,.922),tint)
		r.box(p+v(0,.162,.431*d),v(.963,.116,.051),tint)
		r.box(p+v(.493*d,.198,0),v(.016,.074,.368),MILK)
		r.box(p+v(.501*d,.198,0),v(.021,.053,.272),tint)
	for i in 4:
		for j in 3:
			if (i+j*3+k)%7==0:continue
			var q:=p+v((i-1.5)*.211,.107,(j-1)*.254)
			var col:String=["458040","94372a","a4602c","39424c"][k%4]
			r.cyl(q+U*.153,.187,.317,col)
			r.cyl(q+U*.229,.193,.102,MILK if i%2 else SUN)
			r.cyl(q+U*.349,.075,.1,col)
			r.cyl(q+U*.401,.091,.026,METAL)

func receiving():
	# Scuff guards, chipped stucco and wheel tracks across the rear apron.
	for row in [[5.212,2.331],[9.99,2.446]]:
		facade(v(row[0],.204,-11.227),v(row[1],.316,.056),"755f50")
		for i in 13:
			var y:=.251+.113*sin(i*2.4)
			var x:float=row[0]+(i-6)*.162
			c._box(v(x,y,-11.263),v(.036+.07*absf(sin(i)),.022+.046*absf(cos(i)),.018),"997953")
		for i in 5:
			var offset:=v(row[0]-.716+i*.326,.497+.154*cos(i),-11.223)
			c._box(offset,v(.148,.028,.021),"9f8056",Basis(Z,sin(i*.638)*.26))
			c._box(offset+v(.042,.026,0),v(.079,.031,.021),"a88965")
	for d in [-1.,1.]:
		var x:float=7.61+d*1.382
		facade(v(x,.779,-11.314),v(.186,1.437,.221),"454241")
		for i in 5:
			c._emit("b",v(x,.326+i*.239,-11.427),v(.181,.081,.021),"f6b848",Basis(Z,-.342))
		# The two hand-truck wheels follow a shallow arc into the back door.
		var prev:=v(7.611+d*.247,.063,-11.312)
		for i in range(1,10):
			var point:=v(7.611+d*.247+.278*(1.-cos(i*.373)),.063,-11.312-i*.317)
			var dir:=prev-point
			floor_trim((prev+point)*.5,.026+.011*sin(i*.653),dir.length()+.013,"958878" if i%4 else "9d8e7d",atan2(dir.x,dir.z))
			prev=point
	# Old timed deliveries board and vented services panel.
	facade(v(4.877,1.533,-11.263),v(1.317,.637,.124),RED)
	c._sign(v(4.877,1.538,-11.337),"6  AM  –  10  AM",.167,MILK,PI)
	facade(v(10.151,1.831,-11.257),v(.941,1.257,.219),DARK)
	for j in 7:
		c._box(v(10.151,1.451+j*.125,-11.383),v(.811,.042,.058),"8b8c80")
	# Loaded outdoor packing skid. Leave the whole strip along the wall
	# accessible from either end of the loading alley.
	var base:=v(2.311,.062,-11.898)
	c._solid(base+U*.541,v(1.949,1.082,1.131))
	for k in 3:
		r.box(base+v(.789*(k-1),.062,0),v(.113,.119,1.09),"684e37")
	for j in 6:r.box(base+v(0,.139,(j-2.5)*.184),v(1.973,.056,.131),"957545",false,0.,"oak")
	for k in 8:
		r.box(base+v(-.484,.181+k*.059,0),v(.956,.05,1.019),"ad895a" if k%2 else "c4986c",false,.118*sin(k))
	for d in [-1.,1.]:r.box(base+v(-.484+d*.326,.648,0),v(.058,.023,1.067),DARK)
	r.box(base+v(.469,.414,-.019),v(.908,.502,.923),"b68961",false,.058)
	tray(base+v(.469,.665,-.019),2)
	for j in 5:
		r.box(v(4.274+.116*j,.067,-12.014+.109*cos(j)),v(.193,.009,.241),"e2d2b8",false,j*.426)

func counter():
	# Long laminate checkout with a register, customer-facing LCD and scanner.
	var p:=v(6.49,.038,.578)
	r.box(p+U*.536,v(6.393,1.051,1.092),SEA,true)
	r.box(p+U*1.08,v(6.523,.094,1.18),"e6cda1",true)
	r.box(p+v(0,.94,-.546),v(6.35,.102,.045),SUN)
	r.box(p+v(0,.36,-.546),v(6.35,.051,.045),MINT)
	r.label(p+v(-1.371,.641,-.58),"CITRUS   /   MARKET",.321,IVORY,PI)
	var till:=p+v(-1.613,1.137,0)
	r.box(till+U*.067,v(.729,.132,.536),DARK)
	r.box(till+v(0,.215,.043),v(.096,.267,.064),DARK)
	r.box(till+U*.456,v(.643,.405,.085),INK)
	r.box(till+v(0,.459,-.051),v(.583,.34,.024),SEA)
	r.label(till+v(0,.464,-.069),"$  7.14",.146,"90fbd4",PI)
	r.box(till+v(-.721,.102,-.315),v(.265,.182,.259),INK)
	r.box(till+v(-.721,.193,-.315),v(.221,.024,.146),"76c49e")
	r.box(till+v(.754,.018,0),v(.339,.033,.373),DARK)
	r.box(till+v(.754,.036,0),v(.245,.022,.152),RED)
	for i in 4:
		for j in 5:
			var q:=p+v(.779+i*.368,1.162,.148-j*.104)
			r.box(q,v(.345,.059,.099),STOCK[(i*2+j)%8])
			r.box(q+U*.033,v(.14,.015,.072),IVORY)
	r.prop("mug",v(9.32,1.167,.748))
	r.box(v(7.873,1.63,2.524),v(4.63,2.755,.574),"765333",true,0.,"oak")
	for k in 4:
		var h:=.38+k*.631
		r.box(v(7.873,h,2.124),v(4.61,.074,.446),"b29478")
		for j in 16:
			var q:=v(5.798+j*.278,h+.041,2.11)
			var tint:String=["4a5f3b","9b632d","5a3936","7a5431"][(k+floori(j/4.))%4]
			r.cyl(q+U*.161,.212,.322,tint)
			r.cyl(q+U*.178,.221,.177,IVORY if j%2 else SUN)
			r.cyl(q+U*.396,.104,.161,tint)
			r.cyl(q+U*.492,.113,.045,RED)
	r.box(v(7.87,3.071,2.168),v(4.71,.253,.084),SEA)
	r.label(v(7.873,3.07,2.114),"HOUSE  SELECTION",.206,MILK,PI)
func survey():
	var entrance:=v(0,0,13.67)
	var chips:=v(-5.72,0,.416)
	var soda:=v(-3.131,0,.455)
	var coolers:=v(-5.72,0,-7.16)
	var cereal:=v(-.066,0,-8.531)
	var brands:=v(-5.247,0,-8.367)
	var till:=v(4.327,0,-.924)
	var ads:=v(8.782,0,-3.367)
	var cases:=v(8.046,0,-8.395)
	r.room("storefront",v(0,0,9.112),v(.42,2.68,2.31))
	r.room("snacks",chips,v(-6.33,1.43,-4.19))
	r.room("fountain",soda,v(-3.783,1.432,2.438))
	r.room("coolers",coolers,v(-3.,1.35,-10.))
	r.room("soda",brands,v(-5.317,1.342,-9.682))
	r.room("aisles",cereal,v(-1.76,1.21,-3.74))
	r.room("register",till,v(5.613,1.398,.744))
	r.room("community",ads,v(10.69,1.661,-3.745))
	r.room("stock",cases,v(10.13,1.08,-8.94))
	r.room("returns",v(8.706,0,-8.875),v(6.117,1.357,-8.576))
	r.room("delivery",v(7.61,0,-14.253),v(6.698,1.433,-11.128))
	r.room("loading",v(4.753,0,-13.652),v(2.543,.899,-11.912))
	r.route([entrance,v(0,0,9.112),v(0,0,2.94),v(0,0,.51),soda,chips,coolers,
		brands,v(-9.221,0,-8.25),v(-9.221,0,.31),v(-1.553,0,.31),v(-1.553,0,-8.371),cereal,
		v(4.327,0,-7.34),till,v(8.75,0,-.518),ads,v(8.27,0,-6.8),cases,
		v(8.706,0,-8.875),v(7.61,0,-9.987),v(7.61,0,-14.253),v(4.753,0,-13.652),v(-12.667,0,-14.26)])

	r.route([v(-13.53,0,12.718),v(-13.53,0,5.549),v(-9.6,0,5.549),
		v(-9.6,0,12.718),v(-2.82,0,12.718),v(-2.82,0,5.549),
		v(6.4,0,5.549),v(6.4,0,12.718),v(9.6,0,12.718),
		v(9.6,0,5.549),v(13.127,0,5.549),v(13.127,0,12.718)])

func board():
	var pinwall:=v(10.915,1.93,-3.74)
	r.box(pinwall,v(.19,1.672,2.808),"835339",true,0.,"oak")
	r.box(pinwall-X*.095,v(.026,1.557,2.696),"c0915c",false,0.,"fabric")
	# Vary stock, paper size, tilt and missing tabs on individual notices.
	var notes:=[
		[-.982,.372,.476,.521,.163,"MISSING\nBIKE","f8e1ad"],
		[-.289,.258,.661,.831,-.104,"CASTING\nLOT   41","c94538"],
		[.442,.432,.445,.434,.124,"PLANT\nSWAP","bece88"],
		[1.03,.221,.507,.727,-.198,"ROOM\nFOR RENT","e5dfce"],
		[-.951,-.317,.577,.667,-.136,"STUDENT\nSHOW","8ebdd5"],
		[-.221,-.432,.572,.384,.067,"PUP\nSITTING","efc659"],
		[.592,-.361,.834,.589,.113,"EDIT BAY\nHELP","faeac5"]]
	for i in notes.size():
		var data:Array=notes[i]
		var q:=pinwall+v(-.129-i*.006,data[1],data[0])
		var b:=Basis(X,data[4])
		var ink:String=IVORY if i==1 else INK
		r.piece("b",q,v(.012,data[3],data[2]),data[6],b,"plain")
		r.ball(q+b*v(-.023,data[3]*.389,0),v(.053,.055,.055),RED if i%3 else MINT)
		r.label(q+v(-.022,.052,0),data[5],.101 if i!=1 else .13,ink,-Q)
		c.get_child(-1).transform.basis=c.frame.basis*b*Basis(U,-Q)
		if i in [1,3,4,6]:
			for j in 7:
				if j in [2,5] and i!=4:continue
				var z:float=(j-3)*data[2]*.121
				r.piece("b",q+b*v(-.014,-.48*data[3],z),v(.025,.167,.049),IVORY,b,"plain")
				r.piece("b",q+b*v(-.032,-.498*data[3],z),v(.014,.086,.012),DARK,b,"plain")
		else:
			r.piece("b",q+b*v(-.018,-.288*data[3],0),v(.017,.024,.307),ink,b,"plain")
	# Small handbill on the stock-room return beside the cooler.
	var corner:=v(5.263,1.835,-8.424)
	r.box(corner,v(.053,1.685,1.252),RED)
	r.box(corner-X*.033,v(.061,1.554,1.14),SUN)
	r.label(corner+v(-.078,.507,0),"LOCAL",.201,INK,-Q)
	r.label(corner+v(-.078,-.512,0),"CITRUS",.231,SEA,-Q)
	r.piece("round",corner-X*.066,v(.644,.052,.644),MILK,Basis(Z,Q),"plain")
	r.piece("round",corner-X*.113,v(.553,.067,.553),FLAME,Basis(Z,Q),"plain")
	for i in 7:
		r.beam(corner-X*.155,corner-X*.155+Basis(X,i*TAU/7.).z*.278,.02,MILK)

func fountain():
	# The advertised 99-cent fountain. Flavored taps, tray, stacked cups,
	# and a small tub of paper straws at the far end.
	var p:=v(-3.243,.034,2.291)
	r.box(p+U*.529,v(2.437,1.065,.919),SEA,true)
	r.box(p+U*1.075,v(2.57,.066,.987),METAL)
	r.box(p+v(0,1.617,.196),v(1.644,1.096,.445),DARK,true,0.,"steel")
	r.box(p+v(0,2.142,-.041),v(1.671,.52,.843),RED,true)
	r.label(p+v(0,2.234,-.486),"CITRUS   SODA",.19,IVORY,PI)
	for i in 5:
		var x:=(i-2)*.311
		r.box(p+v(x,1.979,-.475),v(.293,.172,.035),SODA[i+1])
		r.box(p+v(x,1.763,-.29),v(.112,.248,.127),INK)
		r.box(p+v(x,1.621,-.233),v(.059,.214,.04),METAL,false,0.,"steel")
		r.box(p+v(x,1.143,-.309),v(.275,.047,.246),INK)
	for i in 5:
		r.cyl(p+v(-1.01,1.241+i*.036,.16),.182,.253,IVORY)
		r.cyl(p+v(-1.01,1.381+i*.036,.16),.201,.023,RED)
	r.cyl(p+v(.999,1.219,.081),.196,.226,RED)
	for i in 7:
		r.beam(p+v(.999,1.27,.081),p+v(.999+.114*cos(i),1.545+sin(i)*.023,.081+.097*sin(i)),.021,IVORY)
	var atm:=v(-5.839,.038,2.361)
	r.box(atm+U*1.036,v(1.347,2.013,.847),DARK,true,0.,"steel")
	r.box(atm+v(0,1.898,-.444),v(1.203,.373,.064),SEA)
	r.label(atm+v(0,1.926,-.487),"A T M",.242,IVORY,PI)
	r.box(atm+v(0,1.415,-.449),v(.751,.411,.094),"70cabe",false,0.,"warm")
	r.label(atm+v(0,1.439,-.516),"WELCOME",.113,DARK,PI)
	r.box(atm+v(0,1.027,-.566),v(.926,.094,.342),METAL)
	for j in 3:
		for i in 4:
			r.box(atm+v(-.073+i*.063,1.079,-.513-j*.073),v(.051,.027,.057),INK if i!=3 else RED)
	r.box(atm+v(0,.741,-.445),v(.492,.094,.099),INK)

func impulse():
	# Local candy tubs, paper-wrapped caramels and candy bars in a display.
	var p:=v(6.448,1.171,.632)
	for i in 3:
		var q:=p+v(-.539+i*.323,0,.129-.061*i)
		r.cyl(q+U*.179,.276,.348,"94542e" if i%2 else "d69940")
		r.cyl(q+U*.193,.282,.145,MILK)
		r.cyl(q+U*.377,.311,.061,RED if i%2 else MINT)
		r.label(q+v(0,.193,-.143),["SOUR","CANDY","BITES"][i],.056,INK,PI)
		for j in 6:
			r.ball(q+Basis(U,j*PI/3.).z*.125+U*.083,v(.057,.057,.058),SODA[(j+i)%7])
	var bin_:=p+v(2.443,0,-.094)
	r.box(bin_+U*.088,v(.879,.167,.597),RED,false,-.091)
	r.box(bin_+U*.296+Z*.266,v(.875,.432,.056),RED,false,-.091)
	r.label(bin_+U*.398+Z*.167,"2 FOR $1",.131,MILK,PI-.09)
	for i in 5:
		var q:=bin_+v((i-2)*.15,.252,-.077)
		r.piece("b",q,v(.112,.243,.129),SODA[i],Basis(X,.373),"plain")
		r.box(q-Z*.081,v(.097,.041,.034),IVORY)
	r.box(p+v(-1.189,.151,.191),v(.124,.29,.075),INK)
	r.box(p+v(-1.189,.319,.191),v(.457,.184,.043),MILK)
	r.label(p+v(-1.189,.312,.166),"WE CARD",.074,RED,PI)
	# Every register needs a slip printer, loose receipt and a barcode scanner.
	r.box(p+v(-2.614,.119,.126),v(.232,.241,.298),DARK)
	r.box(p+v(-2.613,.241,.187),v(.168,.033,.083),INK)
	r.piece("b",p+v(-2.613,.353,.215),v(.146,.198,.015),IVORY,Basis(X,.267),"plain")

func weather():
	# Chipped grout and scuffing where hand trucks turn under the canopy.
	for d in [-1.,1.]:
		for i in 16:
			var x:float=d*(1.449+i*.61)
			var height:=.055+sin(i*3.21)*.024
			facade(v(x,.101+absf(sin(i*.917))*.089,3.151),v(.075+.176*absf(cos(i)),height,.021),"746e66" if i%3 else "859285")
		for i in 18:
			facade(v(d*11.418,.139+sin(i)*.054,-10.3+i*.719),v(.024,.12+.086*cos(i*.742),.41),"526c63")
		for x in [1.79,9.98]:
			facade(v(d*x,.54,5.166),v(.063,.157,.008),"967744")
	for i in 5:
		floor_trim(v(10.44+i*.226,.089,3.932+sin(i)*.016),.241,.021,"89756a",sin(i*.591)*.174)
	for i in 3:
		floor_trim(v(-9.256,.091,4.58+i*.172),.917,.029,"a18d7a",-.036)

func sunburst(p:Vector3):
	# Hand-cut window advertisement for the house orange soda.
	facade(p,v(2.031,2.072,.035),IVORY)
	facade(p+Z*.021,v(1.971,2.014,.033),RED)
	facade(p+Z*.046,v(1.853,1.917,.022),SUN)
	for i in 16:
		var b:=Basis(Z,i*PI/8.)
		c._box(p+b.x*.56+Z*.065,v(.314,.047,.014),"ef8b32",b)
	c._emit("round",p+Z*.092,v(1.187,.06,1.187),FLAME,Basis(X,Q))
	c._emit("round",p+Z*.129,v(1.059,.035,1.059),"ff952e",Basis(X,Q))
	for d in [-1.,1.]:
		c._box(p+v(.198*d,.121,.166),v(.355,.194,.024),INK)
		c._box(p+v(.247*d,.154,.186),v(.072,.059,.027),WHITE_TONE,Basis(Z,.634))
	c._box(p+v(0,.153,.157),v(.835,.063,.042),INK)
	for i in 9:
		var a:=PI*(1.162+i*.077)
		var b:=PI*(1.162+(i+1)*.077)
		c._beam(p+v(cos(a)*.325,sin(a)*.319,.177),p+v(cos(b)*.325,sin(b)*.319,.177),.052,IVORY)
	c._sphere(p+v(.265,.478,.168),v(.44,.181,.076),"3b993e",Basis(Z,.326))
	c._sign(p+v(0,.803,.096),"CITRUS   SODA",.236,SEA)
	c._sign(p+v(0,-.781,.096),"2   FOR   $3",.325,SEA)
	# Faded splashback and windblown fliers at the sidewalk edge.
	for i in 12:
		var q:=v(2.183+.699*i,.121+absf(sin(i))*.037,3.176)
		c._box(q,v(.124+.136*absf(cos(i)),.027+.033*absf(cos(i)),.013),"9e8e78")
	for q in [v(-6.808,.092,3.458),v(6.67,.092,3.372),v(10.34,.092,4.975)]:
		floor_trim(q,.162,.224,IVORY,.438)
		floor_trim(q+v(.019,.006,.024),.109,.037,RED,.438)
	var can:=v(13.203,.154,3.657)
	r.piece("c",can,v(.141,.221,.141),RED,Basis(Z,Q),"steel")
	r.piece("c",can+X*.113,v(.146,.019,.146),METAL,Basis(Z,Q),"steel")

const WHITE_TONE:="fff6d2"
