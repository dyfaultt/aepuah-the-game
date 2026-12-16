extends RefCounted
## Pine Street. The two wings flank a paved court with a recessed stone entry.

const UP := Vector3.UP
const OUT := Vector3.BACK
const RIGHT := Vector3.RIGHT
const STUCCO := "d99e79"
const CREAM := "fff1cb"
const WOOD := "784335"
const IRON := "382f37"
const CLAY := ["c04f32","da6340","cc5835","e4764a","cd5433"]
const STONE := ["d6ab80","eed3aa","b88665","d69b70","dfb68a","c79672"]

# Four sloping planes. Tile rolls run up each face and stop at the hip.
func _hip(c, key:String, p:Vector3, x:float, z:float, rise:float) -> void:
	var run := minf(x,z)
	var corners := [Vector3(-x,0,z),Vector3(x,0,z),Vector3(x,0,-z),Vector3(-x,0,-z)]
	var ridge := []
	for v:Vector3 in corners:
		ridge.append(Vector3(signf(v.x)*(x-run),rise,signf(v.z)*(z-run)))
	c._roof_collider(p+UP*.061,PackedVector3Array(corners+ridge))
	var roof := SurfaceTool.new()
	roof.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var j := (i+1)%4
		var a:Vector3 = corners[i]
		var b:Vector3 = corners[j]
		var u:Vector3 = ridge[i]
		var v:Vector3 = ridge[j]
		c._tri(roof,a,u,b,Color.WHITE)
		if u!=v:
			c._tri(roof,b,u,v,Color.WHITE)
			if i<2:
				c._beam(p+u,p+v,.235,"e57146")
		var length := a.distance_to(b)
		var count := roundi(length/.29)
		var slope := UP.cross(a.direction_to(b))+UP*rise/run
		for n in count:
			var d := (n+.5)*length/count
			var start := p+a+a.direction_to(b)*d
			var end := start+slope*minf(run,minf(d,length-d))
			c._beam(start-slope*.075,end,.16,CLAY[(n*7+i)%5])
		c._beam(p+a,p+u,.22,"df6944")
	if not c.meshes.has(key):
		c.meshes[key]=roof.commit()
	c._emit(key,p,Vector3.ONE,"ab442e")
	c._box(p-UP*.10,Vector3(x*2.,.20,z*2.),WOOD)
	c._box(p-UP*.22,Vector3(x*2.-.16,.09,z*2.-.16),"a56646")

func _window(c, p:Vector3, width:float, height:float, panes:int=2) -> void:
	c._box(p+OUT*.025,Vector3(width+.14,height+.17,.13),CREAM)
	c._box(p+OUT*.10,Vector3(width,height,.045),WOOD)
	for i in panes:
		var middle := p+RIGHT*width*((i+.5)/panes-.5)
		var span := width/panes-.085
		c._emit("b",middle+OUT*.132,Vector3(span,height-.08,.048),"35586a",Basis.IDENTITY,"glass")
		c._box(middle+UP*height*.33+OUT*.16,Vector3(span,.13*height,.018),"60859a")
		c._box(middle+OUT*.17,Vector3(.022,height-.07,.025),"edcd9e")
		for k in [-1,0,1]:
			c._box(middle+UP*k*height*.24+OUT*.17,Vector3(span,.063 if k==0 else .023,.028),CREAM)
	c._box(p+UP*(height*.5+.14)+OUT*.09,Vector3(width+.54,.16,.32),WOOD)
	c._box(p-UP*(height*.5+.10)+OUT*.08,Vector3(width+.25,.11,.29),"f1c294")

func _lantern(c,p:Vector3) -> void:
	c._box(p,Vector3(.15,.36,.1),IRON)
	c._emit("b",p+OUT*.15,Vector3(.14,.27,.15),"ffc981",Basis.IDENTITY,"light")
	for k in [-1,1]:
		c._box(p+UP*k*.153+OUT*.15,Vector3(.205,.052,.215),IRON)
		c._box(p+RIGHT*k*.068+OUT*.23,Vector3(.024,.27,.02),IRON)

func _garage(c) -> void:
	var p := Vector3(-6.65,1.41,6.5)
	c._box(p+OUT*.03,Vector3(5.55,2.78,.1),"653436")
	c._box(p+OUT*.09,Vector3(5.34,2.62,.08),"8b4c43")
	for k in [-1,1]:
		c._box(p+RIGHT*k*2.75+OUT*.13,Vector3(.14,2.73,.26),WOOD)
		c._box(p+RIGHT*k*2.67+UP*1.17+OUT*.23,Vector3(.26,.26,.4),"99523e")
	for row in 4:
		for col in 6:
			var v := p+Vector3((col-2.5)*.88,(row-1.5)*.64,.14)
			c._box(v,Vector3(.79,.485,.05),"663735")
			c._box(v+OUT*.028-UP*.025,Vector3(.72,.41,.043),"9b5d4e")
	c._box(p+UP*1.41+OUT*.13,Vector3(5.94,.20,.43),WOOD)
	c._box(p+UP*1.54+OUT*.13,Vector3(6.06,.09,.47),"9c573c")

func _entry(c) -> void:
	# A separate gable projects only a short way out from the cross wing.
	c._emit("roof",Vector3(0,3.92,1.98),Vector3(3.15,.60,2.68),"e3b68c")
	c._roof_mesh("roof",Vector3(0,4.09,1.90),Vector3(3.58,.71,3.31))
	for side in [-1.,1.]:
		var pitch := Basis(OUT,-side*.352)
		c._box(Vector3(side*.86,3.94,1.90),Vector3(1.91,.12,3.21),WOOD,pitch)
		for n in 11:
			var a := Vector3(0,4.36,.37+n*.309)
			c._beam(a,a+Vector3(side*1.79,-.655,0),.179,CLAY[n%5])
	c._beam(Vector3(0,4.39,.29),Vector3(0,4.39,3.58),.21,"dd653e")
	c._anchor(Vector3(0,4.38,3.5))
	# Staggered sandstone courses cut back to the curve of the arch.
	for row in 20:
		var y := .12+row*.18
		var gap := 1.017 if y<2.529 else sqrt(maxf(0.,1.017*1.017-(y-2.529)*(y-2.529)))
		for side in [-1.,1.]:
			var x := gap
			var col := 0
			while x<1.56:
				var span := minf(1.575-x,.25+((row*13+col*7)%9)*.046)
				if 1.575-x-span<.16: span=1.575-x
				var tint := (row*7+col*11+int(side)+1)%6
				c._box(Vector3(side*(x+span*.5),y,3.345),Vector3(span-.018,.158,.075+tint*.009),STONE[tint])
				x+=span
				col+=1
	# The curved fanlight sits over the real paired doors.
	var center := Vector3(0,2.528,3.411)
	for i in 15:
		var a := PI*(i+.5)/15.
		c._box(center+Vector3(cos(a)*1.057,sin(a)*1.057,0),Vector3(.206,.204,.198),"cd9268" if i!=7 else "ebba88",Basis(OUT,a))
		if i%2:
			c._beam(center,center+Vector3(.971*cos(a),.971*sin(a),0.),.036,"ba8858")
	for d in [-1.,1.]:
		c._box(Vector3(d*1.071,1.247,3.413),Vector3(.205,2.522,.24),"cc9064")
		c._box(Vector3(d*1.071,2.52,3.442),Vector3(.31,.127,.306),"f2c791")
		_lantern(c,Vector3(1.312*d,2.01,3.433))

func _tropical(c,p:Vector3,h:float) -> void:
	# The two tall bird-of-paradise clumps frame the garage.
	c._shade(p,1.9,1.6)
	for i in 9:
		var yaw := i*2.4
		var stem := p+Vector3(cos(yaw)*.12,0,sin(yaw)*.12)
		var tip := stem+Vector3(sin(yaw)*.32,h*(.19+.064*i),cos(yaw)*.32)
		c._beam(stem,tip,.081,"92a338" if i>2 else "a86a3b","t")
		var size := h*(.38+.04*(i%3))
		var basis := Basis(UP,yaw)*Basis(RIGHT,-.47-.097*i)
		c._emit("frond",tip,Vector3(size*1.58,size*.44,size),["618b32","32834b","77a637","3e7942"][i%4],basis,"leaf")

func _garden(c) -> void:
	# Scored concrete driveway and a narrower inset path through the planting.
	for patch in [Rect2(-10.4,8.7,20.8,4.),Rect2(-10.4,6.5,6.67,2.2),Rect2(-2.06,3.31,4.12,5.39)]:
		var nx := roundi(patch.size.x/2.)
		var nz := roundi(patch.size.y/1.86)
		var w:float = patch.size.x/nx
		var d:float = patch.size.y/nz
		c._box(Vector3(patch.get_center().x,.039,patch.get_center().y),Vector3(patch.size.x,.078,patch.size.y),"a76952")
		for i in nx:
			for j in nz:
				var at := Vector3(patch.position.x+(i+.5)*w,.073,patch.position.y+(j+.5)*d)
				c._box(at,Vector3(w-.026,.034,d-.026),["e6b58d","e2ac84","eebc96","dfa37a"][(i+3*j)%4])
	_tropical(c,Vector3(-9.86,0,7.588),2.85)
	_tropical(c,Vector3(-2.99,0,7.574),3.26)
	_tropical(c,Vector3(-2.62,0,5.64),1.45)
	_tropical(c,Vector3(2.57,0,3.53),1.26)
	c._solid(Vector3(6.26,.26,7.61),Vector3(8.02,.52,1.54))
	for i in 21:
		var p := Vector3(2.58+i*.368,.20,7.61)
		c._sphere(p,Vector3(.88,.55,1.73),"457431")
		for j in 4:
			var q := p+Vector3(.097*sin(i*3.6+j),.155+.083*sin(i+j),j*.4-.59)
			c._sphere(q,Vector3(.49,.38,.55),["578e2f","8abd3a","a4bd3e","87a831"][(i*3+j)%4])
	for side in [-1.,1.]:
		for i in 8:
			c._sphere(Vector3(side*2.68,.26,2.87+i*.48),Vector3(.98,.57,.84),"618e32" if i%2 else "83a92f")
		c._solid(Vector3(side*2.68,.255,4.55),Vector3(.86,.51,4.11))
		c._flowerbed(Vector3(side*2.054,.09,3.141),.25,.24,5)

func build(c) -> void:
	var origin:Transform3D=c.frame
	preload("res://world/house_villa.gd").new(c,"villa",Vector3(-10,0,-4.84),Vector3(10,3.65,6.5),STUCCO,"f8cca1","7f4027").build()
	for side in [-1.,1.]:
		var x:float = side*6.65
		_hip(c,"villa_wing",Vector3(x,3.76,.79),3.77,6.09,1.03)
		c._anchor(Vector3(x,4.69,3.11))
		c._anchor(Vector3(x,4.69,-1.53))
		c.frame=origin*Transform3D(Basis(UP,-side*PI*.5),Vector3(side*3.3,0,4.48))
		_lantern(c,Vector3(side*1.40,2.21,.04))
		c.frame=origin
	_hip(c,"villa_cross",Vector3(0,3.745,-1.23),5.57,4.07,1.02)
	c._box(Vector3(2.,4.50,1.04),Vector3(.73,1.82,.72),"bd8061")
	c._solid(Vector3(2.,4.55,1.04),Vector3(.81,1.91,.81),false)
	c._box(Vector3(2.,5.42,1.04),Vector3(.91,.17,.90),CLAY[1])
	for d in [-1.,1.]:
		c._box(Vector3(2.,5.08,1.04+d*.36),Vector3(.40,.41,.033),IRON)
		c._box(Vector3(2.+d*.366,5.08,1.04),Vector3(.033,.41,.41),IRON)
	_garage(c)
	_entry(c)
	_garden(c)
	# A shaded patio with paired French doors fits between the rear wings.
	c.frame=origin*Transform3D(Basis(UP,PI),Vector3.ZERO)
	for side in [-1.,1.]:
		var post := Vector3(side*2.82,1.76,4.77)
		c._box(post,Vector3(.22,3.52,.22),WOOD)
		c._solid(post,Vector3(.22,3.52,.22))
		c._box(post-UP*1.48,Vector3(.46,.56,.46),STONE[2])
		c._beam(post+UP*.89,post+UP*1.68-RIGHT*side*.76,.14,WOOD,"b")
	c._box(Vector3(0,.045,4.22),Vector3(6.64,.09,1.78),"d89367")
	c._box(Vector3(0,3.45,4.77),Vector3(6.68,.23,.26),WOOD)
	_lantern(c,Vector3(0,2.961,3.39))
	c.frame=origin
