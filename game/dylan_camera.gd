extends RefCounted
## The camera keeps the player's yaw and pitch as its reference. Movement
## adjusts framing and distance, never the aim direction toward a target.
const SPEED_LOW:=6.
const SPEED_HIGH:=26.
const WIDE_FOV:=66.
const RECOVERY:=4.8
const RISE:=7.8
const MAX_OFFSET:=.61
const SHOULDER:=.17
var speed:=0.
var travel:=0.
var drift:=Vector3.ZERO
var hit:=0.
var boom:=0.
var close_up:=0.
var headroom:=0.

func reset():
	speed=0.
	travel=0.
	drift=Vector3.ZERO
	hit=0.
	boom=0.
	close_up=0.
	headroom=0.

func step(p,dt:float,right:Vector3):
	var closing:bool=p.duel.active or p.duel.uppercut>0. or p.duel.pursuit>0.
	# Give both bodies and the rising health bar room above the fist.
	# Translate the shoulder, so the camera still points where it was aimed.
	var launch:bool=p.duel.pursuit>0. or (p.landing and p.duel._follow_up)
	var lift:=smoothstep(.05,.38,p.duel.PURSUIT-p.duel.pursuit) if launch else 0.
	headroom=lerpf(headroom,lift,1.-exp(-dt*(10. if launch else 6.)))
	close_up=lerpf(close_up,1. if closing else 0.,1.-exp(-dt*(8. if closing else 5.)))
	var moving:bool=p.swing>0. or p.web_coast or p.duel.active or p.landing
	var goal:=smoothstep(SPEED_LOW,SPEED_HIGH,p.velocity.length()) if moving else 0.
	if p.duel.active:goal*=.73
	var rate:=RISE if goal>speed else RECOVERY
	var blend:=1.-exp(-dt*rate)
	speed=lerpf(speed,goal,blend)
	travel=lerpf(travel,1. if moving else 0.,1.-exp(-dt*6.))
	var lead:Vector3=(right*p.velocity.dot(right)*.029+Vector3.UP*p.velocity.y*.017).limit_length(MAX_OFFSET)
	drift=drift.lerp(lead*goal,1.-exp(-dt*5.8))
	hit=move_toward(hit,0.,dt*1.05)

func shorten(g,pivot:Vector3,end:Vector3,right:Vector3,dt:float)->Vector3:
	# Keep the near plane away from a corner when only one side clips.
	# Retract at once and damp the extension after clearing the wall.
	var path:=end-pivot
	var distance:=path.length()
	if distance<.01:return end
	var safe:=distance
	for side in [0.,-SHOULDER,SHOULDER]:
		var obstacle:Dictionary=g.ray(pivot,end+right*side)
		if obstacle:
			safe=minf(safe,maxf(.08,pivot.distance_to(obstacle.position)-.24))
	if dt<=0. or boom<=0. or travel<.015:boom=safe
	else:boom=minf(safe,lerpf(boom,safe,1.-exp(-dt*13.)))
	return pivot+path*(boom/distance)
