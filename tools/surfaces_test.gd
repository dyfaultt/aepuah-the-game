extends SceneTree
## Ray-test the built map in world space, then actually walk a fighter-sized
## capsule up the portico, over a pitched ridge and across the roof of a car.
const WORLD=preload("res://campus.gd")
const MOVES=preload("res://melee.gd")
var campus:=WORLD.new()
var walker:=CharacterBody3D.new()
var checks:=0
var errors:Array[String]=[]

func _initialize():call_deferred("run")

func expect(ok:bool,why:String):
	checks+=1
	if not ok:
		var report:="%d %s" % [campus.layout_id,why]
		errors.append(report)
		push_error(report)

func surface(label:String,frame:Transform3D,point:Vector3,normal:=Vector3.UP,tolerance:=.066):
	var p:=frame*point
	# Start outside the whole structure so a high invisible blocker fails.
	var query:=PhysicsRayQueryParameters3D.create(Vector3(p.x,25.,p.z),Vector3(p.x,-1.,p.z),1)
	var hit:=campus.get_world_3d().direct_space_state.intersect_ray(query)
	var valid:bool=not hit.is_empty() and hit.collider==campus.solids
	expect(valid,"%s missing surface at %s"%[label,p])
	if valid:
		expect(absf(hit.position.y-p.y)<tolerance,"%s expected %s, hit %s"%[label,p,hit.position])
		expect(hit.normal.dot(frame.basis*normal.normalized())>.994,"%s wrong slope %s at %s"%[label,hit.normal,p])

func landmarks():
	var places=campus.neighborhood.chosen
	for d in [-1.,1.]:
		surface("Bibber gable",places[0],Vector3(-5.14+d*2.4775,4.55,5.),Vector3(d*.409,1,0))
		surface("Villa",places[1],Vector3(d*6.65,4.276,5.3),Vector3(0,1,.273))
		surface("Cambridge hip",places[2],Vector3(-3.76,3.878,.205+d*3.),Vector3(0,1,d*.115))
		surface("Lomita garage",places[3],Vector3(4.97+d*2.29,4.31,5.),Vector3(d*.335,1,0))
		surface("Court pavilion",places[5],Vector3(d*1.27,14.566,3.52),Vector3(d*.334,1,0))
	surface("Bibber shrub",places[0],Vector3(-8.01,1.33,7.47))
	surface("Villa hedge",places[1],Vector3(5.42,.52,7.61))
	surface("Cambridge fence",places[2],Vector3(11.32,1.82,.1))
	surface("Lomita patio",places[3],Vector3(-3.87,2.88,-7.85))
	surface("Grand flat roof",places[4],Vector3(0,13.095,1))
	surface("Grand rooftop unit",places[4],Vector3(-1.3,14.085,-1.29))
	surface("Grand canopy",places[4],Vector3(8.97,5.58,6.31))
	surface("Court flat roof",places[5],Vector3(-3,13.265,-2))
	var quad:=campus.global_transform
	surface("Auditorium",quad,Vector3(0,16.71,-40))
	surface("Library",quad,Vector3(-40,13.165,-37))
	surface("Rotunda",quad,Vector3(-53.57,13.96,-33.5),Vector3(.18,.93,.31),.09)
	surface("Fountain basin",quad,Vector3(-37,.56,-14.78))
	surface("Bench seat",quad,Vector3(-4.69,.51,-16.))
	surface("Bench back",quad,Vector3(-5.31,1.15,-16.),Vector3(-.24,1,0))
	surface("Quad hedge",quad,Vector3(-5.14,.72,4.35))
	for d in [-1.,1.]:
		surface("Memorial wing",quad,Vector3(16.,12.97,-38.+d*3.53),Vector3(0,1,d*.229))
		surface("Memorial gable",quad,Vector3(d*5.,16.0,-28.47),Vector3(d*.314,1,0))

func grip(p:Vector3)->bool:
	for anchor in campus.swing_points:
		if p.distance_squared_to(anchor)<.001:return true
	return false

func district() -> Transform3D:
	var car:=Transform3D.IDENTITY
	var homes:=0
	var cars:=0
	var garages:=0
	for part:CollisionShape3D in campus.solids.get_children():
		var frame:=part.global_transform
		if part.shape==campus.car_shapes[0]:
			cars+=1
			car=frame
			surface("Car roof",car,Vector3(0,1.476,0))
			surface("Hood",car,Vector3(0,.95,1.63),Vector3(0,1,.11))
			surface("Trunk",car,Vector3(0,.95,-1.86),Vector3(0,1,-.26))
			surface("Windshield",car,Vector3(0,1.22,.85),Vector3(0,1,.69))
	# Use the floor plan as an independent reference for the roofs. Lots face
	# cardinal directions, and the garage is opposite the offset front door.
	for i in campus.neighborhood.lots.size():
		var id:="home%02d"%i
		var site:Dictionary=campus.rooms.sites.get(id,{})
		expect(not site.is_empty(),"Missing bungalow "+id)
		if site.is_empty():continue
		var frame:Transform3D=site.frame
		var size:Vector3=site.aabb.size
		var half_width:=frame.basis.x.abs().dot(size)*.5
		var h:=size.y
		homes+=1
		for d in [-1.,1.]:
			surface(id,frame,Vector3(0.,h+.85,-.28+d*2.8175),Vector3(0,1,d*.277))
			expect(grip(frame*Vector3(d*half_width,h-.02,-.25+d*5.25)),id+" missing eave grip")
		var side:=0.
		for door in site.doors:
			if door.outside and door.local.z>4.:
				side=-signf(door.local.x)
				break
		expect(side!=0.,id+" missing front door")
		if side==0.:continue
		var gx:=side*(half_width-3.4)
		garages+=1
		for d in [-1.,1.]:
			surface(id+" garage",frame,Vector3(gx+1.7*d,h+.869,5.45),Vector3(.439*d,1,0))
		expect(grip(frame*Vector3(gx,h+1.5,6.63)),id+" missing garage grip")
	expect(homes>0 and homes==campus.neighborhood.lots.size() and cars>0 and homes==garages,"Expected houses with garages and parked cars")
	print("DISTRICT ",campus.layout_id," homes ",homes," garages ",garages," cars ",cars)
	return car

func traverse(label:String,p:Vector3,heading:Vector3,steps:int,target_y:float):
	walker.global_position=p
	var lost:=0
	for i in steps+4:
		await physics_frame
		var moving:=i>=4
		walker.velocity=heading*5. if moving else Vector3.DOWN*2.
		walker.move_and_slide()
		if moving and not walker.is_on_floor():lost+=1
	expect(lost==0,"%s lost floor contact %d times"%[label,lost])
	expect((walker.global_position-p).dot(heading)>.04*steps,"%s blocked"%label)
	expect(absf(walker.global_position.y-target_y)<.22,"%s unexpected final position %s"%[label,walker.global_position])

func run():
	root.add_child(campus)
	root.add_child(walker)
	var collider:=CollisionShape3D.new()
	var body:=CapsuleShape3D.new()
	body.radius=MOVES.BODY_RADIUS
	body.height=1.94
	collider.position.y=.97
	collider.shape=body
	walker.add_child(collider)
	walker.floor_snap_length=.3
	walker.floor_max_angle=.89
	walker.collision_layer=2
	walker.collision_mask=1
	for layout in [26498,813752,4123239138,75299]:
		campus.build(layout)
		await physics_frame
		await physics_frame
		landmarks()
		var car:=district()
		await traverse("Portico",campus.position+Vector3(0,.04,-23.2),Vector3.FORWARD,84,2.1)
		await traverse("Memorial ridge",campus.position+Vector3(16,13.42,-40.),Vector3.BACK,50,13.33)
		await traverse("Car",car*Vector3(0,1.,1.67),-car.basis.z,28,1.476)
		var villa:Transform3D=campus.neighborhood.chosen[1]
		await traverse("Hedge",villa*Vector3(5.,.55,7.61),villa.basis.x,22,.52)
	print("SURFACES CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
