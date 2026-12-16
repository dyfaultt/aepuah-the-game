extends RefCounted
## A fighter owns this state. Helpers are targetable projections, never roster
## entries. Typing is untimed. Deliveries use match time.
const POWERS=preload("res://vibe_powers.gd")
const VISUALS=preload("res://vibe_fx.gd")
const LIFE:=25.
const REGEN_PER_SECOND:=2.5
const ARMOR_TIME:=12.
const REBOOT:=5.
const ATTACK_RANGE:=65.
const ATTACK_SPEED:=45.
const ATTACK_TICKS:=6
const ATTACK_DAMAGE:=7.
const ATTACK_INTERVAL:=.6
const SEEK_RANGE:=90.
const NIGHT_SEEK_RANGE:=34.
const SEEK_SPEED:=36.
const RETURN_SPEED:=14.
const RETURN_MIN:=1.15
const CARRY_HEIGHT:=.90
const SOLO_SCALE:=.7
const OVERDRIVE_SCALE:=1.35
const MELEE=[
	["TAP",.36,1.8,"arc",56.,6.,"hand_l"],
	["CLACK",.40,1.9,"arc",54.,7.,"hand_r"],
	["CRACK",.46,2.0,"arc",58.,8.,"hand_l"],
	["CLOSE LID",.63,2.1,"arc",65.,12.,"hand_r"]]
var a
var p
var hacks
var hack_fx
var _hack_select:=false
var _effect:=0
var _tick:=0
var suit
var armor
var visuals
var _drive_sound:=false
var _last_shot:=0.
var _lock_sound:=false
var audio
var pos:=[Vector3.ZERO,Vector3.ZERO]
var hp:=[LIFE,LIFE]
var respawn:=[0.,0.]
var shield:=0.
var typing:=false
var typed:=""
var error:=""
var notice:=""
var notice_time:=0.
var _keys:={}
var _carrying:=false
var _box
var _courier:=-1
var _route:=Vector3.ZERO
var _travel:=0.
var _return_age:=0.
var _base:=Vector3.ZERO
var _lift:=0.
var _rest_height:=0.
var _ground_mesh:Mesh
var _beacon_pose:=Transform3D.IDENTITY
var _emblem_y:=0.
var _emblem_range:=0.
var _beacon_range:=0.
var _enemy
var _elapsed:=0.
var _hits:=0
var _next_hit:=0.
var _pursuit:=Vector3.ZERO
var _preferred
var _priority:=0.
var framing:=0.
var cue:=""
var cue_age:=1.

func _init(actor):
	a=actor
	p=POWERS.new(a)
	hacks=preload("res://quick_hacks.gd").new(a)
	suit=preload("res://codex_suit.gd").new(a)
	armor=preload("res://codex_armor.gd").new(a)
	visuals=VISUALS.new(a)
	hack_fx=preload("res://hack_fx.gd").new(a)
	audio=preload("res://vibe_audio.gd").new(a.fx)

func reset():
	cancel_input()
	_keys.clear()
	_drop()
	_enemy=null
	_preferred=null
	_priority=0.
	framing=0.
	cue=""
	cue_age=1.
	hp.fill(LIFE)
	respawn.fill(0.)
	shield=0.
	notice=""
	notice_time=0.
	a.model.vibe_smack=false
	p.reset()
	hacks.reset()
	hack_fx.reset()
	_hack_select=false
	_effect=0
	_tick=0
	suit.reset()
	armor.reset()
	_drive_sound=false
	_lock_sound=false
	_last_shot=0.
	visuals.reset()
	audio.reset()
	_home()

func event(label:String,source:Vector3,dest:Vector3):
	visuals.event(label,source,dest)
	if label=="zap" and a.arena.lan_match and a.arena.lan.hosting:a.arena.lan_match.replica.vibe.zap(source,dest)
	if a.human and not a.arena.autoplay:
		if label in ["blink","deploy","ult"]:
			_cue(label)
		elif label=="shield" and shield<=0.:_cue("parry")
		elif label in ["ko","reboot"] and cue_age>.58 and a.ult<=0.:_cue(label)
	audio.play(self,label)

func _cue(label:String):
	cue=label
	cue_age=0.

func say(words:String,duration:=1.55):
	notice=words
	notice_time=duration

func can_start_ultimate()->bool:
	return not a.gear.flight.on and _courier<0 and _enemy==null and not p.busy() and hp.min()>0.

func available(i:int)->bool:
	return hp[i]>0. and i!=_courier and (i!=1 or (_enemy==null and not p.busy()))

func free_agents()->int:
	return int(available(0))+int(available(1))

func remember(t):
	_preferred=t
	_priority=2.4

func nearest(radius:float,basic:=false,prefer_recent:=true,fighters_only:=false):
	var best=null
	var distance:=radius*radius
	for b in a.arena.fighters:
		if not a.can_hit(b) or b.twister or (fighters_only and b.summon_type!=""):continue
		var diff:Vector3=b.position-a.position
		if basic and not a.in_height(diff.y):continue
		var d:float=a.flat(diff).length_squared() if basic else diff.length_squared()
		var focused:bool=prefer_recent and b==_preferred and _priority>0.
		if d>radius*radius or (d>distance and not focused):continue
		if not a.arena.sees(a,b):continue
		if focused:return b
		distance=d
		best=b
	return best

func cancel_input():
	_keys.clear()
	typing=false
	typed=""
	error=""

func interrupted():
	hacks.cancel()
	if typing:say("Prompt interrupted")
	cancel_input()

func _open():
	if hacks.selecting:return
	if suit.active:
		say("Suit active",.85)
		return
	if not a.ready_to_act() or a.silence>0. or a.ult>0. or a.gear.flight.on:
		say("Terminal unavailable",.72)
		return
	cancel_input()
	a._clear_weave()
	a.dash_buffer=0.
	a.walk=Vector3.ZERO
	a.want_run=false
	a.mantle.held=false
	a.velocity.x=0.
	a.velocity.z=0.
	if a==a.arena.player:
		a.arena.mouse_attack=false
		a.arena.trigger_r=false
		a.arena.shift_pressed=false
		a.arena.last_shift=-1000
	typing=true
	audio.play(self,"open")

# Local and LAN players use the same bindings. Only the committed
# option is sent over the network, never a client-selected victim.
func hack_input(e:InputEvent)->int:
	if not e.is_pressed() or e.is_echo():return 0
	if e is InputEventKey:
		var key:int=e.physical_keycode if e.physical_keycode else e.keycode
		match key:
			KEY_ESCAPE:return -1
			KEY_1,KEY_KP_1:return 1
			KEY_2,KEY_KP_2:return 2
			KEY_3,KEY_KP_3:return 3
	elif e is InputEventJoypadButton:
		match e.button_index:
			JOY_BUTTON_B:return -1
			JOY_BUTTON_DPAD_LEFT:return 1
			JOY_BUTTON_DPAD_UP:return 2
			JOY_BUTTON_DPAD_RIGHT:return 3
	return 0

# Text entry consumes all bindings including S, E, H, A, C and T. A held
# letter remains masked from movement until the corresponding release.
func input(e:InputEvent)->bool:
	if not a.active():return false
	var key:=0
	if e is InputEventKey:
		key=e.physical_keycode if e.physical_keycode else e.keycode
		if not e.pressed:_keys.erase(key)
	if hacks.selecting:
		var choice:=hack_input(e)
		if choice!=0:
			a.arena.pad=e is InputEventJoypadButton
			if choice<0:hacks.cancel()
			else:hacks.select(choice)
			return true
		if key in [KEY_E,KEY_X,KEY_F,KEY_R,KEY_G,KEY_H,KEY_Z]:return true
		if e is InputEventJoypadButton and e.button_index in [JOY_BUTTON_X,JOY_BUTTON_RIGHT_SHOULDER]:return true
	if typing:
		if e is InputEventKey and e.pressed:
			if e.is_echo() and key!=KEY_BACKSPACE:return true
			if key==KEY_ESCAPE:cancel_input()
			elif key in [KEY_ENTER,KEY_KP_ENTER]:submit()
			elif key==KEY_BACKSPACE:
				typed=typed.left(-1)
				error=""
				event("type",a.position,a.position)
			elif not (e.meta_pressed or e.ctrl_pressed or e.alt_pressed):
				var letter:int=e.unicode if e.unicode else key
				if ((letter>=65 and letter<=90) or (letter>=97 and letter<=122)) and typed.length()<18:
					_keys[key]=true
					if error!="":typed=""
					typed+=String.chr(letter).to_lower()
					error=""
					event("type",a.position,a.position)
		elif e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B:cancel_input()
		return true
	if key==KEY_X and e.pressed and not e.is_echo():
		_open()
		return true
	if key==KEY_R and e.pressed and a.charge>=99.99 and not can_start_ultimate():
		say("Suit active" if suit.active else "Land first" if a.gear.flight.on else "Waiting for agents",.9)
		return true

	return false

func masks(key:int)->bool:
	return typing or _keys.has(key)

# The next prompt can start immediately. Check the assignment both while
# drawing the laptop and at submission, since an agent can return as we type.
func command_blocked(command:String)->String:
	match command:
		"shield":
			if shield>0.:return "Shield already active"
			if not available(0):return "Claude unavailable"
		"seek":
			if _courier>=0:return "Delivery in progress"
			if free_agents()==0:return "Both agents busy"
		"attack","flight":
			if not available(1):return "Codex unavailable"
			if command=="flight" and suit.cooldown>0.:return "Suit cooling down"
	return ""

func submit():
	if not typing:return
	if a.silence>0. or not a.active() or a.stun>0. or a.item_busy():
		interrupted()
		return
	error=command_blocked(typed)
	if error.is_empty():
		match typed:
			"shield":
				shield=ARMOR_TIME
				say("Shield online")
			"seek":
				if seek(0 if available(0) else 1):say("Retrieving loot")
				else:error="No visible loot within %d m"%SEEK_RANGE
			"attack":
				if attack():say("Codex dispatched")
				else:error="No enemy within %d m"%ATTACK_RANGE
			"flight":
				if not p.flight():error="Suit unavailable"
			_:error="Try shield, seek, attack or flight"
	if error!="":
		a.fx.audio("vc_glitch",-12.,1.65)
		return
	_cue(typed)
	typing=false
	event("enter",a.position,a.position)
	typed=""

func absorb()->bool:
	if shield<=0.:return false
	shield=0.
	a.fx.ring(a.position,1.65,a.fx.ORANGE,.28)
	a.fx.burst(a.position+Vector3.UP,a.fx.ORANGE,16)
	event("shield",a.position,a.position)
	say("Hit absorbed")
	return true

func attack()->bool:
	if not available(1):return false
	_enemy=nearest(ATTACK_RANGE,false,false)
	if _enemy==null:return false
	_elapsed=0.
	_hits=0
	_next_hit=.20
	_pursuit=pos[1]
	event("attack",_pursuit,_enemy.position+Vector3.UP)
	return true

func _chase(dt:float):
	_elapsed+=dt
	if not is_instance_valid(_enemy) or not a.can_hit(_enemy) or _elapsed>6. or not a.arena.sees(a,_enemy):
		_enemy=null
		return
	var aim:Vector3=_enemy.position+Vector3.UP*1.2
	var side:Vector3=_enemy.basis.x*(.44 if _hits%2 else -.44)
	# Pull back between pulses and dive in again at contact. Time the
	# next strike from actual contact, even if the first flight was long.
	var windup:=sin(PI*clampf((_next_hit-_elapsed)/ATTACK_INTERVAL,0.,1.)) if _hits>0 else 0.
	var offset:=side*(1.+windup)+Vector3.UP*.68*windup
	_pursuit=_pursuit.move_toward(aim+offset,dt*ATTACK_SPEED)
	pos[1]=_pursuit
	if aim.distance_to(_pursuit)>.62 or _elapsed+.00001<_next_hit:return
	_enemy.take(a,ATTACK_DAMAGE,.32,false,_pursuit)
	event("zap",_pursuit,aim)
	_hits+=1
	_next_hit=_elapsed+ATTACK_INTERVAL
	if _hits>=ATTACK_TICKS:_enemy=null

# A pickup keeps its inventory identity, quantity and fresh bonus. It stays
# contestable until the helper actually arrives. On KO, release the item.
func seek(slot:int)->bool:
	if _courier>=0:return false
	var g=a.arena
	var reach:=NIGHT_SEEK_RANGE if slot==3 else SEEK_RANGE
	var limit:=reach*reach
	for box in g.pickups:
		if box.used or box.reserved>g.elapsed or box.get("moving",false) or box==g.upgrade_box:continue
		var d:float=box.at.distance_squared_to(a.position)
		if d>limit or not a.gear.wants(box.id,box.tier,false):continue
		if not g.ray(a.position+Vector3.UP,box.at+Vector3.UP*.66).is_empty():continue
		limit=d
		_box=box
	if _box==null:return false
	_courier=slot
	_travel=0.
	_route=pos[slot] if slot<2 else a.position+Vector3.UP
	return true

func _pick_up():
	var node=_box.node
	var pad:bool=_box.id in a.arena.LOOT.HEALS
	if not _box.revealed:
		_box.revealed=true
		a.stats.chests+=1
	if not pad and not _box.loose:
		a.fx.reveal(node,_box.tier,_box.id,true)
		node.mesh=null
		node.lid.hide()
		node.beacon.position.y=.64
		_box.loose=true
	# Move the actual reward, leaving the ground pad and floating UI off
	# the cargo. Restore pooled meshes and marker offsets on every exit.
	_ground_mesh=node.mesh
	_beacon_pose=node.beacon.transform
	_emblem_y=node.emblem.position.y
	_emblem_range=node.emblem.visibility_range_end
	_beacon_range=node.beacon.visibility_range_end
	node.mesh=null
	node.beacon.position=Vector3.ZERO
	node.beacon.visibility_range_end=0.
	node.emblem.position.y=0.
	node.emblem.visibility_range_end=0.
	node.emblem.visible=not pad
	_base=_box.at
	_rest_height=clampf(_beacon_pose.origin.y,.5,1.)
	_lift=_rest_height
	node.position=_base+Vector3.UP*_lift
	_route=node.position+Vector3.UP*CARRY_HEIGHT
	_carrying=true
	_return_age=0.
	_box.moving=true
	a.arena.loot_dirty=true
	if a.human:a.fx.audio("vc_link",-10.,1.28)

func _drop():
	if _carrying:
		var node=_box.node
		node.position=_box.at
		node.mesh=_ground_mesh
		node.beacon.transform=_beacon_pose
		node.beacon.visibility_range_end=_beacon_range
		node.emblem.position.y=_emblem_y
		node.emblem.visibility_range_end=_emblem_range
		node.emblem.show()
		_ground_mesh=null
		_box.moving=false
		_carrying=false
		a.arena.loot_dirty=true
	_box=null
	_courier=-1

func _landing_spot()->Vector3:
	var g=a.arena
	var spot:Vector3=a.position+a.facing*1.22+a.basis.x*.47
	if g.ray(a.position+Vector3.UP,spot+Vector3.UP):spot=a.position
	var floor_hit=g.ray(spot+Vector3.UP*.25,spot-Vector3.UP*120.)
	if a.is_on_floor() and (not floor_hit or absf(floor_hit.position.y-a.position.y)>.55):
		spot=a.position
		floor_hit=g.ray(spot+Vector3.UP*.25,spot-Vector3.UP*120.)
	return Vector3(spot.x,(floor_hit.position.y if floor_hit else 0.)+.11,spot.z)

func _return_step(landing:Vector3,dt:float)->Vector3:
	# Track the player without snapping the item when they teleport.
	# Short deliveries get a minimum amount of screen time.
	var left:=maxf(RETURN_MIN-_return_age,dt)
	var speed:=minf(RETURN_SPEED,_base.distance_to(landing)/left)
	_base=_base.move_toward(landing,dt*speed)
	_return_age+=dt
	var eta:=maxf(RETURN_MIN-_return_age,_base.distance_to(landing)/RETURN_SPEED)
	var lift:=lerpf(_rest_height,1.85,smoothstep(0.,.48,_return_age)*smoothstep(0.,.52,eta))
	var low:=_base+Vector3.UP*CARRY_HEIGHT
	var ceiling=a.arena.ray(low,low+Vector3.UP*(lift+.22))
	if ceiling:lift=minf(lift,maxf(0.,ceiling.position.y-low.y-.21))
	_lift=move_toward(_lift,lift,dt*6.)
	return low+Vector3.UP*_lift

func _delivery(dt:float):
	var g=a.arena
	_travel+=dt
	if _box.used or _box==g.upgrade_box or _travel>18. or (_courier==3 and (a.ult<=0. or p.sub_hp[1]<=0.)):
		_drop()
		return
	var target:Vector3=_landing_spot() if _carrying else _box.at+Vector3.UP*(CARRY_HEIGHT+clampf(_box.node.beacon.position.y,.5,1.))
	var next:=_return_step(target,dt) if _carrying else _route.move_toward(target,dt*SEEK_SPEED)
	if _route.distance_squared_to(next)>.000001 and g.ray(_route,next):
		_drop()
		say("Route blocked")
		return
	_route=next
	if _courier<2:pos[_courier]=_route
	else:p.sub_pos[1]=_route
	if not _carrying:
		if _route.distance_to(target)>.01:return
		if _box.reserved>g.elapsed:_drop()
		else:_pick_up()
		return
	var node=_box.node
	node.position=_route-Vector3.UP*CARRY_HEIGHT
	node.beacon.rotation.y+=dt*2.6
	node.beacon.scale=Vector3.ONE*(1.+smoothstep(2.,18.,_base.distance_to(target))*.85)
	if _return_age<RETURN_MIN or _base.distance_to(target)>.01 or _lift>_rest_height+.02:return
	_box.at=target
	_box.reserved=g.elapsed+3.
	event("delivered",_route,target)
	say("Delivered   /   "+g.LOOT.title(_box.id))
	if a.human:a.fx.audio("loot",-5.,1.22)
	_drop()

func _home():
	for i in 2:
		var side:=1. if i else -1.
		var flight:=smoothstep(.72,1.4,suit.age)*smoothstep(.0,.54,suit.left)
		var lateral:Vector3=a.basis.x.lerp(a.facing.cross(Vector3.UP),maxf(framing,flight))
		pos[i]=a.position+lateral*side*(.68+.025*framing+.35*flight)+Vector3.UP*(1.57+.08*sin(a.arena.elapsed*3.+PI*i)+framing*.025)+a.basis.z*.06

func _volley():
	if a.hitting<=0. or a.model.vibe_smack:return
	var fraction:float=a.action_fraction()
	var out:=smoothstep(.08,.46,fraction)*(1.-smoothstep(.46,.97,fraction))
	var center:float=a.attack_range-a.attack_width if a.attack_shape=="circle" else a.attack_range
	if is_instance_valid(a.aim_target):center=minf(center,a.position.distance_to(a.aim_target.position))
	for i in 2:
		if not available(i) or (a.combo<2 and i!=a.combo and available(a.combo)):continue
		var aim:Vector3=a.position+Vector3.UP*(1.1+.35*sin(PI*out))+a.attack_dir*center
		pos[i]=pos[i].lerp(aim+a.attack_dir.cross(Vector3.UP)*(.23 if i else -.23),out)

func step_for(beat:int)->Array:
	if not suit.active and free_agents()==0:return MELEE[beat]
	return a.MOVES.STRINGS[3][beat]

# The two primary agents heal even on assignment and during Overdrive.
# An offline agent stays at zero until its full reboot completes.
func recover_agents(dt:float):
	for i in 2:
		if respawn[i]<=0.:
			if hp[i]>0.:hp[i]=minf(LIFE,hp[i]+REGEN_PER_SECOND*dt)
			continue
		respawn[i]=maxf(0.,respawn[i]-dt)
		if respawn[i]<.00001:
			hp[i]=LIFE
			respawn[i]=0.
			event("reboot",pos[i],pos[i])

func update(dt:float):
	cue_age+=dt
	framing=move_toward(framing,1. if typing else 0.,dt*5.7)
	notice_time=maxf(0.,notice_time-dt)
	shield=maxf(0.,shield-dt)
	_priority=maxf(0.,_priority-dt)
	if typing and (a.item_busy() or a.silence>0. or a.stun>0.):interrupted()
	_home()
	recover_agents(dt)
	p.update(dt)
	hacks.update(dt)
	suit.update(dt)
	if (hacks.selecting or (hacks.effect and hacks.age<.72 and _enemy==null and _courier!=1 and not suit.active)) and is_instance_valid(hacks.target):
		var hold:float=smoothstep(0.,.27,hacks.TIMEOUT-hacks.left) if hacks.selecting else 1.-smoothstep(.25,.72,hacks.age)
		var forward:Vector3=a.flat(hacks.target.position-a.position).normalized()
		pos[1]=pos[1].lerp(a.position+Vector3.UP*2.01+forward*.68+forward.cross(Vector3.UP)*1.37,hold)
	if _enemy!=null:_chase(dt)
	if _courier>=0:_delivery(dt)
	_volley()
	visuals.update(self,dt)
	audio.update(a)

func damage(slot:int,amount:float):
	if slot==1 and suit.active:return
	var life=hp if slot<2 else p.sub_hp
	var index:=slot if slot<2 else slot-2
	if life[index]<=0.:return
	var at:Vector3=pos[index] if slot<2 else p.sub_pos[index]
	life[index]=maxf(0.,life[index]-amount)
	a.fx.burst(at,Color("ff944e") if slot==0 else Color("57caff"),4)
	if life[index]>0.:return
	if slot<2:
		respawn[slot]=REBOOT
		if slot==1:_enemy=null
		say(("Claude" if slot==0 else "Codex")+" rebooting")
	if _courier==slot:_drop()
	p.knockout(slot)
	event("ko",at,at)

# Helpers use the same swept footprint and wall test as the attack.
func hit_helpers(src,center=null,radius:=0.,amount:=0.):
	if not src.can_hit(a):return
	for i in (6 if a.ult>0. else 2):
		if i==1 and suit.active:continue
		if (hp[i] if i<2 else p.sub_hp[i-2])<=0.:continue
		var at:Vector3=pos[i] if i<2 else p.sub_pos[i-2]
		var start:Vector3=src.position+Vector3.UP
		if center==null:
			if not src.covers(at-Vector3.UP,.27):continue
		else:
			start=center+Vector3.UP
			if start.distance_squared_to(at)>(radius+.27)*(radius+.27):continue
		if a.arena.ray(start,at).is_empty():
			damage(i,src.attack_damage if center==null else amount)

# Called after the current animation has positioned the rig on every peer.
func presentation(dt:float):
	armor.update(suit,dt)
	suit.display(dt)
	hack_fx.update(hacks,dt)
	if a!=a.arena.player:return
	if hacks.selecting and not _hack_select:a.fx.audio("vc_scan",-6.,1.24)
	_hack_select=hacks.selecting
	if hacks.effect!=_effect:
		_effect=hacks.effect
		if _effect==1:a.fx.audio("vc_shield",-5.,1.27)
		if _effect==2:a.fx.audio("vc_glitch",-5.,.78)
		if _effect==3:
			a.fx.audio("vc_quit",-4.,1.07)
			a.fx.audio("vc_zap",-4.,.73)
			a.arena.kick=.115
	if _effect==2 and hacks.ticks>_tick:a.fx.audio("vc_zap",-8.,.91+.05*hacks.ticks)
	_tick=hacks.ticks
	if suit.active:
		if not _drive_sound:
			_drive_sound=true
			a.fx.audio("vc_scan",-6.,1.24)
			a.fx.audio("vc_link",-4.,.72)
		if suit.age>=.61 and not _lock_sound:
			_lock_sound=true
			a.fx.audio("vc_deploy",-5.,.93)
			a.fx.audio("drive_up",-4.,.85)
		if suit.salvo_age<_last_shot and suit.salvo_age<.22:
			a.fx.audio("vc_zap",-4.,.78)
			a.fx.audio("launch_pop",-6.,1.29)
		_last_shot=suit.salvo_age
	elif _drive_sound:
		_drive_sound=false
		_lock_sound=false
		_last_shot=0.
		a.fx.audio("vc_complete",-6.,1.16)
