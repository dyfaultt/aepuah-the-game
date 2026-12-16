extends SceneTree
## Real fighters and physics, with deterministic protocol/host/replica checks.
const Match=preload("res://lan_match.gd")
const Controls=preload("res://lan_input.gd")
var checks:=0
var failures:Array=[]

func expect(ok:bool,why:String):
	checks+=1
	if not ok:failures.append(why);push_error(why)

func _initialize():call_deferred("run")

func run():
	create_timer(25.).timeout.connect(func():push_error("LAN apocalypse unit timeout");quit(1))
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.test=true
	g.lan.hosting=true
	g.lan.players={1:{"hero":1,"ready":true},2:{"hero":2,"ready":true}}
	g.kind=1
	var m:=Match.new()
	g.lan_match=m
	g.start()
	m.countdown=0.
	m.waiting=false
	var actor=m.by_hero[2]
	var enemy=m.by_hero[1]
	actor.position=Vector3(20.,.12,15.)
	enemy.position=Vector3(23.,.12,15.)
	for a in g.fighters:
		a.spawn_delay=0.
		a.opening=false
		a.invul=0.
		a.impact_pause=0.
		a.guard=false
	await physics_frame
	await physics_frame
	var d=m.drivers[actor.number]
	var packet:=m.local.sample(g,0.,false)
	packet[5]=10.
	packet.append(Controls.APOCALYPSE_STRIKE)
	d.accept(packet,m.age)
	expect(d.pressed==Controls.APOCALYPSE_STRIKE,"new aerial command reaches host driver")
	d.pressed=0
	d.accept(packet,m.age)
	expect(d.pressed==0,"replayed action serial is ignored")
	var invalid:=packet.duplicate()
	invalid[5]=11.
	invalid[11]=1.1
	d.accept(invalid,m.age)
	expect(d.sequence==10 and d.pressed==0,"offscreen forged cursor rejected")
	invalid=packet.duplicate();invalid[5]=11.;invalid[16]=NAN
	d.accept(invalid,m.age)
	expect(d.sequence==10,"nonfinite lens rejected before ray query")
	invalid=packet.duplicate();invalid[5]=11.;invalid[15]=400.
	d.accept(invalid,m.age)
	expect(d.sequence==10,"forged camera altitude rejected")
	var motion:=packet.slice(0,Controls.MOTION_SIZE)
	motion[5]=12.
	d.accept(motion,m.age)
	packet[5]=11.;packet[11]=.7
	d.accept(packet,m.age)
	expect(d.sequence==12 and is_equal_approx(d.strike_cursor.x,.7),"late reliable click keeps its own cursor after newer motion")
	d.pressed=Controls.ULTIMATE
	actor.charge=100.
	m._drive(actor,d,0.)
	expect(g.apocalypse.phase=="arrival" and g.apocalypse.caster==actor,"remote R begins host-owned arrival")
	g.apocalypse_view.camera_step(0.)
	g.fx.storm(Vector2.ZERO,46.)
	expect(not g.fx.red_haze.visible and not g.fx.wall.visible and not g.fx.sheets.visible,"shared cinematic suppresses storm geometry despite small ring")
	var elapsed:float=g.elapsed
	var health:float=enemy.hp
	for i in 6:m._host_step(.5)
	expect(g.apocalypse.phase=="swarm" and is_equal_approx(g.elapsed,elapsed),"arrival freezes host round clock for3s")
	expect(actor.ult==20. and enemy.hp==health,"arrival preserves ult duration and enemy health")
	g.apocalypse_view.camera_step(0.)
	expect(g.fx.red_haze.visible and g.fx.wall.visible and g.fx.sheets.visible,"normal camera restores storm visibility")
	actor.casting=0.;actor.stun=0.;actor.hit_cool=0.
	d.pressed=Controls.ULTIMATE
	m._drive(actor,d,0.)
	expect(g.apocalypse.phase=="warning","remote R recast accepted by host")
	g.apocalypse.advance(2.)
	expect(g.apocalypse.phase=="flood" and g.apocalypse.water_height==1.1,"host starts waist-high flood")
	expect(actor.position.y==65. and actor.ult==20.,"controller lifts body without owning ult clock")
	var original_player=g.player
	g.player=actor
	g.apocalypse_view.camera_step(0.)
	g.fx.storm(Vector2.ZERO,46.,5.)
	expect(not g.fx.red_haze.visible and not g.fx.wall.visible and not g.fx.sheets.visible,"local aerial command stays readable even outside ring")
	g.player=original_player
	g.apocalypse_view.camera_step(0.)
	expect(g.fx.red_haze.visible and g.fx.wall.visible,"other ground player keeps normal storm visuals")
	d.strike_cursor=Vector2(.5,.5)
	d.strike_focus=Vector2(23.,15.)
	d.strike_altitude=165.
	d.strike_aspect=16./9.
	expect(m.apocalypse.command(actor,d),"host recomputes normalized aerial ray onto ground")
	expect(g.apocalypse.strikes.size()==1 and g.apocalypse.strikes[0].point.distance_to(enemy.position)<.3,"host landing point matches center cursor")
	expect(not m.apocalypse.command(actor,d),"server strike cooldown rejects repeated forged clicks")
	expect(not m.apocalypse.command(enemy,d),"other hero cannot command caster apocalypse")
	# Freeze a real snapshot, then make this same world a read-only replica.
	actor.braeden.cloud_left=4.
	actor.braeden.swap_ready=true
	actor.last_can=Vector3(22.,.12,15.)
	enemy.braeden.funk_marks[actor]={"stacks":2,"left":4.,"cloud_gate":.1}
	var snapshot:Dictionary=m.apocalypse.capture()
	var wire:Dictionary=bytes_to_var(var_to_bytes(snapshot))
	expect(wire.phase=="flood" and wire.caster==actor.number,"apocalypse snapshot contains serializable state and actor index")
	g.lan.hosting=false
	actor.braeden.cloud_left=0.
	enemy.braeden.funk_marks.clear()
	m.apocalypse.receive(wire)
	expect(actor.braeden.cloud_left==4. and actor.braeden.swap_ready,"cloud lifetime and recast state replicate")
	expect(enemy.braeden.funk_for(actor)==2,"Funk stacks replicate with resolved source actor")
	var hp:float=enemy.hp
	var total_damage:float=actor.stats.damage
	for i in 120:
		g.apocalypse.advance(1./60.)
		m.apocalypse.render(1./60.)
	expect(enemy.hp==hp and actor.stats.damage==total_damage,"client render cannot tick flood or resolve pending hits")
	expect(not g.apocalypse.command_strike(enemy.position),"client cannot directly enqueue gameplay strike")
	expect(not m.apocalypse.command(actor,d),"client cannot run host ray command bridge")
	expect(g.apocalypse.strikes.size()==1 and not g.apocalypse.strikes[0].hit,"client never invents host impact")
	var stopped:float=g.apocalypse.age
	m.apocalypse.render(1.)
	expect(g.apocalypse.age==stopped,"stale snapshot freezes visual prediction")
	g.lan.hosting=true
	g.apocalypse.clear()
	expect(actor.position.distance_to(Vector3(20.,.12,15.))<.01,"host cleanup restores takeoff position")
	g.clear_round()
	print("LAN APOCALYPSE UNIT CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
