extends RefCounted
## Measurements are in each building's original local coordinates.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const BRICK:="c0614e"
const CREAM:="f4e3c7"
const INK:="253b46"
const WALNUT:="714232"
const TEAL:="295867"
const RED:="9e2943"
var c
var r
var route:=[]
var floor_y:=0.
func _init(campus):
	c=campus
	r=c.rooms
func go(x:float,z:float):
	route.append(Vector3(x,floor_y,z))
func see(title:String,x:float,z:float,tx:float,tz:float,dy:=1.4):
	go(x,z)
	r.room(title,route.back(),Vector3(tx,floor_y+dy,tz))
func prop(kind:String,x:float,z:float,yaw:=0.,tone:=WALNUT,accent:=CREAM,dy:=0.):
	r.prop(kind,Vector3(x,floor_y+dy,z),yaw,tone,accent)
func trim(x:float,z:float,y:float,w:float,h:float,d:float,tone:String):
	r.box(Vector3(x,y,z),Vector3(w,h,d),tone,false,0.,"oak")
func wall(x:float,z:float,bottom:float,top:float,w:float,d:float,tone:=BRICK,kind:="brick"):
	if top-bottom>.001 and w*d>0.:r.wall(Vector3(x,(top+bottom)*.5,z),Vector3(w,top-bottom,d),tone,kind)
func slab(x0:float,x1:float,z0:float,z1:float,y:float,tone:String,kind:="oak"):
	r.slab(Vector3((x1+x0)*.5,y-.115,(z0+z1)*.5),Vector3(x1-x0,.23,z1-z0),tone,kind)
func pane(at:Vector3,w:float,h:float,bottom:float,top:float,yaw:=0.):
	var b:=Basis(U,yaw)
	for span in [[bottom,at.y-h*.5],[at.y+h*.5,top]]:
		var dy:float=span[1]-span[0]
		if dy<=.001:continue
		var center:=Vector3(at.x,(span[0]+span[1])*.5,at.z)
		var size:=Vector3(w,dy,.23)
		c._emit("b",center,size,BRICK,b,"brick")
		c._slope(center,size,b)
	r.window(at,w,h,yaw,CREAM)
func row(x0:float,x1:float,z:float,xs:Array,w:float,y:float,h:float,bottom:float,top:float,back:=false):
	var cursor:=x0
	for x in xs:
		var left:float=x-w*.5
		wall((left+cursor)*.5,z,bottom,top,left-cursor,.23)
		pane(Vector3(x,y,z),w,h,bottom,top,PI if back else 0.)
		cursor=x+w*.5
	wall((cursor+x1)*.5,z,bottom,top,x1-cursor,.23)
func rail(a:Vector3,b:Vector3):
	r.beam(a+U*1.026,b+U*1.026,.089,WALNUT)
	r.beam(a+U*.338,b+U*.338,.04,INK)
	var count:=ceili(a.distance_to(b)/.422)
	for j in count+1:
		var p:=a.lerp(b,float(j)/count)
		r.beam(p,p+U*1.028,.037,INK)
	c._slope((a+b)*.5+U*.49,Vector3(.084,.98,a.distance_to(b)),Basis(Quaternion(Z,a.direction_to(b))))
func lamp(x:float,z:float,y:float,tone:="ffe2b4",radius:=7.):
	var at:=Vector3(x,y,z)
	r.beam(at,at+U*.49,.039,INK)
	r.cyl(at,.72,.183,"ae7941")
	r.box(at-U*.107,Vector3(.42,.055,.42),tone,false,0.,"warm")
	r.light(at-U*.23,tone,1.08,radius)

func library():
	r.begin("library",Vector3(-14.,0.,-6.44),Vector3(14.,13.5,6.6))
	var circle:=Vector3(-10.72,0,2.79)
	var h:=[.59,5.02,9.72,13.165]
	c._footprint(Vector3(3.1,4.925,-.65),Vector3(21.9,9.85,11.6))
	c._footprint(Vector3(-10.9,4.925,-2.18),Vector3(6.2,9.85,8.44))
	c._footprint(Vector3(-1.43,3.815,6.),Vector3(11.49,7.63,1.8))
	c._footprint(circle+U*6.3,Vector3(6.6,12.6,6.6))
	c._solid(Vector3(-1.43,.293,5.54),Vector3(11.8,.586,.91),false)
	c._slope(Vector3(-1.43,.23,6.78),Vector3(11.8,.136,1.77),Basis(X,atan2(.59,1.61)))
	for d in [-1.,1.]:
		c._solid(Vector3(-1.43+5.05*d,3.76,5.98),Vector3(1.37,7.52,1.78),false)
		for x in [2.54,3.37]:c._round_solid(Vector3(-1.43+x*d,3.38,6.24),.64,5.65,false)
	for j in 4:
		var y:float=h[j]
		var start:float=-14. if j<3 else -7.89
		var end:float=5.1 if j<3 else 3.55
		var tone:String=["d3b185","bf9165","a17756","f6dfc2"][j]
		if j!=1 and j!=2:slab(start,14,-6.4,minf(end,2.79),y,tone)
		else:
			slab(start,9.25,-6.4,2.79,y,tone)
			slab(11.78,14.,-6.4,2.79,y,tone)
			slab(9.25,11.78,-6.4,-3.42,y,tone)
			# Returning from the last flight the stair well is open only at its head.
			rail(Vector3(9.31,y,-3.47),Vector3(9.31,y,2.82))
			rail(Vector3(11.72,y,-3.47),Vector3(11.72,y,2.82))
			if j==2:rail(Vector3(9.32,y,2.83),Vector3(11.73,y,2.83))
		slab(-10.72 if j<3 else start,14.,2.79,end,y,tone)
		if j<3:
			c._emit("round",circle+U*(y-.106),Vector3(6.51,.2,6.51),tone,Basis.IDENTITY,"oak")
			c._round_solid(circle+U*(y-.106),6.51,.2,false)
		if j==3:break
		floor_y=y
		var top:float=h[j+1]
		var middle:float=[2.16,6.88,11.15][j]
		var dz:float=5.0 if j<2 else 3.44
		wall(13.89,(dz-6.4)*.5,y-.59,top,.22,dz+6.4)
		wall(start+.11,(-6.4+(2.79 if j<2 else dz))*.5,y-.59,top,.22,9.19 if j<2 else 9.84)
		row(start,14.,-6.29,[-12.,-9.,-6.,-3.,0.,3.,6.,9.,12.] if j<2 else [-6.,-3.,0.,3.,6.,9.,12.],1.88,middle,2.24 if j<2 else 1.54,y-.59,top,true)
		if j<2:
			row(3.48,14.,dz,[5.54,7.94,10.34,12.74],1.81,middle,2.28,y-.59,top)
			if j==0:
				wall(-7.18,5.,0,top,2.58,.23)
				wall(3.27,5.,0,top,.45,.23)
				r.door(Vector3(-1.43,y,5.034),3.,2.81,INK,0.,true)
				wall(-1.43,5.,y+2.81,top,3.,.23,INK,"steel")
				for d in [-1.,1.]:pane(Vector3(-1.43+2.99*d,2.47,5.),2.98,3.66,.0,top)
			else:row(-8.47,3.48,dz,[-5.43,-3.43,-1.43,.57,2.57],1.78,7.19,1.61,y,top)
			r.stair(Vector3(10.51,y,2.79),2.47,6.21,top-y,0.,WALNUT)
			for x in [9.32,11.7]:rail(Vector3(x,y,2.79),Vector3(x,top,-3.42))
		else:
			row(-7.89,14.,dz,[-6.1,-3.81,-1.52,.77,3.06,5.35,7.64,9.93,12.22],1.58,11.11,1.61,y,top)
			wall(-9.23,3.52,y,12.62,2.87,.22)
			wall(-10.66,1.88,y,12.62,.22,3.31)
			wall(-9.0,.21,y,12.62,3.48,.2)
		if j<2:
			for k in 6:
				var a:float=(-3.5+k)*PI*.125
				var b:=Basis(U,a)
				var pos:=circle+b.z*3.195
				pane(pos+U*middle,1.278,2.,y-.59,top,a)
				c._emit("b",pos+U*((y+top)*.5)+b.x*.622,Vector3(.119,top-y,.287),BRICK,b,"brick")
			prop("rug",-10.5,2.,0.,TEAL,"d8ad56")
			for k in 4:
				var a:float=(-2.5+k)*PI*.19
				var loc:=circle+Basis(U,a).z*2.05
				prop("chair",loc.x,loc.z,a+PI,TEAL if not j else RED)
			prop("table",-10.93,2.72,0.)
			prop("plant",-13.24,1.95,0.,TEAL)
			for k in 3:
				prop("book",-10.29,2.53,k*.23,INK if k else RED,CREAM,.79+k*.051)
			prop("book",-10.96,2.69,.36,RED,CREAM,.79)
			lamp(-10.74,2.6,top-.59)
		for x in ([-12.9,-11.4,-9.9,-8.4,-6.9,-5.4] if j<2 else [-6.9,-5.4,-3.9,-2.4]):
			for z in [-5.65,-3.31]:
				prop("shelf",x,z,0.,WALNUT if not j else TEAL)
				if z>-4.:prop("shelf",x,z-.46,PI,INK)
		for x in [2.84,6.61]:
			for z in [-4.36,1.5]:
				prop("table",x,z,0.,WALNUT,CREAM)
				prop("chair",x-.22,z+1.,PI,[INK,RED,TEAL][j])
				prop("chair",x+.24,z-.97,0.,TEAL)
				if j==2 and z>0.:
					exhibit(Vector3(x,y+.787,z),x<4.)
				elif j==1:
					reader(Vector3(x,y+.786,z),x>5.)
				else:
					prop("book",x+.33,z,.4,RED if z>0 else TEAL,CREAM,.789)
					prop("mug",x-.52,z,.34,CREAM,INK,.786)
					banker(Vector3(x+.706,y+.784,z-.105))
		if j==0:
			for n in 2:prop("counter",-2.26+n*1.62,-2.82,0.,TEAL)
			r.label(Vector3(-1.45,y+.995,-2.42),"B O R R O W   +   R E T U R N",.137,CREAM)
			for n in 6:prop("book",-2.32,-2.82,.12*n,RED if n%2 else INK,CREAM,.94+n*.052)
			reader(Vector3(-.946,y+.94,-2.79),false)
			card_index(Vector3(-3.995,y,-5.751))
			card_index(Vector3(-2.441,y,-5.751))
			for j2 in 2:
				r.box(Vector3(-1.441,y+.625+.365*j2,-2.449),Vector3(1.53,.292,.036),INK,false)
			r.label(Vector3(-1.442,y+.621,-2.42),"LEATHERBY",.172,CREAM)
		else:
			prop("rug",-.3,.15,0.,RED if j==2 else TEAL)
			prop("sofa",-.26,-2.78,0.,TEAL if j==2 else RED)
		for z in [-2.71,2.04]:
			for x in [-3.81,4.57]:
				var stack:=Vector3(x,top-.93,z)
				r.beam(stack,stack+U*.74,.028,INK)
				trim(x,z,top-.94,2.73,.461,.113,TEAL)
				r.label(stack+Z*.075,["BOOK RETURNS","STUDY ROOMS","SPECIAL COLLECTIONS"][j] if x<0. else "STAIRS   →",.2,CREAM)
		for x in [-5.,-.8,4.28,10.52]:
			lamp(x,-2.95,top-.49,"ffe3b5",6.85)
			lamp(x,1.55,top-.49,"ffeaca",6.85)
		r.label(Vector3(8.31,y+2.47,-6.137),["01   CIRCULATION","02   HUMANITIES","03   SPECIAL COLLECTIONS"][j],.298,TEAL)
		prop("plant",12.94,-5.5)
	floor_y=0.
	go(-1.43,9.3)
	floor_y=.59
	go(-1.43,4.)
	see("Circulation",-1.43,.05,-1.45,-3.6)
	see("Stacks",-5.44,-.98,-10.22,-4.57)
	see("Rotunda",-8.82,1.18,-11.25,3.17)
	go(-6.68,-.77)
	go(8.18,-.92)
	go(8.18,3.77)
	go(10.51,3.77)
	for j in 2:
		go(10.51,2.75)
		floor_y=h[j+1]
		go(10.51,-3.62)
		go(10.51,-4.54)
		go(8.17,-4.54)
		see("Humanities" if not j else "Rare books",8.17,-.94,-3.,-2.42)
		if j==0:see("Reader",6.1,-.92,6.58,1.42,.944)
		else:
			see("Survey",6.1,-.92,6.58,1.42,.89)
			see("First edition",2.837,-.92,2.84,1.42,.91)
		go(-5.54,-.94)
		if not j:
			see("Round table",-9.33,.43,-11.11,3.34)
			go(-6.55,-.9)
			go(8.17,-.94)
			go(8.17,3.77)
			go(10.51,3.77)
	var back:=route.slice(0,-1)
	back.reverse()
	route.append_array(back)
	r.route(route)
	r.end()


func memorial():
	r.begin("memorial",Vector3(-26.,0.,-14.),Vector3(26.,12.,.5))
	c._footprint(Vector3(0,6.05,-7),Vector3(52,12.1,14))
	slab(-26.,26.,-14.,0.,2.1,"c89a62")
	slab(-26.,26.,-14.,0.,12.09,"ebd9bf","plaster")
	wall(0,-13.87,1.,12.,52.,.26)
	slab(-9.,9.,-3.32,0.,6.91,"a86645")
	rail(Vector3(-9.,6.91,-3.335),Vector3(9.,6.91,-3.335))
	var x0:=-8.35
	for x in [-4.7,0.,4.7]:
		var left:float=x-1.3
		wall((x0+left)*.5,.17,2.1,6.91,left-x0,.66,"edc2a0","plaster")
		wall(x,.17,5.44,6.91,2.6,.66,"edc2a0","plaster")
		r.door(Vector3(x,2.1,.484),2.6,3.34,"70391e",0.,true)
		x0=x+1.3
	wall((x0+8.35)*.5,.17,2.1,6.91,8.35-x0,.66,"edc2a0","plaster")
	row(-8.35,8.35,.39,[-4.7,0.,4.7],2.38,8.96,2.93,6.91,12.)
	# The balcony and the two foyer wings share a U-shaped upper landing.
	for d:float in [-1.,1.]:
		wall(25.88*d,-7.,1.,12.,.24,14.)
		var a:=minf(d*8.35,d*26.)
		var b:=maxf(d*8.35,d*26.)
		var windows:=[10.2*d,13.33*d,16.46*d,19.59*d,22.72*d]
		if d<0:windows.reverse()
		row(a,b,-.11,windows,1.655,4.13,2.98,1.36,6.91)
		row(a,b,-.11,windows,1.655,9.15,2.98,6.91,12.)
		for edges in [[9.,21.5,-14.,0.],[24.43,26.,-14.,0.],[21.5,24.43,-14.,-9.71],[21.5,24.43,-2.22,0.]]:
			slab(minf(d*edges[0],d*edges[1]),maxf(d*edges[0],d*edges[1]),edges[2],edges[3],6.91,"ae7451")
		rail(Vector3(d*9.,6.91,-13.88),Vector3(d*9.,6.91,-3.33))
		r.stair(Vector3(d*22.96,2.1,-2.22),2.93,7.49,4.81,0.,WALNUT)
		for x:float in [21.58,24.37]:
			rail(Vector3(d*x,2.1,-2.22),Vector3(d*x,6.91,-9.71))
			rail(Vector3(d*x,6.91,-2.22),Vector3(d*x,6.91,-9.71))
		rail(Vector3(d*21.57,6.91,-2.22),Vector3(d*24.39,6.91,-2.22))
		# Acoustic walls, box seating drapes and warm sconces.
		wall(9.1*d,-8.94,2.1,6.91,.23,9.86,WALNUT,"wood")
		for k in 6:
			var z:float=-4.44-k*1.68
			trim(8.93*d,z,6.88,.34,9.25,.186,"a76a35")
			r.box(Vector3(d*8.77,5.2,z),Vector3(.16,.739,.163),"ffd177",false,0.,"warm")
			r.box(Vector3(d*8.77,10.2,z),Vector3(.16,.739,.163),"ffd177",false,0.,"warm")
			if k%2==0:r.light(Vector3(8.21*d,5.32,z),"ffc981",1.37,4.55)
		for j in 5:
			for k in 6:
				var x:float=d*(1.59+k*.882)
				var z:float=-4.28-j*1.14-.22*cos(k*.42)
				var p:=Vector3(x,2.1,z)
				r.box(p+U*.483,Vector3(.712,.24,.56),RED,false,0.,"fabric")
				r.box(p+U*.274,Vector3(.61,.46,.47),WALNUT)
				r.box(p+Z*.31+U*.761,Vector3(.721,.923,.174),"7c1e33",false,0.,"fabric")
				for side in [-1.,1.]:
					trim(x+.378*side,z,2.79,.068,.082,.672,WALNUT)
			c._solid(Vector3(3.79*d,2.68,-4.31-j*1.14),Vector3(5.33,1.16,.699),false)
		# House-left is a rehearsal studio. House-right displays old programs.
		for level in 2:
			floor_y=2.1+level*4.81
			for x:float in [11.25,16.84,22.7]:
				for z in [-2.34,-10.5]:lamp(x*d,z,floor_y+4.19)
			prop("rug",15.*d,-8.39,0.,TEAL if d<0 else RED)
			if d>0. or not level:
				for j in 3:
					var poster:=Vector3(d*(11.6+3.2*j),floor_y+2.07,-13.699)
					r.box(poster,Vector3(1.69,1.262,.076),WALNUT,false,0.,"oak")
					r.box(poster+Z*.046,Vector3(1.609,1.178,.024),CREAM)
					r.piece("litho",poster+Z*.065,Vector3(1.464,1.056,.02),TEAL if j%2 else RED,Basis.IDENTITY,"plain")
					r.batches.litho[-1][2]=[1,8,3][j] if d<0. else ([0,2,9][j] if level else [4,5,6][j])
			if level:
				prop("sofa",14.*d,-10.87,0.,TEAL if d<0 else RED)
				prop("sofa",16.*d,-6.1,PI,RED if d<0 else TEAL)
				prop("table",15.*d,-8.39)
				for j in 3:prop("book",(14.42+j*.51)*d,-8.41,.164*j,TEAL if j else RED,CREAM,.79)
				prop("plant",10.3*d,-12.21)
				if d<0:
					for n in 4:
						prop("chair",-11.17-1.91*n,-12.95,0.,INK)
						var vanity:=Vector3(-11.17-1.91*n,8.68,-13.55)
						r.box(vanity,Vector3(1.55,1.42,.11),"a8b9b2",false,0.,"steel")
						for m in 5:
							for side in [-1.,1.]:
								r.box(vanity+Vector3(.72*side,.269*m-.56,.13),Vector3.ONE*.119,"ffdc89",false,0.,"warm")
				else:
					for n in 5:
						var plinth:=Vector3(10.69+n*2.08,7.584,-12.11)
						r.box(plinth,Vector3(.92,1.34,.82),CREAM,true,0.,"plaster")
						for m in 4:
							r.box(plinth+U*(.72+m*.184),Vector3(.67-m*.115,.207,.651-m*.101),[RED,TEAL,WALNUT][n%3],false,.821*m,"steel")
			elif d<0:
				# Upright piano, ivory naturals, ebony sharps and a rehearsal score.
				prop("chair",-15.,-10.95,PI,INK)
				var piano:=Vector3(-15.,2.1,-12.53)
				r.box(piano+U*.68,Vector3(2.85,1.36,.67),INK,true,0.,"oak")
				trim(-15.,-12.,2.84,2.84,.148,.57,"1f1922")
				for k in 39:
					var key:=piano+X*(k-19)*.066
					r.box(key+Vector3(0,.847,.51),Vector3(.063,.074,.45),CREAM)
					if k%7 not in [2,6]:r.box(key+Vector3(.032,.91,.388),Vector3(.042,.054,.302),"231d23")
				for j in 6:
					prop("chair",-12.-1.11*j,-6.28,PI,TEAL)
					music(Vector3(-12.-1.11*j,2.1,-7.13))
				for j in 3:r.box(piano+Vector3((j-1)*.178,.074,.495),Vector3(.074,.068,.234),"be9746",false,0.,"steel")
			else:
				for j in 4:
					var p:=Vector3(11.16+j*2.36,2.1,-10.39)
					r.box(p+U*.515,Vector3(1.48,1.03,.668),WALNUT,true,0.,"oak")
					r.cyl(p+U*1.103,.57,.145,INK)
					r.cyl(p+U*1.419,.124,.65,"f1be55")
					r.ball(p+U*1.76,Vector3(.57,.442,.57),"f6b340")
					r.label(p+Vector3(0,.678,.346),str(1933+21*j),.202,CREAM)
			r.label(Vector3(d*14.87,floor_y+3.22,-13.63),("GREEN ROOM" if d<0 else "ALUMNI GALLERY") if level else ("REHEARSAL" if d<0 else "FOUNDERS"),.413,CREAM)
		for k in 12:
			r.cyl(Vector3(d*(5.23+k*.3),6.22,-11.97+cos(k*.58)*.156),.45,7.79,RED if k%2 else "82162d")
	organ()
	# A shallow ramp up to a rostrum behind the seating.
	slab(-5.4,5.4,-13.76,-10.97,2.72,WALNUT)
	r.stair(Vector3(0,2.1,-9.51),2.21,1.46,.62)
	r.box(Vector3(0,2.117,-5.1),Vector3(2.13,.033,8.87),RED,false,0.,"rug")
	trim(0,-13.69,6.34,10.8,7.59,.122,"543549")
	r.label(Vector3(0,7.04,-13.6),"C H A P M A N",.876,CREAM)
	r.label(Vector3(0,6.31,-13.6),"F O U N D E D    1 8 6 1",.337,"f4b65a")
	r.box(Vector3(-2.73,3.277,-12.33),Vector3(.809,1.11,.636),WALNUT,true,0.,"oak")
	r.beam(Vector3(-2.7,3.8,-12.34),Vector3(-2.63,4.13,-12.58),.037,INK)
	for z in [-2.4,-7.8,-11.34]:
		for x in [-4.3,0.,4.3]:
			lamp(x,z,11.21,"ffe6b4",11.)
			if z<-8.:r.light(Vector3(x,6.,-10.68),"ffe790",2.03,6.32)
	for x in [-4.7,0.,4.7]:lamp(x,-1.96,6.26)
	floor_y=0.
	go(0.,8.06)
	floor_y=2.1
	go(0.,4.81)
	see("Orchestra",0.,-2.38,0.,-11.65,3.04)
	go(0.,-9.51)
	floor_y=2.72
	see("Stage",0.,-11.71,0.,-3.12,2.79)
	see("Pipes",.472,-11.55,3.711,-13.27,2.71)
	floor_y=2.1
	go(0.,-9.49)
	go(0.,-2.1)
	go(-11.,-2.1)
	see("Piano",-11.,-8.48,-15.,-12.53)
	see("Sheet music",-11.127,-7.18,-12.,-7.18,1.115)
	go(-11.,-8.48)
	go(-11.,-1.17)
	go(-22.96,-1.17)
	go(-22.96,-2.23)
	floor_y=6.91
	go(-22.96,-11.)
	go(-19.49,-11.)
	see("Green room",-19.49,-7.49,-12.,-9.42)
	go(-19.49,-1.67)
	see("Dress circle",0.,-2.67,0.,-12.77,-1.48)
	go(19.49,-1.67)
	see("Gallery",19.49,-7.9,12.5,-11.68)
	go(19.49,-11.)
	go(22.96,-11.)
	floor_y=2.1
	go(22.96,-1.29)
	go(19.49,-1.29)
	see("Founders",19.49,-7.78,13.11,-10.39,1.37)
	go(19.49,-1.86)
	go(4.7,-1.86)
	go(4.7,4.51)
	floor_y=0.
	go(4.7,8.12)
	r.route(route)
	var reverse:=route.duplicate()
	reverse.reverse()
	for pt in [0,1,2]:
		reverse[pt].x=-4.7
	r.route(reverse)
	r.end()



func music(p:Vector3):
	r.cyl(p+U*.588,.026,1.163,INK)
	for j in 3:r.beam(p+U*.287,p+Basis(U,j*TAU/3.).z*.273,.036,INK)
	var stand:=p+U*1.182
	var b:=Basis(X,-.313)
	r.piece("b",stand,Vector3(.621,.401,.029),INK,b,"steel")
	for side in [-1.,1.]:
		var page:=stand+b*Vector3(.135*side,.0,.024)
		r.piece("b",page,Vector3(.261,.371,.014),CREAM,b,"plain")
		for j in 4:
			r.piece("b",page+b*Vector3(0,.115-.071*j,.009),Vector3(.216,.014,.005),"71645d",b,"plain")
			for k in 3:r.piece("b",page+b*Vector3(-.079+k*.066,.127-.071*j,.012),Vector3(.01,.035,.005),INK,b,"plain")

func organ():
	for d in [-1.,1.]:
		var box:=Vector3(d*3.891,5.322,-13.323)
		r.box(box,Vector3(2.18,5.24,.551),WALNUT,true,0.,"oak")
		r.box(box+Z*.288+U*.288,Vector3(1.97,4.267,.018),"391b25")
		for j in 13:
			var p:=box+Vector3((j-6)*.149,-1.639,.402)
			var height:=2.5+1.38*absf(sin((j+.0)*.298+.407))+.198*cos(j*1.35)
			r.cyl(p+U*height*.5,.144,height,"d5b17d" if j%2 else "f5d496")
			r.cyl(p+U*(height-.059),.151,.071,"95653e")
			r.box(p+Z*.072+U*.487,Vector3(.082,.065,.021),"583b3e")
		for j in [-1.,1.]:
			r.box(box+X*j*1.079+Z*.334,Vector3(.121,5.268,.198),"ba854e",false,0.,"oak")
			r.box(box+U*j*2.52+Z*.331,Vector3(2.477,.161,.36),"d6a65f")
		r.box(box+Z*.329-U*1.699,Vector3(2.16,.12,.37),"bd823e")
	for j in 21:
		var t:=float(j-10)/10.
		r.box(Vector3(t*4.971,9.819+sin(t*7.87)*.174,-12.95),Vector3(.517,1.234+.537*cos(t*7.44),.218),RED if j%2 else "79142e",false,0.,"fabric")
		r.box(Vector3(t*4.971,9.206-.266*cos(t*7.44)+sin(t*7.87)*.174,-12.95),Vector3(.517,.065,.231),"e9a647")

func banker(p:Vector3):
	r.cyl(p+U*.022,.217,.042,"916139")
	r.cyl(p+U*.194,.027,.331,"a67b4c")
	r.ball(p+U*.357,Vector3(.351,.181,.178),"15795f")
	r.box(p+U*.307,Vector3(.294,.034,.156),"fdd79a",false,0.,"warm")

func reader(p:Vector3,notes:bool):
	# A public catalogue terminal, or a reader annotating an article.
	var base:=p+U*.021
	r.box(base,Vector3(.58,.041,.368),"323037",false,0.,"steel")
	for j in 5:r.box(base+Vector3(0.,.022,.04*j-.109),Vector3(.47,.008,.022),"979494")
	var screen:=base+U*.21+Z*.195
	r.box(screen,Vector3(.599,.399,.033),"2d2c3b")
	r.box(screen-Z*.019,Vector3(.549,.35,.011),"8bcdce",false,0.,"warm")
	for j in 5:
		r.box(screen+Vector3(-.041,.124-.058*j,-.026),Vector3(.394-.11*sin(j),.02,.006),INK)
	if notes:
		prop("book",p.x+.514,p.z,.33,"523546",CREAM,.789)
		banker(p-X*.692)
	else:
		r.box(p+Vector3(.511,.076,.0),Vector3(.216,.147,.262),"f4e5c6")
		r.box(p+Vector3(.511,.157,.0),Vector3(.143,.017,.262),"6b8486")

func card_index(p:Vector3):
	r.box(p+U*.638,Vector3(1.52,1.276,.677),WALNUT,true,0.,"oak")
	for i in 20:
		var q:=p+Vector3((i%5-2)*.292,.227+(i/5)*.281,.361)
		r.box(q,Vector3(.272,.256,.081),"b06c43",false,0.,"oak")
		r.box(q+Z*.047+U*.042,Vector3(.171,.083,.022),CREAM)
		r.box(q+Z*.063-U*.039,Vector3(.086,.042,.061),"dfad5d")

func exhibit(p:Vector3,book:bool):
	r.box(p+U*.017,Vector3(1.348,.056,.835),INK,false,0.,"oak")
	r.box(p+U*.049,Vector3(1.217,.017,.72),CREAM)
	if book:
		for d in [-1,1]:
			var page:Vector3=p+X*d*.233+U*.089
			r.box(page,Vector3(.453,.057,.613),"eac796")
			for j in 12:
				r.box(page+Vector3(0,.033,(j-5.5)*.043),Vector3(.303+.045*cos(j*d),.007,.017),WALNUT)
		r.box(p+U*.122,Vector3(.032,.007,.734),RED)
	else:
		for k in 6:
			var start:=p+Vector3((k-2.5)*.151,.064,0)
			r.box(start,Vector3(.017,.011,.695),"cf6640",false,.349)
			r.box(start,Vector3(.018,.011,1.09),"ac693d",false,-1.222)
		r.cyl(p+Vector3(.317,.081,.211),.19,.03,TEAL)
	r.label(p+Vector3(0,-.078,-.453),"FIRST EDITION" if book else "THE GROVES",.072,CREAM,PI)
