extends SceneTree
# Exercise the actual pathfinding grid, physics bodies and match spawners.
# Each row gives a landmark center, a point on its front walk and minimum roof height.
const SITES = [
	["Bibber", Vector2(43,-40), Vector2(42,-28), 3.],
	["Villa", Vector2(-40,54), Vector2(-40,42), 3.],
	["Cambridge", Vector2(38,54), Vector2(35,42), 3.],
	["Hell House", Vector2(26,1), Vector2(25,13), 3.],
	["Chapman Grand", Vector2(14,54), Vector2(5,42), 11.],
	["Chapman Court", Vector2(-14,54), Vector2(-14,42), 11.],
	["Memorial Hall", Vector2(0,-38), Vector2(0,-22), 12.],
]
var game
var errors=[]
var checks=0
var origin:Vector2i
var occupied={}

func _initialize():call_deferred("run")

func expect(ok,reason):
	checks+=1
	if not ok:
		errors.append(reason)
		push_error(reason)

func route(label:String, at:Vector2):
	# Test the actual cell, without letting free_cell rescue a blocked destination.
	var cell:=Vector2i(at.round())
	var path=game.grid.get_id_path(origin,cell)
	expect(not path.is_empty() and path.back()==cell,"%s unreachable at %s"%[label,cell])
	var floor_hit=game.ray(game.ground(at)+Vector3.UP*2.2,game.ground(at)-Vector3.UP)
	expect(floor_hit and floor_hit.position.y<.2,"%s has no clear floor at %s"%[label,at])

func landmark(label:String, center:Vector2, front:Vector2, min_height:float):
	route(label,front)
	# Aim at the building above the walkable Memorial Hall stairs.
	var y:=1.43+(2.1 if label=="Memorial Hall" else 0.)
	var eye=game.ground(front)+Vector3.UP*y
	var target=game.ground(center)+Vector3.UP*y
	var hit=game.ray(eye,target)
	expect(hit and hit.collider in [game.campus.solids,game.campus.rooms.door_body] and hit.normal.dot(target.direction_to(eye))>.8,
		"%s missing front collision"%label)
	var aim=game.ground(center)+Vector3.UP*1.43
	var roof=game.ray(aim+Vector3.UP*24.,aim)
	expect(roof and roof.collider==game.campus.solids and roof.position.y>=min_height,
		"%s missing roof collision"%label)
	expect(game.grid.is_point_solid(Vector2i(center)),"%s absent from navigation grid"%label)

func spawn(label:String, at:Vector2, shape:Shape3D, pose:Transform3D):
	route(label,at)
	expect(not occupied.has(at),"%s overlaps %s at %s"%[label,occupied.get(at,""),at])
	occupied[at]=label
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=pose
	query.collision_mask=1
	var hits=game.get_world_3d().direct_space_state.intersect_shape(query,1)
	expect(hits.is_empty(),"%s intersects scenery at %s"%[label,at])

func run():
	var args=OS.get_cmdline_user_args()
	var count=12 if args.is_empty() else maxi(1,int(args[0]))
	seed(31337 if args.size()<2 else int(args[1]))
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	var starts=[]
	var original_rooms=game.campus.rooms
	var prior_sites=[]
	var slot_ids=[]
	var prior_roads=[]
	for iteration in count:
		game.kind=iteration%4
		game.start()
		game.finish_intro()
		await physics_frame
		await physics_frame
		occupied.clear()
		var world=game.campus
		var plan=world.neighborhood
		expect(world.layout_id==160714 and world.rooms==original_rooms,"Rebuilt static city")
		expect(plan.network.size()==63 and (iteration==0 or plan.network==prior_roads),"Changed streets")
		expect(plan.PLAZA==Vector2.ZERO and world.sites[8]==Vector2.ZERO and world.sites[6].y<0 and world.sites[13].y>0,"Circle must be at the center of Orange")
		expect(world.sites.size()==game.tour.STOPS.size() and (iteration==0 or world.sites==prior_sites),"Changed landmark registration")
		expect(game.layout.entries not in starts,"Repeated fighter placement")
		starts.append(game.layout.entries.duplicate())
		prior_roads=plan.network.duplicate()
		prior_sites=world.sites.duplicate()
		var check=game.WORLD.NEIGHBORHOOD.new()
		check.plan(91438+iteration)
		expect(check.roads==plan.roads and check.chosen==plan.chosen,"Seed replay mismatch")
		expect(game.LIMIT>=150,"Expected five times the original playable area")
		origin=Vector2i(game.map_pos(game.START))
		expect(game.player.xz()==Vector2(origin),"Player start displaced")
		for j in SITES.size():
			var site=SITES[j]
			var xform=world.transforms[j]
			var center=game.map_pos(xform*game.ground(site[1])).round()
			var front=game.map_pos(xform*game.ground(site[2])).round()
			landmark(site[0],center,front,site[3])
			if j==6:continue
			var road:Vector2=plan.goals[j]
			expect(plan.roads.any(func(r):return r.has_point(road)),"No street at "+site[0])
			route(site[0]+" road",road)
		for rect in plan.network:
			route("Side street",rect.get_center().round())
		expect(game.DEST.size()==4,"Expected four match objectives")
		for i in game.DEST.size():
			route(game.EVENT[i],game.DEST[i])
		expect(game.fighters.size()==24,"Expected 24 fighters")
		for actor in game.fighters:
			var collider=actor.find_children("*","CollisionShape3D",false,false)[0]
			spawn("Fighter %d"%actor.number,actor.xz(),collider.shape,collider.global_transform)
			var ids=[actor.get_instance_id(),actor.model.body.get_instance_id(),collider.get_instance_id()]
			if iteration==0:slot_ids.append(ids)
			else:expect(ids in slot_ids,"Actor, rig or collider reallocated on retry")
			expect(actor.hp==100. and actor.alive and actor.ult==0. and actor.hitting==0. and actor.cue==null and actor.path.is_empty(),"Stale actor state")
		var opening=game.crates.size()
		expect(opening>=28 and opening<=45,"Neighborhood chest count %d"%opening)
		var gap=INF
		for i in game.ROSTER:
			for j in i:gap=minf(gap,game.fighters[i].xz().distance_to(game.fighters[j].xz()))
		expect(gap>=34.,"Fighters too close %d"%gap)
		for i in 3:
			expect(game.DEST[i].distance_to(game.layout.stops[i])<=game.RADII[i]-15.,"Unsafe chapter stop")
		game.elapsed=17.
		game.events(0.)
		expect(game.party and game.crates.size()==opening+2,"Missing Cambridge party chests")
		for i in game.pickups.size():
			var point=game.map_pos(game.pickups[i].at)
			expect(not plan.network.any(func(road):return road.has_point(point)),"Pickup in traffic")
			for j in i:expect(point.distance_to(game.map_pos(game.pickups[j].at))>=11.,"Overlapping caches")
		var chest:=BoxShape3D.new()
		chest.size=Vector3(1.31,.92,.88)
		for i in game.crates.size():
			var box=game.crates[i]
			var label=("Chest %d"%i) if i<opening else ("Party chest %d"%(i-opening))
			var pose=box.node.global_transform.translated_local(Vector3(0,.46,0))
			spawn(label,game.map_pos(box.at),chest,pose)
		expect(game.med_pads.size()>=10,"Missing healing pads")
		var pad_shape:=CylinderShape3D.new()
		pad_shape.radius=.57
		pad_shape.height=.30
		for i in game.med_pads.size():
			var pad=game.med_pads[i]
			spawn("Healing pad %d"%i,game.map_pos(pad.at),pad_shape,pad.node.global_transform.translated_local(Vector3(0,.15,0)))
		print("Layout ",world.layout_id," separation ",snappedf(gap,.1)," streets ",plan.roads.size()," fighters ",game.fighters.size()," chests ",game.crates.size()," objectives ",game.DEST)
		game.player.hp=3.
		game.player.ult=4.
		game.fighters[1].begin_beat(0)
		game.fighters[13].die(null)
	print("LOCATION CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
