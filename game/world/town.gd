extends RefCounted
## Outer service lanes join the main grid on all four sides.
## Local +Z points toward the centre of Orange.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const RED:="9c4e36"
const IRON:="423643"
const WHITE:="f7eada"
const PAVING:="ddc6ac"
var c
var rng:=RandomNumberGenerator.new()
func paved(x:float,z:float,w:float,d:float,col:String,top:=.057,kind:="stone"):
	c._emit("b",Vector3(x,top-.032,z),Vector3(w,.064,d),col,Basis.IDENTITY,kind)
func mark(x:float,z:float,w:float,d:float,col:String,y:=.064,angle:=0.):
	c._box(Vector3(x,y,z),Vector3(w,.005,d),col,Basis(U,angle))
func pole(p:Vector3):
	c._round_solid(p+U*1.87,.225,3.75)
	c._cyl(p+U*.16,.47,.31,"b39979")
	c._cyl(p+U*1.84,.18,3.35,"837564")
	for j in 3:c._cyl(p+U*(3.26+j*.061),.28+j*.038,.072,IRON)
	c._emit("s",p+U*3.72,Vector3.ONE*.62,"fff2be",Basis.IDENTITY,"light")
func orange_tree(p:Vector3):
	c._shade(p,4.5,4.3)
	c._cyl(p+U*1.17,.284,2.34,"755137")
	c._round_solid(p+U*1.22,.33,2.44)
	c._anchor(p+U*3.31)
	for j in 5:
		var b:=Basis(U,j*2.39)
		c._canopy(p+U*(2.57+.36*(j%3))+b.z*.648,Vector3(2.43,2.08,2.51),["436732","4d7135","618237","638443","346533"][j])
		for k in 2:
			var q:=p+b.z*(1.42+k*.092)+b.x*(.43 if k else -.25)+U*(2.224+rng.randf_range(-.155,.634))
			c._sphere(q,Vector3.ONE*.197,"fd932b")
func lot(x:float,z:float,rows:int,angle:float):
	var before:Transform3D=c.frame
	c.frame=before*Transform3D(Basis(U,angle),Vector3(x,0,z))
	paved(0.,0.,rows*3.26+1.,12.1,"60616a",.049,"asphalt")
	for j in rows:
		var dx:float=(j-rows*.5+.5)*3.26
		mark(dx-1.63,-2.53,.084,5.32,WHITE)
		paved(dx,-5.11,1.69,.22,"c8c0b8",.177)
		if j%4!=1:c.fleet.at(Vector3(dx,.022,-2.36),PI if j%3 else 0.,(j+int(absf(x)))%8)
	mark(rows*1.63,-2.53,.084,5.32,WHITE)
	c.frame=before
func edge(k:int):
	var side:=Basis(U,k*PI*.5)
	c.frame=Transform3D(side,side*Vector3(0.,0.,-169.)-c.position)
	var base:Transform3D=c.frame
	# Edge sidewalk, expansion joints and storm inlets. Keep the carriageways
	# continuous past existing street mouths.
	var mouths:Array=c.neighborhood.SPURS[k].duplicate()
	mouths.sort()
	var last:=-152.5
	for x in mouths+[156.92]:
		var curb:float=x-4.42
		if curb>last+.1:
			paved((last+curb)*.5,14.895,curb-last,3.19,PAVING,.068)
			for j in range(ceili(last/2.51),ceili(curb/2.51)):mark(j*2.51,14.895,.021,3.18,"ab9384",.071)
		last=x+4.42
	for x in range(-143,144,22):
		if k==0 and x>-90 and x<55 or k==2 and abs(x)<90 or k==1 and x> -84:continue
		if absf(absf(x+5.)-103.)<5. or absf(x+5.)>143.:continue
		pole(Vector3(x,0,13.12))
		paved(x+5.,16.19,1.28,.61,IRON,.073)
		for m in 7:mark(x+4.49+.17*m,16.19,.048,.57,"937c77",.079)
	for j in range(-151,152,5):
		if k==2 and abs(j)<22:continue
		mark(j,21.,2.25,.088,"ddaa48",.037)
	for x in [-146.,-92.,-17.,82.,146.]:
		if k==2 and absf(x)<24.:continue
		for m in 9:mark(x,16.9+m*1.03,2.34,.468,"ede4cc",.042)
	# Narrow two-way outer lanes run behind the new shops. End at the
	# depot tracks. Keep these streets out of the arena objective table.
	if k!=1:
		paved(0.,-16.25,378.,8.21,"585765",.026+.002*k,"asphalt")
		for j in range(-35,36):mark(j*5.07,-16.25,2.47,.084,"e2ad41",.04)
		paved(0.,-21.46,378.,2.16,PAVING,.051)
	else:
		paved(0.,-19.72,378.,6.73,"555660",.018,"asphalt")
		paved(0.,-14.1,378.,4.17,"9f8671",.033)
		for j in range(-187,188):paved(j,-14.1,.217,3.62,"714b3b",.092,"wood")
		for d in [-1.,1.]:paved(0,-14.1+.835*d,378.,.124,"695f5b",.159,"steel")
	for x in mouths:
		paved(x,-.3,8.84,34.1,"595864",.031+.0007*k,"asphalt")
		for d in [-1.,1.]:
			paved(x+d*5.54,.56,2.24,25.16,PAVING,.075)
			for m in 9:mark(x+d*5.54,-9.+m*2.51,2.234,.02,"a18378",.082)
		for j in 6:mark(x,11.69-4.41*j,.088,2.067,"e9b343",.04)
		var sign:=Vector3(x+5.31,0,12.24)
		c._cyl(sign+U*1.628,.08,3.256,IRON)
		c._box(sign+U*3.048,Vector3(2.91,.452,.121),"166554")
		c._sign(sign+Vector3(0,3.05,.07),["ROSE AVE","CYPRESS ST","LOMITA AVE","CAMBRIDGE ST"][k],.28,WHITE)
		c._sign(sign+Vector3(0,3.05,-.07),["ROSE AVE","CYPRESS ST","LOMITA AVE","CAMBRIDGE ST"][k],.28,WHITE,PI)
	# Citrus windbreaks and allotments, irrigation lines between rows.
	for x in [-130.,119.,-88.,83.]:
		if k==0 and x==-88.:continue
		for j in 4:
			var dx:float=x+5.23*j
			if k==1 and dx> -84.:continue
			if k==2 and absf(dx)<94.:continue
			if absf(dx-103.)<7.7 or absf(dx+103.)<7.7:continue
			paved(dx,.51,.137,21.88,"9b8053",.024)
			for m in 4:orange_tree(Vector3(dx,0,-7.62+5.38*m))
	for x in [-142.,-110.,-95.,-64.,-43.,-24.,-4.,19.,39.,61.,78.,110.,142.]:
		if (k==0 and x<56. and x> -87.) or (k==2 and absf(x)<90.) or (k==1 and x> -84.):continue
		c._palm(Vector3(x,0,12.14),rng.randf_range(8.5,13.54),.5)
	for j in 4:
		var corner:=Vector3(161.+j*6.5,0,6.8-j*2.32)
		c._bloomtree(corner,8.43+.67*j,j%2==0)
		c.frame=base
	if k==0:
		lot(1.,.53,7,0.)
		for j in 5:c.fleet.at(Vector3(-57.+j*6.91,.011,17.96),PI*.5,[1,2,5,0,4][j])
		for x in [13.,58.,68.,-92.]:c._bloomtree(Vector3(x,0,-4.91),8.26,false)
	elif k==1:
		lot(-12.,.44,7,0.)
		for j in 4:orange_tree(Vector3(70.+j*4.3,0,7.8))
		for j in 4:c.fleet.at(Vector3(54.-j*7.,.011,17.96),PI*.5,[0,1,4,5][j])
	elif k==3:
		lot(-60.,0.,4,0.)
		lot(64.6,0.,5,0.)
	c.frame=Transform3D.IDENTITY

func build(campus):
	c=campus
	rng.seed=312567
	c.district=true
	for k in 4:
		edge(k)
		c._flush()
	c.frame=Transform3D(Basis(U,PI),-c.position)
	preload("res://world/plaza_park.gd").new().build(self)
	c._flush()
	c.frame=Transform3D.IDENTITY
	c.district=false

