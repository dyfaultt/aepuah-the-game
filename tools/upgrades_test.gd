extends SceneTree
## Real chapter drops, fighter pool, combat clock, hit detection and upgrade effects.
## Run with --headless --path game --fixed-fps 60 --script ../tools/upgrades_test.gd.
const LOOT=preload("res://loot.gd")
const POWERS=preload("res://powers.gd")
var game
var hero
var rival
var level:int
var label:String
var checks:=0
var errors:=[]

func _initialize():call_deferred("run")

func expect(ok,why:String):
	checks+=1
	if not ok:
		errors.append(label+why)
		push_error(label+why)

func near(actual:float,want:float,why:String):
	expect(is_equal_approx(actual,want),"%s (%s vs %s)"%[why,actual,want])

func step(frames:int):game.survey_step(frames)

func position_target(meters:float):
	rival.spawn_delay=0.
	rival.hp=100.
	rival.next_think=100.
	rival.walk=Vector3.ZERO
	rival.velocity=Vector3.ZERO
	rival.shove=Vector3.ZERO
	rival.position=hero.position+Vector3.FORWARD*meters

func start(kind:int,lv:int):
	level=lv
	game.kind=kind
	game.start()
	game.stage_survey()
	hero=game.player
	rival=game.fighters[4]
	label="%s level %d "%[game.NAMES[kind],lv]
	for actor in game.fighters:
		if actor!=hero:actor.spawn_delay=99.
	if kind==0:
		# Keep the front of Memorial Hall in range before and after Leg Day.
		hero.position=game.campus.position+Vector3(0,.05,-10.)
		game.pitch=.34
		game.camera_step(0.)
	expect(hero.levels==[1,1,1] and hero.webs==1,"reset levels and web stock")
	expect(hero.cds==[0.,0.] and hero.ult==0. and hero.glow_time==0.,"reset timers")
	expect(not hero.column or not hero.column.visible,"reset column")
	var found:={}
	for box in game.crates:
		if box.id in LOOT.CHAPTER:found[box.id]=box
	expect(found.size()==9 and game.crates.front().id in LOOT.CHAPTER,"nine distinct chapter drops")
	for id in LOOT.CHAPTER:
		expect(found.has(id) and LOOT.category(id)=="UPGRADE" and LOOT.rank(id)==1,"catalogue "+id)
		expect(hero.gear.wants(id,1,false) and not rival.gear.wants(id,1,true),"eligibility "+id)
	expect(not hero.upgrade(-1) and not hero.upgrade(3) and not rival.upgrade(0),"invalid choices and rookie")
	var drops=found.values()
	for tier in range(2,lv+1):
		for slot in 3:
			var box=drops.pop_front()
			var prior=hero.levels.duplicate()
			prior[slot]+=1
			var here=hero.position
			hero.position=box.at
			game.collect(hero,box)
			game.collect(hero,box)
			expect(game.mode=="upgrade","choice offered for "+box.id)
			game.choose(slot)
			expect(game.mode=="game" and box.used and hero.levels==prior,"one slot gains a level")
			hero.position=here
			expect(hero.glow_time==1.2 and hero.column.visible,"level light starts")
			if tier==3:expect(not hero.upgrade(slot),"maxed slot rejected")
	expect(hero.levels==[lv,lv,lv],"all slots at chosen level")
	expect(hero.gear.wants(drops.front().id,1,false)==(lv<3),"chapter eligibility after choices")
	expect(hero.gear.passives.is_empty() and hero.gear.active=="" and hero.buff<=0.,"no unrelated gear bonus")
	for slot in 3:
		var rows=POWERS.STATS[kind][slot]
		expect(rows.size()==2 and not POWERS.NAMES[kind][slot].is_empty(),"upgrade card data")
		for key in rows:
			var row=rows[key]
			if kind==2 and slot==2 and key=="Duration":
				expect(row.size()==4 and row.slice(1)==[20,20,20],"twenty-second swarm at every level")
			else:
				expect(row.size()==4 and row[1]!=row[2] and row[2]!=row[3],"distinct values "+key)
			near(hero.power(slot,key),row[lv],key)
			expect(POWERS.format_stat(row,lv)==str(row[lv])+row[0],"display units "+key)
	if lv>1:
		step(36)
		near(hero.column.material_override.get_shader_parameter("progress"),.5,"beam progress")
		near(hero.glow.get_shader_parameter("progress"),.5,"glow progress")
		expect(hero.model._meshes.front().material_overlay==hero.glow,"glow active")
		step(37)
		expect(hero.glow_time==0. and not hero.column.visible,"light expires")
		expect(hero.model._meshes.front().material_overlay==hero.model._line,"normal outline restored")

func ultimate(seconds:float):
	hero.charge=99.
	hero.cast(2)
	expect(hero.ult<=0.,"not enough ultimate charge")
	hero.charge=100.
	hero.cast(2)
	near(hero.ult,seconds,"ultimate duration")
	near(hero.charge,0.,"ultimate spent")

func dylan_j():
	var seconds:=8-level
	near(hero.webs,level,"initial swings")
	for i in level:
		hero.cast(0)
		expect(hero.swing>0. and hero.webs==level-i-1,"spend swing")
		hero.release_web()
		expect(hero.swing<=0. and hero.webs==level-i-1,"release costs no swing")
		near(hero.cds[0],seconds,"single recharge clock")
	hero.cast(0)
	expect(hero.webs==0 and hero.swing<=0.,"empty swing rejected")
	hero.velocity=Vector3.ZERO
	for i in level:
		step(seconds*60-1)
		expect(hero.webs==i,"no early swing")
		step(1)
		expect(hero.webs==i+1,"one swing per interval")
	near(hero.cds[0],0.,"charge timer stops at cap")
	hero.jump()
	step(12)
	hero.cast(1)
	expect(hero.landing and hero.cds[1]==12.,"start Leg Day")
	for i in 75:
		step(1)
		if not hero.landing:break
	expect(not hero.landing and hero.waves.size()==1,"landing releases one shockwave")
	if hero.waves.is_empty():return
	var radius:float=[6.3,7.4,8.6][level-1]
	near(hero.waves.front().radius,radius,"slam radius")
	position_target(radius-.1)
	step(25)
	near(100.-rival.hp,[30.,36.,44.][level-1],"slam contact")
	hero.cast(0)
	expect(hero.webs==level-1,"spend a charge before Beast Mode")
	hero.release_web()
	hero.velocity=Vector3.ZERO
	ultimate(6.+level*2.)
	expect(hero.webs==level and hero.cds==[0.,0.],"Beast Mode resets charges")
	hero.walk=Vector3.FORWARD
	step(35)
	near(-hero.velocity.z,5.65*(1.25+level*.1),"Beast Mode speed")
	hero.walk=Vector3.ZERO
	hero.cast(0)
	step(12)
	expect(hero.web.caught and not hero.is_on_floor(),"web lifts Dylan off the ground")
	hero.release_web()
	expect(hero.webs==level-1,"swing during ultimate")
	for i in 120:
		step(1)
		if hero.is_on_floor():break
	expect(hero.is_on_floor() and hero.webs==level and hero.cds[0]==0.,"landing refills during ultimate")

func iggy():
	var radius:float=[9.,10.5,12.][level-1]
	position_target(radius-.1)
	hero.cast(0)
	near(hero.waves.front().radius,radius,"Sound Check reach")
	step(26)
	near(100.-rival.hp,[21.,26.,32.][level-1],"Sound Check damage")
	hero.cast(1)
	expect(game.echoes.size()==1,"one decoy")
	if game.echoes.is_empty():return
	var echo=game.echoes.front()
	var life:=5+level*2
	near(echo.until-game.elapsed,life,"echo lifetime")
	# A rookie in the outer half-meter of the advertised lure zone turns back.
	position_target(6.+10.+5.*level-.5)
	rival.next_think=0.
	game.think(rival,1./60.)
	expect(rival.walk.dot(Vector3.BACK)>.8,"decoy redirects near edge")
	rival.next_think=100.
	rival.spawn_delay=99.
	step(24)
	var reach:float=[18.,22.,26.][level-1]
	position_target(reach+.1)
	hero.charge=100.
	hero.cast(2)
	expect(hero.ult<=0. and hero.charge==100.,"preserve charge outside target range")
	position_target(reach-.1)
	var before:float=hero.stats.damage
	ultimate(2.6)
	var cast=hero.heel_cast
	expect(cast and cast.target==rival,"lock at outer edge of target range")
	step(158)
	expect(hero.ult<=0. and rival.twister!=null,"launch at the end of Triple Twister")
	near(rival.hp,100.,"no damage until the landing")
	# The decoy started 24 frames before the cast. The rookie can heal
	# after landing, so use Iggy's ledger for the damage from this cast.
	step(60*life-25-158)
	expect(hero.heel_cast==null and rival.twister==null,"release both fighters")
	near(hero.stats.damage-before,[38.,48.,58.][level-1],"landing damage")
	expect(cast and cast.clicks==3 and not cast.funnel,"three clicks and retired tornado")
	expect(echo.node.visible,"decoy still visible before timeout")
	step(2)
	expect(game.echoes.is_empty() and echo.node.visible,"lure ends before decoy fades")
	step(24)
	expect(not echo.node.visible,"decoy retires after fade")

func braeden():
	position_target(10.9)
	var origin:Vector3=hero.position
	hero.cast(1)
	near(hero.position.distance_to(origin),0.,"cloud placement does not teleport")
	near(hero.braeden.cloud_left,7.+level,"Funk Double lifetime")
	expect(hero.braeden.swap_ready and hero.cds[1]==10.,"cloud offers recast during placement cooldown")
	near(rival.hp,100.,"cloud placement is not the removed Review Bomb")
	step((7+level)*60+1)
	expect(hero.braeden.cloud_left<=0. and not hero.braeden.swap_ready,"cloud and unused recast expire")
	var radius:float=[5.2,6.5,8.][level-1]
	position_target(radius+.32)
	hero.cast(0)
	near(hero.aura,4.+level,"cloud lifetime")
	for i in 28:
		step(1)
		if rival.hp<100.:break
	near(hero.halo.material_override.get_shader_parameter("radius"),radius,"cloud decal radius")
	near(100.-rival.hp,6.,"cloud edge contact")
	position_target(radius+.36)
	step((4+level)*60)
	expect(rival.hp==100. and not hero.halo,"outside cloud and expired")
	ultimate(20.)
	expect(hero.is_swarm() and hero.basic_step(0)[0]=="FLY CLAW","ultimate replaces the basic chain")
	step(214)
	position_target(7.)
	hero.hp=40.
	hero.cast(0)
	step(50)
	var damage:float=[26.,32.,38.][level-1]
	var leech:float=[.18,.22,.26][level-1]
	near(100.-rival.hp,damage,"Hive Spear damage scales with Q upgrade")
	near(hero.hp,40.+damage*leech,"Reconstitute scales with ultimate upgrade")
	rival.spawn_delay=99.
	step(1120)
	expect(not hero.is_swarm() and hero.basic_step(0)[0]=="FLY SWAT","twenty-second form expires to normal basics")

func dylan_m():
	position_target(2.)
	hero.cast(0)
	near(hero.aura,2.+level,"cover duration")
	hero.take(rival,50.,0.)
	near(100.-hero.hp,50.*.82*(.24-.06*level),"front damage reduction")
	step((2+level)*60+1)
	expect(hero.aura<=0. and hero.helper.visible,"shield protection expires before fade")
	step(16)
	expect(not hero.helper.visible,"shield fades")
	var reach:=12.+4.*level
	position_target(reach-.1)
	hero.cast(1)
	expect(hero.endpoint.distance_to(rival.position+Vector3.UP)<.01,"target at outer edge")
	step(33)
	near(100.-rival.hp,22.+6.*level,"manual helper hit")
	position_target(3.)
	ultimate(8.)
	step(1)
	var interval:float=[1.1,.94,.78][level-1]
	near(hero.tick,interval,"automatic helper interval")
	step(32)
	near(100.-rival.hp,13.+3.*level,"automatic helper hit")
	step(ceili(interval*60.)-33)
	expect(hero.flying<=0.,"no early automatic recast")
	step(2)
	expect(hero.flying>0.,"automatic recast on schedule")
	hero.walk=Vector3.RIGHT
	step(1)
	expect(hero.ult<=0.,"movement interrupts Run in Parallel")

func run():
	seed(7597)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	for kind in 4:
		for lv in range(1,4):
			start(kind,lv)
			match kind:
				0:dylan_j()
				1:iggy()
				2:braeden()
				3:dylan_m()
			await physics_frame
	# Upgrading a spent web grants precisely the extra slot. The existing
	# recharge remains in progress and its remaining time obeys the new cap.
	start(0,1)
	hero.cast(0)
	hero.release_web()
	hero.upgrade(0)
	expect(hero.webs==1 and hero.cds[0]==6.,"upgrade while empty")
	step(120)
	hero.upgrade(0)
	expect(hero.webs==2,"one extra web from next upgrade")
	near(hero.cds[0],4.,"progress preserved")
	step(240)
	expect(hero.webs==3 and hero.cds[0]==0.,"all three available")
	start(0,1)
	print("UPGRADE CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
