extends RefCounted
## One host snapshot per fighter. Only presentation runs on guests. In
## particular, they never advance AI, move_and_slide or resolve a second hit.
const MOVES=preload("res://melee.gd")
const TWISTER=preload("res://iggy_ultimate.gd")
const Controls=preload("res://lan_input.gd")
const POSES=["idle","run","block","cast","swing","grapple","uppercut","stomp",
	"hit","airdash","dodge","stun","launched","parried","heels","mantle","cheer","gainer"]
const INTERVAL:=1./30.

# Keep the four fighters together in a small datagram. The common header is
# followed by one hero's ability state and only the active temporary effects.
enum { X,Y,Z,YAW,VX,VY,VZ,FACE_X,FACE_Z,POSE,FRACTION,FLAGS,
	HP,STAMINA,CHARGE,CD_Q,CD_F,ULT,ULT_AGE,LEVEL_Q,LEVEL_F,LEVEL_R,
	GUARD_AGE,DODGE,STUN,PARRY,HITTING,HIT_COOL,COMBO,DIR_X,DIR_Z,
	CASTING,SKILL,AURA,KILLS,DAMAGE,HITS,CASTS,EXTRA }
enum { ALIVE=1, FLOOR=2, RUN=4, GUARD=8, CONTACT=16, LANDING=32,
	COAST=64, CHAIN=128, CAUGHT=256, FOLLOW_UP=512, LINK=1024, SPIN=2048,
	LEG_QUEUED=4096, WEB_QUEUED=8192 }
# The upper flag bits are hero-specific. Zero is inactive. 1..4 encode
# Dylan's release trick or Iggy's Twister target, both zero-based + 1.
const MOVE_SHIFT:=14
enum Web { STOCK=EXTRA, SWING, ANCHOR, ANCHOR_Y, ANCHOR_Z, FLIGHT, TENSION, SLACK,
	COOLDOWN, PURSUIT, UPPERCUT, RIVAL, AGE, TRAVEL, TOSS, BAR, BAR_Y, BAR_Z, END }
enum Voice { ACTIVE=EXTRA, POINT, POINT_Y, POINT_Z, ANGLE, END }
const VIBE=preload("res://vibe_replica.gd")
const HERO_END:=[Web.END,Voice.END,EXTRA+3,EXTRA]
var vibe:=VIBE.new()

# Positions and facing share a playback clock in host seconds. Delivery time
# varies with Wi-Fi, so a burst of packets must not restart the blend every
# time. Keep just enough history for two missed 30 Hz samples, never drift
# past the last confirmed transform and catch up gradually after jitter.
class Motion:
	const DELAY:=.075
	const MAX_GAP:=.20
	const MAX_SAMPLES:=10
	var times:Array[float]=[]
	var points:Array[Vector3]=[]
	var angles:Array[float]=[]
	var clock:=0.
	var yaw:=0.

	func _drop():
		times.pop_front()
		points.pop_front()
		angles.pop_front()

	func push(stamp:float,at:Vector3,angle:float,reset:bool,delay:float,speed:=0.)->bool:
		var gap:float=0. if times.is_empty() else stamp-times.back()
		# A Twister can cover more than eight metres per sample on the full map.
		var warp:=maxf(8.,speed*gap*1.35)
		if times.is_empty() or gap>MAX_GAP or at.distance_squared_to(points.back())>warp*warp:reset=true
		if reset:
			times.clear()
			points.clear()
			angles.clear()
			clock=stamp-delay
			yaw=angle
		elif stamp==times.back():
			points[-1]=at
			angles[-1]=angle
			return false
		if times.size()==MAX_SAMPLES:_drop()
		times.append(stamp)
		points.append(at)
		angles.append(angle)
		return reset

	func sample(dt:float,delay:float)->Vector3:
		var newest:float=times.back()
		var drift:=newest-clock-delay
		var pace:=clampf(1.+2.5*drift,.90,1.12)
		clock=clampf(clock+dt*pace,newest-delay-.06,newest)
		while times.size()>2 and clock>=times[1]:_drop()
		if times.size()==1 or clock<=times[0]:
			yaw=angles[0]
			return points[0]
		var weight:=clampf((clock-times[0])/(times[1]-times[0]),0.,1.)
		yaw=lerp_angle(angles[0],angles[1],weight)
		return points[0].lerp(points[1],weight)

class Track:
	var motion:=Motion.new()
	var delay:=Motion.DELAY
	var ack:=-1
	var fraction:float
	var trick:=-1
	var floor:bool
	var remaining:=0.
	var age:=0.

# The camera reads these fields during both phases of a tornado. Creating a
# live Twister here would also run its cast, collision and damage logic.
class FunnelView:
	const SPIN=TWISTER.SPIN
	var center:Vector3
	var age:float
	var flight_time:float
	var funnel
	func clear():
		if is_instance_valid(funnel):
			funnel.hide()
			funnel.queue_free()
			funnel=null

var tracks:Dictionary={}
var _walk:=Controls.WalkPrediction.new()
var _sweep:=KinematicCollision3D.new()
var _lead:=Vector3.ZERO

func _reset_prediction():
	_walk.clear()
	_lead=Vector3.ZERO

func clear():
	_reset_prediction()
	for a in tracks:
		if is_instance_valid(a):
			a.clear_move()
			a.clear_twister()
			if a.kind==0:
				a.model._dylan.replicated=false
				a.model._dylan.trick=-1
				a.gainer_time=0.
	tracks.clear()
	vibe.clear()

func grounded(a)->bool:
	return tracks[a].floor if tracks.has(a) else a.is_on_floor()

func local_input(a,packet:PackedFloat32Array,playable:bool):
	if not tracks.has(a):return
	var t:Track=tracks[a]
	# A pilot can touch the ground without leaving flight mode. Neither
	# end of a grab should inherit a pending walk or a visual correction.
	if a.carried_by or (a.vibe and (a.vibe.typing or a.vibe.suit.active)):
		_reset_prediction()
		return
	# Air movement, attacks, hit reactions and special poses come directly
	# from the host. Never predict a jump, dodge, guard result or ability.
	if not playable or not t.floor or t.ack<0 or a.stun>0. or a.pose_action not in ["run","idle","block"]:
		_walk.clear()
		return
	if t.age>=Controls.WalkPrediction.HORIZON:return
	var bonus:=1.
	if a.kind==0 and a.ult>0.:bonus+=a.power(2,"Speed bonus")*.01
	_walk.record(packet,a.stamina,bonus)

# Sweep the fighter's real capsule just once, from the confirmed position
# to the desired visual offset. test_move does not advance the body.
func _clip(a,origin:Vector3,offset:Vector3)->Vector3:
	if offset.length_squared()<.0000001:return Vector3.ZERO
	var start:Transform3D=a.global_transform
	start.origin+=origin-a.position
	if a.test_move(start,offset,_sweep,.0003):return _sweep.get_travel()
	return offset

func _local_position(a,t:Track,confirmed:Vector3,dt:float)->Vector3:
	if not _walk.serials.is_empty():
		if t.age>Controls.WalkPrediction.HORIZON:return a.position
		var origin:Vector3=t.motion.points.back()
		var offset:=_walk.project(origin,a.velocity,a.position,dt)
		var predicted:=origin+_clip(a,origin,offset)
		var carry:=predicted-confirmed
		carry.y=0.
		_lead=carry.limit_length(Controls.WalkPrediction.MAX_LEAD)
		return predicted
	# Ease out any outstanding horizontal correction when entering an
	# authoritative move. Never carry it through a warp or elimination.
	_lead=_lead.move_toward(_lead*exp(-dt*22.),3.*dt)
	_lead=_clip(a,confirmed,_lead)
	return confirmed+_lead

func capture(a)->PackedFloat32Array:
	var bits:int=int(a.alive)*ALIVE | int(a.is_on_floor())*FLOOR | int(a.want_run)*RUN \
		| int(a.guard)*GUARD | int(a.contact_done)*CONTACT | int(a.landing)*LANDING \
		| int(a.web_coast)*COAST | int(a.web_chain)*CHAIN | int(a.web.caught)*CAUGHT \
		| int(a.duel._follow_up)*FOLLOW_UP
	var link=a.hit_chain
	if link.left>0. and is_instance_valid(link.source):bits|=LINK
	if a.duel.queued_leg>0.:bits|=LEG_QUEUED
	if a._pending_power==0:bits|=WEB_QUEUED
	if a.heel_cast:bits|=(a.heel_cast.target.number+1)<<MOVE_SHIFT
	var pose:String=a.pose_action
	var phase:float=a.pose_fraction
	# These two moves pose the model outside the normal fighter animation path.
	if a.twister:
		bits|=SPIN
		pose="launched"
		var t:float=a.twister.age/TWISTER.SPIN
		phase=.35+.2*sin(TAU*t*(.66+1.68*t)) if t<1. else smoothstep(0.,.94,(a.twister.age-TWISTER.SPIN)/maxf(.001,a.twister.flight_time))
	elif a.mantle.active:
		pose="mantle"
		phase=a.mantle.age/maxf(.001,a.mantle.duration)
	elif a.kind==0 and a.web_coast and a.model._dylan.trick>=0:
		# Airborne run/idle poses have a free progress channel.
		bits|=(a.model._dylan.trick+1)<<MOVE_SHIFT
		phase=a.model._dylan.trick_progress
	var p:Vector3=a.position
	var v:Vector3=a.velocity
	var data:=PackedFloat32Array([p.x,p.y,p.z,a.rotation.y,v.x,v.y,v.z,a.facing.x,a.facing.z,
		maxi(0,POSES.find(pose)),phase,bits,a.hp,a.stamina,a.charge,a.cds[0],a.cds[1],
		a.ult,a.ult_age,a.levels[0],a.levels[1],a.levels[2],a.guard_age,a.dodge,a.stun,
		a.parry_time,a.hitting,a.hit_cool,a.combo,a.attack_dir.x,a.attack_dir.z,a.casting,
		a.model.skill,a.aura,a.stats.kills,a.stats.damage,a.stats.hits,a.stats.casts])
	match a.kind:
		0:
			var duel=a.duel
			var target:int=duel.target.number if duel.active and is_instance_valid(duel.target) else -1
			var bar:Vector3=a.spare_toss.node.position
			data.append_array(PackedFloat32Array([a.webs,a.swing,a.anchor.x,a.anchor.y,a.anchor.z,
				a.web.flight_time,a.web.tension,a.web.slack,duel.cooldown,duel.pursuit,duel.uppercut,
				target,duel.age,duel.flight,a.projectile.age if a.projectile else -1.,bar.x,bar.y,bar.z]))
		1:
			# The unmodified decoy lifetime is shorter than its cooldown.
			var echo=a.arena.echoes.back().node if not a.arena.echoes.is_empty() else null
			var at:Vector3=echo.position if echo else Vector3.ZERO
			data.append_array(PackedFloat32Array([int(echo!=null),at.x,at.y,at.z,echo.rotation.y if echo else 0.]))
		2:data.append_array(PackedFloat32Array([a.last_can.x,a.last_can.y,a.last_can.z]))
		3:vibe.capture(a,data)
	if pose in ["mantle","dodge","airdash"]:
		var direction:Vector3=a.model.ledge if pose=="mantle" else a.model.dodge_vec
		data.append_array(PackedFloat32Array([direction.x,direction.y,direction.z]))
	if bits & LINK:
		data.append_array(PackedFloat32Array([link.source.number,link.left,link.span,link.hits,link.flash,int(link.airborne)]))
	if bits & SPIN:
		var c:Vector3=a.twister.center
		data.append_array(PackedFloat32Array([a.twister.age,a.twister.flight_time,c.x,c.y,c.z]))
	return data

func _vec(d:PackedFloat32Array,i:int)->Vector3:
	return Vector3(d[i],d[i+1],d[i+2])

func receive(a,d:PackedFloat32Array,stamp:float=-1.,ack:int=-1):
	if d.size()<EXTRA or d[POSE]<0 or d[POSE]>=POSES.size() or d[COMBO]<0 or d[COMBO]>3:return
	var pose:String=POSES[int(d[POSE])]
	var bits:=int(d[FLAGS])
	var trick:=(bits>>MOVE_SHIFT)-1 if a.kind==0 else -1
	if trick< -1 or (trick>=0 and (trick>=a.model._dylan.QUIPS.size() or not (bits & COAST))):return
	var direction:=pose in ["mantle","dodge","airdash"]
	var offset:int=HERO_END[a.kind]
	if a.kind==3:offset+=VIBE.SIZE
	if d.size()!=offset+int(direction)*3+int(bool(bits & LINK))*6+int(bool(bits & SPIN))*5:return
	var first:=not tracks.has(a)
	if first:tracks[a]=Track.new()
	var t:Track=tracks[a]
	if stamp<0.:stamp=0. if first else t.motion.times.back()+INTERVAL
	if not first and stamp<t.motion.times.back():return
	var local:bool=a==a.arena.player
	t.delay=INTERVAL if local else Motion.DELAY
	var pos:=_vec(d,X)
	# A short Cut & Paste can land inside the normal interpolation range.
	# Save the visible departure point before resetting the motion history.
	var origin:Vector3=a.position
	var blink:bool=a.kind==3 and not first and d[CD_Q]>a.cds[0]+.1 and origin.distance_squared_to(pos)>.01
	var reset:=blink or stamp==0. or not (bits & ALIVE) or t.age>Motion.MAX_GAP
	var velocity:=_vec(d,VX)
	var snapped:=t.motion.push(stamp,pos,d[YAW],reset,t.delay,velocity.length())
	if local:
		if snapped:_reset_prediction()
		t.ack=ack
		_walk.acknowledge(ack)
	if a.kind==0:
		# Sound runs once per host transition, even if several snapshots
		# land between render frames or the first frame of a move was lost.
		var gainer:bool=pose=="gainer" and bool(bits & ALIVE)
		var takeoff:bool=gainer and (first or a.pose_action!="gainer" or d[FRACTION]<t.fraction)
		if takeoff:a.fx.burst(a.position+Vector3.UP*.17,a.color,9)
		if a==a.arena.player and bits & ALIVE:
			if takeoff:a.fx.audio("drive_up",-6,1.21)
			if gainer and d[FRACTION]>=.21 and (takeoff or t.fraction<.21):a.fx.quip("booyah")
			if trick>=0 and trick!=t.trick:a.fx.quip(a.fx.RELEASE_LINES[trick])
	t.fraction=d[FRACTION]
	t.remaining=INTERVAL
	t.age=0.
	if snapped:
		a.position=pos
		a.rotation.y=d[YAW]
		a.previous_limb=Vector3.ZERO
	if snapped or pose!=a.pose_action or trick!=t.trick or a.combo!=int(d[COMBO]):a.pose_fraction=t.fraction
	t.trick=trick
	if not snapped and not t.floor and bits & FLOOR and a.velocity.y< -4.:
		a.fx.dust(a.position,a.velocity,"land")
	t.floor=bool(bits & FLOOR)
	a.pose_action=pose
	a.velocity=velocity
	a.facing=Vector3(d[FACE_X],0.,d[FACE_Z])
	a.want_run=bool(bits & RUN)
	a.stamina=d[STAMINA]
	a.charge=d[CHARGE]
	a.cds[0]=d[CD_Q]
	a.cds[1]=d[CD_F]
	a.ult=d[ULT]
	a.ult_age=d[ULT_AGE]
	for i in 3:a.levels[i]=int(d[LEVEL_Q+i])
	a.guard_age=d[GUARD_AGE]
	a.guard=bool(bits & GUARD)
	if a.guard and not a.shield:
		a.shield=preload("res://guard_shell.gd").new()
		a.add_child(a.shield)
		a.shield.setup(a)
	if a.parry_time<=0. and d[PARRY]>0.:a.fx.parried(a)
	a.parry_time=d[PARRY]
	a.dodge=d[DODGE]
	a.air_dash=pose=="airdash"
	a.stun=d[STUN]
	a.casting=d[CASTING]
	a.model.skill=int(d[SKILL])
	a.aura=d[AURA]
	a.stats.kills=int(d[KILLS])
	a.stats.damage=d[DAMAGE]
	a.stats.hits=int(d[HITS])
	var cast:bool=d[CASTS]>a.stats.casts
	a.stats.casts=int(d[CASTS])
	a.mantle.active=pose=="mantle"
	if direction:
		if a.mantle.active:a.model.ledge=_vec(d,offset)
		else:a.model.dodge_vec=_vec(d,offset)
		offset+=3
	var link=a.hit_chain
	if bits & LINK:
		var source:=int(d[offset])
		if source<0 or source>=a.arena.fighters.size():return
		link.source=a.arena.fighters[source]
		link.left=d[offset+1]
		link.span=d[offset+2]
		link.hits=int(d[offset+3])
		link.flash=d[offset+4]
		link.airborne=bool(d[offset+5])
		offset+=6
	else:link.clear()
	if bits & SPIN:
		if not a.twister:a.twister=FunnelView.new()
		a.twister.age=d[offset]
		a.twister.flight_time=d[offset+1]
		a.twister.center=_vec(d,offset+2)
	elif a.twister:a.clear_twister()
	var armor_loss:=0.
	if a.kind==3:
		var suit=a.vibe.suit
		var before:float=suit.overhealth
		a.alive=bool(bits & ALIVE)
		vibe.receive(a,d,EXTRA,blink,origin)
		if suit.active:armor_loss=maxf(0.,before-suit.overhealth)
	_health(a,d[HP],bool(bits & ALIVE),armor_loss)
	_melee(a,d,bits)
	_abilities(a,d,bits,cast)

func _health(a,hp:float,alive:bool,armor_loss:=0.):
	if hp<a.hp or armor_loss>0.:
		a.health.lose(a.hp,hp)
		a.model.hurt()
		if a.shield and (a.guard or a.stamina<=2.):a.shield.impact(a.stamina/a.gear.max_hp(),not a.guard)
		if a==a.arena.player or a.backing.visible:
			a.fx.action_fx.readout.damage_bursts.push(a,a.hp-hp+armor_loss)
			a.fx.audio("guard" if a.guard else "hit",-4.)
		if a==a.arena.player:a.arena.flash=.55
		a.fx.burst(a.position+Vector3.UP,a.color,6 if alive else 21)
	elif hp>a.hp:a.health.gain(hp-a.hp)
	a.hp=hp
	a.alive=alive
	a.visible=alive

# Use the host's contact edge, never the guest animation clock, for strikes.
func _melee(a,d:PackedFloat32Array,bits:int):
	var began:bool=d[HITTING]>0. and (a.hitting<=0. or a.combo!=int(d[COMBO]))
	var released:bool=not a.contact_done and bool(bits & CONTACT)
	a.hitting=d[HITTING]
	a.hit_cool=d[HIT_COOL]
	a.contact_done=bool(bits & CONTACT)
	a.combo=int(d[COMBO])
	a.model.combo_stage=a.combo
	a.attack_dir=Vector3(d[DIR_X],0.,d[DIR_Z])
	if a.hitting<=0. or not a.alive:
		if a.cue:a.clear_move()
		return
	if began:
		a.clear_move()
		a.previous_limb=Vector3.ZERO
		var step:Array=a.vibe.MELEE[a.combo] if a.vibe and a.model.vibe_smack else MOVES.STRINGS[a.style][a.combo]
		a.hit_length=step[1]
		a.move_title=step[0]
		a.limb=step[6]
		a.footprint.configure(step,a.gear.reach())
		var area=a.footprint
		if a.vibe and a.combo==3 and not a.model.vibe_smack and not a.contact_done:
			a.vibe.event("deploy",a.position,a.position+a.attack_dir*(area.reach-area.width))
		if not a.contact_done:
			a.cue=a.fx.tell(a.position,a.attack_dir,area.reach,area.half,a.color,a.hit_length*MOVES.RELEASE,a,area.shape,area.width)
		if a==a.arena.player:a.fx.audio("miss",-8.)
	if (began and a.contact_done) or released:
		# The ground warning ends on contact. The spirits fade through recovery.
		a.clear_cue()
		var area=a.footprint
		a.fx.slash(a.position,a.attack_dir,area.reach,area.half,a.color,a.style,a.combo,area.shape,area.width,a)

func _abilities(a,d:PackedFloat32Array,bits:int,cast:bool):
	match a.kind:
		0:
			var tethered:bool=a.swing>0. or a.duel.active
			a.webs=int(d[Web.STOCK])
			a.swing=d[Web.SWING]
			a.anchor=_vec(d,Web.ANCHOR)
			a.web.flight_time=d[Web.FLIGHT]
			a.web.tension=d[Web.TENSION]
			a.web.slack=d[Web.SLACK]
			a.web_coast=bool(bits & COAST)
			a.web_chain=bool(bits & CHAIN)
			if not a.web.caught and bits & CAUGHT and a.swing>0.:a.fx.power(a,0)
			a.web.caught=bool(bits & CAUGHT)
			a.duel.cooldown=d[Web.COOLDOWN]
			a.duel.pursuit=d[Web.PURSUIT]
			a.duel.uppercut=d[Web.UPPERCUT]
			a.duel._follow_up=bool(bits & FOLLOW_UP)
			a.duel.queued_leg=INTERVAL if bits & LEG_QUEUED else 0.
			a._pending_power=0 if bits & WEB_QUEUED else -1
			var index:=int(d[Web.RIVAL])
			a.duel.active=index>=0 and index<a.arena.fighters.size()
			a.duel.target=a.arena.fighters[index] if a.duel.active else null
			a.duel.age=d[Web.AGE]
			a.duel.flight=d[Web.TRAVEL]
			if tethered and (not a.alive or (a.swing<=0. and not a.duel.active)):a.release_line()
			if not tethered and (a.swing>0. or a.duel.active) and a==a.arena.player:a.fx.duel_event(a,"shot",a.position)
			if a.landing and not (bits & LANDING) and bits & FLOOR:
				a.model.land_slam()
				a.fx.ring(a.position,a.power(1,"Slam radius"),a.color,.55)
			a.landing=bool(bits & LANDING)
			var bar=a.spare_toss.node
			bar.visible=d[Web.TOSS]>=0. and a.alive
			if bar.visible:
				bar.position=_vec(d,Web.BAR)
				bar.basis=Basis(Vector3.UP,atan2(-a.attack_dir.x,-a.attack_dir.z))*Basis(Vector3.RIGHT,d[Web.TOSS]*15.)
		1:
			var game=a.arena
			var target:=(bits>>MOVE_SHIFT)-1
			if target>=0 and target<game.fighters.size():
				a.heel_cast={"target":game.fighters[target]}
			else:a.heel_cast=null
			if d[Voice.ACTIVE]>0.:
				var at:=_vec(d,Voice.POINT)
				if game.echoes.is_empty():game.echo(a,at)
				game.echoes.back().node.position=at
				game.echoes.back().node.rotation.y=d[Voice.ANGLE]
			elif not game.echoes.is_empty():a.fx.release(game.echoes.pop_back().node)
			if cast and a.model.skill==0:a.fx.ring(a.position,a.power(0,"Wave radius"),a.color,.55)
		2:
			a.last_can=_vec(d,EXTRA)
			if cast and a.model.skill==1:
				a.fx.beam(a.position+Vector3.UP,a.last_can,a.color,.36)
				a.fx.ring(a.last_can,3.4,a.color,.55)
			if a.alive and (a.aura>0. or a.ult>0.):
				if not a.halo:a.halo=a.fx.ring(a.position,a.cloud_radius(),a.color,0.,true)
			elif a.halo:
				a.fx.release(a.halo)
				a.halo=null
			if a.alive and a.ult>0.:
				if not a.double_halo:a.double_halo=a.fx.ring(a.last_can,a.cloud_radius(),a.color,0.,true)
			elif a.double_halo:
				a.fx.release(a.double_halo)
				a.double_halo=null
	if cast and not (a.kind==0 and a.model.skill==0):
		a.fx.power(a,a.model.skill)
		if a==a.arena.player:a.fx.audio("power",-5.)

func render(a,dt:float):
	if not tracks.has(a):return
	if a.kind==1:
		for echo in a.arena.echoes:echo.node.pose(dt,0.,true,"cast",.6)
	if not a.alive:return
	var t:Track=tracks[a]
	t.age+=dt
	# Tolerate a few missed updates, then stop running in place or emitting
	# repeated trails and footsteps until a fresh pose arrives.
	var stale:=t.age>INTERVAL*5.
	var old:Vector3=a.position
	var old_phase:float=a.pose_fraction
	var blend:=minf(1.,dt/maxf(.00001,t.remaining))
	t.remaining=maxf(0.,t.remaining-dt)
	var local:bool=a==a.arena.player
	var confirmed:=t.motion.sample(dt,t.delay)
	a.position=_local_position(a,t,confirmed,dt) if local else confirmed
	a.rotation.y=t.motion.yaw
	a.pose_fraction=lerpf(a.pose_fraction,t.fraction,blend)
	a.health.advance(dt)
	if a.shield:a.shield.advance(a,dt)
	var eye:Vector3=a.arena.cam.global_position
	var distance:=eye.distance_squared_to(a.position)
	var speed:Vector3=Vector3.ZERO if stale or a.twister else a.flat(a.velocity)
	var pose:String=a.pose_action
	if local and not _walk.serials.is_empty():
		speed=(a.position-old)/maxf(.00001,dt)
		speed.y=0.
		speed=speed.limit_length(12.)
		if pose in ["idle","run"]:pose="run" if speed.length_squared()>.2 else "idle"
	a.model.step_vec=a.basis.inverse()*speed
	a.model.vertical_speed=a.velocity.y
	if a.duel.active or a.swing>0.:
		var point:Vector3=a.duel.point(a.duel.target) if a.duel.active else a.anchor
		a.model.web_direction=a.basis.inverse()*(point-a.position-a.web.CHEST)
	a.model.set_distance(0. if local else distance)
	var pace:=speed.length()
	if a.kind==0:
		a.gainer_time=(1.-a.pose_fraction)*a.GAINER_DURATION if a.pose_action=="gainer" else 0.
		a.model._dylan.replicated=true
		a.model._dylan.trick=t.trick
	elif a.kind==3:vibe.render(a,dt,blend)
	a.model.pose(dt,pace,t.floor,pose,a.pose_fraction)
	if a.vibe:a.vibe.presentation(dt)
	if not stale and distance<900.:a.pose_effects(pace,t.floor,distance)
	if a.heel_cast and a.pose_action=="heels":
		for i in TWISTER.HEELS.CLICKS.size():
			var beat:float=TWISTER.HEELS.CLICKS[i]/TWISTER.HEELS.DURATION
			if old_phase<beat and a.pose_fraction>=beat:
				a.fx.action_fx.heel_click(a.model.heel_contact(),a.basis.x,i)
				if local or a.heel_cast.target==a.arena.player:a.fx.audio("heel_click",-2.,1.+i*.08)
	if a.twister:
		var spin=a.twister
		if spin.age<TWISTER.SPIN*1.25:
			if not spin.funnel:
				spin.funnel=TWISTER.FUNNEL.new()
				a.fx.props.add_child(spin.funnel)
				spin.funnel.global_position=spin.center
				if local:a.fx.audio("twister",-6.)
			spin.funnel.sample(spin.age/TWISTER.SPIN)
		else:spin.clear()
		if not stale and spin.flight_time>0.:a.fx.action_fx.streak(old+Vector3.UP,a.position+Vector3.UP,TWISTER.WIND,.32,.28)
	if a.duel.active or a.swing>0.:
		var hand:Vector3=a.model.hand_global()
		var tip:Vector3=a.duel.tip(a,hand) if a.duel.active else a.web.tip(a,hand)
		var tension:float=1. if a.duel.active else a.web.tension
		a.rope=a.fx.beam(hand,tip,Color.WHITE,0.,.034+.009*tension,a.rope)
		a.rope.material_override.set_shader_parameter("stress",tension)
		a.rope.material_override.set_shader_parameter("sag",0. if a.duel.active or not a.web.caught else minf(.64,a.web.slack*3.4)*(1.-tension))
	if a.halo:a.halo.position=a.position+Vector3.UP*.12
	var flip:bool=a.gainer_time>0. and (a.pose_fraction<.25 or a.pose_fraction>.68)
	if not stale and (a.dodge>0. or flip):a.fx.afterimages.sample(a,dt)
	if not stale and distance<1600.:a.fx.thrusters(a,dt)
	a.backing.visible=not local and distance<484. and a.arena.ray(eye,a.position+Vector3.UP).is_empty()
	if a.backing.visible:a.backing.display(a.hp,a.gear.max_hp(),a.health,eye)
