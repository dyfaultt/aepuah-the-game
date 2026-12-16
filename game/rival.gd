extends CharacterBody3D
# Both the player and AI rivals use these movement, ability and hit rules.
var arena
var stats:Dictionary
var contributors:Dictionary
var gear
var summoner
var quarry
var summon_type:=""
var fx
var model
var kind=0
var number=0
var human=false
var pose_action:="idle"
var pose_fraction:=0.
var alive=true
var hp=100.
var stamina=100.
var charge=25.
const POWERS=preload("res://powers.gd")
var levels:=[1,1,1]
var webs:=1
var helper_damage:=0.
var manual_helper:=false
var helper_duration:=.46
var glow_time:=0.
var shield
var column
var glow

var cds=[0.,0.]
var ult=0.
var ult_age:=99.
var invul=0.
const CHAIN=preload("res://hit_chain.gd")
var hit_chain:=CHAIN.new()
var air_carry:=0.
var air_float:=0.
var _stun:=0.
# Other effects (a guard break, parry or freeze) keep their own lifetime.
var stun:float:
	get:return maxf(_stun,hit_chain.left)
	set(value):_stun=value
var shove=Vector3.ZERO
var hitting=0.
var hit_cool=0.
var guard=false
var guard_age=0.
var rewarded_dodge:=false
var dodge=0.
var dodge_dir=Vector3.ZERO
var mantle=preload("res://mantle.gd").new()
var dash_buffer:=0.
var requested_dir:=Vector3.ZERO
var combo=0
var landing=false
var duel:=preload("res://dylan_combat.gd").new()
var braeden:=preload("res://braeden_combat.gd").new()
var casting=0.
var anchor=Vector3.ZERO
var swing=0.
var rope_length=0.
var rope
var web:=preload("res://web_swing.gd").new()
var web_coast:=false
var web_chain:=false
var aura=0.
var halo
var double_halo
var last_can=Vector3.ZERO
var tick=0.
const TWISTER=preload("res://iggy_ultimate.gd")
var heel_cast
var twister
var helper
var helper2
var flying=0.
var endpoint=Vector3.ZERO
var from_point=Vector3.ZERO
var fine_tick=0.
var next_think=0.
var destination=Vector3.ZERO
var rival
var want_run=false
var walk=Vector3.ZERO
var facing=Vector3.FORWARD
var angle_bias=1.
var pickup_time=0.
var buff=0.
var health:=preload("res://health_feedback.gd").new()
const HEALTH_MARKER=preload("res://health_marker.gd")
var backing:HEALTH_MARKER
var color:Color
var walk_age=0.
var spawn_delay=0.
var opening=false

# A pool slot owns its collider, model, health bar and persistent helpers.
# Only the four leads change roles between rounds.
var path:Array[Vector2i]=[]
var path_cursor:=0
var renew_at:=0.
var sees_player:=false
var spare_toss
var bar_height:=0.
func setup(game,index:int,who:int,p:Vector3,controlled:=false):
	arena=game
	fx=arena.fx
	kind=who
	style=mini(4,kind)
	number=index
	human=index==0 or controlled
	pose_action="idle"
	pose_fraction=0.
	transform=Transform3D(Basis.IDENTITY,p)
	if not model:
		floor_snap_length=.3
		floor_max_angle=.89
		collision_layer=2
		collision_mask=1
		var c=CollisionShape3D.new()
		var shape=CapsuleShape3D.new()
		shape.radius=MOVES.BODY_RADIUS
		shape.height=[1.94,2.1,1.88,1.7,1.97][style]
		bar_height=shape.height+.32
		c.shape=shape
		c.position.y=shape.height*.5
		add_child(c)
		model=preload("res://avatar.gd").new()
		add_child(model)
		model.default_extra=kind>=4
		color=[fx.ORANGE,fx.PINK,fx.LIME,fx.MINT,Color("ff5164"),Color("3cdfbc"),Color("ffcf43"),Color("ae68ff")][kind]
		backing=HEALTH_MARKER.new()
		add_child(backing)
		backing.position.y=bar_height
		backing.tint(color)
		if kind==0:
			spare_toss=TOSS.new()
			spare_toss.node=model.make_barbell(fx.props)
			spare_toss.node.hide()
		if kind==3:
			helper=fx.ghost(self,Color("ffab25"))
			helper.position=Vector3(-.74,1.42,0)
			helper2=fx.ghost(fx.props,fx.MINT,false)
	model.setup(kind)
	if kind>=4:model.set_variant((index-4)/4)
	if gear:gear.close()
	gear=preload("res://gear.gd").new()
	gear.setup(self)
	_reset_state()
	angle_bias=1. if randf()>.5 else -1.
	charge=30. if human else randf_range(0.,25.)
	if not human:
		next_think=randf()*.19

	show()

func _reset_state():
	hit_chain.clear()
	air_carry=0.
	air_float=0.
	manual_helper=false
	mantle.reset()
	duel.reset()
	if kind==0:web=preload("res://web_swing.gd").new()
	dash_buffer=0.
	contributors.clear()
	stats={"actor":self,"number":number,"kind":kind,"name":arena.NAMES[kind] if kind<4 else "ROOKIE %02d"%(number+1),
		"kills":0,"damage":0.,"taken":0.,"healing":0.,"chests":0,"distance":0.,"survived":0.,
		"parries":0,"casts":0,"hits":0,"dodges":0,"ultimates":0,"assists":0,"upgrades":0,"checkins":0}
	levels=[1,1,1]
	webs=1
	helper_damage=0.
	glow_time=0.
	if shield:shield.reset()
	if column:column.hide()

	velocity=Vector3.ZERO
	walk=Vector3.ZERO
	want_run=false
	facing=Vector3.FORWARD
	alive=true
	hp=100.
	health.reset()
	stamina=100.
	cds[0]=0.
	cds[1]=0.
	ult=0.
	ult_age=99.
	invul=0.
	stun=0.
	shove=Vector3.ZERO
	hitting=0.
	hit_cool=0.
	guard=false
	guard_age=0.
	guard_until=0.
	dodge=0.
	dodge_dir=Vector3.ZERO
	dodge_duration=.53
	combo=0
	landing=false
	casting=0.
	anchor=Vector3.ZERO
	swing=0.
	rope_length=0.
	web_coast=false
	web_chain=false
	aura=0.
	halo=null
	double_halo=null
	last_can=Vector3.ZERO
	tick=0.
	clear_twister()
	flying=0.
	endpoint=Vector3.ZERO
	from_point=Vector3.ZERO
	fine_tick=0.
	next_think=0.
	rival=null
	pickup_time=0.
	buff=0.
	walk_age=0.
	spawn_delay=0.
	_clear_weave()
	opening=false
	lunge=0.
	airtime=0.
	air_dash=false
	reset_air_actions()
	attack_buffer=false
	parry_time=0.
	parry_end=0.
	sequence=0
	landed=0
	hit_length=.4
	attack_range=0.
	attack_half=0.
	attack_width=0.
	attack_damage=0.
	attack_shape="arc"
	attack_dir=Vector3.FORWARD
	aim_target=null
	cue=null
	contact_done=true
	move_title=""
	limb=""
	previous_limb=Vector3.ZERO
	impact_pause=0.
	waves.clear()
	dust_clock=0.
	projectile=null
	assistants.clear()
	sees_player=false
	path.clear()
	path_cursor=0
	renew_at=0.
	backing.hide()
	if helper:
		helper.hide()
		helper2.hide()
	braeden.reset(self)

func xz()->Vector2:return Vector2(position.x,position.z)
func is_swarm()->bool:return kind==2 and ult>0.
func basic_step(index:int)->Array:return MOVES.BRAEDEN_SWARM[index] if is_swarm() else MOVES.STRINGS[style][index]
func active()->bool:
	if not alive or spawn_delay>0:return false
	if arena.lan_match:return kind!=0 or not arena.lan_match.occupied()
	return not (human and arena.mode=="stall")


# Guest bodies follow snapshots and never run move_and_slide locally. Use
# the host's floor bit for presentation while keeping collision authoritative.
func visual_grounded()->bool:
	return arena.lan_match.replica.grounded(self) if arena.lan_match else is_on_floor()

func can_hit(other)->bool:
	if other==self or not other.active():return false
	if summon_type!="":return other==quarry
	if other.summon_type=="cop":return other.summoner!=self
	if other.summon_type=="shadow":return other.quarry==self
	return true

func item_busy()->bool:
	return twister!=null or mantle.active or gear.frozen>0. or gear.flight.slamming or (gear.flight.on and gear.active=="flag") or arena.apocalypse.busy(self) or arena.apocalypse.held(self)

func ready_to_act()->bool:return active() and not item_busy() and stun<=0 and dodge<=0 and casting<=0 and hitting<=0 and swing<=0 and not guard
func gain(q:float):
	if ult<=0:charge=minf(100.,charge+q*gear.stats)

func power(slot:int,label:String)->float:
	return POWERS.STATS[kind][slot][label][levels[slot]]

func upgrade(slot:int)->bool:
	if kind>=4 or slot<0 or slot>=3 or levels[slot]>=3:return false
	stats.upgrades+=1
	levels[slot]+=1
	if kind==0 and slot==0:
		webs+=1
		cds[0]=minf(cds[0],power(0,"Recharge")/gear.stats)
	if kind==2 and slot==0:refresh_cloud()
	glow_time=1.2
	fx.level_up(self)
	if human:
		arena.announce(POWERS.NAMES[kind][slot]+"   /   LV "+str(levels[slot]),1.2)
		fx.audio("loot",-1,1.35)
	return true

func refresh_webs():
	webs=levels[0]
	cds[0]=0.

func defend(on:bool):
	on=on and not item_busy() and stun<=0 and dodge<=0 and hitting<=0 and casting<=0 and swing<=0 and stamina>2.
	if on and not guard:
		_clear_weave()
		guard_age=0.
		if not shield:
			shield=preload("res://guard_shell.gd").new()
			add_child(shield)
			shield.setup(self)
	guard=on

const MOVES=preload("res://melee.gd")
const TOSS=preload("res://toss.gd")
const PARRY_DURATION=1.
var style=0
var guard_until=0.
var queued=false
# Reserve one power until the current beat has made contact. The next
# beat is still owned by combo and queued, including the automatic cross.
const WEAVE_AT:=.62
const FOLLOW_GRACE:=.30
const SLAM_RECOVERY:=7./60.
const CAST_TIME:=.35
const ULT_CAST_TIME:=.52
var _pending_power:=-1
var _follow_left:=0.
var _slam_recovery:=0.
var _short_recovery:=false
var lunge=0.
var airtime=0.
var air_dash=false
var spent_dash=false
const GAINER_DURATION:=.89
const AIR_JUMP_SPEED:=11.4
var spent_jump:=false
var air_jump_requested:=false
var gainer_time:=0.
var attack_buffer=false
var parry_time=0.
var parry_end=0.
var sequence=0
var landed=0
var hit_length=.4
var attack_range=0.
var attack_half=0.
var attack_width=0.
var attack_damage=0.
var attack_shape="arc"
var attack_dir=Vector3.FORWARD
var aim_target
var cue
var contact_done=true
var move_title=""
var limb=""
var previous_limb=Vector3.ZERO
var dodge_duration=.53
var impact_pause=0.
var waves=[]
var dust_clock=0.
var projectile
var assistants=[]

# Keep a late tap during recovery for eight frames. Never turn a blocked
# dodge, a spent air charge or an empty stamina bar into a delayed action.
func request_dash(direction:Vector3):
	dash_buffer=0.
	if not active() or guard or landing or item_busy() or gear.flight.on or swing>0. or dodge>0. or stun>0.:return
	var air:=not is_on_floor() or velocity.y>1.
	if (air and spent_dash) or stamina<(18. if air else 22.):return
	requested_dir=direction
	if casting>0. or (hitting>0. and not air):
		dash_buffer=.14
	else:evade(direction)

func evade(direction:Vector3):
	if item_busy() or gear.flight.on:return
	var airborne=not is_on_floor() or velocity.y>1.
	if not active() or landing or stun>0. or dodge>0 or casting>0. or guard or swing>0.:return
	if airborne and spent_dash:return
	if hitting>0 and not airborne:return
	var cost=18. if airborne else 22.
	if stamina<cost:return
	if hitting>0:cancel_chain()
	else:_clear_weave()
	stamina-=cost
	attack_buffer=false
	air_dash=airborne
	dodge_dir=flat(direction).normalized() if flat(direction).length()>.05 else facing
	model.dodge_vec=basis.inverse()*dodge_dir
	if airborne:
		spent_dash=true
		dodge_duration=.275
		velocity.y=1.28
		fx.burst(position+Vector3.UP*.94,color,10)
	else:
		dodge_duration=.45 if human and not arena.autoplay else [.54,.57,.52,.50,.55][style]
		fx.dust(position,dodge_dir*8.,"dodge")
		fx.burst(position+Vector3.UP*.2,color,4)
	rewarded_dodge=false
	dodge=dodge_duration
	if human:fx.audio("miss",-6,1.75 if airborne else 1.4)

func reset_air_actions():
	spent_dash=false
	spent_jump=false
	air_jump_requested=false
	gainer_time=0.

func jump():
	if item_busy() or gear.flight.on:return
	if swing>0:return
	if duel.uppercut>0.:
		duel.buffer_jump()
		return
	if human and not is_on_floor() and ready_to_act() and not landing:
		mantle.buffered=.22
		# The next physics step checks the ledge with the latest movement
		# direction. Holding Jump can still mantle, but never spends a jump.
		air_jump_requested=kind==0 and not spent_jump and not duel.active
		return
	if not active() or guard or landing or casting>0 or stun>0 or dodge>0 or stamina<9 or not is_on_floor() or velocity.y>1.:return
	stamina-=9.
	fx.dust(position,velocity,"jump")
	velocity.y=duel.jump_speed() if kind==0 else 8.4
	if human:fx.audio("jump",-4)

func _try_air_jump():
	air_jump_requested=false
	if is_on_floor() or not ready_to_act() or landing or gear.flight.on or duel.active or duel.uppercut>0.:return
	spent_jump=true
	mantle.buffered=0.
	velocity.y=AIR_JUMP_SPEED
	gainer_time=GAINER_DURATION
	fx.burst(position+Vector3.UP*.17,color,9)
	if self==arena.player:fx.audio("drive_up",-6,1.21)

func opener_range():return basic_step(0)[2]*gear.reach()
func action_fraction():return clampf(1.-hitting/hit_length,0.,1.)
func strike():
	if duel.active or duel.uppercut>0.:
		duel.buffer_melee()
		return
	if dodge>0 and air_dash:
		attack_buffer=true
		return
	if hitting>0 or _follow_left>0.:
		buffer_follow()
		return
	if not ready_to_act() or hit_cool>0 or stamina<17 or landing:return
	landed=0
	sequence=0
	begin_beat(0)

func buffer_follow():
	if duel.active and duel.queued_leg<=0.:
		duel.buffer_melee()
		return
	if combo<3 and (_follow_left>0. or (hitting>0. and action_fraction()>.04)):
		queued=true

func _clear_weave():
	_pending_power=-1
	_follow_left=0.
	_slam_recovery=0.
	_short_recovery=false
	queued=false

func find_focus(reach:float=attack_range,shape:String=attack_shape):
	# Favor the opponent under the reticle over a closer one outside the lane.
	# Still allow deliberate strafing around a rival at arm's length.
	var best=null
	var score=INF
	for a in arena.fighters:
		if not can_hit(a):continue
		var delta=a.position-position
		var h=flat(delta)
		var dist=h.length()
		if not in_height(delta.y) or dist>reach+MOVES.BODY_RADIUS or dist<.05:continue
		var alignment=h.normalized().dot(facing)
		var line=shape=="line"
		if alignment<(.98 if line and dist>2.6 else .78 if line else .62):continue
		var rank=(1.-alignment)*(18. if line else 3.)+.07*dist
		if rank<score and arena.sees(self,a):
			best=a
			score=rank
	return best

func aimed_direction(focus,shape:String)->Vector3:
	# Use this same lock and angle limit for the live read and actual attack.
	var direction:Vector3=facing.normalized() if facing.length()>.15 else -basis.z
	if is_instance_valid(focus) and focus.active():
		var diff=flat(focus.position-position)
		var lock=diff.normalized()
		var limit=.95 if shape=="line" and diff.length()>2.6 else .50
		if diff.length()>.16 and lock.dot(direction)>limit:return lock
	return direction

func aim():
	attack_dir=aimed_direction(aim_target,attack_shape)

var footprint:=MOVES.Footprint.new()

func begin_beat(i):
	combo=i
	var step=basic_step(i)
	model.combo_stage=i
	move_title=step[0]
	limb=step[6]
	hit_length=step[1]*(1.0 if human else 1.13)
	footprint.configure(step,gear.reach())
	attack_range=footprint.reach
	attack_shape=footprint.shape
	attack_half=footprint.half
	attack_width=footprint.width
	attack_damage=step[5]
	stamina-=MOVES.COST[i]
	walk_age=0.
	hitting=hit_length
	hit_cool=hitting+.1
	contact_done=false
	_clear_weave()
	lunge=0.
	if is_swarm() and i==2:lunge=.85
	aim_target=find_focus()
	aim()
	if gear.buddy:gear.buddy.prepare()
	if aim_target!=null and kind!=3 and attack_range<3.:
		lunge=clampf(flat(aim_target.position-position).length()-1.35,0.,.32)
	previous_limb=Vector3.ZERO
	cue=fx.tell(position,attack_dir,attack_range,attack_half,color,hit_length*MOVES.RELEASE,self,attack_shape,attack_width)
	if kind==3:move_assistants(action_fraction())
	if human:fx.audio("miss",-8,[1.22,1.06,1.15,.77][combo])

func move_assistants(progress:float):
	if assistants.is_empty():
		for j in (2 if combo>=2 else 1):
			assistants.append(fx.ghost(fx.props,fx.MINT if (j+combo)%2 else fx.ORANGE))
	var out=smoothstep(.12,MOVES.RELEASE,progress)
	var center=footprint.reach-footprint.width if footprint.shape=="circle" else footprint.reach
	var casting_pos=position+Vector3.UP*1.22
	for i in assistants.size():
		var ghost=assistants[i]
		var side=-1. if (i+combo)%2 else 1.
		var lateral=attack_dir.cross(Vector3.UP)*side
		var lane=footprint.width*(.54 if assistants.size()==2 else 0.)
		ghost.position=casting_pos+attack_dir*lerpf(.24,center,out)+lateral*lerpf(.66,lane,out)
		ghost.position.y+=sin(out*PI)*.32-.42*out
		ghost.scale=Vector3.ONE*maxf(.01,.68*(1.-smoothstep(.49,.76,progress)))
		fx.spirit_alpha(ghost,1.-smoothstep(.49,.76,progress))
		ghost.look_at(arena.cam.position,Vector3.UP,true)
		if progress<.49:
			var head=ghost.position
			fx.limb_trail(head-attack_dir*.19,head,fx.MINT if side>0 else fx.ORANGE)

func clear_cue():
	if is_instance_valid(cue):fx.release(cue)
	cue=null

func clear_assistants():
	for ghost in assistants:fx.release(ghost)
	assistants.clear()

func clear_move():
	clear_cue()
	clear_assistants()

func cancel_chain():
	if gear.buddy:gear.buddy.cancel()
	clear_move()
	hit_cool=.27
	_clear_weave()
	attack_buffer=false
	hitting=0.
	contact_done=true

func interrupt_for_hit():
	# Resolve the first clean hit immediately, before the other actor's
	# physics step can deliver a swing or buffered ability of their own.
	if hitting>0. or _follow_left>0.:cancel_chain()
	else:_clear_weave()
	duel.interrupt(self)
	braeden.interrupt()
	if swing>0.:release_web()
	if human and kind==0:arena.end_web_hold()
	if heel_cast:
		heel_cast=null
		ult=0.
		ult_age=99.
	if gear.flight.on:gear.flight._stop(true)
	mantle.reset()
	web_coast=false
	web_chain=false
	casting=0.
	guard=false
	attack_buffer=false
	dash_buffer=0.
	air_carry=0.
	impact_pause=0.

func melee_step(dt):
	if hitting<=0.:return
	if stun>.25:
		cancel_chain()
		return
	hitting=maxf(0.,hitting-dt)
	if not contact_done:aim()
	if not assistants.is_empty():move_assistants(action_fraction())
	if not contact_done and action_fraction()>=MOVES.RELEASE:
		contact_done=true
		clear_cue()
		smack()
		if stun>.25:return
	# Finishers complete their whole recovery, including the barbell release.
	# A rejected request never takes away the ordinary melee continuation.
	if _pending_power>=0 and contact_done and (hitting<=0. or (combo<3 and action_fraction()>=WEAVE_AT)):
		var clear_shot:bool=kind!=0 or _pending_power!=0 or arena.web_aim.valid(arena,self,anchor)
		if stun<=0. and not item_busy() and _power_ready(_pending_power) and clear_shot and _prepare_cast(_pending_power):
			var slot:=_pending_power
			_pending_power=-1
			clear_move()
			hitting=0.
			hit_cool=.34 if combo==3 else 0.
			_follow_left=FOLLOW_GRACE if combo<3 else 0.
			_activate(slot)
			return
	if hitting>0.:return
	clear_move()
	if not _next_beat():
		_clear_weave()
		# A tap ends on beat two. Also accept a power during the short
		# cooldown between that clean ending and the next possible opener.
		_short_recovery=human and not arena.autoplay and combo==1 and stun<=0.
		hit_cool=(.34 if combo==3 else .16)+(.0 if human else randf_range(.20,.47))

func _next_beat()->bool:
	var extend=combo==0 or queued or (combo==2 and sequence>=3)
	if combo>=3 or not extend or stun>0. or stamina<MOVES.COST[combo+1]:return false
	var carry=combo==0 and queued
	begin_beat(combo+1)
	if carry:queued=true
	return true

func _resume_weave(dt:float):
	if item_busy() or stun>.25 or guard or dodge>0.:
		_clear_weave()
		return
	# Web release and the slam impact are physical events. Wait for each
	# event before starting the grace period for a fresh attack press.
	if casting>0. or swing>0. or landing:return
	if _slam_recovery>0.:
		_slam_recovery=maxf(0.,_slam_recovery-dt)
		if _slam_recovery>.00001:return
	if _next_beat():return
	_follow_left=maxf(0.,_follow_left-dt)
	if _follow_left<=0.:_clear_weave()

func flat(v:Vector3)->Vector3:return Vector3(v.x,0,v.z)

func in_height(dy:float)->bool:
	return dy<=MOVES.UP and dy>=-(MOVES.FLOOR_DOWN if is_on_floor() else MOVES.AIR_DOWN)

func covers(at:Vector3,radius:=0.)->bool:
	var diff=at-position
	return in_height(diff.y) and MOVES.overlaps(flat(diff),attack_dir,attack_shape,attack_range,attack_width,attack_half,radius)

func smack():
	if gear.buddy:gear.buddy.attack()
	fx.slash(position,attack_dir,attack_range,attack_half,color,style,combo,attack_shape,attack_width,self)
	sequence=combo+1
	if human and combo==3:fx.audio("power",-9,1.6)
	if is_swarm() and combo==3:braeden.sound("hive_finish")
	if kind==0 and combo==3:
		projectile=spare_toss
		projectile.launch(self)
		return
	var did_hit=false
	var leech_total:=0.
	var leech_strongest:=0.
	for target in arena.fighters:
		if not can_hit(target):continue
		if not covers(target.position,MOVES.BODY_RADIUS) or not arena.sees(self,target):continue
		var before=target.hp
		var clean:bool=not target.guarding(position)
		var funk_burst:bool=kind==2 and not is_swarm() and clean and target.braeden.funk_for(self)>=braeden.FUNK_MAX
		target.take(self,attack_damage+(braeden.FUNK_BURST if funk_burst else 0.),13. if combo==3 else 1.85+combo*.48,false,null,CHAIN.FINISH if combo==3 else CHAIN.MELEE)
		var loss:float=maxf(0.,before-target.hp)
		leech_total+=loss
		leech_strongest=maxf(leech_strongest,loss)
		if loss>0. and clean and kind==2 and not is_swarm():
			if funk_burst:target.braeden.consume_funk(self)
			else:target.braeden.add_funk(self)
		if target.hp<before:did_hit=true
		if stun>.25:break
	if is_swarm():braeden.leech(leech_total,leech_strongest)
	if did_hit and parry_time<=0.:confirm_hit()

func confirm_hit():
	landed+=1
	if human:
		impact_pause=.052 if combo==3 else .022
		if self==arena.player:arena.kick=.097 if combo==3 else .033
		if combo==3 and landed==4:arena.announce(move_title+"!",.69)

func parried(away:Vector3):
	duel.interrupt(self)
	braeden.interrupt()
	cancel_chain()
	parry_end=arena.elapsed+PARRY_DURATION
	parry_time=PARRY_DURATION
	stun=PARRY_DURATION
	impact_pause=0.
	guard=false
	casting=0.
	dodge=0.
	air_dash=false
	if swing>0:release_web()
	shove=away*5.
	velocity.x=0.
	velocity.z=0.
	fx.parried(self)
	if human:arena.announce("PARRIED!",.75)

func pet_hit(target,damage:float,push:float,origin:Vector3)->bool:
	if not can_hit(target):return false
	var before=target.hp
	target.take(self,damage,push,false,origin)
	return target.hp<before

func guarding(origin:Vector3)->bool:
	return guard and facing.dot(flat(origin-position).normalized())>0.

func take(src,damage:float,push:float,no_guard=false,origin=null,hit_type:=0,move_stun:=0.):
	# Dodge duration is the animation clock. Each attack owns its own
	# once-per-target tracking so other fighters cannot swallow this hit.
	if gear.trip>0. or not src.can_hit(self) or invul>0.:return
	if dodge>0.:
		if not rewarded_dodge:
			rewarded_dodge=true
			stats.dodges+=1
			gain(10)
			stamina=minf(stamina+19.,gear.max_hp())
			if kind==0 and ult>0:refresh_webs()
			if human:fx.audio("miss",-6,1.8)
		return
	var dir=flat(position-(src.position if origin==null else origin)).normalized()
	var blocked:bool=not no_guard and guarding(src.position if origin==null else origin)
	if blocked:
		if guard_age<.21:
			stats.parries+=1
			src.parried(-dir)
			damage=0.
			push=0.
			gain(14.)
			if human:arena.announce("PERFECT PARRY",.88)
		else:
			stamina=maxf(0.,stamina-damage*1.33)
			if stamina<=2.:
				stamina=0.
				guard=false
				fx.burst(position+Vector3.UP,Color("78efff"),14)
				if human or src.human:fx.audio("cut",-2,.7)
				stun=1.02
				if human:arena.announce("GUARD BROKEN",.85)
			else:
				push*=.28
				damage*=.14
		if shield:shield.impact(stamina/gear.max_hp(),not guard)
		if human or src.human:fx.audio("guard",-2)
		fx.burst(position+Vector3.UP*1.22,fx.GOLD,6)
	if kind==3 and (aura>0 or ult>0) and facing.dot(-dir)>-.18:
		var residual=1.-power(0,"Damage blocked")*.01
		damage*=residual
		push*=residual
	if damage<=0:return
	damage*=src.gear.hit(self)
	if src.buff>0:damage*=1.2
	if not src.human or arena.autoplay:
		damage*=.82 if human and not arena.autoplay else [.34,.40,.61,.96][arena.phase]
	var loss=minf(hp,damage)
	stats.taken+=loss
	var credit=src.summoner if src.summon_type=="cop" else src
	if summon_type=="" and is_instance_valid(credit) and credit.summon_type=="" and credit!=self and loss>0.:
		credit.stats.damage+=loss
		credit.stats.hits+=1
		contributors[credit]=arena.elapsed
	health.lose(hp,hp-loss)
	hp=maxf(0.,hp-damage)
	model.hurt_dir=basis.inverse()*(-dir)
	model.hurt()
	if human or (is_instance_valid(credit) and credit.human) or backing.visible:
		fx.action_fx.readout.damage_bursts.push(self,loss)
	shove+=dir*push
	rival=src
	if hp>0. and loss>0. and not blocked and hit_type!=0:
		hit_chain.contact(self,src,hit_type,move_stun)
	if push>1:
		if not blocked and hit_chain.escape<=0. and hit_chain.left<=0.:_stun=maxf(_stun,.105)
		if human or src.human:fx.audio("hit",-3)
	fx.burst(position+Vector3.UP*1.2,src.color,6)
	src.gain(damage*.82)
	gain(damage*.35)
	if self==arena.player:arena.flash=.55
	if hp<=0:die(src)

func restore(amount:float):
	var recovered=maxf(0.,minf(gear.max_hp()-hp,amount))
	stats.healing+=recovered
	hp+=recovered
	health.gain(recovered)

func fined(dmg:float):
	if gear.trip>0. or dodge>0. or invul>0.:return
	stats.taken+=minf(hp,dmg)
	health.lose(hp,maxf(0.,hp-dmg))
	if human or backing.visible:fx.action_fx.readout.damage_bursts.push(self,minf(hp,dmg))
	hp=maxf(0.,hp-dmg)
	model.hurt_dir=basis.inverse()*Vector3.FORWARD.rotated(Vector3.UP,arena.elapsed*3.4)
	model.hurt()
	if self==arena.player:
		fx.audio("fine")
		arena.fined()
	if hp<=0:die(null)

func die(src):
	if not alive:return
	alive=false
	braeden.close()
	hit_chain.clear()
	for other in arena.fighters:
		if other.hit_chain.source==self:other.hit_chain.release()
	duel.interrupt(self)
	duel.reset()
	if kind==0:
		swing=0.
		web.caught=false
		web_coast=false
		web_chain=false
		if human:arena.end_web_hold()
	mantle.reset()
	dash_buffer=0.
	if not human and summon_type=="":arena.salvage(self)
	gear.close()
	_clear_weave()
	clear_move()
	if projectile:
		projectile.finish(self)
		projectile=null
	if human and is_instance_valid(src) and src.summon_type=="shadow" and src.quarry==self:
		arena.ego_death=true
	var credit=src.summoner if is_instance_valid(src) and src.summon_type=="cop" else src
	if summon_type=="":
		stats.survived=arena.elapsed
		arena.eliminations.append(stats)
		if is_instance_valid(credit) and credit!=self and credit.summon_type=="":
			credit.stats.kills+=1
		for other in contributors:
			if other!=credit and arena.elapsed-contributors[other]<=12.:other.stats.assists+=1
	if summon_type=="" and is_instance_valid(credit) and credit.human:
		arena.kills+=1
		credit.gain(18.)
		arena.announce("THEY HATED THIS!   0/10" if src.kind==2 else "BEAST MODE!" if src.kind==0 else "ELIMINATION!")
		fx.audio("loot",-4,1.15)
	fx.burst(position+Vector3.UP,color,21)
	fx.dust(position,velocity,"land")
	hide()
	if is_instance_valid(helper2):fx.release(helper2)
	clear_twister()
	if is_instance_valid(halo):fx.release(halo);halo=null
	if is_instance_valid(double_halo):fx.release(double_halo);double_halo=null
	if is_instance_valid(rope):fx.release(rope)

func _power_ready(slot:int,wait:=0.)->bool:
	if kind==2 and slot==2 and is_swarm():return arena.apocalypse.can_recast(self)
	if gear.flight.on and kind==0 and slot!=2:return false
	if kind==0 and slot==1:
		# The six-frame cooldown edge can round just above .01 seconds.
		return duel.can_stomp(self) or cds[1]<=wait+.010001
	if slot==2:return charge>=99.99 and ult<=0.
	if kind==2:return braeden.ready(slot,wait)
	if kind==0 and slot==0:
		return web_chain or webs>0 or (wait>0. and cds[0]<=wait)
	return cds[slot]<=wait+.01

func web_committed()->bool:
	return kind==0 and (swing>0. or _pending_power==0)

func can_aim_web()->bool:
	return kind==0 and not web_committed() and not landing and _power_ready(0,hitting) and (ready_to_act() or (active() and hitting>0. and stun<=.25 and not item_busy()))

func stop_web():
	if _pending_power==0:_pending_power=-1
	if swing>0.:release_web()

func clear_twister():
	heel_cast=null
	if twister:
		twister.clear()
		twister=null

func twister_target():
	var mark=arena.aimed_rival(self,power(2,"Target range")*gear.reach(),.30)
	if mark and not mark.test_move(mark.global_transform,Vector3.UP*60.):return mark
	return null

func _prepare_cast(slot:int)->bool:
	if kind==2:return braeden.prepare(slot)
	if kind!=1 or slot!=2:return true
	var mark=twister_target()
	if not mark or gear.flight.on:
		if human:arena.announce("LAND FIRST" if gear.flight.on else "AIM AT A RIVAL IN THE OPEN",.85)
		return false
	heel_cast=TWISTER.new(self,mark)
	return true

func cast(slot:int):
	if kind>=4 or slot<0 or slot>2 or not active():return
	if kind==2 and slot==1:braeden.show_teleport()
	if item_busy() or guard or landing or dodge>0. or stun>.25:return
	if duel.active:
		if slot==1:duel.buffer_leg(self)
		return
	if kind==0 and slot==0:
		if not can_aim_web():return
		var point:Vector3=arena.web_target if human and not arena.autoplay else arena.web_aim.target(arena,self)
		if not arena.web_aim.valid(arena,self,point):return
		anchor=point
	if hitting>0.:
		# Only player input is buffered. Bots still decide on their usual
		# think ticks. Recheck costs at activation, even on a late press.
		if human and not arena.autoplay and _power_ready(slot,hitting):
			_pending_power=slot
		return
	if not _power_ready(slot) or stun>0.:return
	if slot==1 and kind==0 and swing>0:release_web()
	if not ready_to_act() or not _prepare_cast(slot):return
	if _short_recovery and hit_cool>0.:
		_follow_left=FOLLOW_GRACE
	_short_recovery=false
	_activate(slot)

func _activate(slot:int):
	if kind==2 and slot==2 and is_swarm():
		if arena.apocalypse.recast(self):stats.casts+=1
		return
	if slot==2:
		charge=0.
		ult_age=0.
		ult=power(2,"Duration") if kind in [0,2] else TWISTER.DURATION if kind==1 else 8.
		stats.ultimates+=1
		stats.casts+=1
		casting=TWISTER.HEELS.DURATION if kind==1 else ULT_CAST_TIME
		model.skill=2
		if human:arena.announce("BEAST MODE!" if kind==0 else POWERS.NAMES[kind][2])
		if kind==1:return
		fx.power(self,2)
		if human:fx.audio("power")
		fx.burst(position+Vector3.UP*1.3,color,15)
		match kind:
			0:refresh_webs();cds[1]=0.;stamina=gear.max_hp()
			2:
				braeden.activate(slot)
			3:tick=0.
		return
	if kind==0 and slot==0:
		# Ground launches use stock. A clean airborne transfer keeps the
		# same charge alive without restarting its normal recharge.
		if not web_chain:
			webs-=1
			if cds[0]<=0.:cds[0]=power(0,"Recharge")/gear.stats
		web_chain=false
	elif kind==0 and slot==1:
		var follow_up:bool=cds[1]>.01 and duel.can_stomp(self)
		if not follow_up:cds[1]=duel.LEG_COOLDOWN/gear.stats
		stats.casts+=1
		casting=CAST_TIME
		model.skill=slot
		duel.leg(self,follow_up)
		return
	elif kind!=2:
		var cd=[[7.,12.],[8.,14.],[14.,10.],[12.,10.]][kind][slot]
		cds[slot]=cd/gear.stats
	stats.casts+=1
	casting=CAST_TIME
	model.skill=slot
	if human and kind!=0:fx.audio("power",-5,1.2+.13*slot)
	match kind:
		0:
			web_coast=false
			web.fire(self)
			fx.duel_event(self,"shot",model.hand_global())
			return # attachment effect plays when the tip arrives
		1:
			if slot==0:
				wave(power(0,"Wave radius"),power(0,"Damage"),15.,null,0.,true)
			else:
				arena.echo(self,arena.cast_to(position,facing,6.*gear.reach()))
		2:
			braeden.activate(slot)
		3:
			if slot==0:aura=power(0,"Duration")
			else:send_helper(false)
	fx.power(self,slot)

func release_web():
	web_coast=swing>0. and web.caught and not is_on_floor()
	if swing>0. and web.caught:fx.duel_event(self,"release",model.hand_global())
	web_chain=web_coast and human and not arena.autoplay
	swing=0.
	casting=0.
	release_line()

func release_line():
	if is_instance_valid(rope):fx.release(rope)

func send_helper(automatic:bool):
	manual_helper=not automatic
	helper_damage=power(2,"Damage per cast") if automatic else power(1,"Damage")
	var reach=power(1,"Target range")*gear.reach()
	var t=arena.closest(self,reach,.36)
	from_point=position+Vector3.UP*1.36
	endpoint=arena.cast_to(position,facing,reach*.75)+Vector3.UP
	if t!=null:endpoint=t.position+Vector3.UP
	# A nearby manual cast can connect between two melee beats.
	# Keep the full travel time at range and on automatic casts.
	helper_duration=.46 if automatic else lerpf(.34,.46,smoothstep(4.,12.,from_point.distance_to(endpoint)))
	fx.beam(from_point,endpoint,fx.MINT,helper_duration)
	flying=helper_duration

func wave(r:float,dmg:float,push:float,center=null,hold=0.,manual:=false,leech:=false):
	r*=gear.reach()
	if center==null:center=position
	fx.ring(center,r,color,.55)
	fx.burst(center+Vector3.UP*.7,color,12)
	waves.append({"manual":manual,"origin":center,"hold":hold,"radius":r,"dmg":dmg,"push":push,"age":0.,"crossed":[],"leech":leech,"total":0.,"strongest":0.})

func advance_waves(dt):
	for pulse in waves:
		pulse.age+=dt
		var reach=pulse.radius*minf(1.,pulse.age/.38)
		for a in arena.fighters:
			if not can_hit(a) or a.number in pulse.crossed:continue
			var diff=a.position-pulse.origin
			if diff.x*diff.x+diff.z*diff.z>pow(reach+MOVES.BODY_RADIUS,2.):continue
			# A pursuit stomp can catch the launched rival as they touch down
			# inside the live ring. Everyone else faces the passing edge once.
			if pulse.get("pursued")==a and not a.is_on_floor():continue
			pulse.crossed.append(a.number)
			if absf(diff.y)>1.:continue
			if arena.ray(pulse.origin+Vector3.UP,a.position+Vector3.UP).is_empty():
				var before=a.hp
				# A targeted burst can land at the defender's exact feet.
				# A zero vector has no front, so use the caster for that case.
				var origin:Vector3=position if flat(diff).length_squared()<.0025 else pulse.origin
				var blocked:bool=a.guarding(origin)
				a.take(self,pulse.dmg,pulse.push,false,origin,CHAIN.POWER if pulse.manual else 0,pulse.hold)
				if pulse.get("leech",false):
					var loss:float=maxf(0.,before-a.hp)
					braeden.leech_increment(pulse.total,pulse.strongest,loss)
					pulse.total+=loss
					pulse.strongest=maxf(pulse.strongest,loss)
				if not blocked and a.hp<before and pulse.hold>0. and a.hit_chain.left<=0. and a.hit_chain.escape<=0.:
					a.stun=maxf(a.stun,pulse.hold)
	while waves.size() and waves[0].age>=.38:waves.pop_front()

func cloud_radius()->float:return power(0,"Cloud radius")*gear.reach()

func refresh_cloud():
	if is_instance_valid(halo):
		fx.release(halo)
		halo=null
	if is_instance_valid(double_halo):
		fx.release(double_halo)
		double_halo=null
	if braeden.cloud_left>0.:double_halo=fx.ring(last_can,cloud_radius(),color,0.,true)

func specials(dt):
	if not waves.is_empty():advance_waves(dt)
	if kind==2:
		braeden.step(dt)
	if kind==3:
		fx.present(helper,aura>0 or ult>0)
		if helper.visible:
			helper.position.y=1.4+.12*sin(arena.elapsed*6.)
			helper.look_at(arena.cam.global_position,Vector3.UP,true)
		if ult>0 and tick<=0. and flying<=0.:
			send_helper(true)
			tick=power(2,"Time per cast")
		fx.present(helper2,flying>0)
		if flying>0:
			flying-=dt
			helper2.position=from_point.lerp(endpoint,1.-maxf(flying,0.)/helper_duration)
			helper2.look_at(arena.cam.global_position,Vector3.UP,true)
			if flying<=0:
				fx.burst(endpoint,fx.MINT)
				wave(2.9,helper_damage,8.,endpoint-Vector3.UP,0.,manual_helper)

func advance(dt:float):
	if not alive:return
	braeden.advance_marks(dt)
	health.advance(dt)
	if spawn_delay>0:spawn_delay-=dt
	visible=active()
	gear.advance(dt)
	if not visible:return
	if shield:shield.advance(self,dt)
	if glow_time>0.:fx.update_level(self,dt)
	if projectile and projectile.advance(self,dt):
		projectile.finish(self)
		projectile=null
	if impact_pause>0.:
		impact_pause-=dt
		return
	for i in 2:cds[i]=maxf(0.,cds[i]-dt)
	if kind==0 and webs<levels[0] and cds[0]<=.00001:
		webs+=1
		cds[0]=power(0,"Recharge")/gear.stats if webs<levels[0] else 0.
	ult_age+=dt
	ult=maxf(0.,ult-dt)
	guard_age+=dt
	walk_age+=dt
	aura-=dt
	invul-=dt
	_stun=maxf(0.,_stun-dt)
	hit_chain.advance(dt)
	air_carry=maxf(0.,air_carry-dt)
	if parry_time>0.:
		parry_time=maxf(0.,parry_end-arena.elapsed)
		if parry_time<.00001:parry_time=0.
		stun=parry_time
	if heel_cast and casting<=0.:
		heel_cast=null
		ult=0.
		ult_age=99.
	casting-=dt
	if kind==0 or duel.launched>0.:duel.step(self,dt)
	hit_cool-=dt
	if _short_recovery and hit_cool<=0.:_short_recovery=false
	dodge-=dt
	if dodge<.000001:dodge=0.
	if dodge<=0 and air_dash:
		air_dash=false
		velocity.x*=.31
		velocity.z*=.31
		if attack_buffer:
			attack_buffer=false
			strike()
	tick-=dt
	buff-=dt
	if hitting>0.:melee_step(dt)
	elif _follow_left>0.:_resume_weave(dt)
	if kind<4 or not waves.is_empty():specials(dt)
	if summon_type=="" and arena.auto_outside(self):
		fine_tick-=dt
		if fine_tick<=0:
			fine_tick=1.55 if arena.phase<3 else 1.3
			fined([3.,5.,8.,13.][arena.phase] if arena.time>0. else 24.)
			if not alive:return
	else:fine_tick=.25
	if arena.apocalypse.busy(self) or arena.apocalypse.held(self):
		walk=Vector3.ZERO
		velocity=Vector3.ZERO
		shove=Vector3.ZERO
		guard=false
		model.swarm_form=is_swarm()
		model.local_player=self==arena.player and not arena.autoplay
		model.funk_stacks=braeden.max_funk()
		pose_action="cast" if arena.apocalypse.busy(self) else "stun"
		pose_fraction=.65
		model.pose(dt,0.,false,pose_action,pose_fraction)
		return
	if twister:
		air_jump_requested=false
		gainer_time=0.
		twister.step(dt)
		return
	if not heel_cast and gear.frozen<=0. and (not human or arena.autoplay):arena.think(self,dt)
	if human and not arena.autoplay:
		if dash_buffer>0.:
			dash_buffer=maxf(0.,dash_buffer-dt)
			if stun>0. or item_busy():dash_buffer=0.
			elif casting<=0. and hitting<=0.:
				dash_buffer=0.
				evade(requested_dir)
		if not mantle.active:mantle.try_start(self,dt)
		if air_jump_requested:_try_air_jump()
		if mantle.active:
			gainer_time=0.
			mantle.step(self,dt)
			if gear.active in gear.LOOT.CAPES:gear.flight.after_move(dt)
			return
	var sprint=want_run and dodge<=0. and hitting<=0 and stamina>1. and walk.length()>.3 and not guard
	var spd=8.85 if sprint else 5.65
	if not human:spd*=.87
	if guard:spd=3.
	if hitting>0:
		spd*=[.68,.83,.66,.74,.60][style]
		if combo==3:spd*=.72
		if not is_on_floor():spd=maxf(spd,4.5)
	if kind==0 and ult>0:spd*=1.+power(2,"Speed bonus")*.01
	if kind==3 and ult>0 and walk.length()>.22 and human and not arena.autoplay and casting<=0.:ult=0.
	if kind==3 and (ult>0 or casting>0):spd=0.
	spd*=gear.stats
	if stun>0 or gear.frozen>0.:spd=0.
	if sprint and is_on_floor() and stun<=0.:stamina=maxf(0.,stamina-dt*10.)
	elif dodge<=0 and hit_cool<.22 and not guard:stamina=minf(gear.max_hp(),stamina+dt*21.*gear.stats)
	if web_coast and (is_on_floor() or dodge>0. or hitting>0. or landing or gear.flight.on or stun>0. or gear.frozen>0.):web_coast=false
	if heel_cast:
		heel_cast.jump(dt)
	elif gear.flight.on or gear.flight.slamming:
		gear.flight.motion(dt)
	elif duel.active:
		duel.grapple_motion(self,dt)
	elif duel.uppercut>0.:
		duel.cut_motion(self,dt)
	elif landing:
		duel.drop_motion(self,dt)
	elif swing>0:
		var in_flight:bool=not web.caught
		web.step(self,dt)
		if in_flight and web.caught:fx.duel_event(self,"catch",anchor)
	elif web_coast:
		web.coast(self,dt)
	else:
		var desired=walk*spd
		var accel=48. if is_on_floor() else 10.
		if dodge>0:
			var f=clampf(1.-dodge/dodge_duration,0.,1.)
			if air_dash:
				desired=dodge_dir*(4.35/dodge_duration)*(1.35-.7*f)
				accel=1200.
			elif human and not arena.autoplay:
				# Launch on the first physics frame, then decelerate into
				# the current stick direction as the roll opens up.
				var burst:float=5.05/dodge_duration*(.5+1.5*(1.-f)*(1.-f))
				desired=(dodge_dir*burst).lerp(desired,smoothstep(.71,1.,f))
				accel=2000.
			else:
				desired=dodge_dir*(4.5/dodge_duration)*(1.+.55*sin(PI*f*1.6))
				accel=160.
		elif hitting>0:
			# Blend the authored step with free movement. Damp only the component
			# running directly into a nearby foe, never strafing or backpedaling.
			if is_instance_valid(aim_target) and aim_target.active():
				var toward=flat(aim_target.position-position)
				var along=maxf(0.,desired.dot(toward.normalized()))
				desired-=toward.normalized()*along*.94*(1.-smoothstep(1.05,1.75,toward.length()))
			var u=clampf(action_fraction()/MOVES.RELEASE,0.,1.)
			desired+=attack_dir*(lunge*6.*u*(1.-u)/(.46*hit_length))*(1.-walk.length())
			accel=51. if is_on_floor() else 27.
		velocity.x=move_toward(velocity.x,desired.x,accel*dt)
		velocity.z=move_toward(velocity.z,desired.z,accel*dt)
		if not is_on_floor():
			var gravity=23.
			if air_dash:gravity=7.
			elif air_carry>0.:
				gravity=5.6
			elif hitting>0 and velocity.y<=0. and air_float<.62 and position.y>.004:
				# Whiffs only soften descent for a limited time per jump.
				# A connected aerial strike buys a separate brief suspension.
				air_float+=dt
				gravity=8.
				velocity.y=move_toward(velocity.y,maxf(velocity.y,-3.),dt*43.)
			velocity.y-=dt*gravity
			if hit_chain.linked:hit_chain.follow_air(self,dt)
	if gear.frozen>0.:
		velocity.x=0.
		velocity.z=0.
	velocity+=shove
	var air=not is_on_floor()
	var landing_speed:float=-velocity.y if web_coast else 0.
	var old_feet:=position.y
	var snap:=floor_snap_length
	if heel_cast:floor_snap_length=0.
	move_and_slide()
	floor_snap_length=snap
	# A capsule can lose its support for a frame near the edge of a
	# large elevated slab. Sweep the sole over just the distance actually
	# descended. Only catch a walkable surface that the feet passed through.
	if old_feet>.24 and old_feet-position.y>.002:
		var contact_y:Dictionary=arena.ray(Vector3(position.x,old_feet+.048,position.z),position-Vector3.UP*.012)
		if contact_y and contact_y.normal.y>.74 and contact_y.position.y>position.y+.002 and contact_y.position.y<=old_feet+.013:
			velocity.y=maxf(velocity.y,0.)
			# Keep the small skin offset. A second floor snap in the same
			# physics tick can repeat the very penetration being corrected.
			position.y=contact_y.position.y+.002
	if web_chain and (is_on_floor() or not web_coast):web_chain=false
	velocity-=shove
	shove=shove.move_toward(Vector3.ZERO,dt*30.)
	if duel.active:duel.after_move(self,dt)
	position.x=clampf(position.x,-arena.LIMIT,arena.LIMIT)
	position.z=clampf(position.z,-arena.LIMIT,arena.LIMIT)
	# The street slab spans the entire play area at y=0. A missed contact
	# during ordinary motion must not drop the player through the map.
	# The underground lift animates outside advance() before the round.
	if position.y<-.004:
		position.y=.001
		velocity.y=maxf(velocity.y,0.)
	if not is_on_floor():airtime+=dt
	if is_on_floor():
		air_float=0.
		air_carry=0.
		if hit_chain.airborne and velocity.y<=0.:
			hit_chain.airborne=false
			hit_chain.linked=false
	if is_on_floor() and air:
		if landing_speed>5.:fx.duel_event(self,"land",position)
		reset_air_actions()
		if airtime>.16:fx.dust(position,velocity,"land")
		airtime=0.
		if kind==0 and ult>0:refresh_webs();stamina=gear.max_hp()
	if landing and is_on_floor():duel.impact(self)
	var speed=flat(velocity).length()
	dust_clock-=dt
	if is_on_floor() and dodge>0. and dust_clock<=0. and arena.player.position.distance_squared_to(position)<1100.:
		dust_clock=.115
		fx.dust(position,velocity,"step")
	var look=facing if guard or casting>0 or walk.length()<.15 else walk
	if swing>0. or web_coast:
		look=flat(velocity) if speed>1. else flat(anchor-position)
	if duel.active or duel.uppercut>0.:look=duel.direction
	if hitting>0:look=attack_dir
	if gear.flight.laser>0.:look=facing
	if dodge>0:look=Vector3.ZERO
	if look.length()>.05:rotation.y=lerp_angle(rotation.y,atan2(-look.x,-look.z),dt*16.)
	var act="idle" if speed<.45 else "run"
	var pct=0.
	if guard:act="block"
	if casting>0 or (kind==3 and ult>0):
		act="cast"
		pct=clampf(1.-casting/(ULT_CAST_TIME if model.skill==2 else CAST_TIME),0.,1.)
	if swing>0:
		act="swing"
		pct=clampf(swing/.22,0.,1.)
		model.web_direction=basis.inverse()*(anchor-position-web.CHEST)
	elif duel.active:
		act="grapple"
		pct=minf(1.,duel.age/.18)
		model.web_direction=basis.inverse()*(duel.point(duel.target)-position-web.CHEST)
	elif duel.uppercut>0.:
		act="uppercut"
		pct=1.-duel.uppercut/duel.CUT_DURATION
	elif landing:
		act="stomp"
		pct=minf(1.,duel.stomp_age/duel.DROP_POSE)
	if hitting>0:act="hit";pct=action_fraction()
	if dodge>0:act="airdash" if air_dash else "dodge";pct=1.-dodge/dodge_duration
	if gear.flight.slamming:act="dive"
	elif gear.flight.on and act in ["idle","run"]:act="cape";pct=clampf(speed/12.,0.,1.)
	if hit_chain.left>0. or stun>0.18 or gear.frozen>0.:act="stun"
	if duel.launched>0. and gear.frozen<=0.:
		act="launched"
		pct=1.-duel.launched/duel.LAUNCH_POSE
	if pickup_time>0:
		pickup_time=maxf(0.,pickup_time-dt)
		var hop=sin(PI*pickup_time/.5)
		model.position.y=hop*.22
		if hop>.1 and act in ["idle","run"]:act="cheer"
	if parry_time>0.:
		act="parried"
		pct=1.-parry_time/PARRY_DURATION
	if heel_cast or (kind==1 and model.skill==2 and casting>0. and ult_age<TWISTER.HEELS.DURATION):
		act="heels"
		pct=clampf(ult_age/TWISTER.HEELS.DURATION,0.,1.)
	if gainer_time>0.:
		# Attacks, evasions and hits take over immediately. The flip is
		# presentation only and never locks input or grants invulnerability.
		if act in ["idle","run"] and stun<=0. and not is_on_floor():
			# Lead with the first syllable so the accent lands on the wink.
			if self==arena.player and gainer_time>GAINER_DURATION*.79 and gainer_time-dt<=GAINER_DURATION*.79:
				fx.quip("booyah")
			gainer_time=maxf(0.,gainer_time-dt)
			act="gainer"
			pct=1.-gainer_time/GAINER_DURATION
		else:gainer_time=0.
	model.step_vec=basis.inverse()*flat(velocity)
	model.vertical_speed=velocity.y
	var camera_d2=0. if self==arena.player else arena.cam.global_position.distance_squared_to(position)
	# LAN host simulates every human with a full rig, even off camera.
	model.set_distance(0. if human else camera_d2)
	pose_action=act
	pose_fraction=pct
	var previous_trick:int=model._dylan.trick if self==arena.player and kind==0 else -1
	model.swarm_form=is_swarm()
	model.local_player=self==arena.player and not arena.autoplay
	model.funk_stacks=braeden.max_funk()
	model.pose(dt,speed,is_on_floor(),act,pct)
	if self==arena.player and kind==0 and model._dylan.trick>=0 and previous_trick<0:
		fx.quip(fx.RELEASE_LINES[model._dylan.trick])
	if heel_cast:heel_cast.after_pose()
	if camera_d2<900.:pose_effects(speed,is_on_floor(),camera_d2)
	if swing>0. or duel.active:
		var hand:Vector3=model.hand_global()
		var tip:Vector3=duel.tip(self,hand) if duel.active else web.tip(self,hand)
		var load:float=1. if duel.active else web.tension
		rope=fx.beam(hand,tip,Color.WHITE,0.,.034+.009*load,rope)
		var slack:float=0. if duel.active or not web.caught else minf(.64,web.slack*3.4)*(1.-load)
		rope.material_override.set_shader_parameter("sag",slack)
		rope.material_override.set_shader_parameter("stress",load)
	if gear.active in gear.LOOT.CAPES:gear.flight.after_move(dt)
	if dodge>0. or (act=="gainer" and (pct<.25 or pct>.68)):
		fx.afterimages.sample(self,dt)
	if kind<4 and camera_d2<1600.:fx.thrusters(self,dt)
	if self!=arena.player:
		var d2=arena.player.position.distance_squared_to(position)
		if d2>441.:sees_player=false
		elif (arena.frame_index+number)%4==0:sees_player=arena.sees(self,arena.player)
		backing.visible=d2<324. and sees_player
		if backing.visible:
			backing.display(hp,gear.max_hp(),health,arena.cam.global_position)

# Sample the displayed rig after posing. On guests, only the snapshot knows
# whether the fighter is grounded. Local footsteps follow the planted shoe.
func pose_effects(speed:float,grounded:bool,camera_d2:float):
	if model.gait.plant>=0 and speed>.66 and grounded and pose_action in ["run","block"] and model._landing<=0.:
		var side:int=model.gait.plant
		var local:bool=self==arena.player
		if local:
			var force:=smoothstep(1.,8.8,speed)
			fx.audio("step",-15.+6.*force,(.962 if side==0 else 1.029)+.046*force)
		if speed>2. and camera_d2<324. and not (local and (arena.first_person or arena.campus.rooms.active_site!="")):
			var contact:Vector3=model.limb_global("foot_l" if side==0 else "foot_r")
			contact.y=position.y
			fx.dust(contact,velocity,"step")
	if pose_action=="hit" and hitting>0. and pose_fraction>.15 and pose_fraction<.73:
		var pt=model.limb_global(limb)
		if previous_limb!=Vector3.ZERO and previous_limb.distance_to(pt)>.014:
			fx.limb_trail(previous_limb,pt,color)
		previous_limb=pt
