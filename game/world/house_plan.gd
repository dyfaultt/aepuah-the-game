extends RefCounted
## Native lot coordinates. Apertures use absolute X on the facade and Z on returns.
## Envelope footprints stay in the outdoor grid. Only wall strips, lintels,
## window panes and furniture occupy the physical room.
const Y:=Vector3.UP
const Z:=Vector3.BACK
const X:=Vector3.RIGHT
const D:=.18
var c
var r
var h:float
var paint:String
var trim:String
var plaster:String
var cladding:bool
var ceiling:float

func _init(campus,site:String,lo:Vector3,hi:Vector3,exterior:String,lining:String,base:String,boards:=false):
	c=campus
	r=c.rooms
	h=hi.y
	ceiling=h-.13
	paint=exterior
	plaster=lining
	trim=base
	cladding=boards
	r.begin(site,lo,hi)

func ceiling_panel(x0:float,x1:float,z0:float,z1:float,tone:String):
	# Keep the original mesh silhouette and perimeter anchors while leaving headroom.
	var p:=Vector3((x0+x1)*.5,0.,(z0+z1)*.5)
	var size:=Vector3(x1-x0,h,z1-z0)
	c._footprint(p+Y*h*.5,size)
	r.slab(p+Y*(h-.065),Vector3(size.x,.13,size.z),tone,"plaster")
	for side in [-1.,1.]:
		for i in ceili(size.x/4.6):
			c._anchor(p+Vector3(side*(size.x*.5-i*4.6),h-.02,side*size.z*.5))
		for i in ceili(size.z/4.6):
			c._anchor(p+Vector3(side*size.x*.5,h-.02,side*(size.z*.5-i*4.6)))

func floor_panel(x0:float,x1:float,z0:float,z1:float,tone:String,kind:="oak"):
	r.box(Vector3((x0+x1)*.5,.018,(z0+z1)*.5),Vector3(x1-x0,.032,z1-z0),tone,false,0.,kind)

func _strip(p:Vector3,axis:Vector3,normal:Vector3,a:float,b:float,y0:float,y1:float,inside:String):
	if b-a<=.001 or y1-y0<=.001:return
	var point:=p+axis*((a+b)*.5)+Y*((y0+y1)*.5)
	var span:=axis*(b-a)
	r.wall(point,span+normal.abs()*D+Y*(y1-y0),paint,"plaster")
	r.box(point-normal*(D*.5+.006),span+Y*(y1-y0)+normal.abs()*.018,inside,false,0.,"plaster")
	if y0==0.:
		r.box(p+axis*((a+b)*.5)+Y*.114-normal*(D*.5+.032),span+Y*.172+normal.abs()*.054,trim,false,0.,"wood")
	if y1==h:
		r.box(p+axis*((a+b)*.5)+Y*(ceiling-.044)-normal*(D*.5+.035),span+Y*.092+normal.abs()*.067,trim,false,0.,"wood")
	if cladding:
		for j in 10:
			var y:=.18+j*.337
			if y<=y0+.02 or y>=y1-.02:continue
			c._box(p+axis*((a+b)*.5)+Y*y+normal*(D*.5+.01),span+Y*.043+normal.abs()*.04,"42596d")

# [center, width, bottom, top] cuts a real window. Add a fifth value
# to name a door finish or use "" for a permanently open threshold.
func _line(start:Vector3,axis:Vector3,normal:Vector3,lo:float,hi:float,holes:Array,lining:String):
	var p:=start-normal*(D*.5)
	var inside:=lining if not lining.is_empty() else plaster
	var yaw:=atan2(normal.x,normal.z)
	var cursor:=lo
	for opening in holes:
		var center:float=opening[0]
		var width:float=opening[1]
		var a:=center-width*.5
		var b:=center+width*.5
		var bottom:float=opening[2]
		var top:float=opening[3]
		_strip(p,axis,normal,cursor,a,0.,h,inside)
		_strip(p,axis,normal,a,b,0.,bottom,inside)
		_strip(p,axis,normal,a,b,top,h,inside)
		var at:=p+axis*center
		if opening.size()>4:
			if opening[4]!="":
				r.door(at,width,top,opening[4],yaw,opening.size()==5 or opening[5])
				r.box(at+Y*.047,axis*width+Y*.022+normal.abs()*.36,trim,false,0.,"steel")
		else:
			var glass:=at+Y*((top+bottom)*.5)
			r.window(glass,width,top-bottom,yaw)
			c._box(at+Y*(bottom-.063)+normal*.079,axis*(width+.26)+Y*.087+normal.abs()*.37,"fff0cf")
			r.box(at+Y*(bottom-.053)-normal*.128,axis*(width+.17)+Y*.081+normal.abs()*.24,trim,false,0.,"wood")
		cursor=b
	_strip(p,axis,normal,cursor,hi,0.,h,inside)

func face(z:float,left:float,right:float,holes:=[],back:=false,lining:=""):
	_line(Z*z,X,-Z if back else Z,left,right,holes,lining)

func side(x:float,back:float,front:float,orientation:float,holes:=[],lining:=""):
	_line(X*x,Z,X*orientation,back,front,holes,lining)

# The room boundaries are proper solids. Lintels leave full clearance
# even for the tallest fighter and contrasting jambs mark the path.
func divider(sideways:bool,offset:float,lo:float,hi:float,gaps:Array,tone:String):
	var axis:=Z if sideways else X
	var normal:=X if sideways else Z
	var start:=offset*normal
	var cursor:=lo
	for k in gaps.size()+1:
		var finish:float=hi if k==gaps.size() else gaps[k][0]-gaps[k][1]*.5
		if finish>cursor+.005:
			var base:=start+axis*((cursor+finish)*.5)
			var length:=axis*(finish-cursor)
			r.box(base+Y*(ceiling*.5),length+Y*ceiling+normal*.145,tone,true,0.,"plaster")
			r.box(base+Y*.118,length+Y*.173+normal*.21,trim,false,0.,"wood")
			r.box(base+Y*(ceiling-.062),length+Y*.131+normal*.208,trim,false,0.,"wood")
		if k==gaps.size():break
		var at:=start+axis*float(gaps[k][0])
		var width:float=gaps[k][1]
		var cap:=2.54
		r.box(at+Y*(ceiling+cap)*.5,axis*width+Y*(ceiling-cap)+normal*.145,tone,true,0.,"plaster")
		for d in [-1.,1.]:
			r.box(at+axis*(width*.5*d)+Y*cap*.5,axis*.107+Y*cap+normal*.238,trim,false,0.,"wood")
		r.box(at+Y*cap,axis*(width+.16)+Y*.129+normal*.238,trim,false,0.,"wood")
		if gaps[k].size()>2:
			r.door(at,width-.08,cap-.034,gaps[k][2],PI*.5 if sideways else 0.,false,false)
		cursor=finish+width

func pendant(x:float,z:float,drop:float,case_tint:String,glow:String,brightness:=1.15,radius:=5.):
	var cap:=Vector3(x,ceiling,z)
	var bulb=cap-Y*drop
	r.cyl(cap-Y*.028,.265,.052,case_tint)
	if drop>.22:r.beam(cap,bulb,.027,"41373a")
	r.cyl(bulb+Y*.11,.163,.10,case_tint)
	r.cyl(bulb,.44,.166,case_tint)
	r.box(bulb-Y*.091,Vector3(.251,.031,.251),glow,false,0.,"warm")
	r.light(bulb-Y*.183,glow,brightness,radius)

func awning(x:float,z:float,width:float,y:float,tint:String):
	# Soft pleats hung to either side of the opening, leaving the glass clear.
	r.beam(Vector3(x-width*.5-.24,y,z),Vector3(x+width*.5+.24,y,z),.044,trim)
	for d in [-1.,1.]:
		var p=Vector3(x+(width*.5+.042)*d,y,z)
		for i in 5:
			var drop:=1.99+i*.018
			r.box(p+Vector3((i-2)*.067,-drop*.5,.058*(i%2)),Vector3(.092,drop,.044),tint,false,0.,"fabric")
		r.box(p+Vector3(0.,-1.37,0.),Vector3(.381,.084,.161),trim,false,0.,"wood")

func rug(at:Vector3,w:float,depth:float,tone:String,border:String):
	r.box(at+Y*.055,Vector3(w,.038,depth),tone,false,0.,"rug")
	for d in [-1.,1.]:
		r.box(at+Vector3((w*.5-.128)*d,.075,0),Vector3(.052,.009,depth-.21),border)
		r.box(at+Vector3(0,.075,(depth*.5-.121)*d),Vector3(w-.21,.009,.048),border)
		for j in 14:
			r.box(at+Vector3((j-6.5)*w/14.,.054,(depth*.5+.025)*d),Vector3(.069,.019,.129),border)

func shower(x:float,z:float,wall:String,curtain:String):
	# Back and side walls form a tiled shower with a partly drawn curtain.
	var p:=Vector3(x,.038,z)
	r.box(p+Y*.075,Vector3(1.58,.15,1.17),"efdfc9",true,0.,"tile")
	r.box(p+Y*1.26-Z*.555,Vector3(1.57,2.51,.074),wall,false,0.,"tile")
	r.box(p+Y*1.26-X*.754,Vector3(.073,2.51,1.14),wall,true,0.,"tile")
	r.beam(p+Vector3(.01,2.24,-.521),p+Vector3(.01,2.24,-.139),.045,"bfc9d0")
	r.cyl(p+Vector3(.01,2.205,-.139),.199,.062,"969ca4")
	r.beam(p+Vector3(-.804,2.38,.501),p+Vector3(.804,2.38,.501),.039,"c9c8b9")
	for i in 6:
		var a:=p+Vector3(.075+i*.118,1.276,.491-.04*(i%2))
		r.box(a,Vector3(.141,2.09,.051),curtain,false,0.,"fabric")
		r.cyl(a+Y*1.064,.051,.128,"c9c8b9")

func mirror(p:Vector3,tint:String):
	r.box(p,Vector3(1.03,.99,.077),tint)
	r.box(p+Z*.039,Vector3(.917,.868,.031),"90b8c4",false,0.,"steel")
	for i in 3:r.beam(p+Vector3(-.35+i*.094,.115,.06),p+Vector3(-.182+i*.094,.297,.06),.022,"f4eed7")

func range_top(at:Vector3,accent:String):
	# Gas range fronts retrofit a standard counter facing the living space.
	r.box(at+Y*.456+Z*.349,Vector3(.94,.734,.057),"34313b",false,0.,"steel")
	r.box(at+Y*.405+Z*.379,Vector3(.773,.446,.034),"201b29")
	r.box(at+Y*.68+Z*.43,Vector3(.84,.045,.052),accent)
	r.box(at+Y*.965,Vector3(.988,.055,.632),"322932",false,0.,"steel")
	for i in 4:
		var burner:=at+Vector3((i%2-.5)*.435,.995,(floorf(i*.5)-.5)*.29)
		r.cyl(burner,.242,.023,accent)
		r.cyl(burner+Y*.016,.207,.034,"25212b")
		var knob:=at+Vector3((i-1.5)*.202,.756,.37)
		r.beam(knob,knob+Z*.066,.073,accent)
	r.box(at+Y*2.147-Z*.06,Vector3(1.141,.165,.545),accent,false,0.,"steel")
	r.box(at+Y*(ceiling+2.21)*.5-Z*.168,Vector3(.511,ceiling-2.21,.306),accent,false,0.,"steel")
	r.box(at+Y*2.051-Z*.035,Vector3(.716,.035,.072),"fff09c",false,0.,"warm")

func basket(at:Vector3,fruit:String):
	r.cyl(at+Y*.062,.439,.132,"a16338")
	r.cyl(at+Y*.127,.493,.051,"edc286")
	for i in 8:
		var point:=at+Vector3(.153*cos(i*.896),.18+.017*cos(i*2.01),.153*sin(i*.896))
		if i==7:point=at+Y*.245
		r.ball(point,Vector3(.138,.138,.13),fruit if i%3 else "ffd340")
		r.beam(point+Y*.067,point+Vector3(-.023,.086,.011),.022,"507441")

func paper(at:Vector3,angle:float,tone:String):
	var b:=Basis(Y,angle)
	r.box(at+Y*.008,Vector3(.263,.013,.341),"f8eed0",false,angle)
	for i in 6:
		r.box(at+b.z*((i-3)*.04)+Y*.016,Vector3(.184 if i else .122,.006,.018 if i==0 else .007),tone,false,angle)

func towel(at:Vector3,angle:float,tone:String):
	var b:=Basis(Y,angle)
	r.beam(at-b.x*.466,at+b.x*.466,.039,"d8cfab")
	for d in [-1.,1.]:r.beam(at+b.x*.416*d,at+b.x*.416*d-b.z*.106,.047,"c7904d")
	r.box(at-Y*.321,Vector3(.541,.696,.068),tone,false,angle,"fabric")
	for i in 2:r.box(at-Y*(.571+i*.058),Vector3(.542,.021,.07),"f2ddbd",false,angle)

func trail_map(at:Vector3,angle:float,tint:String,title:String):
	# Framed screenprint of citrus hills in three inks.
	var b:=Basis(Y,angle)
	r.box(at,Vector3(1.226,1.586,.071),trim,false,angle,"oak")
	r.box(at+b.z*.038,Vector3(1.104,1.467,.012),"f3e4c4",false,angle)
	r.box(at+b.z*.046+Y*.094,Vector3(.979,1.069,.007),tint,false,angle)
	r.beam(at+b*Vector3(.176,.324,.052),at+b*Vector3(.176,.324,.064),.328,"f8a331")
	for i in 3:
		var direction:=1. if i%2==0 else -1.
		for j in 13:
			var y:=.251-i*.077+sin(j*.343+i*4.)*.083
			var p:=at+b*Vector3((j-6)*.0751*direction,y*.5-.44,.071+.009*i)
			r.box(p,Vector3(.076,y,.012),["77a290","37756a","23495a"][i],false,angle)
	r.label(at+b.z*.062-Y*.566,title,.102,trim,angle)

func hall_mat(p:Vector3,tone:String,w:=1.43,angle:=0.):
	r.box(p+Y*.047,Vector3(w,.018,.829),"452f33",false,angle,"fabric")
	r.box(p+Y*.059,Vector3(w-.061,.011,.752),tone,false,angle,"rug")

func outlet(at:Vector3,angle:=0.,faceplate:="e4d7be"):
	var b:=Basis(Y,angle)
	r.box(at,Vector3(.112,.177,.027),faceplate,false,angle)
	for i in [-1.,1.]:
		var p:Vector3=at+Y*.038*i
		r.beam(p+b.z*.012,p+b.z*.021,.063,"f5e7d0")
		for d in [-1.,1.]:r.box(p+b.z*.025+b.x*.013*d,Vector3(.006,.019,.006),"312b3a",false,angle)

func album_photo(at:Vector3,angle:float,lean:float,sky:String,ground:String):
	var b:=Basis(Y,angle)*Basis(Z,lean)
	r.piece("b",at,Vector3(.247,.31,.012),"fff1d9",b,"plain")
	r.piece("b",at+b*Vector3(0.,.028,.009),Vector3(.202,.202,.009),sky,b,"plain")
	r.piece("b",at+b*Vector3(0.,-.043,.016),Vector3(.203,.065,.009),ground,b,"plain")
	r.beam(at+b*Vector3(-.045,.064,.009),at+b*Vector3(-.045,.064,.021),.066,"ffd960")
	for i in 2:
		var q:=at+b*Vector3(i*.044,-.001,.022)
		r.piece("b",q,Vector3(.035,.085,.008),"383245",b,"plain")
		r.beam(q+b.y*.056,q+b.y*.056+b.z*.012,.038,"383245")
	r.beam(at+b.y*.132,at+b.y*.132+b.z*.031,.043,"b13b33")

func plates(at:Vector3,count:int,rim:String):
	for i in count:
		var p:=at+Y*i*.038
		r.cyl(p+Y*.013,.294,.024,"f9e7ce")
		r.cyl(p+Y*.027,.328,.014,rim)
		r.cyl(p+Y*.038,.31,.015,"fff2d1")

func splash(at:Vector3,width:float,tone:String,edge:String):
	r.box(at,Vector3(width,.654,.044),tone,false,0.,"tile")
	for d in [-1.,1.]:r.box(at+Y*d*.319,Vector3(width,.052,.054),edge)
	for i in floori(width/.245):
		var x:=float(i-floori(width/.245)*.5+.5)*.245
		r.piece("b",at+Vector3(x,.146,.027),Vector3(.093,.093,.015),edge,Basis(Z,PI*.25),"plain")

func vanity(at:Vector3,angle:float,frame:String,soap:String,cup:String):
	var b:=Basis(Y,angle)
	var rim:=at+b*Vector3(.0,1.727,-.333)
	r.box(rim,Vector3(1.034,1.019,.093),frame,false,angle,"oak")
	r.box(rim+b.z*.049,Vector3(.941,.931,.021),"9cbcbd",false,angle,"steel")
	for i in 3:
		var p:=rim+b*Vector3(-.327+i*.109,.021,.069)
		r.beam(p,p+b*Vector3(.182,.222,0),.018,"d8e7dc")
	r.box(rim+Y*.542,Vector3(.964,.084,.191),frame,false,angle)
	r.box(rim+Y*.491+b.z*.081,Vector3(.762,.053,.051),"ffe6bc",false,angle,"warm")
	var bottle:=at+b*Vector3(-.459,.94,-.104)
	r.cyl(bottle+Y*.088,.115,.172,soap)
	r.cyl(bottle+Y*.186,.064,.043,frame)
	r.box(bottle+Y*.229+b.z*.029,Vector3(.043,.038,.106),frame,false,angle)
	var mug:=at+b*Vector3(.459,.94,-.136)
	r.cyl(mug+Y*.078,.111,.159,cup)
	r.cyl(mug+Y*.156,.093,.011,"514539")
	for d in [-1.,1.]:
		var end:Vector3=mug+b*Vector3(.054*d,.313,.03*d)
		r.beam(mug+Y*.141,end,.017,soap if d<0 else "fcf4e5")
		r.box(end,Vector3(.023,.048,.033),"f7e8d3",false,angle)
	r.light(rim+Y*.303+b.z*.21,"ffedd2",.582,2.31)

func bath_shelf(at:Vector3,angle:float,tone:String,cloth:String):
	var b:=Basis(Y,angle)
	r.box(at,Vector3(.971,.073,.273),tone,false,angle,"oak")
	for d in [-1.,1.]:
		r.beam(at+b*Vector3(d*.34,-.239,-.116),at+b*Vector3(d*.34,-.036,.107),.031,tone)
	for i in 3:
		var p:=at+b*Vector3(-.191+.019*sin(i*2.15),.092+i*.089,.002)
		r.box(p,Vector3(.467,.089,.243),cloth if i%2==0 else "efe5d5",false,angle,"fabric")
		r.box(p+b.x*.167,Vector3(.024,.093,.249),tone,false,angle)
	for i in 2:
		var p:=at+b*Vector3(.164+i*.168,.096,.015)
		r.cyl(p,.156,.131,"f8e8d3")
		r.cyl(p+Y*.067,.045,.019,"78523b")

func garage_opener(x:float,z:float,track_y:float,tint:String):
	# Center over the door's interior surface. The motor hangs off two
	# channels, with its carriage and release cable on the overhead rail.
	var p:=Vector3(x,track_y,z-2.691)
	r.box(p+Z*1.324,Vector3(.102,.064,2.773),"555462",false,0.,"steel")
	r.box(p,Vector3(.641,.297,.834),tint,false,0.,"steel")
	r.box(p-Y*.141,Vector3(.562,.058,.577),"ffd99b",false,0.,"warm")
	for d in [-1.,1.]:
		r.beam(p+X*d*.24,Vector3(x+d*.24,ceiling,p.z),.043,"59404a")
		r.beam(p+Z*2.383,Vector3(x+d*.387,track_y-.433,z),.063,"584f56")
	var cord:=p+Z*1.611
	r.beam(cord,cord-Y*.366,.017,"a7472c")
	r.box(cord-Y*.369,Vector3(.11,.05,.064),"c63e27")

func cord(at:Vector3,radius:float,tone:String,loops:=2):
	for i in loops*18:
		var a:=i*PI/9.
		var p:=at+Vector3(cos(a)*radius,i*.001,sin(a)*radius+a*.009)
		a+=PI/9.
		var q:=at+Vector3(cos(a)*radius,(i+1)*.001,sin(a)*radius+a*.009)
		r.beam(p,q,.025,tone)

func wall_light(at:Vector3,angle:float,shade:String,energy:=.574):
	var b:=Basis(Y,angle)
	var forward:=b.z
	r.box(at,Vector3(.149,.393,.061),trim,false,angle,"steel")
	r.beam(at-Y*.136,at-Y*.136+forward*.201,.049,trim)
	var center:=at+forward*.188
	r.cyl(center+Y*.102,.222,.255,shade)
	r.box(center+Y*.14+forward*.031,Vector3(.152,.181,.174),"ffc778",false,angle,"warm")
	for d in [-1.,1.]:r.cyl(center+Y*(.124+d*.163),.248,.054,trim)
	r.light(center+forward*.088+Y*.122,"ffc580",energy,3.1)

func flier(at:Vector3,angle:float,color:String,title:String,date:String):
	var b:=Basis(Y,angle)
	r.box(at,Vector3(.662,.858,.029),"fef1c3",false,angle,"fabric")
	r.box(at+b.z*.023+Y*.082,Vector3(.594,.607,.023),color,false,angle)
	r.label(at+b.z*.045+Y*.203,title,.087,"fff2d3",angle)
	r.label(at+b.z*.046-Y*.304,date,.084,"5f3528",angle)
	for i in 3:
		var pos:=at+b*Vector3((i-1)*.116,-.01+.046*(i%2),.051)
		r.beam(pos,pos+b.z*.02,.157,"ffd45b")
		r.beam(pos+Y*.057,pos+Y*.106+b.x*.084,.031,"5a9f53")
	for i in 6:r.box(at+b.x*((i-2.5)*.084)-Y*.444,Vector3(.062,.091 if i%2 else .143,.022),"f8da8e",false,angle)
	r.ball(at+Y*.394+b.z*.033,Vector3.ONE*.044,trim)
