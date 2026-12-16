extends RefCounted
## Parts shared by the Orange bungalows. All distances are in arena metres.
## The street is local +Z. Use the campus builder so the parts batch together.
const U := Vector3.UP
const F := Vector3.BACK
const X := Vector3.RIGHT
const WHITE := "fff7e3"
const EDGE := "c4ced2"
const SHADE := "32435a"
const PAVE := "e7d6bc"
var c

func block(x:float, back:float, front:float, width:float, height:float, color:String) -> void:
	var center := Vector3(x,height*.5,(front+back)*.5)
	var size := Vector3(width,height,front-back)
	c._box(center,size,color)
	c._solid(center,size)
	c._shade(Vector3(x,0,center.z),width+3.,size.z+3.)

# Follow the roof surface in both the render mesh and the physics world. A
# convex hull lets an airborne player land on the pitch and slide down it.
func hip(key:String, center:Vector3, w:float, d:float, h:float, inset:float, color:String) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(-w*.5,0,d*.5)
	var b := Vector3(w*.5,0,d*.5)
	var e := Vector3(-w*.5,0,-d*.5)
	var f := Vector3(w*.5,0,-d*.5)
	var l := Vector3(a.x+inset,h,0)
	var r := Vector3(b.x-inset,h,0)
	for face in [[a,b,l,r],[b,f,r,r],[f,e,r,l],[e,a,l,l]]:
		var n := 16
		for i in n:
			var t := float(i)/n
			var t2 := float(i+1)/n
			var p:Vector3 = face[0].lerp(face[2],t)
			var q:Vector3 = face[1].lerp(face[3],t)
			var s:Vector3 = face[0].lerp(face[2],t2)
			var v:Vector3 = face[1].lerp(face[3],t2)
			var tone := Color.WHITE.darkened(.045*(i%2))
			var seam := tone.darkened(.18)
			var m := p.lerp(s,.115)
			var k := q.lerp(v,.115)
			c._tri(tool,p,m,q,seam)
			c._tri(tool,m,k,q,seam)
			c._tri(tool,m,s,k,tone)
			if s!=v: c._tri(tool,s,v,k,tone)
	c.meshes[key]=tool.commit()
	c._emit(key,center,Vector3.ONE,color)
	c._box(center-U*.091,Vector3(w,.18,d),WHITE)
	c._box(center-U*.016,Vector3(w+.036,.055,d+.036),color)
	c._beam(center+l,center+r,.115,color)
	for line in [[a,l],[b,r],[e,l],[f,r]]:
		c._beam(center+line[0],center+line[1],.082,color)
	c._roof_collider(center,PackedVector3Array([a,b,e,f,l,r]))

func gable(x:float, base:float, w:float, h:float, back:float, front:float, wall:String, roof:String) -> void:
	var middle := Vector3(x,base+h*.5,(back+front)*.5)
	c._emit("roof",middle,Vector3(w,h,front-back),wall)
	var slope := atan2(h,w*.5)
	var length := Vector2(w*.5,h).length()
	for side in [-1.,1.]:
		var rotation := Basis(F,-side*slope)
		var p:Vector3 = middle+X*(side*w*.25)+U*.065
		var size := Vector3(length+.09,.14,front-back+.3)
		c._box(p,size,WHITE,rotation)
		c._box(p+U*.101,size*Vector3(1.018,.62,1.009),roof,rotation)
		var original:Transform3D=c.frame
		c.frame*=Transform3D(rotation,p)
		c._solid(U*.067,size,false)
		c.frame=original
		for j in 11:
			var along := (j-5.)*length/11.
			c._box(p+rotation*Vector3(along,.145,0),Vector3(.037,.014,front-back+.29),SHADE,rotation)
	c._box(middle+U*(h*.5+.18),Vector3(.17,.11,front-back+.35),roof)

func glazing(x:float, y:float, z:float, w:float, h:float, panes:int, blinds:=false) -> void:
	var p := Vector3(x,y,z)
	c._box(p+F*.05,Vector3(w+.2,h+.2,.11),WHITE)
	c._box(p+F*.112,Vector3(w+.056,h+.056,.034),SHADE)
	c._emit("b",p+F*.14,Vector3(w,h,.044),"3d6477",Basis.IDENTITY,"glass")
	c._box(p+F*.168+U*h*.32,Vector3(w,.31*h,.016),"759cae")
	for i in range(1,panes):
		c._box(p+F*.198+X*(w*(float(i)/panes-.5)),Vector3(.066,h,.052),WHITE)
	if blinds:
		for j in 10:
			c._box(p+F*.18+U*((j-4.5)*h*.096),Vector3(w,.026,.012),"92a7a6")
	c._box(p-U*(h*.5+.09)+F*.128,Vector3(w+.28,.069,.28),EDGE)

func flank(x:float, z:float, angle:float, windows:Array, blinds:=false) -> void:
	var old:Transform3D=c.frame
	c.frame*=Transform3D(Basis(U,angle),Vector3(x,0,z))
	for offset in windows:
		glazing(offset,1.86,0,1.6,1.29,2,blinds)
	c.frame=old

func garage(x:float, z:float, width:float, fan:=false) -> void:
	var p := Vector3(x,1.42,z)
	c._box(p+F*.056,Vector3(width+.32,2.84,.14),WHITE)
	c._box(p+F*.132,Vector3(width+.1,2.69,.039),SHADE)
	c._box(p+F*.171,Vector3(width,2.65,.055),"e6eaf1")
	for row in 4:
		if row==3 and fan: break
		for col in 7:
			var at := p+Vector3((col-3.)*width/7.,(row-1.5)*.652,.21)
			c._box(at,Vector3(width/7.-.078,.519,.052),"c1cbd7")
			c._box(at+F*.036,Vector3(width/7.-.126,.457,.05),WHITE)
			c._box(at+F*.057,Vector3(width/7.-.209,.323,.033),"edf0ed")
	if fan:
		var base := p+F*.23+U*.76
		for i in 4:
			c._emit("b",base+Vector3((i-1.5)*width*.227,.193,0),Vector3(width*.21,.355,.04),SHADE,Basis.IDENTITY,"glass")
		for d in [-1,1]:
			for x2 in [.39,1.1,2.5]:
				c._beam(base+F*.041,base+Vector3(d*x2,.391,.041),.05,WHITE,"b")

func door(x:float, z:float, finish:String, divided:=true) -> void:
	var p := Vector3(x,1.53,z)
	c._box(p+F*.042,Vector3(1.56,2.76,.13),WHITE)
	c._box(p+F*.115,Vector3(1.32,2.55,.054),SHADE)
	c._box(p+F*.157,Vector3(1.235,2.48,.06),finish)
	for d in [-1,1]:
		c._box(p+Vector3(d*.271,-.395,.203),Vector3(.48,1.33,.04),Color(finish).darkened(.18).to_html(false))
		c._box(p+Vector3(d*.271,-.395,.226),Vector3(.42,1.27,.041),finish)
	c._emit("b",p+Vector3(0,.728,.201),Vector3(.92,.645,.044),SHADE,Basis.IDENTITY,"glass")
	if divided:
		for d in [-1,1]:
			c._box(p+Vector3(d*.155,.728,.236),Vector3(.05,.69,.045),finish)
		c._box(p+Vector3(0,.728,.236),Vector3(.96,.052,.045),finish)
	c._sphere(p+Vector3(.48,-.21,.3),Vector3.ONE*.127,"d29955")
	c._box(Vector3(x,.151,z+.44),Vector3(1.92,.30,.98),"bcaa9e")
	c._box(Vector3(x,.319,z+.54),Vector3(1.12,.022,.49),"805143")

func sconce(x:float,y:float,z:float) -> void:
	var p := Vector3(x,y,z+.146)
	c._cyl(p+U*.11,.238,.17,SHADE)
	c._cyl(p-U*.146,.186,.044,SHADE)
	c._emit("c",p-U*.052,Vector3(.181,.166,.181),"ffcd76",Basis.IDENTITY,"light")

func sidewalk(x:float,z:float,w:float,d:float,cols:int,rows:int) -> void:
	c._box(Vector3(x,.036,z),Vector3(w,.07,d),"a99990")
	for i in cols:
		for j in rows:
			var p := Vector3(x+w*((i+.5)/cols-.5),.071,z+d*((j+.5)/rows-.5))
			c._box(p,Vector3(w/cols-.03,.038,d/rows-.03),PAVE)

func shrub(x:float,z:float,w:float,h:float) -> void:
	c._shade(Vector3(x,0,z),w*1.52,w*1.24)
	c._round_solid(Vector3(x,h*.485,z),w,.97*h)
	for j in 7:
		var a := j*2.4
		var p := Vector3(x+.265*w*cos(a),h*(.44+.09*(j%3)),z+.248*w*sin(a))
		c._sphere(p,Vector3(w*.65,h*.88,w*.55),["286044","3f8a42","6aab39"][j%3])
