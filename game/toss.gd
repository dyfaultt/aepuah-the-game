extends RefCounted
# Swept projectile used by Dylan J's finisher. Reset and pause use the same
# clock as the fighter. There is no delayed damage scheduled after a retry.
var node:Node3D
var origin:Vector3
var release:Vector3
var direction:Vector3
var across:Vector3
var reach:float
var width:float
var damage:float
var distance:=0.
var age:=0.
var crossed:=[]
var connected:=false
const MOVES=preload("res://melee.gd")

func launch(a):
	if not is_instance_valid(node):node=a.model.make_barbell(a.fx.props)
	node.transform=Transform3D.IDENTITY
	node.show()
	crossed.clear()
	distance=0.
	age=0.
	connected=false
	origin=a.position
	release=a.model.barbell_origin()
	direction=a.attack_dir
	across=direction.cross(Vector3.UP)
	reach=a.attack_range
	width=a.attack_width
	damage=a.attack_damage
	node.position=release
	node.rotation.y=atan2(-direction.x,-direction.z)
	a.fx.burst(release,a.fx.GOLD,10)

func finish(a):
	if is_instance_valid(node):
		a.fx.burst(node.position,a.color,14)
		node.hide()

static func arc_height(from_y:float,release_y:float,ratio:float)->float:
	return lerpf(release_y,MOVES.toss_end(from_y),ratio)+sin(PI*ratio)*MOVES.TOSS_ARC

static func drop_limit(from_y:float)->float:
	return MOVES.AIR_DOWN+.5 if from_y>.3 else MOVES.FLOOR_DOWN

static func sample_arc(at:Vector3,launch_at:Vector3,forward:Vector3,side:Vector3,d:float,ratio:float)->Vector3:
	var point:=at+forward*d
	point.y=arc_height(at.y,launch_at.y,ratio)
	return point+side*(launch_at-at).dot(side)*(1.-ratio)

# A high cast can cross a roof before reaching a ground-level rival.
# Only run this sweep for an actual candidate inside the finisher lane.
static func crossing_height(a,flat:Vector3,forward:Vector3,area:MOVES.Footprint)->float:
	var at:Vector3=a.position
	var launch_at:Vector3=a.model.barbell_origin()
	var old:=launch_at
	var start:=clampf((launch_at-at).dot(forward),0.,1.)
	var step:=1./(Engine.physics_ticks_per_second*MOVES.FLIGHT)
	var side:=forward.cross(Vector3.UP)
	for i in ceili(1./step):
		var ratio:=minf(1.,(i+1)*step)
		var d:=lerpf(start,area.reach,ratio)
		var here:=sample_arc(at,launch_at,forward,side,d,ratio)
		var wall=a.arena.ray(old,here)
		if wall:
			here=wall.position
			d=(here-at).dot(forward)
		if MOVES.overlaps(flat,forward,"line",d,area.width,0.):return here.y
		if wall:break
		old=here
	return INF

func advance(a,dt:float)->bool:
	var old=node.position
	var prior=distance
	age+=dt
	var ratio=clampf(age/MOVES.FLIGHT,0.,1.)
	var start=clampf((release-origin).dot(direction),0.,1.)
	distance=lerpf(start,reach,ratio)
	var here=sample_arc(origin,release,direction,across,distance,ratio)
	# Stop at real scenery. Rivals in the same lane can each be struck once.
	var hit=a.arena.ray(old,here)
	if hit:
		here=hit.position
		distance=(here-origin).dot(direction)
	node.position=here
	node.rotate_object_local(Vector3.RIGHT,dt*15.)
	for side in [-1.,1.]:
		var off=across*.88*side
		a.fx.limb_trail(old+off,here+off,a.fx.GOLD)
	for target in a.arena.fighters:
		if not a.can_hit(target) or target.number in crossed:continue
		var h=a.flat(target.position-origin)
		var ahead=h.dot(direction)
		if not MOVES.overlaps(h-direction*prior,direction,"line",maxf(0.,distance-prior),width,0.):continue
		crossed.append(target.number)
		# A throw released from a jump sweeps down into the marked lane.
		var dy=target.position.y+MOVES.TOSS_CENTER-here.y
		if dy>MOVES.UP or dy<-drop_limit(origin.y):continue
		if not a.arena.ray(origin+Vector3.UP,target.position+Vector3.UP).is_empty():continue
		var hp=target.combat_hp()
		target.take(a,damage,13.,false,origin,a.CHAIN.FINISH)
		if a.parry_time>0.:return true
		if hp>target.combat_hp() and not connected:
			connected=true
			a.confirm_hit()
	return not hit.is_empty() or ratio>=1.
