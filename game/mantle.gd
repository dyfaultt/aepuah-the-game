extends RefCounted
## Airborne ledge catch. Probe the actual static geometry, then sweep the
## same upright capsule used by ordinary movement along the whole route.
const RADIUS = preload("res://melee.gd").BODY_RADIUS
const SKIN := .035
var held := false
var buffered := 0.
var active := false
var age := 0.
var duration := 0.
var origin := Vector3.ZERO
var lip := Vector3.ZERO
var landing := Vector3.ZERO
var forward := Vector3.FORWARD
var crest := 0.
var retry := 0.

func reset():
	held=false
	buffered=0.
	active=false
	retry=0.

func _top(a,at:Vector3,height:float)->Dictionary:
	var hit:Dictionary=a.arena.ray(at+Vector3.UP*height,at+Vector3.UP*.13)
	if hit.is_empty() or hit.normal.y<cos(a.floor_max_angle):return {}
	return hit

func _route(a,dir:Vector3)->bool:
	var start:Vector3=a.global_position
	var reach:float=(a.bar_height-.32)*.58+.09
	# First sample just over the lip, then at full arm extension. Don't
	# engage on a low step the current upward jump would already clear.
	for depth in [.51,.80]:
		var top:=_top(a,start+dir*depth,reach+.25)
		if not top:continue
		var rise:float=top.position.y-start.y
		if rise<.18+maxf(0.,a.velocity.y)*.06 or rise>reach+.18:continue
		var lo:=0.
		var hi:float=depth
		for i in 4:
			var d:float=(lo+hi)*.5
			var near:=_top(a,start+dir*d,reach+.25)
			if near and near.position.y>=top.position.y-.43:
				top=near
				hi=d
			else:lo=d
		if top.position.y-start.y>reach or hi<.16:continue
		var across:Vector3=dir*(hi+RADIUS+.09)
		var stand:=_top(a,start+across,reach+.72)
		if not stand or absf(stand.position.y-top.position.y)>.52:continue
		# Elevate the capsule on a ramp by the tangent sphere's clearance.
		var seat:Vector3=stand.position+Vector3.UP*(RADIUS*(1./stand.normal.y-1.)+SKIN)
		var peak:float=maxf(top.position.y,seat.y)+.068
		var up:=Vector3.UP*(peak-start.y)
		var xform:Transform3D=a.global_transform
		if a.test_move(xform,up,null,.0003):continue
		xform.origin+=up
		if a.test_move(xform,across,null,.0003):continue
		xform.origin+=across
		if a.test_move(xform,seat-xform.origin,null,.0003):continue
		origin=start
		lip=top.position
		landing=seat
		crest=peak
		forward=dir
		return true
	return false

func try_start(a,dt:float):
	buffered=maxf(0.,buffered-dt)
	retry=maxf(0.,retry-dt)
	if a.is_on_floor():
		buffered=0.
		return
	if (not held and buffered<=0.) or retry>0. or a.velocity.y>3.4 or a.velocity.y< -13.:return
	if not a.ready_to_act() or a.landing or a.gear.flight.on or a.shove.length_squared()>1.:return
	var dir:Vector3=a.walk.normalized() if a.walk.length()>.14 else a.facing
	if dir.length_squared()<.9 or not _route(a,dir):return
	active=true
	buffered=0.
	duration=.336+.145*(crest-origin.y)
	age=0.
	a.velocity=Vector3.ZERO
	a.pickup_time=0.
	a.model.position.y=0.
	a.airtime=0.
	a.fx.audio("step",-9.,.82)

func step(a,dt:float):
	if a.stun>0. or a.gear.frozen>0. or a.shove.length_squared()>1.:
		active=false
		retry=.24
		return
	age+=dt
	var t:=minf(1.,age/duration)
	# Rise, transfer weight over the sill, then step down. Each segment
	# matches the clearance tests, even if the ledge moves during the pull.
	var goal:=origin.lerp(landing,smoothstep(.51,.90,t))
	goal.y=lerpf(origin.y,crest,smoothstep(.06,.51,t))+(landing.y-crest)*smoothstep(.90,1.,t)
	var motion:Vector3=goal-a.global_position
	if motion.length_squared()>.00000001 and a.move_and_collide(motion,false,.0003):
		active=false
		retry=.24
		return
	a.rotation.y=lerp_angle(a.rotation.y,atan2(-forward.x,-forward.z),minf(1.,dt*27.))
	a.model.ledge=a.model.to_local(lip)
	a.model.step_vec=Vector3.ZERO
	a.model.vertical_speed=0.
	a.model.pose(dt,0.,false,"mantle",t)
	if t>=1.:
		active=false
		a.velocity=Vector3.DOWN
		a.move_and_slide()
		if a.is_on_floor():
			a.reset_air_actions()
			a.velocity=a.walk*(4.7 if a.want_run else 3.2)
			a.fx.dust(a.position,a.velocity,"land")
			a.fx.audio("step",-7.,1.07)
