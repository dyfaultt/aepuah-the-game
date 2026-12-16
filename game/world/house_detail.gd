extends "res://world/house_plan.gd"
## Details for the five individually authored homes. Copies share profile
## meshes. The normal site material, draw distance and room batches apply.

# A turned profile is a list of (radius, elevation) pairs, from the outside
# foot up to the lip, then back along the inside to close a hollow vessel.
func lathe(key:String,profile:Array,steps:=18):
	if c.meshes.has(key):return
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size()-1:
		var a:=Vector2(profile[i][0],profile[i][1])
		var b:=Vector2(profile[i+1][0],profile[i+1][1])
		if a.distance_squared_to(b)<.00000001:continue
		var tangent:=a.direction_to(b)
		for j in steps:
			var aa:=TAU*float(j)/steps
			var ab:=TAU*float(j+1)/steps
			var ra:=Vector3(cos(aa),0.,sin(aa))
			var rb:=Vector3(cos(ab),0.,sin(ab))
			var n:=tangent.y*ra-Y*tangent.x
			var m:=tangent.y*rb-Y*tangent.x
			var p:=ra*a.x+Y*a.y
			var q:=rb*a.x+Y*a.y
			var u:=ra*b.x+Y*b.y
			var v:=rb*b.x+Y*b.y
			if a.x>.00001:
				tool.set_normal(n)
				tool.add_vertex(p)
				tool.set_normal(m)
				tool.add_vertex(q)
				tool.set_normal(n)
				tool.add_vertex(u)
			if b.x>.00001:
				tool.set_normal(n)
				tool.add_vertex(u)
				tool.set_normal(m)
				tool.add_vertex(q)
				tool.add_vertex(v)
	c.meshes[key]=tool.commit()

# Beveled instrument bodies are extrusions of a traced outline. Generate
# the side band once per profile, with opposing caps and a narrow shoulder.
func carve(key:String,path:PackedVector2Array,depth:float):
	if c.meshes.has(key):return
	if Geometry2D.is_polygon_clockwise(path):path.reverse()
	var tris:=Geometry2D.triangulate_polygon(path)
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring:=[]
	var rim:=[]
	for p in path:
		ring.append(Vector3(p.x,p.y,0.))
		rim.append(Vector3(p.x*.956,p.y*.956,depth))
	for i in range(0,tris.size(),3):
		var a:=tris[i]
		var b:=tris[i+1]
		var d:=tris[i+2]
		c._tri(tool,rim[a],rim[d],rim[b],Color.WHITE)
		c._tri(tool,ring[a],ring[b],ring[d],Color.WHITE)
	for i in path.size():
		var j:=(i+1)%path.size()
		var u:Vector3=ring[i]+Z*depth*.786
		var v:Vector3=ring[j]+Z*depth*.786
		c._tri(tool,ring[i],u,ring[j],Color.WHITE)
		c._tri(tool,u,v,ring[j],Color.WHITE)
		c._tri(tool,u,rim[i],v,Color.WHITE)
		c._tri(tool,rim[i],rim[j],v,Color.WHITE)
	c.meshes[key]=tool.commit()

func panels(at:Vector3,angle:float,width:float,panel_h:float,n:int,plank:String,rail:String):
	var b:=Basis(Y,angle)
	r.box(at+Y*(panel_h*.5+.075),Vector3(width,panel_h-.08,.04),plank,false,angle,"oak")
	for i in n+1:
		var x:=width*(float(i)/n-.5)
		r.box(at+b*Vector3(x,panel_h*.5+.054,.031),Vector3(.047,panel_h-.11,.043),rail,false,angle,"oak")
	for row in [[.131,.12,.077],[panel_h-.128,.048,.071],[panel_h,.088,.126]]:
		r.box(at+b*Vector3(.0,row[0],.047),Vector3(width+.027,row[1],row[2]),rail,false,angle,"oak")

func curtain_rod(at:Vector3,angle:float,w:float,drop:float,cloth:String,rod:String):
	var b:=Basis(Y,angle)
	r.beam(at-b.x*(w*.5+.343),at+b.x*(w*.5+.343),.036,rod)
	for d in [-1.,1.]:
		var end:Vector3=at+b.x*(w*.5+.341)*d
		r.ball(end,Vector3.ONE*.092,rod)
		var pin:Vector3=end-b.x*.119*d
		r.beam(pin,pin-b.z*.182,.036,rod)
		for i in 6:
			var x:float=d*(w*.5-.15+.068*i)
			var rib:=at+b*Vector3(x,-drop*.5-.02,.03*cos(i*PI))
			r.box(rib,Vector3(.082,drop,.043),cloth,false,angle,"fabric")
			r.box(rib-Y*(drop*.5-.147),Vector3(.084,.047,.047),rod,false,angle)
			r.cyl(at+b.x*x,.047,.094,rod)
		r.box(at+b*Vector3(d*(w*.5+.023),-.665*drop,.063),Vector3(.463,.065,.042),rod,false,angle)

func run_lights(start:Vector3,finish:Vector3,slack:float,count:int,colors:Array):
	var a:=start
	for i in range(1,count+1):
		var t:=float(i)/count
		var b:=start.lerp(finish,t)-Y*(slack*sin(PI*t))
		r.beam(a,b,.018,"382836")
		if i<count:
			r.cyl(b-Y*.046,.058,.104,"463035")
			r.piece("s",b-Y*.131,Vector3(.094,.123,.094),colors[i%colors.size()],Basis.IDENTITY,"warm")
		a=b

func eaves(start:Vector3,finish:Vector3,tone:String):
	c._beam(start,finish,.117,tone,"b")
	c._beam(start-Y*.078,finish-Y*.078,.084,"99817a","b")
	for i in ceili(start.distance_to(finish)/1.87)+1:
		var point:=start.lerp(finish,float(i)/ceili(start.distance_to(finish)/1.87))
		c._box(point,Vector3(.144,.148,.139),tone)

func downpipe(at:Vector3,angle:float,top:float,tone:String,reach:=.447):
	var b:=Basis(Y,angle)
	var end:=at+Y*(top-.379)
	var head:=at+Y*top+b.z*reach
	c._beam(at+Y*.24,end,.094,tone)
	c._beam(end,head,.095,tone)
	c._beam(at+Y*.255,at+b.z*.163+Y*.091,.101,tone)
	for t in [.486,top-.628]:
		c._cyl(at+Y*t,.127,.066,"776966")
		c._box(at+Y*t-b.z*.042,Vector3(.179,.052,.125),tone,b)
	c._cyl(head,.179,.129,tone)

func stucco_skirt(at:Vector3,width:float,angle:float,tone:String,reveal:String):
	var b:=Basis(Y,angle)
	c._emit("b",at+Y*.173,Vector3(width,.346,.049),tone,b,"stone")
	c._box(at+Y*.363+b.z*.01,Vector3(width+.012,.047,.089),reveal,b)

func vent(at:Vector3,angle:float,tone:String,span:=.516):
	var b:=Basis(Y,angle)
	c._box(at,Vector3(span,.244,.049),tone,b)
	c._box(at+b.z*.029,Vector3(span-.061,.176,.021),"453947",b)
	for j in 4:c._box(at+b*Vector3(0.,(j-1.5)*.041,.047),Vector3(span-.063,.024,.039),tone,b*Basis(X,.281))

func garden_tub(at:Vector3,radius:float,tone:String,leaves:String,bloom:String):
	lathe("orchard_pot",[[0.,.01],[.281,.01],[.311,.064],[.404,.576],[.45,.577],[.45,.686],[.397,.702],[.387,.621],[0.,.619]],14)
	r.piece("orchard_pot",at,Vector3.ONE*radius,tone,Basis.IDENTITY,"plaster")
	r.cyl(at+Y*.635*radius,.771*radius,.036*radius,"624934")
	for i in 11:
		var rot:=Basis(Y,i*2.412)
		var base:=at+Y*.643*radius
		var tip:=at+radius*(Y*(.977+.253*sin(i*2.137))+rot.z*.352)
		r.beam(base,tip,.018*radius,leaves)
		r.piece("s",base.lerp(tip,.51),Vector3(.113,.46,.062)*radius,leaves if i%2 else "629347",rot*Basis(X,.948),"plain")
		if i%2:
			for j in 5:
				var p:=tip+Vector3(.059*cos(j*TAU/5.),.044,.059*sin(j*TAU/5.))*radius
				r.ball(p,Vector3(.099,.095,.09)*radius,bloom)
			r.ball(tip+Y*.072*radius,Vector3.ONE*.088*radius,"ffd44e")

func door_trim(leaf:Node3D,mesh:String,pieces:Array):
	# These details follow the actual opening leaf, not the wall.
	# Same instancing format as Rooms. No extra node per spoke or leaf.
	var batch:=[]
	for item in pieces:
		batch.append([Transform3D(item[2]*Basis.from_scale(item[1]),item[0]),Color(item[3]),item[4]])
	var node:=MultiMeshInstance3D.new()
	node.multimesh=r._pack(batch,c.meshes[mesh])
	node.visibility_range_end=27.
	node.material_override=r.mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaf.add_child(node)

func quilts(at:Vector3,yaw:float,cloth:String,accent:String,pattern:int,wear:=.04):
	var linen=preload("res://world/apartment_linen.gd").new(c)
	linen.bed(at,yaw,cloth,accent,pattern,wear)
	linen.flush()

func print_frame(at:Vector3,angle:float,key:String,width:float,height:float,border:String):
	var b:=Basis(Y,angle)
	r.box(at,Vector3(width,height,.061),border,false,angle,"oak")
	r.box(at+b.z*.038,Vector3(width-.093,height-.093,.019),"ffdfa7",false,angle)
	var frame:=MeshInstance3D.new()
	var face_art:=QuadMesh.new()
	face_art.size=Vector2(width-.182,height-.182)
	frame.name="Picture_"+key
	frame.mesh=face_art
	frame.material_override=preload("res://world/house_prints.gd").paper(key)
	frame.transform=c.frame*Transform3D(b,at+b.z*.053)
	frame.visibility_range_end=28.
	frame.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(frame)
