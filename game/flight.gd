extends RefCounted
## Movement runs inside the fighter's physics tick, using its regular collider.
## No scene nodes or audio are allocated until a cape is activated.
const SKY_MUSIC=preload("res://sound/updraft.wav")
const FLAG_MUSIC=preload("res://sound/redline.wav")
const LASER_SOUND=preload("res://sound/laser.wav")
const RED=Color("ff263a")
const ALTITUDE:=12.
const RANGE:=32.
const SLAM_RADIUS:=7.5
const RISE:=.70
const VOLLEY:=2.4
const FADE:=.28
var fighter
var on:=false
var slamming:=false
var cooldown:=0.
var laser:=0.
var _age:=0.
var _dive_age:=0.
var _descending:=false
var _fade:=0.
var _beam_opacity:=0.
var _pulse:=0.
var _navy:=false
var _cape:MeshInstance3D
var _trail:MeshInstance3D
var _beams:Array[MeshInstance3D]=[]
var _glare:OmniLight3D
var _sound:AudioStreamPlayer
var _track:AudioStream
var _resume:=0.
var _target

func setup(actor):
	fighter=actor

func _player()->bool:
	return fighter.human and not fighter.arena.autoplay

func _sheet(shader:Shader,width:int,height:int)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var mesh:=PlaneMesh.new()
	mesh.orientation=PlaneMesh.FACE_Z
	mesh.subdivide_width=width
	mesh.subdivide_depth=height
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin=4.
	var ink:=ShaderMaterial.new()
	ink.shader=shader
	node.material_override=ink
	return node

func _dress():
	_cape=_sheet(preload("res://cape.gdshader"),31,27)
	# Rookie torsos animate but stay hidden under the combined skin. Follow
	# the transform from a visible parent for both kinds of rig.
	fighter.model.add_child(_cape)
	_cape.global_transform=fighter.model.joints.Torso.global_transform
	_cape.material_override.set_shader_parameter("navy",_navy)
	if not _navy:return
	_glare=OmniLight3D.new()
	_cape.add_child(_glare)
	_glare.top_level=true
	_glare.light_color=RED
	_glare.omni_range=.7
	_glare.hide()
	for side in [-1.,1.]:
		var brow=fighter.fx.box(_glare,Vector3(side*.057,.183,-.158),Vector3(.09,.011,.018),RED,2.)
		brow.rotation.z=side*.35
	_trail=_sheet(preload("res://flag_trail.gdshader"),3,12)
	_cape.add_child(_trail)
	_trail.top_level=true
	_trail.hide()
	for i in 2:
		var ray:=_sheet(preload("res://eye_beam.gdshader"),0,0)
		ray.extra_cull_margin=RANGE*fighter.gear.reach()
		_cape.add_child(ray)
		ray.top_level=true
		ray.hide()
		_beams.append(ray)
	if not fighter.fx.silenced:
		_sound=AudioStreamPlayer.new()
		_cape.add_child(_sound)
		_sound.stream=LASER_SOUND
		_sound.pitch_scale=LASER_SOUND.get_length()/VOLLEY
		_sound.volume_db=-8. if _player() else -17.

func _theme():
	if not _player() or fighter.fx.silenced:return
	var player:AudioStreamPlayer=fighter.fx.music
	_track=player.stream
	_resume=player.get_playback_position()
	var tune:AudioStreamWAV=FLAG_MUSIC if _navy else SKY_MUSIC
	tune.loop_mode=AudioStreamWAV.LOOP_FORWARD
	tune.loop_end=roundi(tune.get_length()*tune.mix_rate)
	player.stream=tune
	player.play()
	player.stream_paused=not fighter.arena.musicon

func _stop(fade:=false):
	if on:fighter.model.beaming=false
	if _sound:_sound.stop()
	on=false
	slamming=false
	laser=0.
	_target=null
	if fade:_fade=FADE
	else:_release()
	if _track:
		var player:AudioStreamPlayer=fighter.fx.music
		player.stream=_track
		player.play(_resume)
		player.stream_paused=not fighter.arena.musicon
		_track=null

func _release():
	if is_instance_valid(_cape):
		_cape.hide()
		_cape.queue_free()
	_cape=null
	_trail=null
	_glare=null
	_sound=null
	_beams.clear()
	_fade=0.
	_beam_opacity=0.

func reset():
	_stop()
	cooldown=0.

func toggle():
	if fighter.vibe and fighter.vibe.suit.active:
		if _player():fighter.vibe.say("Suit active",.85)
		return
	if fighter.kind==3 and fighter.ult>0.:
		if _player():fighter.vibe.say("Cape offline during Night Shift",.85)
		return
	if on:
		if not _navy and not slamming and fighter.stun<=0. and fighter.gear.frozen<=0.:_dive()
		return
	if cooldown>0. or not fighter.ready_to_act() or fighter.landing:return
	if fighter.gear.active not in ["sky","flag"]:return
	if _cape:_release()
	_navy=fighter.gear.active=="flag"
	_age=0.
	_dive_age=0.
	_descending=false
	on=true
	_dress()
	_theme()
	fighter.velocity.y=8.
	if _player():fighter.fx.audio("jump",-5,.86)

func _dive():
	if fighter.hitting>0.:fighter.cancel_chain()
	fighter.guard=false
	slamming=true
	_dive_age=0.
	if _player():fighter.fx.audio("miss",-4,.7)

func _volley():
	laser=VOLLEY
	fighter.model.beaming=true
	fighter.model.aim_pitch=-.28
	_pulse=0.
	if _sound and fighter.arena.player.position.distance_squared_to(fighter.position)<625.:
		_sound.play()

func _land():
	_descending=true
	laser=0.
	fighter.model.beaming=false
	_trail.hide()
	if _sound:_sound.stop()

func _beam_strength(alpha:float):
	_beam_opacity=alpha
	_glare.light_energy=.48*alpha
	_glare.visible=alpha>.04
	for beam in _beams:
		beam.material_override.set_shader_parameter("opacity",alpha)
		if alpha<=0.:beam.hide()

func bot(target):
	if cooldown>0. or not is_instance_valid(target) or not fighter.can_hit(target):return
	if not on:
		var reach:=21. if fighter.gear.active=="flag" else 5.8
		if fighter.position.distance_to(target.position)<=reach*fighter.gear.reach():toggle()
	if on:_target=target

func advance(dt:float):
	cooldown=maxf(0.,cooldown-dt)
	if _fade>0.:
		_fade=maxf(0.,_fade-dt)
		if _fade<=0.:_release()
		else:_cape.material_override.set_shader_parameter("opacity",smoothstep(0.,FADE,_fade))
	if _descending and _beam_opacity>0.:_beam_strength(maxf(0.,_beam_opacity-dt*9.))
	if not on:return
	if fighter.gear.frozen>0. or fighter.stun>0.:
		if laser>0.:_land()
		return
	_age+=dt
	if _navy:
		if laser>0.:
			laser-=dt
			if laser<=.00001:_land()
		elif not _descending and _age>=RISE:_volley()
	elif not _player() and not slamming and _age>.48:
		# Even if its target moves or is eliminated, a bot must finish its flight.
		if _age>=1.35 or not is_instance_valid(_target) or not fighter.can_hit(_target) or fighter.xz().distance_to(_target.xz())<4.:
			_dive()

func motion(dt:float):
	if fighter.gear.frozen>0. or fighter.stun>0.:
		fighter.velocity=Vector3.ZERO
		return
	if slamming:
		_dive_age+=dt
		# Keep the landing visible after climbing. Preserve a steeper view
		# if the player is already looking down at the impact site.
		if _player() and fighter.arena.pitch>-.23:
			fighter.arena.pitch=lerpf(fighter.arena.pitch,-.23,1.-exp(-dt*9.))
		fighter.velocity=Vector3.DOWN*lerpf(14.,30.,smoothstep(0.,.14,_dive_age))
		return
	if _navy:
		# Ease out of the ascent, hold the shooter steady for aiming, then land.
		var lift:=8.*(1.-smoothstep(.05,RISE,_age))
		if _descending:lift=move_toward(fighter.velocity.y,-11.,dt*36.)
		fighter.velocity=Vector3.UP*lift
		if not _player() and is_instance_valid(_target):
			var aim:Vector3=fighter.flat(_target.position-fighter.position)
			if aim.length_squared()>.01:fighter.facing=aim.normalized()
	else:
		# Preserve height at the default camera pitch. Forward and backward
		# movement follow deliberate upward/downward aim, strafing stays level.
		var speed:=14. if fighter.want_run else 10.5
		if fighter.hitting>0. or fighter.guard:speed*=.52
		if fighter.kind==3 and (fighter.ult>0. or fighter.casting>0.):speed=0.
		var pitch:float=fighter.arena.pitch if _player() else 0.
		var tilt:=smoothstep(.03,.5,pitch)-smoothstep(.20,1.14,-pitch)
		var forward:float=fighter.walk.dot(fighter.facing)
		var direction:Vector3=fighter.walk+fighter.facing*forward*(sqrt(1.-tilt*tilt)-1.)
		var desired:=direction*speed*float(fighter.gear.stats)
		desired.y=8. if _age<.30 else tilt*forward*8.
		fighter.velocity=fighter.velocity.move_toward(desired,dt*49.)
	fighter.velocity.y=minf(fighter.velocity.y,maxf(0.,ALTITUDE-fighter.position.y)/dt)

func after_move(dt:float):
	if _fade>0.:
		_cape.global_transform=fighter.model.joints.Torso.global_transform
		_cape.material_override.set_shader_parameter("dive",smoothstep(.11,FADE,_fade)*smoothstep(0.,.12,_dive_age))
		return
	if not on:return
	if fighter.is_on_floor() and fighter.gear.frozen<=0. and fighter.stun<=0. and (not _navy or _descending):
		if not _navy:
			# One shockwave for both a manual dive and any natural touchdown.
			fighter.wave(SLAM_RADIUS,42.,17.)
			if _player():
				fighter.arena.kick=.13
				fighter.fx.audio("hit",0.,.72)
		cooldown=9. if _navy else 11.
		_stop(true)
		return
	_cape.global_transform=fighter.model.joints.Torso.global_transform
	var mat:ShaderMaterial=_cape.material_override
	mat.set_shader_parameter("opacity",smoothstep(0.,.12,_age))
	mat.set_shader_parameter("clock",_age)
	mat.set_shader_parameter("rush",clampf(fighter.flat(fighter.velocity).length()/12.,0.,1.))
	mat.set_shader_parameter("sway",clampf(fighter.model.step_vec.x/12.,-1.,1.))
	mat.set_shader_parameter("dive",smoothstep(0.,.12,_dive_age) if slamming else 0.)
	if _trail:
		# The flag follows the ascent and fades before it can cover the reticle.
		_trail.visible=not _descending and _age<1.10
		if _trail.visible:
			_trail.global_transform=fighter.global_transform
			_trail.material_override.set_shader_parameter("clock",_age)
	if laser>0.:_fire(dt)

func _fire(dt:float):
	# Use the center reticle to choose a visible target. Trace from the eyes
	# as well, so peeking around a wall with the camera cannot shoot through it.
	var game=fighter.arena
	var head:Node3D=fighter.model.joints.Head
	var origin:=head.to_global(Vector3(0.,.155,-.145))
	_glare.global_transform=head.global_transform
	_beam_strength(smoothstep(0.,.31,laser))
	var human:=_player()
	var aim:Vector3=-game.cam.global_basis.z if human else fighter.facing
	var camera:Vector3=game.cam.global_position if human else origin
	var reach:float=RANGE*fighter.gear.reach()
	var end:=camera+aim*(reach+camera.distance_to(origin))
	var target=null
	var best:=INF
	for other in game.fighters:
		if not fighter.can_hit(other):continue
		if not human and other!=_target:continue
		var point:Vector3=other.position+Vector3.UP*1.05
		var diff:=point-camera
		var depth:=diff.dot(aim)
		if origin.distance_squared_to(point)>reach*reach:continue
		var gap:=(diff-aim*depth).length()
		if human and (depth<=0. or gap>.62+depth*.046):continue
		var score:=gap/maxf(.1,depth)+depth*.0007
		if score>=best or not game.ray(origin,point).is_empty():continue
		if human and not game.ray(camera,point).is_empty():continue
		best=score
		target=other
		end=point
	if not target:
		var hit=game.ray(camera,end)
		if hit:end=hit.position
		end=origin+(end-origin).limit_length(reach)
		hit=game.ray(origin,end)
		if hit:end=hit.position
	fighter.model.aim_pitch=clampf(asin((end-origin).normalized().y),-1.,.65)
	for i in 2:
		var start:=head.to_global(Vector3((i*2.-1.)*.055,.155,-.145))
		var delta:=end-start
		var length:=delta.length()
		var ray:=_beams[i]
		ray.visible=length>.001
		if not ray.visible:continue
		var up:=Vector3.RIGHT if absf(delta.y)>.99*length else Vector3.UP
		ray.global_transform=Transform3D(Basis.looking_at(delta,up)*Basis.from_scale(Vector3(1.,1.,length)),(start+end)*.5)
	if _pulse<=.00001:
		_pulse+=VOLLEY/6.
		if target:
			fighter.fx.burst(end,RED,3)
			target.take(fighter,7.5,.72)
	_pulse-=dt
