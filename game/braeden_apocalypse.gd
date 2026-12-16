extends RefCounted
## Simulation only. The view owns every giant, flood and converted-fly visual.
const CHAIN=preload("res://hit_chain.gd")
const ARRIVAL_TIME:=3.
const WARNING_TIME:=2.
const HOVER_HEIGHT:=65.
const FLOOD_HEIGHT:=1.1
const FLOOD_DAMAGE:=1.
const STRIKE_INTERVAL:=1.1
const STRIKE_WARNING:=.9
const STRIKE_AFTER:=1.2
const STRIKE_RADIUS:=3.6
const STRIKE_DAMAGE:=24.
const CRUSH_DAMAGE:=8.
const STRIKE_LIMIT:=3
const CAPTURE_TIME:=.3
const GRAB_IMMUNITY:=3.
const GRAB_ESCAPE:=.6
const RECRUIT_INTERVAL:=10.
const ARMY_LIMIT:=3
const ARMY_LIFE:=8.
const ARMY_DAMAGE:=2.
const ARMY_INTERVAL:=1.5
const ARMY_SPEED:=7.

var arena
var caster
var phase:="idle"
var age:=0.
var origin:=Vector3.ZERO
var water_height:=0.
var warning_left:=0.
var strikes:Array=[]
var captures:Array=[]
var army:Array=[]
var events:Array=[]
var recast_used:=false
var strike_left:=0.
var _flood_clock:=0.
var _bot_clock:=0.
var _serial:=0
var _strike_count:=0
var _lifted:=false
var _model_visible:=true
var _grab_immunity:Dictionary={}
var _recruit_left:Dictionary={}

func setup(game):
	clear()
	arena=game

func begin(actor)->bool:
	if _remote_replica():return false
	if not is_instance_valid(actor) or actor.kind!=2 or not actor.active() or actor.ult<=0.:return false
	if phase!="idle":return false
	caster=actor
	if not is_instance_valid(arena):arena=actor.arena
	origin=actor.position
	_model_visible=actor.model.visible
	recast_used=false
	_lifted=false
	strike_left=0.
	_flood_clock=0.
	_bot_clock=0.
	_strike_count=0
	water_height=0.
	warning_left=0.
	strikes.clear()
	captures.clear()
	army.clear()
	_grab_immunity.clear()
	_recruit_left.clear()
	events.clear()
	_set_phase("arrival")
	_event("arrival",origin)
	return true

func cinematic()->bool:
	return phase=="arrival" and is_instance_valid(caster) and caster.active()

func busy(actor)->bool:
	return actor==caster and phase in ["arrival","warning","flood"]

func held(actor)->bool:
	for entry in captures:
		if entry.target==actor:return true
	return false

func can_recast(actor)->bool:
	return actor==caster and is_instance_valid(actor) and actor.active() and phase=="swarm" and not recast_used and actor.ult>=3.

func recast(actor)->bool:
	if _remote_replica():return false
	if not can_recast(actor):return false
	recast_used=true
	origin=actor.position
	_model_visible=actor.model.visible
	_lifted=true
	actor.interrupt_for_hit()
	actor.velocity=Vector3.ZERO
	actor.shove=Vector3.ZERO
	actor.walk=Vector3.ZERO
	_set_phase("warning")
	warning_left=WARNING_TIME
	_event("warning",origin)
	return true

func command_strike(point:Vector3)->bool:
	if _remote_replica():return false
	if phase!="flood" or not _caster_active() or strike_left>.00001 or not point.is_finite():return false
	if absf(point.x)>arena.LIMIT or absf(point.z)>arena.LIMIT:return false
	var waiting:=0
	for entry in strikes:
		if not entry.hit:waiting+=1
	if waiting>=STRIKE_LIMIT:return false
	_serial+=1
	_strike_count+=1
	var kind:="fist" if _strike_count%2==1 else "foot"
	strikes.append({"id":_serial,"point":point,"radius":STRIKE_RADIUS,"age":0.,"kind":kind,"hit":false})
	strike_left=STRIKE_INTERVAL
	_event("strike",point,{"id":_serial,"kind":kind,"radius":STRIKE_RADIUS})
	return true

func advance(dt:float):
	if _remote_replica():return
	if phase=="idle":return
	if not _caster_active():
		clear()
		return
	dt=maxf(dt,0.)
	age+=dt
	strike_left=maxf(0.,strike_left-dt)
	_advance_immunity(dt)
	if phase=="arrival":
		if age>=ARRIVAL_TIME:
			_set_phase("swarm")
			_event("awaken",origin)
		return
	if phase=="swarm":
		if age>=3. and (not caster.human or arena.autoplay) and can_recast(caster):recast(caster)
		return
	if phase=="warning":
		warning_left=maxf(0.,WARNING_TIME-age)
		var progress:=smoothstep(0.,WARNING_TIME,age)
		caster.position=origin.lerp(Vector3(origin.x,HOVER_HEIGHT,origin.z),progress)
		_hold_caster()
		if age<WARNING_TIME:return
		var remainder:=age-WARNING_TIME
		_set_phase("flood")
		age=remainder
		water_height=FLOOD_HEIGHT
		_event("flood",origin,{"height":water_height})
		dt=remainder
	if phase!="flood":return
	caster.position=Vector3(origin.x,HOVER_HEIGHT,origin.z)
	_hold_caster()
	_advance_army(dt)
	# Existing captures advance before new impacts, preserving their full .30s.
	_advance_captures(dt)
	_advance_strikes(dt)
	_flood_clock+=dt
	while _flood_clock>=1.:
		_flood_clock-=1.
		_flood_tick()
	if not caster.human or arena.autoplay:
		_bot_clock-=dt
		if _bot_clock<=0.:
			_bot_clock=.85
			var victim=_nearest_enemy(origin)
			if is_instance_valid(victim):command_strike(victim.position)

func clear():
	var previous:=phase
	for entry in captures:_release_capture(entry)
	captures.clear()
	strikes.clear()
	army.clear()
	_grab_immunity.clear()
	_recruit_left.clear()
	if is_instance_valid(caster):
		if _lifted:
			caster.position=origin
			caster.velocity=Vector3.ZERO
			caster.shove=Vector3.ZERO
			caster.walk=Vector3.ZERO
		if is_instance_valid(caster.model):caster.model.visible=_model_visible
	phase="idle"
	age=0.
	water_height=0.
	warning_left=0.
	strike_left=0.
	_flood_clock=0.
	_bot_clock=0.
	recast_used=false
	_lifted=false
	events.clear()
	if previous!="idle":_event("end",origin)
	caster=null

func _caster_active()->bool:
	return is_instance_valid(caster) and caster.active() and caster.ult>0.

func _remote_replica()->bool:
	return is_instance_valid(arena) and arena.lan_match!=null and not arena.lan.hosting

func _set_phase(value:String):
	phase=value
	age=0.

func _hold_caster():
	caster.velocity=Vector3.ZERO
	caster.shove=Vector3.ZERO
	caster.walk=Vector3.ZERO

func _advance_immunity(dt:float):
	for victim in _grab_immunity.keys():
		_grab_immunity[victim]=maxf(0.,float(_grab_immunity[victim])-dt)
		if not is_instance_valid(victim) or _grab_immunity[victim]<=0.:_grab_immunity.erase(victim)
	for number in _recruit_left.keys():
		_recruit_left[number]=maxf(0.,float(_recruit_left[number])-dt)
		if _recruit_left[number]<=0.:_recruit_left.erase(number)

func _advance_strikes(dt:float):
	for entry in strikes:
		entry.age+=dt
		if not entry.hit and entry.age>=STRIKE_WARNING:
			entry.hit=true
			_impact(entry)
	for index in range(strikes.size()-1,-1,-1):
		if strikes[index].age>=STRIKE_WARNING+STRIKE_AFTER:strikes.remove_at(index)

func _impact(entry:Dictionary):
	var point:Vector3=entry.point
	_event("impact",point,{"id":entry.id,"kind":entry.kind,"radius":entry.radius})
	var total:=0.
	var strongest:=0.
	var recruited:=false
	for victim in arena.fighters:
		if not caster.can_hit(victim) or held(victim):continue
		var offset:Vector3=victim.position-point
		if Vector2(offset.x,offset.z).length()>entry.radius or absf(offset.y)>3.5:continue
		if not arena.ray(point+Vector3.UP*.9,victim.position+Vector3.UP*.9).is_empty():continue
		var before:float=victim.hp
		# A centered hit still has a front, so guarding remains meaningful.
		var attack_from:=point
		if Vector2(offset.x,offset.z).length_squared()<.01:
			attack_from=victim.position+Vector3.UP+victim.facing
		var blocked:bool=victim.guarding(attack_from)
		var grab_allowed:bool=not _grab_immunity.has(victim) and victim.hit_chain.escape<=0.
		victim.take(caster,STRIKE_DAMAGE,0.,false,attack_from,CHAIN.FINISH,CAPTURE_TIME)
		var loss:=maxf(0.,before-victim.hp)
		total+=loss
		strongest=maxf(strongest,loss)
		if loss<=0. or blocked:continue
		var recruit:bool=not recruited and _can_recruit(victim)
		if recruit:
			recruited=true
			_recruit_left[victim.number]=RECRUIT_INTERVAL
		if not victim.alive:
			_event("crush",victim.position,{"id":entry.id,"target":victim})
			if recruit:_convert(victim)
		elif grab_allowed:
			_serial+=1
			var capture:Dictionary={"id":_serial,"strike":entry.id,"target":victim,"point":victim.position,"age":0.,"left":CAPTURE_TIME,"prior_stun":victim._stun,"recruit":recruit}
			_grab_immunity[victim]=GRAB_IMMUNITY
			victim.interrupt_for_hit()
			victim.stun=maxf(victim.stun,CAPTURE_TIME)
			victim.velocity=Vector3.ZERO
			victim.shove=Vector3.ZERO
			captures.append(capture)
			_event("grab",victim.position,{"id":capture.id,"strike":entry.id,"target":victim,"duration":CAPTURE_TIME})
		elif recruit:
			# An existing escape window prevents another grab, not a harmless copy.
			_convert(victim)
	if total>0.:caster.braeden.leech(total,strongest)

func _advance_captures(dt:float):
	for index in range(captures.size()-1,-1,-1):
		var entry:Dictionary=captures[index]
		var victim=entry.target
		entry.age+=dt
		entry.left=maxf(0.,CAPTURE_TIME-float(entry.age))
		if not is_instance_valid(victim) or not victim.active():
			_release_capture(entry)
			captures.remove_at(index)
			continue
		victim.position=entry.point
		victim.velocity=Vector3.ZERO
		victim.shove=Vector3.ZERO
		victim.walk=Vector3.ZERO
		if entry.left>0.:continue
		# A short follow-up deals fixed damage; the victim keeps their character.
		var lost:=0.
		if victim.invul<=0. and victim.dodge<=0. and victim.gear.trip<=0.:
			lost=_raw_damage(victim,CRUSH_DAMAGE)
		_event("crush",entry.point,{"id":entry.id,"target":victim})
		_release_capture(entry)
		captures.remove_at(index)
		if lost>0.:caster.braeden.leech(lost,lost)
		if entry.recruit:_convert(victim)

func _release_capture(entry:Dictionary):
	var victim=entry.target
	if not is_instance_valid(victim):return
	# Only remove this grab's remaining stun, leaving newer external stuns.
	if victim._stun<=float(entry.left)+.025:
		victim._stun=minf(victim._stun,maxf(0.,float(entry.prior_stun)-float(entry.age)))
	if victim.alive:
		victim.position=entry.point
		victim.velocity=Vector3.ZERO
		victim.shove=Vector3.ZERO
		victim.hit_chain.release()
		victim.hit_chain.escape=maxf(victim.hit_chain.escape,GRAB_ESCAPE)

func _flood_tick():
	for victim in arena.fighters:
		if not caster.can_hit(victim) or victim.position.y>=water_height or held(victim):continue
		if victim.invul>0. or victim.dodge>0. or victim.gear.trip>0.:continue
		_raw_damage(victim,FLOOD_DAMAGE)

func _raw_damage(victim,amount:float)->float:
	if not caster.can_hit(victim):return 0.
	var loss:=minf(victim.hp,maxf(0.,amount))
	if loss<=0.:return 0.
	victim.stats.taken+=loss
	if victim.summon_type=="" and caster.summon_type=="":
		caster.stats.damage+=loss
		caster.stats.hits+=1
		victim.contributors[caster]=arena.elapsed
	victim.health.lose(victim.hp,victim.hp-loss)
	victim.hp-=loss
	victim.rival=caster
	if victim.hp<=0.:victim.die(caster)
	return loss

func _can_recruit(victim)->bool:
	if army.size()>=ARMY_LIMIT or victim.summon_type!="":return false
	if _recruit_left.has(victim.number):return false
	var reserved:=army.size()
	for capture in captures:
		if capture.recruit:reserved+=1
	if reserved>=ARMY_LIMIT:return false
	for member in army:
		if member.number==victim.number:return false
	return true

func _convert(victim):
	if army.size()>=ARMY_LIMIT or victim.summon_type!="":return
	for member in army:
		if member.number==victim.number:return
	_serial+=1
	var entry:Dictionary={"id":_serial,"point":victim.position,"age":0.,"life":ARMY_LIFE,"left":ARMY_LIFE,"target":null,"attack_left":.35,"kind":victim.kind,"number":victim.number}
	army.append(entry)
	_event("convert",entry.point,{"id":entry.id,"kind":entry.kind,"number":entry.number,"echo":true})

func _nearest_enemy(point:Vector3):
	var best=null
	var distance:=INF
	for victim in arena.fighters:
		if not caster.can_hit(victim) or held(victim):continue
		var gap:float=point.distance_squared_to(victim.position)
		if gap<distance:
			distance=gap
			best=victim
	return best

func _advance_army(dt:float):
	for index in range(army.size()-1,-1,-1):
		army[index].age+=dt
		army[index].left=maxf(0.,ARMY_LIFE-float(army[index].age))
		if army[index].left<=0.:army.remove_at(index)
	for member in army:
		member.attack_left=maxf(0.,float(member.attack_left)-dt)
		var victim=member.target
		if not is_instance_valid(victim) or not caster.can_hit(victim) or held(victim):
			victim=_nearest_enemy(member.point)
			member.target=victim
		if not is_instance_valid(victim):continue
		var here:Vector3=member.point
		var goal:Vector3=victim.position
		var gap:=here.distance_to(goal)
		if gap>1.3:
			var step:=here.move_toward(goal,ARMY_SPEED*dt)
			# Flies can rise around scenery; their attacks still require sight.
			if arena.ray(here+Vector3.UP,step+Vector3.UP).is_empty():member.point=step
			else:member.point=here.move_toward(Vector3(here.x,maxf(here.y,goal.y)+2.,here.z),ARMY_SPEED*dt)
		if member.point.distance_to(goal)>1.9 or member.attack_left>0.:continue
		if not arena.ray(member.point+Vector3.UP,goal+Vector3.UP).is_empty():continue
		member.attack_left=ARMY_INTERVAL
		victim.take(caster,ARMY_DAMAGE,0.,true,member.point,0)
		_event("minion_attack",member.point,{"id":member.id,"to":goal})

func _event(type:String,point:Vector3,extra:Dictionary={}):
	var event:Dictionary={"type":type,"point":point}
	event.merge(extra,true)
	events.append(event)
	if events.size()>128:events.pop_front()
