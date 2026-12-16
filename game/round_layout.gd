extends RefCounted
## One pass per match. Street lanes have enough clearance for the lift and
## camera. A farthest-point sample spreads all 24 arrivals over the whole plan.
var entries:Array[Vector2]=[]
var caches:Array[Vector2]=[]
var extras:Array[Vector2]=[]
var pads:Array[Vector2]=[]
var headings:Dictionary={}
var stops:Array[Vector2]=[]
var blocked:Array
var entrances:Array[Vector3]=[]
var roads:Array

func clear(p:Vector2,margin:float)->bool:
	for r in blocked:
		if r.grow(margin).has_point(p):return false
	return true

func clear_view(a:Vector2,b:Vector2)->bool:
	var start=Vector3(a.x,0.,a.y)
	var end=Vector3(b.x,0.,b.y)
	for r in blocked:
		var box=AABB(Vector3(r.position.x,-1.,r.position.y),Vector3(r.size.x,2.,r.size.y))
		if box.grow(.3).intersects_segment(start,end)!=null:return false
	return true

func plan(g):
	var n=g.campus.neighborhood
	blocked=g.campus.obstacles
	for door in g.campus.rooms.doors:
		if door.outside:entrances.append(door.at)
	roads=n.network
	var candidates:Array[Vector2]=[]
	for road in roads:
		var horizontal:bool=road.size.x>road.size.y
		var step=Vector2.RIGHT if horizontal else Vector2.DOWN
		var start=road.get_center()-step*road.size.dot(step)*.5
		for i in range(randi_range(0,6),int(road.size.dot(step)),7):
			var p:Vector2=(start+step*i).round()
			if p.length_squared()>181.*181. or p.distance_to(n.PLAZA)<21.:continue
			if clear(p,5.):candidates.append(p)
	for p in [Vector2(0,24),Vector2(-24,1),Vector2(15,-16),Vector2(-38,-28),Vector2(0,-10)]:
		var at:Vector2=n.offset+p
		if clear(at,5.):candidates.append(at)
	candidates.shuffle()
	var nearest:=PackedFloat32Array()
	nearest.resize(candidates.size())
	nearest.fill(INF)
	# Cover the five outer districts before spacing the other lifts. Choose
	# different points along their street frontages on every round.
	for center:Vector2 in [Vector2(-148,-105),Vector2(-148,53),Vector2(35,-148),Vector2(148,0),Vector2(30 if randf()<.5 else -30,0),Vector2(-48,148),Vector2(46,148),Vector2(-52,-148)]:
		for j in candidates.size():
			var pos:=candidates[j]
			if pos.distance_to(center)>14. or nearest[j]<38.*38.:continue
			entries.append(pos)
			for k in candidates.size():
				nearest[k]=minf(nearest[k],candidates[k].distance_squared_to(pos))
			break
	if entries.is_empty():entries.append(candidates[0])
	while entries.size()<g.ROSTER:
		var best:=-1.
		var k:=0
		for j in candidates.size():
			nearest[j]=minf(nearest[j],candidates[j].distance_squared_to(entries.back()))
			var score=minf(nearest[j],75.*75.)*randf_range(.69,1.)
			if score>best:
				best=score
				k=j
		entries.append(candidates[k])
	entries.shuffle()

	# Put one trunk beside each landmark. Cambridge's party expands around
	# the building, with its spaces reserved before ordinary lots are filled.
	for lot in n.chosen:yard(lot,caches)
	var party:Transform3D=n.chosen[2]
	for side in [-1.,1.]:
		for local in [Vector2(side*9,-7),Vector2(side*6,-10),Vector2(side*11,1),Vector2(side*9,9),Vector2(side*12,-8)]:
			if reserve(n.flat(party*Vector3(local.x,0,local.y)),party.basis.get_euler().y,extras):break
	# Pavement near the rotunda, depot, market, park, shops and stadium.
	for frontage in [[-154,-109,1],[-154,54,1],[35,-154,0],[154,3,-1],[-38,6,2],[42,6,2],[-46,154,2],[45,154,2],[-52,-154,0]]:
		var curb:=Vector2(frontage[0],frontage[1])
		var axis:=Vector2.RIGHT if frontage[2]%2==0 else Vector2.DOWN
		var offsets:=[0,4,-4,8,-8,12,-12]
		offsets.shuffle()
		for step in offsets:
			if reserve(curb+axis*step,frontage[2]*PI*.5,caches):break
	var quad=[Vector2(4,9),Vector2(-29,-7),Vector2(-41,3),Vector2(-15,24),Vector2(17,27),Vector2(10,-15),Vector2(-45,-43),Vector2(-55,16)]
	quad.shuffle()
	for local in quad:
		reserve(n.offset+local,0.,caches)
	var lots=n.lots.duplicate()
	lots.shuffle()
	for lot in lots:
		if caches.size()>=45:break
		yard(lot,caches)
	place_heals(n,g.campus.walks)
	# Aim down a clear sightline when possible, so a player can see loot
	# on GO instead of looking directly at the back wall of a house.
	caches.sort_custom(func(a,b):return a.distance_squared_to(entries[0])<b.distance_squared_to(entries[0]))
	for i in caches.size():
		if clear_view(entries[0],caches[i]):
			caches.push_front(caches.pop_at(i))
			break
	for i in 3:
		var goal:Vector2=g.DEST[i]
		stops.append(goal-goal.limit_length(g.RADII[i]-16.))
	stops.append(g.DEST[3])

# A deck of eight 4:2:1 sets plus the single legendary pickup.
const PAD_COUNT:=57

func place_heals(n,walks:Array):
	# Six metres from a road's centre puts the pad on the pavement.
	# Include footpaths through the quad, away from the street grid.
	var routes:Array[Vector2]=[]
	for road:Rect2 in roads+walks:
		var axis:=Vector2.RIGHT if road.size.x>road.size.y else Vector2.DOWN
		var length:=road.size.dot(axis)
		var corner:=road.get_center()-axis*length*.5
		var curb:=6. if road in roads else minf(road.size.x,road.size.y)*.5
		for i in range(randi_range(0,3),int(length),4):
			for side in [-curb,curb]:
				routes.append((corner+axis*i+axis.orthogonal()*side).round())
	routes.shuffle()
	# Cover lifts and objectives before filling in the long gaps between them.
	for origin:Vector2 in entries+n.goals+[n.offset]:
		if pads.any(func(p):return p.distance_squared_to(origin)<144.):continue
		var close:=routes.filter(func(p):return p.distance_squared_to(origin)<400.)
		close.sort_custom(func(a,b):return a.distance_squared_to(origin)<b.distance_squared_to(origin))
		# A chest can occupy the only nearby stretch of campus path.
		# Try its adjacent lawn or a driveway if every path fails.
		for i in 12:
			close.append((origin+Vector2(8.,0.).rotated(i*TAU/12.)).round())
		for p in close:
			if clear_view(origin,p) and reserve(p,0.,pads):break
	for gap in [26.,19.,11.]:
		for p in routes:
			if pads.size()>=PAD_COUNT:return
			if pads.any(func(other):return other.distance_squared_to(p)<gap*gap):continue
			reserve(p,0.,pads)

func yard(lot:Transform3D,group:Array)->bool:
	var anchors=[Vector3(-3,0,8),Vector3(3,0,8),Vector3(-8,0,8),Vector3(8,0,8),Vector3(-6,0,10),Vector3(6,0,10)]
	anchors.shuffle()
	for anchor in anchors:
		var p:Vector3=lot*anchor
		# The generated streetside addresses all have real front doors now.
		# Don't make the player enter a chest to get to the threshold.
		if entrances.any(func(door):return p.distance_squared_to(door)<11.56):continue
		if reserve(Vector2(p.x,p.z),lot.basis.get_euler().y,group):return true
	return false

func reserve(p:Vector2,heading:float,group:Array)->bool:
	p=p.round()
	if absf(p.x)>156. or absf(p.y)>156. or not clear(p,1.25):return false
	if p.length_squared()<21.*21.:return false
	for r in roads:
		if r.grow(.9).has_point(p):return false
	for other in entries:
		if p.distance_squared_to(other)<36.:return false
	for other in headings:
		if p.distance_squared_to(other)<121.:return false
	group.append(p)
	headings[p]=heading
	return true
