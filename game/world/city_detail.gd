extends RefCounted
## Street furniture and the outdoor market at the two Old Towne corners.
## Place in world coordinates. Keep the station, quad and park axes open.
const U:=Vector3.UP
const Z:=Vector3.BACK
const X:=Vector3.RIGHT
const IRON:="393144"
const CREAM:="fff2d3"
const OXBLOOD:="8c2637"
const PINE:="175c52"
var c
var base:Transform3D

func build(campus):
	c=campus
	base=Transform3D(Basis.IDENTITY,-c.position)
	c.frame=base
	c.district=true
	for i in 4:
		c.frame=base*Transform3D(Basis(U,i*PI*.5),Vector3.ZERO)
		_arc()
		c.frame=base*Transform3D(Basis(U,i*PI*.5),-Z*57.)
		_signal(i)
	c.frame=base
	for d:float in [-1.,1.]:
		_market(d)
	# Each blade faces along the street, or back down the walk it marks.
	_guide(Vector3(-139,0,-99.5),PI*.5,"DODGE","<  DEPOT",">  WILSON FIELD")
	_guide(Vector3(-71.2,0,-99.3),PI*.5,"DODGE","<  PLAZA",">  ROSE AVE")
	_guide(Vector3(-60.5,0,-99.5),-PI*.5,"UNIVERSITY","<  ROSE AVE",">  OLD TOWNE")
	_guide(Vector3(5.43,0,-48.5),PI,"ORANGE CIRCLE","<  REC PARK",">  DEPOT")
	_guide(Vector3(-5.6,0,-36.),0.,"UNIVERSITY","<  DODGE",">  CAMBRIDGE")
	_guide(Vector3(-6.,0,35.),0.,"ORANGE CIRCLE","<  PLAZA BOOKS",">  ANTIQUES")
	_guide(Vector3(142.,0,-12.),-PI*.5,"REC PARK","<  ROSE AVE",">  LOMITA AVE")
	for d:float in [-1.,1.]:
		for j in 3:
			var p:=Vector3(10.*d,0,24.+j*8.1)
			c._palm(p,10.4+1.29*j,d*.55)
			c._flowerbed(p,.88,.84,9)
		# Shade the gaps between the shops and the next crossing.
		for j in 3:
			c._bloomtree(Vector3(d*(76+6*j),0,9.+8.7*j),8.26,j==1)
		for x in [21,46,68]:
			c._bloomtree(Vector3(d*x,0,39.),6.6,x==46)
		for z in [-44.,-32.]:
			c._palm(Vector3(d*8.95,0,z),10.21,.23*d)
		# The southern frontages flank the approach to the pool and cinema.
		for z in [61.,84.,111.,131.]:
			c._palm(Vector3(d*10.2,0,z),10.41,.46*d)
		for x in [25.,75.,125.]:
			for z in [73.,123.]:
				if z==73. and x==75. or z==123. and x==125. and d>0.:continue
				_lane(Vector3(d*x,0,z),36.)
		c._bloomtree(Vector3(110.*d,0,35.),7.82,d<0.)
	for plot in [Vector3(-75,0,84),Vector3(75,0,61),Vector3(124,0,111),Vector3(-167,0,-40)]:
		c._bloomtree(plot-X*10.,7.1,true)
		c._bloomtree(plot+X*10.,6.52,false)
		c._emit("b",plot+U*.025,Vector3(16.2,.051,3.3),"e8b792",Basis.IDENTITY,"mall")
		for side:float in [-1.,1.]:
			c._bench(base*(plot+X*5.*side+U*.05),-side*PI*.5)
			c.frame=base
		c._planter(plot)
	for p in [Vector3(-134,0,-112.5),Vector3(-118,0,-96.),Vector3(-82,0,-114.),Vector3(-81,0,-95.)]:
		c._bloomtree(p,7.63,false)
	# Include the two garden walks on the map.
	for rect:Rect2 in c.neighborhood.yards:
		var mid:=rect.get_center()
		c.walks.append(Rect2(mid.x-21,mid.y-1.2,42.,2.4))

	c._flush()
	c.frame=Transform3D.IDENTITY
	c.district=false

func _lane(q:Vector3,span:float):
	# The central back walk is only 3 metres wide between the houses.
	# Limit the shade trees and hedging to the ends of each garden.
	c._emit("b",q+U*.016,Vector3(span,.034,1.87),"d3ac89",Basis.IDENTITY,"stone")
	c.walks.append(Rect2(q.x-span*.5,q.z-.94,span,1.88))
	for d:float in [-1.,1.]:
		var p:=q+X*d*15.-Z*3.8
		c._bloomtree(p,5.7,false)
		for s:float in [1.,-1.]:
			var hedge:=q+X*(15.1*d)+Z*(2.05*s)
			c._solid(hedge+U*.536,Vector3(5.3,1.07,1.01))
			c._box(hedge+U*.55,Vector3(5.24,1.,.978),"29613e")
			for j in 5:
				c._canopy(hedge+X*(j-2.)*1.011+U*.94,Vector3(1.49,.65,1.08),"719139" if j%2==0 else "528942")

func _arc():
	# A raised quadrant of sidewalk between every pair of street mouths.
	var lo:=asin(4.5/19.4)
	var delta:=(PI*.5-2.*lo)/25.
	for i in 25:
		var b:=Basis(U,lo+(float(i)+.5)*delta)
		c._emit("b",b.z*20.6+U*(.043+.0007*(i%2)),Vector3(1.032,.053,2.48),"dec3a7",b,"stone")
		c._box(b.z*19.414+U*.061,Vector3(.876,.069,.192),"f4d2ab",b)
		if i%4==1:c._box(b.z*20.68+U*.071,Vector3(.024,.006,2.19),"987e75",b)
		if i%3==1:c._box(b.z*14.69+U*.062,Vector3(1.53,.009,.115),"f9c656",b)
	# Keep-right island and arrow on the approach. The four walking
	# crossings line up with the ramps and the central fountain.
	for x:float in [-.19,.19]:c._box(Vector3(x,.051,25.6),Vector3(.098,.007,10.7),"f5b32f")
	for j in 6:c._box(Vector3(0,.053,21.+j*.654),Vector3(.41,.004,.103),"ffd047",Basis(U,-.61))
	var tail:=Vector3(2.36,.045,26.5)
	c._box(tail,Vector3(.215,.01,2.3),CREAM)
	for d:float in [-1.,1.]:
		c._box(tail+Z*(-.675)+X*(d*.32),Vector3(.211,.011,1.28),CREAM,Basis(U,d*.59))
	var sign:=Vector3(5.13,0,21.34)
	c._cyl(sign+U*1.46,.094,2.92,IRON)
	c._solid(sign+U*1.45,Vector3(.126,2.9,.126))
	for d:float in [-1.,1.]:
		c._box(sign+U*2.276+X*(d*.312),Vector3(.129,1.26,.108),"ce3b30",Basis(Z,-d*.521))
	c._box(sign+U*2.83,Vector3(1.36,.147,.108),"ce3b30")
	for i in 13:
		c._box(sign+U*(1.893+i*.069),Vector3(.064+.079*i,.073,.071),CREAM)
	c._sign(sign+U*2.49+Z*.044,"YIELD",.226,"ae2826")

func _signal(i:int):
	var p:=Vector3(5.2,0,-5.3)
	c._round_solid(p+U*2.91,.246,5.82)
	c._cyl(p+U*.423,.426,.746,IRON)
	c._cyl(p+U*3.09,.21,6.18,IRON)
	c._beam(p+U*5.94,p+U*5.94-X*8.73,.174,IRON)
	c._beam(p+U*5.,p+U*5.93-X*1.53,.096,IRON)
	c._anchor(p+U*5.99-X*5.)
	for x:float in [-2.27,-7.93]:
		var head:=p+X*x+U*5.17
		c._box(head,Vector3(.57,1.59,.214),"272938")
		for j in 3:
			var lamp:=head+U*(.453-j*.453)+Z*.152
			var lit:bool=j==(2 if i%2==0 else 0)
			c._box(lamp+U*.177,Vector3(.382,.047,.322),IRON)
			c._emit("s",lamp,Vector3(.339,.339,.121),("4effa2" if j==2 else "ff4439") if lit else "553c3d",Basis.IDENTITY,"light" if lit else "plain")
	var plate:=p+U*5.38-X*5.
	c._box(plate,Vector3(3.31,.759,.146),CREAM)
	c._box(plate,Vector3(3.235,.671,.16),PINE)
	c._sign(plate+Z*.092,"MAPLE AVE" if i%2==0 else "GLASSELL ST",.395,CREAM)
	c._box(p+U*2.5+Z*.167,Vector3(.426,.53,.343),"20222e")
	c._sign(p+U*2.52+Z*.349,"WALK" if i%2==0 else "WAIT",.128,CREAM if i%2==0 else "ff8649")

func _guide(q:Vector3,a:float,one:String,two:String,three:String):
	c.frame=base*Transform3D(Basis(U,a),q)
	c._cyl(U*1.77,.119,3.54,IRON)
	c._round_solid(U*1.761,.178,3.52)
	c._sphere(U*3.65,Vector3.ONE*.266,"c89745")
	for j in 3:
		var p:=U*(3.18-.484*j)
		var tone:String=OXBLOOD if j==0 else PINE
		c._box(p,Vector3(3.14,.462,.137),"d8ab65")
		c._box(p,Vector3(3.077,.404,.146),tone)
		c._sign(p+Z*.081,[one,two,three][j],.303,CREAM)
	c.frame=base

func _market(d:float):
	var q:=Vector3(26.*d,0,-18.7)
	c._emit("b",q+U*.019,Vector3(30.,.05,19.74),"bc6651",Basis.IDENTITY,"coping")
	c._emit("b",q+U*.025,Vector3(29.47,.052,19.21),"eca97c",Basis.IDENTITY,"mall")
	c._emit("b",q+X*d*4.+Z*11.935+U*.033,Vector3(20.5,.042,4.312),"d9b99c",Basis.IDENTITY,"stone")
	c._emit("b",q-X*d*16.9-Z*5.+U*.034,Vector3(5.24,.046,3.362),"d9b99c",Basis.IDENTITY,"stone")
	c.walks.append(Rect2(q.x-16.,-28.6,32.,19.74))
	c._bloomtree(q+X*(d*13.1)-Z*6.2,8.64,d>0)
	c._bloomtree(q-X*(d*13.65)-Z*6.43,7.59,d<0)
	c._palm(q+X*(d*15.98)+Z*7.,10.95,.479)
	for j in 3:
		c.frame=base*Transform3D(Basis.IDENTITY,q+X*(j-1)*7.48-Z*3.69)
		_stand((3 if d>0 else 0)+j)
	c.frame=base
	for side:float in [-1.,1.]:
		var post:=q+X*11.6*side+Z*2.04
		c._cyl(post+U*2.42,.151,4.84,IRON)
		c._round_solid(post+U*2.42,.172,4.84)
		c._anchor(post+U*4.8)
		c._planter(post+Z*4.37+X*d*4.)
		c._bench(base*(q+X*side*7.+U*.05+Z*7.04),PI)
		c.frame=base
		var at:=q+X*side*6.1+Z*2.98
		c._round_solid(at+U*.482,1.63,.956)
		c._cyl(at+U*.132,.925,.216,IRON)
		c._cyl(at+U*.47,.245,.914,IRON)
		c._cyl(at+U*.888,1.59,.14,"c06a3d")
		for j in 4:
			var b:=Basis(U,j*PI*.5)
			var chair:=at+b.z*1.23
			c._cyl(chair+U*.33,.121,.623,IRON)
			c._cyl(chair+U*.62,.651,.096,PINE)
			c._round_solid(chair+U*.32,.643,.622)
	for j in 31:
		var at:=q+Vector3((j/30.-.5)*23.2,3.93+.93*pow((j/15.-1.),2.),2.04)
		if j<30:
			var next:=q+Vector3(((j+1.)/30.-.5)*23.2,3.93+.93*pow(((j+1.)/15.-1.),2.),2.04)
			c._beam(at,next,.034,IRON,"b")
		c._cyl(at-U*.092,.084,.185,IRON)
		c._emit("s",at-U*.224,Vector3(.161,.207,.161),"ffea86",Basis.IDENTITY,"light")

func _stand(i:int):
	var paint:String=[PINE,OXBLOOD,"c05c20","244b73","a72a43","237367"][i]
	var ink:String=["VALENCIA","BERRY FARM","LEMON GROVE","OLD TOWNE","ROSE & VINE","THE ORCHARD"][i]
	c._shade(Vector3.ZERO,6.25,4.)
	for d:float in [-1.,1.]:
		for z:float in [-1.46,1.46]:
			var post:=Vector3(d*2.686,1.413,z)
			c._cyl(post,.118,2.82,CREAM)
			c._solid(post,Vector3(.137,2.81,.137))
		var b:=Basis(X,d*.443)
		var at:=Vector3(0,3.143,d*.84)
		for j in 15:
			var tone:=paint if j%2==0 else CREAM
			c._box(at+X*(j-7)*.4,Vector3(.401,.075,1.872),tone,b)
			c._box(Vector3((j-7)*.4,2.618,d*1.678),Vector3(.397,.31,.079),tone)
		c._slope(at,Vector3(6.,.08,1.873),b)
		c._anchor(at+U*.19)
	c._box(Vector3(0,2.44,1.74),Vector3(4.22,.628,.097),CREAM)
	c._box(Vector3(0,2.44,1.8),Vector3(4.13,.553,.068),paint)
	c._sign(Vector3(0,2.44,1.846),ink,.415,CREAM)
	c._solid(Vector3(0,.54,1.152),Vector3(4.731,1.024,1.06))
	c._emit("b",Vector3(0,.55,1.152),Vector3(4.7,.952,1.012),"965736",Basis.IDENTITY,"wood")
	for j in 4:
		var at:=Vector3(1.16*(j-1.5),1.045,1.152)
		c._box(at,Vector3(1.101,.159,.947),"cc8343")
		for k in 2:c._box(at+Z*.473-U*(.139*k),Vector3(1.09,.12,.043),"e7a859")
		if i==4:
			c._flowerbed(at,.44,.319,12)
		else:
			var hue:String=["ff8a13","c82d3b","ffe647","7eab41","cc4211","a9be49"][(i+j/3)%6]
			for row in 4:
				for col in 5:
					var p:=at+Vector3(.208*(col-2),.115+.054*sin(col+row),.188*(row-1.5))
					c._sphere(p,Vector3(.222,.237,.216),hue)
