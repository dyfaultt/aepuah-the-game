extends RefCounted
## A one-way tether. Slack is taken in as the body closes the distance.
## Only extension can load the line. The resulting velocity goes through
## CharacterBody3D.move_and_slide, including on the frame the web lands.
const T := preload("res://web_tuning.gd")
const CHEST := Vector3.UP*1.3
const GRAVITY := T.GRAVITY

var flight_time:=0.
var caught:=false
var tension:=0. # Normalized load for rig, strand, sound and camera.
var slack:=0.
var acceleration:=Vector3.ZERO
var clearance:=0.
var support:=Vector3.UP
var _line:=0.
var _payout:=0.
var _push:=Vector3.ZERO
var _push_left:=0.
var _side:=1.
var _tuck_left:=-1.
var _tuck:=0.

func _floor_gap(a) -> float:
	if a.is_on_floor():return 0.
	var floor_hit:Dictionary=a.arena.ray(a.position+Vector3.UP*.18,a.position+Vector3.DOWN*30.)
	return clampf(a.position.y-floor_hit.position.y,0.,30.) if floor_hit else 30.

func fire(a):
	caught=false
	tension=0.
	slack=0.
	acceleration=Vector3.ZERO
	clearance=_floor_gap(a)
	support=(a.anchor-a.position-CHEST).normalized()
	a.swing=.00001
	a.rope_length=a.anchor.distance_to(a.position+CHEST)
	flight_time=clampf(a.rope_length/T.TIP_SPEED,T.TIP_MIN_SECONDS,T.TIP_MAX_SECONDS)

func tip(a,hand:Vector3)->Vector3:
	return hand.lerp(a.anchor,minf(a.swing/flight_time,1.)) if flight_time>0. else a.anchor

func _catch(a):
	caught=true
	var offset:Vector3=a.anchor-a.position-CHEST
	var approach:Vector3=a.flat(offset)
	var span:=approach.length()
	approach=approach.normalized()
	var across:=approach.cross(Vector3.UP)
	var lateral:float=a.velocity.dot(across)
	var steer:float=a.walk.dot(across)
	var preferred:float=steer if absf(steer)>.19 else lateral if absf(lateral)>.65 else a.facing.dot(across)
	_side=1. if preferred>0. else -1.
	_line=maxf(T.MIN_LINE,offset.length())
	_push_left=T.PUSH_TIME
	_tuck_left=-1.
	# A ground start is a jump with a brief push off the back foot.
	# At speed the shot leaves both forward and lateral momentum intact.
	var grounded:bool=a.is_on_floor()
	var outward:float=-a.velocity.dot(support)
	_payout=minf(T.MAX_PAYOUT,outward*outward/(2.*T.CATCH_BRAKE)*1.2) if not grounded and outward>5. else 0.
	var start:float=clampf((span-4.)/17.,0.,1.)
	var forward:float=a.velocity.dot(approach)
	var speed:float=a.flat(a.velocity).length()
	var push:=maxf(0.,lerpf(8.,T.TAKEOFF_FORWARD,start)-maxf(forward,speed*.70))
	if grounded:
		a.velocity.y=lerpf(8.,T.TAKEOFF_UP,start)
		a.fx.dust(a.position,a.velocity,"jump")
	else:
		push*=1.-smoothstep(6.,14.,speed)
	# An off-center start leaves room to clear a pole. Never reverse a
	# meaningful sideways velocity in order to add this assistance.
	var pass_by:=maxf(0.,2.65-absf(lateral))*_side
	_push=approach*push+across*pass_by
	if grounded:
		a.velocity+=_push*.46
		_push*=.54
	elif a.velocity.y>0. and clearance<3.4:
		# A short running jump can still use the takeoff push. It fades
		# out before a rooftop drop or a fast airborne catch.
		var lift:=lerpf(7.,12.,start)
		_push.y=maxf(0.,lift-a.velocity.y)*(1.-smoothstep(8.,16.,speed))
	a.fx.power(a,0)

func _bank(a,v:Vector3,dt:float)->Vector3:
	# Read the surface at body height. Steer into a glancing approach
	# before move_and_slide can erase the whole head-on velocity.
	var horizontal:=Vector3(v.x,0.,v.z)
	var speed:=horizontal.length()
	if speed<4.:return v
	var at:Vector3=a.position+Vector3.UP*.85
	var look:=horizontal/speed
	var probe:=minf(T.BANK_DISTANCE,speed*.405)
	var fall:=maxf(-clearance,minf(0.,v.y*probe/speed))
	var forward:=look*probe+Vector3.UP*fall
	var side:=look.cross(Vector3.UP)
	var hit:Dictionary={}
	for width in [0.,-.48,.48]:
		var offset:Vector3=side*width
		var test:Dictionary=a.arena.ray(at+offset,at+offset+forward)
		if test and absf(test.normal.y)<.4:
			hit=test
			break
	if not hit:return v
	var obstacle:CollisionObject3D=hit.collider
	var collider:=obstacle.shape_owner_get_owner(obstacle.shape_find_owner(hit.shape)) as CollisionShape3D
	if collider and collider.shape is BoxShape3D:
		var size:Vector3=collider.shape.size
		var radius:=maxf(size.x,size.z)*.5
		if radius<.88:
			# Aim for the nearest clear side of a pole, not for the tangent
			# to the face of its (often square) navigation proxy.
			var center:=collider.global_position-at
			var off:=center.dot(side)
			var pass_by:float=-signf(off) if absf(off)>.08 else _side
			var angle:=atan2(maxf(0.,radius+.85-absf(off)),maxf(.35,center.dot(look)))
			return horizontal.rotated(Vector3.UP,-pass_by*minf(angle,T.BANK_RATE*dt))+Vector3.UP*v.y
	var wall:Vector3=hit.normal
	var tangent:=Vector3.UP.cross(wall).normalized()
	var steer:float=a.walk.dot(tangent)
	var sign_side:float=signf(look.dot(tangent))
	if absf(steer)>.24:sign_side=signf(steer)
	elif absf(look.dot(tangent))<.14:sign_side=_side
	var along:=tangent*sign_side
	var gap:float=at.distance_to(hit.position)
	var strength:=lerpf(1.7,.8,clampf(gap/probe,0.,1.))
	var angle:=clampf(look.signed_angle_to(along,Vector3.UP),-T.BANK_RATE*dt*strength,T.BANK_RATE*dt*strength)
	return horizontal.rotated(Vector3.UP,angle)+Vector3.UP*v.y

func _steer(v:Vector3,dir:Vector3,dt:float,flying:bool)->Vector3:
	var flat:=Vector3(v.x,0.,v.z)
	# A long idle hold can settle to denormal horizontal velocities.
	# At rest there is no heading, so all input starts a new turn.
	var heading:=flat.normalized() if flat.length_squared()>1e-8 else Vector3.ZERO
	var turn:=dir.slide(heading) if heading.is_normalized() else dir
	# Turns redirect more than they accelerate. At the speed limit the
	# stick can still brake or steer even when it can't add more energy.
	var drive:=dir-turn
	if drive.dot(heading)>0.:drive*=1.-smoothstep(18.,T.SPEED_LIMIT,flat.length())
	var thrust:=turn*(T.AIR_CONTROL if flying else T.TURN)+drive*(T.AIR_CONTROL*.55 if flying else T.PUMP)
	if not flying and support.is_normalized():thrust=thrust.lerp(thrust.slide(support),smoothstep(.34,.9,tension))
	return v+thrust*dt

func _rise(a,v:Vector3,dt:float)->Vector3:
	# If the web is far off to one side, a pure conical pendulum would
	# spin in a flat circle at kerb height. On a fast, low pass tilt its
	# plane upward, like a tuck: rotate, without adding kinetic energy.
	var speed:=v.length()
	if speed<8. or _tuck_left==0. or not support.is_normalized():return v
	var along:=v.dot(support)
	var lift:=Vector3.UP.slide(support).normalized()
	if lift.is_zero_approx():return v
	var arc:=v-along*support
	if _tuck_left<0.:
		var horizontal:=Vector3(v.x,0.,v.z)
		var eta:float=horizontal.dot(a.anchor-a.position)/maxf(1.,horizontal.length_squared())
		if eta>.13 or eta<-.19 or clearance>5. or support.y<0. or support.y>.82 or v.y>2.:return v
		var across:=absf(arc.dot(support.cross(lift)))
		_tuck=T.TURN_UP*smoothstep(.37,.82,across/speed)*smoothstep(8.,17.,speed)
		_tuck_left=T.TUCK_TIME
	if arc.length_squared()<.01:return v
	var phase:=smoothstep(0.,T.TUCK_TIME,_tuck_left)
	_tuck_left=maxf(0.,_tuck_left-dt)
	var turn:=_tuck*(phase-smoothstep(0.,T.TUCK_TIME,_tuck_left))
	return arc.normalized().slerp(lift,minf(1.,turn/maxf(.01,arc.angle_to(lift))))*arc.length()+support*along

func coast(a,dt:float):
	clearance=_floor_gap(a)
	tension=0.
	var v:=_steer(a.velocity,a.walk,dt,true)
	var drift:Vector3=(a.flat(v)*exp(-T.AIR_DRAG*dt)).limit_length(T.SPEED_LIMIT)
	a.velocity=drift+Vector3.UP*(v.y-GRAVITY*dt)

func _underpass(a,v:Vector3,dt:float)->Vector3:
	# Estimate time until the nearest pass. With a low anchor the natural
	# circle may cut through the road. Ease out of the dive over the whole
	# approach and turn the lost fall speed into motion along the street.
	var horizontal:=Vector3(v.x,0.,v.z)
	var into:Vector3=a.anchor-a.position
	var time:=clampf(into.dot(horizontal)/maxf(36.,horizontal.length_squared()),.10,1.55)
	var gap:=clearance
	if v.y<0. and horizontal.length_squared()>25.:
		# A descending approach sees the eave before the feet are over it.
		# Keep enough space to pass over a low lip, not to scale a wall.
		var next:Vector3=a.position+horizontal*T.LEDGE_LOOKAHEAD
		var lip:Dictionary=a.arena.ray(next+Vector3.UP*.75,next+Vector3.DOWN*(T.CLEARANCE-v.y*T.LEDGE_LOOKAHEAD+1.))
		if lip and lip.normal.y>.58:
			gap=minf(gap,a.position.y-lip.position.y)
	var room:=maxf(0.,gap-T.CLEARANCE)
	var allowed:=minf(sqrt(2.*T.CUSHION*room),2.25*room/time)
	var low:=maxf(-allowed,(T.CLEARANCE-gap)*4.)
	if v.y>=low:return v
	var y:=move_toward(v.y,low,(T.CUSHION+GRAVITY)*dt)
	# A last-moment grab may leave too little space for a full cushion.
	# Redirect the dive as the line catches, without adding upward speed
	# or moving the body outside collision handling.
	if clearance<T.CLEARANCE and y<0.:
		y=maxf(y,-sqrt(2.*T.CUSHION*maxf(0.,clearance-T.SKIM_CLEARANCE)))
	var energy:=maxf(0.,v.y*v.y-y*y)
	if horizontal.length_squared()>4.:
		horizontal=horizontal.normalized()*sqrt(horizontal.length_squared()+energy*.91)
	return horizontal+Vector3.UP*y

func step(a,dt:float):
	a.swing+=dt
	clearance=_floor_gap(a)
	var radial:Vector3=a.position+CHEST-a.anchor
	support=-radial.normalized()
	if a.swing<flight_time:
		if not a.is_on_floor():a.velocity.y-=GRAVITY*dt
		return
	if not caught:_catch(a)
	var before:Vector3=a.velocity
	var v:=_steer(before,a.walk,dt,false)
	if _push_left>0.:
		var phase:=_push_left/T.PUSH_TIME
		_push_left=maxf(0.,_push_left-dt)
		v+=_push*(phase*phase-pow(_push_left/T.PUSH_TIME,2.))
	v.y-=GRAVITY*dt
	v*=exp(-T.DRAG*dt)
	v=_bank(a,v,dt)
	var falling:=v.y
	v=_underpass(a,v,dt)
	v=_rise(a,v,dt)
	var floor_load:=(v.y-falling)/dt
	v=v.limit_length(T.SPEED_LIMIT)
	# Passive take-up leaves a little play. A hand moving toward the point
	# can never be accelerated by the rope. When it goes taut, remove only
	# the outward component needed to keep the next step inside the sphere.
	var radius:=radial.length()
	_line=maxf(T.MIN_LINE,minf(_line,radius+.09))
	var next:Vector3=radial+(v+a.shove)*dt
	var stretch:=maxf(0.,next.length()-maxf(_line,radius))
	# A catch behind the player pays out a short length against a brake.
	# This spends outward energy over several ticks. No spring stores it,
	# and the first inward step ends the allowance for this attachment.
	if _payout>0.:
		var paid:=clampf(stretch-T.CATCH_BRAKE*dt*dt,0.,_payout)
		_line+=paid
		stretch-=paid
		_payout=(_payout-paid) if paid>0. else 0.
	var load:=stretch/(dt*dt)
	if stretch>0.:
		v-=next.normalized()*(stretch/dt)
	slack=maxf(0.,_line-radius)
	a.rope_length=maxf(_line,radius)
	tension=lerpf(tension,clampf((load+floor_load*.62)/(GRAVITY*2.35),0.,1.),1.-exp(-dt*24.))
	acceleration=acceleration.lerp(((v-before)/dt).limit_length(110.),1.-exp(-dt*19.))
	a.velocity=v
