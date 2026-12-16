extends RefCounted
## Cross-sections are shared between the visible skin and the convex hulls.
## Nose is +Z. Profiles give half-length, half-width, belt and roof heights,
## bottom/top windshield and rear glass positions, half-wheelbase and tire radius.
const PROFILES:=[
	[2.15,.953,.967,1.476,1.207,.565,-1.664,-1.041,1.377,.362], # sedan
	[2.32,1.01,1.11,1.812,1.26,.61,-2.18,-1.91,1.5,.412], # crossover
	[2.04,.907,.951,1.488,1.06,.54,-1.56,-1.12,1.31,.337], # student saloon
	[2.58,1.057,1.15,1.871,1.32,.75,-.65,-.53,1.706,.429], # short cab
	[1.916,.904,.977,1.511,1.174,.497,-1.811,-1.54,1.228,.343], # hatch
	[2.435,.998,1.042,1.852,1.62,.794,-2.324,-2.11,1.602,.379], # van
	[1.71,.83,.963,1.481,1.01,.452,-1.556,-1.25,1.087,.317], # compact
	[2.287,.995,.849,1.301,1.19,.476,-1.827,-.905,1.427,.351] # coupe
]
const PAINT:=["a44436","eddfc9","478195","4b535d","c0bcb7","324361","e6ae46","eeebe2","23534d","812e43","93837a","8a98a2"]
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const DARK:="242735"
const RIM:="b6bfca"
var shapes:=[]
var cars:=[]
var c
func setup(campus):
	c=campus
	var enamel:=StandardMaterial3D.new()
	enamel.vertex_color_use_as_albedo=true
	enamel.vertex_color_is_srgb=true
	enamel.metallic=.31
	enamel.roughness=.259
	enamel.clearcoat_enabled=true
	enamel.clearcoat=.6
	enamel.clearcoat_roughness=.281
	c.paint["enamel"]=enamel
	var windows:=StandardMaterial3D.new()
	windows.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	windows.albedo_color=Color(.134,.284,.402,.68)
	windows.roughness=.14
	windows.metallic=.29
	windows.cull_mode=BaseMaterial3D.CULL_DISABLED
	c.paint["autoglass"]=windows
	for i in PROFILES.size():
		if not i:
			shapes.append(c.car_shapes.duplicate())
			continue
		var p:Array=PROFILES[i]
		var l:float=p[0]
		var w:float=p[1]
		var h:float=p[2]
		var t:float=p[3]
		var nose:float=p[4]
		var rear:float=p[6]
		var bevel:=.091 if i in [2,3,5] else .201
		var forms:=[
			[[.277,w-.092,l-.13,-l+.109,.162],[h*.49,w,l,-l,bevel],[h*.819,w-.014,l-.032,-l+.043,bevel],[h-.049,w-.08,l-.134,-l+.084,bevel+.022],[h+.01,w-.117,nose+.052,rear-.049,.156]],
			[[h,w-.108,nose,rear,.108],[t-.081,w-.221,p[5],p[7],.116]],
			[[t-.094,w-.197,p[5]+.043,p[7]-.047,.109],[t,w-.275,p[5]-.089,p[7]+.12,.14]]]
		for j in 3:c.meshes["auto%d%d"%[i,j]]=c.ART._coachwork(c,forms[j])
		var hulls:=[]
		for sections in [[0],[1,2]]:
			var points:=PackedVector3Array()
			for j in sections:points.append_array(c.meshes["auto%d%d"%[i,j]].get_faces())
			var hull:=ConvexPolygonShape3D.new()
			hull.points=points
			hulls.append(hull)
		shapes.append(hulls)
func at(p:Vector3,yaw:float,index:int,tone:=""):
	var before:Transform3D=c.frame
	park(before*p,atan2(before.basis.z.x,before.basis.z.z)+yaw,index,tone)
	c.frame=before
func park(origin:Vector3,yaw:float,i:int,tone:=""):
	var id:=cars.size()
	c.frame=Transform3D(Basis(U,yaw),origin)
	cars.append([Transform3D(c.frame.basis,origin+c.position),i])
	if tone=="":tone=PAINT[(id*7+i*3)%PAINT.size()]
	var p:Array=PROFILES[i]
	var l:float=p[0]
	var w:float=p[1]
	var h:float=p[2]
	var t:float=p[3]
	var nose:float=p[4]
	var rear:float=p[6]
	var r:float=p[9]
	var paint:="plain" if i==2 or id%9==4 else "enamel"
	var top:String=tone if i!=7 and id%6 else DARK
	for j in 3:
		var key:String=["body","cabin","car_top"][j] if i==0 else "auto%d%d"%[i,j]
		c._emit(key,Vector3.ZERO,Vector3.ONE,[tone,"ffffff",top][j],Basis.IDENTITY,"autoglass" if j==1 else paint)
	c._box(Vector3(0,h-.021,(nose+rear)*.5),Vector3(2.*w-.23,.088,nose-rear),DARK)
	c._box(Vector3(0,h+.079,nose-.315),Vector3(2.*w-.48,.138,.21),"3e3943")
	var seat:="a97554" if i in [2,7] else "444457"
	var reg:="%d%s%s%s%03d"%[(id%8)+1,"OCSMLB"[i%6],"XJMKH"[id%5],"PSCAA"[(id+i)%5],(id*139+517)%997]
	for d:float in [-1.,1.]:
		var side:=X*d
		var roof_edge:=side*(w-.231)
		var belt:=side*(w-.112)
		c._beam(belt+Vector3(0,h,nose-.09),roof_edge+Vector3(0,t-.074,p[5]-.02),.084,tone,"b")
		c._beam(belt+Vector3(0,h,rear+.081),roof_edge+Vector3(0,t-.074,p[7]+.065),.138,tone,"b")
		var post:float=(p[5]+p[7])*.5
		c._beam(belt+Vector3(0,h,post),roof_edge+Vector3(0,t-.081,post),.087,DARK,"b")
		c._box(belt+Vector3(0,h+.012,.5*(nose+rear)),Vector3(.037,.042,nose-rear-.15),RIM)
		c._box(side*(w+.014)+Vector3(0,h+.076,nose-.4),Vector3(.258,.122,.155),tone)
		c._box(side*(w+.014)+Vector3(0,h+.077,nose-.49),Vector3(.207,.083,.024),RIM)
		var bucket:=Vector3(.421*d,h+.042,p[5]-.42)
		c._box(bucket,Vector3(.5,.305,.136),seat,Basis(X,.14))
		c._box(bucket+U*.204,Vector3(.281,.15,.14),seat)
		for z:float in [post+.104,rear+.334]:
			if z<post and i in [3,6,7]:continue
			c._box(side*(w-.023)+Vector3(0,h*.856,z),Vector3(.063,.043,.187),RIM)
			c._box(side*(w-.003)+Vector3(0,h*.644,z-.132),Vector3(.016,.381,.011),DARK)
		# Fascia, paired light lenses, badge, license plate and curb rash.
		c._box(Vector3(0,h*.486,d*l),Vector3(w*1.68,.129,.093),DARK)
		c._box(Vector3(0,h*.59,d*(l+.045)),Vector3(.46,.182,.035),"ffefd3")
		c._sign(Vector3(0,h*.563,d*(l+.068)),reg,.105,"1f3258",PI if d<0 else 0.)
		c.get_child(-1).visibility_range_end=10.
		c._box(Vector3(0,h*.677,d*(l+.064)),Vector3(.27,.022,.014),"c53845")
		var head:=Vector3(d*(w-.354),h*.787,l-.004)
		c._emit("b",head,Vector3(.368,.134,.086),"fff1c4",Basis.IDENTITY,"light")
		c._box(head+side*.157+Z*.042,Vector3(.074,.136,.022),"f6902e")
		c._box(Vector3(d*(w-.383),h*.771,-l+.018),Vector3(.382,.181,.088),"ac2030")
		c._box(Vector3(d*(w-.383),h*.778,-l-.034),Vector3(.279,.039,.023),"fc4e39")
		c._box(side*(w-.015)+U*.402,Vector3(.063,.111,p[8]*1.39),"383745")
		for end:float in [-1.,1.]:
			var hub:=Vector3(d*(w-.063),r,end*p[8])
			var axle:=Basis(Z,PI*.5)
			c._emit("c",hub,Vector3(r*2.,.227,r*2.),"1d1d29",axle)
			c._emit("c",hub+side*.113,Vector3(r*1.349,.039,r*1.349),RIM,axle)
			c._emit("c",hub+side*.134,Vector3(r*1.161,.017,r*1.161),DARK,axle)
			for k in (4 if i in [1,7] else 3):c._box(hub+side*.155,Vector3(.027,r*1.14,.052),RIM,Basis(X,k*PI/(4 if i in [1,7] else 3)))
			c._emit("c",hub+side*.17,Vector3(.129,.033,.129),DARK,axle)
		if i in [1,5]:
			c._box(roof_edge+Vector3(0,t+.029,post),Vector3(.071,.092,p[5]-p[7]-.061),DARK)
		if i==3:
			c._box(side*(w-.101)+Vector3(0,h-.04,-1.58),Vector3(.169,.207,1.84),tone)
			c._box(Vector3(0,h-.031,-1.57),Vector3(1.71,.143,1.67),"383340")
		if i==2 or id%5==1:
			for j in 11:c._box(Vector3(d*(w-.023),.476+.086*absf(sin(j*1.07)),.107*j-.49),Vector3(.061,.057+.06*sin(j),.123),"866b52")
	c._box(Vector3(0,h*.78,l-.018),Vector3(.729,.146,.064),DARK)
	for k in 3:c._box(Vector3(0,h*.78+(k-1)*.046,l+.03),Vector3(.689,.015,.017),RIM)
	c._box(Vector3(0,h*.78,l+.058),Vector3(.113,.091,.033),"ddb45f")
	c._shade(Vector3.ZERO,3.8,l*2.79)
	c._footprint(U*t*.5,Vector3(w*2.,t,l*2.))
	for hull in shapes[i]:c._collider(hull,Vector3.ZERO)
	c.frame=Transform3D.IDENTITY



func residential(i:int,side:float):
	# Near curb of a two-way street. Reject the footprint at a crossing or
	# a road junction. Local +Z goes from the house toward the crown.
	if i%5!=1:return
	var p:=Vector3(-5.39*side,.038,14.951)
	var mid:Vector3=c.frame*p+c.position
	var span:Vector3=c.frame.basis.x.abs()*5.08+c.frame.basis.z.abs()*1.287
	var test:=Rect2(mid.x-span.x,mid.z-span.z,2.*span.x,2.*span.z)
	var road_count:=0
	for rect in c.neighborhood.roads:
		if test.intersects(rect):road_count+=1
	if road_count!=1 or maxf(absf(mid.x),absf(mid.z))>143.4:return
	at(p,-PI*.5,[6,4,2,0,5,1,3,7][(i/5)%8])

func residents(grand:bool):
	# Compact, parallel off-street parking. Even the shortest pair of
	# back-to-back parcels has a 12 m half-depth from the tower origin.
	var base:Transform3D=c.frame
	var driveway:=1. if grand else -1.
	var q:=Vector3(0,.04,-8.81)
	c._emit("b",q,Vector3(25.61,.068,6.72),"666571",Basis.IDENTITY,"asphalt")
	# A short side drive can meet the road along the ends of larger parcels.
	var here:Vector3=c.position+c.frame.origin
	if float(c.neighborhood.lot_width.get(here,0.))>32.:
		var lane:=Vector3(13.052*driveway,.032,.996)
		c._emit("b",lane,Vector3(2.92,.058,24.191),"a79b94",Basis.IDENTITY,"stone")
		for k in 9:c._box(lane+Vector3(0.,.031,k*2.598-10.83),Vector3(2.873,.007,.022),"7c7775")
	for i in 3:
		var x:float=(i-1)*6.147
		var stall:=Vector3(x,.083,-7.873)
		c._box(stall-Z*1.36,Vector3(6.129,.009,.061),"ebe4cf")
		c._box(stall+Z*1.353,Vector3(6.129,.009,.065),"ebe4cf")
		c._box(stall-X*3.064,Vector3(.084,.009,2.727),"ebe4cf")
		for s in [-1.,1.]:
			c._box(stall+Vector3(s*1.46,.071,1.341),Vector3(.937,.149,.228),"d2c3a4")
		if i!=(1 if grand else 0):
			at(stall,-driveway*PI*.5,[1,6,2][i] if grand else [0,4,5][i])
		else:
			for j in 5:c._box(stall+X*((j-2)*.875),Vector3(.119,.014,2.31),"d0b475",Basis(U,.49))
	c._box(Vector3(9.211,.083,-7.873),Vector3(.083,.009,2.727),"ebe4cf")
	for d in [-1.,1.]:
		var p:=Vector3(d*9.915,0,-6.542)
		c._cyl(p+U*1.113,.073,2.184,"585e68")
		c._box(p+U*1.83,Vector3(.594,.649,.064),"ede1c8")
		c._sign(p+Vector3(0,1.846,-.039),"P",.341,"224d5b",PI)
		c._sign(p+Vector3(0,1.621,-.039),"RESIDENT",.076,"73493b",PI)
	c.frame=base
