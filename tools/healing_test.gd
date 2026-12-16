extends SceneTree
## Exercise real pad collection, player inputs, capped heals and independent
## timers. Clocks only advance via the game simulation.
var game
var p
var gear
var checks:=0
var errors:=[]
func _initialize():call_deferred("run")

func expect(ok:bool,why:String):
	checks+=1
	if not ok and why not in errors:
		errors.append(why)
		push_error(why)

func press(key:int,pad:=false):
	var event=InputEventJoypadButton.new() if pad else InputEventKey.new()
	event.pressed=true
	if pad:event.button_index=key
	else:event.physical_keycode=key
	game.survey=false
	game._input(event)
	game.survey=true
	game.update_hud()

func start():
	game.start()
	game.stage_survey()
	p=game.player
	gear=p.gear
	for a in game.fighters:
		if a!=p:a.spawn_delay=90.
	expect(gear.selected_heal=="" and gear.heals.is_empty() and gear.joints.is_empty(),"retry clears heals")

func pads():
	var counts:={}
	var meshes:={}
	for item in game.med_pads:
		var id:String=item.id
		counts[id]=counts.get(id,0)+1
		expect(item.quantity==(2 if id=="pupperonies" else 1),"ground quantity "+id)
		expect(item.node.emblem.visible and item.node.emblem.frame==(2 if id=="pupperonies" else 0),"medical marker "+id)
		expect(item.revealed and not item.used and item.tier==game.LOOT.rank(id),"bad pad "+id)
		expect(item.node.beacon.mesh!=null and item.node.beacon.visible and not item.node.lid.visible,"pad visual "+id)
		if meshes.has(id):expect(meshes[id]==item.node.beacon.mesh,"mesh was not reused")
		else:meshes[id]=item.node.beacon.mesh
	expect(counts=={"shrooms":1,"pupperonies":32,"joint":16,"protein":8},"rarity distribution")
	var covered:=0
	for entry in game.layout.entries:
		for pad in game.layout.pads:
			if entry.distance_squared_to(pad)<400. and game.layout.clear_view(entry,pad):
				covered+=1
				break
	expect(covered>=22,"most lifts have an unobstructed pickup within 20m")
	for crate in game.crates:
		expect(not crate.node.emblem.visible,"pooled chest retains healing marker")
	expect(meshes.size()==4,"all four heals")
	for id in meshes:
		for other in meshes:
			if id!=other:expect(meshes[id]!=meshes[other],"different pad meshes")
	expect(game.LOOT.rank("pupperonies")==0 and game.LOOT.rank("joint")==1 and game.LOOT.rank("protein")==1,"tiers")
	expect(game.LOOT.LIMITS=={"pupperonies":4,"joint":2,"protein":1,"shrooms":1},"carry limits")

func inventory():
	p.hp=17.
	var taken:=0
	for id in ["shrooms","protein","joint","pupperonies"]:
		for item in game.med_pads:
			if item.id!=id:continue
			p.position=item.at
			var amount:int=gear.heals.get(id,0)
			press(KEY_E)
			if amount==game.LOOT.LIMITS[id]:
				expect(not item.used and item.node.visible and gear.heals[id]==amount,"full stack leaves pickup "+id)
				break
			taken+=1
			expect(item.used and not item.node.visible,"claim "+id)
			expect(gear.selected_heal==id and gear.heals[id]==amount+(2 if id=="pupperonies" else 1),"selected "+id)
			expect(game.hud.data.heals.size()==game.med_pads.size()-taken,"map marker retired")
		expect(not gear.store_heal(id),"overfilled "+id)
	expect(p.hp==17. and gear.heals.size()==4,"no automatic consumption")
	press(KEY_H)
	expect(p.hp==32. and gear.heals.pupperonies==3,"15 HP from a single treat")
	press(KEY_J)
	expect(gear.selected_heal=="joint","keyboard cycle")
	press(JOY_BUTTON_DPAD_DOWN,true)
	expect(gear.selected_heal=="protein","pad cycle")
	press(JOY_BUTTON_DPAD_UP,true)
	expect(p.hp==100. and not gear.heals.has("protein") and gear.selected_heal=="shrooms","pad full heal and fallback")
	press(KEY_J)
	press(KEY_H)
	expect(gear.heals.pupperonies==3,"full HP keeps instant items")
	p.hp=99.5
	press(KEY_H)
	expect(p.hp==100. and p.stats.healing==83.5,"no over-healing")
	gear.stats=1.1
	gear.store_heal("protein")
	gear.use_heal()
	expect(is_equal_approx(p.hp,110.),"protein restores boosted maximum")

func partial():
	var item=game.med_pads[game.med_pads.find_custom(func(c):return c.id=="pupperonies")]
	var pair=item.node.beacon.mesh
	var bot=game.fighters[1]
	expect(not game.available(bot,item,true),"full health bots leave heals")
	bot.hp=60.
	expect(game.available(bot,item,true),"injured bot seeks supplies")
	bot.gear.store_heal("joint")
	expect(not game.available(bot,item,true),"bots keep one stack at a time")
	p.hp=50.
	p.position=item.at
	gear.store_heal("pupperonies",3)
	press(KEY_E)
	expect(gear.heals.pupperonies==4 and item.quantity==1 and not item.used,"take one, leave one")
	expect(item.node.visible and item.node.emblem.frame==1 and item.node.beacon.mesh!=pair,"single treat mesh")
	expect(game.map_pos(item.at) in game.hud.data.heals,"partial pickup remains marked")
	press(KEY_E)
	expect(item.quantity==1 and not item.used,"full inventory preserves remainder")
	press(KEY_H)
	press(JOY_BUTTON_X,true)
	expect(item.quantity==0 and item.used and not item.node.visible and gear.heals.pupperonies==4,"controller takes last treat")
	expect(game.map_pos(item.at) not in game.hud.data.heals,"empty pad retires marker")

func regen():
	gear.store_heal("joint")
	gear.store_heal("joint")
	p.hp=2.
	press(KEY_H)
	gear.advance(.25)
	press(JOY_BUTTON_DPAD_UP,true)
	expect(gear.joints.size()==2 and gear.heals.is_empty(),"two doses active")
	gear.store_heal("joint")
	gear.use_heal()
	expect(gear.joints.size()==2 and gear.heals.get("joint")==1,"third stack stays in inventory")
	gear.advance(.249)
	expect(p.hp==2.,"no early tick")
	gear.advance(.001)
	expect(p.hp==3.,"first dose at 0.5")
	gear.advance(.25)
	expect(p.hp==4.,"staggered second dose")
	gear.advance(10.)
	expect(p.hp==44.,"long frame counts all ticks")
	gear.advance(48.99)
	expect(p.hp==100. and p.stats.healing==98.,"normal health ceiling")
	p.hp=40.
	gear.advance(.26)
	expect(p.hp==42. and gear.joints.size()==1,"first stack expires independently")
	gear.advance(.25)
	expect(p.hp==43. and gear.joints.is_empty(),"second stack expires independently")
	gear.advance(1.)
	expect(p.hp==43.,"no heal after sixty seconds")
	gear.stats=1.1
	gear.use_heal()
	p.hp=99.7
	gear.advance(1.)
	expect(p.hp==100.,"joint stops at 100 HP even with a boost")
	p.hp=105.
	gear.advance(.5)
	expect(p.hp==105.,"joint never removes a boost")

func timers(hz:int):
	p.hp=10.
	for n in 2:
		gear.store_heal("joint")
		gear.use_heal()
	for n in hz*60:
		if n%hz==0:p.hp=10.
		gear.advance(1./hz)
		if n%hz==hz-1:expect(p.hp==14.,"4 HP/s at %d Hz"%hz)
	expect(gear.joints.is_empty() and p.stats.healing==240.,"duration and stack sum at %d Hz"%hz)
	gear.store_heal("joint")
	gear.use_heal()
	gear.store_heal("protein")

func run():
	seed(195533)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.kind=0
	start()
	pads()
	inventory()
	start()
	partial()
	start()
	regen()
	for hz in [30,60,120]:
		start()
		pads()
		timers(hz)
	start()
	game.queue_free()
	await process_frame
	await process_frame
	print("HEALING CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
