extends RefCounted
## Compact prop library. A piece is one authored collision envelope and several
## small shapes in the owning address's MultiMeshes, never a tree of subnodes.
const U:=Vector3.UP
const F:=Vector3.BACK
const X:=Vector3.RIGHT
const PAPER:="ffefd2"
const LEGS:="583b36"
const BLACK:="252237"
const BRASS:="d9a45b"
const COLORS:=["d76143","40676c","d19545","efe1bd","935062","435e98","668769"]
var r
var at:Vector3
var yaw:float
var b:Basis
var tone:String
var trim:String
var alt:String
var dark:String
var variant:int
static func make(room,type:String,pos:Vector3,angle:float,tint:String,accent:String):
	var kit=new()
	kit.r=room
	kit.at=pos
	kit.yaw=angle
	kit.b=Basis(U,angle)
	kit.tone=tint
	kit.trim=accent
	kit.dark=Color(tint).darkened(.34).to_html(false)
	kit.alt=Color(tint).lightened(.18).to_html(false)
	kit.variant=absi(hash(room.site.id+str(room.serial)))%810
	kit.build(type)

func v(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)
func p(x:float,y:float,z:float)->Vector3:return at+b*Vector3(x,y,z)
func wood(x,y,z,w,h,d,col,material:="oak"):
	r.box(p(x,y,z),v(w,h,d),col,false,yaw,material)
func slant(point:Vector3,size:Vector3,col:String,pitch:float,lean:=0.,mat:="fabric"):
	r.piece("b",at+b*point,size,col,b*Basis.from_euler(v(pitch,0,lean)),mat)
func round_at(x,y,z,d,h,col):
	r.cyl(p(x,y,z),d,h,col)
func arc(x,y,z,w,h,d,col):
	r.piece("s",p(x,y,z),v(w,h,d),col,b,"fabric")
func block(w:float,h:float,d:float):
	r.contact(at,w,d,b)
	r.c._slope(p(0,h*.5,0),v(w,h,d),b)
func feet(w,h,d,bar:=.054,color:=LEGS):
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			wood(w*.5*x,h*.5,d*.5*z,bar,h,bar,color)
func build(type:String):
	match type:
		"sofa":
			block(2.42,.84,.92)
			feet(2.18,.18,.68,.084)
			wood(0,.238,0,2.42,.23,.895,dark,"fabric")
			wood(0,.338,.429,2.32,.019,.028,alt)
			for i in 3:
				var x:=float(i-1)*.683
				wood(x,.405,.058,.671,.151,.743,tone,"fabric")
				wood(x,.451,.43,.648,.014,.012,alt)
				slant(v(x,.68,-.303),v(.668,.66,.248),alt,-.13)
				for j in [-1.,1.]:arc(x+.133*j,.718,-.173,.036,.037,.018,dark)
			for d in [-1.,1.]:
				wood(d*1.128,.478,0,.189,.43,.958,tone,"fabric")
				wood(d*1.128,.691,0,.197,.049,.947,alt,"fabric")
				slant(v(.808*d,.663,-.021),v(.414,.38,.155),trim if d<0 else COLORS[variant%7],-.27,-d*.27)
			if variant%3==0:
				wood(-.57,1.025,-.304,.54,.022,.34,trim,"rug")
				slant(v(-.57,.869,-.135),v(.54,.343,.029),trim,-.13)
		"chair":
			block(.61,.92,.64)
			feet(.484,.44,.465,.046)
			wood(0,.448,0,.64,.085,.606,tone,"fabric")
			for d in [-1.,1.]:
				wood(d*.266,.7,-.257,.046,.549,.058,dark)
			slant(v(0,.865,-.267),v(.61,.267,.074),trim,-.12)
			wood(0,.274,-.239,.527,.041,.053,dark)
		"desk","table":
			var desk:=type=="desk"
			var w:=1.65 if desk else 1.85
			var d:=.78 if desk else .87
			block(w,.78,d)
			feet(w-.18,.722,d-.18,.061,dark)
			wood(0,.697,0,w-.15,.112,d-.167,dark)
			wood(0,.748,0,w,.065,d,tone)
			wood(0,.745,d*.5,w-.044,.018,.012,trim)
			if desk:
				wood(-.503,.39,0,.47,.565,.616,tone)
				for i in 3:
					wood(-.503,.208+i*.182,.321,.43,.163,.041,alt)
					wood(-.503,.246+i*.182,.357,.133,.022,.024,BRASS,"steel")
		"shelf","cabinet":
			var books:=type=="shelf"
			var w:=1.44 if books else 1.22
			var d:=.43 if books else .57
			block(w,2.07,d)
			wood(0,1.043,-d*.45,w,2.,.052,dark)
			for side in [-1.,1.]:
				wood(side*(w*.5-.034),1.035,0,.068,2.07,d,tone)
			wood(0,.076,0,w,.15,d,dark)
			wood(0,2.031,0,w+.06,.078,d+.035,alt)
			if books:
				for j in 5:
					var y:=.161+j*.375
					wood(0,y,0,w,.036,d,tone)
					if (j+variant)%4==0:
						for u in [-.31,.31]:
							wood(u,y+.157,0,.535,.273,.358,trim,"fabric")
							wood(u,y+.18,.184,.216,.075,.008,PAPER)
							wood(u,y+.18,.192,.124,.028,.013,BLACK)
					else:
						var x:=-.57
						for i in 12:
							var k:=variant+i*41+j*93
							var book_h:=.201+float(k%13)*.0106
							var book_w:=.052+float(k%7)*.008
							wood(x,y+.018+book_h*.5,.038,book_w,book_h,.246,COLORS[k%7])
							if k%3==0:wood(x,y+.079,.162,book_w,.016,.012,PAPER)
							x+=book_w+.012
						slant(v(x+.054,y+.156,.031),v(.072,.28,.236),trim,-.006,-.23,"oak")
			else:
				for side in [-1.,1.]:
					wood(side*.269,1.08,.228,.526,1.83,.086,tone)
					wood(side*.269,1.13,.28,.439,1.54,.012,alt)
					wood(side*.066,1.09,.311,.024,.302,.046,BRASS,"steel")
		"bed":
			block(1.68,.593,2.21)
			feet(1.47,.23,1.89,.115)
			wood(0,.27,0,1.677,.215,2.21,dark)
			wood(0,.506,.03,1.632,.288,2.111,PAPER,"fabric")
			wood(0,.735,-1.065,1.701,.97,.123,tone)
			for j in 6:
				wood((j-2.5)*.251,.899,-.99,.229,.456,.051,alt)
			wood(0,.654,.376,1.701,.152,1.46,tone,"fabric")
			wood(0,.74,-.247,1.712,.064,.261,trim,"fabric")
			wood(0,.569,1.098,1.706,.26,.072,tone,"fabric")
			for i in 3:wood(0,.737,.726+i*.069,1.708,.018,.024,trim,"fabric")
			for d in [-1.,1.]:
				slant(v(d*.402,.785,-.684),v(.714,.192,.43),trim,.247,d*.055)
				arc(d*.402,.824,-.655,.7,.144,.426,trim)
		"fridge":
			block(.88,2.,.76)
			wood(0,1.,-.045,.879,1.969,.652,dark,"steel")
			for f in [[.717,1.34],[1.689,.543]]:
				wood(0,f[0],.33,.867,f[1],.098,tone,"steel")
				wood(-.36,f[0],.412,.036,f[1]*.52,.058,trim,"steel")
			for j in 3:
				var x:=.17-j*.125
				wood(x,1.25+j*.213,.39,.123,.131,.011,COLORS[(variant+j)%7])
				arc(x,1.287+j*.213,.405,.052,.052,.022,"ffdb64")
		"counter","sink":
			var sink:=type=="sink"
			var w:=1.12 if sink else 1.6
			block(w,.94,.65)
			wood(0,.45,-.02,w-.014,.855,.589,tone)
			wood(0,.897,0,w,.086,.678,trim,"tile")
			wood(0,.059,-.039,w-.078,.092,.533,dark)
			for d in [-1.,1.]:
				wood(d*w*.245,.465,.286,w*.473,.741,.048,alt)
				wood(d*w*.245,.469,.315,w*.4,.61,.01,tone)
				wood(d*.079,.604,.35,.026,.189,.034,BRASS,"steel")
			if sink:
				wood(0,.947,0,.793,.018,.452,"96afb2","steel")
				wood(0,.96,.013,.672,.012,.369,"4b5860","steel")
				round_at(0,1.067,-.24,.056,.252,"b1c1c1")
				wood(0,1.177,-.14,.048,.044,.24,"b4cad0","steel")
				round_at(0,1.14,-.026,.043,.081,"bacdd1")
		"toilet":
			block(.53,.865,.78)
			arc(0,.259,.087,.457,.437,.602,tone)
			arc(0,.435,.073,.51,.116,.631,trim)
			arc(0,.481,.086,.345,.052,.457,"667587")
			wood(0,.647,-.267,.477,.432,.23,tone)
			wood(0,.878,-.267,.495,.051,.25,trim)
			round_at(0,.91,-.26,.064,.018,"a3a8b4")
		"tv":
			block(1.85,.57,.47)
			wood(0,.315,0,1.84,.46,.49,tone)
			wood(0,.545,0,1.858,.039,.521,alt)
			wood(0,.323,.249,.815,.33,.015,BLACK)
			wood(0,.331,.266,.621,.068,.055,"656473","steel")
			for d in [-1.,1.]:wood(d*.516,.611,0,.059,.11,.193,BLACK)
			wood(0,1.08,.021,1.51,.872,.073,BLACK)
			wood(0,1.08,.062,1.444,.803,.013,"243b57","glass")
			wood(0,.739,.08,1.22,.017,.011,trim,"warm")
			for i in 9:wood((i-4)*.124,1.102,.074,.111,.031+.233*absf(sin(i*1.1)),.015,COLORS[(i+variant)%7],"warm")
		"plant":
			block(.376,.48,.376)
			round_at(0,.247,0,.398,.416,tone)
			round_at(0,.468,0,.455,.091,alt)
			round_at(0,.519,0,.38,.021,"493330")
			for j in 12:
				var a:=j*2.4+variant
				var h:=.354+.339*absf(sin(a))
				var q:=b*Basis(U,a)*Basis(X,.16+j*.072)
				r.piece("s",at+U*.504+q.y*h*.45,v(.145,h,.074),["347757","84ad42","418448","7eaf67"][j%4],q,"plain")
		"lamp":
			block(.235,1.54,.235)
			round_at(0,.07,0,.39,.067,dark)
			round_at(0,.76,0,.038,1.39,tone)
			round_at(0,1.45,0,.431,.336,trim)
			for y in [1.27,1.622]:round_at(0,y,0,.442,.021,tone)
			arc(0,1.285,0,.138,.125,.138,"fff1ba")
			r.light(p(0,1.319,.012),"ffba73",.77,2.85)
		"rug":
			wood(0,.054,0,2.7,.012,1.85,tone,"rug")
			for d in [-1.,1.]:
				for x in [1.13,1.22]:wood(d*x,.063,0,.037,.004,1.806,trim,"rug")
				wood(0,.063,d*.825,2.486,.004,.037,trim,"rug")
			for j in 5:
				r.box(p((j-2)*.418,.064,0),v(.246,.006,.246),trim,false,yaw+PI*.25,"rug")
		"art":
			wood(0,0,0,1.52,.98,.064,dark)
			wood(0,0,.038,1.438,.905,.019,PAPER)
			wood(0,0,.052,1.311,.791,.016,tone,"fabric")
			arc(.27,.106,.07,.286,.287,.018,trim)
			for j in 4:
				slant(v(-.25+j*.185,-.15,.079+j*.009),v(.392,.241,.009),COLORS[(j+variant)%7],0.,.33-j*.111)
		"book":
			wood(0,.022,0,.219,.039,.296,tone)
			wood(0,.023,.011,.206,.025,.298,PAPER)
			wood(-.054,.048,0,.037,.014,.247,trim)
		"mug":
			round_at(0,.067,0,.104,.129,tone)
			round_at(0,.134,0,.084,.008,"513326")
			arc(.061,.071,0,.079,.072,.026,trim)
		_:push_error("Unknown furniture: "+type)
