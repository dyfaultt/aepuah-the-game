extends SceneTree
## Godot --headless --path game --script ../tools/lan_motion_test.gd
## Feed deterministic delivery times and inputs without sockets or a campus.
const Replica=preload("res://lan_replica.gd")
const Controls=preload("res://lan_input.gd")
const DT:=1./60.
var checks:=0
var failures:=[]

class Walker extends CharacterBody3D:
	var kind:=2
	var carried_by
	var vibe
	var pose_action:="idle"
	var stamina:=100.
	var stun:=0.
	func clear_move():pass
	func clear_twister():pass

func expect(ok:bool,what:String):
	checks+=1
	if not ok:failures.append(what)

func _initialize():call_deferred("run")

func run():
	remote_motion()
	pending_inputs()
	await local_motion()
	print("LAN MOTION CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)

func remote_motion():
	var motion:=Replica.Motion.new()
	var delay:=Replica.Motion.DELAY
	motion.push(0.,Vector3.ZERO,0.,false,delay)
	# Host runs at six m/s. Every other tick sends a snapshot. Some arrive
	# together, and some are missing. The rendering clock keeps ticking.
	var jitter:=[0,2,0,3,1,0,0,1,0,1]
	var tick:=2
	var previous:=Vector3.ZERO
	var worst:=0.
	var minimum:=INF
	var bounded:=true
	for frame in range(1,241):
		while tick+jitter[(tick/2)%jitter.size()]<=frame:
			if tick%40!=14:
				motion.push(tick*DT,Vector3.RIGHT*(tick*.1),0.,false,delay)
			tick+=2
		var current:=motion.sample(DT,delay)
		if frame>12:
			worst=maxf(worst,current.x-previous.x)
			minimum=minf(minimum,current.x-previous.x)
		bounded=bounded and current.x<=motion.points.back().x+.00001 and motion.points.size()<=motion.MAX_SAMPLES
		previous=current
	expect(bounded,"remote history bounded without extrapolation")
	expect(minimum>.075 and worst<.125,"steady travel despite jitter and drops (%f..%f)"%[minimum,worst])
	for i in 30:motion.sample(DT,delay)
	expect(motion.sample(DT,delay)==motion.points.back(),"stall holds last confirmed position")
	expect(motion.push(5.,Vector3.RIGHT*24.,PI-.05,false,delay),"discard history on resume")
	motion.push(5.+2.*DT,Vector3.RIGHT*24.2,-PI+.05,false,delay)
	motion.sample(delay+DT,delay)
	expect(absf(motion.yaw)>3.,"yaw takes short path across PI")
	var warp:=Vector3(-18.,8.,1.)
	expect(motion.push(5.+4.*DT,warp,0.,false,delay) and motion.sample(DT,delay)==warp,"snap teleport")
	expect(motion.push(5.+6.*DT,warp+Vector3.UP,0.,true,delay) and motion.points.size()==1,"reset on elimination")
	expect(not motion.push(5.+8.*DT,warp+Vector3.LEFT*10.,0.,false,delay,300.),"interpolate a high-speed Twister")

func input_at(serial:int,x:float)->PackedFloat32Array:
	return PackedFloat32Array([x,0.,0.,0.,0.,serial,0.,0.,0.,0.,49.])

func pending_inputs():
	var walk:=Controls.WalkPrediction.new()
	var shown:=Vector3.ZERO
	for i in range(1,3):
		walk.record(input_at(i,1.),100.,1.)
		shown=walk.project(Vector3.ZERO,Vector3.ZERO,shown,DT)
		if i==1:expect(shown.x>.01,"first input moves before a reply")
	walk.acknowledge(1)
	walk.record(input_at(3,1.),100.,1.)
	var host:=Vector3.RIGHT*(.8*DT)
	shown=host+walk.project(host,Vector3.RIGHT*.8,shown,DT)
	expect(is_equal_approx(shown.x,(.8+1.6+2.4)*DT),"partial acknowledgement does not double movement")
	for i in range(4,51):walk.record(input_at(i,1.),100.,1.)
	expect(walk.serials.size()==6,"at most 100 ms of pending input")
	var lead:=walk.project(host,Vector3.RIGHT*40.,Vector3.RIGHT*10.,DT)
	expect(lead.length()<=.95001,"bounded correction after large divergence")
	walk.acknowledge(50)
	walk.record(input_at(51,0.),100.,1.)
	var residual:=Vector3.RIGHT*.42
	for i in 20:residual=walk.project(Vector3.ZERO,Vector3.ZERO,residual,DT)
	expect(residual.length()<.001,"settle corrected position")
	# Two input ticks in transit, plus one waiting for the next 30 Hz snapshot.
	# With a matching host, a steady jog must never pause on an acknowledgement.
	walk.clear()
	shown=Vector3.ZERO
	var worst:=0.
	for serial in range(1,61):
		var ack:=maxi(0,serial-2)
		ack-=ack%2
		host=Vector3.RIGHT*(ack*DT*5.65)
		walk.acknowledge(ack)
		walk.record(input_at(serial,1.),100.,1.)
		shown=host+walk.project(host,Vector3.RIGHT*5.65,shown,DT)
		worst=maxf(worst,absf(shown.x-serial*DT*5.65))
	expect(worst<.0001,"steady jog at 60 Hz with 30 Hz snapshots")

func local_motion():
	var replica:=Replica.new()
	var t:=Replica.Track.new()
	var a:=Walker.new()
	var body:=CollisionShape3D.new()
	body.shape=CapsuleShape3D.new()
	body.shape.radius=.4
	body.position.y=1.
	a.add_child(body)
	root.add_child(a)
	var wall:=StaticBody3D.new()
	var block:=CollisionShape3D.new()
	block.shape=BoxShape3D.new()
	block.shape.size=Vector3(.2,3.,2.)
	wall.add_child(block)
	wall.position=Vector3(.7,1.,0.)
	root.add_child(wall)
	await physics_frame
	await physics_frame
	replica.tracks[a]=t
	t.motion.push(1.,Vector3.ZERO,0.,true,t.delay)
	t.floor=true
	t.ack=0
	a.velocity=Vector3.RIGHT*5.65
	var stopped_at:=0.
	for i in range(1,31):
		replica.local_input(a,input_at(i,1.),true)
		t.age+=DT
		a.position=replica._local_position(a,t,Vector3.ZERO,DT)
		if i==7:stopped_at=a.position.x
	expect(stopped_at>.1 and stopped_at<=.201,"guest capsule stops before wall")
	expect(a.position.x==stopped_at and a.velocity==Vector3.RIGHT*5.65,"stall freezes preview without mutating host velocity")
	t.age=0.
	a.pose_action="hit"
	replica.local_input(a,input_at(31,1.),true)
	expect(replica._walk.serials.is_empty(),"combat drops prediction")
	a.pose_action="run"
	t.floor=false
	replica.local_input(a,input_at(32,1.),true)
	expect(replica._walk.serials.is_empty(),"no airborne prediction")
	t.floor=true
	replica.local_input(a,input_at(33,1.),true)
	replica.local_input(a,input_at(34,0.),false)
	expect(replica._walk.serials.is_empty(),"menu releases preview")
	replica.local_input(a,input_at(35,1.),true)
	replica._lead=Vector3.RIGHT*.3
	a.carried_by=body
	replica.local_input(a,input_at(36,1.),true)
	expect(replica._walk.serials.is_empty() and replica._lead==Vector3.ZERO,"grab clears pending walk and correction")
	a.carried_by=null
	a.kind=3
	a.vibe={"typing":true,"suit":{"active":false}}
	replica.local_input(a,input_at(37,1.),true)
	expect(replica._walk.serials.is_empty(),"typing locks movement before the next host pose")
	a.vibe.typing=false
	a.vibe.suit.active=true
	replica.local_input(a,input_at(38,1.),true)
	expect(replica._walk.serials.is_empty(),"touching ground during Overdrive cannot start a walk")
	a.vibe.suit.active=false
	replica.local_input(a,input_at(39,1.),true)
	expect(replica._walk.serials==[39],"walking resumes after suit shutdown")
	replica.clear()
	expect(replica.tracks.is_empty() and replica._walk.serials.is_empty() and replica._lead==Vector3.ZERO,"fresh round drops history")
