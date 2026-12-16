extends RefCounted
## Wilson Field occupies the strip between Palm and the northern service lane.
## Compress the length of a field to fit a match. Keep the track and turf open.
const CENTER:=Vector3(-52.,0.,-168.5)
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const WHITE:="fff6dc"
const WINE:="961739"
const DARK:="352d3a"
const STEEL:="b1b3ba"
const AMBER:="ffc138"
var c
static var field:PlaneMesh

func build(campus):
	c=campus
	var before:Transform3D=c.frame
	var district:bool=c.district
	c.frame=Transform3D(Basis.IDENTITY,CENTER-c.position)
	c.district=true
	c.gardens.exclude(CENTER,Vector3(64.,0.,24.))
	turf()
	board()
	for d in [-1.,1.]:
		goal(d)
		seats(8.1*d)
		seats(17.4*d)
		for j in [-1.,1.]:
			light(Vector3(25.*d,0.,11.46*j))
			c._box(Vector3(23.87*d,.273,8.32*j),Vector3(.134,.47,.134),"ff5e1d")
	sideline()
	c._flush()
	c.frame=before
	c.district=district

# Paint all the field markings into one mipmapped surface. No separate
# instances for the 320 hash marks, yard lines, numerals or running lanes.
const GLYPHS:={
	"0":[14,17,17,17,17,17,14],"1":[4,12,4,4,4,4,14],
	"2":[30,1,1,14,16,16,31],"3":[30,1,1,14,1,1,30],
	"4":[2,6,10,18,31,2,2],"5":[31,16,16,30,1,1,30],
	"A":[14,17,17,31,17,17,17],"C":[15,16,16,16,16,16,15],
	"E":[31,16,16,30,16,16,31],"H":[17,17,17,31,17,17,17],
	"M":[17,27,21,21,17,17,17],"N":[17,25,25,21,19,19,17],
	"P":[30,17,17,30,16,16,16],"R":[30,17,17,30,20,18,17],
	"S":[15,16,16,14,1,1,30],"T":[31,4,4,4,4,4,4],
}

func stripe(img:Image,x:int,y:int,w:int,h:int,color:String):
	img.fill_rect(Rect2i(1024+x-w/2,384+y-h/2,w,h),Color(color))

func letters(img:Image,word:String,x:int,y:int,size:int,across:Vector2i,ink:String,outline:=0):
	var down:=Vector2i(-across.y,across.x)
	for i in word.length():
		var row:Array=GLYPHS[word[i]]
		for j in row.size():
			for k in 5:
				if row[j]&(16>>k):
					var point:=across*(i*6+k-word.length()*3+1)+down*(j-3)
					var offset:=across*(i*2-1)*6 if word.length()==2 else Vector2i.ZERO
					var span:=size+outline*2
					stripe(img,x+point.x*size+offset.x,y+point.y*size+offset.y,span,span,ink)

func oval(img:Image,w:int,h:int,r:int,color:String):
	stripe(img,0,0,w*2,(h-r)*2,color)
	for i in r:
		var reach:=w-r+roundi(sqrt(r*r-i*i))
		stripe(img,0,h-r+i,reach*2,1,color)
		stripe(img,0,-h+r-i-1,reach*2,1,color)

func pitch()->Image:
	var img:=Image.create_empty(2048,768,false,Image.FORMAT_RGB8)
	img.fill(Color("99745f"))
	for j in 3:
		oval(img,1016-j*27,337-j*27,112-j*27,WHITE)
		oval(img,1014-j*27,335-j*27,110-j*27,"b34a42" if j<2 else "347649")
	stripe(img,0,0,1852,530,WHITE)
	stripe(img,0,0,1844,522,WINE)
	for j in 20:
		stripe(img,roundi(-729.6+j*76.8),0,77,522,"267438" if j%2==0 else "419441")
	for n in range(-50,51):
		var x:=roundi(n*15.36)
		if n%5==0:
			stripe(img,x,0,4 if n%10==0 else 2,522,WHITE)
		else:
			for y in [250,52,-52,-250]:stripe(img,x,y,2,16,WHITE)
		if n%10==0 and abs(n)<50:
			for side in [-1,1]:
				letters(img,str(50-abs(n)),x,side*192,5,Vector2i(side,0),WHITE)
	for d in [-1,1]:
		var end:="CHAPMAN" if d<0 else "PANTHERS"
		letters(img,end,d*846,0,10,Vector2i(0,d),DARK,3)
		letters(img,end,d*846,0,10,Vector2i(0,d),WHITE)
	# Varsity block C.
	for j in 3:
		var edge:int=[9,5,0][j]
		var ink:String=[DARK,WHITE,WINE][j]
		for d in [-1,1]:
			stripe(img,3,71*d,113+2*edge,36+2*edge,ink)
			stripe(img,49,55*d,35+2*edge,34+2*edge,ink)
		stripe(img,-49,0,39+2*edge,146+2*edge,ink)
	img.generate_mipmaps()
	return img

func turf():
	if not field:
		field=PlaneMesh.new()
		field.size=Vector2(64,24)
		var mat:=ShaderMaterial.new()
		mat.shader=Shader.new()
		mat.shader.code="""
shader_type spatial;
uniform sampler2D stripes : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D fibers : filter_linear_mipmap, repeat_enable;
void fragment(){
	vec2 uv=UV*vec2(64.,24.);
	vec3 paint=texture(stripes,UV).rgb;
	float grass=texture(fibers,uv*.35).g-.5;
	float grain=texture(fibers,uv*1.14).b-.5;
	ALBEDO=paint*(.99+grass*.49+grain*.48);
	vec2 light=abs(uv-vec2(32.,12.))-vec2(23.,8.);
	EMISSION=ALBEDO*(.058/(1.+dot(light,light)*.013));
	ROUGHNESS=.92;
}
"""
		mat.set_shader_parameter("stripes",ImageTexture.create_from_image(pitch()))
		mat.set_shader_parameter("fibers",preload("res://fibres/pigment.png"))
		field.material=mat
	var surface:=MeshInstance3D.new()
	surface.name="WilsonTurf"
	surface.mesh=field
	surface.position=c.frame*(U*.037)
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.visibility_range_end=170.
	c.add_child(surface)

func goal(d:float):
	var base:=X*(29.49*d)
	c._cyl(base+U*.87,.42,1.74,WINE)
	c._cyl(base+U*1.59,.425,.08,WHITE)
	c._round_solid(base+U*1.24,.42,2.48)
	var cross:=base-X*d*.69+U*3.02
	c._beam(base+U*1.7,base+U*2.44,.16,AMBER)
	c._beam(base+U*2.39,cross,.16,AMBER)
	c._beam(cross-Z*2.87,cross+Z*2.87,.126,AMBER)
	c._solid(cross,Vector3(.15,.15,5.8),false)
	for side in [-1.,1.]:
		var foot:Vector3=cross+Z*2.82*side
		c._cyl(foot+U*2.48,.096,5.,AMBER)
		c._solid(foot+U*2.48,Vector3(.11,5.,.11),false)
		c._anchor(foot+U*4.92)
		c._box(foot+U*4.93+X*.21,Vector3(.45,.078,.03),WINE)

func seats(x:float):
	for j in 4:
		var z:=-10.67-.423*j
		var h:=.34+.316*j
		var mid:=Vector3(x,h*.5,z)
		c._emit("b",mid,Vector3(8.13,h,.423),"a8988c",Basis.IDENTITY,"stone")
		c._box(Vector3(x,h,z),Vector3(8.19,.065,.454),STEEL)
		c._box(Vector3(x,h+.054,z+.042),Vector3(7.41,.072,.349),WINE)
		c._solid(mid+U*.045,Vector3(8.13,h+.09,.423),false)
	c._footprint(Vector3(x,.7,-11.32),Vector3(8.15,1.4,1.76))
	for j in 6:
		c._cyl(Vector3(x+(j-2.5)*1.59,1.31,-12.21),.054,1.89,DARK)
	for h in [1.83,2.21]:
		c._beam(Vector3(x-4.,h,-12.21),Vector3(x+4.,h,-12.21),.068,DARK)
	c._solid(Vector3(x,1.13,-12.21),Vector3(8.,2.26,.08),false)
	c._box(Vector3(x,1.909,-12.154),Vector3(7.95,.575,.046),"701632")
	for d in [-1.,1.]:
		for j in 2:
			c._box(Vector3(x+d*2.68,1.847+.11*j,-12.121),Vector3(2.45,.046,.023),WHITE)
	c._sign(Vector3(x,1.92,-12.11),"P A N T H E R S",.324,WHITE)

func digits(center:Vector3,digit:int):
	# Seven-segment amber lamps reuse the same emissive batch as the light poles.
	var pieces:int=[119,36,93,109,46][digit]
	for j in 7:
		var pos:=center+U*((1-j/3)*.392)
		var size:=Vector3(.327,.076,.042)
		if j%3:
			pos+=X*(.196 if j%3==2 else -.196)-U*.196
			size=Vector3(.076,.315,.042)
		var lit:bool=(pieces&(1<<j))!=0
		c._emit("b",pos,size,"ff931c" if lit else "382536",Basis.IDENTITY,"light" if lit else "plain")

func board():
	var p:=Vector3(0,3.28,-11.83)
	for d in [-1.,1.]:
		var post:Vector3=p+X*2.43*d-U*2.04
		c._box(post,Vector3(.28,2.48,.31),DARK)
		c._solid(post,Vector3(.28,2.48,.31))
	c._box(p,Vector3(7.76,3.46,.45),DARK)
	c._solid(p,Vector3(7.76,3.46,.45))
	c._box(p+Z*.24,Vector3(7.45,3.28,.08),WINE)
	c._box(p+Z*.28-U*.42,Vector3(7.17,2.12,.08),"221f31")
	c._box(p+U*1.78,Vector3(8.,.11,.59),STEEL)
	c.district=false # keep the headers legible from the far side of the street
	c._sign(p+Z*.31+U*1.12,"WILSON FIELD",.81,WHITE)
	c._sign(p-Z*.25,"PANTHERS",1.13,WHITE,PI)
	c._sign(p+Z*.34+U*.202,"QTR  3",.389,WHITE)
	for d in [-1.,1.]:
		c._sign(p+Z*.34+U*.202+X*2.57*d,"HOME" if d<0 else "GUEST",.389,WHITE)
	c.district=true
	var clock:=p+Z*.345-U*.696
	for j in 8:
		var x:float=[-2.87,-2.27,-.99,-.41,.41,.99,2.27,2.87][j]
		digits(clock+x*X,[1,4,0,3,4,2,1,0][j])
	for d in [-1.,1.]:
		c._emit("b",clock+U*.132*d,Vector3(.082,.082,.043),"ff931c",Basis.IDENTITY,"light")
		c._box(clock+X*1.743*d+U*.27,Vector3(.045,1.78,.051),"735268")
	c._anchor(p+1.8*U)

func light(p:Vector3):
	c._cyl(p+U*.54,.414,1.08,DARK)
	c._cyl(p+U*5.47,.198,10.9,STEEL)
	c._round_solid(p+U*5.47,.29,10.94)
	c._anchor(p+U*11.)
	var aim:=Basis(U,atan2(-p.x*.37,-p.z))*Basis(X,.51)
	var head:=p+U*10.79
	c._box(head,Vector3(2.53,1.07,.24),DARK,aim)
	for j in 2:
		for i in 5:
			var pos:=head+aim*Vector3((i-2)*.48,(j-.5)*.495,.141)
			c._emit("c",pos,Vector3(.406,.15,.406),"fff2bf",aim*Basis(X,PI*.5),"light")

func sideline():
	for d in [-1.,1.]:
		var base:=Vector3(11.77*d,0,11.68)
		c._box(base+U*.48,Vector3(4.3,.091,.48),STEEL)
		for j in [-1.,1.]:c._box(base+X*1.72*j+U*.244,Vector3(.11,.47,.37),DARK)
		c._solid(base+U*.258,Vector3(4.3,.516,.48))
		var cooler:Vector3=base-X*1.65*d
		c._cyl(cooler+U*.8,.43,.55,"f05f1c")
		c._cyl(cooler+U*1.096,.447,.09,WHITE)
		c._cyl(cooler+U*.55,.434,.054,WHITE)
		for j in 3:
			var bottle:Vector3=base+X*(1.43-.207*j)*d
			c._cyl(bottle+U*.65,.098,.24,"208e60")
			c._cyl(bottle+U*.79,.056,.057,"ff6918")
		for j in 4:
			var cone:Vector3=X*(17.+1.42*j)*d+Z*7.4
			c._box(cone+U*.06,Vector3(.264,.046,.264),"fd6424")
			c._emit("cone",cone+U*.253,Vector3(.25,.396,.25),"ff6a28")
			c._cyl(cone+U*.226,.157,.067,WHITE)
