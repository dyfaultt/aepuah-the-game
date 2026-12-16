extends SceneTree
## Exercise the input path, inventory limits and combat effects through the real arena.
var game
var player
var enemy
var gear
var checks:=0
var errors:=[]

func _initialize():call_deferred("run")
func expect(ok,why):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func press(key,controller:=false):
	var event=InputEventJoypadButton.new() if controller else InputEventKey.new()
	event.pressed=true
	if controller:event.button_index=key
	else:event.physical_keycode=key
	send(event)

func send(event):
	game.survey=false
	game._input(event)
	game.survey=true
	game.update_hud()

func check_clock(live:bool):
	# Exercise normal frame dispatch. survey_step intentionally bypasses
	# mode checks and cannot distinguish a pause from a live picker.
	var before=game.elapsed
	var action_clock=game.fx.action_fx.clock
	var at=enemy.position
	enemy.walk=Vector3.LEFT
	var dt:=1./60.
	game.survey=false
	for i in 8:
		game._physics_process(dt)
		game.fx._physics_process(dt)
		game.fx.action_fx._physics_process(dt)
		game.fx.afterimages._physics_process(dt)
	game.survey=true
	enemy.walk=Vector3.ZERO
	expect((game.elapsed>before)==live,game.mode+" combat clock")
	expect((game.fx.action_fx.clock>action_clock)==live,game.mode+" effects clock")
	expect((enemy.position.distance_to(at)>.05)==live,game.mode+" rival movement")

func setup(k:=1):
	game.kind=k
	game.start()
	game.stage_survey()
	player=game.player
	enemy=game.fighters[4]
	gear=player.gear
	for actor in game.fighters:
		if actor!=player and actor!=enemy:actor.spawn_delay=99.
	enemy.position=player.position+Vector3.FORWARD*4.

func get_item(id):
	for item in game.crates:
		if not item.used and item.id==id:
			player.position=item.at
			if not item.revealed:
				press(KEY_E)
				expect(item.revealed and not item.used and item.fresh,"inspect "+id)
			press(KEY_E)
			return item
	return null

func chapter_controls():
	var boxes=[]
	for item in game.crates:
		if item.id in game.LOOT.CHAPTER:boxes.append(item)
	var box=boxes.front()
	player.position=box.at
	game.update_hud()
	expect(game.hud.data.box==box and not box.revealed,"approach closed chest")
	var other=game.fighters[1]
	press(KEY_E)
	var icon=box.node.emblem
	expect(box.revealed and not box.used and box.fresh and game.mode=="game","first press reveals only")
	expect(icon.visible and icon.hframes==9 and icon.frame==game.LOOT.CHAPTER.find(box.id),"chapter atlas on open chest")
	expect(box.reserved>game.elapsed and not game.available(other,box,true),"player inspection reserves pickup")
	expect(player.levels==[1,1,1] and gear.passives.is_empty(),"preview grants no benefits")
	press(KEY_Z)
	expect(game.hud.data.left and game.available(other,box,true),"leave returns item to other players")
	press(JOY_BUTTON_X,true)
	expect(not game.hud.data.left and game.mode=="game" and not box.used,"controller inspect again")
	press(JOY_BUTTON_DPAD_RIGHT,true)
	expect(game.hud.data.left and not box.used,"controller leaves preview")
	press(KEY_E)
	press(KEY_E)
	expect(game.mode=="upgrade" and game.hud.data.upgrade==box and game.selection==0,"open level cards")
	check_clock(true)
	player.take(enemy,10.,.1)
	expect(game.mode=="upgrade" and player.hp<100.,"vulnerable while choosing")
	press(KEY_RIGHT)
	expect(game.hud.data.selected==1,"keyboard selection")
	press(KEY_ESCAPE)
	expect(game.mode=="game" and game.hud.data.left and not box.used and game.upgrade_box==null,"cancel chapter keeps item")
	press(KEY_E)
	press(KEY_E)
	press(JOY_BUTTON_X,true)
	expect(player.levels==[1,1,1] and not box.used,"controller cancel grants nothing")
	press(KEY_E)
	press(KEY_E)
	press(JOY_BUTTON_DPAD_RIGHT,true)
	press(JOY_BUTTON_A,true)
	expect(box.used and not box.node.beacon.visible and player.levels==[1,2,1],"confirm selected power")
	expect(game.mode=="game" and not game.hud.data.upgrade,"resume after choosing")
	box=boxes[1]
	player.position=box.at
	press(JOY_BUTTON_X,true)
	press(JOY_BUTTON_X,true)
	press(KEY_F)
	expect(player.levels==[1,3,1] and box.used and player.cds[1]==0.,"power key upgrades without casting")
	box=boxes[2]
	player.position=box.at
	press(KEY_E)
	press(KEY_E)
	press(JOY_BUTTON_RIGHT_SHOULDER,true)
	expect(game.mode=="upgrade" and not box.used and player.levels==[1,3,1],"max slot never spends chapter item")
	press(KEY_RIGHT)
	expect(game.selection==2,"skip capped power")
	var trigger=InputEventJoypadMotion.new()
	trigger.axis=JOY_AXIS_TRIGGER_LEFT
	trigger.axis_value=1.
	send(trigger)
	trigger.axis_value=0.
	send(trigger)
	expect(box.used and player.levels==[1,3,2] and player.ult==0.,"left trigger upgrades ultimate")
	box=boxes[3]
	player.position=box.at
	press(KEY_E)
	press(KEY_E)
	press(KEY_1)
	expect(box.used and player.levels==[2,3,2],"number shortcut")
	# Expired inspection windows allow a rival to take the item.
	box=boxes[4]
	player.position=box.at
	press(KEY_E)
	game.survey_step(241)
	expect(game.available(other,box,true),"reservation expires after four seconds")
	other.position=box.at
	other.spawn_delay=0.
	game.collect(other,box)
	expect(box.used and other.levels.count(2)==1 and game.mode=="game","hero bot spends one upgrade")
	box=boxes[5]
	player.position=box.at
	press(KEY_E)
	press(KEY_E)
	expect(game.mode=="upgrade","another item opens live choice")
	var before=player.levels.duplicate()
	game.survey_step(242)
	expect(game.mode=="upgrade" and not game.available(other,box,true),"live choice stays reserved beyond inspection timer")
	# Chests now sit beside walls. Aim the dodge into an open lane.
	for direction in [Vector3.FORWARD,Vector3.BACK,Vector3.LEFT,Vector3.RIGHT]:
		if game.layout.clear_view(player.xz(),game.map_pos(player.position+direction*4.8)):
			player.walk=direction
			break
	press(JOY_BUTTON_B,true)
	player.walk=Vector3.ZERO
	expect(player.dodge>0. and not box.used,"can still dodge while choosing")
	game.survey_step(40)
	game.update_hud()
	expect(game.mode=="game" and game.upgrade_box==null and game.available(other,box,true),"leave pickup radius releases chapter")
	expect(player.levels==before and not box.used,"no upgrade on walking away")
	player.position=box.at
	press(KEY_E)
	expect(game.mode=="upgrade","reopen after returning")
	player.take(enemy,1000.,0.)
	game.survey=false
	game._physics_process(1./60.)
	game.survey=true
	press(KEY_Q)
	expect(game.mode=="result" and player.levels==before and not box.used,"elimination closes picker without upgrading")

func inventory():
	setup()
	var ids=[]
	var uniform=true
	for box in game.crates:
		ids.append(box.id)
		uniform=uniform and not box.revealed and not box.node.emblem.visible and box.node.mesh==game.crates.front().node.mesh
	expect(uniform,"closed chests conceal rarity and contents")
	for id in game.LOOT.EQUIPMENT:expect(id in ids,"neighborhood "+id)
	game.update_hud()
	expect(game.hud.data.heals.size()==game.med_pads.size(),"separate marks on map")
	expect(game.pickups.size()==game.med_pads.size()+game.crates.size(),"distinct pads")
	player.hp=35.
	var box=get_item("stick")
	expect(box.used and gear.passives.has("stick") and gear.active=="" and player.hp==35.,"passive stick, no auto heal")
	expect(is_equal_approx(player.opener_range(),3.9*1.3),"stick basic reach")
	player.begin_beat(3)
	expect(is_equal_approx(player.attack_width,3.8*1.3) and is_equal_approx(player.attack_range,player.attack_width),"stick radial reach")
	player.cancel_chain()
	player.cast(0)
	expect(is_equal_approx(player.waves.back().radius,11.7),"stick ability reach")
	player.casting=0.
	box=get_item("sky")
	expect(box.used and gear.active=="sky" and gear.passives.has("stick"),"cape and stick coexist")
	box=get_item("flag")
	expect(not box.used and box.id=="sky" and box.tier==2 and gear.active=="flag","swap active, former cape remains")
	player.buff=0.
	press(JOY_BUTTON_X,true)
	expect(gear.active=="sky" and box.id=="flag" and player.buff==0.,"no repeat bonus on exchange")
	get_item("kiara")
	expect(gear.pet=="kiara" and gear.buddy._sky(),"Krypto synergy")
	var kiwi=gear.buddy
	var cat=get_item("leia")
	expect(cat.id=="kiara" and gear.pet=="leia" and kiwi.is_queued_for_deletion(),"one pet")
	get_item("jersey")
	get_item("pizza")
	expect(gear.passives.size()==3 and gear.pet=="leia" and gear.active=="sky","independent passive and pet inventory")
	expect(is_equal_approx(gear.reach(),1.3) and not gear.wants("stick",1,false),"no duplicate stick")
	player.position=game.START
	press(KEY_G)
	game.survey_step(25)
	expect(gear.flight.on and player.position.y>2.,"activate flight with G")
	press(JOY_BUTTON_DPAD_RIGHT,true)
	expect(gear.flight.on and not gear.flight.slamming,"right D-pad only handles loot")
	press(JOY_BUTTON_DPAD_LEFT,true)
	expect(gear.flight.slamming,"same active control initiates slam")
	game.survey_step(38)
	expect(not gear.flight.on and gear.flight.cooldown>10.,"touchdown ends flight")
	gear.equip("flag")
	press(JOY_BUTTON_DPAD_LEFT,true)
	game.survey_step(50)
	expect(gear.flight.laser>0. and player.model.beaming,"automatic beam after ascent")
	var remaining=gear.flight.laser
	press(KEY_ESCAPE)
	press(KEY_I)
	expect(game.mode=="pause" and game.hud.guide,"keyboard guide")
	check_clock(false)
	expect(gear.flight.laser==remaining,"pause freezes volley")
	press(JOY_BUTTON_X,true)
	expect(not game.hud.guide,"controller guide")
	press(KEY_ESCAPE)
	expect(game.mode=="game","return from pause")
	game.survey_step(172)
	expect(not gear.flight.on and player.is_on_floor() and gear.flight.cooldown>0.,"automatic landing after volley")

func offense():
	setup()
	expect(gear.passives.is_empty() and gear.active=="" and gear.heals.is_empty() and not gear.flight.on,"clear gear on retry")
	gear.equip("jersey")
	gear.equip("pizza")
	for hp in [100.,50.,1.]:
		player.hp=hp
		enemy.hp=100.
		enemy.invul=0.
		enemy.take(player,20.,0.)
		var dmg:float=20.*(1.+.3*(1.-hp/100.))
		expect(is_equal_approx(100.-enemy.hp,dmg),"linear jersey at "+str(hp))
	# Compare actual damaging hits with a deterministic sequence of rolls.
	# No visual effects or bot decisions can alter the expected sequence.
	var hits:=0
	var matched:=true
	for i in 500:
		seed(i)
		var proc:=randf()<.10
		seed(i)
		enemy.gear.cheese=0.
		gear.hit(enemy)
		if (enemy.gear.cheese>0.)!=proc:matched=false
		if enemy.gear.cheese>0.:hits+=1
	expect(matched and hits>0 and hits<100 and gear.cheese==0.,"pizza rolls ten percent per damaging hit")
	enemy.gear.equip("pizza")
	player.hp=100.
	var roll_seed:=0
	while true:
		seed(roll_seed)
		if randf()<.10:break
		roll_seed+=1
	seed(roll_seed)
	player.take(enemy,12.,0.)
	expect(gear.cheese==game.LOOT.CHEESE_DURATION,"AI pizza affects human")
	gear.advance(game.LOOT.CHEESE_DURATION)
	expect(gear.cheese==0.,"cheese clears")
	player.invul=0.
	player.defend(true)
	seed(roll_seed)
	player.take(enemy,12.,0.)
	expect(gear.cheese==0.,"no cheese on parry")

func healing():
	setup()
	player.hp=1.
	var pad=game.med_pads[game.med_pads.find_custom(func(c):return c.id=="shrooms")]
	for item in game.med_pads:
		expect(item.id in game.LOOT.HEALS and item.revealed and item.tier==game.LOOT.rank(item.id) and not item.node.lid.visible,"visible healing pad")
	expect(pad.id=="shrooms" and pad.tier==2,"legendary Shrooms")
	player.position=pad.at
	press(KEY_E)
	expect(gear.heals.get("shrooms")==1 and pad.used and player.hp==1. and not pad.node.visible,"hold heal until needed")
	expect(not gear.store_heal("shrooms") and not gear.wants("shrooms",2,false),"one Shrooms per stack")
	press(KEY_H)
	expect(gear.heals.is_empty() and gear.trip==5. and player.hp==100.,"immediate heal")
	player.fined(150.)
	player.take(enemy,150.,0.)
	expect(player.hp==100.,"storm and combat immunity")
	game.update_hud()
	expect(game.hud.filter.visible and not game.hud.filter.material.get_shader_parameter("fear"),"trip screen filter")
	for j in 299:gear.advance(1./60.)
	expect(gear.trip>0.,"5 second duration")
	gear.advance(1./60.)
	expect(gear.trip==0.,"exact expiry")
	# Half-open intervals [0,.10), [.10,.20), [.20,1] cover every RNG output.
	for roll in [.2,.99999,1.]:
		setup()
		gear.store_heal("shrooms")
		gear.use_heal()
		gear.resolve_trip(roll)
		expect(gear.stats==1. and not gear.double_hit and gear.nightmare==0. and game.summons.members.is_empty(),"neutral outcome "+str(roll))
	for roll in [.10,.19999]:
		setup()
		gear.store_heal("shrooms")
		press(JOY_BUTTON_DPAD_UP,true)
		expect(gear.trip==5. and gear.heals.is_empty(),"controller heal")
		gear.resolve_trip(roll)
		expect(is_equal_approx(gear.stats,1.1) and player.hp==110. and player.stamina==110.,"good trip "+str(roll))
		expect(game.summons.members.is_empty() and not gear.double_hit,"good trip never spawns the shadow")
		player.charge=0.
		player.gain(20.)
		expect(is_equal_approx(player.charge,22.),"charge gain")
		player.cast(0)
		expect(is_equal_approx(player.cds[0],8./1.1),"cooldown boost")
		enemy.take(player,20.,0.)
		expect(is_equal_approx(100.-enemy.hp,22.),"persistent damage")
		gear.advance(120.)
		expect(is_equal_approx(gear.stats,1.1),"match duration")
	for roll in [0.,.09999]:
		setup()
		gear.store_heal("shrooms")
		gear.use_heal()
		gear.resolve_trip(roll)
		game.summons.advance(0.)
		expect(gear.double_hit and gear.nightmare==10. and game.summons.members.size()==1,"bad trip "+str(roll))
		game.update_hud()
		expect(game.hud.filter.visible and game.hud.filter.material.get_shader_parameter("fear"),"fear screen filter")
	enemy.invul=.5
	enemy.take(player,10.,0.)
	expect(gear.double_hit,"miss preserves bonus")
	enemy.invul=0.
	enemy.take(player,10.,0.)
	expect(not gear.double_hit and enemy.hp==80.,"double first hit")
	enemy.invul=0.
	enemy.take(player,10.,0.)
	expect(enemy.hp==70.,"no double second hit")
	gear.double_hit=true
	gear.advance(10.)
	expect(not gear.double_hit and gear.nightmare==0.,"bad trip expires")
	player.take(game.summons.members[0].actor,1000.,0.)
	game.survey_step(1)
	game.update_hud()
	expect(game.hud.data.ego and game.mode=="result","ego death")
	setup()
	expect(not game.ego_death and gear.stats==1. and game.fighters.size()==24,"fresh round")

func run():
	seed(19997)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	setup()
	chapter_controls()
	await physics_frame
	inventory()
	await physics_frame
	offense()
	await physics_frame
	healing()
	await physics_frame
	print("LOOT CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
