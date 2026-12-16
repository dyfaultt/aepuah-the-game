extends SceneTree
## Exterior connectivity check. Trace a single closed route through all
## entrance points. Only the player spawn is assigned. No respawn or hop.
const UP:=Vector3.UP
const UNIT:=.5
const GRID:=Rect2i(-364,-364,729,729)
var g
var p
var dest:String
var grid:=AStarGrid2D.new()
var stops:=[]
var route:=[]
var trace:=[]
var total:=0.
var steps:=0
var worst:=0.
var mistakes:=0
func _initialize():call_deferred("run")
func ungrid(index:Vector2i)->Vector3:
	return Vector3(index.x,0.,index.y)*UNIT
func node(at:Vector3)->Vector2i:
	var cell:=Vector2i(roundi(at.x/UNIT),roundi(at.z/UNIT))
	var best:=999.
	var choice:=cell
	for x in range(-3,4):
		for z in range(-3,4):
			var test:=cell+Vector2i(x,z)
			if grid.is_point_solid(test):continue
			var d:=at.distance_squared_to(ungrid(test))
			if d<best:
				best=d
				choice=test
	return choice
func read_stops():
	var file:=FileAccess.open(dest.path_join("logs/guide-entry.log"),FileAccess.READ)
	while not file.eof_reached():
		var line:=file.get_line()
		if not line.begins_with("ARRIVAL "):continue
		var fields:=line.split(" ")
		var v:=line.split("position=(")[1].trim_suffix(")").split(", ")
		stops.append({"n":int(fields[1]),"id":fields[2],"at":Vector3(float(v[0]),0.,float(v[2]))})
	assert(stops.size()==54)
func street_grid():
	grid.region=GRID
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var query:=PhysicsShapeQueryParameters3D.new()
	var sweep:=CapsuleShape3D.new()
	sweep.radius=.57
	sweep.height=1.98
	query.shape=sweep
	query.collision_mask=1
	var space=g.get_world_3d().direct_space_state
	for z in range(GRID.position.y,GRID.end.y):
		for x in range(GRID.position.x,GRID.end.x):
			var cell:=Vector2i(x,z)
			query.transform=Transform3D(Basis.IDENTITY,ungrid(cell)+UP*1.228)
			if not space.intersect_shape(query,1).is_empty():grid.set_point_solid(cell,true)
			elif maxi(absi(x),absi(z))<284:grid.set_point_weight_scale(cell,2.3)
	for road in g.campus.neighborhood.roads:
		var low:=Vector2i((road.position/UNIT).round())
		var extent:=Vector2i((road.size/UNIT).round())
		var rect:=Rect2i(low,extent)
		grid.fill_weight_scale_region(rect.grow(6),1.)
		grid.fill_weight_scale_region(rect,1.23)
	print("STREET GRID ready")
func order():
	# Nearest first, then uncross long edges. This is a walking itinerary,
	# not a claim of an optimal Hamiltonian cycle.
	var todo:=stops.duplicate()
	route.append(todo.pop_front())
	while todo.size():
		var best:=1.e7
		var found:=0
		for i in todo.size():
			var ds:float=route.back().at.distance_squared_to(todo[i].at)
			if ds<best:
				best=ds
				found=i
		route.append(todo.pop_at(found))
	route.append(route.front())
	for pass_i in 16:
		var swaps:=0
		for i in range(1,route.size()-2):
			for j in range(i+1,route.size()-1):
				var a:Vector3=route[i-1].at
				var b:Vector3=route[i].at
				var c:Vector3=route[j].at
				var d:Vector3=route[j+1].at
				if a.distance_to(c)+b.distance_to(d)+.01<a.distance_to(b)+c.distance_to(d):
					var sub:=route.slice(i,j+1)
					sub.reverse()
					for k in sub.size():route[i+k]=sub[k]
					swaps+=1
		if not swaps:break
func tick(direction:Vector3):
	var from:Vector3=p.position
	p.walk=direction
	if direction.length()>.001:
		p.facing=direction.normalized()
		g.yaw=atan2(-direction.x,-direction.z)
	g.tick(1./60.)
	var moved:float=from.distance_to(p.position)
	total+=moved
	worst=maxf(worst,moved)
	steps+=1
func follow(a:Dictionary,b:Dictionary)->bool:
	var line:=grid.get_id_path(node(a.at),node(b.at))
	if line.is_empty():
		print("NO PATH ",a.id," -> ",b.id)
		return false
	var vertices:=[a.at]
	for i in range(1,line.size()-1):
		if line[i+1]-line[i]!=line[i]-line[i-1]:vertices.append(ungrid(line[i]))
	vertices.append(b.at)
	var points:=[]
	var previous:Vector3=p.position
	var begin:=total
	points.append([snappedf(previous.x,.01),snappedf(previous.z,.01)])
	for i in range(1,vertices.size()):
		var target:Vector3=vertices[i]
		var best:=1.e5
		var age:=0
		for j in 3600:
			var delta:Vector3=(target-p.position).slide(UP)
			var length:=delta.length()
			if length<.113:break
			if length<best-.026:
				best=length
				age=0
			age+=1
			if age>36 or j==3599:
				print("BLOCKED ",a.id," -> ",b.id," at ",p.position," target ",target," leg ",i)
				return false
			tick(delta.normalized()*clampf(length*1.511,.211,.979))
			if steps%600==0:await process_frame
			if previous.distance_squared_to(p.position)>16.:
				previous=p.position
				points.append([snappedf(previous.x,.01),snappedf(previous.z,.01)])
		if previous.distance_squared_to(p.position)>.02:
			previous=p.position
			points.append([snappedf(previous.x,.01),snappedf(previous.z,.01)])
	for j in 7:tick(Vector3.ZERO)
	var error:float=p.position.distance_to(b.at)
	print("LEG ",a.id," -> ",b.id," meters=",snappedf(total-begin,.1)," miss=",snappedf(error,.001)," y=",snappedf(p.position.y,.001))
	trace.append({"from":a.id,"to":b.id,"meters":snappedf(total-begin,.1),"path":points})
	return error<.38
func run():
	var args=OS.get_cmdline_user_args()
	dest=args[0]
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=int(args[1]) if args.size()>1 else 0
	g.start(true)
	g.fx.music.stop()
	g.fx.silenced=true
	p=g.player
	read_stops()
	order()
	await physics_frame
	await process_frame
	street_grid()
	p.position=route[0].at+UP*.054
	p.velocity=Vector3.ZERO
	for j in 12:tick(Vector3.ZERO)
	for i in range(1,route.size()):
		if not await follow(route[i-1],route[i]):
			mistakes+=1
			break
	if worst>.5 or trace.size()!=stops.size():mistakes+=1
	print("CIRCUIT fighter=",p.kind," legs=",trace.size()," steps=",steps," meters=",snappedf(total,.1)," biggest_step=",worst," errors=",mistakes)
	if not mistakes and p.kind==0:
		var output:=FileAccess.open(dest.path_join("circuit.json"),FileAccess.WRITE)
		output.store_string(JSON.stringify(trace))
		output.close()
	g.queue_free()
	await process_frame
	quit(1 if mistakes else 0)
