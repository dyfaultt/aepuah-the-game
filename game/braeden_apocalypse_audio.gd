extends Node
## Read-only presentation on every peer; never consumes simulation events.
var game
var state
var phase:="idle"
var seen:Dictionary={}
var voices:Array[AudioStreamPlayer]=[]
var bed:AudioStreamPlayer

func bind(arena,controller):
	game=arena
	state=controller

func clear():
	for voice in voices:
		if is_instance_valid(voice):voice.queue_free()
	voices.clear()
	bed=null
	phase="idle"
	seen.clear()

func _cue(id:String,volume:float,loop:=false)->AudioStreamPlayer:
	var voice:=AudioStreamPlayer.new()
	voice.stream=load("res://sound/"+id+".wav")
	voice.volume_db=volume
	if loop:
		voice.stream=voice.stream.duplicate()
		voice.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		voice.stream.loop_end=roundi(voice.stream.get_length()*voice.stream.mix_rate)
	else:voice.finished.connect(voice.queue_free)
	add_child(voice)
	voices.append(voice)
	voice.play()
	return voice

func _process(_dt:float):
	if not is_instance_valid(game) or not state:return
	if game.fx.silenced or state.phase=="idle" or game.mode not in ["game","upgrade","pause"]:
		if phase!="idle":clear()
		return
	for i in range(voices.size()-1,-1,-1):
		if not is_instance_valid(voices[i]):voices.remove_at(i)
		else:voices[i].stream_paused=game.mode=="pause"
	if game.mode=="pause":return
	if phase=="idle":bed=_cue("reaper_storm",-22.,true)
	if phase!=state.phase:
		if state.phase=="arrival":_cue("reaper_arrival",-7.)
		elif state.phase=="warning":_cue("reaper_warning",-9.)
		phase=state.phase
	var live:Dictionary={}
	for strike in state.strikes:
		live[strike.id]=true
		if strike.hit and not seen.has(strike.id):
			seen[strike.id]=true
			var distance:float=game.cam.global_position.distance_to(strike.point)
			_cue("reaper_impact",-6.-minf(15.,distance*.055))
	for id in seen.keys():
		if not live.has(id):seen.erase(id)
