extends SceneTree
## Real-scene regression for the Reaper arrival, flood and commanded strikes.
## --headless --path game --fixed-fps 60 --audio-driver Dummy --script ../tools/braeden_apocalypse_test.gd
var game
var p
var apoc
var low
var high
var third
var platform:StaticBody3D
var checks:=0
var errors:Array[String]=[]

func _initialize():call_deferred("run")

func expect(ok:bool,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func near(actual:float,want:float,why:String,tolerance:=.03):
	expect(absf(actual-want)<=tolerance,"%s (%s vs %s)"%[why,actual,want])

func step(frames:int):game.survey_step(frames)

func place(actor,point:Vector3,kind:=4):
	actor.clear_move()
	actor.setup(game,actor.number,kind,point)
	actor.next_think=999.
	actor.opening=true
	actor.facing=Vector3.FORWARD if actor==p else Vector3.BACK
	actor.rotation.y=0. if actor==p else PI

func start(kind:=2):
	apoc.clear()
	game.apocalypse_view.clear()
	game.apocalypse_fx.clear()
	game.set_mode("game")
	game.fx.reset()
	game.elapsed=0.
	game.creature_cd=999.
	game.fine_time=999.
	game.arrived=true
	game.end_web_hold()
	game.eliminations.clear()
	for actor in game.fighters:
		actor.alive=true
		actor.spawn_delay=999.
	place(p,game.campus.position+Vector3(0.,.05,24.),kind)
	platform.position=p.position+Vector3(8.,1.45,0.)
	platform.force_update_transform()
	game.yaw=.23
	game.pitch=-.19
	step(6)

func awaken(actor=null):
	if actor==null:actor=p
	actor.charge=100.
	actor.cast(2)
	expect(apoc.phase=="arrival" and apoc.caster==actor,"first R begins the shared Reaper arrival")
	step(214)
	expect(apoc.phase=="swarm" and actor.is_swarm(),"arrival releases the transformed combat form")

func flood():
	awaken()
	p.cast(2)
	expect(apoc.phase=="warning","second R begins the flood warning")
	step(124)
	expect(apoc.phase=="flood","two-second warning becomes the flood")

func key_event(code:int):
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=true
	var was_survey:bool=game.survey
	game.survey=false
	game._input(event)
	game.survey=was_survey

func click_event():
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	event.position=game.get_viewport().get_visible_rect().size*.5
	var was_survey:bool=game.survey
	game.survey=false
	game._input(event)
	game.survey=was_survey

func arrival_and_clock():
	start()
	place(low,p.position+Vector3.FORWARD*4.)
	p.cds=[4.,6.]
	low.cds=[3.,5.]
	low.walk=Vector3.RIGHT
	p.charge=100.
	p.cast(2)
	var remaining:float=p.ult
	var time:float=game.elapsed
	var position:Vector3=low.position
	var timers:Array=low.cds.duplicate()
	expect(apoc.cinematic(),"arrival is a global cinematic")
	near(remaining,20.,"arrival reserves the full twenty-second form")
	near(p.charge,0.,"arrival consumes the full meter once")
	var casts:float=p.stats.casts
	key_event(KEY_Q)
	key_event(KEY_F)
	click_event()
	expect(p.stats.casts==casts and p.hitting<=0.,"arrival suppresses gameplay ability and attack inputs")
	step(90)
	near(game.elapsed,time,"arrival freezes the match clock")
	near(p.ult,remaining,"arrival does not consume the twenty-second form clock")
	expect(low.position==position and low.cds==timers,"arrival freezes opponents and their cooldowns")
	var age:float=apoc.age
	game.set_mode("pause")
	game.survey=false
	game._physics_process(.5)
	game.survey=true
	near(apoc.age,age,"pause freezes the cinematic itself")
	game.set_mode("game")
	step(94)
	expect(not apoc.cinematic() and apoc.phase=="swarm","arrival ends after three unpaused seconds")
	step(60)
	expect(game.elapsed>time+.95 and p.ult<remaining-.95,"ordinary clocks resume after arrival")

	start(0)
	place(low,p.position+Vector3(15.,0.,-8.),2)
	low.charge=100.
	low.cast(2)
	expect(apoc.cinematic() and apoc.caster==low,"an opponent Braeden triggers the same global arrival")
	expect(game.apocalypse_view.camera_step(0.),"opponent arrival also owns the local player's camera")
	casts=p.stats.casts
	click_event()
	key_event(KEY_Q)
	expect(p.hitting<=0. and p.stats.casts==casts,"opponent arrival suppresses the local player's combat input")
	step(184)
	expect(not game.apocalypse_view.camera_step(0.),"arrival gives the camera back to a non-Braeden player")

func recast_and_flood():
	start()
	awaken()
	var origin:Vector3=p.position
	var remaining:float=p.ult
	var casts:float=p.stats.casts
	p.cast(2)
	expect(apoc.phase=="warning" and apoc.recast_used,"second R is a one-use contextual recast")
	near(p.ult,remaining,"recast does not refill the ultimate clock")
	near(p.stats.casts,casts+1.,"recast records one activation")
	p.cast(2)
	near(p.stats.casts,casts+1.,"repeated R cannot start another flood")
	expect(not apoc.command_strike(origin),"strikes cannot begin before the flood warning ends")
	place(low,origin+Vector3.FORWARD*4.)
	place(high,platform.position+Vector3.UP*1.56)
	step(110)
	expect(apoc.phase=="warning" and low.hp==100.,"warning gives low-ground fighters time to leave")
	step(14)
	expect(apoc.phase=="flood","flood begins after its warning")
	near(p.position.y,65.,"commander reaches the sixty-five-meter vantage")
	near(apoc.water_height,1.1,"beer flood uses the actual 1.1-meter waterline")
	expect(high.is_on_floor() and high.position.y>apoc.water_height,"physical high-ground platform keeps feet above water")
	var low_hp:float=low.hp
	var high_hp:float=high.hp
	p.hp=40.
	step(60)
	near(low.hp,low_hp-1.,"low feet take one HP per second")
	near(high.hp,high_hp,"high-ground feet take no flood damage")
	near(p.hp,40.,"flood grants its commander no automatic lifesteal")
	remaining=p.ult
	var phase_age:float=apoc.age
	game.set_mode("pause")
	game.survey=false
	game._physics_process(1.)
	game.survey=true
	near(apoc.age,phase_age,"pause freezes flood simulation")
	near(p.ult,remaining,"pause freezes commander form duration")
	game.set_mode("game")
	low.invul=2.
	low_hp=low.hp
	step(60)
	near(low.hp,low_hp,"shared immunity protects against the flood tick")
	expect(not apoc.can_recast(p),"flood never re-arms the second R")

func strikes_and_conversion():
	start()
	flood()
	var point:Vector3=apoc.origin+Vector3.FORWARD*6.
	place(low,point)
	low.hp=150.
	var roster_count:int=game.fighters.size()
	var kills:float=p.stats.kills
	expect(not apoc.command_strike(Vector3.INF),"non-finite strike input is rejected")
	expect(not apoc.command_strike(Vector3(game.LIMIT+1.,0.,0.)),"out-of-arena strike input is rejected")
	expect(apoc.command_strike(point),"commander can order a point strike")
	expect(not apoc.command_strike(point+Vector3.RIGHT),"rapid duplicate input respects the strike interval")
	step(43)
	expect(not apoc.held(low) and low.hp==150.,"strike telegraph deals no early damage")
	step(13)
	expect(apoc.held(low) and low.alive,"clean impact grabs a living healthy victim")
	expect(low.hp<=126. and low.hp>=125.,"initial impact uses the shared twenty-four-damage hit")
	var grabbed_at:Vector3=low.position
	low.walk=Vector3.RIGHT
	step(6)
	expect(apoc.held(low) and low.position.distance_to(grabbed_at)<.05,"captured victim stays in the committed crush")
	step(13)
	expect(low.alive and not apoc.held(low),"completed crush releases a living healthy opponent")
	expect(low.hp>=117. and low.hp<=118.,"initial hit and crush have bounded combined damage")
	near(p.stats.kills,kills,"a surviving echo victim is never recorded as eliminated")
	expect(low.hit_chain.escape>0.,"release grants the victim a real escape window")
	expect(apoc.army.size()==1,"a clean strike recruits one temporary copy")
	expect(game.fighters.size()==roster_count,"fly echoes never add contestants to the live roster")
	expect(apoc.command_strike(point+Vector3.RIGHT*16.),"another point can be commanded after the strike interval")
	expect(apoc.strikes.size()>=2 and apoc.strikes[0].kind!=apoc.strikes[1].kind,"commands retain their points and alternate hand and foot")
	for i in 12:
		apoc.command_strike(apoc.origin+Vector3(20.+i,0.,-12.))
		var waiting:=0
		for strike in apoc.strikes:
			if not strike.hit:waiting+=1
		expect(waiting<=3,"rapid command sequence stays within three pending strikes "+str(i))
		step(4)

func defenses_and_capture_cleanup():
	for defense in ["guard","dodge","immune"]:
		start()
		flood()
		var point:Vector3=apoc.origin+Vector3.FORWARD*6.
		place(low,point)
		if defense=="guard":
			low.guard=true
			low.guard_age=1.
		elif defense=="dodge":low.dodge=2.
		else:low.invul=2.
		apoc.command_strike(point)
		step(57)
		expect(low.alive and not apoc.held(low),defense+" prevents the giant strike's capture")
		if defense=="guard":expect(low.hp>90.,"guard reduces the initial shared strike damage")
		else:near(low.hp,100.,defense+" prevents the initial strike damage")
		step(40)
		expect(low.alive and apoc.army.is_empty(),defense+" never turns into a delayed crush or conversion")
	start()
	flood()
	place(low,apoc.origin+Vector3.FORWARD*6.)
	apoc.command_strike(low.position)
	step(57)
	expect(apoc.held(low),"capture cleanup scenario reaches a real grab")
	apoc.clear()
	expect(not apoc.held(low) and low.alive,"clearing the ultimate releases a living captured victim")
	step(45)
	expect(low.alive,"cancelled capture cannot crush later")

func army_and_lifetime():
	start()
	flood()
	var point:Vector3=apoc.origin+Vector3.FORWARD*6.
	for i in 3:
		var victim=game.fighters[4+i]
		place(victim,point+Vector3(float(i%3)*.4,0.,float(i/3)*.4))
		victim.hp=150.
	apoc.command_strike(point)
	step(76)
	expect(apoc.army.size()==1,"an area strike creates at most one fly echo")
	expect(low.alive and high.alive and third.alive,"echo recruitment leaves all healthy victims playing")
	for i in 3:
		var victim=game.fighters[7+i]
		var next_point:Vector3=point+Vector3(-10.+10.*i,0.,-10.)
		place(victim,next_point)
		victim.hp=150.
		apoc.command_strike(next_point)
		step(76)
	expect(apoc.army.size()==3,"fly army has a hard three-echo cap")
	expect(game.fighters.size()==game.ROSTER,"fly echoes stay outside the competitive roster")
	var survivor=game.fighters[12]
	place(survivor,point+Vector3.RIGHT*1.5)
	p.hp=40.
	for actor in [low,high,third]:actor.spawn_delay=999.
	step(95)
	expect(survivor.hp<99.,"fly echoes attack a remaining opponent")
	expect(survivor.hit_chain.left<=0.,"automatic fly attacks cannot own or extend a hit chain")
	near(p.hp,40.,"fly-army and flood damage grant no passive healing")
	for member in apoc.army:
		expect(member.left<=8.,"each echo has at most eight seconds of remaining life")
	var origin:Vector3=apoc.origin
	p.ult=.02
	step(5)
	expect(apoc.phase=="idle" and apoc.army.is_empty() and apoc.strikes.is_empty() and apoc.captures.is_empty(),"ultimate expiry retires army, pending strikes and captures")
	near(apoc.water_height,0.,"ultimate expiry drains the flood")
	near(p.flat(p.position-origin).length(),0.,"commander returns to the recast location")
	expect(p.position.y<2.2 and not game.apocalypse_view.camera_step(0.),"expiry restores ground control and the ordinary camera")

func echo_expiry_and_recruitment():
	start()
	flood()
	var point:Vector3=apoc.origin+Vector3.FORWARD*6.
	place(low,point)
	low.hp=400.
	apoc.command_strike(point)
	step(76)
	expect(apoc.army.size()==1 and low.alive,"recruitment starts with a living source and one copy")
	apoc.command_strike(low.position)
	step(57)
	expect(not apoc.held(low),"recently released victims cannot be grabbed again immediately")
	expect(apoc.army.size()==1,"a repeated hit cannot create a second echo of the same victim")
	step(445)
	expect(apoc.army.is_empty(),"echo expires after eight seconds even while the ultimate remains active")
	apoc.command_strike(low.position)
	step(76)
	expect(apoc.army.is_empty() and low.alive,"ten-second recruitment cooldown prevents immediately replacing an expired copy")
	step(75)
	apoc.command_strike(low.position)
	step(76)
	expect(apoc.army.size()==1 and low.alive,"a later eligible strike can recruit a new temporary copy")

func inputs_death_and_retry():
	start()
	flood()
	var origin:Vector3=apoc.origin
	var casts:float=p.stats.casts
	key_event(KEY_Q)
	key_event(KEY_F)
	key_event(KEY_SPACE)
	expect(p.stats.casts==casts and p.hitting<=0.,"commander mode suppresses ground abilities and jumping")
	game.camera_step(0.)
	click_event()
	expect(not apoc.strikes.is_empty() and p.hitting<=0.,"aerial left click commands a strike instead of a basic attack")
	p.die(null)
	step(2)
	expect(apoc.phase=="idle" and apoc.water_height==0. and apoc.army.is_empty(),"commander death clears the flood and army")
	near(p.flat(p.position-origin).length(),0.,"commander death restores the original world location")
	game.start()
	game.stage_survey()
	p=game.player
	expect(apoc.phase=="idle" and apoc.caster==null and apoc.strikes.is_empty() and apoc.captures.is_empty(),"retry inherits no apocalypse state")
	expect(game.fighters.size()==game.ROSTER,"retry creates exactly the normal twenty-four contestants")
	expect(not game.apocalypse_view.camera_step(0.),"retry uses the normal gameplay camera")

func commander_storm_damage():
	start()
	flood()
	var saved_zone:Vector2=game.zone
	var saved_radius:float=game.radius
	game.zone=p.xz()+Vector2(20.,0.)
	game.radius=1.
	p.hp=100.
	p.fine_tick=0.
	p.advance(1./60.)
	near(p.hp,97.,"elevated commander still pays the ordinary outside-ring fine")
	near(p.position.y,65.,"storm damage does not cancel the active command vantage")
	p.invul=1.
	p.fine_tick=0.
	p.advance(1./60.)
	near(p.hp,97.,"commander storm damage retains shared immunity rules")
	game.zone=saved_zone
	game.radius=saved_radius

func run():
	seed(720113)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.autoplay=false
	game.kind=2
	game.start()
	game.stage_survey()
	p=game.player
	apoc=game.apocalypse
	low=game.fighters[4]
	high=game.fighters[5]
	third=game.fighters[6]
	platform=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(4.,3.,4.)
	collision.shape=shape
	platform.add_child(collision)
	game.add_child(platform)
	await physics_frame
	arrival_and_clock()
	recast_and_flood()
	strikes_and_conversion()
	defenses_and_capture_cleanup()
	army_and_lifetime()
	echo_expiry_and_recruitment()
	commander_storm_damage()
	inputs_death_and_retry()
	print("BRAEDEN APOCALYPSE CHECKS ",checks," failed ",errors)
	game.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
