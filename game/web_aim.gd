extends RefCounted
## Select one world point for both the reticle and the shot. Only static
## campus geometry is tested by arena.ray (layer 1).

const T := preload("res://web_tuning.gd")
const REACH := T.REACH
const SNAP := T.SNAP
const STICK := T.STICK
const CHEST := preload("res://web_swing.gd").CHEST
const SURFACE_EPSILON := .23

var _locked := Vector3.INF
var _nearby:Array[Vector3]=[]
var _origin:=Vector3.INF
var _reach:=0.

func reset() -> void:
	_locked=Vector3.INF
	_origin=Vector3.INF

func _candidates(campus, at:Vector3, limit:float) -> Array[Vector3]:
	# Roofs and trees stay put until a map reset. Keep a margin so we only
	# scan the full neighborhood once per six meters of travel.
	if at.distance_squared_to(_origin)>36. or limit>_reach:
		_origin=at
		# Leave spare reach for accelerating off the ground, as well as
		# the six metres the player can move before the next search.
		_reach=limit+6.
		var radius_sq:=(_reach+6.)*(_reach+6.)
		var points:Array[Vector3]=campus.swing_points
		_nearby.clear()
		for point in points:
			if at.distance_squared_to(point)<=radius_sq:_nearby.append(point)
	return _nearby

func _reach_for(fighter) -> float:
	var travel:float=maxf(smoothstep(2.,10.,fighter.position.y),smoothstep(6.,18.,fighter.flat(fighter.velocity).length()))
	return lerpf(REACH,T.AIR_REACH,travel)*fighter.gear.reach()

func _in_range(point:Vector3, at:Vector3, limit:float) -> bool:
	var delta:=point-at
	var span_sq:=delta.x*delta.x+delta.z*delta.z
	if span_sq<2.25 or delta.length_squared()>limit*limit:return false
	if delta.y>=T.MIN_HEIGHT:return true
	# A leap off Chapman Grand starts higher than most nearby roofs. A
	# lower eave across the street works, a steep shot at our feet doesn't.
	return point.y>=4. and span_sq>36. and delta.y>=1.-.54*sqrt(span_sq)

func _shape(hit:Dictionary) -> Object:
	var body:CollisionObject3D=hit.collider
	return body.shape_owner_get_owner(body.shape_find_owner(hit.shape))

func _surface(hit:Dictionary) -> bool:
	return not hit.is_empty() and not _shape(hit).has_meta(&"web_proxy")

func _clear(arena, start:Vector3, point:Vector3) -> bool:
	# Lamp and pole targets are centered inside their narrow colliders.
	var hit:Dictionary=arena.ray(start,point)
	if hit.is_empty() or point.distance_squared_to(hit.position)<=SURFACE_EPSILON*SURFACE_EPSILON:return true
	var shape:=_shape(hit)
	return shape.has_meta(&"web_grips") and point in shape.get_meta(&"web_grips")

func _screen_cost(cam:Camera3D, center:Vector2, point:Vector3) -> float:
	if cam.is_position_behind(point):return INF
	var gap:=cam.unproject_position(point)-center
	if absf(gap.x)>center.x*.96 or absf(gap.y)>center.y*.96:return INF
	# More help above the crosshair, where branches and rooflines sit.
	if gap.y<0.:gap.y*=.72
	return gap.length()/(2.*center.y)

func target(arena, fighter) -> Vector3:
	var at:Vector3=fighter.position
	var limit:=_reach_for(fighter)
	var travel:Vector3=fighter.flat(fighter.velocity)
	var momentum:=smoothstep(4.,16.,travel.length())
	travel=travel.normalized()
	var human:bool=fighter.human and not arena.autoplay
	var cam:Camera3D=arena.aim_camera(fighter)
	var center:=Vector2.ZERO
	var best:=Vector3.INF
	var cost:=SNAP+T.AIR_ASSIST*momentum if human else INF
	if human:
		# The camera is offset over the shoulder. A precise aim at a wall
		# takes precedence over the nearest authored snap point.
		center=cam.get_viewport().get_visible_rect().size*.5
		var eye:=cam.global_position
		var end:=eye+cam.project_ray_normal(center)*(limit+eye.distance_to(at))
		var hit:Dictionary=arena.ray(eye,end)
		if hit and _surface(hit):
			if hit.normal.y<.65 and _in_range(hit.position,at,limit) and _clear(arena,at+CHEST,hit.position):
				_locked=hit.position
				return _locked
			# A level look at a tall wall can miss every roof point. Lift
			# to the same face only if a second ray confirms it's still there.
			if hit.position.y<at.y+3. and absf(hit.normal.y)<.1:
				var lifted:Vector3=hit.position
				lifted.y=maxf(4.,minf(at.y+4.,hit.position.y+4.))
				var gap:=_screen_cost(cam,center,lifted)
				if gap<cost and _in_range(lifted,at,limit):
					var upper:Dictionary=arena.ray(eye,lifted-hit.normal*.06)
					if upper and upper.collider==hit.collider and upper.shape==hit.shape and _clear(arena,at+CHEST,upper.position):
						best=upper.position
						cost=gap

	for point in _candidates(arena.campus,at,limit):
		var delta:=point-at
		if not _in_range(point,at,limit):continue
		var score:float
		if human:
			score=_screen_cost(cam,center,point)
			if point==_locked:score-=STICK
			# A slight bias towards high, forward holds leaves a useful arc
			# at speed. Precise ray hits above always win.
			var lead:=travel.dot(Vector3(delta.x,0.,delta.z))
			score+=.014*delta.length()/limit+.026*(1.-smoothstep(4.,10.,point.y))
			score+=momentum*(.072*(1.-smoothstep(0.,10.,lead))+.045*(1.-smoothstep(-4.,3.,delta.y))+.036*smoothstep(26.,43.,lead))
			if score>=cost or not _clear(arena,cam.global_position,point):continue
		else:
			var forward:float=fighter.facing.dot(delta.normalized())
			if forward<.38:continue
			score=1.-forward+absf(delta.length()-limit*.6)*.025
		if score<cost and _clear(arena,at+CHEST,point):
			cost=score
			best=point
	if human:_locked=best
	return best

func valid(arena, fighter, point:Vector3) -> bool:
	# Recheck the displayed point at cast time without picking a different
	# object if the fighter moved or a buffered cast lost sight of it.
	var at:Vector3=fighter.position
	if not point.is_finite() or not _in_range(point,at,_reach_for(fighter)):return false
	if not _clear(arena,at+CHEST,point):return false
	if not fighter.human or arena.autoplay:return point in arena.campus.swing_points
	var cam:Camera3D=arena.aim_camera(fighter)
	var center:=cam.get_viewport().get_visible_rect().size*.5
	if _screen_cost(cam,center,point)>SNAP+STICK+T.AIR_ASSIST*smoothstep(4.,16.,fighter.flat(fighter.velocity).length()):return false
	if point in arena.campus.swing_points:return _clear(arena,cam.global_position,point)
	var beyond:=point+cam.global_position.direction_to(point)*SURFACE_EPSILON
	var hit:Dictionary=arena.ray(cam.global_position,beyond)
	return _surface(hit) and hit.normal.y<.65 and point.distance_squared_to(hit.position)<=SURFACE_EPSILON*SURFACE_EPSILON
