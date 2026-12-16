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
		expect(rows.size()==(3 if kind==3 and slot==1 else 2) and not POWERS.NAMES[kind][slot].is_empty(),"upgrade card data")
		for key in rows:
			var row=rows[key]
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
	hero.cast(1)
	hero.advance_waves(.05)
	near(100.-rival.hp,12.+level*6.,"Review Bomb damage")
	near(rival.stun,[.34,.55,.8][level-1],"Review Bomb stun")
	near(rival.hit_chain.left,hero.power(1,"Stun"),"opener meter matches Review Bomb upgrade")
	expect(rival.hit_chain.refreshes==0,"opener preserves ability reset")
	step(24)
	var radius:float=[5.2,6.5,8.][level-1]
	position_target(radius+.32)
	hero.cast(0)
	near(hero.aura,4.+level,"cloud lifetime")
	step(1)
	near(hero.halo.material_override.get_shader_parameter("radius"),radius,"cloud decal radius")
	near(100.-rival.hp,6.,"cloud edge contact")
	position_target(radius+.36)
	step((4+level)*60)
	expect(rival.hp==100. and not hero.halo,"outside cloud and expired")
	position_target(10.9)
	ultimate(6.+2.*level)
	# The local and remote clouds share a 0.44 s damage clock.
	var wait_frames:=maxi(1,ceili(hero.tick*60.))
	step(wait_frames+1)
	near(hero.double_halo.material_override.get_shader_parameter("radius"),radius,"second cloud radius")
	near(100.-rival.hp,4.+2.*level,"remote cloud tick")
	rival.spawn_delay=99.
	step((6+2*level)*60-wait_frames)
	expect(not hero.halo and not hero.double_halo,"both clouds released")

func dylan_m():
	var p=hero.vibe.p
	var origin:Vector3=hero.position
	var distance:=11.+3.*level
	var burst:=6.+2.*level
	position_target(1.2)
	var arrival=game.fighters[5]
	arrival.spawn_delay=0.
	arrival.position=origin+Vector3.BACK*(distance+1.)
	hero.cast(0)
	near(hero.position.distance_to(origin),distance,"neutral blink travels backward")
	expect(hero.position.z>origin.z,"neutral blink direction")
	near(hero.cds[0],11.-level,"blink cooldown")
	near(100.-rival.hp,burst,"departure contact")
	near(100.-arrival.hp,burst,"arrival contact")
	hero.take(rival,50.,0.)
	near(hero.hp,100.,"blink avoids attacks in transit")
	arrival.spawn_delay=99.
	step(24)
	hero.take(rival,10.,0.)
	expect(hero.hp<100.,"transit ends")
	var suit=hero.vibe.suit
	var hacks=hero.vibe.hacks
	near(hero.power(1,"Siphon"),9.+3.*level,"Siphon card")
	near(hero.power(1,"Corrupt"),5.+level,"Corrupt per second card")
	near(hero.power(1,"Crash"),20.+4.*level,"Crash card")
	for option in range(1,4):
		position_target(8.)
		hero.hp=60.
		hero.cds[1]=0.
		hero.cast(1)
		expect(hacks.selecting and hacks.target==rival and hero.cds[1]==0.,"menu with no cooldown")
		expect(hacks.select(option) and hero.cds[1]==18.,"commit option %d"%option)
		step(360 if option==2 else 60)
		var amount:float=[9.+3.*level,6.*(5.+level),20.+4.*level][option-1]
		near(100.-rival.hp,amount,"ranked hack damage %d"%option)
		near(hero.hp-60.,amount if option==1 else 0.,"healing for option %d"%option)
		expect(rival.hit_chain.hits==0,"hack cannot start a combo")
	position_target(8.)
	expect(p.flight() and p.busy(),"flight command during hack cooldown")
	near(suit.overhealth,30.,"rank-independent bonus health")
	near(suit.duration-suit.ACTIVATE-suit.RELEASE,12.,"fixed piloting time")
	step(60)
	hero.cast(1)
	expect(suit.volleys==2,"F fires in flight")
	step(roundi(suit.duration*60.)-60)
	near(rival.hp,82.,"same volley damage at each level")
	expect(not p.busy() and not suit.active and suit.overhealth==0.,"release removes temporary health")
	near(suit.cooldown,45.,"flight cooldown starts on release")
	expect(rival.hit_chain.hits==0,"missiles cannot start a combo")
	position_target(8.)
	ultimate(8.)
	expect(p.sub_hp==[12.,12.,12.,12.],"four projections at full health")
	# Isolate the turret. Other helpers have independent clocks and health.
	for slot in range(2,6):hero.vibe.damage(slot,12.)
	var shots:=ceili(60.*hero.ULT_CAST_TIME)
	step(shots)
	near(100.-rival.hp,3.+level,"first turret shot")
	var interval:float=[1.,.9,.8][level-1]
	var gap:=roundi(interval*60.)
	step(gap-1)
	near(100.-rival.hp,3.+level,"no early turret recast")
	step(1)
	near(100.-rival.hp,2.*(3.+level),"turret fires on cooldown")
	expect(p.sub_hp==[0.,0.,0.,0.],"subagents stay knocked out")
	hero.walk=Vector3.RIGHT
	var chair_start:Vector3=hero.position
	step(16)
	expect(hero.ult>0. and hero.position.x>chair_start.x+.25,"drive chair without ending automation")
	hero.walk=Vector3.ZERO
	step(480-shots-gap-16+1)
	expect(hero.ult<=0. and not p.busy(),"turret retires at eight seconds")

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
