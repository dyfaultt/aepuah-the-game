extends RefCounted
## A single quiet, synthesised room-tone loop. The building changes the
## motor frequency, the air and the amount of noise, not the music setting.
var speaker:AudioStreamPlayer
var clips:=[]
var last:=-1
var gain:=0.
func make(key:int)->AudioStreamWAV:
	var clip:=AudioStreamWAV.new()
	clip.mix_rate=12000
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	var count:=clip.mix_rate*2
	var samples:=PackedByteArray()
	samples.resize(count*2)
	var rng:=RandomNumberGenerator.new()
	rng.seed=422+key
	var air:=0.
	var hz:float=[53.,59.,78.,125.,92.,42.][key]
	for j in count:
		var t:=float(j)/clip.mix_rate
		air=lerpf(air,rng.randf_range(-1.,1.),.105 if key!=3 else .5)
		var fan:=sin(TAU*t*hz)+.41*sin(TAU*t*(hz*2.+.5))
		var motion:=.65+.23*cos(TAU*t*1.5)
		var noise:float=(air*(.22 if key==0 else .58)+fan*(.004 if key==3 else .081))*motion
		if key==5:noise+=.041*sin(TAU*t*63.)
		var edge:=minf(1.,float(mini(j,count-j))/214.)
		samples.encode_s16(j*2,clampi(roundi(noise*edge*31628.),-32767,32767))
	clip.data=samples
	clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
	clip.loop_end=count
	return clip
func update(arena,dt:float):
	if not speaker:
		speaker=AudioStreamPlayer.new()
		arena.add_child(speaker)
		clips.resize(6)
	var active:String=arena.campus.rooms.active_site
	var key:=-1
	if active in ["memorial","library"]:key=0
	elif active=="hell":key=5
	elif active in ["market","soda","depot","books","bakery","records"]:key=2
	elif active=="dodge":key=4
	elif active!="":key=1
	elif arena.player.position.distance_squared_to(Vector3.ZERO)<126.:key=3
	if last!=key:
		gain=move_toward(gain,0.,dt*5.)
		if gain==0.:
			last=key
			speaker.stop()
			if key>=0:
				if not clips[key]:clips[key]=make(key)
				speaker.stream=clips[key]
				speaker.volume_db=-65.
				speaker.play()
	elif key>=0:
		gain=move_toward(gain,1.,dt*2.1)
	speaker.volume_db=linear_to_db(maxf(.0001,gain))-(20. if arena.exploring else 27.)
func stop():
	if speaker:speaker.stop()
	last=-1
	gain=0.
