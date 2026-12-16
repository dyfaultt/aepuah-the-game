extends "res://world/house_plan.gd"
## The lots face four directions. Mirror the floor plan around a common
## plumbing run, then furnish it according to the people renting each lot.
const HOMES:=[
	["Potter","876050","e88c52","f4dfb2","a25a3b","fff0bc"],
	["Record collector","303755","ea9076","bbcbd0","a3765b","ffb387"],
	["Garden club","396346","efe899","dfdeb1","af8658","ffe7bf"],
	["Swim coach","29596f","f8a52d","c5dfdb","bb8468","e4faff"],
	["Tailor","732d4c","e1919c","ebd2ce","a0694b","ffe9d9"],
	["Photographer","27313a","b7362f","d6ccbf","9d7754","ffffe9"],
	["Baker","846133","70b8b6","ffe6c4","cb9361","ffdb95"],
	["Skater","365146","e96a39","bfd1b5","a67b65","f3ebff"],
	["Astronomer","3c4167","ebc950","bac5d6","8d6564","ffdcbc"],
	["Chess tutor","562f32","e8c388","ded1b9","92634b","fff2cc"]
]
var sign_x:float
var num:int
var half:float
var ink:String
var pop:String
var variant:int
func pt(x:float,z:float,y:=.038)->Vector3:return Vector3(x*sign_x,y,z)
func fit(type:String,x:float,z:float,angle:=0.,tint:="",acc:="",y:=.038):
	r.prop(type,pt(x,z,y),angle*sign_x,ink if tint=="" else tint,pop if acc=="" else acc)
func build(i:int,w:float,d:float,front:String):
	sign_x=d
	num=i
	half=w*.5
	variant=(i/10+i)%4
	var scheme:Array=HOMES[i%HOMES.size()]
	var linen=preload("res://world/apartment_linen.gd").new(c)
	ink=scheme[1]
	pop=scheme[2]
	plaster=Color(scheme[3]).lerp(Color(["ded8cd","d8e9e5","f8e2bc","dfbad4"][i/10%4]),.24).to_html(false)
	var g:=half-6.8
	var divide:=-3.83-.11*variant
	var living_end:=-.41-.22*(variant%2)
	var y:float=1.1+.22*(variant/2)
	ceiling_panel(-half,half,-5.5,5.,"f3e7d6")
	# The garage roof projects 1.64 m past the wall into the driveway.
	var gx:=d*(half-3.4)
	ceiling_panel(gx-3.41,gx+3.41,4.96,6.60,"d5c8ba")
	var front_holes:=[[-5.04*d,3.34,1.15,2.59],[-.92*d,1.67,0.,2.57,front,false]]
	if d<0:front_holes.reverse()
	face(5.,minf(-half*d,g*d),maxf(-half*d,g*d),front_holes)
	face(6.60,minf(g*d,half*d),maxf(g*d,half*d),[],false,"c8b9a4")
	side(g*d,4.82,6.42,-d,[],"c8b9a4")
	face(-5.5,-half,half,[[-5.77,1.65,1.13,2.5],[0.,1.73,0.,2.54,ink],[5.77,1.65,1.13,2.5]],true)
	side(-d*half,-5.32,4.82,-d,[[-2.21,1.63,1.12,2.55],[2.46,1.63,1.18,2.55]])
	side(d*half,-5.32,6.42,d,[[-2.11,1.79,1.16,2.48],[3.38,1.31,1.68,2.55]])
	awning(-5.04*d,4.71,3.34,2.66,pop)
	var split:=maxf(.3,g)
	divider(true,split*d,y,4.88,[],ink)
	divider(false,y,minf(split*d,(half-.13)*d),maxf(split*d,(half-.13)*d),[[3.61*d,1.93]],"b7b3ab")
	divider(false,living_end,minf(-half*d,divide*d),maxf(-half*d,divide*d),[],ink)
	divider(true,divide*d,-5.33,living_end,[[-1.55,1.71]],scheme[3])
	divider(true,-1.12*d,-5.33,-1.97,[],scheme[3])
	divider(false,-1.97,minf(divide*d,-1.12*d),maxf(divide*d,-1.12*d),[[-2.49*d,1.84,ink]],scheme[3])
	floor_panel(-half,half,-5.5,5.,scheme[4])
	inlay(split,half,y,6.6,"b4a598")
	inlay(divide,-1.12,-5.5,-1.97,"9fb1a6")
	inlay(1.03,half,-5.5,y,"d3c9b6")
	# Shift the sitting area to face either the picture window or the bookcase.
	if variant%2==0:
		fit("sofa",-4.86,.29,0.,ink,pop)
		fit("tv",-4.98,4.43,PI,"62473a")
	else:
		fit("sofa",-half+.82,2.13,PI*.5,ink,pop)
		fit("shelf",-4.96,-.27,0.,"754c39")
	fit("plant",-half+.62,4.24,0.,pop)
	if variant%2==0:print_frame(pt(-half+1.94,living_end+.118,1.9),0.,i%10)
	else:print_frame(pt(-half+.236,.381,1.72),PI*.5*d,i%10)
	fit("desk",-.074,3.,-PI*.5,"835338")
	fit("mug",-.29,3.52,0.,pop,"",.824)
	fit("book",-.21,2.8,.13,pop,"",.83)
	# Low workshop fittings leave a straight walking line to the back door.
	var bed:=pt(-half+1.276,-4.011)
	linen.bed(bed,0.,ink,pop,num)
	r.contact(bed,1.72,2.22,Basis.IDENTITY)
	var rod:=pt(-5.77,-5.183,2.667)
	r.beam(rod-X*1.13,rod+X*1.13,.041,"89664a")
	for j in [-1.,1.]:
		linen.curtain(rod+X*j*.739,0.,.546,1.72,ink if variant<2 else pop,j)
		r.ball(rod+X*j*1.152,Vector3(.08,.08,.08),"d49c61")
	var pin:=pt(-half+1.407,living_end-.108,2.532 if variant>=2 else 1.552)
	r.box(pin,Vector3(1.462,.626 if variant>=2 else 1.04,.036),"b5875f",false,0.,"oak")
	for j in (3 if variant>=2 else 5):album_photo(pin+Vector3((j%3-1)*.396,.0 if variant>=2 else .19-(j/3)*.453,-.03),PI,.16*sin(5.*j+i),pop if j%2 else "74aaa7",ink)
	if variant>=2:
		fit("cabinet",-half+1.149,living_end-.425,PI,ink)
		rug(pt(-half+1.56,-2.273,0.),2.03,1.068,pop,ink)
	fit("lamp",divide-.42,-4.89,0.,pop)
	if variant<2:fit("plant",-half+.53,-1.,0.,pop)
	fit("sink",-3.09,-4.89,0.,ink)
	fit("toilet",-1.83,-4.78)
	vanity(pt(-3.09,-4.89),0.,ink,pop,"40888f")
	bath_shelf(pt(-1.86,-5.135,1.578),0.,ink,pop)
	rug(pt(-2.49,-3.701,0.),1.28,.788,pop,ink)
	finishing(divide)
	fit("fridge",half-.72,-4.65,-PI*.5,ink)
	fit("counter",1.98,-4.925,0.,ink)
	fit("counter",3.595,-4.925,0.,ink)
	fit("sink",4.975,-4.925,0.,ink)
	range_top(pt(3.56,-4.94),ink)
	splash(pt(2.941,-5.292,1.327),3.667,["ffedda","94bcaa","e6a988","98b6bf"][variant],ink)
	r.light(pt(3.458,-4.565,1.87),"ffe4af",.54,2.32)
	r.box(pt(2.044,-5.198,1.413),Vector3(.158,.204,.051),"fff6da")
	var kettle:=pt(3.78,-4.832,1.077)
	r.cyl(kettle+Y*.092,.289,.193,pop)
	r.cyl(kettle+Y*.193,.29,.019,"352d32")
	r.ball(kettle+Y*.226,Vector3(.088,.069,.088),"41333a")
	r.beam(kettle+X*.131+Y*.1,kettle+X*.236+Y*.229,.067,pop)
	for j in 7:
		var a:=PI*j/7.
		var b:=PI*(j+1)/7.
		r.beam(kettle+Vector3(.139*cos(a),.17+.173*sin(a),0),kettle+Vector3(.139*cos(b),.17+.173*sin(b),0),.019,"423232")
	basket(pt(1.97,-4.866,.98),pop)
	var table_z:=-1.772+variant*.239
	if variant%2==0:
		fit("table",half-1.41,table_z,PI*.5,"865847")
		r.box(pt(half-1.41,table_z,.827),Vector3(.364,.015,1.882),pop,false,0.,"fabric")
		for j in [-1.,1.]:
			r.box(pt(half-1.41,table_z+j*.941,.693),Vector3(.364,.286,.019),pop,false,0.,"fabric")
			fit("chair",half-2.31,table_z+j*.486,PI*.5,ink)
	else:
		var hub:=pt(half-1.58,table_z,.038)
		r.cyl(hub+Y*.042,.692,.082,ink)
		r.cyl(hub+Y*.355,.121,.71,ink)
		r.cyl(hub+Y*.735,1.454,.092,"965e3f")
		r.cyl(hub+Y*.79,1.278,.026,pop)
		c._slope(hub+Y*.386,Vector3(1.353,.775,1.353),Basis.IDENTITY)
		r.contact(hub,1.4,1.4,Basis.IDENTITY)
		for j in [-1.,1.]:fit("chair",half-1.574,table_z+j*1.081,PI if j>0 else 0.,ink)
	fit("mug",half-1.68,table_z-.362,.72,pop,"",.845)
	plates(pt(half-1.351,table_z+.266,.841),1+variant,ink)
	fit("shelf",half-1.418,1.771,0.,"745a43")
	# Set pulled boxes below the high clerestory. The low units stay
	# on the bench wall so the vehicle door remains clear.
	for n in (num%3+1):
		var cart:=pt(half-.626,3.432,.076+n*.311)
		r.box(cart+Y*.143,Vector3(.547,.289,.626),["956750","bd8b58","d5aa75"][n],false,0.,"oak")
		r.box(cart+Y*.301,Vector3(.582,.022,.654),"d0a676")
		r.box(cart+Y*.149-X*d*.277,Vector3(.018,.125,.247),"f5e5d6")
		r.box(cart+Y*.163-X*d*.289,Vector3(.011,.027,.211),"4b3836")
	c._slope(pt(half-.626,3.432,.061+.155*(num%3+1)),Vector3(.593,.31*(num%3+1),.671),Basis.IDENTITY)
	for j in 3:
		r.box(pt(half-.42,4.834,2.24+j*.077),Vector3(.332,.045,1.732),"72503b" if j==0 else "373646",false,0.,"oak")
	r.box(pt(half-.526,4.837,2.194),Vector3(.091,.031,1.454),"fff4d6",false,0.,"warm")
	r.light(pt(half-.957,4.741,1.999),"ffe5bd",1.043,2.831)
	for j in 6:
		var tin:=pt(half-.413,4.152+.263*j,2.42)
		r.cyl(tin+Y*.093,.174,.186,[ink,pop,"f3ce96"][j%3])
		r.cyl(tin+Y*.181,.183,.033,"71584c")
	r.box(pt(half-.215,4.85,1.49),Vector3(.04,1.,1.65),"c99764",false,0.,"oak")
	fit("desk",half-.728,4.739,-PI*.5,ink)
	# The sectional door, curved opener tracks, work mat and a battered
	# parts rack make the converted garages legible from the entry.
	for j in 6:
		r.box(pt(half-3.43,6.371,.283+j*.445),Vector3(5.88,.419,.058),"93877d",false,0.,"steel")
		for m in [-1.83,0.,1.83]:r.box(pt(half-3.43+m,6.332,.283+j*.445),Vector3(.081,.406,.068),"5a5660")
	for m in [.61,6.18]:
		r.beam(pt(half-m,6.23),pt(half-m,6.23,2.666),.073,"433f43")
		r.beam(pt(half-m,6.23,2.666),pt(half-m,2.12,2.666),.062,"47494c")
		r.beam(pt(half-m,2.12,2.666),pt(half-m,2.12,ceiling),.053,"47494c")
	garage_opener((half-3.43)*d,6.33,2.69,ink)
	r.box(pt(half-1.78,4.67,.058),Vector3(1.231,.028,2.126),ink,false,0.,"rug")
	var old_sign:=pt(split+.103,4.861,1.763)
	r.box(old_sign,Vector3(.073,.801,1.236),pop,false,0.,"steel")
	r.label(old_sign+X*.048*d,"ORANGE",.204,ink,PI*.5*d)
	r.label(old_sign+X*.048*d-Y*.213,str(1981+num%26),.108,ink,PI*.5*d)
	for row in 3:
		for j in 12:r.box(pt(half-.239,4.067+j*.134,.994+row*.481),Vector3(.014,.029,.028),"714a36")
	if variant%2==0:
		var coffee:=pt(-4.86,1.694,.049)
		r.box(coffee+Y*.391,Vector3(1.633,.103,.728),ink,true,0.,"oak")
		for dx in [-.642,.642]:
			for dz in [-.244,.244]:r.cyl(coffee+Vector3(dx,.18,dz),.067,.357,"744c37")
		r.contact(coffee,1.636,.736,Basis.IDENTITY)
		fit("book",-5.19,1.65,.29,pop,"",.509)
		fit("mug",-4.281,1.792,.09,ink,pop,.496)
		if variant==2:fit("chair",-half+.684,2.11,PI*.5,ink,pop)
	else:
		fit("plant",-3.883,4.24,0.,ink)
	lounge(living_end,divide)
	# Keep cupboard doors outside the steel extractor.
	for n in 2:
		r.box(pt(1.92+.83*n,-5.053,2.132),Vector3(.796,.73,.496),ink,false,0.,"oak")
		r.box(pt(1.92+.83*n,-4.795,2.132),Vector3(.737,.68,.048),pop,false,0.,"oak")
		r.cyl(pt(1.68+.83*n,-4.743,1.932),.048,.099,"cfaa75")
	# Small tenant changes, with the owner's supplies near the desk.
	for n in 1+num%4:fit("book",-.121,2.756-.081*n,.13*n,pop,"",.87+n*.055)
	fit("cabinet",split+.529,3.029,PI*.5,pop)
	studio()
	backyard()
	linen.flush()
	for row in [[-3.68,2.52],[-5.56,-3.24],[-2.45,-3.46],[2.74,-2.44],[4.21,3.43]]:
		pendant(d*row[0],row[1],.24,ink,scheme[5],1.11,4.65)
	r.room("parlor",pt(-2.66,2.189),pt(-5.34,1.31,1.19))
	r.room("bedroom",pt(divide-.59,-1.59),pt(-half+1.16,-4.03,1.08))
	r.room("bath",pt(-2.49,-2.79),pt(-2.59,-4.69,1.14))
	r.room("kitchen",pt(1.28,-1.37),pt(4.32,-3.985,1.24))
	r.room(scheme[0],pt(3.65,3.67),pt(half-.66,4.51,1.39))
	r.route([pt(-.92,8.08),pt(-.92,1.71),pt(-2.66,2.189),pt(-2.49,-1.27),pt(divide-.59,-1.59),pt(-2.49,-1.27),pt(-2.49,-2.79),pt(-2.49,-1.27),pt(1.28,-1.37),pt(3.62,-.13),pt(3.65,3.67),pt(3.62,-.13),pt(.03,-.71),pt(0,-8.181)])
	r.end()

# Give each house a different silhouette from the doorway. All coordinates
# follow the mirrored floor plan. The window itself stays clear of wall art.
func lounge(back:float,divide:float):
	var cream:="ffeac6"
	var walnut:="6e422d"
	var side:=X*sign_x
	var scheme:=(num/10+num*3)%5
	var fabric:=[pop,ink,"f9dca3","875443","fff1d7"]
	var edge:=pt(-half+.294,2.47,2.642)
	var cloth:String=fabric[scheme]
	if scheme==1 or scheme==4:
		r.beam(edge-Z*1.223,edge+Z*1.223,.051,walnut)
		for d in [-1.,1.]:
			var hem:Vector3=edge+Z*d*.961
			for k in range(-3,4):
				var drop:=1.556 if variant%2 else 2.33
				var at:Vector3=hem+Z*k*.067+side*.046*(k%2)-Y*drop*.5
				r.box(at,Vector3(.06,drop,.092),cloth,false,0.,"fabric")
				r.box(at-Y*(drop*.5-.117),Vector3(.067,.038,.092),pop if scheme==4 else cream)
	else:
		# Partially drawn wooden blinds. Keep the top cord and lift rail
		# a little in front of the glass and the side trim.
		var rail:=edge-side*.061-Y*.029
		var bands:=[3,4,8,6,3]
		r.box(rail,Vector3(.14,.12,1.792),walnut)
		for k in bands[scheme]:
			r.piece("b",rail-Y*(k*.059+.105),Vector3(.014,.101,1.612),cloth,Basis(Z,.872),"oak")
		for d in [-1.,1.]:
			var at:Vector3=rail+Z*d*.597+side*.043
			r.beam(at,at-Y*(bands[scheme]*.059+.06),.013,"8c6444")
		var top:=rail+Z*.732+side*.083
		r.beam(top,top-Y*.698,.012,walnut)
		r.ball(top-Y*.694,Vector3(.053,.097,.053),pop)
	# Break up the long wall below the sill. A few owners keep the old
	# timber boards, others have painted them to match the sitting room.
	var rail_tone:String=[walnut,ink,"8a5c3b","537571",ink][scheme]
	var start:=pt(-half+.211,(4.8+back+.08)*.5,.566)
	r.box(start,Vector3(.026,.786,4.72-back),rail_tone,false,0.,"oak")
	for j in 17:
		r.box(start+side*.02+Z*(j-8)*.294,Vector3(.025,.773,.021),walnut if scheme%2 else "a57951")
	r.box(start+Y*.419,Vector3(.11,.069,4.74-back),cream,false,0.,"oak")
	var wide:=variant%2==0
	# Small framed studies, or a stepped wood panel beside the bookcase.
	if not wide:
		var cell:=pt(-6.428,back+.114,1.83)
		if scheme==1 or scheme==3:
			for k in 8:
				var hgt:=.66+.19*sin(.711*k)
				r.box(cell+side*(k-3.5)*.111,Vector3(.075,hgt*2.,.061),pop if k%3==1 else "bd8056",false,0.,"oak")
		else:
			for k in range(-1,2):
				var card:=cell+Y*k*.607
				r.box(card,Vector3(.724,.53,.069),walnut)
				r.box(card+Z*.039,Vector3(.693,.488,.018),cream)
				r.piece("litho",card+Z*.052,Vector3(.581,.413,.012),ink,Basis.IDENTITY,"plain")
				r.batches.litho[-1][2]=(num+10+k)%10
	else:
		var wall_span:=half+divide-.25
		var accent:=pt(-half+.187+wall_span*.5,back+.115,1.883)
		if scheme%2==0:
			for j in [-1.,1.]:
				var bar:Vector3=accent+Y*j*.719
				r.box(bar,Vector3(wall_span,.036,.075),"dab180",false,0.,"oak")
		# Add a useful reading sconce on the window return.
		var elbow:=pt(-half+.456,.868,1.895)
		r.beam(elbow-side*.302,elbow,.054,"493739")
		r.cyl(elbow+Y*.147,.053,.291,"493739")
		r.cyl(elbow+Y*.257,.357,.311,pop)
		r.cyl(elbow+Y*.109,.365,.033,cream)
		r.box(elbow+Y*.083,Vector3(.197,.025,.197),"fff3a7",false,0.,"warm")
	# Crown rail, pins and a wooden frame add depth along the upper wall.
	var length:=half+divide-.093
	var center:=pt(-half+.112+length*.5,back+.16,ceiling-.18)
	r.box(center,Vector3(length,.073,.184),rail_tone,false,0.,"oak")
	for k in range(-2,3):
		var peg:=center+side*length*(k*.21)
		r.box(peg-Y*.081,Vector3(.069,.135,.103),cream)
	if not wide:
		# A low pedestal table replaces the books that used to float over
		# the floor. Its base sits outside the front-to-bedroom route.
		var hub:=pt(-half+2.492,2.033,.041)
		r.cyl(hub+Y*.042,.546,.083,ink)
		r.cyl(hub+Y*.228,.143,.377,walnut)
		r.cyl(hub+Y*.435,.937,.081,rail_tone)
		r.cyl(hub+Y*.477,.894,.014,pop)
		r.contact(hub,1.,1.,Basis.IDENTITY)
		c._slope(hub+Y*.238,Vector3(.818,.477,.818),Basis.IDENTITY)
		var counter:=hub+Y*.484
		if num%10==1:
			r.cyl(counter+Z*.101+Y*.007,.473,.014,"242537")
			r.cyl(counter+Z*.101+Y*.015,.154,.009,cream)
			r.cyl(counter+Z*.101+Y*.02,.025,.006,ink)
		else:
			r.prop("book",counter+Z*.119,.243,ink,cream)
		r.prop("mug",counter-Z*.252,.516,cream,ink)
	else:
		# The tray and cup sit on the solid coffee table.
		var tray:=pt(-4.86,1.694,.499)
		r.box(tray,Vector3(.238,.014,.48),cream,false,.06,"fabric")
		for k in range(-2,3):
			r.box(tray+Z*(k*.073)+Y*.009,Vector3(.19,.005,.015),pop,false,.06)
	# An inherited runner, flat-weave, or woven circular mat.
	var mat:=pt(-4.49,2.51,.046) if wide else pt(-half+2.89,2.158,.046)
	var spin:=0. if wide else PI*.5
	if scheme==0 or scheme==2:
		r.prop("rug",mat-Y*.008,spin,pop,ink)
	elif scheme==1:
		for i in 6:
			r.cyl(mat+Y*.004*i,[2.445,2.326,2.248,1.944,1.912,.645][i],.01,[ink,cream,pop,cream,ink,pop][i])
		for i in 16:
			var b:=Basis(Y,i*PI/8.)
			r.piece("b",mat+Y*.024+b.z*.757,Vector3(.119,.004,.206),cream,b*Basis(Y,.78),"rug")
	else:
		var b:=Basis(Y,spin)
		r.piece("b",mat,Vector3(2.732,.015,1.87),cloth,b,"rug")
		for i in [-1.,1.]:
			for j in 4:
				r.piece("b",mat+b.x*i*(.839+j*.132)+Y*.012,Vector3(.063,.006,1.87),[ink,pop,cream,ink][j],b,"rug")
			for k in 18:
				r.piece("b",mat+b.x*i*1.39+b.z*(k-8.5)*.101,Vector3(.108,.012,.037),cream,b,"rug")
		for j in range(-3,4):
			r.piece("b",mat+Y*.016+b.z*(j*.221),Vector3(1.431,.006,.055),ink if j%2 else pop,b,"rug")

# Furnish the narrow overnight spaces without placing anything in the
# bedroom path. Both side windows face away from the mirrored plumbing run.
func finishing(divide:float):
	var side:=X*sign_x
	var linen:="fff1d7"
	var brass:="d0a45a"
	var reverse:=num/2%2==1
	var tiles:String=["a9c4bc","e5c5a2","9dacca","e2b9a1"][num%4]
	var width:=-1.12-divide-.161
	var back:=pt((divide-1.12)*.5,-5.29,1.256)
	r.box(back,Vector3(width,2.317,.039),tiles,false,0.,"tile")
	for k in [-1.,1.]:
		var at:Vector3=back+side*k*(width*.5-.007)+Z*1.594
		r.box(at-Y*.544,Vector3(.029,1.169,3.174),tiles,false,0.,"tile")
		r.box(at+Y*.021,Vector3(.044,.088,3.18),ink)
		r.box(at-Y*.049,Vector3(.05,.021,3.18),brass)
	r.box(back+Y*1.174,Vector3(width,.067,.055),ink)
	for j in 14:
		var tag:=back+Z*.023+X*((j-6.5)*width/14.)+Y*1.071
		r.piece("b",tag,Vector3(.074,.074,.013),pop if j%2 else ink,Basis(Z,PI*.25),"tile")
	# Hang a smaller guest towel over the bath towel.
	towel(pt(-1.246,-3.45,1.258),-PI*.5*sign_x,ink)
	r.box(pt(-1.306,-3.47,1.07),Vector3(.054,.401,.339),pop,false,0.,"fabric")
	r.box(pt(-1.336,-3.47,.923),Vector3(.009,.023,.336),linen)
	# A handwritten shopping list, ceramic herb pots and kitchen textiles.
	var rail:=pt(2.346,-5.125,1.693)
	r.beam(rail-X*.584,rail+X*.584,.026,brass)
	for j in [-1.,1.]:r.beam(rail+X*j*.523,rail+X*j*.523+Y*.104,.026,brass)
	for k in 3:
		var ladle:=rail+side*(.231*k+.037)
		var length:=.195+.034*k
		r.beam(ladle,ladle-Y*length,.032,"724133")
		r.ball(ladle-Y*(length+.036),Vector3(.09,.137,.041),brass)
	var tea:=pt(1.443,-4.896,.981)
	r.cyl(tea+Y*.123,.192,.239,ink)
	r.cyl(tea+Y*.235,.208,.055,pop)
	if reverse:
		for j in 6:
			var fork:=tea+Y*.239+Z*.046*sin(j*2.39)+X*.059*cos(j*2.39)
			r.beam(fork,fork+Y*(.159+.023*j),.026,"c48b53")
	else:
		for k in 8:
			var b:=Basis(Y,k*2.39)*Basis(X,.35+.29*sin(k*4.5))
			r.piece("s",tea+Y*.24+b.y*.135,Vector3(.111,.361,.064),"79a94c" if k%2 else "498753",b,"plain")
	var runner:=pt(2.977,-3.843,.059)
	r.box(runner,Vector3(3.37,.022,1.042),ink,false,0.,"rug")
	for j in [-1.,1.]:
		r.box(runner+Z*j*.449+Y*.014,Vector3(3.222,.008,.038),linen)
		for k in 4:r.box(runner+X*j*(1.213+.114*k)+Y*.013,Vector3(.055,.009,.829),pop)
	if num%3!=1:
		var cloth:=pt(3.555,-4.479,.571)
		r.box(cloth,Vector3(.397,.317,.049),pop,false,0.,"fabric")
		for j in range(-2,3):r.box(cloth+X*j*.069+Z*.026,Vector3(.018,.311,.007),linen)
	var fridge:=pt(half-.71,-4.201,1.435)
	# Polaroids on the side of the refrigerator.
	for j in (2 if reverse else 1):
		album_photo(fridge+X*(j-.5)*.292,0.,.118*sin(j+num),"659bae",pop)
	var list:=fridge-Y*.411
	r.box(list,Vector3(.282,.339,.019),linen)
	for j in 6:r.box(list+Y*(.092-.041*j)+Z*.012,Vector3(.179-.029*(j%3),.009,.005),ink)
	r.ball(list+Y*.149+Z*.019,Vector3(.051,.053,.027),pop)
	# Tiny strings of bedside photos alternate with slatted sunshades.
	var line:=pt(-half+.259,-2.21,2.635)
	r.beam(line-Z*.947,line+Z*.947,.043,"946545")
	if num%3==1:
		for j in range(-3,4):
			var pin:=line+Z*(j*.257)-Y*(.157-.011*j*j)
			if j!=3:r.beam(pin,pin+Z*.257+Y*.011*(2*j+1),.013,"755233")
			else:r.beam(pin,line+Z*.773,.015,"755233")
			if j==-3:r.beam(pin,line-Z*.773,.015,"755233")
			if j%2==0:
				album_photo(pin-Y*.127,PI*.5*sign_x,.178*cos(j*1.261),["608aac","ffa15a","a26a89"][j/2+1],ink)
			else:r.ball(pin,Vector3(.076,.087,.076),pop)
	else:
		var n:=4+num%5
		for j in n:
			r.piece("b",line-Y*(.064*j+.069),Vector3(.013,.09,1.605),linen if reverse else pop,Basis(Z,-.863),"oak")
		for j in [-1.,1.]:
			var wire:Vector3=line+Z*.625*j+side*.043
			r.beam(wire,wire-Y*(n*.064+.09),.012,"926b48")
		r.box(line-Y*(.064*n+.087),Vector3(.079,.043,1.65),ink)
	if variant<2:
		var mat:=pt(-half+1.276,-1.985,.045)
		r.box(mat,Vector3(1.921,.017,.943),ink,false,0.,"rug")
		for k in range(-3,4):
			r.box(mat+Y*.012+X*k*.249,Vector3(.144,.009,.145),pop if k%2 else linen,false,PI*.25)

func inlay(a:float,b:float,z0:float,z1:float,tone:String):
	r.box(pt((a+b)*.5,(z0+z1)*.5,.031),Vector3(b-a,.015,z1-z0),tone,false,0.,"tile")

func print_frame(at:Vector3,yaw:float,theme:int):
	var b:=Basis(Y,yaw)
	r.box(at,Vector3(1.667,1.258,.066),"644034",false,yaw,"oak")
	r.box(at+b.z*.037,Vector3(1.598,1.19,.018),"fff0cf",false,yaw)
	r.piece("litho",at+b.z*.053,Vector3(1.424,1.019,.013),ink,b,"plain")
	r.batches.litho[-1][2]=theme

func studio():
	var p:=pt(half-.72,4.659,.826)
	var t:=X*sign_x
	var wall:=pt(half-.252,4.81,1.78)
	var side:float=-PI*.5*sign_x
	var theme:=num%HOMES.size()
	r.label(wall,["FIRED TWICE","SIDE B","SEED EXCHANGE","LANE FOUR","ALTERATIONS","24 EXPOSURES","FIRST RISE","CURB CLUB","NEW MOON","ENDGAME"][theme],.173,ink,side)
	match theme:
		0,6:
			for n in 4:
				var a:=p+Z*(n-1.5)*.373
				if theme==6:
					r.box(a+Y*.026,Vector3(.593,.044,.357),"75594c")
					r.ball(a+Y*.098,Vector3(.475,.215,.273),"e8ab5d")
					for j in 4:r.box(a+Y*.198+X*(j-1.5)*.062,Vector3(.017,.023,.092),"ffcf87",false,.187)
					continue
				r.cyl(a+Y*.05,.21,.1,"dfb576")
				for j in (n+2 if theme==0 else 2):
					r.cyl(a+Y*(.12+j*.066),.308-.025*j,.073,pop if j%2 else ink)
		1:
			r.box(p+Y*.049,Vector3(.46,.098,.55),"312d2c")
			r.cyl(p+Y*.102,.379,.021,"211e22")
			r.cyl(p+Y*.115,.135,.006,pop)
			for j in 8:r.box(p+Z*(.42+.03*j)+Y*.17,Vector3(.325,.344,.022),[ink,pop,"e7b55c"][j%3])
		2:
			for j in [-1,0,1]:r.prop("plant",p+Z*j*.523,0.,pop,ink)
		3,7:
			for j in [-1.,1.]:
				var a:=pt(half-.35,2.461+.231*j,1.11)
				if theme==7:
					r.box(a,Vector3(.054,1.24,.358),pop)
					for k in [-1.,1.]:
						var wheel:Vector3=a+Y*k*.51
						r.beam(wheel-Z*.234, wheel+Z*.234,.041,ink)
						r.beam(a+Y*k*.617-X*.028*sign_x,a+Y*k*.617+X*.046*sign_x,.349,pop)
						for side2 in [-1.,1.]:
							r.beam(wheel+Z*.174*side2-X*.061*sign_x,wheel+Z*.236*side2-X*.061*sign_x,.132,"403638")
				else:
					r.ball(a,Vector3(.151,1.95,.381),pop if j>0 else ink)
					r.box(a-t*.079,Vector3(.04,1.717,.042),"fff2df")
			for k in 3:
				var ribbon:=p+Z*(k-1)*.33
				r.cyl(ribbon+Y*.056,.189,.11,"78544a")
				r.cyl(ribbon+Y*.139,.067,.112,"c69441")
				r.ball(ribbon+Y*.227,Vector3(.207,.151,.207),"efd390")
		4:
			for n in 8:
				var a:=p+Z*(n-3.5)*.174
				r.cyl(a+Y*.078,.115,.156,[pop,ink,"dad5c9"][n%3])
				r.cyl(a+Y*.094,.057,.207,"d7b598")
		5:
			r.box(p+Y*.09,Vector3(.153,.181,.283),"302830")
			r.box(p+Y*.191,Vector3(.121,.062,.137),ink)
			r.beam(p+Y*.09,p+Y*.09-t*.188,.138,"505863")
			r.beam(p+Y*.09-t*.188,p+Y*.09-t*.194,.116,"203046")
			for j in 4:
				var a:=wall-Y*.477+Z*(j-1.5)*.344
				r.box(a,Vector3(.024,.389,.3),"fff2df")
				r.box(a-t*.014+Y*.029,Vector3(.014,.284,.266),["7d6272","5d6178","97856d","535658"][j])
		8:
			for k in 3:r.beam(p+Y*.53,p+Vector3(cos(2.1*k),0.,sin(2.1*k))*.243,.025,"353845")
			r.beam(p+Z*.42+Y*.42,p-Z*.4+Y*.694,.181,ink)
			r.beam(p-Z*.394+Y*.689,p-Z*.459+Y*.709,.201,pop)
		9:
			for j in 64:
				var a:=p+Z*(j%8-3.5)*.066+t*(j/8-3.5)*.066
				r.box(a,Vector3(.066,.016,.066),ink if (j+j/8)%2 else pop)
				if j/8 in [0,1,6,7]:r.cyl(a+Y*.038,.036,.066,"36212d" if j<16 else "fff0d7")



# The visible side of the porch stays clear of both the opening and the
# outer posts. House-specific mail, weaving, plants and pennants use the
# building's existing material batches. Nothing new blocks the path.
func porch():
	var cream:="ffedca"
	var dark:="3d3239"
	var plaque:=pt(.26,6.182,1.719)
	var hook:=pt(-2.225,5.059,1.822)
	r.box(plaque,Vector3(.522,.291,.065),dark,false,0.,"oak")
	r.box(plaque+Z*.047,Vector3(.471,.241,.032),ink)
	r.label(plaque+Z*.072,str(308+num*7),.126,cream)
	for k in [-1.,1.]:
		r.ball(plaque+Vector3(k*.192,0,.066),Vector3(.032,.032,.018),"d1ad69")
	# A warm wired light hangs over the mail slot on a short bracket.
	var lamp:=hook+Y*.528+Z*.193
	r.beam(lamp+Y*.163,lamp+Y*.163-Z*.281,.053,dark)
	r.cyl(lamp+Y*.124,.254,.074,dark)
	r.cyl(lamp-Y*.158,.195,.048,dark)
	r.box(lamp-Y*.021,Vector3(.151,.239,.158),"ffe4ac",false,0.,"warm")
	for k in [-1.,1.]:r.beam(lamp+X*.087*k-Y*.16,lamp+X*.087*k+Y*.11,.021,"b47a4f")
	var center:=pt(-.92,5.654,.202)
	r.box(center,Vector3(1.348,.022,.538),ink,false,0.,"rug")
	for d in [-1.,1.]:
		r.box(center+Z*(.218*d)+Y*.014,Vector3(1.219,.007,.026),pop)
	for j in range(-3,4):
		var a:=center+X*(j*.165)+Y*.014
		if num%3==0:
			r.box(a,Vector3(.102,.008,.102),cream if j%2 else pop,false,PI*.25)
		elif num%3==1:
			r.cyl(a,.109,.008,cream if j%2 else pop)
		else:
			r.box(a,Vector3(.079,.008,.323),pop if j%2 else cream)
	var edge:=pt(-2.169,5.441,.198)
	var mood:=(num+num/5)%4
	if mood==0 or mood==2:
		# Glazed planter. The long green blades are arranged in a rosette.
		r.cyl(edge+Y*.192,.322,.393,ink)
		r.cyl(edge+Y*.365,.388,.087,pop)
		r.cyl(edge+Y*.413,.327,.021,"46332f")
		for k in 9:
			var turn:=k*2.4
			var shoot:Vector3=edge+Y*.413
			var length:=.46+.135*sin(turn)
			var b:=Basis(Y,turn)*Basis(X,.4+.32*sin(4.6*k))
			r.piece("s",shoot+b.y*length*.43,Vector3(.116,length,.057),["487347","7eae55","3b6845"][k%3],b,"plain")
			if mood==2 and k%2==0:
				r.ball(shoot+b.y*length*.955,Vector3(.122,.129,.121),["ffa347","e25361","fff0c9"][k%3])
	elif mood==1:
		var mail:=hook-Y*.427+Z*.009
		r.box(mail,Vector3(.59,.292,.135),"354853",false,0.,"steel")
		r.box(mail+Y*.142,Vector3(.62,.039,.161),pop)
		r.box(mail+Z*.073,Vector3(.345,.094,.014),cream)
		for j in 2:r.box(mail+Vector3(.022,-.017+j*.032,.082),Vector3(.228,.011,.01),dark)
		for j in 2:
			var pkg:=edge+Y*(.087+j*.177)
			r.box(pkg,Vector3(.376,.173,.313),"be905b" if j else "96704f")
			r.box(pkg+Y*.085,Vector3(.074,.01,.32),"e3b382")
			r.box(pkg-X*.083+Z*.159,Vector3(.124,.093,.008),"f4e9d3")
	else:
		var charm:=hook-Y*.132
		r.beam(charm-Z*.076,charm,.029,dark)
		r.beam(charm-X*.285,charm+X*.285,.042,dark)
		for k in range(-2,3):
			var a:=charm+X*(k*.117)
			var l:=.27+.065*(k+2)
			r.beam(a,a-Y*.152,.012,dark)
			r.cyl(a-Y*(.144+l*.5),.052,l,"bf964a" if k%2 else pop)
			r.cyl(a-Y*(.144+l),.065,.042,ink)
	# Colored cloth shades and occasional strings of cut paper pennants.
	if num%3==2:
		for j in 15:
			var a:=pt(-.92+(j-7)*.175,6.282,2.73)
			var dye:=ink if j%2 else cream
			r.box(a,Vector3(.174,.144,.055),dye,false,0.,"fabric")
			r.ball(a-Y*.064,Vector3(.173,.134,.055),dye)
	elif num%3==0:
		for j in range(-5,6):
			var x:=j*.215
			var top:=pt(-.92+x,6.182,2.578+.17*x*x)
			if abs(j)==5:r.beam(top,pt(-.92+.236*j,6.131,2.803),.016,dark)
			if j<5:r.beam(top,pt(-.92+x+.215,6.182,2.578+.17*pow(x+.215,2.)),.012,dark)
			r.box(top+X*sign_x*.077-Y*.063,Vector3(.131,.139,.018),[pop,ink,cream,"de6057"][(j+7)%4],false,0.,"fabric")

func backyard():
	# Rear greenways abut two homes on deep blocks. Keep the centre
	# gate and all paving within ten metres of the parcel origin.
	var side:=(-1. if num%3==1 else 1.)
	var base:=pt(3.732*side,-8.024,.029)
	var patio:=(num/2+num/10)%5
	var title:String=["Wash day","Seed beds","Cards","Hammock","Workshop yard"][patio]
	r.room(title,pt(0.,-8.181),base+Y*1.125)
	var direction:=sign_x*side
	var angle:float=direction*PI*.5
	porch()
	for k in 3:
		r.box(pt(.811*side*(k+1),-7.654,.036),Vector3(.737,.042,.668),"d4bb9d",false,.036*sin(k),"plaster")
	if patio==0:
		for edge in [-1.,1.]:
			var post:Vector3=base+Z*edge*1.357
			r.cyl(post+Y, .073,2.,"79706b")
			r.box(post+Y*1.892,Vector3(.752,.071,.088),ink)
			c._solid(post+Y,Vector3(.103,2.,.103))
			r.beam(base+X*edge*.332+Y*1.921-Z*1.38,base+X*edge*.332+Y*1.921+Z*1.38,.014,"b1aaa4")
			for j in 4:
				var cloth:Vector3=base+Z*(j-1.5)*.659+X*edge*.332+Y*1.92
				var length:=.692+.164*cos(j*1.322)
				r.box(cloth-Y*length*.5,Vector3(.036,length,.524),[pop,"f3dcc6",ink,"a4bbb4"][(j+num)%4],false,0.,"fabric")
				for d in [-1.,1.]:
					r.box(cloth+Z*.206*d,Vector3(.07,.113,.031),"935b32")
					r.box(cloth-Y*(length-.104+d*.034),Vector3(.038,.021,.524),"fee5b3")
	elif patio==1:
		r.box(base+Y*.178,Vector3(1.238,.356,2.466),"955938",true,0.,"oak")
		r.box(base+Y*.352,Vector3(1.168,.023,2.358),"583729")
		for k in 8:
			var sprout:=base+Vector3((k%2-.5)*.589,.393,(k/2-1.5)*.568)
			for leaf in 4:
				var b:=Basis(Y,leaf*1.571+.731*k)*Basis(X,.83)
				r.piece("s",sprout+b.y*.144,Vector3(.141,.343,.068),"77ac3d" if leaf%2 else "387443",b,"plain")
			if k%3:r.ball(sprout+Y*.169,Vector3(.142,.133,.142),"fa5834")
		r.box(base-X*direction*.611+Y*.409,Vector3(.034,.666,.055),"c29761")
		r.box(base-X*direction*.611+Y*.718,Vector3(.067,.208,.661),"98774f")
		r.label(base-X*direction*.655+Y*.716,"TOMATO",.118,"f3de96",-angle)
	elif patio==2:
		r.box(base,Vector3(2.979,.069,3.186),"ce9784",false,0.,"tile")
		r.prop("table",base+Y*.036,angle,ink,pop)
		for d in [-1.,1.]:
			r.prop("chair",base+X*d*.914+Y*.036,-d*PI*.5,pop,ink)
		for j in 7:
			var card:=base+Y*(.819+.004*j)+Z*(j-3)*.108+X*.114*sin(j*4.22)
			r.box(card,Vector3(.143,.005,.093),"ffefd7",false,.331*j)
			r.box(card+Y*.005,Vector3(.067,.003,.051),ink if j%2 else "b32031",false,.331*j+.74)
		r.prop("mug",base+Y*.823+Z*.617,0.,pop)
	elif patio==3:
		var frame:=Basis(Y,-.56*direction)
		for d in [-1.,1.]:
			var bar:Vector3=base+frame.z*d*1.604
			r.cyl(bar+Y*.821,.141,1.672,"865339")
			c._solid(bar+Y*.817,Vector3(.17,1.68,.17))
			for k in [-1.,1.]:r.beam(bar+Y*1.479,bar+Y*.869-frame.z*d*.379+frame.x*k*.39,.024,"d9c18d")
		for j in 15:
			var t:=float(j-7)/7.
			var a:=base+frame.z*t*1.227+Y*(.413+t*t*.456)
			r.piece("b",a,Vector3(.853,.051,.202),ink if j%3 else pop,frame*Basis(X,-atan(t*.759)),"fabric")
		c._slope(base+Y*.234,Vector3(.853,.468,2.51),frame)
	else:
		var bench:=base+Y*.04
		r.box(base,Vector3(2.933,.071,2.74),"c9b293",false,0.,"plaster")
		r.prop("desk",bench,-angle,ink,pop)
		for j in 5:
			var pot:=bench+Y*.781+Z*(j-2)*.282
			r.cyl(pot+Y*.084,.184,.163,"965032")
			r.cyl(pot+Y*.178,.211,.062,"be7146")
			r.cyl(pot+Y*.213,.163,.014,"593c34")
			if j%2:
				r.beam(pot+Y*.213,pot+Y*.504,.025,"406328")
				r.ball(pot+Y*.514,Vector3(.188,.125,.191),pop)
