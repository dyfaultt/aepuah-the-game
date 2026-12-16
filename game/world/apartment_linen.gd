extends RefCounted
## All curtains, blankets and pillows in one tower share a single indexed
## surface. Nothing simulates at runtime. Wrinkles follow gravity and corners.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
# The five clean variants store only packed arrays, never Nodes or Materials.
# Colors are mixed at placement so each bedroom can retain its own palette.
static var patterns:Dictionary={}
var c
var r
var pts:=PackedVector3Array()
var normals:=PackedVector3Array()
var colors:=PackedColorArray()
var tex:=PackedVector2Array()
var cloth:=PackedVector2Array()
var faces:=PackedInt32Array()

func _init(campus):
	c=campus
	r=c.rooms

func vertex(p:Vector3,col:Color,uv:Vector2,wear:float,shade:float):
	pts.append(p)
	tex.append(uv)
	colors.append(col)
	cloth.append(Vector2(wear,shade))

func grid(nx:int,ny:int):
	var stride:=nx+1
	var start:=pts.size()-stride*(ny+1)
	for j in ny+1:
		for i in nx+1:
			var a:=start+stride*j+i
			var du:=pts[a+1 if i<nx else a]-pts[a-1 if i>0 else a]
			var dv:=pts[a+stride if j<ny else a]-pts[a-stride if j>0 else a]
			normals.append(dv.cross(du).normalized())
			if i==nx or j==ny:continue
			faces.append_array(PackedInt32Array([a,a+1,a+stride,a+1,a+1+stride,a+stride]))

func flush():
	if pts.is_empty():return
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=pts
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_TEX_UV]=tex
	arrays[Mesh.ARRAY_TEX_UV2]=cloth
	arrays[Mesh.ARRAY_INDEX]=faces
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/apartment_linen.gdshader")
	mat.set_shader_parameter("patina",c.paint.plain.get_shader_parameter("patina"))
	var obj:=MeshInstance3D.new()
	obj.name=r.site.id+"_linen"
	obj.mesh=mesh
	obj.material_override=mat
	obj.transform=c.frame
	obj.visibility_range_end=31.
	obj.visibility_range_end_margin=3.
	c.add_child(obj)

func bed(at:Vector3,yaw:float,tint:String,accent:String,seed_no:int,wear:=.04):
	var b:=Basis(U,yaw)
	r.site.props+=1
	r.serial+=1
	c._slope(at+U*.3,Vector3(1.68,.6,2.21),b)
	var timber:="6c4033" if seed_no%2==0 else "553536"
	var light:="986445" if seed_no%2==0 else "7c4e3a"
	for sx in [-1.,1.]:
		for sz in [-1.,1.]:
			r.box(at+b*Vector3(.745*sx,.153,.965*sz),Vector3(.112,.28,.118),timber,false,yaw,"oak")
		r.box(at+b*Vector3(.81*sx,.727,-1.053),Vector3(.111,1.22,.114),timber,false,yaw,"oak")
		r.box(at+b*Vector3(.809*sx,1.33,-1.053),Vector3(.151,.053,.153),light,false,yaw,"oak")
	r.box(at+U*.284,Vector3(1.654,.213,2.197),timber,false,yaw,"oak")
	r.box(at+b*Vector3(0.,.705,-1.053),Vector3(1.623,1.102,.08),light,false,yaw,"oak")
	for i in 7:
		r.box(at+b*Vector3((i-3)*.212,.962,-1.),Vector3(.167,.472,.052),timber,false,yaw,"oak")
	r.box(at+b*Vector3(0.,1.204,-1.023),Vector3(1.584,.047,.166),timber,false,yaw,"oak")
	var sheet:="c29c64" if wear>.45 else "f2d8ad"
	r.box(at+b*Vector3(0.,.504,.037),Vector3(1.622,.249,2.093),sheet,false,yaw,"fabric")
	r.box(at+b*Vector3(0.,.459,.037),Vector3(1.646,.023,2.106),"d9af76",false,yaw)
	if is_equal_approx(wear,.04):
		put_clean(at,b,Color(tint),Color(accent),posmod(seed_no,5))
	else:
		stitch(at,b,Color(tint),Color(accent),seed_no,wear)

func put_clean(at:Vector3,b:Basis,tint:Color,accent:Color,k:int):
	if not patterns.has(k):
		var pattern=new(c)
		pattern.stitch(Vector3.ZERO,Basis.IDENTITY,Color.RED,Color.GREEN,k,.04)
		patterns[k]=[pattern.pts,pattern.normals,pattern.colors,pattern.tex,pattern.cloth,pattern.faces]
	var parts:Array=patterns[k]
	var source_pts:PackedVector3Array=parts[0]
	var source_normals:PackedVector3Array=parts[1]
	var masks:PackedColorArray=parts[2]
	var indices:PackedInt32Array=parts[5]
	var offset:=pts.size()
	pts.append_array(Transform3D(b,at)*source_pts)
	normals.append_array(Transform3D(b,Vector3.ZERO)*source_normals)
	tex.append_array(parts[3])
	cloth.append_array(parts[4])
	# Red and green store base-color weights. Blue is the amount of white
	# mixed into bright hems. The alpha channel carries the stitch pattern.
	var palette:Dictionary={}
	for mask in masks:
		if not palette.has(mask):
			var col:Color=tint*(mask.r-mask.b)+accent*(mask.g-mask.b)+Color.WHITE*mask.b
			col.a=mask.a
			palette[mask]=col
		colors.append(palette[mask])
	if offset==0:faces.append_array(indices)
	else:
		for idx in indices:faces.append(idx+offset)

func stitch(at:Vector3,b:Basis,tint:Color,accent:Color,seed_no:int,wear:float):
	# Crooked pillows with a pinched seam, sunken center and gathered ticking.
	for k in 2:
		var dx:float=(-.386 if k==0 else .371)
		var twist:float=.052*sin(float(seed_no+k))+.304*wear*(1. if k==0 else -1.)
		var pos:=at+b*Vector3(dx,.627,-.684+wear*(.083 if k==1 else -.033))
		pillow(pos,b*Basis(U,twist),accent,wear,float(k+seed_no))
	cover(at,b,tint,accent,float(seed_no),wear)

func pillow(at:Vector3,b:Basis,tint:Color,wear:float,phase:float):
	tint.a=.034
	const N:=12
	const M:=9
	for j in M+1:
		var z:=float(j)/M*2.-1.
		for i in N+1:
			var x:=float(i)/N*2.-1.
			var loft:=sqrt(maxf(0.,(1.-x*x*x*x)*(1.-z*z*z*z)))
			var dent:=(.054+.069*wear)*exp(-6.6*((x+.202*sin(phase))*x+z*z*.751))
			var wrinkle:=.014*sin(11.*x+phase+z*3.6)
			var height:=.016+loft*(.184-dent+wrinkle)+.043*(1.-z)-.054*maxf(0.,z)
			var col:=tint
			if i==0 or j==0 or i==N or j==M:col=col.darkened(.185)
			var pos:=at+b*Vector3(x*.39*(1.-.054*z*z),height,z*.276*(1.-.064*x*x))
			vertex(pos,col,Vector2(.51+x*.42,.403+z*.281),wear,1.-dent*1.341)
	grid(N,M)

func cover(at:Vector3,b:Basis,tint:Color,accent:Color,phase:float,wear:float):
	# Flatten the center on the mattress. Beyond the bound hem, turn downward
	# through a short circular arc then drape each side into uneven pleats.
	var nx:=34 if wear>.5 else 26
	var ny:=28 if wear>.5 else 18
	var rolled:=wear>.5 and phase==2.
	tint.a=.997 if phase==1. or phase==3. else .044
	accent.a=.35
	for j in ny+1:
		var v:=float(j)/ny
		for i in nx+1:
			var u:=float(i)/nx
			var x:=(u-.5)*2.562
			var edge_curve:=.122*sin(x*3.815+phase)+.19*x*sin(phase)
			var head:=-.423+wear*(.173+edge_curve)
			var toe:=1.519+.063*sin(phase+x*4.28)+wear*.123*x
			# A worn fleece pulled diagonally off the mattress. Folding the
			# corner across its diagonal reveals the contrasting underside.
			if rolled:head+=.326*(1.-smoothstep(-.613,.324,x))
			var z:=lerpf(head,toe,v)
			var turn:float=maxf(.0,x-.526-z*1.08) if rolled else .0
			if turn>0.:
				x-=.93*turn
				z+=.81*turn
			var crease:=v+.113*wear*sin(phase+x*3.37+v*3.26)
			var cast:=sin(x*9.91+z*5.992+phase)+.48*sin(x*21.02+z*8.2)
			var fold:=.033*cast+.069*cos(12.56*crease+.321*cast)
			fold+=.034*sin(x*16.521-z*9.12+phase)
			var gather:=.206*exp(-pow((crease-.192)*12.,2.))+.109*exp(-pow((crease-.332)*28.,2.))
			var loft:=.098+(.13+.87*wear)*fold+wear*gather
			if rolled:loft=.092+.487*fold+.49*gather+.12*exp(-pow((x+.246)*6.,2.))
			var side:=maxf(0.,absf(x)-.766)
			var foot:=maxf(0.,z-1.043)
			var drop:=Vector2(side,foot).length()
			var height:=.652+maxf(.041,loft)*(1.-.651*smoothstep(.03,.311,drop))-maxf(.0,drop-.055)
			var px:=clampf(x,-.766,.766)+signf(x)*minf(side,.141)
			px+=signf(x)*(.026+.029*wear)*smoothstep(.0,.161,side)*sin(z*12.21+phase+.516*cast)
			var pz:=minf(z,1.043)+minf(foot,.118)+.048*wear*sin(x*14.+phase)*smoothstep(.0,.186,foot)
			if v<.18:
				height+=.082*cos((v-.077)*13.)+.019*sin(x*14.)
				pz-=.048*sin(19.*v)
			if turn>0.:
				height+=.141*smoothstep(.0,.21,turn)+.087*exp(-pow((turn-.103)*12.,2.))
			var col:=tint
			if rolled and (j==ny-4 or j==ny-6 or j==ny-7):col=tint.lerp(accent,.798)
			if (j<3 or j==ny-2 or i==1 or i==nx-1):col=accent
			if j==0 or j==ny or i==0 or i==nx:col=tint.darkened(.246)
			if v<.184:col=col.lightened(.112)
			if turn>.051:col=accent.lerp(tint,.23)
			if rolled:col.a=.0
			var occlusion:=clampf(.916+fold*(.774+wear)-drop*.38,.591,1.026)
			vertex(at+b*Vector3(px,height,pz),col,Vector2(x+.796,z+.17),wear,occlusion)
	grid(nx,ny)

func curtain(at:Vector3,yaw:float,width:float,length:float,tint:String,tie:=0.,wear:=.039):
	var b:=Basis(U,yaw)
	var base:=Color(tint)
	base.a=.038
	var nx:=maxi(18,ceili(width*38.))
	const NY:=14
	for j in NY+1:
		var v:=float(j)/NY
		var gather:=exp(-pow((v-.611)*5.,2.))*absf(tie)
		for i in nx+1:
			var u:=float(i)/nx
			var angle:=u*TAU*roundf(width*5.)+.33*sin(v*3.82+u*5.)
			var groove:=.588*sin(angle)+.381*cos(angle*1.362)+.281*sin(angle*1.71)
			var x:=width*((u-.5)*(1.-gather*.652)+.224*gather*signf(tie))
			var h:=-v*length+(.039*sin(angle*.416)+.031*groove)*v*v
			var z:=(.093*groove+.027*sin(u*6.+v*7.))*(1.-gather*.433)
			var tone:=base
			if j==NY-1 or i==0 or i==nx:tone=tone.darkened(.146)
			if tie!=0. and j==9:tone=Color("d3a658")
			tone.a=.024
			vertex(at+b*Vector3(x,h,z),tone,Vector2(u*width,v*length),wear,.843+groove*.153)
	grid(nx,NY)

# Superelliptic upholstery. The same loft can be a puffy square seat, a
# piped cylindrical arm or a padded back, with separate collision envelopes.
static func softened(t:float,e:float)->float:
	return signf(t)*pow(absf(t),e)

func bolster(at:Vector3,b:Basis,size:Vector3,col:Color,welt:Color,shape:float,wear:float):
	const LON:=16
	const LAT:=8
	col.a=.047
	welt.a=.03
	for j in LAT+1:
		var v:=float(j)/LAT
		var phi:=(v-.5)*(PI-.00021)
		var h:=softened(sin(phi),shape)
		var ring:=.000061 if j==0 or j==LAT else softened(cos(phi),shape)
		var material:=col.lerp(welt,.281) if j==4 else col
		for i in LON+1:
			var u:=float(i)/LON
			var x:=softened(cos(u*TAU),shape)
			var z:=softened(sin(u*TAU),shape)
			var q:=Vector3(x*ring,h,z*ring)*size*.5
			q.y-=wear*.057*exp(-4.*(x*x+z*z))
			if j==4:q*=1.021
			vertex(at+b*q,material,Vector2(u*1.791,v),wear,.814+.184*minf(1.,h+.453))
	grid(LON,LAT)

func sofa(at:Vector3,yaw:float,tint:String,accent:String,variant:int,wear:=.017):
	var b:=Basis(U,yaw)
	var base:=Color(tint)
	var trim:=Color(accent)
	var frame:="603d36" if variant%2==0 else "432b31"
	c._slope(at+U*.42,Vector3(2.42,.84,.92),b)
	r.serial+=1
	r.site.props+=1
	for d in [-1.,1.]:
		for k in [-1.,1.]:
			r.beam(at+b*Vector3(1.066*d,.031,.374*k),at+b*Vector3(.99*d,.277,.34*k),.081,frame)
	r.box(at+U*.218,Vector3(2.319,.184,.831),frame,false,yaw,"oak")
	r.box(at+U*.212+b.z*.429,Vector3(2.292,.052,.039),accent,false,yaw)
	# A Chesterfield at Court has a continuous back and high rolled arms.
	var formal:=variant==1 or variant==3
	var count:=2 if formal else 3
	var span:=1.971/count
	if formal:
		bolster(at+b*Vector3(.0,.689,-.309),b*Basis(X,-.141),Vector3(2.321,.911,.329),base,trim,.318,wear)
		for j in 2:
			for i in 7:
				var q:=at+b*Vector3((i-3)*.261+(j-.50)*.106,.693+.204*j,-.123-.024*j)
				r.beam(q-b.z*.035,q+b.z*.007,.057,accent)
	for i in count:
		var x:float=(i-(count-1)*.5)*span
		var shade:=base.lightened(.04*i).darkened(wear*.166*(i%2))
		var tilt:=.056*wear*cos(float(i))
		bolster(at+b*Vector3(x,.392,.077),b*Basis(Z,tilt),Vector3(span+.01,.232,.776),shade,trim,.343,wear)
		if not formal:
			bolster(at+b*Vector3(x,.712,-.297),b*Basis(X,-.208+tilt),Vector3(span+.007,.682,.324),shade,trim,.417,wear)
	for d in [-1.,1.]:
		var q:=at+b*Vector3(1.092*d,.534,0.)
		bolster(q,b,Vector3(.256,.544 if formal else .373,.891),base,trim,.416,wear)
		if formal:
			bolster(q+U*.281,b*Basis(X,PI*.5),Vector3(.378,.996,.349),base,trim,.921,wear)
			r.beam(q+b.z*.479+U*.281,q+b.z*.506+U*.281,.152,accent)
		else:r.box(q+U*.136,Vector3(.221,.056,.933),frame,false,yaw,"oak")
		if (variant==2 and d>0) or (wear>.41 and d<0):continue
		var pillow:=trim if d<0. else Color(tint).lightened(.332)
		bolster(at+b*Vector3(.748*d,.707,.045),b*Basis(X,-.233)*Basis(Z,-.268*d),Vector3(.434,.433,.228),pillow,base,.56,wear*.672)
