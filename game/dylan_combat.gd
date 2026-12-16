extends RefCounted
## Dylan J's two directed combat moves. Only the combat grapple pursues a
## moving point. Movement here supplies velocity to the normal capsule sweep.
const MOVES:=preload("res://melee.gd")

# Distances in metres, times in simulation seconds. The camera projects the
# lock window as a fraction of screen height, independent of pixel density.
const RANGE:=26.
const NEAR:=1.72
const AIM:=.056
const STICKY:=.013
const COOLDOWN:=2.
const GRAPPLE_LIMIT:=1.32
const TOP_SPEED:=37.
const TRACK_SPEED:=8.9
const ACCEL:=202.
const BRAKE:=161.
const STANDOFF:=1.32
const BUFFER:=.26
const ZIP_PAIR_BUFFER:=.46

const CUT_DURATION:=.46
const LEG_COOLDOWN:=12.
const CUT_HIT:=11./60.
const CUT_CANCEL:=.28
const CUT_DISTANCE:=.99
const CUT_REACH:=1.65
const CUT_CONE:=PI*.21
const LIFT:=14.25
const LAUNCH_POSE:=.46
const PURSUIT:=1.65
const CHASE_JUMP:=12.75
const BONUS_DAMAGE:=.55
const DROP_PREP:=.11
const DROP_POSE:=.26
const DROP_ACCEL:=91.
const DROP_MAX:=31.

var active:=false
var target
var age:=0.
var flight:=0.
var cooldown:=0.
var direction:=Vector3.FORWARD
var queued_leg:=0.
var uppercut:=0.
var stomp_age:=0.
var launched:=0.
var pursuit:=0.
var _locked
var _strike_target
var _pursued
var _dash_cut:=false
var _attack:=0.
var _jump:=0.
var _stalled:=0.
var _arrived:=0.
var _follow_up:=false

func reset():
	active=false
	target=null
	age=0.
	flight=0.
	cooldown=0.
	queued_leg=0.
	uppercut=0.
	stomp_age=0.
	launched=0.
	pursuit=0.
	_locked=null
	_strike_target=null
	_pursued=null
	_dash_cut=false
	_attack=0.
	_jump=0.
	_arrived=0.
	_follow_up=false

func interrupt(a):
	if active:_finish(a,false)
	if uppercut>0. or a.landing:
		a.landing=false
		a.casting=0.
		uppercut=0.
		stomp_age=0.
		_follow_up=false
	queued_leg=0.
	_attack=0.
	_jump=0.
	_arrived=0.
	_strike_target=null

func point(b)->Vector3:
	return b.position+Vector3.UP*((b.bar_height-.32)*.61)

func tip(a,hand:Vector3)->Vector3:
	return hand.lerp(point(target),minf(1.,age/flight)) if is_instance_valid(target) else hand

func _ready(a)->bool:
	return a.kind==0 and cooldown<=0. and not active and not a.gear.flight.on and not a.landing and a.ready_to_act()

func _opponent(a,b)->bool:
	return is_instance_valid(b) and b.visible and b.summon_type=="" and a.can_hit(b)

func _clear(a,b)->bool:
	return a.arena.ray(a.position+Vector3.UP*1.3,point(b)).is_empty()

func _rank(a,b,release:bool,best:=INF)->float:
	if not _opponent(a,b):return INF
	var delta:Vector3=b.position-a.position
	var distance:=delta.length()
	if distance<NEAR or (release and distance>RANGE*a.gear.reach()):return INF
	var cam:Camera3D=a.arena.aim_camera(a)
	var at:=point(b)
	if cam.is_position_behind(at) or -cam.global_basis.z.dot(delta)<.15*distance:return INF
	var center:=cam.get_viewport().get_visible_rect().size*.5
	var gap:=cam.unproject_position(at)-center
	# Account for the projected torso and shoulder-camera offset. A direct
	# crosshair hit on another body can break the previous soft lock.
	var reach:=cam.unproject_position(at+Vector3.UP*.58).distance_to(gap+center)
	gap.y=signf(gap.y)*maxf(0.,absf(gap.y)-reach*.8)
	var fraction:=gap.length()/(2.*center.y)
	var tolerance:=AIM+minf(.057,reach*.56/center.y)+(STICKY if _locked==b else 0.)
	if fraction>tolerance*(1.48 if release else 1.):return INF
	# Sight tests cost more than ranking. Only trace a rival who would
	# replace the current, already visible leader.
	var score:=fraction+.00072*distance-(STICKY*.55 if _locked==b else 0.)
	if score>=best or not _clear(a,b) or a.arena.ray(cam.global_position,at):return INF
	return score

func acquire(a):
	if not _ready(a):
		_locked=null
		return null
	var best=null
	var score:=INF
	var origin:Vector3=a.position
	var reach:float=RANGE*a.gear.reach()
	var limit:=reach*reach
	for b in a.arena.fighters:
		if not is_instance_valid(b) or origin.distance_squared_to(b.position)>limit:continue
		var rank:=_rank(a,b,false,score)
		if rank<score:
			score=rank
			best=b
	_locked=best
	return best

func begin(a,b)->bool:
	# Keep the opponent chosen on press. Revalidate it on release, without
	# silently redirecting a missed shot to somebody else in the group.
	if not _ready(a) or not is_finite(_rank(a,b,true)):return false
	a._clear_weave()
	a.web_coast=false
	a.web_chain=false
	a.dash_buffer=0.
	a.mantle.buffered=0.
	a.hit_cool=0.
	a.casting=GRAPPLE_LIMIT
	a.model.skill=0
	a.stats.casts+=1
	active=true
	target=b
	cooldown=COOLDOWN
	age=0.
	flight=clampf(a.position.distance_to(b.position)/217.,.05,.10)
	queued_leg=0.
	_attack=0.
	_stalled=0.
	_arrived=0.
	direction=a.flat(b.position-a.position).normalized()
	if direction.is_zero_approx():direction=a.facing
	a.fx.duel_event(a,"shot",a.model.hand_global())
	return true

func _finish(a,success:bool):
	active=false
	a.casting=0.
	a.release_line()
	if success:
		# Kill just the powered closing speed. Keep the target's lateral
		# speed on a crossing approach so the first punch stays in range.
		a.velocity=a.flat(target.velocity).limit_length(TRACK_SPEED)
		if not a.is_on_floor():a.velocity.y=clampf(target.velocity.y,-5.,5.)
		a.facing=direction
		_strike_target=target
		_arrived=.15
		a.fx.duel_event(a,"arrive",point(target))
	else:
		a.velocity=a.velocity.limit_length(12.)
		queued_leg=0.
		_attack=0.
		a.fx.duel_event(a,"cancel",a.position+Vector3.UP)
	target=null
	_locked=null
	if success:_follow(a)

func _follow(a):
	if a.stun>0. or a.item_busy():return
	if queued_leg>0.:
		# A punch, then Leg Day during the final approach, is an ordered
		# pair. Let the normal contact window weave the buffered uppercut.
		queued_leg=0.
		if _attack>0.:
			_attack=0.
			a.strike()
		if a._power_ready(1):a.cast(1)
	elif _attack>0.:
		_attack=0.
		a.strike()

func grapple_motion(a,dt:float):
	var previous:=age
	age+=dt
	if not _opponent(a,target) or age>=GRAPPLE_LIMIT or a.position.distance_to(target.position)>RANGE*a.gear.reach() or not _clear(a,target):
		_finish(a,false)
		return
	var gap:Vector3=target.position-a.position
	var side:Vector3=a.flat(gap)
	if side.length()>.35:direction=side.normalized()
	a.facing=direction
	# The destination is at arm's length on this side of the rival. Track
	# their feet as well as their torso when descending from a high web.
	var goal:=gap-direction*STANDOFF
	# On a level street the capsules can settle at slightly different
	# heights. Chasing that sub-millimetre rise breaks floor contact
	# for a frame, just as a buffered grounded follow-up is evaluated.
	if a.is_on_floor() and target.is_on_floor() and absf(goal.y)<.005:
		goal.y=0.
	var length:=goal.length()
	if age<flight:
		if not a.is_on_floor():a.velocity.y-=23.*dt
	else:
		if previous<flight:a.fx.duel_event(a,"connect",point(target))
		var speed:=minf(TOP_SPEED,sqrt(2.*BRAKE*length))
		# Brake relative to the moving rival. Braking in world space
		# stalls behind a runner just until a buffered punch expires.
		var lead:Vector3=a.flat(target.velocity).limit_length(TRACK_SPEED)
		var desired:Vector3=(goal.normalized()*speed+lead).limit_length(TOP_SPEED)
		a.velocity=a.velocity.move_toward(desired,ACCEL*dt)
	# Cap the last step even at low physics rates or high incoming speed.
	# The capsule still goes through move_and_slide and will stop at walls.
	if a.velocity.dot(goal)>0.:a.velocity=a.velocity.limit_length(length/dt)
	if side.length()>STANDOFF:
		var inward:float=a.velocity.dot(direction)
		a.velocity-=direction*maxf(0.,inward-(side.length()-STANDOFF)/dt)

func after_move(a,dt:float):
	var gap:Vector3=target.position-a.position
	var distance:float=a.flat(gap).length()
	if age>=flight and distance>=.95 and distance<=STANDOFF+.11 and absf(gap.y)<=.29:
		_finish(a,true)
		return
	# A waist-high obstacle can block the capsule while the strand is clear.
	if age>flight and a.is_on_wall() and a.get_position_delta().length()<dt*3.:
		_stalled+=dt
		if _stalled>.065:_finish(a,false)
	else:_stalled=0.

func buffer_leg(a):
	if a._power_ready(1,BUFFER):
		# An explicit two-button route can be entered earlier in the zip.
		# An isolated press still expires quickly on a long grapple.
		queued_leg=ZIP_PAIR_BUFFER if _attack>0. else BUFFER
		if _attack>0.:_attack=queued_leg

func buffer_melee():
	if _attack>0. and queued_leg>0.:return
	_attack=BUFFER
	queued_leg=0.

func buffer_jump():
	_jump=BUFFER

func standing(a)->bool:
	# is_on_floor describes the last move. Jump and Leg Day can arrive in
	# one tick, before the next sweep has observed takeoff.
	if a.velocity.y>1.:return false
	if a.is_on_floor():return true
	if _arrived<=0.:return false
	var hit:Dictionary=a.arena.ray(a.position+Vector3.UP*.12,a.position+Vector3.DOWN*.33)
	return hit and hit.normal.y>=cos(a.floor_max_angle)

func can_stomp(a)->bool:
	return pursuit>0. and not standing(a)

func in_bot_range(a,b)->bool:
	if not a.can_hit(b):return false
	var gap:Vector3=b.position-a.position
	var distance:float=a.flat(gap).length()
	if standing(a):
		if gap.y<-.8 or gap.y>1.45 or distance>CUT_REACH*a.gear.reach()+MOVES.BODY_RADIUS:return false
	elif gap.y>.8 or distance>a.power(1,"Slam radius")*a.gear.reach()*.8:return false
	return a.arena.sees(a,b)

func jump_speed()->float:
	return CHASE_JUMP if pursuit>PURSUIT-.60 else 8.4

func leg(a,follow_up:bool):
	a.web_coast=false
	a.web_chain=false
	_follow_up=follow_up
	pursuit=0.
	if not follow_up and standing(a):
		uppercut=CUT_DURATION
		a.casting=uppercut
		direction=a.facing
		_dash_cut=_arrived>0. and _opponent(a,_strike_target)
		if not _dash_cut:
			_strike_target=a.find_focus(CUT_REACH*a.gear.reach()+.46,"arc")
		_track(a)
		a.fx.duel_event(a,"windup",a.position+direction+Vector3.UP)
		return
	a.landing=true
	stomp_age=0.
	a.velocity=a.flat(a.velocity).limit_length(10.)+Vector3.UP*clampf(a.velocity.y,-1.5,3.6)
	a.fx.duel_event(a,"drop",a.position)

func _track(a):
	if not _opponent(a,_strike_target):return
	var toward:Vector3=a.flat(_strike_target.position-a.position).normalized()
	if toward.dot(direction)>.60:direction=toward

func cut_motion(a,dt:float):
	var desired:Vector3=a.walk*2.8
	if uppercut>CUT_DURATION-CUT_HIT and _opponent(a,_strike_target):
		var delta:Vector3=a.flat(_strike_target.position-a.position)
		# Drive through the legs into contact without passing through the
		# receiver. A successful dash pays for only the last short step.
		var speed:=clampf((delta.length()-CUT_DISTANCE)*15.,0.,6.)
		# Carry the dash's side velocity over the planting step. Matching
		# a runner keeps the fist connected, but a dodge can still escape.
		var track:Vector3=a.flat(_strike_target.velocity).limit_length(TRACK_SPEED if _dash_cut else 3.5)
		desired=track+direction*speed+desired.slide(direction)*.55
	var v:Vector3=a.flat(a.velocity).move_toward(desired,dt*76.)
	a.velocity=v+Vector3.UP*(a.velocity.y-dt*23. if not a.is_on_floor() else 0.)

func _contact(a):
	var best=null
	var score:=INF
	for b in a.arena.fighters:
		if not a.can_hit(b):continue
		var delta:Vector3=b.position-a.position
		if delta.y<-.8 or delta.y>1.45:continue
		var side:Vector3=a.flat(delta)
		if not MOVES.overlaps(side,direction,"arc",CUT_REACH*a.gear.reach(),0.,CUT_CONE):continue
		var rank:=side.length()-side.normalized().dot(direction)-(.65 if b==_strike_target else 0.)
		if rank<score and a.arena.sees(a,b):
			score=rank
			best=b
	if not best:return
	var before:float=best.combat_hp()
	var guarded:bool=best.guarding(a.position)
	best.take(a,a.power(1,"Damage"),2.9,false,null,a.CHAIN.POWER,LAUNCH_POSE)
	if best.combat_hp()>=before or (guarded and best.guard):return
	a.fx.duel_event(a,"launch",best.position+Vector3.UP*1.25)
	a.velocity=a.velocity.limit_length(2.6)
	if a.human:a.impact_pause=.034
	if not best.alive:return
	best.duel.interrupt(best)
	if best.swing>0.:best.release_web()
	if best.gear.flight.on:best.gear.flight._stop(true)
	if best.hitting>0. or best._follow_left>0.:best.cancel_chain()
	best.mantle.reset()
	best.casting=0.
	best.duel.launched=LAUNCH_POSE
	if best.hit_chain.left>0.:best.hit_chain.airborne=true
	elif best.hit_chain.escape<=0.:best.stun=maxf(best.stun,LAUNCH_POSE)
	best.velocity=best.flat(best.velocity).limit_length(2.)+Vector3.UP*LIFT
	best.impact_pause=a.impact_pause
	if a.human and not a.arena.autoplay:
		pursuit=PURSUIT
		_pursued=best

func drop_motion(a,dt:float):
	stomp_age+=dt
	a.casting=maxf(.04,a.casting)
	var horizontal:Vector3=a.flat(a.velocity).move_toward(a.walk*4.,dt*29.)
	var vy:float=a.velocity.y
	if stomp_age<=DROP_PREP:vy=move_toward(vy,0.,dt*22.)
	else:vy=maxf(-DROP_MAX,vy-DROP_ACCEL*dt)
	a.velocity=horizontal+Vector3.UP*vy

func impact(a):
	a.casting=0.
	a.landing=false
	a.model.land_slam()
	if a._follow_left>0.:a._slam_recovery=a.SLAM_RECOVERY
	a.wave(a.power(1,"Slam radius"),a.power(1,"Damage")*(BONUS_DAMAGE if _follow_up else 1.),11.,null,0.,true)
	if _follow_up and _opponent(a,_pursued):a.waves.back()["pursued"]=_pursued
	_pursued=null
	a.fx.duel_event(a,"slam",a.position)
	_follow_up=false

func step(a,dt:float):
	launched=maxf(0.,launched-dt)
	if a.kind!=0:return
	cooldown=maxf(0.,cooldown-dt)
	pursuit=maxf(0.,pursuit-dt)
	_arrived=maxf(0.,_arrived-dt)
	queued_leg=maxf(0.,queued_leg-dt)
	_attack=maxf(0.,_attack-dt)
	_jump=maxf(0.,_jump-dt)
	if a.gear.frozen>0. or a.stun>.25:
		interrupt(a)
		return
	if _arrived>0. and _attack+queued_leg>0.:_follow(a)
	if uppercut<=0.:return
	var before:=CUT_DURATION-uppercut
	uppercut=maxf(0.,uppercut-dt)
	var elapsed:=CUT_DURATION-uppercut
	# Use one tolerant threshold for both edges so the contact lands on
	# its authored frame and cannot be repeated on the next tick.
	if before<CUT_HIT-.000001:
		_track(a)
		if elapsed>=CUT_HIT-.000001:_contact(a)
	if elapsed>=CUT_CANCEL and (_jump>0. or _attack>0.):
		uppercut=0.
		a.casting=0.
		if _jump>0.:
			_jump=0.
			a.jump()
		if _attack>0.:_follow(a)
