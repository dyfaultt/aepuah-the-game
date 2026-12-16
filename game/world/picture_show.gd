extends RefCounted
## An open-air theater facing north across Lomita.
const CENTER:=Vector3(-49.,0.,169.)
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const INK:="28223a"
const CREAM:="fff3c9"
const PINK:="ee464a"
const MINT:="51e0c8"
const BLUE:="1b6670"
const LEMON:="ffbf32"
const SCREEN:=Vector3(0.,6.25,-8.5)
const LENS:=Vector3(0.,3.86,8.39)
var c
static var movie:QuadMesh
static var shaft:CylinderMesh

func build(campus):
	c=campus
	var saved:Transform3D=c.frame
	var previous:bool=c.district
	var state:int=c.rng.state
	c.frame=Transform3D(Basis(U,PI),CENTER-c.position)
	c.district=true
	c._emit("b",U*.006,Vector3(55.,.074,21.),"605a69",Basis.IDENTITY,"asphalt")
	screen()
	projection()
	# Spectators walk in under the projector. Two paved crossings lead to the stalls.
	c._emit("b",Vector3(0.,.014,11.93),Vector3(3.07,.082,2.89),"decaad",Basis.IDENTITY,"stone")
	kiosk()
	roadside()
	for d in [-1.,1.]:
		c._palm(Vector3(d*11.81,0.,-8.95),11.6+d*1.29,d*.61)
		c._palm(Vector3(d*26.17,0.,4.42),8.8-d*1.19,d*.52)
		c._box(Vector3(13.35*d,.05,-8.66),Vector3(26.3,.007,.127),CREAM)
		c._box(Vector3(27.21*d,.05,0),Vector3(.094,.007,20.21),CREAM)
		var lane:=Vector3(9.2*d,.016,11.93)
		c._emit("b",lane,Vector3(6.27,.082,2.89),"625d68",Basis.IDENTITY,"asphalt")
		c._box(lane+U*.053,Vector3(.166,.009,1.699),CREAM)
		for side in [-1.,1.]:
			c._box(lane+Vector3(.224*side,.053,-.581*d),Vector3(.168,.011,.765),CREAM,Basis(U,.735*d*side))
		festoon(d)
		parking(d)
		seats(d)
	c._flush()
	c.frame=saved
	c.district=previous
	c.rng.state=state

func sign_at(p:Vector3,title:String,size:float,ink:String,distance:=80.):
	c._sign(p,title,size,ink)
	var label:Label3D=c.get_child(-1)
	label.visibility_range_end=distance

func glow(p:Vector3,span:Vector3,tone:String):
	c._emit("b",p,span,tone,Basis.IDENTITY,"light")

func bulb(p:Vector3):
	c._emit("s",p,Vector3(.132,.174,.132),"ffdf82",Basis.IDENTITY,"light")

func screen():
	for side in [-1.,1.]:
		for x in [2.74,7.32]:
			var column:=Vector3(x*side,1.14,-8.79)
			c._box(column,Vector3(.304,2.28,.41),INK)
			c._solid(column,Vector3(.304,2.28,.41))
		c._solid(Vector3(5.03*side,1.123,-8.79),Vector3(4.6,2.246,.149))
		c._beam(Vector3(2.74*side,.15,-8.79),Vector3(7.32*side,2.39,-8.79),.149,BLUE,"b")
		c._beam(Vector3(2.74*side,2.39,-8.79),Vector3(7.32*side,.15,-8.79),.149,BLUE,"b")
	var frame:=SCREEN-Z*.314
	c._box(frame,Vector3(17.38,8.74,.552),INK)
	c._solid(frame,Vector3(17.38,8.74,.552))
	for side in [-1.,1.]:
		c._box(SCREEN+U*4.371*side,Vector3(17.51,.187,.894),BLUE)
		glow(SCREEN+U*4.33*side+Z*.45,Vector3(17.49,.056,.041),MINT)
		c._box(SCREEN+X*8.46*side,Vector3(.34,8.62,.357),PINK)
		for j in 19:bulb(SCREEN+Vector3(8.46*side,(j-9)*.451,.196))
	c._anchor(SCREEN+U*4.43)
	# One shared shader animates the entire original title card at the
	# visible screen resolution. No second camera, video or SubViewport.
	if not movie:
		movie=QuadMesh.new()
		movie.size=Vector2(16.43,8.17)
		var mat:=ShaderMaterial.new()
		mat.shader=Shader.new()
		mat.shader.code=FILM
		movie.material=mat
	var show:=MeshInstance3D.new()
	show.name="OrangeOrbit"
	show.mesh=movie
	show.position=c.frame*SCREEN
	show.basis=c.frame.basis
	show.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	show.visibility_range_end=144.
	c.add_child(show)
	for title in [["ORANGE",1.296,2.144],["ORBIT",-1.021,2.676]]:
		var at:=SCREEN+Vector3(-3.71,title[1],.058)
		sign_at(at+Vector3(.108,-.128,-.02),title[0],title[2],"c6305d",119.)
		sign_at(at,title[0],title[2],CREAM,119.)
	sign_at(SCREEN+Vector3(-3.71,2.94,.047),"A   S T U D E N T   F I L M",.317,MINT)
	sign_at(SCREEN+Vector3(-3.71,-2.82,.047),"THE  SKY  IS  FALLING.   AGAIN.",.371,CREAM)

func projection():
	for side in [-1.,1.]:
		var post:=Vector3(1.64*side,1.675,9.18)
		c._cyl(post,.164,3.35,BLUE)
		c._round_solid(post,.188,3.35)
		c._cyl(post-U*1.264,.348,.829,PINK)
	var cap:=Vector3(0.,3.31,9.18)
	c._box(cap,Vector3(3.67,.188,1.32),INK)
	c._solid(cap,Vector3(3.67,.188,1.32),false)
	c._box(cap+U*.539,Vector3(2.134,.951,1.154),BLUE)
	c._solid(cap+U*.539,Vector3(2.134,.951,1.154),false)
	c._anchor(cap+U*1.092)
	for i in 5:c._box(cap+Vector3(-.84,.301+i*.122,-.602),Vector3(.297,.035,.06),INK)
	c._box(cap+U*1.04,Vector3(2.27,.087,1.31),PINK)
	sign_at(cap+U*.517+Z*.596,"PROJECTION",.319,CREAM)
	c._emit("c",LENS+Z*.11,Vector3(.51,.31,.51),INK,Basis(X,PI*.5))
	c._emit("c",LENS-Z*.06,Vector3(.349,.057,.349),CREAM,Basis(X,PI*.5),"light")
	var end:=SCREEN+Z*.659
	if not shaft:
		shaft=CylinderMesh.new()
		shaft.radial_segments=20
		shaft.rings=0
		shaft.top_radius=.027
		shaft.bottom_radius=1.
		shaft.cap_top=false
		shaft.cap_bottom=false
		shaft.height=LENS.distance_to(end)
		var mat:=ShaderMaterial.new()
		mat.shader=Shader.new()
		mat.shader.code="""
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
void fragment(){
	float glow=(.12+.88*pow(1.-UV.y,3.))*(.94+.06*sin(TIME*35.));
	ALBEDO=vec3(.45,.81,1.);
	ALPHA=glow*.071*pow(abs(dot(VIEW,NORMAL)),.93);
}
"""
		shaft.material=mat
	var beam:=MeshInstance3D.new()
	beam.mesh=shaft
	beam.transform=c.frame*Transform3D(Basis(Quaternion(U,end.direction_to(LENS)))*Basis.from_scale(Vector3(6.51,1.,2.66)),(LENS+end)*.5)
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.visibility_range_end=51.
	c.add_child(beam)

func festoon(d:float):
	var start:=Vector3(d*14.14,5.26,-8.71)
	var end:=Vector3(d*15.33,4.41,9.46)
	for p in [start,end]:
		c._cyl(p-U*p.y*.5,.129,p.y,INK)
		c._round_solid(p-U*p.y*.5,.157,p.y)
	var prev:=start
	for j in range(1,15):
		var t:=float(j)/14.
		var q:=start.lerp(end,t)-U*(3.61*t*(1.-t))
		c._beam(prev,q,.033,INK)
		bulb(q-U*.101)
		prev=q

func parking(d:float):
	var base:Transform3D=c.frame
	c.frame=base*Transform3D(Basis(U,d*.241),Vector3(8.69*d,0.,3.05))
	for j in 4:
		c._box(Vector3((j-1.5)*d*3.67,.05,0.),Vector3(.082,.007,6.54),CREAM)
	for j in 3:
		var x:float=(j-1)*d*3.67
		c._box(Vector3(x,.119,-3.15),Vector3(1.56,.171,.183),"f2daa5")
		if j!=1:
			var lot:int=(0 if d<0 else 2)+j/2
			var id:int=[7,0,4,1][lot]
			c.fleet.at(Vector3(x,.041,0.),PI,id,["d84742","377ba6","faf2c8","49ad94"][lot])
		var box:=Vector3(x+1.48*d,1.03,-1.256)
		c._cyl(box-U*.48,.067,1.01,INK)
		c._box(box,Vector3(.292,.418,.243),BLUE)
		for k in 4:c._box(box+Vector3(0,.026+k*.034,.13),Vector3(.215,.016,.021),CREAM)
	c.frame=base

func seats(d:float):
	for i in 4:
		var tone:String=[PINK,MINT,LEMON,BLUE][i]
		var base:=Vector3((3.31+1.124*i)*d,0.,-3.02)
		c._box(base+U*.443,Vector3(.768,.079,.69),tone)
		c._box(base+U*.793+Z*.413,Vector3(.768,.754,.08),tone,Basis(X,.201))
		for j in [-1.,1.]:
			var leg:Vector3=base+X*.357*j
			c._beam(leg+Z*.327,leg-Z*.356+U*.519,.051,CREAM)
			c._beam(leg-Z*.32,leg+Z*.52+U*1.19,.049,CREAM)
			c._box(base+X*.223*j+U*.793+Z*.462,Vector3(.079,.748,.022),CREAM,Basis(X,.201))
		c._solid(base+U*.245,Vector3(.78,.489,.688),false)
		c._solid(base+U*.606+Z*.42,Vector3(.78,1.2,.188),false)
	c._footprint(Vector3(4.996*d,.593,-2.97),Vector3(4.17,1.186,.93))

func kiosk():
	var p:=Vector3(-20.61,0.,-1.73)
	c._box(p+U*1.52,Vector3(7.7,3.04,4.29),BLUE)
	c._solid(p+U*1.52,Vector3(7.7,3.04,4.29))
	c._box(p+U*.504,Vector3(7.83,1.01,4.37),PINK)
	var front:=p+Z*2.21
	c._box(front+U*1.824,Vector3(6.95,1.676,.19),INK)
	for j in 5:c._box(front+Vector3((j-2)*1.63,1.81,.132),Vector3(.079,1.616,.12),CREAM)
	c._box(front+U*1.1+Z*.32,Vector3(7.31,.126,.798),CREAM)
	for j in 6:
		var cup:=front+Vector3((j-2.5)*.451,1.319,.341)
		c._cyl(cup,.193,.322,PINK if j%3 else MINT)
		c._cyl(cup+U*.16,.212,.046,CREAM)
		c._cyl(cup+U*.231,.013,.156,PINK)
	for d in [-1.,1.]:
		var tin:=front+Vector3(d*2.52,1.374,.345)
		c._box(tin,Vector3(.947,.428,.466),PINK)
		for j in 5:
			c._box(tin+Vector3((j-2)*.194,0.,.239),Vector3(.106,.402,.03),CREAM)
			c._emit("s",tin+Vector3((j-2)*.147,.198,.012),Vector3(.354,.395-.056*abs(j-2),.407),CREAM,Basis.IDENTITY,"light")
		c._box(tin+U*.743,Vector3(1.22,.36,.49),BLUE)
		sign_at(tin+U*.74+Z*.267,"KETTLE   $3" if d>0 else "BUTTER   $3",.192,CREAM,31.)
		for side in [-1.,1.]:
			c._box(tin+Vector3(.441*side,.364,.159),Vector3(.042,.408,.035),PINK)
	glow(front+Vector3(0,.825,.024),Vector3(6.96,.088,.072),LEMON)
	c._box(p+U*3.105,Vector3(8.31,.293,5.22),PINK)
	c._solid(p+U*3.105,Vector3(8.31,.293,5.22),false)
	for i in 23:
		var corner:=front+Vector3((i-11)*.341,2.64,.371)
		var tone:String=PINK if i%2==0 else CREAM
		c._box(corner,Vector3(.346,.097,1.023),tone,Basis(X,.32))
		c._box(corner+Vector3(0.,-.247,.47),Vector3(.344,.237,.081),tone)
	var header:=p+Vector3(0.,3.792,2.225)
	c._box(header,Vector3(6.58,1.27,.31),INK)
	sign_at(header+Z*.174,"POPCORN   &   SODA",.752,CREAM)
	c._solid(header,Vector3(6.58,1.27,.31),false)
	for j in 22:bulb(header+Vector3((j-10.5)*.294,.486,.202))
	c._anchor(p+U*3.25)

func roadside():
	var p:=Vector3(20.73,0.,6.73)
	for d in [-1.,1.]:
		c._cyl(p+X*2.22*d+U*2.14,.216,4.28,BLUE)
		c._round_solid(p+X*2.22*d+U*2.14,.216,4.28)
	var mid:=p+U*4.67
	c._box(mid,Vector3(7.87,3.83,.52),INK)
	c._solid(mid,Vector3(7.87,3.83,.52),false)
	c._box(mid+Z*.279,Vector3(7.449,3.427,.087),PINK)
	c._box(mid+Z*.341-U*.924,Vector3(7.215,1.347,.074),CREAM)
	sign_at(mid+Z*.37+U*.742,"CITRUS   DRIVE-IN",1.018,CREAM)
	sign_at(mid+Z*.398-U*.91,"ORANGE   ORBIT      •      8 PM",.531,INK)
	for d in [-1.,1.]:
		for j in 23:bulb(mid+Vector3((j-11)*.34,1.798*d,.319))
		for j in 10:bulb(mid+Vector3(3.799*d,(j-4.5)*.34,.319))
	c._emit("c",mid+U*2.375,Vector3(1.66,.342,1.66),LEMON,Basis(X,PI*.5),"light")
	c._box(mid+Vector3(.379,3.16,0.),Vector3(.734,.279,.097),MINT,Basis(Z,.39))
	c._anchor(mid+U*2.03)

const FILM:="""
shader_type spatial;
render_mode unshaded;
float hash(vec2 p){return fract(52.982*fract(dot(p,vec2(.0671,.00584))));}
float disc(vec2 p,vec2 radius){return 1.-smoothstep(.968,1.,length(p/radius));}
void fragment(){
	vec2 q=vec2(UV.x*2.,1.-UV.y);
	float t=TIME;
	vec3 night=vec3(.008,.004,.053), amber=vec3(1.,.49,.036), gold=vec3(1.,.84,.31);
	vec3 sky=mix(vec3(.828,.089,.106),vec3(.11,.013,.147),smoothstep(.18,.56,q.y));
	sky=mix(sky,night,smoothstep(.49,.99,q.y));
	vec2 cell=q*vec2(57.,47.);
	float flicker=hash(floor(cell));
	sky+=gold*disc(fract(cell)-.5,vec2(.132))*step(.952,flicker)*(.45+.29*sin(t*2.+flicker*118.));
	vec2 sun=q-vec2(1.467,.475);
	sky+=vec3(.64,.11,.032)*max(0.,.536-length(sun));
	float stripe=smoothstep(.28,.34,fract(sun.y*24.));
	float mask=disc(sun,vec2(.358))*max(stripe,smoothstep(-.063,.06,sun.y));
	sky=mix(sky,mix(amber,gold,smoothstep(.43,.85,q.y)),mask);
	vec2 saucer=q-vec2(1.485+.178*sin(t*.379),.647+.037*sin(t*.919));
	vec2 road=q-vec2(1.456,.185);
	float ridge=.218+.041*cos(13.*q.x)+.031*cos(24.*q.x)+.021*sin(q.x*33.);
	sky=mix(sky,vec3(.116,.015,.136),1.-smoothstep(ridge,ridge+.004,q.y));
	float x=floor(q.x*34.);
	float roof=.158+.085*hash(vec2(x,1.));
	if(q.y<roof){
		sky=night;
		vec2 grid=q*vec2(102.,84.);
		float pane=step(.71,hash(floor(grid)))*step(.45,fract(grid.x))*step(.45,fract(grid.y));
		sky+=pane*amber*.47;
	}
	if(road.y<0.){
		sky=night+vec3(.042,.004,.05);
		float line=abs(road.x+road.y*.33);
		float slope=-road.y*1.92+.004;
		if(line<slope)sky=vec3(.08,.018,.109);
		if(abs(line-slope)<.006)sky=vec3(.994,.11,.21);
		if(line<.012 && fract(.118/(.023-road.y)+t*1.71)>.46)sky=gold;
	}
	float beam=max(0.,1.-abs(saucer.x)/(.032+.39*max(-saucer.y,0.)));
	sky+=vec3(.169,.81,.707)*beam*step(saucer.y,-.011)*smoothstep(.12,.342,q.y);
	sky=mix(sky,night,disc(saucer-vec2(0.,.029),vec2(.082,.066)));
	sky=mix(sky,vec3(.027,.49,.662),disc(saucer-vec2(0.,.038),vec2(.069,.045)));
	sky=mix(sky,night,disc(saucer,vec2(.201,.044)));
	sky+=vec3(.078,.984,.873)*disc(saucer,vec2(.166,.009));
	sky+=gold*disc(vec2(fract((saucer.x+t*.096)*22.)-.5,saucer.y-.02),vec2(.17,.005))*step(abs(saucer.x),.134);
	float fade=smoothstep(.38,1.1,q.x);
	sky=mix(mix(night,vec3(.046,.004,.092),q.y),sky,.21+.79*fade);
	float grain=hash(FRAGCOORD.xy+floor(t*13.));
	ALBEDO=sky*(.946+grain*.092)+.008*grain;
}
"""
