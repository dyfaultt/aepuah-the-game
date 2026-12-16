extends RefCounted
## Temporary fighters use the normal collision and melee code. They never
## occupy a roster slot or reuse a number while attacks are still in flight.
const UNIFORM = preload("res://patrol_uniform.gd")
const DOUBLE = preload("res://shadow_double.gdshader")
const REACH := 36.
const DURATION := 18.
const SHADOW := Color("d151ff")

var arena
var serial := 0
var members := []
var pending := []
var siren: AudioStreamWAV

func setup(game):
	arena = game
	serial = arena.ROSTER
	siren = _make_siren()

func set_mode(mode:String):
	for entry in members:
		if entry.audio:
			entry.audio.stream_paused = mode == "pause"
			if mode in ["result","menu"]:entry.audio.stop()

func target(fighter):
	return arena.aimed_rival(fighter,REACH,.145)

func police(fighter, mark) -> bool:
	if not is_instance_valid(mark) or mark==fighter or mark.summon_type != "":return false
	if not mark.active() or not fighter.active() or not arena.sees(fighter,mark):return false
	if mark.position.distance_to(fighter.position)>REACH:return false
	for side in 2:
		var entry := _spawn(fighter,mark,"cop",1.21*(side*2-1),UNIFORM.SIGNALS[side])
		var officer = entry.actor
		officer.angle_bias = side*2.-1.
		entry.lights = UNIFORM.dress(officer.model,arena.fx)
		if side==0 and not arena.fx.silenced:
			var sound := AudioStreamPlayer3D.new()
			sound.stream = siren
			sound.unit_size = 16.
			sound.volume_db = -11.
			sound.max_db = -9.
			sound.max_distance = 62.
			officer.add_child(sound)
			sound.position.y = 1.4
			sound.play()
			entry.audio = sound
	return true

func shadow(fighter):
	if not fighter.active():return null
	var entry := _spawn(fighter,fighter,"shadow",0.,SHADOW)
	var double = entry.actor
	var model = double.model
	# Match the original rig and jersey while keeping rookie combo animations.
	model.setup(fighter.kind)
	model.default_extra = true
	model.kind = 0
	if is_instance_valid(model.rope):
		model.rope.queue_free()
		model.rope = null
		model._bar.queue_free()
		model._bar = null
		for bell in model._bells:bell.queue_free()
		model._bells.clear()
	if model.joints.has("Laptop"):model.joints.Laptop.hide()
	var shade := ShaderMaterial.new()
	shade.shader = DOUBLE
	if model._skin:
		var kit:Vector4 = fighter.model._skin.display.get_instance_shader_parameter(&"kit")
		shade.set_shader_parameter("jersey",kit)
		model._skin.display.material_override = shade
	else:
		for mesh in model._meshes:mesh.material_override = shade
		model.joints.Head.set_instance_shader_parameter(&"face",true)
	model.pose(0.,0.,true,"idle",0.)
	entry.shade = shade
	double.bar_height = fighter.bar_height
	double.backing.position.y = double.bar_height
	return double

func _spawn(fighter,mark,role:String,angle:float,tint:Color) -> Dictionary:
	var actor = arena.ACTOR.new()
	arena.stage.add_child(actor)
	actor.setup(arena,serial,4,_position(mark,angle))
	serial += 1
	actor.summon_type = role
	actor.summoner = fighter
	actor.quarry = mark
	actor.rival = mark
	actor.color = tint
	actor.backing.tint(tint)
	actor.facing = actor.flat(mark.position-actor.position).normalized()
	actor.rotation.y = atan2(-actor.facing.x,-actor.facing.z)
	actor.next_think = 0.
	arena.fx.burst(actor.position+Vector3.UP,tint,13)
	arena.fx.ring(actor.position,1.55,tint,.45)
	# New summons can be triggered from inside the current fighter iteration.
	# Flush the registrations together at the end of that tick.
	pending.append(actor)
	var entry := {"actor":actor,"age":0.,"shade":null,"audio":null,"lights":[]}
	members.append(entry)
	return entry

func _position(mark,angle:float) -> Vector3:
	# Check both sides of obstacles and prefer a clear route to the quarry.
	var start:Vector2 = mark.xz()
	var facing:Vector2 = arena.map_pos(mark.facing).normalized()
	if facing.is_zero_approx():facing = Vector2.UP
	var fallback:Vector3 = arena.ground(arena.free_cell(start))
	for offset in [0.,.65,-.65,1.3,-1.3,2.,-2.,PI]:
		var cell:Vector2i = arena.free_cell(start+facing.rotated(angle+offset)*4.5)
		var point:Vector3 = arena.ground(cell)
		if point.distance_squared_to(mark.position)<4.:continue
		var occupied := false
		for entry in members:
			if entry.actor.position.distance_squared_to(point)<2.25:
				occupied = true
				break
		if occupied:continue
		fallback = point
		if arena.ray(point+Vector3.UP,mark.position+Vector3.UP).is_empty():break
	return fallback

func advance(dt:float):
	if not pending.is_empty():
		arena.fighters.append_array(pending)
		pending.clear()
	for i in range(members.size()-1,-1,-1):
		var entry = members[i]
		var actor = entry.actor
		entry.age += dt
		if not actor.alive or not actor.quarry.alive or (entry.shade and entry.age>=DURATION):
			if actor.alive:arena.fx.burst(actor.position+Vector3.UP,actor.color,15)
			_retire(entry)
			members.remove_at(i)
			continue
		if entry.shade:
			if entry.age > DURATION-2.:
				entry.shade.set_shader_parameter("decay",smoothstep(DURATION-2.,DURATION,entry.age))
			if actor.model.joints.has("Flies"):actor.model.joints.Flies.rotate_y(dt*3.)
		else:
			# Alternate patrol lamps in short pairs. No dynamic scene lights.
			var blue := fmod(entry.age,.68)>.34
			entry.lights[0].visible = blue
			entry.lights[1].visible = not blue

func _retire(entry):
	var actor = entry.actor
	if entry.audio:entry.audio.stop()
	if actor.alive:actor.gear.close()
	actor.alive = false
	actor.clear_move()
	arena.fighters.erase(actor)
	actor.hide()
	actor.queue_free()

func clear():
	for entry in members:_retire(entry)
	members.clear()
	pending.clear()
	serial = arena.ROSTER

static func _make_siren() -> AudioStreamWAV:
	# One sweep and three shorter yelps. Phase accumulation keeps the pitch
	# continuous and the release envelope prevents a click at the end.
	var result := AudioStreamWAV.new()
	result.format = AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate = 16000
	var data := PackedByteArray()
	var duration := 2.72
	var frames := int(duration*result.mix_rate)
	data.resize(frames*2)
	var phase := 0.
	for i in frames:
		var t := float(i)/result.mix_rate
		var cycle := t/1.4 if t<1.4 else (t-1.4)/.44
		phase += TAU*(870.-275.*cos(cycle*TAU))/result.mix_rate
		var sample := sin(phase)+.23*sin(phase*2.)+.13*sin(phase*3.)
		var envelope := smoothstep(0.,.085,t)*(1.-smoothstep(2.14,duration,t))
		data.encode_s16(i*2,roundi(21000.*sample*envelope))
	result.data = data
	return result
