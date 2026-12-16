extends RefCounted
## Braeden's two forms own separate ability clocks and one shared four-beat input.
const SPEAR_SPEED:=50.
const WINDUP:=.18
const FUNK_MAX:=3
const FUNK_LIFE:=5.
const FUNK_BURST:=18.
const SPELL_FX=preload("res://braeden_spell_fx.gd")
const AUDIO=preload("res://braeden_audio.gd")
var fighter
var wingbeat
var cloud_left:=0.
var swap_ready:=false
var swap_lock:=0.
var shell_left:=0.
var shell_at:=Vector3.ZERO
var shell_ring
var shell_body
var shell_age:=0.
var pending:=-1
var pending_left:=0.
var prepared:=Vector3.INF
var spear_left:=0.
var spear_at:=Vector3.ZERO
var spear_start:=Vector3.ZERO
var spear_dir:=Vector3.FORWARD
var spear_hits:Array=[]
var spear_beam
var spear_body
var spear_total:=0.
var spear_strongest:=0.
var normal_cds:Array=[0.,0.]
var was_swarm:=false
var funk_marks:Dictionary={}

func reset(owner):
	clear_effects()
	fighter=owner
	cloud_left=0.
	swap_ready=false
	swap_lock=0.
	shell_left=0.
	pending=-1
	pending_left=0.
	prepared=Vector3.INF
	spear_left=0.
	spear_hits.clear()
	normal_cds=[0.,0.]
	was_swarm=false
	funk_marks.clear()

func clear_effects():
	if is_instance_valid(wingbeat):wingbeat.stop()
	for node in [shell_ring,spear_beam]:
		if is_instance_valid(node) and is_instance_valid(fighter):fighter.fx.release(node)
	if is_instance_valid(shell_body):shell_body.queue_free()
	if is_instance_valid(spear_body):spear_body.queue_free()
	shell_ring=null
	shell_body=null
	spear_beam=null
	spear_body=null

func close():
	clear_effects()
	cloud_left=0.
	shell_left=0.
	swap_ready=false
	pending=-1
	spear_left=0.
	funk_marks.clear()

func add_funk(source,cloud:=false):
	if not fighter.alive or not is_instance_valid(source) or source.is_swarm():return
	var mark:Dictionary=funk_marks.get(source,{"stacks":0,"left":0.,"cloud_gate":0.})
	if cloud and float(mark.cloud_gate)>0.:return
	mark.stacks=mini(FUNK_MAX,int(mark.stacks)+1)
	mark.left=FUNK_LIFE
	if cloud:mark.cloud_gate=1.
	funk_marks[source]=mark

func funk_for(source)->int:
	return int(funk_marks[source].stacks) if funk_marks.has(source) else 0

func max_funk()->int:
	var amount:=0
	for mark in funk_marks.values():amount=maxi(amount,int(mark.stacks))
	return amount

func consume_funk(source):
	if funk_marks.has(source):funk_marks[source].stacks=0
	fighter.fx.burst(fighter.position+Vector3.UP,Color("bcff47"),18)

func advance_marks(dt:float):
	for source in funk_marks.keys():
		var mark:Dictionary=funk_marks[source]
		mark.left-=dt
		mark.cloud_gate=maxf(0.,float(mark.cloud_gate)-dt)
		if not is_instance_valid(source) or not source.alive or float(mark.left)<=0.:funk_marks.erase(source)

func ready(slot:int,wait:float)->bool:
	if slot==1 and not fighter.is_swarm() and cloud_left>0. and swap_ready:
		return swap_lock<=wait+.01
	return fighter.cds[slot]<=wait+.01

func swarm_stat(slot:int,label:String)->float:
	return fighter.POWERS.BRAEDEN_SWARM_STATS[slot][label][fighter.levels[slot]]

func show_teleport(committed:=false):
	if fighter!=fighter.arena.player or fighter.arena.autoplay:return
	var preview:=teleport_preview()
	preview.committed=committed
	if committed and prepared.is_finite():
		preview.point=prepared
		preview.valid=true
		preview.ready=true
		preview.reason=""
	fighter.fx.action_fx.readout.teleport.show_preview(fighter,preview,1.1)

func teleport_preview()->Dictionary:
	if not is_instance_valid(fighter) or fighter.kind!=2 or not fighter.active():return {}
	var swarm:bool=fighter.is_swarm()
	var swap:bool=not swarm and cloud_left>0. and swap_ready
	var reach:float=(swarm_stat(1,"Blink range") if swarm else fighter.power(1,"Target range"))*fighter.gear.reach()
	var point:Vector3=fighter.last_can if swap else aim_point(reach,swarm)
	var valid:bool=point.is_finite()
	var reason:="BLINK" if swarm else "SWAP" if swap else "PLACE CLOUD"
	if pending==1 and prepared.is_finite():
		return {"point":prepared,"range":reach,"valid":destination_clear(prepared) and path_clear(prepared),"ready":false,"swap":false,"swarm":true,"reason":"BLINKING","radius":3.4*fighter.gear.reach()}
	if swap:
		if fighter.position.distance_to(point)>reach+.05:
			valid=false
			reason="OUT OF RANGE"
		elif not destination_clear(point) or not path_clear(point):
			valid=false
			reason="BLOCKED"
	elif not valid:
		point=fighter.arena.cast_to(fighter.position,fighter.facing.normalized(),reach)
		reason="NO CLEAR SPACE"
	var available:bool=ready(1,0.)
	var acting:bool=fighter.ready_to_act() or (fighter.hitting>0. and fighter.active() and fighter.stun<=0. and not fighter.item_busy())
	if valid and not available:reason="RECHARGING"
	elif valid and not acting:reason="BUSY"
	return {"point":point,"range":reach,"valid":valid,"ready":available and acting,"swap":swap,"swarm":swarm,"reason":reason,"radius":3.4*fighter.gear.reach() if swarm else fighter.cloud_radius()}

func prepare(slot:int)->bool:
	prepared=Vector3.INF
	if slot!=1:return true
	if fighter.is_swarm():
		prepared=aim_point(swarm_stat(1,"Blink range")*fighter.gear.reach(),true)
	elif cloud_left>0. and swap_ready:
		var point:Vector3=fighter.last_can
		if fighter.position.distance_to(point)>fighter.power(1,"Target range")*fighter.gear.reach()+.05:
			if fighter.human:fighter.arena.announce("CLOUD OUT OF RANGE",.8)
			return false
		if destination_clear(point) and path_clear(point):prepared=point
	else:
		prepared=aim_point(fighter.power(1,"Target range")*fighter.gear.reach(),false)
	if not prepared.is_finite():
		if fighter.human:fighter.arena.announce("NO CLEAR SPACE",.65)
		return false
	return true

func destination_clear(point:Vector3)->bool:
	if not point.is_finite() or absf(point.x)>fighter.arena.LIMIT-1. or absf(point.z)>fighter.arena.LIMIT-1.:return false
	var collider:=fighter.get_child(0) as CollisionShape3D
	if collider==null:return false
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=collider.shape
	query.transform=Transform3D(fighter.global_basis,point+collider.position)
	query.collision_mask=1
	query.exclude=[fighter.get_rid()]
	query.margin=.015
	return fighter.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func path_clear(point:Vector3)->bool:
	return not fighter.test_move(fighter.global_transform,point-fighter.position)

func aim_point(reach:float,blink:bool)->Vector3:
	var direction:Vector3=fighter.facing.normalized()
	var point:Vector3=fighter.arena.cast_to(fighter.position,direction,reach)
	var target=fighter.arena.aimed_rival(fighter,reach,.25)
	if target:
		point=target.position-direction*(1.25 if blink else 0.)
	var floor_hit:Dictionary=fighter.arena.ray(point+Vector3.UP*2.,point-Vector3.UP*5.)
	if floor_hit.is_empty() or floor_hit.normal.y<.72:return Vector3.INF
	point=floor_hit.position+Vector3.UP*.045
	if fighter.flat(point-fighter.position).length()<.7:return Vector3.INF
	if not destination_clear(point) or not path_clear(point):return Vector3.INF
	return point

func activate(slot:int):
	if slot==1:show_teleport(true)
	if slot==2:
		normal_cds=fighter.cds.duplicate()
		fighter.cds=[0.,0.]
		fighter.aura=0.
		cloud_left=0.
		swap_ready=false
		was_swarm=true
		fighter.arena.apocalypse.begin(fighter)
		_clear_cloud_rings()
		fighter.fx.burst(fighter.position+Vector3.UP,fighter.color,35)
		sound("hive_awaken")
		if not fighter.fx.silenced:
			if not is_instance_valid(wingbeat):
				wingbeat=AUDIO.new()
				fighter.add_child(wingbeat)
			wingbeat.bind(fighter)
		return
	if fighter.is_swarm():
		fighter.cds[slot]=(6. if slot==0 else 7.)/fighter.gear.stats
		pending=slot
		pending_left=WINDUP
		if slot==0:
			spear_dir=fighter.facing.normalized()
			fighter.fx.beam(fighter.position+Vector3.UP,fighter.position+Vector3.UP+spear_dir*swarm_stat(0,"Target range"),fighter.color,WINDUP,.025)
		else:fighter.fx.ring(prepared,3.4,fighter.color,WINDUP,true)
		return
	if slot==0:
		fighter.aura=fighter.power(0,"Duration")
		fighter.cds[0]=14./fighter.gear.stats
	else:
		if cloud_left>0. and swap_ready:
			var old:Vector3=fighter.position
			fighter.position=prepared
			fighter.last_can=old
			fighter.velocity=Vector3.ZERO
			fighter.shove=Vector3.ZERO
			SPELL_FX.blink(fighter.fx.props,old,false)
			SPELL_FX.blink(fighter.fx.props,prepared,true)
			swap_ready=false
			fighter.fx.beam(old+Vector3.UP,prepared+Vector3.UP,fighter.color,.3,.09)
			fighter.fx.burst(prepared+Vector3.UP,fighter.color,20)
			sound("hive_swap")
		else:
			fighter.last_can=prepared
			cloud_left=fighter.power(1,"Cloud life")
			swap_ready=true
			swap_lock=.4
			fighter.cds[1]=10./fighter.gear.stats
			fighter.fx.beam(fighter.position+Vector3.UP,prepared+Vector3.UP,fighter.color,.3,.05)
		fighter.refresh_cloud()

func sound(id:String):
	AUDIO.cue(fighter,id)

func interrupt():
	pending=-1
	pending_left=0.

func leech(total:float,strongest:float):
	if not fighter.is_swarm() or not fighter.alive or total<=0.:return
	fighter.restore((strongest+.25*maxf(0.,total-strongest))*fighter.power(2,"Lifesteal")*.01)

func leech_increment(total:float,strongest:float,loss:float):
	if not fighter.is_swarm() or loss<=0.:return
	var old_value:float=strongest+.25*(total-strongest)
	var high:=maxf(strongest,loss)
	var new_value:float=high+.25*(total+loss-high)
	fighter.restore((new_value-old_value)*fighter.power(2,"Lifesteal")*.01)

func _clear_cloud_rings():
	if is_instance_valid(fighter.halo):fighter.fx.release(fighter.halo)
	if is_instance_valid(fighter.double_halo):fighter.fx.release(fighter.double_halo)
	fighter.halo=null
	fighter.double_halo=null

func step(dt:float):
	swap_lock=maxf(0.,swap_lock-dt)
	cloud_left=maxf(0.,cloud_left-dt)
	if cloud_left<=0.:swap_ready=false
	if was_swarm:
		for i in 2:normal_cds[i]=maxf(0.,float(normal_cds[i])-dt)
		if not fighter.is_swarm():
			was_swarm=false
			if fighter.hitting>0. or fighter._follow_left>0.:fighter.cancel_chain()
			fighter.cds=normal_cds.duplicate()
			fighter.waves=fighter.waves.filter(func(pulse):return not pulse.get("leech",false))
			interrupt()
			spear_left=0.
			shell_left=0.
			clear_effects()
	if pending>=0:
		pending_left-=dt
		if fighter.stun>0. or fighter.gear.frozen>0. or not fighter.is_swarm():interrupt()
		elif pending_left<=0.:
			var action:=pending
			pending=-1
			if action==0:_launch_spear()
			else:_blink()
	if spear_left>0.:_spear_step(dt)
	_update_clouds()
	if shell_left>0.:
		shell_left=maxf(0.,shell_left-dt)
		shell_age+=dt
		if is_instance_valid(shell_body):
			shell_body.advance(dt)
		if shell_left<=0.:
			if is_instance_valid(shell_ring):fighter.fx.release(shell_ring)
			if is_instance_valid(shell_body):shell_body.queue_free()
			shell_ring=null
			shell_body=null
	if fighter.tick<=0. and ((not fighter.is_swarm() and fighter.aura>0.) or (fighter.is_swarm() and shell_left>0.)):
		fighter.tick=.44
		_cloud_tick()

func _launch_spear():
	sound("hive_spear")
	spear_start=fighter.position+Vector3.UP*1.05
	spear_at=spear_start
	spear_left=swarm_stat(0,"Target range")*fighter.gear.reach()
	spear_hits.clear()
	spear_total=0.
	spear_strongest=0.
	if is_instance_valid(spear_body):spear_body.queue_free()
	spear_body=SPELL_FX.spear(fighter.fx.props,spear_at,spear_dir)
	fighter.fx.burst(spear_start,fighter.color,16)

func _spear_step(dt:float):
	var travel:=minf(spear_left,SPEAR_SPEED*dt)
	var end:Vector3=spear_at+spear_dir*travel
	var wall:Dictionary=fighter.arena.ray(spear_at,end)
	if wall:end=wall.position;travel=spear_at.distance_to(end)
	for target in fighter.arena.fighters:
		if not fighter.can_hit(target) or target in spear_hits:continue
		var offset:Vector3=target.position+Vector3.UP*1.05-spear_at
		if absf(offset.y)>1.2:continue
		if not fighter.MOVES.overlaps(fighter.flat(offset),spear_dir,"line",travel,.42,0.):continue
		if not fighter.arena.ray(spear_at,target.position+Vector3.UP).is_empty():continue
		spear_hits.append(target)
		var before:float=target.hp
		target.take(fighter,swarm_stat(0,"Damage"),4.,false,spear_start,fighter.CHAIN.POWER)
		var loss:=maxf(0.,before-target.hp)
		leech_increment(spear_total,spear_strongest,loss)
		spear_total+=loss
		spear_strongest=maxf(spear_strongest,loss)
		if fighter.stun>0.:spear_left=0.;break
	if is_instance_valid(spear_body):
		spear_body.global_position=end
		spear_body.advance(dt)
	spear_at=end
	spear_left=maxf(0.,spear_left-travel)
	if wall:spear_left=0.
	if spear_left<=0. and is_instance_valid(spear_body):
		spear_body.queue_free()
		spear_body=null

func _blink():
	if not prepared.is_finite() or not destination_clear(prepared) or not path_clear(prepared):return
	shell_at=fighter.position
	shell_left=3.
	shell_age=0.
	if is_instance_valid(shell_ring):fighter.fx.release(shell_ring)
	if is_instance_valid(shell_body):shell_body.queue_free()
	shell_ring=fighter.fx.ring(shell_at,2.5,fighter.color,0.,true)
	shell_body=SPELL_FX.shell(fighter.fx.props,fighter.model,shell_at)
	fighter.position=prepared
	fighter.velocity=Vector3.ZERO
	fighter.shove=Vector3.ZERO
	SPELL_FX.blink(fighter.fx.props,shell_at,false)
	SPELL_FX.blink(fighter.fx.props,prepared,true)
	sound("hive_shift")
	if fighter.human:fighter.arena.kick=maxf(fighter.arena.kick,.11)
	fighter.fx.beam(shell_at+Vector3.UP,prepared+Vector3.UP,fighter.color,.3,.12)
	fighter.fx.burst(prepared+Vector3.UP,fighter.color,35)
	fighter.wave(3.4,swarm_stat(1,"Damage"),7.,prepared,0.,true,true)

func _update_clouds():
	var personal:bool=not fighter.is_swarm() and fighter.aura>0.
	if personal:
		if not is_instance_valid(fighter.halo):fighter.halo=fighter.fx.ring(fighter.position,fighter.cloud_radius(),fighter.color,0.,true)
		fighter.halo.position=fighter.position+Vector3.UP*.12
	elif is_instance_valid(fighter.halo):fighter.fx.release(fighter.halo);fighter.halo=null
	if cloud_left>0.:
		if not is_instance_valid(fighter.double_halo):fighter.double_halo=fighter.fx.ring(fighter.last_can,fighter.cloud_radius(),fighter.color,0.,true)
		fighter.double_halo.position=fighter.last_can+Vector3.UP*.12
	elif is_instance_valid(fighter.double_halo):fighter.fx.release(fighter.double_halo);fighter.double_halo=null

func _cloud_tick():
	var centers:Array=[]
	var radius:float=fighter.cloud_radius()
	var damage:=6.
	if not fighter.is_swarm() and fighter.aura>0.:
		centers.append(fighter.position)
		if cloud_left>0.:centers.append(fighter.last_can)
	elif fighter.is_swarm() and shell_left>0.:
		centers.append(shell_at)
		radius=2.5
		damage=4.
	for target in fighter.arena.fighters:
		if not fighter.can_hit(target):continue
		for center:Vector3 in centers:
			if fighter.flat(center-target.position).length()>radius+fighter.MOVES.BODY_RADIUS or absf(center.y-target.position.y)>1.24:continue
			if not fighter.arena.ray(center+Vector3.UP,target.position+Vector3.UP).is_empty():continue
			var before:float=target.hp
			target.take(fighter,damage,.45,true,center)
			if target.hp<before and not fighter.is_swarm():target.braeden.add_funk(fighter,true)
			break
	for center:Vector3 in centers:fighter.fx.cloud(center,radius)
