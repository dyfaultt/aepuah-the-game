extends RefCounted
## LAN snapshots are presentation state. Only the host controller can hit,
## capture, flood or recruit. No client invokes Braeden's simulation step.
const SPELL=preload("res://braeden_spell_fx.gd")
var game
var stale:=0.
var cloud_clock:=0.

func setup(owner):
	game=owner.g

func capture()->Dictionary:
	var state=game.apocalypse
	var packet:Dictionary={"phase":state.phase,"age":state.age,"caster":state.caster.number if is_instance_valid(state.caster) else -1,
		"origin":state.origin,"water":state.water_height,"warning":state.warning_left,"cooldown":state.strike_left,
		"used":state.recast_used,"strikes":state.strikes.duplicate(true),"captures":[],"army":[],"braeden":[]}
	for hold in state.captures:
		packet.captures.append({"id":hold.id,"target":hold.target.number,"point":hold.point,"age":hold.age,"left":hold.left})
	for member in state.army:
		var copy:Dictionary=member.duplicate()
		copy.target=member.target.number if is_instance_valid(member.target) else -1
		packet.army.append(copy)
	for actor in game.fighters:
		var b=actor.braeden
		var marks:=[]
		for source in b.funk_marks:
			if is_instance_valid(source):marks.append([source.number,b.funk_marks[source].stacks,b.funk_marks[source].left])
		var info:Dictionary={"actor":actor.number,"marks":marks}
		if actor.kind==2:
			info.merge({"cloud":b.cloud_left,"swap":b.swap_ready,"lock":b.swap_lock,"anchor":actor.last_can,
				"shell":b.shell_left,"shell_at":b.shell_at,"shell_age":b.shell_age,"pending":b.pending,"pending_left":b.pending_left,
				"prepared":b.prepared if b.prepared.is_finite() else Vector3.ZERO,"prepared_valid":b.prepared.is_finite(),
				"spear":b.spear_left,"spear_at":b.spear_at,"spear_start":b.spear_start,"spear_dir":b.spear_dir,
				"normal_cds":b.normal_cds,"was_swarm":b.was_swarm})
		packet.braeden.append(info)
	return packet

func receive(packet:Dictionary):
	if game.lan.hosting:return
	stale=0.
	var state=game.apocalypse
	state.phase=packet.get("phase","idle")
	state.age=float(packet.get("age",0.))
	state.caster=_actor(int(packet.get("caster",-1)))
	state.origin=packet.get("origin",Vector3.ZERO)
	state.water_height=float(packet.get("water",0.))
	state.warning_left=float(packet.get("warning",0.))
	state.strike_left=float(packet.get("cooldown",0.))
	state.recast_used=packet.get("used",false)
	state.strikes=packet.get("strikes",[]).duplicate(true)
	state.captures=[]
	for hold in packet.get("captures",[]):
		var copy:Dictionary=hold.duplicate()
		copy.target=_actor(int(hold.target))
		copy.prior_stun=0.
		if copy.target:state.captures.append(copy)
	state.army=[]
	for member in packet.get("army",[]):
		var copy:Dictionary=member.duplicate()
		copy.target=_actor(int(member.target))
		state.army.append(copy)
	for info in packet.get("braeden",[]):_receive_braeden(info)

func _actor(index:int):
	return game.fighters[index] if index>=0 and index<game.fighters.size() else null

func _receive_braeden(info:Dictionary):
	var actor=_actor(int(info.actor))
	if not actor:return
	var b=actor.braeden
	b.funk_marks.clear()
	for mark in info.marks:
		var source=_actor(int(mark[0]))
		if source:b.funk_marks[source]={"stacks":int(mark[1]),"left":float(mark[2]),"cloud_gate":0.}
	if actor.kind!=2:return
	var prior_pending:int=b.pending
	var prior_shell:float=b.shell_left
	var prior_cloud:float=b.cloud_left
	var old_shell:Vector3=b.shell_at
	b.cloud_left=info.cloud
	b.swap_ready=info.swap
	b.swap_lock=info.lock
	actor.last_can=info.anchor
	b.shell_left=info.shell
	b.shell_at=info.shell_at
	b.shell_age=info.shell_age
	b.pending=info.pending
	b.pending_left=info.pending_left
	b.prepared=info.prepared if info.prepared_valid else Vector3.INF
	b.spear_left=info.spear
	b.spear_at=info.spear_at
	b.spear_start=info.spear_start
	b.spear_dir=info.spear_dir
	b.normal_cds=info.normal_cds.duplicate()
	b.was_swarm=info.was_swarm
	if b.shell_left>0. and (prior_shell<=0. or old_shell.distance_squared_to(b.shell_at)>.01):
		if is_instance_valid(b.shell_body):b.shell_body.queue_free()
		if is_instance_valid(b.shell_ring):actor.fx.release(b.shell_ring)
		b.shell_body=SPELL.shell(actor.fx.props,actor.model,b.shell_at)
		b.shell_ring=actor.fx.ring(b.shell_at,2.5,actor.color,0.,true)
		SPELL.blink(actor.fx.props,b.shell_at,false)
		if b.prepared.is_finite():SPELL.blink(actor.fx.props,b.prepared,true)
	elif b.shell_left<=0.:
		if is_instance_valid(b.shell_body):b.shell_body.queue_free()
		if is_instance_valid(b.shell_ring):actor.fx.release(b.shell_ring)
		b.shell_body=null
		b.shell_ring=null
	if b.spear_left>0.:
		if not is_instance_valid(b.spear_body):b.spear_body=SPELL.spear(actor.fx.props,b.spear_at,b.spear_dir)
		b.spear_body.global_position=b.spear_at
	elif is_instance_valid(b.spear_body):
		b.spear_body.queue_free()
		b.spear_body=null
	if actor==game.player and b.prepared.is_finite():
		if (b.pending==1 and prior_pending!=1) or (prior_cloud>0. and b.cloud_left<=0. and not actor.is_swarm()):
			actor.fx.action_fx.readout.teleport.show_preview(actor,{"point":b.prepared,"ready":true,"valid":true,"committed":true,"swarm":actor.is_swarm(),"swap":false},1.1)
	b._update_clouds()

func render(dt:float):
	if game.lan.hosting:return
	stale+=dt
	# Freeze on prolonged packet loss. Presentation never invents a phase,
	# impact, expiry or health change between authoritative snapshots.
	var visual_dt:float=dt if stale<.17 else 0.
	var state=game.apocalypse
	if state.phase!="idle":state.age+=visual_dt
	state.warning_left=maxf(0.,state.warning_left-visual_dt)
	state.strike_left=maxf(0.,state.strike_left-visual_dt)
	for strike in state.strikes:
		strike.age=minf(float(strike.age)+visual_dt,.89 if not strike.hit else 2.1)
	for member in state.army:member.age+=visual_dt
	cloud_clock-=visual_dt
	for actor in game.fighters:
		actor.model.swarm_form=actor.is_swarm()
		actor.model.local_player=actor==game.player
		actor.model.funk_stacks=actor.braeden.max_funk()
		if actor.kind!=2:continue
		var b=actor.braeden
		b._update_clouds()
		if is_instance_valid(b.shell_body):b.shell_body.advance(visual_dt)
		if is_instance_valid(b.spear_body):b.spear_body.advance(visual_dt)
		if cloud_clock<=0. and actor.alive:
			if actor.aura>0. and not actor.is_swarm():
				actor.fx.cloud(actor.position,actor.cloud_radius())
				if b.cloud_left>0.:actor.fx.cloud(actor.last_can,actor.cloud_radius())
			elif b.shell_left>0.:actor.fx.cloud(b.shell_at,2.5)
	if cloud_clock<=0.:cloud_clock=.44

func command(actor,driver)->bool:
	var state=game.apocalypse
	if not game.lan.hosting or state.caster!=actor or state.phase!="flood" or not actor.active():return false
	var cursor:Vector2=driver.strike_cursor
	var focus:=Vector3(driver.strike_focus.x,0.,driver.strike_focus.y)
	var altitude:float=driver.strike_altitude
	if not cursor.is_finite() or not focus.is_finite() or not is_finite(altitude):return false
	if not is_finite(driver.strike_aspect) or driver.strike_aspect<.5 or driver.strike_aspect>4.:return false
	if cursor.x<0. or cursor.x>1. or cursor.y<0. or cursor.y>1. or absf(focus.x)>145. or absf(focus.z)>145. or altitude<90. or altitude>230.:return false
	var camera_origin:=focus+Vector3(0.,altitude,altitude*.58)
	var tangent:=tan(deg_to_rad(58.)*.5)
	var local_ray:=Vector3((cursor.x*2.-1.)*tangent*driver.strike_aspect,(1.-cursor.y*2.)*tangent,-1.).normalized()
	var direction:=Basis.looking_at(focus-camera_origin,Vector3.UP)*local_ray
	var hit:Dictionary=game.ray(camera_origin,camera_origin+direction*900.)
	if hit.is_empty() or hit.normal.y<.55:return false
	var point:Vector3=hit.position
	if absf(point.x)>game.LIMIT-1. or absf(point.z)>game.LIMIT-1.:return false
	return state.command_strike(point)
