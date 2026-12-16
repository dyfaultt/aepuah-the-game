extends AudioStreamPlayer3D
## Spatial wingbeat bed follows the swarm, respecting pause and actor reuse.
var fighter

func bind(owner):
	fighter=owner
	stream=load("res://sound/hive_loop.wav")
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=roundi(stream.get_length()*stream.mix_rate)
	volume_db=-18.
	unit_size=10.
	max_distance=85.
	max_db=-8.
	position=Vector3.UP
	stream_paused=false
	play()

static func cue(actor,id:String):
	if actor.fx.silenced:return
	var sound:=AudioStreamPlayer3D.new()
	actor.fx.props.add_child(sound)
	sound.global_position=actor.global_position+Vector3.UP
	sound.stream=load("res://sound/"+id+".wav")
	sound.unit_size=24. if id=="hive_awaken" else 12.
	sound.max_distance=140. if id=="hive_awaken" else 70.
	sound.volume_db=-6. if id=="hive_awaken" else -9.
	sound.max_db=-3.
	sound.finished.connect(sound.queue_free)
	sound.play()

func _process(_dt:float):
	if not is_instance_valid(fighter) or not fighter.active() or not fighter.is_swarm() or fighter.fx.silenced or fighter.arena.mode not in ["game","upgrade","pause"]:
		stop()
		return
	stream_paused=fighter.arena.mode=="pause"
