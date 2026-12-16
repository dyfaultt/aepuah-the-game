extends SceneTree
## One continuous walk from the real free-roam spawn at the south entrance.
## Both laps use the same CharacterBody3D, controlled only by movement input. Pass "-- core" for the first lap,
## "-- sprint" for accelerated traversal, or "-- surface" on a graphics driver
## to audit visible street and path coverage at the actual foot positions.
const U:=Vector3.UP
const DT:=1./60.
const START:=Vector3(0.,.12,13.05)
const DODGE:=Vector3(-152.307,0.,-102.671)
var g
var p
var route:Array=[]
var ticks:=0
var distance:=0.
var max_step:=0.
var airborne:=0
var stops:=0
var laps:=0
var failed:=false
var sprint:=false
var last:Vector3
var pavement:={}
var open_patch:=0.
var patch_start:Vector2
var patch_count:=0

func _initialize():call_deferred("run")

func via(x:float,z:float,name:="",site:=""):
	route.append([Vector3(x,0,z),name,site])

func arc(x:float,z:float,r:float,start:float,sweep:float,count:int):
	for i in range(1,count+1):
		var angle:=start+sweep*i/count
		via(x+r*cos(angle),z+r*sin(angle))

# Visit the front apron of each business from the Chapman sidewalk.
func shop(x:float,title:String,site:String):
	via(x,6.1)
	via(x,8.68,title,site)
	via(x,6.1)

func core():
	via(0.,5.47,"Plaza south entry")
	arc(0.,0.,5.47,PI*.5,-PI*.5,5)
	via(20.,0.)
	via(22.,6.1)
	shop(35.054,"Citrus Soda Fountain","soda")
	shop(56.946,"Orchard Antique Mall","antiques")
	via(67.,6.1)
	via(67.,0.)
	via(5.47,0.,"Plaza east entry")
	arc(0.,0.,5.47,0.,-PI,10)
	via(-20.,0.,"Plaza west entry")
	# Cross behind the yield sign at (-21.34, 5.13).
	via(-23.75,6.1)
	shop(-31.333,"Plaza Books","books")
	shop(-46.,"Valencia Bakery","bakery")
	shop(-60.667,"Side B Records","records")
	via(-148.,6.2,"Chapman at Cypress")
	via(-148.,48.,"Cypress at Almond")
	via(-148.,53.)
	via(-155.191,53.,"Orange Depot","depot")
	via(-148.,53.)
	via(-148.,-57.,"Cypress at Maple")
	via(-148.,-105.)
	via(DODGE.x,DODGE.z,"Dodge College","dodge")
	via(-148.,-105.,"Cypress at University Walk")
	via(-107.,-105.,"Lemon crossing")
	via(-66.,-105.,"Olive crossing")
	via(-53.,-105.,"Attallah Piazza","library")
	via(-44.2,-105.)
	arc(-37.,-105.,7.2,PI,PI,12)
	via(0.,-105.,"Williams Mall","memorial")
	via(0.,-79.,"Mall south walk")
	via(0.,-57.,"Glassell at Maple")
	via(0.,-19.3,"Glassell at Chapman")
	via(0.,-5.47,"Plaza north entry")
	arc(0.,0.,5.47,-PI*.5,-PI,10)
	via(START.x,START.z,"Plaza Park return")

func outer():
	via(0.,48.,"Almond at Glassell")
	via(-75.,48.,"Chapman Grand","grand")
	via(-148.,48.)
	via(-148.,-57.)
	via(-124.,-57.,"Chapman Court","court")
	via(-107.,-57.)
	via(-107.,-105.)
	via(-148.,-105.)
	via(-148.,-148.,"Cypress at Rose")
	via(-52.,-148.,"Wilson Field")
	via(35.,-148.,"Citrus Market","market")
	via(93.,-148.)
	via(93.,-127.,"Villa","villa")
	via(93.,-103.5)
	via(38.,-103.5,"West garden walk")
	via(93.,-103.5,"Pine crossing")
	via(148.,-103.5,"East garden walk")
	via(148.,-39.,"Cambridge","cambridge")
	via(148.,-38.)
	via(153.28,-38.,"Rec Park","park")
	via(148.,-38.)
	via(148.,0.,"Cambridge at Chapman")
	via(148.,148.,"Cambridge at Lomita")
	via(124.,148.,"Hell House","hell")
	via(45.,148.)
	via(45.,154.,"Hart Park Plunge")
	via(-48.,154.,"Citrus Drive-In")
	via(-48.,148.)
	via(0.,148.,"Lomita at Glassell")
	via(0.,98.)
	via(75.,98.,"Bibber","bibber")
	via(0.,98.,"Van Bibber at Glassell")
	via(START.x,START.z,"Plaza Park return")

func tick(input:Vector3):
	p.walk=input
	p.want_run=sprint and input.length()>.70
	if input.length()>.001:
		p.facing=input.normalized()
		g.yaw=atan2(-input.x,-input.z)
	g.tick(DT)
	ticks+=1
	var travel:float=p.position.distance_to(last)
	last=p.position
	distance+=travel
	max_step=maxf(max_step,travel)
	if not p.is_on_floor():airborne+=1
	if pavement:check_pavement(travel)
	if travel>.165 or absf(last.y)>.23 or g.player!=p or (p.collision_mask&1)==0:
		print("INVALID STEP tick=",ticks," at=",last," movement=",travel)
		failed=true

func walk():
	for i in route.size():
		var point:Array=route[i]
		var aim:Vector3=point[0]
		var best:=INF
		var idle:=0
		for j in 3200:
			var flat:Vector3=(aim-p.position).slide(U)
			var d:=flat.length()
			if d<.11:break
			if d<best-.015:
				best=d
				idle=0
			idle+=1
			if idle>44 or j==3199:
				var hits:=[]
				for k in p.get_slide_collision_count():
					var wall=p.get_slide_collision(k)
					if absf(wall.get_normal().y)<.7:hits.append(wall.get_position())
				print("BLOCKED leg=",i," at=",p.position," target=",aim," wall=",hits)
				failed=true
				return
			var throttle:=clampf(d*1.5,.14,.93)
			if sprint and d<1.18:throttle=minf(throttle,.64)
			tick(flat.normalized()*throttle)
			if failed:return
			if ticks%720==0:await process_frame
		if point[1]!="":
			if point[2]!="" and not g.campus.rooms.sites.has(point[2]):
				print("MISSING ",point[2])
				failed=true
				return
			if point[2]!="":
				var bounds:AABB=g.campus.rooms.sites[point[2]].aabb
				var gap:float=p.position.distance_to(p.position.clamp(bounds.position,bounds.end))
				var limit:=24. if point[2] in ["library","memorial"] else 16.9
				if gap>limit:
					print("MISSED ",point[2]," gap=",gap," bounds=",bounds)
					failed=true
					return
			stops+=1
			print("ARRIVED ",point[1]," at=",p.position," metres=",snappedf(distance,.01)," ticks=",ticks)
	if (p.position-START).slide(U).length()>.11:failed=true
	else:
		laps+=1
		print("CLOSED lap=",laps," metres=",snappedf(distance,.01)," ticks=",ticks," at=",p.position)
	route.clear()

func run():
	var args:=OS.get_cmdline_user_args()
	sprint="sprint" in args
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	if not g.get("campus") or not g.campus.get("rooms"):
		push_error("The city did not load. Check the first project error above.")
		quit(1)
		return
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.start(true)
	g.hud.hide()
	p=g.player
	await physics_frame
	last=p.position
	if "surface" in args:index_pavement()
	print("START Plaza Park at=",last," layout=",g.campus.layout_id," sprint=",sprint," mask=",p.collision_mask)
	if last.distance_to(START)>.001 or not g.exploring or not p is CharacterBody3D:failed=true
	for i in 12:tick(Vector3.ZERO)
	core()
	if not failed:await walk()
	if not failed and "core" not in args:
		outer()
		await walk()
	for i in 12:tick(Vector3.ZERO)
	if airborne>12 or not p.is_on_floor() or (p.position-START).slide(U).length()>.16:failed=true
	if pavement:
		print("PAVEMENT sightings=",patch_count)
		if patch_count>0:failed=true
	print("FINISH continuous=",not failed," laps=",laps," stops=",stops," metres=",snappedf(distance,.01)," ticks=",ticks," peak_displacement_m=",snappedf(max_step,.0001)," airborne_frames=",airborne," failures=",int(failed))
	g.queue_free()
	await process_frame
	quit(1 if failed else 0)

# Collision alone allows a player to walk across bare grass at a disconnected
# paving joint. Index the low, broad surfaces actually drawn at street level
# and report any suspect gaps separately from the controller assertions.
func index_pavement():
	var campus=g.campus
	var count:=0
	for group in campus.get_children():
		if not group is MultiMeshInstance3D:continue
		var batch:MultiMesh=group.multimesh
		var round_floor:bool=batch.mesh==campus.meshes.round
		if not round_floor and batch.mesh!=campus.meshes.b:continue
		if group.material_override not in [campus.paint.plain,campus.paint.stone,campus.paint.asphalt,campus.paint.plaster,campus.paint.coping,campus.paint.mall]:continue
		for k in batch.instance_count:
			var t:Transform3D=group.global_transform*batch.get_instance_transform(k)
			var top:=t.origin.y+t.basis.y.y*.5
			if top<.007 or top>.16 or t.basis.x.length()<.62 or t.basis.z.length()<.62:continue
			var span:=t.basis.x.abs()+t.basis.z.abs()
			var box:=Rect2(Vector2(t.origin.x,t.origin.z)-Vector2(span.x,span.z)*.5,Vector2(span.x,span.z))
			for x in range(floori(box.position.x/8.),floori(box.end.x/8.)+1):
				for z in range(floori(box.position.y/8.),floori(box.end.y/8.)+1):
					var key:=Vector2i(x,z)
					if not pavement.has(key):pavement[key]=[]
					pavement[key].append([box,round_floor])
			count+=1
	print("PAVEMENT samples indexed=",count)
	if count==0:
		print("NO PAVING. A graphics driver is needed for surface checks. Remove --headless or omit surface.")
		failed=true

func check_pavement(travel:float):
	var spot:=Vector2(last.x,last.z)
	var key:=Vector2i((spot/8.).floor())
	for area in pavement.get(key,[]):
		var bounds:Rect2=area[0]
		if not bounds.has_point(spot):continue
		if area[1] and ((spot-bounds.get_center())/bounds.size).length_squared()>.25:continue
		if open_patch>.245:
			print("POSSIBLE SEAM metres=",snappedf(open_patch,.01)," from=",patch_start," to=",spot)
			patch_count+=1
		open_patch=0.
		return
	if open_patch==0.:patch_start=spot
	open_patch+=travel
