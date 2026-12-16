extends SceneTree
# Run against the real campus and real actor objects with a 60 Hz clock.
const MOVES = preload("res://melee.gd")
const BODY = MOVES.BODY_RADIUS
var game
var p
var target
var errors=[]
var checks=0
func expect(ok,why):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)
func _initialize():call_deferred("run")
func setup(k):
	game.autoplay=false
	game.kind=k
	game.start()
	game.stage_survey()
	p=game.player
	target=game.fighters[4]
	for a in game.fighters:
		if a!=p:a.spawn_delay=99.
	if not p.is_on_floor():step(6)
func step(n):game.survey_step(n)
func near(at):
	target.spawn_delay=0.
	target.position=p.position+at
	target.rotation.y=PI
	target.facing=Vector3.BACK
	target.visible=true
func graze(edge:Vector3,normal:Vector3,lab:String):
	var inside=edge+normal*(BODY-.01)
	var beyond=edge+normal*(BODY+.01)
	expect(not p.covers(inside),lab+" center outside footprint")
	expect(p.covers(inside,BODY),lab+" body overlaps edge")
	expect(not p.covers(beyond,BODY),lab+" body clear of edge")
func shapes(k):
	expect(p.in_height(MOVES.UP) and not p.in_height(MOVES.UP+.01),"upper vertical limit")
	expect(p.in_height(-MOVES.FLOOR_DOWN) and not p.in_height(-MOVES.FLOOR_DOWN-.01),"lower grounded limit")
	for i in 4:
		p.stamina=100.
		p.begin_beat(i)
		var end=p.attack_range
		var radius=p.attack_width
		var center=p.position+p.attack_dir*(end-radius)
		var lab="%d beat %d"%[k,i]
		var shader=p.cue.material_override
		expect(is_equal_approx(shader.get_shader_parameter("radius"),end),lab+" VFX range")
		expect(p.covers(p.position+p.attack_dir*(end-.013)),lab+" end")
		expect(not p.covers(p.position+p.attack_dir*(end+.013)),lab+" miss")
		expect(not p.covers(p.position+p.attack_dir+Vector3.UP*4.),lab+" vertical rejection")
		var side=p.attack_dir.cross(Vector3.UP)
		graze(p.position+p.attack_dir*end,p.attack_dir,lab+" reach")
		if p.attack_shape=="line":
			expect(shader.get_shader_parameter("lane"),lab+" lane")
			expect(p.covers(p.position+p.attack_dir+Vector3.RIGHT*(radius-.01)),lab+" inside lane")
			expect(not p.covers(p.position+p.attack_dir+Vector3.RIGHT*(radius+.01)),lab+" outside lane")
			expect(not p.covers(p.position-p.attack_dir*.1),lab+" behind")
			graze(p.position+p.attack_dir+side*radius,side,lab+" lane")
			graze(p.position+p.attack_dir*end+side*radius,(p.attack_dir+side).normalized(),lab+" corner")
		if p.attack_shape=="circle":
			expect(p.cue.position.distance_to(Vector3(center.x,.12,center.z))<.001,lab+" centered correctly")
			expect(p.covers(center+Vector3.RIGHT*(radius-.01)),lab+" inside disc")
			expect(not p.covers(center+Vector3.RIGHT*(radius+.01)),lab+" outside disc")
			expect(p.covers(p.position-p.attack_dir)==(radius==end),lab+" behind on full circle only")
			graze(center+side*radius,side,lab+" disc")
		if p.attack_shape=="arc":
			expect(p.covers(p.position+p.attack_dir.rotated(Vector3.UP,p.attack_half-.01)),lab+" inner angle")
			expect(not p.covers(p.position+p.attack_dir.rotated(Vector3.UP,p.attack_half+.01)),lab+" outer angle")
			var radial=p.attack_dir.rotated(Vector3.UP,p.attack_half)
			var tangent=radial.rotated(Vector3.UP,PI*.5)
			graze(p.position+radial*end*.67,tangent,lab+" arc")
			graze(p.position+radial*end,(radial+tangent).normalized(),lab+" arc tip")
		p.cancel_chain()
func grazing_hit(k):
	# Place two bodies across opposite sides of the already aimed shape.
	# Only the one that intersects should lose health when the beat releases.
	p.stamina=100.
	p.begin_beat([0,0,3,1][k])
	var side=p.attack_dir.cross(Vector3.UP)
	var center=p.attack_dir*(p.attack_range-p.attack_width)
	var edge=center+side*p.attack_width
	var normal=side
	if p.attack_shape=="arc":
		var radial=p.attack_dir.rotated(Vector3.UP,p.attack_half)
		edge=radial*p.attack_range*.75
		normal=radial.rotated(Vector3.UP,PI*.5)
	elif p.attack_shape=="line":
		edge=p.attack_dir*1.5+side*p.attack_width
	near(edge+normal*(BODY-.01))
	var miss=game.fighters[5]
	miss.spawn_delay=0.
	miss.position=p.position+(edge+normal*(BODY+.01)).bounce(side)
	p.smack()
	expect(target.hp<100. and miss.hp==100. and p.landed==1,"grazing damage "+str(k))
	p.cancel_chain()
func dodge_window(air:bool):
	near(Vector3.FORWARD*1.6)
	if air:
		p.jump()
		step(8)
	var desc=("air " if air else "roll ")+str(p.kind)
	var charge=p.charge
	p.evade(Vector3.RIGHT)
	var frames=ceili(p.dodge_duration*60.)
	expect(p.air_dash==air and p.dodge>0.,desc+" starts")
	for i in frames:
		var label=desc+" frame "+str(i+1)
		expect(p.dodge>0.,label+" active")
		p.take(target,7.,4.)
		expect(not target.pet_hit(p,8.,2.,target.position),label+" pet blocked")
		p.fined(3.)
		expect(p.hp==100. and p.shove==Vector3.ZERO and p.stun<=0.,label+" immune to damage, push and fine")
		expect(p.charge==charge+10.,label+" one dodge reward")
		step(1)
	expect(p.dodge<=0.,desc+" expired on time")
	var hp=p.hp
	p.take(target,7.,0.)
	expect(p.hp<hp,desc+" first exposed frame")
	expect(target.pet_hit(p,8.,0.,target.position),desc+" pet can connect again")
	hp=p.hp
	p.fined(3.)
	expect(is_equal_approx(p.hp,hp-3.),desc+" fines resume")
func simultaneous():
	near(Vector3.FORWARD*1.6)
	var other=game.fighters[5]
	other.spawn_delay=0.
	other.position=p.position+Vector3.RIGHT
	p.take(target,10.,0.)
	var after_first=p.hp
	p.take(other,10.,0.)
	expect(after_first<100. and is_equal_approx(100.-after_first,after_first-p.hp),"two attackers both deal damage in one tick")
func movement(k):
	var at=p.position
	p.strike()
	p.walk=Vector3.RIGHT
	step(11)
	expect(p.hitting>0. and p.position.x>at.x+.22,"steer during attack "+str(k))
	p.walk=Vector3.ZERO
	p.jump()
	step(8)
	expect(p.position.y>.6 and p.hitting>0.,"jump in combo "+str(k))
	expect(p.in_height(-MOVES.AIR_DOWN) and not p.in_height(-MOVES.AIR_DOWN-.01),"lower aerial limit")
	var takeoff=p.position
	p.evade(Vector3.LEFT)
	step(9)
	expect(p.air_dash and p.model.prior=="airdash","air animation")
	expect(p.position.y>.64 and takeoff.x-p.position.x>1.8,"dash travels")
	var trail=game.fx.afterimages.trails.get(p.get_instance_id())
	expect(trail!=null and trail.count>=2,"air silhouettes")
	near(Vector3(-1.65,0,-1.10))
	target.position.y=0.
	p.strike()
	step(10)
	expect(p.hitting>0 and not p.is_on_floor(),"strike queued during dash")
	p.evade(Vector3.RIGHT)
	expect(p.dodge<=0.,"no double air dash")
	step(12)
	expect(not p.is_on_floor() and p.model.prior=="hit" and p.sequence==1,"midair contact "+str(k))
	expect(target.hp<100.,"air strike reaches grounded rival "+str(k))
	step(60)
	expect(p.is_on_floor() and not p.spent_dash,"touchdown")
	p.stamina=100.
	p.evade(Vector3.LEFT)
	step(12)
	expect(not p.air_dash and p.model.prior=="dodge" and trail.count>=2,"ground roll and trail")
	step(47)
	expect(trail.count==0,"trail expired")
func parry():
	near(Vector3.FORWARD*1.53)
	target.strike()
	step(9)
	p.defend(true)
	step(5)
	expect(target.parry_time>0. and p.hp==100.,"perfect parry")
	expect(target.hitting<=0. and not target.queued,"drops combo")
	while target.parry_time>.025:step(1)
	expect(target.parry_time>0. and target.model.prior=="parried","stun is active through frame 59")
	target.strike()
	target.jump()
	target.evade(Vector3.RIGHT)
	expect(target.hitting<=0 and target.dodge<=0 and target.velocity.y<1.,"no action while stunned")
	step(1)
	expect(target.parry_time<=0. and target.stun<=0.,"recovery on frame 60")
	target.strike()
	expect(target.hitting>0.,"can act after recovery")
func barbell():
	near(Vector3.FORWARD*6.)
	var miss=game.fighters[5]
	miss.position=p.position+Vector3(1.48,0,-4.)
	miss.spawn_delay=0.
	var graze_target=game.fighters[6]
	graze_target.position=p.position+Vector3(-1.20,0,-4.)
	graze_target.spawn_delay=0.
	p.begin_beat(3)
	step(12)
	expect(p.model._bar.visible,"bar held on squat")
	step(13)
	expect(p.projectile!=null and not p.model._bar.visible and target.hp==100.,"delayed flight")
	step(10)
	expect(target.hp==100.,"no instant hit at 6m")
	step(12)
	expect(target.hp==75. and graze_target.hp==75. and miss.hp==100.,"swept center, grazing hit and miss")
	step(24)
	expect(p.projectile==null and target.hp==75. and graze_target.hp==75. and p.landed==1,"one hit per target per throw")
func run():
	seed(4321)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	for k in 4:
		setup(k)
		shapes(k)
		grazing_hit(k)
		setup(k)
		movement(k)
		for air in [false,true]:
			setup(k)
			dodge_window(air)
		await physics_frame
	setup(0)
	simultaneous()
	setup(0)
	parry()
	setup(0)
	barbell()
	await physics_frame
	print("COMBAT CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
