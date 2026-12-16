extends RefCounted
## A local-frame kit for both Cypress Street addresses. The frame stays fixed
## during construction, so doors and the survey use the same transform.
const U:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const Q:=PI/2
const INK:="252436"
const IVORY:="ffedd2"
const METAL:="b8babe"
var r
var c

func v(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)

func facade(p:Vector3,size:Vector3,col:String,yaw:=0.,solid:=false,finish:="plaster"):
	var b:=Basis(U,yaw)
	c._emit("b",p,size,col,b,finish)
	if solid:c._slope(p,size,b)

func floor_trim(p:Vector3,w:float,d:float,col:String,yaw:=0.):
	c._box(p,v(w,.007,d),col,Basis(U,yaw))

func paving(x:float,z:float,w:float,d:float,col:String,top:=.058):
	facade(v(x,top*.5-.01,z),v(w,top+.02,d),col)
	for i in range(1,roundi(w/2.4)):
		floor_trim(v(x-w*.5+i*w/roundi(w/2.4),top+.002,z),.016,d,"a49688")
	for i in range(1,roundi(d/2.6)):
		floor_trim(v(x,top+.002,z-d*.5+i*d/roundi(d/2.6)),w,.016,"a49688")

func refuse(p:Vector3,col:String):
	c._cyl(p+U*.47,.53,.90,col)
	for i in 14:
		c._cyl(p+v(cos(i*TAU/14)*.26,.48,sin(i*TAU/14)*.26),.028,.80,METAL)
	c._cyl(p+U*.91,.60,.085,col)
	c._cyl(p+U*.96,.45,.018,INK)
	c._cyl(p+U*.061,.56,.084,INK)
	c._round_solid(p+U*.48,.58,.96)

func parking(p:Vector3,yaw:float,count:int):
	# First stall center, with stops on the -Z side before rotation.
	var b:=Basis(U,yaw)
	for i in count+1:
		var loc:=p+b.x*((i-.5)*3.2)
		floor_trim(loc,.069,5.65,"f5ebd5",yaw)
		if i==count:break
		var stop:=loc+b.x*1.6-b.z*2.62
		facade(stop+U*.065,v(1.78,.14,.23),"c2b6aa",yaw,true)
		for side in [-1.,1.]:
			facade(stop+b.x*.7*side+U*.093,v(.23,.105,.238),"f3c244",yaw)
		# Darkened tire marks, asphalt repairs, tar-filled seams
		if i%3!=1:
			floor_trim(loc+b.x*1.11+b.z*.22+U*.001,.24,2.36,"53525a",yaw+.017)
		if i%2:
			for j in 4:
				floor_trim(loc+b.x*(.58+j*.37)+b.z*(1.8+sin(j)*.09)+U*.003,.46,.028,"393943",yaw+cos(j)*.38)

func doorway(a:float,b:float,at:float,z:float,y:float,h:float,tint:String,w:=2.1,glass:=false,outdoor:=false):
	# Parallel to the facade. Clear openings align with the door registry.
	for cut in [Vector2(a,at-w*.5),Vector2(at+w*.5,b)]:
		r.box(v((cut.x+cut.y)*.5,y+h*.5,z),v(cut.y-cut.x,h,.19),tint,true,0.,"plaster")
	r.box(v(at,y+(2.82+h)*.5,z),v(w,h-2.82,.19),tint,true,0.,"plaster")
	r.door(v(at,y,z),w,2.82,"706255" if glass else "954e42",0.,glass,outdoor)

func fluorescent(p:Vector3,col:="fbebce",length:=2.25,power:=1.4):
	r.box(p,v(length+.09,.117,.42),"897875",false,0.,"steel")
	for side in [-1.,1.]:
		r.box(p+v(0,-.067,.095*side),v(length,.048,.087),col,false,0.,"warm")
	r.light(p-U*.22,col,power,5.84)

# Small bottles, fittings and trim never need a separate shadow map pass.
# Use the city's eight-sided cylinder for these details. The door registry,
# floor surfaces and main architectural shadows keep the shared room path.
func finish_site():
	var cubes:=[]
	var trim:=[]
	for inst in r.batches.get("b",[]):
		var t:Transform3D=inst[0]
		var s:=t.basis.get_scale()
		if s.length_squared()<.854:
			trim.append(inst)
		else:cubes.append(inst)
	r.batches.b=cubes
	var reach:float=maxf(28.,r.site.aabb.size.length()*.53+10.)
	small_parts("trim",trim,c.meshes.b,reach)
	small_parts("tubing",r.batches.get("c",[]),c.meshes.stop,reach+4.)
	r.batches.erase("c")
	r.end()

func small_parts(title:String,parts:Array,mesh:Mesh,reach:float):
	if parts.is_empty():return
	var node:=MultiMeshInstance3D.new()
	node.name=r.site.id+"_"+title
	node.multimesh=r._pack(parts,mesh)
	node.transform=r.current
	node.material_override=r.mat
	node.visibility_range_end=reach
	node.visibility_range_end_margin=3.
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(node)
