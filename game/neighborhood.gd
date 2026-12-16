extends RefCounted
## Subdivide avenues into residential blocks. All dimensions are measured from
## road centerlines. Every side street ends on another road, even at a T.
const EDGE := 148
const HALF := 4.5
const SETBACK := 18.
const U := Vector3.UP
const S := Vector3.BACK
const X := Vector3.RIGHT
const TRIM := "fff0d8"
const ASPHALT := "555965"
const DRIVE := "dcc9b2"
const TONES := ["edbc98","f0d8b2","9cc1b3","e5b6a1","d7d0c3","9fbbca","f4cf88","afa8ac","efddb9"]
const ROOFS := ["695052","85635a","5d5763","b65939","845950","575565"]
# Fixed, north-up game coordinates. A block has a single source for its
# road edges, pavement mouths, postal frontage and intersection blades.
const PLAN_ID:=160714
const PLAZA:=Vector2.ZERO
const AVENUES:={-148:"Rose Ave",-105:"Palm Ave",-57:"Maple Ave",0:"Chapman Ave",48:"Almond Ave",98:"Van Bibber",148:"Lomita Ave"}
const STREETS:={-148:"Cypress St",-107:"Lemon St",-99:"Lemon St",-96:"Lemon St",-66:"Olive St",-50:"Olive St",0:"Glassell St",38:"Center St",50:"Orange St",93:"Pine St",96:"Pine St",99:"Pine St",148:"Cambridge St"}
const SPURS:=[[-148.,-103.,103.,148.],[-148.,-103.,57.],[-148.,-103.,0.,103.,148.],[-148.,-103.,103.,148.]]
const COLUMNS:=[-148,-99,-50,0,50,99,148]
var outer_roads:Array[Rect2]=[]
var network:Array[Rect2]=[]
var rng := RandomNumberGenerator.new()
var garden := RandomNumberGenerator.new()
var offset:Vector2
var roads:Array[Rect2]=[]
var blocks:Array[Rect2]=[]
var lots:Array[Transform3D]=[]
var lot_width:Dictionary={}
var yards:Array[Rect2]=[]
var chosen:Array[Transform3D]=[]
var goals:Array[Vector2]=[]
var corners:Array[Vector2]=[]
var avenues:Array[int]=[]
var axis:Rect2
var c

func xyz(p:Vector2)->Vector3:return Vector3(p.x,0,p.y)
func flat(p:Vector3)->Vector2:return Vector2(p.x,p.z)
func pick(values):return values[rng.randi_range(0,values.size()-1)]

func plan(_id:=PLAN_ID):
	# Only surface and plant variation uses a seed. No property, intersection
	# or building is selected by a draw from the random number generator.
	rng.seed=PLAN_ID
	offset=Vector2(0,-94)
	axis=Rect2(-66,-148,104,91)
	avenues.assign([-148,-57,0,48,98,148])
	for z in avenues:
		if z==0:
			for d in [-1.,1.]:roads.append(Rect2(-152.5 if d<0 else 12.,-4.5,140.5,9.))
		else:roads.append(Rect2(-152.5,z-HALF,305.,9.))
	# Above the plaza, both the film school and the central pedestrian mall
	# feed into the same east–west crossing through Attallah Piazza.
	roads.append(Rect2(-148,-109.5,82,9))
	_strip(-148,-105,[-148,-107,-66])
	_strip(-105,-57,[-148,-107,-66])
	_strip(-148,-57,[38,93,148])
	_strip(-57,0,COLUMNS)
	_strip(0,48,[-148,-96,0,96,148])
	_strip(48,98,COLUMNS)
	_strip(98,148,COLUMNS)
	# Place the homes in tour order. +Z is south.
	for address in [[75,80,0],[75,-127,1],[130,-39,1],[124,130,0],[-75,66,2],[-124,-75,0]]:
		var lot:=Transform3D(Basis(U,address[2]*PI*.5),Vector3(address[0],0,address[1]))
		chosen.append(lot)
		goals.append(flat(lot*(S*SETBACK)).round())
	for j in 6:
		var x:float=roundf((COLUMNS[j]+COLUMNS[j+1])*.5)
		if j!=5:_home_lot(x,-39,2)
		if j not in [2,3]:_home_lot(x,-18,0)
		# Leave the deeper service yards at Bibber, Grand and Lomita
		# clear for the detached garage, parking aisle and rear steps.
		if j==4:_home_lot(110,18,2)
		elif j!=1:_home_lot(x,66,2)
		if j==1:_home_lot(-110,18,2)
		elif j!=4:_home_lot(x,80,0)
		if j==5:_home_lot(-166,-19,1)
		else:_home_lot(x,116,2)
		if j!=5:_home_lot(x,130,0)
	# The two shopping blocks form the south side of the Circle.
	for d in [-1.,1.]:_home_lot(130.*d,24,1 if d>0 else -1)
	_home_lot(-128.,-130,2)
	_home_lot(-87.,-130,2)
	_home_lot(-87.,-75,0)
	for x in [66.,121.]:
		for d in [-1.,1.]:
			if x==121.:_home_lot(x+d*10.75,-130,2)
			_home_lot(x+d*10.75,-75,0)
		yards.append(Rect2(x-18.5,-113.,37.,19.))
	# Register the service roads for pathfinding, map rendering and loot.
	# The train tracks themselves remain outside the road list.
	for k in 4:
		var b:=Basis(U,k*PI*.5)
		_outer(b,0.,-19.72 if k==1 else -16.25,378.,6.73 if k==1 else 8.21)
		for x in SPURS[k]:_outer(b,x,-.3,8.84,34.1)
	network=roads+outer_roads

func _outer(b:Basis,x:float,z:float,w:float,d:float):
	var center:=flat(b*Vector3(x,0,z-169.))
	var span:=flat(b*Vector3(w,0,d)).abs()
	outer_roads.append(Rect2(center-span*.5,span))

func _strip(north:int,south:int,xs:Array):
	for i in xs.size():
		var x:int=xs[i]
		var end:=-12 if x==0 and south==0 else south
		var start:=12 if x==0 and north==0 else north
		roads.append(Rect2(x-HALF,start,9.,end-start))
		if i==0:continue
		blocks.append(Rect2(xs[i-1],north,x-xs[i-1],south-north))
		corners.append(Vector2(xs[i-1]+9,north+9))

func _home_lot(x:float,z:float,quarter:int):
	var t:=Transform3D(Basis(U,quarter*PI*.5),Vector3(x,0,z))
	lots.append(t)
	lot_width[t.origin]=22.

func draw(campus):
	c=campus
	c.district=true
	garden.seed=rng.seed^125353
	var shift:=xyz(offset)
	for rect in roads:
		var long_x:=rect.size.x>rect.size.y
		var center:=xyz(rect.get_center())-shift
		var y:=.019 if long_x else .014
		c._emit("b",center+U*y,Vector3(rect.size.x,.026,rect.size.y),ASPHALT,Basis.IDENTITY,"asphalt")
	for i in avenues.size():
		var z:=avenues[i]
		# Main avenues have a painted centerline. Leave the residential lanes bare.
		if i==0 or i==avenues.size()-1:continue
		for x in range(-EDGE+8,EDGE-6,5):
			var junction:bool=z==0 and abs(x)<33
			for r in roads:
				if r.size.x<r.size.y and r.grow(4.).has_point(Vector2(x,z)):
					junction=true
					break
			if not junction:
				_stripe(Vector3(x,.04,z)-shift,2.62,.142,"ffcb55")
				c._box(Vector3(x-1.71,.046,z)-shift,Vector3(.124,.034,.106),"ffc33e")
	for rect in blocks+[axis]:
		_sidewalks(rect)
		if rect!=axis and not _on_circle(rect):_parkway(rect)
	for rect in yards:_green(rect)
	for i in lots.size():
		var lot:=lots[i]
		lot.origin-=shift
		c.frame=lot
		_home(i)
		c.frame=Transform3D.IDENTITY
	for lot in chosen:
		c.frame=Transform3D(lot.basis,lot.origin-shift)
		# Continue front paths into the strip of sidewalk at the curb.
		c._emit("b",Vector3(0,.036,12.94),Vector3(23.6,.044,1.14),DRIVE,Basis.IDENTITY,"stone")
	c.frame=Transform3D.IDENTITY
	c.district=false
	c._flush()
	c=null

func _green(rect:Rect2):
	var length:=maxf(rect.size.x,rect.size.y)
	var width:=minf(rect.size.x,rect.size.y)
	var mid:=xyz(rect.get_center()-offset)
	var basis:=Basis(U,PI*.5 if rect.size.y>rect.size.x else 0.)
	c.frame=Transform3D(basis,mid)
	# Clear route down the long axis with short split hedges along the side.
	c._emit("b",U*.018,Vector3(length+5.68,.039,2.29),"a33938",Basis.IDENTITY,"coping")
	c._emit("b",U*.027,Vector3(length+5.68,.041,1.75),"e3b99d",Basis.IDENTITY,"mall")
	for d in [-1.,1.]:
		var count:=maxi(1,roundi(length/18.))
		for j in count:
			var x:float=((j+.5)/count-.5)*length
			var hedge:=Vector3(x,.53,d*(width*.45))
			c._box(hedge,Vector3(7.3,1.06,1.11),"367046")
			c._box(hedge+U*.51,Vector3(7.35,.24,1.15),"619b43")
			c.gardens.hedgerow(c,hedge)
			c._solid(hedge+U*.132,Vector3(7.34,1.324,1.29))
			if (j+int(d))%2==0 and d>0:continue
			var tree:=Vector3(x+4.86,0,d*(width*.32))
			var h:=rng.randf_range(3.8,6.4)
			c._solid(tree+U*h*.5,Vector3(.45,h,.45))
			c._anchor(tree+U*h)
			c._emit("t",tree+U*h*.5,Vector3(.49,h,.49),"8f5d41")
			for k in 4:
				var p:=tree+Vector3(cos(k*2.4)*1.1,h+k*.49,sin(k*2.4))
				c._canopy(p,Vector3(3.61,3.58,3.6),["30774b","38883e","619934","88b339"][k])
	c.frame=Transform3D.IDENTITY

func _parkway(block:Rect2):
	# Short utility runs on the side streets. Parkways are outside the playable
	# road surface. Keep their corners and all four crosswalk approaches open.
	var mid:=xyz(block.get_center()-offset)
	var half:=(block.size.y-9.)*.5
	var n:=maxi(1,roundi(half/17.))
	var line_x:float=block.size.x*.5-4.96
	var gap:=(half*2.-15.)/n
	for j in n+1:
		var p:=mid+Vector3(line_x,0,j*gap-half+7.5)
		var h:=8.35
		c._emit("t",p+U*h*.5,Vector3(.26,h,.26),"846044")
		c._box(p+U*7.8,Vector3(1.79,.13,.14),"755043")
		c._anchor(p+U*8.21)
		if j==0:
			var tank:=p+Vector3(-.35,6.82,0)
			c._cyl(tank,.486,.852,"99a2a1")
			c._cyl(tank+U*.413,.551,.064,"555b61")
			c._cyl(tank-U*.391,.516,.065,"575761")
			c._cyl(tank+U*.532,.129,.236,"3b4351")
			c._beam(tank+U*.62,p+Vector3(-.71,8.06,0),.039,"383043","b")
		c._box(p+U*1.26,Vector3(.279,.234,.27),"f5aa4f")
		c._box(p+U*1.26,Vector3(.288,.083,.281),"413643")
		c._solid(p+U*4.,Vector3(.27,8.,.27))
		for d in [-.71,.71]:
			var tip:Vector3=p+Vector3(d,8.06,0.)
			c._cyl(tip-U*.107,.108,.246,"45404a")
			if j==n:continue
			var prior:=tip
			for k in range(1,5):
				var f:=k*.25
				var end:=tip+Vector3(0,-1.83*f*(1.-f),f*gap)
				c._beam(prior,end,.043,"454058","b")
				prior=end
	# A street light opposite the poles, illuminating the sidewalk at dusk.
	var lamp:=mid+Vector3(-line_x,0,half-8.)
	c._cyl(lamp+U*2.71,.135,5.42,"405060")
	c._cyl(lamp+U*.224,.289,.409,"354453")
	c._cyl(lamp+U*.466,.254,.077,"677581")
	c._solid(lamp+U*2.7,Vector3(.18,5.4,.18))
	c._anchor(lamp+U*5.94-X*1.29)
	c._beam(lamp+U*5.4,lamp+U*5.94-X*.97,.135,"405060")
	c._box(lamp+U*5.94-X*1.29,Vector3(.84,.15,.4),"405060")
	c._emit("b",lamp+U*5.85-X*1.29,Vector3(.73,.082,.34),"f5edcf",Basis.IDENTITY,"light")

func _stripe(at:Vector3,width:float,length:float,tone:="fcf4d7"):
	c._emit("b",at,Vector3(width,.009,length),tone,Basis.IDENTITY,"paint")

func _gutter(w:float,i:int):
	# The curb is z=0 in the local frame. All markings below use the street
	# height, so vehicles and fighters pass straight through these details.
	c._emit("b",Vector3(0,.033,.191),Vector3(w,.014,.382),"a59993",Basis.IDENTITY,"stone")
	c._box(Vector3(0,.036,.397),Vector3(w,.007,.037),"49444b")
	var drain:=Vector3(5.45-w*.5,.048,.194)
	c._box(drain,Vector3(1.224,.013,.379),"34333d")
	for j in 10:
		c._box(drain+Vector3((j-4.5)*.119,.013,0),Vector3(.042,.011,.331),"6b6867")
	if i==3:
		_stripe(Vector3(1.514-w*.5,.045,2.36),.335,3.84)
	if i==2 or i==1:
		# A ribbed steel service cover and a short line on the approach.
		var cover:=Vector3(w*.275,.037,2.08)
		c._cyl(cover,.894,.015,"30313d")
		c._cyl(cover+U*.009,.773,.014,"68646b")
		for j in range(-3,4):
			c._box(cover+Vector3(j*.092,.022,0.),Vector3(.033,.009,.674-j*j*.026),"414352")

		if i==1:
			for j in range(8,int(w)-4,7):
				var mark:=Vector3(j-w*.5,.038,.641)
				_stripe(mark,.119,.44)
				_stripe(mark+S*.21,.893,.094)

func _stop_sign(p:Vector3):
	# The octagon and street blades share the existing corner post. The sign
	# faces traffic approaching on the right side of the residential street.
	var base:=p+Vector3(.0,2.05,-.095)
	var rot:=Basis(X,PI*.5)*Basis(U,PI*.125)
	c._emit("stop",base,Vector3(1.099,.042,1.099),"e5e2d4",rot)
	c._emit("stop",base-S*.025,Vector3(1.014,.036,1.014),"c82a28",rot)
	c._sign(base-S*.052,"STOP",.348,"fff9df",PI)

func _on_circle(block:Rect2)->bool:
	return (block.end.y==0 or block.position.y==0) and (block.end.x==0 or block.position.x==0)

func _sidewalks(block:Rect2):
	var mid:=xyz(block.get_center()-offset)
	for i in 4:
		var depth:float=block.size.y if i%2==0 else block.size.x
		var w:float=(block.size.x if i%2==0 else block.size.y)-9.
		var basis:=Basis(U,PI*.5*i)
		c.frame=Transform3D(basis,mid+basis*S*(depth*.5-HALF))
		# Shorten both tangents of each corner for the curved sidewalk.
		if _on_circle(block):
			var north:=block.end.y==0
			if (i==0 and north) or (i==2 and not north) or (i==1 and block.end.x==0) or (i==3 and block.position.x==0):
				var leg:=w-15.
				var sign_x:=1. if block.position.x==0 else -1.
				if (i%2==0)==north:sign_x*=-1.
				var at:=Vector3(-sign_x*7.5,.034,-1.1)
				c._emit("b",at,Vector3(leg,.055,2.2),"ddc6ac",Basis.IDENTITY,"stone")
				continue
		_gutter(w,i)
		c.gardens.curb(c,w,i)
		var span:=w if i%2==0 else w-4.4
		c._emit("b",Vector3(0,.034,-1.1),Vector3(span,.055,2.2),"e4d8c4",Basis.IDENTITY,"stone")
		c._box(Vector3(0,.049,-.108),Vector3(w-.2,.065,.204),"f3e2ce")
		for side in [-1,1]:
			c._emit("b",Vector3((w*.5-1.55)*side,.085,-.11),Vector3(2.85,.02,.22),"ce4738",Basis.IDENTITY,"paint")
			if i%2==0:
				var pad:=Vector3((w*.5-1.91)*side,.067,-.55)
				c._box(pad,Vector3(1.22,.008,.591),"daa344")
				for j in 8:
					c._box(pad+Vector3((j-3.5)*.143,.006,0),Vector3(.061,.008,.52),"fdcd5b")
		for j in range(3,int(span)-1,3):
			c._box(Vector3(j-span*.5,.064,-1.22),Vector3(.024,.007,1.91),"ad9f96")
		if i==2:
			# Painted crossing at the west end and a paired street blade.
			var x:=w*.5-1.91
			if block.position.y>-EDGE:
				for j in 9:
					_stripe(Vector3(x,.054,.637+j*.962),2.87,.439)
			var p:=Vector3(w*.5-.91,0,-.86)
			c._cyl(p+U*1.66,.106,3.34,"506570")
			c._solid(p+U*1.56,Vector3(.16,3.12,.16))
			_stop_sign(p)
			var saved:Transform3D=c.frame
			var k:=roundi(block.position.y)
			var road:String=STREETS[roundi(block.position.x)]
			for j in 2:
				c.frame=saved*Transform3D(Basis(U,j*PI*.5),p+U*(2.93+j*.44))
				c._box(Vector3.ZERO,Vector3(2.63,.438,.094),TRIM)
				c._box(Vector3.ZERO,Vector3(2.57,.39,.106),"207158")
				var word:String=road if j else AVENUES[k]
				for d in [-1,1]:c._sign(S*d*.059,word,.279,"ffffff",0. if d==1 else PI)
			c.frame=saved
		if i==1:
			var p:=Vector3(-w*.5+1.28,0,-.75)
			c._cyl(p+U*.38,.31,.76,"d53c26")
			c._sphere(p+U*.8,Vector3(.38,.267,.38),"ff6234")
			c._beam(p+U*.54-X*.29,p+U*.54+X*.29,.21,"da3821")
			c._cyl(p+U*.188,.386,.093,"f88332")
			c._cyl(p+U*.697,.387,.065,"862e27")
			c._cyl(p+U*.946,.098,.069,"ac3724")
			for d in [-1.,1.]:
				c._emit("c",p+Vector3(d*.279,.54,0),Vector3(.242,.082,.242),"f2a137",Basis(S,PI*.5))
	c.frame=Transform3D.IDENTITY

func _plantings(tree:Vector3,side:float,purple:bool):
	# A few clumps of unmown grass at each tree well. Low profile details
	# use the same short-range vegetation batches as the central campus.
	for j in 18:
		var t:=garden.randf_range(.0,TAU)
		var p:=tree+Vector3(cos(t),0,sin(t))*garden.randf_range(.31,1.39)
		for k in 3:
			var blade:=garden.randf_range(.118,.299)
			c._emit("grass",p,Vector3(blade*.94,blade,blade),["558132","87aa3c","6fa12e"][k],Basis(U,t+k*2.4)*Basis(X,-1.08),"leaf")
	for j in 21:
		var p:=Vector3(tree.x+garden.randf_range(-2.82,2.82),.074,garden.randf_range(11.55,13.43))
		var col:String=["b862cc","ed99dc","a54cb2"][j%3] if purple else ["a4a93a","bba44f","bc8348"][j%3]
		c._emit("grass",p,Vector3(.218,.023,.135),col,Basis(U,j*2.42),"leaf")
	for j in 5:
		var stem:=Vector3(-side*(3.06+j*.744),0.,6.708)
		for k in 3:
			var tip:=stem+Vector3(cos(k*2.4)*.179,garden.randf_range(.261,.531),.149*sin(k*2.4))
			c._beam(stem,tip,.026,"4c7c2b","b")
			c._sphere(tip,Vector3(.172,.118,.176),["ff7f52","ffc841","f26c5c"][k])

func _home(i:int):
	# Variations on the low stucco bungalows around Cambridge and Lomita.
	var w:=rng.randf_range(14.3,18.)
	var h:=rng.randf_range(3.1,3.69)
	var wall:String=pick(TONES)
	var roof:String=pick(ROOFS)
	var side:=1. if rng.randf()<.5 else -1.
	c.gardens.home(c,i,w,h,side,roof)
	c._shade(Vector3.ZERO,w+3.,14.)
	c._box(U*h-S*.28,Vector3(w+.76,.23,11.26),TRIM)
	c._emit("roof",U*(h+.85)-S*.28,Vector3(11.27,1.56,w+.8),roof,Basis(U,PI*.5),"shingle")
	c._roof_mesh("roof",U*(h+.85)-S*.28,Vector3(11.27,1.56,w+.8),Basis(U,PI*.5))
	var gx:float=side*(w*.5-3.4)
	var garage:=Vector3(gx,0,6.6)
	c._emit("roof",garage+U*(h+.67)-S*1.15,Vector3(7.55,1.51,3.33),wall)
	c._roof_mesh("roof",garage+U*(h+.78)-S*1.15,Vector3(7.61,1.67,3.58))
	for d in [-1.,1.]:
		c._emit("b",garage+Vector3(1.87*d,h+.79,-1.15),Vector3(4.11,.17,3.58),roof,Basis(S,-d*.38),"shingle")
	c._box(garage+U*1.4+S*.06,Vector3(5.84,2.8,.14),TRIM)
	c._box(garage+U*1.397+S*.086,Vector3(5.46,2.73,.118),"64535b")
	for row in 5:
		var panel:=garage+U*(.32+row*.537)+S*.15
		c._box(panel,Vector3(5.3,.49,.05),"d4d3d4")
		for k in 5:
			var panel_at:=panel+Vector3((k-2)*1.047,.0,.039)
			if row==4 and i%3!=2:
				c._emit("b",panel_at,Vector3(.893,.319,.047),"455c6b",Basis.IDENTITY,"glass")
			else:
				c._box(panel_at,Vector3(.955,.376,.041),"bdaea4")
				c._box(panel_at+S*.025,Vector3(.889,.326,.047),"ece7d9")
	var vent:=garage+Vector3(0,h+.61,.561)
	c._box(vent,Vector3(.643,.577,.087),TRIM)
	for row in 4:
		c._box(vent+Vector3(0,row*.105-.159,.06),Vector3(.491,.051,.069),"524a4e")
	for d in [-1.,1.]:
		c._box(garage+Vector3(1.87*d,h+.73,.659),Vector3(4.115,.187,.133),TRIM,Basis(S,-d*.38))
		var sconce:=garage+Vector3(d*3.062,2.59,.121)
		c._box(sconce,Vector3(.214,.41,.234),"38343e")
		c._emit("b",sconce+S*.064,Vector3(.226,.238,.176),"ffcd67",Basis.IDENTITY,"light")
	c._emit("b",Vector3(gx,.041,9.93),Vector3(6.23,.052,7.05),DRIVE,Basis.IDENTITY,"stone")
	for j in 2:
		c._box(Vector3(gx+(j-.5)*2.08,.069,10.13),Vector3(.024,.006,6.53),"a49687")
		c._box(Vector3(gx,.069,8.96+j*2.13),Vector3(6.21,.006,.025),"a49687")
	c._emit("b",Vector3(-.92*side,.031,9.24),Vector3(1.71,.052,8.55),DRIVE,Basis.IDENTITY,"coping")
	c._emit("b",Vector3(-.92*side,.039,9.24),Vector3(1.319,.052,8.55),DRIVE,Basis.IDENTITY,"mall")
	var home=preload("res://world/cottage.gd").new(c,"home%02d"%i,Vector3(-w*.5,0,-5.5),Vector3(w*.5,h,6.6),wall,"ebe2ca",TRIM)
	home.build(i,w,side,pick(["863f35","4a5361","38604e","a43827"]))
	c._box(Vector3(-.92*side,.083,5.641),Vector3(1.121,.028,.479),"835053")
	c._box(Vector3(-.92*side,2.98,5.63),Vector3(2.79,.19,1.32),roof,Basis(X,.18))
	c._slope(Vector3(-.92*side,2.98,5.63),Vector3(2.79,.19,1.32),Basis(X,.18))
	for j in [-1.,1.]:
		c._box(Vector3(-.92*side+j*1.18,1.47,6.1),Vector3(.133,2.94,.133),TRIM)
	if w>15.4:
		for d in [-1.,1.]:
			var shutter:=Vector3(-side*5.04+d*2.047,1.87,5.14)
			c._box(shutter,Vector3(.46,1.65,.081),roof)
			for k in 8:
				c._box(shutter+Vector3(.0,k*.174-.59,.046),Vector3(.414,.097,.042),"634b50")
	c._anchor(Vector3(gx,h+1.5,6.63))
	if i%3==1:
		c._box(Vector3(-side*5.,.57,5.8),Vector3(4.04,1.12,1.04),"39804a")
		c._box(Vector3(-side*5.,1.12,5.8),Vector3(3.98,.24,1.),"70ad3e")
	if i%3!=0:
		var fence:=Vector3(-side*10.,.67,-1.)
		c._solid(fence,Vector3(.16,1.34,11.55))
		c._emit("b",fence,Vector3(.16,1.29,11.52),"b37955",Basis.IDENTITY,"wood")
		for row in 2:c._box(fence+U*(row*.81-.33),Vector3(.23,.13,11.66),"834e3e")
		for j in 6:c._box(fence+S*(j*2.29-5.72),Vector3(.247,1.51,.193),"885242")
	# Trim the curb with low shrubs, a letter box and a small porch step.
	# Clipped shrubs share a contiguous top, including the taller box hedge.
	var tall:=i%3==1
	c._solid(Vector3(-side*4.93,.61 if tall else .445,6.02 if tall else 6.14),
		Vector3(5.,1.22 if tall else .89,1.33 if tall else 1.04))
	var post:=Vector3(-side*2.59,0,10.76) # In the yard, clear of the sidewalk.
	c._box(post+U*.52,Vector3(.13,1.04,.13),TRIM)
	c._solid(post+U*.645,Vector3(.405,1.29,.55))
	c._box(post+U*1.12,Vector3(.45,.34,.6),"435565")
	c._box(post+U*1.17+X*.254,Vector3(.051,.267,.044),"e14d39")
	c._box(post+U*1.288+X*.254+S*.078,Vector3(.051,.106,.185),"ff5a34")
	c._box(post+U*1.131+S*.299,Vector3(.372,.256,.038),"22324a")
	c._box(post+U*1.176+S*.324,Vector3(.242,.046,.024),"b9cbd0")
	c._box(Vector3(-.92*side,.096,5.57),Vector3(2.48,.19,1.01),DRIVE)
	for j in 4:
		var hedge:=Vector3(-side*(3.1+j*1.22),.44,6.14)
		c._canopy(hedge,Vector3(1.53,.98,1.12),"619838" if j%2==0 else "478540")
		c._shade(hedge-U*.44,1.87,1.29)
	var tree:=Vector3(-side*rng.randf_range(5.8,9.2),0,9.42)
	var height:=rng.randf_range(5.1,9.6)
	_plantings(tree,side,i%6==1)
	c._solid(tree+U*height*.42,Vector3(.51,height*.84,.51))
	c._shade(tree,4.,3.5)
	c._anchor(tree+U*height)
	c._emit("t",tree+U*height*.5,Vector3(.54,height,.54),"78503b")
	if i%3==0:
		for j in 11:
			c._emit("frond",tree+U*height,Vector3.ONE*(2.3+j*.087),"50963b" if j%2 else "85b837",Basis(U,j*2.41)*Basis(X,(j%3)*.39-.33),"leaf")
	else:
		for j in 7:
			var p:=tree+Vector3(cos(j*2.4)*1.28,height-.42+(j%3)*.82,sin(j*2.4)*1.28)
			if j%2==0:c._beam(tree+U*height*.571,p,.239,"805340","t")
			c._canopy(p,Vector3(3.98,3.62,3.84),["377647","519042","84b43a"][j%3] if i%6!=1 else ["8348a2","a95bcb","be77ed"][j%3])
	if i%3==0:
		var old:Transform3D=c.frame
		var pos:=old*Vector3(gx,.066,9.892)
		c.fleet.park(pos,atan2(old.basis.z.x,old.basis.z.z),int(i/3)%8,pick(["ac3940","297d95","e2e3e4","467091","f1b644"]))
		c.frame=old
	c.fleet.residential(i,side)
