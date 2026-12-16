extends RefCounted
## Local coordinates follow the lot, with +Z facing the street. Independent
## ornament generation leaves the seeded layout and collision volumes intact.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const MASK_SIZE:=2400
const FLOWERS:=["fffde0","ff7371","ffb01c","f85591","fffff8"]
const CUTS:=["38662d","518c2a","759b29","649f34"]
const IRON:="4e2941"
const CREAM:="fff1ce"
var mask:Image
var rng:=RandomNumberGenerator.new()
static var carpet:MultiMesh

func begin():
	rng.seed=665013
	mask=Image.create_empty(MASK_SIZE,MASK_SIZE,false,Image.FORMAT_L8)
	mask.fill(Color.WHITE)

func exclude(center:Vector3,span:Vector3):
	var mid:=Vector2(center.x,center.z)*6.+Vector2.ONE*1200.
	var half:=Vector2(span.x,span.z)*3.
	var start:=Vector2i((mid-half).floor())
	var size:=Vector2i((mid+half).ceil())-start
	mask.fill_rect(Rect2i(start,size),Color.BLACK)

func grass(c):
	# The central promenade has a bespoke, denser lawn.
	exclude(c.position+Z*5.,Vector3(34.,0.,54.))
	for site in c.rooms.sites.values():
		exclude(site.aabb.get_center(),site.aabb.size+Vector3(.22,0,.22))
	if not carpet:
		carpet=MultiMesh.new()
		carpet.mesh=c.meshes.blades
		carpet.transform_format=MultiMesh.TRANSFORM_3D
		var cells:=PackedVector3Array()
		# The lawn fades entirely by 16 m. Keep the full resolution around
		# the viewer but never submit the invisible corners of the patch.
		for j in 36:
			for i in 36:
				var center:=Vector3(i-17.5,0.,j-17.5)
				if center.length_squared()<=18.1*18.1:cells.append(center)
		carpet.instance_count=cells.size()
		for i in cells.size():carpet.set_instance_transform(i,Transform3D(Basis.IDENTITY,cells[i]))
		carpet.custom_aabb=AABB(Vector3(-201,-.32,-201),Vector3(402,1.,402))
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://verge.gdshader")
	mat.set_shader_parameter("mown",ImageTexture.create_from_image(mask))
	var node:=MultiMeshInstance3D.new()
	node.name="NeighborhoodLawns"
	node.multimesh=carpet
	node.position=-c.position
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(node)
	mask=null

func spray(c,at:Vector3,w:float,d:float,h:float,n:int,color:int):
	# Mixed low flower border with large glossy rosettes behind the heads.
	if at.y<.1:c._shade(at,w*1.48+.41,d*1.46+.3)
	for i in maxi(3,roundi(w/.47)):
		var root:=at+Vector3((rng.randf()-.5)*w,0.,(rng.randf()-.5)*d)
		c._canopy(root+U*h*.38,Vector3(.872,h*.956,.648),CUTS[i%4])
		for j in 5:
			var basis:=Basis(U,j*2.4+i*.28)
			c._emit("lance",root,Vector3(.177,h*rng.randf_range(.72,1.71),.419),CUTS[(i+j)%4],basis,"leaf")
	for i in n:
		var tip:=at+Vector3((rng.randf()-.5)*w,rng.randf_range(.73,1.21)*h,(rng.randf()-.5)*d)
		c._canopy(tip-U*h*.317,Vector3(.375,h*.681,.384),CUTS[(i+1)%4])
		var twist:=Basis(U,rng.randf()*TAU)*Basis(X,rng.randf_range(.224,1.402))
		var dia:=rng.randf_range(.139,.241)
		c._emit("daisy",tip,Vector3.ONE*dia,FLOWERS[color if i%3 else (color+1)%5],twist,"leaf")
		c._emit("bloom",tip+twist.y*.011,Vector3.ONE*dia*.302,"ffac16")

func palm(c,at:Vector3,h:float,lean:float):
	c._shade(at,2.76,2.53)
	var base:=at
	var thick:=h*.048
	for j in 7:
		var t:=(j+1)/7.
		var end:=at+Vector3(t*t*lean,h*t,0)
		c._beam(base,end+U*.047,thick*(1.-t*.316),"a87456","palmwood","bark")
		base=end
	for j in 16:
		var axis:=Basis(U,j*2.407)*Basis(X,-.52+.46*(j%3))
		var size:=h*(.22+.072*float(j%3))
		c._emit("frond",base+U*.029*j,Vector3(size*.923,size,size),["828a2a","71a02f","d0b33c"][j%3],axis,"leaf")

func jacaranda(c,at:Vector3,h:float,pink:=true):
	var fork:=at+Vector3(.319,h*.427,.11)
	c._shade(at,4.68,4.49)
	c._beam(at,fork,.492,"825449","t")
	for i in 5:
		var down:=Vector3(cos(i*2.412),0.,sin(i*2.412))
		var elbow:=fork+down*h*.159+U*h*.11
		var end:=fork+down*h*.275+U*h*(.271 if i%2 else .434)
		c._beam(fork,elbow,.327,"774b46","t")
		c._beam(elbow,end,.23,"935d45","t")
		c._canopy(end,Vector3(3.69,2.65,3.),"80399b" if pink else "28613c")
		for j in 5:
			var p:=end+Vector3(cos(j*2.366)*1.17,.252+j*.141,sin(j*2.366)*1.31)
			var palette:=["a041ca","c94fdd","fcc0f2"] if pink else ["58972b","8fbb3b","b4d852"]
			c._canopy(p,Vector3(2.18,1.58,1.897)*rng.randf_range(.78,1.19),palette[j%2])
			c._canopy(p+U*.676,Vector3(1.221,.864,1.19),palette[2] if j%2 else palette[1])

func lamppost(c,p:Vector3):
	# Turned cast iron foot, flared cap and luminous milk glass.
	c._shade(p,1.34,1.24)
	c._box(p+U*.136,Vector3(.501,.27,.501),"ae8876")
	c._cyl(p+U*1.92,.129,3.31,IRON)
	for ring in [[.352,.393,.139],[.473,.336,.134],[.761,.267,.584],[1.04,.312,.072],[1.116,.279,.062],[3.26,.194,.118],[3.4,.264,.077],[3.461,.343,.094],[4.01,.481,.063],[4.07,.291,.089],[4.16,.127,.092]]:
		c._cyl(p+U*ring[0],ring[1],ring[2],IRON)
	c._emit("s",p+U*3.744,Vector3(.536,.609,.536),"ffdb98",Basis.IDENTITY,"light")
	c._emit("bloom",p+U*4.223,Vector3.ONE*.139,IRON)
	for i in [-1.,1.]:
		c._beam(p+Vector3(.141*i,3.516,0),p+Vector3(.201*i,4.,0),.021,IRON)

func landmark(c,i:int):
	# Front planting echoes each reference's setbacks, without obscuring the
	# identifying windows or changing the gameplay footprint of the lot.
	match i:
		0:
			spray(c,Vector3(-5.32,0,7.48),4.89,.739,.372,43,0)
			spray(c,Vector3(6.64,0,6.88),4.74,.916,.329,48,3)
			spray(c,Vector3(-7.42,0,10.73),3.65,.7,.342,40,2)
			jacaranda(c,Vector3(-10.83,0.,6.21),7.91)
			palm(c,Vector3(3.36,0.,-8.61),10.88,1.77)
		1:
			spray(c,Vector3(6.59,0.,7.71),5.98,.914,.414,53,4)
			spray(c,Vector3(7.14,.09,10.7),3.716,.556,.278,31,1)
			palm(c,Vector3(-10.59,0.,4.72),9.25,-1.53)
			jacaranda(c,Vector3(10.59,0.,3.21),7.46)
		2:
			spray(c,Vector3(6.625,0.,7.817),4.79,.684,.341,41,0)
			spray(c,Vector3(6.72,0,10.644),4.16,.84,.296,35,3)
			jacaranda(c,Vector3(-10.54,0,4.012),7.69)
			palm(c,Vector3(8.76,0,-6.18),12.36,1.74)
		3:
			spray(c,Vector3(-5.34,0.,3.66),6.,1.133,.554,61,4)
			spray(c,Vector3(-4.29,0.,10.79),4.264,.63,.296,37,2)
			spray(c,Vector3(9.52,0.,8.76),.67,4.127,.425,32,1)
			palm(c,Vector3(-7.96,0.,-9.47),12.54,-1.47)
			jacaranda(c,Vector3(10.61,0.,5.07),7.452)
		4,5:
			for side in [-1.,1.]:
				var x:float=side*10.667
				if i!=4 or side<0:palm(c,Vector3(x,0.,7.857),10.98+side*.842,1.37*side)
				# Train these crowns along the property line. The closest edge
				# clears both towers' stairwells, bedrooms and balcony rails.
				var tower:Transform3D=c.frame
				c.frame=tower*Transform3D(Basis.from_scale(Vector3(.386,1.,1.)),Vector3(side*14.021,0.,-3.28))
				jacaranda(c,Vector3.ZERO,9.491)
				c.frame=tower
				if i==4 and side>0:continue
				spray(c,Vector3(side*6.53,.928 if i==5 else .014,6.149 if i==5 else 6.92),4.82,.69,.351,46,3)
				spray(c,Vector3(side*6.06,0.,9.67),5.551,1.03,.589,57,4)
				lamppost(c,Vector3(side*3.091,0.,9.37))
			var x:=8.87 if i==4 else 0.
			for mark in [[.043,.051,5.199,"coping"],[.061,.039,4.45,"mall"]]:
				c._emit("b",Vector3(x,mark[0],9.34),Vector3(mark[2],mark[1],6.44),CREAM,Basis.IDENTITY,mark[3])

func curb(c,w:float,side:int):
	# Keep the middle of the pavement clear. One tree in each corner bed.
	var near:=Vector3(3.54-w*.5,0,-3.43)
	var pocket:=Vector3(w*.5-3.27,0,-3.11)
	if side%2==0:
		palm(c,near,rng.randf_range(7.71,10.218),rng.randf_range(-1.17,1.154))
		spray(c,near,2.46,.724,.352,16,2 if side==0 else 3)
		spray(c,pocket,2.03,.721,.457,12,0)
		lamppost(c,pocket+X)
	else:
		near.x+=3.65
		# The library stacks extend almost to the edge of this block.
		var corner:Vector3=c.frame*near
		if corner.x< -53. and corner.x> -62. and absf(corner.z+37.)<10.:
			near.x+=14.1
		jacaranda(c,near,rng.randf_range(5.36,7.32),side==1 or rng.randf()>.48)
		spray(c,near,1.64,1.02,.372,13,4)
	# Rose and amber speckles collect behind the kerb. Rotate and clump them.
	for k in 54:
		var x:=near.x+1.31+rng.randfn()*1.24
		var on_road:=k%3==2
		var z:=rng.randf_range(.461,.994) if on_road else rng.randf_range(-1.71,-.21)
		var p:=Vector3(x,.042 if on_road else .074,z)
		var hue:String=["fa85c1","d06bee","b266ee","fda3dd"][k%4] if side%2 else ["ffc360","b75a27","ecc964","ecab49"][k%4]
		c._emit("grass",p,Vector3(.194,.018,.136),hue,Basis(U,k*2.417),"leaf")

func hedgerow(c,hedge:Vector3):
	for k in 12:
		var p:=hedge+X*(k-5.5)*.582
		c._canopy(p+U*.19,Vector3(1.224,1.291,1.534),CUTS[k%4])
		c._canopy(p+U*.551,Vector3(.922,.549,1.228),CUTS[2+k%2])
		for face in [-1.,1.]:
			var root:Vector3=p-U*.437+Z*face*.624
			c._canopy(root+U*.117,Vector3(.759,.564,.501),CUTS[(k+1)%4])
			var tilt:=Basis(X,face*.725)
			c._emit("daisy",root+U*.335,Vector3.ONE*.201,FLOWERS[k%5],tilt,"leaf")

func home(c,i:int,w:float,h:float,side:float,roof:String):
	var brick:=i%4==2
	var width:=w*.5
	var door:=-side*.92
	var trim:="f3e0bf" if i%4 else "dfedec"
	var accent:String=["7f3547","256056","324464","87371d"][i%4]
	var gx:=side*(width-3.4)
	# Split trim outlines and a brick or painted plinth ground each wall.
	for d in [-1.,1.]:
		var span:float=width-d*door-.946
		for j in [0,1]:
			if j==0 and d==side:continue # garage opens behind the front wall
			var edge:=Vector3(d*(width-span*.5),.274,5.022)
			if j==1:edge=Vector3(d*(width+.976)*.5,.274,-5.522)
			var dx:float=span if not j else width-.976
			c._emit("b",edge,Vector3(dx,.528,.082),"b3947d",Basis.IDENTITY,"brick" if brick else "stone")
			c._box(edge+U*.292,Vector3(dx,.073,.119),trim)
	for d:float in [-1.,1.]:
		for back:float in [5.,-5.5]:
			var corner:=Vector3(d*(width-.033),0,back)
			c._box(corner+U*h*.5,Vector3(.192,h,.211),trim)
			if back>0. and d==side:continue
			var pipe:=corner-X*.13*d+Z*.132*signf(back)
			c._cyl(pipe+U*h*.51,.092,h*.976,trim)
			c._beam(pipe+U*.255,pipe+U*.061+Z*signf(back)*.211,.099,trim)
		# Raked white bargeboards and a gable louver on both side elevations.
		for k:float in [-1.,1.]:
			var center:=Vector3(d*(width+.472),h+.887,-.28)
			c._box(center+Z*k*2.822,Vector3(.183,.142,5.897),trim,Basis(X,k*.271))
		for j in 5:
			c._box(Vector3(d*(width+.434),h+.406+j*.112,-.28),Vector3(.089,.054,.932-j*.087),trim)
		var trough:=Vector3(d*(width+.246),.879,.112)
		c._box(trough,Vector3(.439,.257,2.09),"91573d")
		c._box(trough+U*.153,Vector3(.492,.094,2.136),trim)
		# Keep foliage on the outer side of the windowsill.
		var lot:Transform3D=c.frame
		c.frame=lot*Transform3D(Basis.from_scale(Vector3(.412,1.,1.)),trough+U*.186)
		spray(c,Vector3.ZERO,.29,1.857,.296,9,i%5)
		c.frame=lot
		var back:=Vector3(d*2.337,0,-6.225)
		spray(c,back,3.43,.686,.506,11,(i+2)%5)
		# Raised posts, ridged capitals and diagonal braces around the porch.
		var post:=Vector3(door+d*1.18,0,6.1)
		c._emit("b",post+U*.377,Vector3(.316,.749,.317),"ae7963",Basis.IDENTITY,"brick" if brick else "stone")
		for y in [.115,.763,2.698]:c._box(post+U*y,Vector3(.371,.118,.382),trim)
		c._beam(post+U*2.229,post-X*d*.498+U*2.769,.113,trim,"b")
		var p:=Vector3(gx+d*3.38,h*.492,6.632)
		c._box(p,Vector3(.184,h,.212),trim)
	# Back porches and shaded glass doors are visible where a lane passes
	# behind a shallower parcel. Fronts keep the numbered mailbox clear.
	c._emit("b",Vector3(0,.077,-6.298),Vector3(2.023,.154,1.568),trim,Basis.IDENTITY,"stone")
	c._box(Vector3(0,2.837,-5.984),Vector3(2.197,.137,1.227),accent,Basis(X,-.241))
	c._slope(Vector3(0,2.837,-5.984),Vector3(2.197,.137,1.227),Basis(X,-.241))
	c._box(Vector3(door,2.814,6.284),Vector3(2.813,.181,.132),trim)
	c._box(Vector3(door,2.681,5.693),Vector3(.198,.313,.198),IRON)
	c._emit("b",Vector3(door,2.646,5.693),Vector3(.209,.188,.212),"ffd88a",Basis.IDENTITY,"light")
	spray(c,Vector3(-side*4.747,0,6.876),4.482,.681,.401,18,i%5)
	spray(c,Vector3(-side*3.33,0,11.603),2.614,.879,.266,11,(i+1)%5)
	if i%3!=0:
		var cap:=Vector3(side*width*.39,h+1.109,-1.631)
		c._emit("b",cap,Vector3(.893,1.929,.697),"a86444",Basis.IDENTITY,"brick")
		c._box(cap+U*.95,Vector3(1.068,.153,.854),trim)
		c._box(cap+U*1.116,Vector3(.874,.227,.658),"41393d")
		c._box(cap+U*1.273,Vector3(1.093,.118,.877),roof)
		c._solid(cap+U*.285,Vector3(1.06,2.094,.85),false)
	else:
		# Articulated awning with alternating fabric panels. The rear receives
		# its own canopy so the side facing the next block has a distinct profile.
		c._slope(Vector3(-side*5.046,2.84,5.414),Vector3(3.519,.079,.921),Basis(X,.319))
		for k in 9:
			var p:=Vector3(-side*5.046+(k-4)*.391,2.84,5.414)
			var tone:=accent if k%2==0 else trim
			c._box(p,Vector3(.391,.079,.921),tone,Basis(X,.319))
			c._box(p+Vector3(0,-.226,.416),Vector3(.391,.192,.055),tone)
	if i%3==2:palm(c,Vector3(-side*(width-.858),0,-6.546),9.73,side*.945)
	elif i%3==1:
		var lot:Transform3D=c.frame
		c.frame=lot*Transform3D(Basis.from_scale(Vector3(.82,1.,.52)),Vector3(side*(width-.918),0,-7.684))
		jacaranda(c,Vector3.ZERO,7.531)
		c.frame=lot

func basket(c,base:Vector3):
	c._box(base,Vector3(1.32,.23,.34),"a34b3c")
	c._box(base+U*.11,Vector3(1.39,.052,.39),CREAM)
	for i in 5:
		var tip:=base+Vector3((i-2)*.256,.236+.064*sin(1.98*i),.038)
		c._canopy(tip,Vector3(.462,.346,.421),CUTS[i%4])
		for j in 2:
			var petal:=tip+Vector3(.172*j-.086,.118*j,.17)
			c._emit("daisy",petal,Vector3.ONE*.177,FLOWERS[(i+j)%5],Basis(X,1.29),"leaf")
