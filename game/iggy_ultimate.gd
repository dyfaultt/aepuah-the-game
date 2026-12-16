extends RefCounted
## One cast changes hands at touchdown. Iggy is free to fight again while
## the captured rival's own physics ticks drive the funnel and flight.
const HEELS=preload("res://style_iggy.gd")
const FUNNEL=preload("res://iggy_tornado.gd")
const SPIN:=1.45
const DURATION:=HEELS.LAND+SPIN
const WIND:=Color("65eaff")
var caster
var target
var clicks:=0
var start_y:float
var jump_height:=1.55
var damage:float
var age:=0.
var center:Vector3
var entry:Vector3
var yaw:float
var funnel
var launch:Vector3
var landing:Vector3
var flight_time:float
var peak:float
var direct:=1.

func _init(a,b):
	caster=a
	target=b
	damage=a.power(2,"Landing damage")
	start_y=a.position.y
	# Reserve headroom before takeoff. Even a shortened jump keeps all
	# three contacts in the air under a low ceiling.
	var ceiling:=KinematicCollision3D.new()
	if a.test_move(a.global_transform,Vector3.UP*jump_height,ceiling):
		jump_height=maxf(0.,ceiling.get_travel().y-.01)
	a.pickup_time=0.
	a.model.position.y=0.
	if b.human:a.arena.announce("TWISTER!   DODGE ON LANDING",HEELS.LAND)

func jump(dt:float):
	var t:float=caster.ult_age
	if t>=HEELS.TAKEOFF and t-dt<HEELS.TAKEOFF:
		caster.fx.dust(caster.position,Vector3.ZERO,"jump")
		if caster.human:caster.fx.audio("jump",-8)
	var u:=clampf((t-HEELS.TAKEOFF)/(HEELS.LAND-HEELS.TAKEOFF),0.,1.)
	var y:=start_y+4.*jump_height*u*(1.-u)
	caster.velocity=Vector3.UP*((y-caster.position.y)/dt)
	if t>=HEELS.LAND-.00001:
		caster.velocity.y=minf(-6.,caster.velocity.y-.04/dt)
		# A midair activation can start above a roof or the street.
		caster.casting=maxf(caster.casting,.05)
	caster.shove=Vector3.ZERO

func after_pose():
	var t:float=caster.ult_age
	while clicks<HEELS.CLICKS.size() and t+.00001>=HEELS.CLICKS[clicks]:
		var at:Vector3=caster.model.heel_contact()
		caster.fx.action_fx.heel_click(at,caster.basis.x,clicks)
		if caster.human or target.human:caster.fx.audio("heel_click",-2.,1.+clicks*.08)
		clicks+=1
	# The street clamp can land Iggy before Godot registers floor contact.
	# Sync the floor flag on the pickup frame, after the last heel click.
	if t<HEELS.LAND-.00001 or (not caster.is_on_floor() and caster.position.y>.004):return
	if not caster.is_on_floor():caster.apply_floor_snap()
	caster.heel_cast=null
	caster.fx.ring(caster.position,1.65,WIND,.31,false,true)
	if not caster.can_hit(target) or not caster.arena.sees(caster,target) or target.test_move(target.global_transform,Vector3.UP*60.) \
			or target.invul>0. or target.gear.trip>0. or target.dodge>0.:
		if target.dodge>0.:target.take(caster,0.,0.)
		caster.ult=0.
		caster.ult_age=99.
		if caster.human:caster.arena.announce("TWISTER MISSED",.8)
		return
	if target.vibe and target.vibe.absorb():
		caster.ult=0.
		caster.ult_age=99.
		return
	_catch()

func _catch():
	var b=target
	var g=b.arena
	b.hit_chain.clear()
	b.duel.interrupt(b)
	if b.swing>0.:b.release_web()
	if b.human and b.kind==0:g.end_web_hold()
	b.web_coast=false
	b.web_chain=false
	if b.gear.flight.on:b.gear.flight._stop(true)
	b.cancel_chain()
	b.mantle.reset()
	b.casting=0.
	b.guard=false
	b.dash_buffer=0.
	b.impact_pause=0.
	b.pickup_time=0.
	b.model.position.y=0.
	# Detach from floor snapping before the hand-authored motion begins.
	b.velocity=Vector3.UP*.1
	b.move_and_slide()
	b.velocity=Vector3.ZERO
	b.shove=Vector3.ZERO
	b.walk=Vector3.ZERO
	b.backing.hide()
	b.twister=self
	yaw=b.rotation.y
	entry=b.position
	# Start just off the rival's feet so the first motion pulls them in.
	var pull:Vector3=b.flat(caster.position-entry).normalized()*1.18
	var lifted:Transform3D=b.global_transform.translated(pull)
	var blocked:bool=b.test_move(b.global_transform,pull) or b.test_move(lifted,Vector3.UP*60.)
	center=entry if blocked else entry+pull
	funnel=FUNNEL.new()
	b.fx.props.add_child(funnel)
	funnel.global_position=center
	funnel.sample(0.)
	b.fx.dust(center,Vector3.ZERO,"land")
	if b.human or caster.human:b.fx.audio("twister",-6.)

func _ground(p:Vector2)->Vector3:
	var g=target.arena
	if maxf(absf(p.x),absf(p.y))>g.LIMIT-3.:return Vector3.INF
	var top:=Vector3(p.x,60.,p.y)
	var floor_hit:Dictionary=g.ray(top,Vector3(p.x,-1.,p.y))
	if not floor_hit or floor_hit.normal.y<.85 or floor_hit.position.y>.5:return Vector3.INF
	var feet:Vector3=floor_hit.position+Vector3.UP*.04
	# A ray can slip between an awning and a fence. Check the full body.
	if target.test_move(Transform3D(Basis.IDENTITY,top),feet-top):return Vector3.INF
	return feet

func _destination()->Vector3:
	var g=target.arena
	var across:Vector2=g.zone-target.xz()
	if across.length()<2.:across=target.xz()-caster.xz()
	if across.length()<.01:across=Vector2.UP
	across=across.normalized()
	# The opening circle covers the entire map. Later, use the far side
	# of the remaining playable area, leaving room for the moving storm.
	var reach:=maxf(.0,minf(g.radius*.88,g.radius-6.))
	var best:=Vector3.INF
	var score:=-INF
	for p:Vector2 in g.layout.entries:
		var offset:Vector2=p-g.zone
		if offset.length()>reach:continue
		var rank:=offset.dot(across)
		if rank<=score:continue
		var feet:=_ground(p)
		if feet.is_finite():
			best=feet
			score=rank
	if score>minf(125.,reach*.72):return best
	# Late circles can contain no spawn lanes at all.
	for fraction in [1.,.75,.5,.25,0.]:
		for angle in [0.,.32,-.32,.72,-.72]:
			var aim:Vector2=g.zone+across.rotated(angle)*reach*fraction
			var p:=Vector2(g.free_cell(aim))
			if p.distance_to(g.zone)>maxf(1.,reach+.5) or (p-g.zone).dot(across)<=score:continue
			var feet:=_ground(p)
			if feet.is_finite():return feet
	return best if best.is_finite() else g.ground(g.free_cell(g.zone))

func _arc(t:float)->Vector3:
	var goal:=launch.lerp(landing,lerpf(smoothstep(.15,.85,t),t,direct))
	goal.y+=4.*peak*t*(1.-t)
	return goal

# Sweep the body, not a single ray. Use a flatter throw when the flight
# path is clear and a steeper takeoff and descent among tall buildings.
func _clear_arc()->bool:
	var at:Transform3D=target.global_transform
	for i in range(1,25):
		var point:=_arc(i/24.)
		if target.test_move(at,point-at.origin):return false
		at.origin=point
	return true

func _release():
	launch=target.position
	landing=_destination()
	var span:=launch.distance_to(landing)
	flight_time=clampf(.72+span*.007,1.,2.42)
	peak=clampf(9.+span*.16,12.,45.)
	if not _clear_arc():
		peak=maxf(33.,peak)
		direct=.34
		if not _clear_arc():
			peak=48.
			direct=0.
	yaw=target.rotation.y
	var at:=launch+Vector3.UP
	target.fx.burst(at,WIND,26)
	target.fx.burst(at,caster.color,12)
	if target==target.arena.player or caster==target.arena.player:
		target.arena.kick=.18
		target.fx.audio("twister_pop",-4.)

func clear():
	if is_instance_valid(funnel):
		funnel.hide()
		funnel.queue_free()
		funnel=null

func step(dt:float):
	var b=target
	age+=dt
	var u:=minf(1.,(age+.000001)/SPIN)
	var old:Vector3=b.position
	var pose:float
	if funnel:
		funnel.sample(age/SPIN)
		if age>=SPIN*1.25:clear()
	if flight_time==0.:
		var theta:=TAU*u*(.66+1.68*u)
		var radius:=smoothstep(.10,.64,u)*(1.-smoothstep(.83,1.,u))*.93
		var goal:=entry.lerp(center,smoothstep(0.,.29,u))+Vector3(cos(theta)*radius,4.*smoothstep(0.,1.,u),sin(theta)*radius)
		b.move_and_collide(goal-old)
		b.rotation.y=yaw-theta*1.6
		pose=.35+.2*sin(theta)
		if u>=1.:_release()
	else:
		var t:=clampf((age-SPIN)/flight_time,0.,1.)
		b.move_and_collide(_arc(t)-old)
		b.rotation.y=yaw-TAU*(2.*t-t*t)
		pose=smoothstep(0.,.94,t)
		b.fx.action_fx.streak(old+Vector3.UP,b.position+Vector3.UP,WIND,.32,.28)
		b.fx.action_fx.streak(old+Vector3.UP*.55,b.position+Vector3.UP*.55,caster.color,.13,.20)
		if t>=1.:
			_land()
			return
	b.velocity=(b.position-old)/dt
	b.shove=Vector3.ZERO
	b.model.step_vec=Vector3.ZERO
	b.model.vertical_speed=b.velocity.y
	b.model.set_distance(0. if b.human else b.arena.cam.position.distance_squared_to(b.position))
	b.model.pose(dt,0.,false,"launched",pose)

func _land():
	var b=target
	clear()
	b.twister=null
	b.path.clear()
	b.path_cursor=0
	b.renew_at=0.
	b.next_think=0.
	b.reset_air_actions()
	b.airtime=0.
	b.shove=Vector3.ZERO
	b.velocity=Vector3.DOWN*6.
	b.move_and_slide()
	# As for ordinary movement, guard against a missed street-slab contact.
	if b.position.y<0.:
		b.position.y=.001
		b.velocity.y=0.
	b.fx.ring(b.position,2.6,WIND,.43,false,true)
	b.fx.dust(b.position,b.velocity,"land")
	if b==b.arena.player:
		b.arena.kick=.13
		b.fx.audio("street_land",-3.)
	b.take(caster,damage,0.,true)
