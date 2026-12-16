extends RefCounted
## Shallow reliefs in apartment-specific styles. A display has its own front
## direction and local coordinates, like the shopfronts and the homes.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const DARK:="342434"
const FRAME:="623932"
const BRASS:="e1a54c"
const CREAM:="ffedc3"
const RED:="ae3334"
const BLUE:="224b69"
const MINT:="56a087"
var c
var r
var p:Vector3
var b:Basis
var h:float

func _init(campus):
	c=campus
	r=c.rooms

func mount(at:Vector3,yaw:float):
	p=at
	b=Basis(U,yaw)
	h=yaw
func pos(x:float,y:float,z:float)->Vector3:return p+b*Vector3(x,y,z)
func slab(x:float,y:float,z:float,w:float,tall:float,d:float,col:String,angle:=0.,mat:="plain"):
	r.piece("b",pos(x,y,z),Vector3(w,tall,d),col,b*Basis(Z,angle),mat)
func disc(x:float,y:float,z:float,d:float,col:String):
	r.beam(pos(x,y,z),pos(x,y,z+.022),d,col)
func arc(x:float,y:float,z:float,w:float,tall:float,t0:float,t1:float,col:String,d:=.039,n:=8):
	var q:=pos(x+w*cos(t0),y+tall*sin(t0),z)
	for j in n:
		var angle:=lerpf(t0,t1,float(j+1)/n)
		var next:=pos(x+w*cos(angle),y+tall*sin(angle),z)
		r.beam(q,next,d,col)
		q=next

func LP(at:Vector3,yaw:float,col:String,gold:String,variant:int):
	mount(at,yaw)
	var w:=1.792 if variant==0 else 1.636
	slab(0.,0.,0.,w,1.125,.096,FRAME,0.,"oak")
	slab(0.,0.,.056,w-.059,1.068,.04,CREAM)
	slab(0.,-.004,.093,w-.14,.981,.038,col,0.,"fabric")
	if variant==0:
		# Hand-set sleeve, half-exposed record and a folded paper insert.
		disc(.298,0.,.123,.861,DARK)
		disc(.298,0.,.145,.711,"453341")
		disc(.298,0.,.167,.649,DARK)
		disc(.298,0.,.19,.261,gold)
		disc(.298,0.,.213,.041,CREAM)
		slab(-.328,-.014,.201,.911,.889,.033,RED,.091)
		slab(-.338,.013,.226,.837,.828,.018,"d17c46",.091)
		disc(-.31,.115,.241,.426,BRASS)
		for j in 6:
			var dx:float=-.623+.114*j
			var q:float=.113+.274*absf(cos(j*2.53))
			slab(dx,-.341+q*.5,.271,.109,q,.012,DARK)
			slab(dx,-.289,.296,.024,.042,.031,CREAM)
	else:
		# Rhythm waveform traced in cut brass, over striped paper.
		for i in 18:
			var x:float=(i-8.5)*.0783
			var a:=.167+.589*absf(sin(i*.821))*absf(cos(i*.324+variant))
			slab(x,.0,.145,.046,a,.045,BRASS if i%4!=0 else CREAM)
			if i%3==0:slab(x,.064+a*.5,.142,.044,.038,.033,gold)
		slab(0.,-.403,.145,1.121,.029,.018,CREAM)
		slab(0.,-.344,.141,.967,.023,.018,gold)

func reels(at:Vector3,yaw:float,col:String,gold:String):
	mount(at,yaw)
	slab(0.,0.,0.,1.86,1.17,.062,FRAME,0.,"oak")
	slab(0.,0.,.047,1.774,1.077,.046,col,0.,"fabric")
	# A brass projector with two reels and a film strip across the base.
	for j in 2:
		var x:float=-.495+.568*j
		disc(x,.198,.094,.53,gold)
		disc(x,.198,.118,.409,DARK)
		disc(x,.198,.142,.133,gold)
		for k in 5:
			var angle:=TAU*k/5.
			disc(x+.144*cos(angle),.198+.144*sin(angle),.143,.084,gold)
	slab(-.189,-.181,.166,.944,.292,.112,INKWELL)
	slab(.405,-.131,.166,.241,.147,.116,gold)
	slab(.596,-.131,.166,.082,.211,.142,CREAM)
	for j in 10:slab((j-4.5)*.157,-.442,.114,.111,.041,.056,CREAM)
const INKWELL:="272433"

func grove(at:Vector3,yaw:float,col:String,light:String,variant:int):
	mount(at,yaw)
	var wide:=1.63 if variant%2 else 1.81
	slab(0.,0.,0.,wide,1.142,.063,FRAME,0.,"oak")
	slab(0.,0.,.051,wide-.053,1.064,.041,CREAM)
	slab(0.,0.,.089,wide-.151,.983,.035,col,0.,"fabric")
	for i in 2:
		var d:float=-1. if i==0 else 1.
		var q:=pos(-.641*d,-.343,.143)
		for j in 4:
			var x:float=(-.46+.265*j)*d
			var y:=.067+.169*sin(variant+j*1.45)-.079*i
			var n:=pos(x,y,.134+.048*i)
			r.beam(q,n,.038,FRAME)
			var leaf:=Basis(Z,.679*d+sin(j*1.229))
			r.piece("s",n+b*Vector3(.043*d,.074,.022),Vector3(.128,.319,.045),MINT if (i+j)%2==1 else "43834e",b*leaf,"plain")
			if (i+j)%2==0:
				var end:=pos(x,y-.158,.213)
				r.beam(n,end,.023,FRAME)
				r.piece("s",end,Vector3(.245,.259,.094),light if j==0 else "f78a2f",b,"plain")
				disc(x-.039,y-.126,.26,.044,CREAM)
			q=n

func plate(at:Vector3,yaw:float,col:String,accent:String,variant:int):
	mount(at,yaw)
	# Hanging majolica. Each radial spoke is a separate painted bead.
	for j in 3:
		var x:float=(j-1)*.538
		var y:=.114 if j!=1 else -.111
		var diameter:=.564 if j!=1 else .793
		var glaze:String=col if j!=1 else accent
		disc(x,y,.036,diameter,FRAME)
		disc(x,y,.064,diameter*.911,CREAM)
		disc(x,y,.092,diameter*.803,glaze)
		disc(x,y,.114,diameter*.431,CREAM)
		disc(x,y,.137,diameter*.209,col if j==1 else accent)
		for k in 8:
			var a:=k*TAU/8.+.196*variant
			var pt:=pos(x+.316*diameter*cos(a),y+.316*diameter*sin(a),.138)
			r.piece("s",pt,Vector3(.047,diameter*.179,.016),CREAM,b*Basis(Z,a+PI*.5),"plain")

func _mask_mesh():
	if c.meshes.has("court_masks"):return
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 8:
		for i in 10:
			var q0:=_face_pt(i,row)
			var q1:=_face_pt(i+1,row)
			var q2:=_face_pt(i,row+1)
			var q3:=_face_pt(i+1,row+1)
			c._tri(tool,q0,q1,q2,Color.WHITE)
			c._tri(tool,q1,q3,q2,Color.WHITE)
	c.meshes["court_masks"]=tool.commit()

func _face_pt(i:int,j:int)->Vector3:
	var x:float=i*.20-1.
	var y:float=1.-j*.25
	var width:=.339*(.901+.116*y-.118*y*y-.20*maxf(0.,-y))
	var chin:float=maxf(0.,-y)
	return Vector3(x*width,y*.428+.128*x*x*chin-.039*x*x,.129-.166*x*x-.051*y*y)

func masks(at:Vector3,yaw:float,col:String,gold:String):
	mount(at,yaw)
	_mask_mesh()
	slab(0.,0.,0.,1.949,1.229,.064,FRAME,0.,"oak")
	slab(0.,0.,.045,1.866,1.15,.036,gold)
	slab(0.,0.,.077,1.799,1.094,.035,col,0.,"fabric")
	for j in 2:
		var x:float=-.378+.751*j
		var y:=.041 if j==0 else -.06
		var color:=CREAM if j==0 else BRASS
		r.piece("court_masks",pos(x,y,.184),Vector3.ONE,color,b,"plain")
		for d in [-1.,1.]:
			var dx:float=x+.132*d
			var tilt:float=.14*d*(1. if j==0 else -1.)
			r.piece("s",pos(dx,y+.116,.307),Vector3(.156,.081,.021),DARK,b*Basis(Z,tilt),"plain")
			slab(dx,y+.217,.303,.179,.035,.024,DARK,tilt*1.718)
		r.piece("s",pos(x,y+.026,.317),Vector3(.065,.163,.087),color,b,"plain")
		if j==0:arc(x,y-.092,.304,.147,.139,PI*.999,TAU,DARK,.054)
		else:arc(x,y-.273,.312,.134,.127,.0,PI,DARK,.048)

# Pinned film contacts, a swing arm lamp and handwritten set lists.
func study(at:Vector3,yaw:float,colour:String,film:=false):
	mount(at,yaw)
	var q:=pos(-.575,.015,-.142)
	r.cyl(q,.288,.031,DARK)
	r.cyl(q+U*.029,.238,.027,colour)
	var hinge:=pos(-.681,.344,-.221)
	var arm:=pos(-.329,.532,-.146)
	r.beam(q,hinge,.045,DARK)
	r.beam(hinge,arm,.032,DARK)
	r.ball(hinge,Vector3.ONE*.076,BRASS)
	var lamp:=pos(-.279,.407,-.034)
	var direction:=arm.direction_to(lamp)
	r.beam(arm,lamp,.154,colour)
	r.beam(lamp,lamp+direction*.078,.213,colour)
	r.beam(lamp+direction*.08,lamp+direction*.095,.182,"fff5c0")
	if not film:return
	for i in 3:
		var a:=yaw-.162+i*.142
		var basis:=Basis(U,a)
		var paper:=pos(.15+i*.092,.006+i*.009,.045)
		r.box(paper,Vector3(.314,.008,.435),CREAM,false,a)
		if i<2:continue
		for j in 6:
			r.box(paper+basis*Vector3(-.021,.005,-.129+j*.031),Vector3(.194-(j%3)*.021,.005,.009),BLUE,false,a)
	r.beam(pos(.404,.05,.286),pos(.648,.052,.207),.023,RED)
	for i in 3:
		var col:Array=[MINT,BRASS,BLUE]
		var tilt:float=sin(4.23*i)*.171
		slab(-.437+i*.452,.674,-.468,.357,.412,.028,CREAM,tilt)
		slab(-.437+i*.452,.708,-.447,.296,.283,.018,col[i],tilt)
		disc(-.443+i*.452,.856,-.436,.042,RED)
		for j in 3:
			slab(-.538+i*.452+.072*j,.657,-.429,.037,.157-.029*j,.013,DARK,tilt)
