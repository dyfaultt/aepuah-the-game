extends RefCounted
## Reusable residential construction details. Every level is physically
## continuous with its neighbors and remains inside its original exterior.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const DOOR_H:=2.36
var r
var g
var grand:bool
var levels:Array
var width:float
var depth:float
var core:float
var run:float
var side:float
var lobby:float
var metal:String
var trim:String
var entry_z:float
var linen
var gallery

func open(c,is_grand:bool):
	g=c
	r=c.rooms
	linen=preload("res://world/apartment_linen.gd").new(c)
	gallery=preload("res://world/apartment_gallery.gd").new(c)
	grand=is_grand
	levels=[0.,3.52,6.58,9.64] if grand else [0.,2.61,5.22,7.83,10.44]
	width=11.30 if grand else 11.50
	depth=5.20 if grand else 5.01
	core=8.88 if grand else 8.61
	run=4.60 if grand else 3.92
	side=6.31
	lobby=8.88 if grand else 0.
	entry_z=5.2 if grand else 6.04
	metal="283f4b" if grand else "422e37"
	trim="ede2cf" if grand else "fff0d1"
	r.begin("grand" if grand else "court",Vector3(-width,0.,-depth),Vector3(width,13.,entry_z))
	if grand:g._footprint(Vector3(0,6.547,0),Vector3(22.94,13.094,10.73))
	else:g._footprint(Vector3(0,6.6325,0),Vector3(23.36,13.265,10.48))
	for i in levels.size():
		var y:float=levels[i]
		var h:float=levels[i+1]-y if i+1<levels.size() else 12.87-y
		var tint:String=("6a5452" if i==0 else "e8d8bf") if grand else "e7bb84"
		# End walls and the transparent sections of both street elevations.
		for d in [-1,1]:
			r.wall(Vector3(d*(width-.094),y+h*.5,0.),Vector3(.188,h,depth*2.-.34),tint,"plaster")
			var apertures:=[]
			if grand:
				if d==1:
					for x in [-9.62,-6.38,-3.14,.10,3.34]:
						apertures.append([x,2.03 if i==0 else 1.86, .74 if i==0 else .43,2.14 if i==0 else 2.18])
					if i==0:apertures.append([8.88,2.32,0.,2.78])
				else:
					for x in [-9.6,-6.4,-3.2,0.,3.2,6.4,9.6]:
						apertures.append([x,1.92,.73 if i==0 else .51,2.06 if i==0 else 1.97])
			else:
				if d==1:
					apertures.append([-3.61,1.49,.78,1.53])
					if i==0:apertures.append([0.,2.56,0.,DOOR_H])
					apertures.append([3.61,1.49,.78,1.53])
				else:
					for x in [-9.45,-1.77,1.77,9.45]:
						apertures.append([x,1.49,.78,1.53])
			facade(y,h,tint,d,apertures)
		if i==0:r.box(Vector3(0.,.018,0.),Vector3(width*2.-.28,.032,depth*2.-.28),"cac4b7" if grand else "c18961",false,0.,"tile")
		else:landing_slab(y,i)
		if i+1<levels.size():flight(y,h)
		side_landing(i,y,h)
	r.door(Vector3(lobby,0.,entry_z),2.32 if grand else 2.56,2.78 if grand else DOOR_H,metal,0.,true)
	for i in 6:
		var x:float=width*(2.*(i+.5)/6.-1.)
		for d in [-1,1]:g._anchor(Vector3(x,13.,d*depth))
	for d in [-1,1]:
		for s in [-1,1]:g._anchor(Vector3(d*width,13.,s*depth*.6))

func close():
	linen.flush()
	r.end()

func facade(y:float,height:float,tint:String,d:int,openings:Array):
	var z:=d*(depth-.085)
	var x:=-width
	for slot in openings:
		var edge:float=slot[0]-slot[1]*.5
		r.wall(Vector3((x+edge)*.5,y+height*.5,z),Vector3(edge-x,height,.17),tint,"plaster")
		if slot[2]>0.:
			r.wall(Vector3(slot[0],y+slot[2]*.5,z),Vector3(slot[1],slot[2],.17),tint,"plaster")
			r.window(Vector3(slot[0],y+slot[2]+slot[3]*.5,z),slot[1],slot[3],0. if d==1 else PI,trim)
			r.wall(Vector3(slot[0],y+slot[2]-.04,z+d*.109),Vector3(slot[1]+.25,.102,.238),trim)
		var left:float=height-slot[2]-slot[3]
		r.wall(Vector3(slot[0],y+height-left*.5,z),Vector3(slot[1],left,.17),tint,"plaster")
		x=slot[0]+slot[1]*.5
	r.wall(Vector3((x+width)*.5,y+height*.5,z),Vector3(width-x,height,.17),tint,"plaster")

func landing_slab(y:float,i:int):
	var left:=core-1.12
	var right:=core+1.12
	var tint:String=(["","a2855d","a07658","69574b"] if grand else ["","cf946d","a17b5d","c9b59c","9c7363"])[i]
	var mat:="oak" if grand or i==2 else "tile"
	var sy:=y-.08
	var d:=depth*2.-.26
	r.slab(Vector3((left-width+.13)*.5,sy,0.),Vector3(left+width-.13,.16,d),tint,mat)
	r.slab(Vector3((right+width-.13)*.5,sy,0.),Vector3(width-.13-right,.16,d),tint,mat)
	for sign_z in [-1.,1.]:
		var delta:=(d-run)*.5
		r.slab(Vector3(core,sy,sign_z*(delta+run)*.5),Vector3(2.24,.16,delta),tint,mat)
	# A tread-width lip and yellow nosing mark the start of the downhill route.
	r.box(Vector3(core,y+.012,-run*.5-.075),Vector3(2.20,.024,.127),"edb656")

func flight(y:float,h:float):
	r.stair(Vector3(core,y,run*.5),2.24,run,h,0.,"826045" if grand else "a46245")
	var pitch:=atan2(h,run)
	for d in [-1.,1.]:
		var start:=Vector3(core+d*1.078,y,run*.5)
		var end:=start+Vector3(0.,h,-run)
		# Collision follows the sloping guard, not the void between floors.
		g._slope((start+end)*.5+U*.49,Vector3(.081,.82,sqrt(run*run+h*h)),Basis(X,pitch))
		for u in [.16,.48,.92]:r.beam(start+U*u,end+U*u,.072 if u>.9 else .036,"ffbe73" if u>.9 else metal)
		for j in 9:
			var pos:=start.lerp(end,j/8.)
			r.box(pos+U*.46,Vector3(.055,.92,.055),metal)
		# Screen the underside of this flight along the public return lane.
		# Players cannot inadvertently enter under the sloped ceiling.
		if y==0.:
			g._roof_collider(Vector3.ZERO,PackedVector3Array([
				start-X*.04,start+X*.04,end-X*.04,end+X*.04,end-U*h+X*.04,end-U*h-X*.04]))
			for k in 15:
				var yk:=h*(k+.5)/15.
				var p:=start-Z*run*(k+.5)/15.+U*yk*.5
				r.box(p,Vector3(.08,yk,run/15.+.005),metal)
		r.beam(start-U*.073,end-U*.073,.169,metal)
	# At intermediate floors entry onto the next flight must remain clear.
	if y+h<levels.back()-.01:return
	# Upper floors also need a guard on the open downhill side.
	for j in 2:
		var p:=Vector3(core+(-1.08 if j==0 else 1.08),y+h,0.)
		r.box(p+U*.45,Vector3(.084,.90,run),metal,true)
		r.box(p+U*.946,Vector3(.10,.088,run),"ac763c")
	r.box(Vector3(core,y+h+.442,run*.5),Vector3(2.22,.884,.08),metal,true)
	r.box(Vector3(core,y+h+.941,run*.5),Vector3(2.31,.099,.102),"ac763c")

func side_landing(i:int,y:float,h:float):
	var color:="097772" if grand else "722f47"
	var title:String=(["LOBBY","JACKSON   •   201","SIDE B   •   301","THE LOOKOUT   •   401"] if grand else ["ARCADE","CLAY   •   201","RECITAL   •   301","CASA   •   401","GARDEN   •   501"])[i]
	wayfinding(i,y,h,title)
	var dy:=1.37
	var start:=Vector3(side,y+dy,depth-.22)
	# Front-facing sconce and printed enamel plates behind the right stair post.
	r.box(start,Vector3(1.83,.72,.069),color)
	r.label(start-Z*.044,"0"+str(i+1),.38,trim,PI)
	r.label(start-Z*.046-U*.225,title,.124,trim,PI)
	var lamp:=Vector3(side,y+h-.25,2.73)
	r.box(lamp,Vector3(1.13,.096,.18),"ffe9b3",false,0.,"warm")
	r.light(lamp-U*.23,"fff0d9" if grand else "ffdfaa",1.22,5.1)
	r.box(Vector3(side,y+h-.246,-3.25),Vector3(.97,.098,.18),"ffe6b9",false,0.,"warm")
	r.light(Vector3(core,y+h-.54,-2.67),"ffe6c5",1.,4.38)
	if i+1<levels.size():
		r.box(Vector3(core,y+.057,run*.5+.34),Vector3(1.8,.024,.10),"f8ba4c")
	if i==0:
		# No passage into the underside of the first staircase.
		r.box(Vector3(core,y+h*.5,-run*.5+.15),Vector3(2.15,h-.30,.075),metal,true)
		r.label(Vector3(core,1.52,-run*.5+.10),"STAFF",.18,trim,PI)
	r.room("Landing %d"%(i+1),Vector3(side,y,run*.5+.99),Vector3(core,y+1.1,-.59))

# Backtracking route includes the entire stair on ascent and descent.
func route(excursions:Array):
	var front:=run*.5+.99
	var rear:=-front
	var points=[Vector3(lobby,0.,entry_z+3.28),Vector3(lobby,0.,front)]
	for i in levels.size():
		var y:float=levels[i]
		if i>0:
			points.append(Vector3(core,y,rear))
			points.append(Vector3(side,y,rear))
		points.append(Vector3(side,y,front))
		points.append_array(excursions[i])
		points.append(Vector3(side,y,front))
		if i+1<levels.size():
			points.append(Vector3(core,y,front))
			points.append(Vector3(core,y,run*.5))
			points.append(Vector3(core,float(levels[i+1]),-run*.5))
	for i in range(levels.size()-1,0,-1):
		var y:float=levels[i]
		points.append_array([Vector3(side,y,rear),Vector3(core,y,rear),Vector3(core,y,-run*.5),Vector3(core,levels[i-1],run*.5),Vector3(core,levels[i-1],front),Vector3(side,levels[i-1],front)])
	points.append_array([Vector3(lobby,0.,front),Vector3(lobby,0.,entry_z+3.28)])
	r.route(points)

# Helpers in apartment-relative coordinates. The heights are measured
# from a level's walking surface so decorations track the stair landings.
var floor_y:float
var ceiling:float
func level(i:int):
	floor_y=levels[i]
	ceiling=(levels[i+1]-.16 if i+1<levels.size() else 12.87)-floor_y

func p(x:float,h:float,z:float)->Vector3:return Vector3(x,floor_y+h,z)
func foot(x:float,z:float)->Vector3:return p(x,0.,z)
func spot(title:String,x:float,z:float,tx:float,th:float,tz:float)->Vector3:
	r.room(title,foot(x,z),p(tx,th,tz))
	return foot(x,z)

func divide(a:Vector3,b:Vector3,col:String,rail:="523332"):
	var n=a.direction_to(b)
	var length=a.distance_to(b)
	var w=Vector3(length,.14,.16) if absf(n.x)>.5 else Vector3(.16,.14,length)
	r.box((a+b)*.5+U*ceiling*.5,Vector3(w.x,ceiling,w.z),col,true,0.,"plaster")
	r.box((a+b)*.5+U*.084,w+Vector3(.036,0.,.036),rail,false,0.,"oak")
	r.box((a+b)*.5+U*(ceiling-.051),w+Vector3(.046,-.038,.046),"ffeac2")

func entrance(x:float,hall_z:float,span:float,col:String,tone:String,sign_text:String):
	var h:=minf(DOOR_H+.08,ceiling-.08)
	divide(foot(x,-depth+.15),foot(x,hall_z-span*.5),col)
	divide(foot(x,hall_z+span*.5),foot(x,depth-.15),col)
	r.box(p(x,(h+ceiling)*.5,hall_z),Vector3(.16,ceiling-h,span),col,true)
	r.door(foot(x,hall_z),span,h,tone,PI*.5,false,false)
	var at:=p(x+.116,1.53,hall_z+span*.5+1.07)
	r.box(at,Vector3(.077,.62,1.87),"4e393a")
	r.box(at+X*.046,Vector3(.024,.57,1.82),tone)
	r.label(at+X*.066,sign_text,.185 if sign_text.length()<13 else .145,"fff3c9",PI*.5)
	# Enamel key slot and tactile floor marker.
	r.box(at-U*.54,Vector3(.104,.265,.144),"272937")
	r.box(at-U*.481+X*.056,Vector3(.02,.034,.078),"66c1a1",false,0.,"warm")
	r.box(p(x+.66,.015,hall_z),Vector3(.99,.028,1.72),tone,false,0.,"rug")

func flush(x:float,z:float,col:="ffebb4",strength:=1.5,radius:=5.3):
	var at:=p(x,ceiling-.033,z)
	r.cyl(at,.625,.068,"513f46")
	r.box(at-U*.049,Vector3(.404,.074,.404),col,false,PI*.25,"warm")
	r.light(at-U*.34,col,strength,radius)

# Sightline from the entry hall to the rear landing. Each floor has a
# different sign color, mosaic inlay, tenant bill and side-facing chevron.
func wayfinding(i:int,y:float,h:float,title:String):
	var tint:String=(["125c61","8f4730","534169","23456a"] if grand else ["984030","2f766f","7c2e40","374b70","427242"])[i]
	var wall_x:=width-.206
	var wall_z:=-depth+.202
	var banner:="e8a44e" if i%2==0 else "f1d193"
	var q:=Vector3(wall_x,y+1.247,2.57)
	var large_text:=["WELCOME","HOMES","RECORDS","LOUNGE"] if grand else ["LEMON TEA","CERAMICS","THEATRE","CASA","CITRUS"]
	r.box(q,Vector3(.07,2.284,3.24),tint,false,0.,"plaster")
	r.label(q-X*.057+U*.22,"0%d"%(i+1),1.163,trim,-PI*.5)
	r.label(q-X*.058-U*.704,large_text[i],.245,banner,-PI*.5)
	for d in [-1.,1.]:
		r.box(q-X*.059+Z*1.537*d,Vector3(.048,2.24,.064),banner)
		r.box(q-X*.059+U*1.094*d,Vector3(.048,.061,3.138),banner)
	# Floor line and arrows run toward the marked exit at the lobby door.
	for d in [-1.,1.]:
		r.box(Vector3(6.31+.764*d,y+.047,0.),Vector3(.074,.013,6.669),tint,false,0.,"tile")
	for k in 6:
		var p0:=Vector3(6.307,y+.049,-2.667+1.087*k)
		r.box(p0,Vector3(.202,.016,.202),tint,false,PI*.25,"tile")
		if not grand:
			for d in [-1.,1.]:r.box(p0+X*.261*d,Vector3(.126,.016,.126),banner,false,PI*.25,"tile")
	var exit_arrow:="EXIT   >" if i==0 else "<   DOWN"
	q=Vector3(4.837 if grand else 5.591,y+1.479,wall_z)
	r.box(q,Vector3(1.222 if grand else 2.754,1.551,.061),tint,false,0.,"plaster")
	var sign:=q+Z*.048
	r.label(sign+U*.503,exit_arrow,.209,trim)
	r.label(sign-U*.519,title,.107 if grand else .172,banner)
	var map_width:=.92 if grand else 1.74
	r.box(sign,Vector3(map_width,.703,.018),trim)
	for j in 5:
		var mz:=sign+Vector3((j*.181-.362)*map_width,.117*cos(j*3.14),.022)
		r.box(mz,Vector3(map_width*.147,.309,.019),tint)
	r.box(sign+Vector3(.317*map_width,-.23,.038),Vector3(.097,.101,.024),"d03026",false,0.,"warm")
	# A flier catches the eye on the opposite wall.
	var ads:=["LOST & FOUND","FILM NIGHT","SIDE B LIVE","POOL FINAL"] if grand else ["MUG DRIVE","KILN SHIFT","SOLO NIGHT","PLANT SWAP","FRESH LIMES"]
	var info:=["ODD SOCKS  •  DESK","401  /  FRIDAY 8 PM","301  /  TONIGHT","FREE CUES  •  401"] if grand else ["75¢ REFILL","GLOVES PLEASE","CURTAIN  7 PM","ROOF GARDEN","FREE  /  TAKE TWO"]
	q=Vector3(wall_x,y+1.421,-2.674)
	r.box(q,Vector3(.094,1.57,1.442),metal,false,0.,"oak")
	r.box(q-X*.051,Vector3(.026,1.49,1.363),banner,false,0.,"fabric")
	r.label(q-X*.075+U*.484,ads[i],.157,metal,-PI*.5)
	r.label(q-X*.078-U*.514,info[i],.106,metal,-PI*.5)
	if grand:
		r.beam(q-X*.083,q-X*.102,.68,metal)
		r.beam(q-X*.107,q-X*.123,.247,tint)
		for j in 5:
			var angle:=j*TAU/5.
			var center:=q+Vector3(-.116,.224*sin(angle),.224*cos(angle))
			r.beam(center,center-X*.018,.136,banner)
	else:
		for j in 6:
			var angle:=j*TAU/6.
			var center:=q+Vector3(-.098,.211*sin(angle),.211*cos(angle))
			r.beam(center,center-X*.026,.201,tint)
		r.beam(q-X*.142,q-X*.167,.184,trim)
	if i%2==0:
		r.prop("plant",Vector3(width-.763,y,-depth+.816),0.,tint)
	else:
		# Free-standing water dispenser in the otherwise dead rear corner.
		q=Vector3(width-.765,y,-depth+.848)
		r.box(q+U*.531,Vector3(.491,1.041,.499),"a7b9ae",true,0.,"steel")
		r.box(q+U*.718+Z*.246,Vector3(.376,.388,.052),metal)
		r.cyl(q+U*1.306,.413,.54,"76a5b2")
		r.ball(q+U*1.581,Vector3(.416,.184,.412),"76a5b2")
		for d in [-1.,1.]:r.box(q+Vector3(.1*d,.821,.294),Vector3(.061,.119,.104),"b84330" if d==1 else "2977ac")
	if i>0 and i+1<levels.size():
		for d in [-1.,1.]:
			var base:=Vector3(core+d*1.087,y,0.)
			# Protect the downhill void even where the ascending rail is
			# already above head height. Keep the run between the rails open.
			g._solid(base+U*.468,Vector3(.068,.917,run),false)
			r.box(base+U*.94,Vector3(.086,.064,run),"b37a4d")
			r.box(base+U*.31,Vector3(.048,.04,run),metal)
			for n in 6:
				r.box(base+U*.456+Z*run*(n-2.5)/6.,Vector3(.053,.912,.053),metal)
