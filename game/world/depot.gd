extends RefCounted
## West rail plaza. The Santa Fe station's tile, stucco and arcaded waiting
## room inform a fictional working station café, with a rail-side platform.
## Caller supplies the lot transform. All dimensions below are local metres.
const X:=Vector3.RIGHT
const U:=Vector3.UP
const F:=Vector3.BACK
const SAND:="efce9a"
const WHITE:="ffe6b6"
const RED:="ba332d"
const CHERRY:="872531"
const ORANGE:="ed7c2d"
const GREEN:="216064"
const JADE:="358479"
const NAVY:="1b344a"
const WOOD:="763a29"
const GOLD:="f9bd54"
const METAL:="a2b8bc"
const H:=4.69
var c
var r
var p

func build(campus):
	c=campus
	r=c.rooms
	p=preload("res://world/house_detail.gd").new(c,"depot",Vector3(-17.8,0.,-6.7),Vector3(17.8,H,4.9),SAND,"edbf86",GREEN)
	_rooms()
	_exterior()
	_clockwork()
	_platform()
	_ticket_hall()
	_lounge()
	_diner()
	_service()
	_supper()
	_case()
	_public_table()
	_jukebox()
	_espresso()
	_baggage()
	_patina()
	_tour()
	r.end()

func _rooms():
	p.ceiling_panel(-17.8,17.8,-6.7,4.9,"f3d7aa")
	p.floor_panel(-17.8,-5.18,-6.7,4.9,"ab653f")
	p.floor_panel(-5.18,5.18,-6.7,4.9,"d3945e","tile")
	p.floor_panel(5.18,17.8,-6.7,-1.12,"8db2a9","tile")
	p.floor_panel(5.18,17.8,-1.12,4.9,"efd0a3","tile")
	p.face(4.9,-17.8,17.8,[[-15.223,2.916,.897,3.386],[-10.25,2.493,0.,3.145,CHERRY],[-5.732,2.537,.914,3.382],[-2.276,1.06,.892,3.312],[0.,2.693,0.,3.362,GREEN],[2.276,1.06,.892,3.312],[6.84,3.072,.81,3.592],[10.988,3.062,.81,3.592],[15.229,2.994,.81,3.592]])
	p.face(-6.7,-17.8,17.8,[[-15.323,2.079,2.197,3.472],[-10.121,3.132,1.001,3.623],[-6.689,1.891,1.001,3.623],[-2.938,2.017,1.126,3.626],[0.,2.696,0.,3.361,GREEN],[2.938,2.017,1.126,3.626],[7.368,2.641,1.291,3.303],[11.461,2.641,1.291,3.303],[15.572,2.586,1.291,3.303]],true,"e59d64")
	p.side(-17.8,-6.52,4.72,-1.,[[-4.812,1.283,2.391,3.532],[.142,1.94,1.013,3.398],[3.062,1.793,1.013,3.398]],"d39258")
	p.side(17.8,-6.52,4.72,1.,[[-3.958,1.961,0.,2.955,GREEN,false],[1.487,2.107,1.111,3.451]],"d39258")
	p.divider(true,-5.18,-6.52,4.72,[[.941,3.381]],"bd7150")
	p.divider(true,5.18,-6.52,4.72,[[2.034,3.682]],"e5af69")
	p.divider(true,-13.288,-6.52,-2.127,[[-4.133,1.851,GREEN]],"699788")
	p.divider(false,-2.127,-17.62,-13.288,[],"73a29a")
	# The order window is a real recessed, raised opening with a solid counter.
	p.divider(false,-1.12,5.18,17.62,[[9.56,5.693],[15.461,2.11]],"adc8af")
	r.box(Vector3(9.56,.524,-1.12),Vector3(5.719,1.057,.22),GREEN,true,0.,"tile")
	r.box(Vector3(9.56,1.094,-1.12),Vector3(5.87,.12,.581),WOOD,true,0.,"oak")
	for x in [-12.54,-8.116,-3.483,3.483,8.116,12.54,16.63]:
		r.box(Vector3(x,H-.268,-.89),Vector3(.221,.287,11.244),WOOD,false,0.,"oak")

func _exterior():
	var roof:=preload("res://locations/bungalow.gd").new()
	roof.c=c
	roof.hip("depot_clay",Vector3(0.,H+.199,-1.005),37.603,18.679,2.372,7.43,"ae4326")
	# Long rolls meet the hipped ends diagonally, with a thick ridge cap.
	for i in 119:
		var x:=float(i-59)*.313
		var run:=minf(1.,(18.802-absf(x))/7.441)
		for d in [-1.,1.]:
			var edge:=Vector3(x,H+.21,-1.005+d*9.301)
			c._beam(edge,edge+Vector3(0.,2.374*run,-d*9.301*run),.113,["db5e2d","c74929","b33e2a"][i%3])
	c._beam(Vector3(-11.413,7.318,-1.003),Vector3(11.413,7.318,-1.003),.285,"db612e")
	for z in [7.555,-9.362]:
		for i in 8:
			var base:=Vector3((i-3.5)*5.125,0.,z)
			c._solid(base+U*2.306,Vector3(.873,4.612,.754))
			c._box(base+U*2.309,Vector3(.794,4.618,.645),SAND)
			c._box(base+U*.489,Vector3(.889,.953,.799),GREEN)
			c._box(base+U*.945,Vector3(.941,.164,.832),JADE)
			c._box(base+U*.133,Vector3(.956,.247,.852),WOOD)
			c._box(base+U*2.738,Vector3(.946,.184,.821),WHITE)
			c._box(base+U*2.862,Vector3(1.032,.102,.876),GOLD)
			c._anchor(base+U*4.761)
		for i in 7:_arch((i-3.)*5.125,z)
		for j in 3:c._box(Vector3(0.,4.453+j*.122,z),Vector3(36.767,.119,.842+j*.176),[GREEN,JADE,WHITE][j])
	for d in [-1.,1.]:
		for j in 3:c._box(Vector3(d*18.264,4.443+j*.123,-.893),Vector3(.474+j*.166,.116,17.261),[GREEN,JADE,WHITE][j])
		for x in [-15.376,-10.25,-5.124,0.,5.124,10.25,15.376]:
			var z:=6.101 if d>0. else -8.082
			var at:=Vector3(x,4.017,z)
			c._beam(at,at+U*.685,.063,NAVY)
			c._cyl(at,.459,.117,NAVY)
			c._emit("s",at-U*.224,Vector3(.349,.371,.349),"ffe1a1",Basis.IDENTITY,"light")
			if absf(x)<.11 or absf(x)>9.:r.light(at-U*.511,"ffd78d",1.721,5.438)

func _arch(x:float,z:float):
	var pos:=Vector3(x,2.75,z)
	var outward:=1. if z>0 else -1.
	# The arcade is open beneath the arch. The collision sill starts above
	# the player and follows the raised springline across the center.
	c._solid(pos+U*1.617,Vector3(4.487,.624,.653),false)
	if not c.meshes.has("depot_spandrel"):
		# Curved soffit, outer face, inner face. This replaces 196 stepped
		# boxes, each with a join visible through the station windows.
		var arch:=SurfaceTool.new()
		arch.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 24:
			var a:=PI*i/24.
			var b:=PI*(i+1)/24.
			var low:=Vector3(2.217*cos(a),1.391*sin(a),.318)
			var end:=Vector3(2.217*cos(b),1.391*sin(b),.318)
			var left:=Vector3(end.x,1.713,.318)
			var right:=Vector3(low.x,1.713,.318)
			var back:=F*.636
			c._tri(arch,low,end,left,Color.WHITE)
			c._tri(arch,low,left,right,Color.WHITE)
			c._tri(arch,low-back,left-back,end-back,Color.WHITE)
			c._tri(arch,low-back,right-back,left-back,Color.WHITE)
			c._tri(arch,low,low-back,end-back,Color.WHITE)
			c._tri(arch,low,end-back,end,Color.WHITE)
		c.meshes["depot_spandrel"]=arch.commit()
	c._emit("depot_spandrel",pos,Vector3.ONE,SAND)
	for i in 20:
		var a:=PI*i/20.
		var b:=PI*(i+1)/20.
		var start:=Vector3(2.217*cos(a),1.391*sin(a),0)
		var stop:=Vector3(2.217*cos(b),1.391*sin(b),0)
		for side in [-1.,1.]:
			var offset:Vector3=F*.315*outward*side
			c._beam(pos+start+offset,pos+stop+offset,.139 if side<0 else .186,WHITE,"b")
	c._box(pos+U*1.431,Vector3(.294,.531,.797),"e9a561")

func _clockwork():
	# Wide porcelain station nameplate, fluted ends and an inset clock.
	for d in [-1.,1.]:
		var z:float=8.101 if d>0. else -9.94
		var m:=Vector3(0.,5.172,z)
		c._solid(m,Vector3(9.311,1.373,.408),false)
		c._box(m,Vector3(9.331,1.467,.431),WOOD)
		c._box(m+F*.238*d,Vector3(9.124,1.253,.13),WHITE)
		c._box(m+F*.321*d,Vector3(8.931,1.082,.066),GREEN)
		var yaw:=0. if d>0 else PI
		c._sign(m+F*.387*d,"O R A N G E",.834,"ffe3ab",yaw)
		for sign_side in [-1.,1.]:
			for j in 3:
				c._box(m+Vector3((3.3+j*.073)*sign_side,(j-1)*.199,d*.388),Vector3(1.265-.196*j,.078,.047),GOLD)
		c._anchor(m+U*.68)
	var at:=Vector3(0.,6.543,8.03)
	c._solid(at,Vector3(2.227,2.261,.421),false)
	for i in 3:
		var point:=at+F*(i*.094)
		c._emit("round",point,Vector3([2.383,2.21,1.963][i],.183,[2.383,2.21,1.963][i]),[WOOD,GOLD,WHITE][i],Basis(X,PI*.5))
	for i in 12:
		var a:=i*PI/6.
		c._box(at+Vector3(.814*sin(a),.814*cos(a),.306),Vector3(.067,.166,.047),NAVY,Basis(F,-a))
	c._beam(at+F*.329,at+Vector3(.564,.411,.329),.077,NAVY,"b")
	c._beam(at+F*.349,at+Vector3(-.438,.235,.349),.099,RED,"b")
	c._beam(at+F*.317,at+F*.417,.169,GOLD)
	c._anchor(at+U*1.194)

func _platform():
	# Pavers, station edge and an unbroken path to the road on +Z.
	for patch in [[0.,8.941,48.383,8.239],[0.,-9.06,48.383,4.782],[-20.997,-.921,6.394,11.648],[20.997,-.921,6.394,11.648]]:
		var paver:=Vector3(patch[0],.012,patch[1])
		c._emit("b",paver,Vector3(patch[2],.058,patch[3]),"dfb381",Basis.IDENTITY,"stone")
		for j in floori(patch[2]/2.1):
			c._box(paver+X*(1.349+j*2.1-patch[2]*.5)+U*.032,Vector3(.021,.009,patch[3]),"966443")
	for z in [5.21,8.344,12.414,-7.004,-11.116]:
		c._box(Vector3(0.,.045,z),Vector3(48.225,.021,.146),"f7c236" if z<0 else "bc6a39")
	for side in [-1.,1.]:
		c._planter(Vector3(side*21.578,0.,10.752))
		_platform_seat(Vector3(side*6.093,0.,-7.381))
		_platform_seat(Vector3(side*11.528,0.,-7.381))
		c._palm(Vector3(side*24.602,0.,7.923),7.03,.217,.515)
		c._lamp(Vector3(side*2.875,0.,11.825),int(side),false)
		c._box(Vector3(side*14.617,3.889,-7.171),Vector3(3.648,.696,.126),NAVY)
		c._sign(Vector3(side*14.617,3.878,-7.264),"PLATFORM  1",.362,WHITE,PI)
		for t in [-1.,1.]:c._beam(Vector3(side*14.617+t*1.339,4.169,-7.161),Vector3(side*14.617+t*1.339,4.717,-7.161),.041,NAVY)
	_shade_mesh()
	for i in 4:
		var table:=Vector3([-15.872,-5.951,6.541,15.892][i],.0,10.568)
		c._round_solid(table+U*.442,1.376,.878)
		c._cyl(table+U*.136,.682,.159,NAVY)
		c._cyl(table+U*.472,.147,.871,NAVY)
		c._cyl(table+U*.849,1.386,.101,RED if i%2 else GREEN)
		c._cyl(table+U*.917,1.337,.053,WHITE)
		c._cyl(table+U*1.518,.067,2.638,NAVY)
		for j in 12:
			var a:=j*PI/6.
			var tone:=WHITE if j%2 else (RED if i%2 else GREEN)
			c._emit("depot_canopy",table+U*2.815,Vector3.ONE,tone,Basis(U,a))
		c._cyl(table+U*2.815,.127,.284,NAVY)
		for side in [-1.,1.]:
			var at:Vector3=table+X*side*1.099
			r.prop("chair",at,-side*PI*.5,NAVY,RED if i%2 else JADE)
			c._footprint(at+U*.494,Vector3(.717,.989,.686))
			r.prop("mug",table+U*.958+X*side*.431,0.,GREEN)
			r.cyl(table+U*.951+X*side*.431,.221,.015,RED)

func _drop_light(x:float,z:float,span:float,tint:String):
	var at:=Vector3(x,3.02,z)
	r.beam(at,at+U*1.596,.036,NAVY)
	r.cyl(at+U*.222,.218,.231,NAVY)
	r.cyl(at+U*.131,span,.094,tint)
	r.cyl(at+U*.051,span*1.171,.084,GOLD)
	r.box(at-U*.039,Vector3(span*.548,.184,span*.548),"ffd79a",false,PI*.25,"warm")
	r.light(at-U*.204,"ffca83",1.365,6.329)

func _ticket_hall():
	# Station floor roundel and two parallel brass guide strips.
	var center:=Vector3(0.,.041,-.933)
	for i in 5:r.cyl(center+U*.013*i,[5.132,4.931,4.781,4.673,2.938][i],.016,[WOOD,GOLD,NAVY,JADE,SAND][i])
	for i in 12:
		var b:=Basis(U,TAU*i/12.)
		r.box(center+b.z*1.932+U*.084,Vector3(.34,.024,.34),WHITE,false,PI*.25+i*PI/6.)
		r.box(center+b.z*.649+U*.096,Vector3(.201,.019,1.141),ORANGE,false,i*PI/6.)
	for d in [-1.,1.]:
		r.box(Vector3(d*2.814,.057,-.893),Vector3(.064,.016,11.271),GOLD)
		r.prop("plant",Vector3(d*3.972,0.,3.836),0.,GREEN)
	# The hand-set board faces into the room. These are invented game
	# departures and the joke is that every train is almost on time.
	var board:=Vector3(-5.017,2.375,-3.674)
	r.box(board,Vector3(.131,2.385,4.712),WOOD)
	r.box(board+X*.099,Vector3(.103,2.232,4.563),NAVY)
	r.label(board+X*.166+U*.837,"D E P A R T U R E S",.294,GOLD,PI*.5)
	for i in 4:
		var row:Vector3=board+Vector3(.17,.363-.366*i,.0)
		for j in 12:r.box(row+F*(j-5.5)*.339,Vector3(.027,.322,.309),"283d52")
		r.label(row+F*1.521+X*.032,["09:18","09:36","10:08","10:21"][i],.207,WHITE,PI*.5)
		r.label(row+X*.032,["SANTA  ANA","ANAHEIM","FULLERTON","OCEANSIDE"][i],.214,WHITE,PI*.5)
		r.label(row-F*1.456+X*.032,["READY","+2 MIN","SOON","SOON"][i],.207,"fb9742" if i%2 else "93dfc1",PI*.5)
	var seat:=Vector3(-4.486,0.,-3.457)
	r.prop("sofa",seat,PI*.5,GREEN,GOLD)
	for i in 2:
		var bag:=Vector3(-4.458+i*.091,.328+.397*i,-5.357)
		r.box(bag,Vector3(.642,.482,.761),"a66636" if i==0 else CHERRY,true,0.,"fabric")
		for d in [-1.,1.]:r.box(bag+F*d*.228,Vector3(.653,.498,.057),WOOD)
		r.box(bag+U*.264,Vector3(.095,.083,.339),NAVY)
	var ticket:=Vector3(4.431,0.,-3.449)
	r.box(ticket+U*.523,Vector3(.973,1.041,3.368),GREEN,true,0.,"oak")
	r.box(ticket+U*1.055,Vector3(1.123,.099,3.522),WOOD,false,0.,"oak")
	for j in 14:r.box(ticket+Vector3(-.493,.511,(j-6.5)*.23),Vector3(.044,.86,.106),JADE)
	for d in [-1.,1.]:
		r.box(ticket+Vector3(-.281,2.042,d*1.496),Vector3(.185,1.978,.164),WOOD)
		for i in 5:
			var point:Vector3=ticket+Vector3(-.291,1.067,d*(.777+i*.124))
			r.beam(point,point+U*1.776,.035,GOLD)
	r.box(ticket+U*3.04,Vector3(1.106,.576,3.477),GREEN)
	r.label(ticket+Vector3(-.569,3.052,0.),"T I C K E T S",.326,WHITE,-PI*.5)
	r.box(ticket+X*.538+U*1.981,Vector3(.092,1.713,3.086),"5c3428",false,0.,"oak")
	for j in 4:
		for i in 7:r.box(ticket+Vector3(.469,1.523+j*.327,(i-3)*.384),Vector3(.063,.124,.295),SAND if (i+j)%3 else ORANGE)
	p.paper(ticket+Vector3(-.297,1.111,.324),-1.36,WOOD)
	r.cyl(ticket+Vector3(-.239,1.146,-.313),.232,.092,NAVY)
	r.ball(ticket+Vector3(-.239,1.218,-.313),Vector3(.218,.166,.218),GOLD)
	for d in [-1.,1.]:_drop_light(d*2.784,-.611,.69,GREEN)
	p.hall_mat(Vector3(0.,0.,4.075),GREEN,2.476)
	p.hall_mat(Vector3(0.,0.,-5.936),GREEN,2.476)

func _booth(center:Vector3):
	# Red vinyl banquettes, chrome toe rails, sugar and a folding menu.
	for d in [-1.,1.]:
		var seat:Vector3=center+X*1.056*d
		r.box(seat+U*.324,Vector3(.671,.59,1.916),CHERRY,true,0.,"fabric")
		r.box(seat+U*.59,Vector3(.713,.182,1.951),RED,false,0.,"fabric")
		r.box(seat+X*.292*d+U*.861,Vector3(.186,1.234,1.949),RED,true,0.,"fabric")
		r.box(seat+X*.292*d+U*1.498,Vector3(.194,.061,1.953),WHITE)
		r.box(seat+U*.157,Vector3(.688,.074,1.924),METAL,false,0.,"steel")
		for i in 7:r.box(seat+Vector3(.194*d,1.036,(i-3)*.255),Vector3(.021,.761,.022),CHERRY)
	r.box(center+U*.849,Vector3(.946,.091,1.729),METAL,true,0.,"steel")
	r.box(center+U*.902,Vector3(.913,.043,1.711),WHITE)
	for d in [-1.,1.]:
		r.cyl(center+U*.412+F*.532*d,.137,.786,METAL)
		r.cyl(center+U*.092+F*.532*d,.411,.081,NAVY)
		r.cyl(center+U*.943+X*.267*d,.293,.036,JADE)
		r.cyl(center+U*.962+X*.267*d,.251,.012,WHITE)
	for j in 2:
		var condiment:=center+Vector3((j-.5)*.112,.936,.559)
		r.cyl(condiment+U*.121,.094,.244,RED if j else GOLD)
		r.cyl(condiment+U*.268,.034,.074,WHITE)
	r.box(center+Vector3(0.,1.122,-.597),Vector3(.276,.397,.046),GREEN)
	r.label(center+Vector3(0.,1.156,-.559),"LUNCH",.059,WHITE)
	r.prop("mug",center+Vector3(.312,.941,.414),0.,RED)

func _lounge():
	for coords in [Vector2(-15.337,2.227),Vector2(-8.246,-4.675),Vector2(-7.432,3.481)]:
		var pt:=Vector3(coords.x,0.,coords.y)
		_booth(pt)
		_drop_light(pt.x,pt.z,.548,RED)
	var mark:=Vector3(-15.557,2.661,-1.988)
	r.box(mark,Vector3(3.041,1.961,.064),NAVY)
	r.box(mark+F*.042,Vector3(2.91,1.854,.032),"d87339")
	r.box(mark+F*.074,Vector3(2.783,1.711,.036),GREEN)
	r.label(mark+Vector3(0,.426,.105),"CITRUS  LINE",.407,WHITE)
	# Inlaid streamlined railcar passing under the lounge name.
	for j in 3:r.box(mark+Vector3((j-1)*.71,-.167,.121),Vector3(.683,.462,.032),WHITE)
	for j in 9:r.box(mark+Vector3((j-4)*.227,-.142,.162),Vector3(.158,.116,.045),NAVY)
	r.box(mark+Vector3(0.,-.305,.171),Vector3(2.199,.073,.026),RED)
	for j in 6:r.beam(mark+Vector3((j-2.5)*.374,-.454,.146),mark+Vector3((j-2.5)*.374,-.454,.196),.173,NAVY)
	p.print_frame(Vector3(-12.438,2.166,-6.441),0.,"coast",1.118,1.313,WOOD)
	# Washroom with an accessible approach and a privacy door.
	r.prop("sink",Vector3(-17.157,0.,-3.27),PI*.5,GREEN,WHITE)
	p.vanity(Vector3(-17.157,0.,-3.27),PI*.5,NAVY,RED,JADE)
	r.prop("toilet",Vector3(-16.739,0.,-5.815),0.,WHITE,JADE)
	p.towel(Vector3(-13.439,1.846,-5.824),-PI*.5,WHITE)
	p.bath_shelf(Vector3(-16.654,1.826,-6.386),0.,WOOD,JADE)
	r.box(Vector3(-16.937,1.217,-6.356),Vector3(1.017,.066,.108),METAL)
	r.label(Vector3(-13.143,2.919,-4.126),"WASHROOM",.219,NAVY,PI*.5)
	_drop_light(-15.463,-4.312,.458,GREEN)

func _diner():
	var counter:=Vector3(9.607,0.,1.157)
	r.box(counter+U*.519,Vector3(7.263,1.038,.736),CHERRY,true,0.,"fabric")
	r.box(counter+U*1.058,Vector3(7.471,.139,.963),METAL,true,0.,"steel")
	r.box(counter+U*1.152,Vector3(7.444,.052,.935),WHITE)
	for j in 5:
		var a:=counter+Vector3((j-2)*1.333,0.,.992)
		c._round_solid(a+U*.411,.486,.823,false)
		r.cyl(a+U*.074,.544,.106,NAVY)
		r.cyl(a+U*.381,.134,.651,METAL)
		r.cyl(a+U*.681,.468,.078,METAL)
		r.cyl(a+U*.774,.552,.138,RED)
		r.cyl(a+U*.841,.526,.033,CHERRY)
		if j!=1:
			r.cyl(a+Vector3(-.068,1.194,-.776),.251,.028,GREEN)
			r.prop("mug",a+Vector3(-.068,1.213,-.776),0.,RED if j%2 else JADE)
	r.beam(counter+Vector3(-3.513,.271,.58),counter+Vector3(3.513,.271,.58),.048,METAL)
	for i in 4:
		var x:=6.682+i*1.984
		_drop_light(x,1.301,.476,JADE)
		r.beam(Vector3(x,.26,1.467),Vector3(x,.26,1.747),.058,METAL)
	# Menu on the pass wall, illuminated line and stainless shelving.
	var menu:=Vector3(9.566,3.373,-.948)
	r.box(menu,Vector3(7.494,1.241,.176),WOOD)
	r.box(menu+F*.106,Vector3(7.318,1.101,.065),NAVY)
	r.box(menu+U*.612+F*.098,Vector3(7.442,.043,.041),"ffba5a",false,0.,"warm")
	r.label(menu+Vector3(0.,.179,.166),"THE  DEPOT   •   COFFEE  &  PIE",.365,WHITE)
	r.label(menu+Vector3(0.,-.267,.176),"ORANGE  CREAM    4        /        PEACH  PIE    6        /        COFFEE    2",.166,GOLD)
	r.prop("plant",Vector3(16.883,0.,4.029),0.,GREEN)
	for i in 3:p.plates(Vector3(7.29+i*.417,1.172,-.961),3+i,JADE)
	var pie:=counter+Vector3(2.804,1.194,0.)
	r.cyl(pie,.667,.05,RED)
	r.cyl(pie+U*.095,.572,.146,"ad572b")
	for i in 5:
		r.box(pie+X*(i-2)*.098+U*.179,Vector3(.049,.026,.501-absf(i-2)*.065),GOLD)
		r.box(pie+F*(i-2)*.098+U*.199,Vector3(.508-absf(i-2)*.065,.026,.049),"f19b48")
	for j in 4:r.cyl(Vector3(11.195+j*.232,1.28,-.955),.188,.241,[RED,GREEN,ORANGE,GOLD][j])

func _service():
	r.prop("fridge",Vector3(6.038,0.,-5.879),0.,GREEN,WHITE)
	r.prop("counter",Vector3(7.413,0.,-6.101),0.,JADE,WHITE)
	r.prop("sink",Vector3(8.796,0.,-6.101),0.,JADE,WHITE)
	r.prop("counter",Vector3(10.171,0.,-6.101),0.,JADE,WHITE)
	r.prop("counter",Vector3(11.787,0.,-6.101),0.,JADE,WHITE)
	r.prop("counter",Vector3(13.408,0.,-6.101),0.,JADE,WHITE)
	r.prop("fridge",Vector3(14.734,0.,-5.919),0.,METAL,GREEN)
	p.range_top(Vector3(13.408,0.,-6.101),NAVY)
	p.plates(Vector3(7.554,.949,-6.097),6,GREEN)
	p.plates(Vector3(7.974,.949,-6.193),4,RED)
	p.basket(Vector3(11.583,.958,-6.034),ORANGE)
	r.prop("table",Vector3(10.349,0.,-3.748),0.,WOOD,WHITE)
	r.prop("table",Vector3(8.471,0.,-3.748),0.,WOOD,WHITE)
	p.basket(Vector3(8.194,.801,-3.744),ORANGE)
	p.paper(Vector3(8.856,.804,-3.521),.271,WOOD)
	for j in 3:
		var q:=Vector3(9.589+j*.666,.812,-3.813)
		r.cyl(q,.492,.052,METAL)
		r.cyl(q+U*.067,.462,.126,"e7a55a")
		r.cyl(q+U*.138,.42,.035,["a03c35","af522e","edb141"][j])
	for x in [8.244,13.406]:_drop_light(x,-3.634,.571,GREEN)
	r.prop("cabinet",Vector3(16.797,0.,-6.109),0.,WOOD,WHITE)
	tray(Vector3(15.46,0.,-1.169))

func tray(at:Vector3):
	r.label(at+U*3.074-F*.07,"ORDER   UP",.267,GREEN,PI)

func _tour():
	r.room("jukebox",Vector3(-8.576,0.,.941),Vector3(-5.871,1.286,-2.639))
	r.room("coffee",Vector3(7.518,0.,3.591),Vector3(7.419,1.486,1.095))
	r.room("luggage",Vector3(0.,0.,-9.49),Vector3(3.614,1.122,-7.724))
	r.room("orange",Vector3(0.,0.,12.422),Vector3(0.,4.423,7.611))
	r.room("terrace",Vector3(-9.767,0.,12.461),Vector3(-5.982,1.657,10.529))
	r.room("arcade",Vector3(0.,0.,10.71),Vector3(-3.351,3.119,4.791))
	r.room("departures",Vector3(0.,0.,.941),Vector3(-4.814,1.989,-3.056))
	r.room("lounge",Vector3(-11.584,0.,-1.493),Vector3(-15.263,1.793,.218))
	r.room("washroom",Vector3(-15.075,0.,-4.133),Vector3(-17.111,1.415,-4.316))
	r.room("unclaimed",Vector3(-11.584,0.,-.071),Vector3(-14.927,.912,-1.599))
	r.room("route",Vector3(-11.584,0.,-4.133),Vector3(-13.117,1.927,-5.648))
	r.room("cook",Vector3(15.461,0.,-2.44),Vector3(16.833,1.351,-1.837))
	r.room("counter",Vector3(6.259,0.,3.591),Vector3(10.349,1.864,.035))
	r.room("kitchen",Vector3(13.46,0.,-3.218),Vector3(9.347,1.546,-4.607))
	r.room("tickets",Vector3(0.,0.,-3.54),Vector3(4.225,1.746,-3.609))
	r.room("platform",Vector3(0.,0.,-10.876),Vector3(10.761,2.147,-7.798))
	r.route([Vector3(0.,0.,12.809),Vector3(0.,0.,.941),Vector3(-11.584,0.,.941),Vector3(-11.584,0.,-4.133),Vector3(-15.075,0.,-4.133),Vector3(-11.584,0.,-4.133),Vector3(-11.584,0.,.941),Vector3(-10.25,0.,.941),Vector3(-10.25,0.,9.483),Vector3(-10.25,0.,12.461),Vector3(-3.922,0.,12.461)])
	r.route([Vector3(20.988,0.,-3.958),Vector3(15.461,0.,-3.958),Vector3(15.461,0.,-3.218),Vector3(13.467,0.,-3.218),Vector3(15.461,0.,-3.218),Vector3(15.461,0.,3.591),Vector3(6.259,0.,3.591),Vector3(4.961,0.,3.143),Vector3(4.235,0.,2.925),Vector3(0.,0.,2.925),Vector3(0.,0.,-11.072)])

func _platform_seat(at:Vector3):
	# Station benches use the depot frame, including their collision bounds.
	c._solid(at+U*.233,Vector3(2.686,.471,.671))
	c._solid(at+F*.294+U*.788,Vector3(2.654,.678,.114),false)
	for j in 5:
		c._emit("b",at+Vector3(0.,.454,(j-2)*.134),Vector3(2.693,.074,.121),WOOD if j%2 else "ae6638",Basis.IDENTITY,"wood")
		c._emit("b",at+Vector3(0.,.594+j*.122,.301+j*.006),Vector3(2.686,.106,.058),WOOD if j%2 else "ae6638",Basis.IDENTITY,"wood")
	for d in [-1.,1.]:
		var end:Vector3=at+X*1.106*d
		c._box(end+U*.384,Vector3(.081,.759,.612),GREEN)
		c._box(end+U*.777,Vector3(.119,.045,.682),GOLD)
		c._box(end+U*.071,Vector3(.147,.116,.689),NAVY)

func _shade_mesh():
	# A single tapered sector, including both faces and a stitched lower hem.
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a:=Vector3(-.364,-.343,1.345)
	var b:=Vector3(.364,-.343,1.345)
	var top:=Vector3(0.,0.,-.015)
	c._tri(mesh,top,a,b,Color.WHITE)
	c._tri(mesh,top,b,a,Color("d2b38c"))
	c._tri(mesh,a,a-U*.126,b-U*.126,Color("c99571"))
	c._tri(mesh,b,b-U*.126,a,Color("dbb090"))
	c.meshes["depot_canopy"]=mesh.commit()

func _supper():
	# A three-quarter-height recipe dresser and numbered kitchen tickets.
	var shelf:=Vector3(5.624,0.,-3.841)
	r.prop("shelf",shelf,PI*.5,WOOD,JADE)
	r.box(shelf+U*2.388,Vector3(.451,.323,1.694),GREEN)
	r.label(shelf+Vector3(.238,2.39,0.),"HOUSE   RECIPES",.135,WHITE,PI*.5)
	var tickets:=Vector3(9.568,2.458,-1.325)
	r.box(tickets,Vector3(5.812,.064,.118),METAL,false,0.,"steel")
	for i in 11:
		var tab:=tickets+Vector3((i-5)*.449,-.228+.057*sin(i*1.386),-.016)
		var paper_tint:=WHITE if i%3 else "ef915f"
		r.piece("b",tab,Vector3(.288,.45,.027),paper_tint,Basis(F,.099*sin(i*1.69)),"plain")
		for j in 4:
			var ticket_line:=tab+U*(.043-j*.061)
			r.box(ticket_line,Vector3(.166+.036*cos(i+j*1.21),.015,.041),WOOD)
		r.box(tab+U*.208,Vector3(.055,.137,.086),NAVY)
	# A steel fry station with a wire basket, order pans and vent hood.
	var base:=Vector3(16.975,0.,-1.847)
	r.box(base+U*.473,Vector3(1.013,.949,1.191),METAL,true,0.,"steel")
	r.box(base+U*.934,Vector3(1.07,.123,1.221),NAVY,false,0.,"steel")
	for d in [-1.,1.]:
		var bin:Vector3=base+U*.998+F*d*.274
		r.box(bin,Vector3(.73,.049,.464),"b57d33")
		for j in 14:
			r.piece("b",bin+Vector3(.186*sin(j*1.681),.113,.156*sin(j*2.663)),Vector3(.043,.253,.044),GOLD,Basis(F,.622*cos(j*1.594)),"plain")
			r.beam(bin+Vector3(-.341,0.,(j-6.5)*.033),bin+Vector3(-.341,.182,(j-6.5)*.033),.018,METAL)
		for side in [-1.,1.]:
			r.beam(bin+Vector3(-.357,.186,.214*side),bin+Vector3(.357,.186,.214*side),.021,METAL)
			r.beam(bin+Vector3(-.357,.186,.214*side),bin+Vector3(-.357,.186,0.),.021,METAL)
		r.beam(bin-X*.329+U*.16,bin-X*.631+U*.272,.043,NAVY)
		r.box(bin-X*.642+U*.28,Vector3(.212,.05,.065),CHERRY)
		r.box(base+Vector3(-.522,.448,.27*d),Vector3(.051,.827,.509),"657587",false,0.,"steel")
		r.box(base+Vector3(-.56,.744,.193*d),Vector3(.047,.041,.227),METAL)
	r.box(base+U*2.548,Vector3(1.237,.326,1.327),METAL,false,0.,"steel")
	r.box(base+Vector3(.259,3.602,0.),Vector3(.685,1.884,.946),NAVY,false,0.,"steel")
	for j in 6:r.box(base+Vector3(.011,2.39,(j-2.5)*.182),Vector3(.819,.031,.05),NAVY)
	r.box(base+Vector3(-.49,2.383,0.),Vector3(.106,.033,1.),GOLD,false,0.,"warm")
	var service:=Vector3(13.476,1.353,-6.479)
	r.box(service,Vector3(1.327,.636,.025),GREEN,false,0.,"tile")
	p.outlet(service-X*.431+F*.054)
	for i in 5:
		var can:=Vector3(10.38+.188*i,.944,-6.175)
		r.cyl(can+U*.117,.167,.243,[RED,GOLD,WOOD,JADE,NAVY][i])
		r.cyl(can+U*.151,.174,.071,WHITE)
		r.cyl(can+U*.256,.172,.051,METAL)
	r.light(base+Vector3(-.371,2.119,.141),"ffbc6c",1.056,3.172)
	# A chalk board with the front-of-house call and a repaired clock.
	var board:=Vector3(5.339,2.264,-2.174)
	r.box(board,Vector3(.091,1.06,1.413),WOOD)
	r.box(board+X*.064,Vector3(.043,.971,1.337),GREEN)
	r.label(board+X*.099,"SOUP   TODAY\nSOLD   OUT",.173,WHITE,PI*.5)
	var station:=Vector3(13.051,2.026,-4.14)
	r.beam(station+U*1.941,station+U*2.578,.051,WOOD)
	r.box(station+U*1.811,Vector3(1.811,.41,.077),CHERRY)
	r.label(station+U*1.816+F*.064,"PICK   UP",.204,WHITE)

func _case():
	# A lost case of fruit below the bench. The departing freight was
	# bound for town, according to the old station map above it.
	var p0:=Vector3(-14.522,0.,-1.431)
	r.box(p0+U*.254,Vector3(1.146,.413,.762),"804631",true,0.,"oak")
	r.box(p0+U*.435,Vector3(1.037,.163,.657),"592c27")
	r.box(p0+Vector3(0.,.863,-.349),Vector3(1.126,.817,.132),WOOD,true,0.,"oak")
	r.box(p0+Vector3(0.,.872,-.273),Vector3(1.013,.694,.049),"d29b5e")
	for d in [-1.,1.]:
		r.box(p0+X*.397*d+U*.237,Vector3(.071,.444,.788),GOLD)
		r.box(p0+Vector3(.397*d,.86,-.429),Vector3(.074,.813,.044),GOLD)
		r.box(p0+Vector3(.189*d,.681,-.196),Vector3(.299,.196,.044),WHITE)
	for i in 14:
		var q:=p0+Vector3((i%5-2)*.184,.512+.066*cos(i*1.038),(floorf(i*.2)-1)*.193)
		r.ball(q,Vector3.ONE*.197,ORANGE if i%4 else "ffb738")
		r.beam(q+U*.085,q+Vector3(.021,.119,.035),.024,JADE)
	for i in 3:r.ball(p0+Vector3(.591+i*.229,.129,.306+.137*sin(i*2.21)),Vector3.ONE*.202,ORANGE)
	r.box(p0+Vector3(.014,.265,.401),Vector3(.472,.216,.044),WHITE)
	r.label(p0+Vector3(.014,.268,.446),"UNCLAIMED",.077,CHERRY)
	var map:=Vector3(-13.146,1.891,-5.786)
	r.box(map,Vector3(.075,1.842,1.286),WOOD)
	r.box(map+X*.056,Vector3(.054,1.731,1.197),WHITE)
	r.label(map+Vector3(.108,.669,0.),"COAST   LINE",.184,GREEN,PI*.5)
	for i in 6:
		var q:=map+Vector3(.126,.427-.201*i,.421+.071*cos(i*1.835))
		if i<5:r.beam(q,q+Vector3(.0,-.201,.071*cos((i+1)*1.835)-.071*cos(i*1.835)),.034,JADE)
		r.beam(q,q+X*.037,.123 if i==2 else .073,CHERRY)
		r.label(q+Vector3(.051,0.,-.52),["FULLERTON","ANAHEIM","ORANGE","SANTA ANA","TUSTIN","IRVINE"][i],.091,NAVY,PI*.5)
	# Different faces for the lounges. The depot's citrus branch device
	# is stitched into the end of each otherwise blank banquette.
	for seat in [Vector3(-13.867,0.,2.227),Vector3(-9.72,0.,-4.675),Vector3(-8.905,0.,3.481)]:
		var d:=1. if seat.x < -12. else -1.
		var point:Vector3=seat+U*.955+X*d*.016
		r.beam(point,point+X*d*.027,.547,CHERRY)
		r.beam(point+X*d*.021,point+X*d*.054,.361,GOLD)
		r.beam(point+X*d*.059+U*.143,point+X*d*.059+U*.223+F*.156,.054,JADE)
		for sign_side in [-1.,1.]:
			for i in 3:r.box(point+Vector3(.024*d,(i-1)*.073,(.493+i*.032)*sign_side),Vector3(.046,.032,.354-i*.061),WHITE)
	r.prop("plant",Vector3(-16.871,0.,-1.307),0.,JADE)
	r.prop("plant",Vector3(-12.922,0.,4.103),0.,CHERRY)
	p.outlet(Vector3(-14.256,.414,-1.994))
	p.hall_mat(Vector3(-10.25,0.,4.271),CHERRY,2.078)
	p.print_frame(Vector3(-15.31,1.439,-6.44),0.,"station",1.46,1.054,GREEN)
	p.towel(Vector3(-17.399,1.663,-4.788),PI*.5,GREEN)
	p.bath_shelf(Vector3(-15.107,1.625,-2.365),PI,WOOD,CHERRY)
	r.box(Vector3(-15.531,.407,-6.477),Vector3(3.944,.744,.058),JADE,false,0.,"tile")
	r.box(Vector3(-17.575,.407,-4.349),Vector3(.069,.744,4.322),JADE,false,0.,"tile")
func _public_table():
	for i in 4:
		var pos:=Vector3([-15.872,-5.951,6.541,15.892][i],.0,10.568)
		var chair:=pos-F*1.114
		r.prop("chair",chair,.137,NAVY,RED if i%2 else JADE)
		c._footprint(chair+U*.511,Vector3(.746,1.017,.71))
		c._round_solid(pos+U*2.716,2.764,.156,false)
		if i%2:
			p.paper(pos+U*.956+F*.292,.273,NAVY)
			r.prop("book",pos+U*.957+X*.106-F*.364,-.251,JADE)
		else:
			r.cyl(pos+U*.956+F*.379,.327,.027,CHERRY)
			for j in 3:
				var bun:=pos+Vector3(.085*cos(j*2.094),1.014,.379+.085*sin(j*2.094))
				r.ball(bun,Vector3(.177,.099,.116),GOLD)
	# Low portable chalkboard on the public side of the main arch.
	var board:=Vector3(1.937,.739,9.36)
	c._solid(board,Vector3(.937,1.481,.457))
	for d in [-1.,1.]:
		var b:=Basis(X,.16*d)
		c._box(board+F*d*.119,Vector3(.979,1.448,.106),WOOD,b)
	c._box(board+F*.193,Vector3(.854,1.21,.073),GREEN,Basis(X,.16))
	r.label(board+U*.303+F*.269,"ORANGE",.137,GOLD)
	r.label(board+U*.094+F*.312,"CREAM  PIE",.106,WHITE)
	r.beam(board+F*.246-U*.218,board+F*.317-U*.218,.304,ORANGE)

func _jukebox():
	# Rounded veneer cabinet, lighted tubes, cast grille and an exposed
	# record. Its recessed placement keeps the route to the booths clear.
	var at:=Vector3(-5.298,.042,-2.845)
	var turn:=Basis(U,-PI*.5)
	var profile:=PackedVector2Array([Vector2(-.707,0.),Vector2(.707,0.)])
	for i in 21:
		var angle:=i*PI/20.
		profile.append(Vector2(.707*cos(angle),1.476+.707*sin(angle)))
	p.carve("jukebox",profile,.651)
	r.piece("jukebox",at,Vector3.ONE,"723c2f",turn,"oak")
	c._solid(at+turn*Vector3(0.,1.019,.316),Vector3(.64,2.012,1.412),false)
	var face:=at+turn.z*.653
	r.box(face+U*.074,Vector3(.113,.164,1.449),NAVY,false,0.,"steel")
	r.box(face+U*.218,Vector3(.105,.047,1.379),GOLD,false,0.,"steel")
	r.box(face+U*.642,Vector3(.061,.808,.889),"362137")
	var plate:=face+U*1.442
	for j in 6:
		r.beam(plate+turn.z*(.013*j),plate+turn.z*(.013*j+.021),[.941,.881,.819,.733,.669,.281][j],[GOLD,CHERRY,"24192e","44334a","181626",RED][j])
	r.beam(plate+turn.z*.089,plate+turn.z*.118,.047,WHITE)
	r.beam(plate+turn*Vector3(.276,.224,.107),plate+turn*Vector3(.201,-.164,.109),.043,METAL)
	r.beam(plate+turn*Vector3(.197,-.164,.106),plate+turn*Vector3(.103,-.167,.108),.047,GOLD)
	for d in [-1.,1.]:
		var lower:Vector3=plate+turn.x*d*.539
		r.beam(lower-U*1.202,lower,.123,"eb9b46")
		r.beam(lower-U*1.203+turn.z*.032,lower+turn.z*.032,.096,WHITE)
		for i in 3:
			r.cyl(lower-U*(.911+i*.091),.139,.038,CHERRY)
		for i in 8:
			var a:=PI*i/16.
			var b:=PI*(i+1)/16.
			var av:=turn*Vector3(.54*cos(a)*d,.544*sin(a),.032)
			var bv:=turn*Vector3(.54*cos(b)*d,.544*sin(b),.032)
			r.beam(plate+av,plate+bv,.109,"ffe395")
		r.piece("b",lower+turn*Vector3(-.052*d,-.427,.07),Vector3(.084,.771,.069),"ffb442",turn,"warm")
	for i in 11:
		var height:=.66-.21*absf((i-5)*.2)
		var bar:=face+turn*Vector3((i-5)*.068,.586,.051)
		r.beam(bar-U*height*.5,bar+U*height*.5,.021,GOLD)
	r.box(face+U*.632+turn.z*.082,Vector3(.058,.067,.814),CHERRY)
	r.beam(face+U*.641+turn.z*.089,face+U*.641+turn.z*.124,.218,GOLD)
	r.beam(face+U*.641+turn.z*.126,face+U*.641+turn.z*.159,.137,"ba4c2d")
	r.box(face+U*1.009+turn.z*.068,Vector3(.234,.187,.921),CHERRY)
	for j in 9:
		var key:=face+turn*Vector3((j-4)*.095,1.048,.181)
		r.piece("b",key,Vector3(.069,.072,.083),WHITE if j%2 else GOLD,turn*Basis(X,.382),"plain")
	r.light(face+turn*Vector3(0.,1.299,.569),"ff6729",1.886,2.343)
	p.panels(Vector3(-5.271,.021,-3.674),-PI*.5,5.311,.884,11,GREEN,WOOD)
	for z in [-1.543,-4.222]:
		p.wall_light(Vector3(-5.306,2.515,z),-PI*.5,CHERRY,1.293)
	p.panels(Vector3(-17.554,.022,1.268),PI*.5,6.172,.84,11,GREEN,WOOD)
	p.panels(Vector3(-15.497,.028,-2.021),0.,4.113,.836,7,GREEN,WOOD)
	r.light(Vector3(-14.077,2.681,-.73),"ffb340",1.119,3.993)

func _espresso():
	# Chrome boiler, twin espresso heads and cup rail. The brass lever and
	# pressure gauge flank the coffee cups on the working pass.
	var base:=Vector3(8.081,1.178,1.018)
	r.box(base+U*.058,Vector3(1.017,.114,.644),CHERRY)
	r.box(base+U*.123,Vector3(.964,.041,.611),METAL,false,0.,"steel")
	r.box(base+U*.335-F*.18,Vector3(.931,.468,.235),RED)
	r.beam(base+Vector3(-.443,.544,-.068),base+Vector3(.443,.544,-.068),.353,METAL)
	for d in [-1.,1.]:
		var head:Vector3=base+Vector3(d*.188,.384,.068)
		r.cyl(head,.168,.119,GREEN)
		r.cyl(head-U*.066,.106,.041,NAVY)
		r.beam(head+F*.033,head+Vector3(.072*d,.0,.279),.038,WOOD)
		r.prop("mug",head-U*.239,0.,RED if d<0. else JADE)
		r.beam(base+Vector3(.416*d,.546,-.071),base+Vector3(.477*d,.546,-.071),.37,CHERRY)
		r.beam(base+Vector3(.471*d,.546,-.067),base+Vector3(.558*d,.546,.143),.032,GOLD)
		r.beam(base+Vector3(.558*d,.546,.143),base+Vector3(.558*d,.264,.143),.032,METAL)
		r.ball(base+Vector3(.474*d,.535,-.064),Vector3.ONE*.106,NAVY)
	for j in 11:r.box(base+Vector3((j-5)*.079,.15,.241),Vector3(.051,.008,.104),"484252")
	var center:=base+Vector3(.0,.571,.111)
	r.beam(center,center+F*.072,.226,GOLD)
	r.beam(center+F*.072,center+F*.081,.191,WHITE)
	r.beam(center+F*.09,center+Vector3(.049,.071,.091),.019,NAVY)
	for i in 3:
		var s:=Vector3(9.078+i*.149,1.178,.937)
		r.cyl(s+U*.144,.125,.288,[RED,ORANGE,WOOD][i])
		r.cyl(s+U*.144,.127,.113,WHITE)
		r.cyl(s+U*.317,.072,.114,METAL)
		r.box(s+U*.378+F*.036,Vector3(.039,.034,.133),GREEN)
	for i in 8:
		var q:=Vector3(9.516+i*.492,.654,1.54)
		r.box(q,Vector3(.049,.673,.057),"db4d36")
	r.box(Vector3(9.591,.971,1.554),Vector3(7.088,.039,.057),GOLD,false,0.,"warm")
	r.box(Vector3(9.591,.133,1.541),Vector3(7.219,.079,.055),NAVY)
	r.light(base+Vector3(.127,.991,.393),"ffd588",1.442,2.891)

func _baggage():
	var at:=Vector3(3.756,.0,-7.578)
	c._solid(at+U*.611,Vector3(1.846,1.215,.784))
	r.box(at+U*.396,Vector3(1.88,.123,.84),WOOD,false,0.,"oak")
	for d in [-1.,1.]:
		for q in [-1.,1.]:
			var wheel:Vector3=at+Vector3(.719*d,.207,.372*q)
			r.beam(wheel-F*.063,wheel+F*.063,.331,NAVY)
			r.beam(wheel-F*.068,wheel+F*.068,.204,RED)
			r.beam(wheel-F*.074,wheel+F*.074,.091,GOLD)
		var grip:Vector3=at+Vector3(.892*d,1.343,0.)
		for q in [-1.,1.]:
			var upper:Vector3=grip+F*.37*q
			r.beam(upper,upper-U*.972,.052,NAVY)
		r.beam(grip-F*.401,grip+F*.401,.069,NAVY)
	for j in 3:
		var case_at:=at+Vector3(.409 if j==0 else -.377,.687 if j<2 else 1.099,0.)
		r.box(case_at,Vector3(.742,.408,.651),[CHERRY,"bf7b39",GREEN][j],false,0.,"fabric")
		for d in [-1.,1.]:
			r.box(case_at+X*d*.263,Vector3(.067,.424,.672),WOOD)
			r.box(case_at+Vector3(.261*d,.042,-.346),Vector3(.096,.063,.024),GOLD)
			r.box(case_at+Vector3(.114*d,.22,0.),Vector3(.061,.082,.039),NAVY)
		r.box(case_at+U*.267,Vector3(.278,.046,.049),NAVY)
	r.piece("b",at+Vector3(.398,.715,-.354),Vector3(.209,.151,.026),WHITE,Basis(F,-.211),"plain")
	r.beam(at+Vector3(.406,.714,-.351),at+Vector3(.406,.714,-.382),.095,RED)
	for i in 123:
		var p0:=Vector3((i-61)*.376,.052,-10.887)
		c._box(p0,Vector3(.279,.012,.079),"d09135")
	for end in [-1.,1.]:
		r.light(Vector3(end*5.35,3.411,-8.229),"ffda88",1.439,4.627)

func _patina():
	# Localized heel scuffs on the timber under the booth ends. Short marks
	# follow the travel direction, with a contrasting worn inner edge.
	for pos in [Vector3(-10.629,.039,2.411),Vector3(-7.231,.039,.716),Vector3(-13.634,.039,.637),Vector3(-9.675,.039,-2.998)]:
		for i in 12:
			var scuff:Vector3=pos+Vector3(.731*cos(i*2.369),.0004*i,.64*sin(i*1.634))
			r.box(scuff,Vector3(.044,.007,.104+.091*cos(i*2.793)),"945538" if i%2 else "c0784a",false,.462*sin(i*1.146))
	for z in [6.313,-8.659]:
		for j in 5:
			var at:=Vector3(-10.338+j*5.128,.049,z)
			for i in 9:
				var scuff:=at+Vector3(.788*cos(i*2.379),.0006*i,.61*sin(i*1.497))
				r.box(scuff,Vector3(.063,.007,.168+.086*cos(i*2.231)),"bd8955" if i%2 else "cea377",false,.728*sin(i*1.879))
	for z in [7.545,-9.351]:
		for j in 8:
			var pier:=Vector3((j-3.5)*5.125,.56,z)
			for d in [-1.,1.]:
				r.box(pier+F*.403*d,Vector3(.546,.448,.044),"195052")
				r.box(pier+F*.427*d,Vector3(.419,.321,.043),JADE)
				r.piece("b",pier+F*.452*d,Vector3(.166,.177,.025),GOLD,Basis(F,PI*.25),"plain")
