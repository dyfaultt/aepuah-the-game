extends SceneTree
# Exercise the real game scene with simulated key/button events in headless Godot.
const BODY = preload("res://melee.gd").BODY_RADIUS
var g
var errors=[]
func expect(value,detail):
	if not value:
		errors.append(detail)
		push_error(detail)
func _initialize():
	call_deferred("begin")
func send(key,down:=true):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=down
	g._input(e)
func attack_click():
	var click=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	g._input(click)
	click.pressed=false
	g._input(click)
func frames(n):
	for i in n:await physics_frame
# Opposite edges of the two bodies sit 3 cm either side of the marked reach.
func test_reach(p):
	var near=g.fighters[4]
	var far=g.fighters[5]
	var side=g.fighters[6]
	var reach=p.opener_range()
	for a in [near,far,side]:
		a.spawn_delay=0.
		a.next_think=90.
		a.rotation.y=PI
		a.position=p.position
	near.position.z-=reach+BODY-.03
	far.position.z-=reach+BODY+.03
	side.position.x+=1.30
	if p.vibe:p.vibe.remember(near) # fighting a rival takes priority over a closer bystander
	p.strike()
	var cue=g.fx.action_fx.waves.back()
	expect(is_equal_approx(cue.material_override.get_shader_parameter("radius"),reach),"Footprint radius")
	expect(is_equal_approx(cue.material_override.get_shader_parameter("limit"),p.attack_half),"Footprint angle")
	p.melee_step(p.hit_length*.42)
	expect(near.hp==100.,"Premature melee contact")
	p.melee_step(p.hit_length*.045)
	expect(near.hp<100. and far.hp==100. and side.hp==100.,"Melee boundary")
	expect(near.model._ouch==.5,"Red flash triggered")
	var local_dir=near.model._hit_from
	expect(local_dir.z<-.9,"Frontal flinch")
	near.model.pose(.25,0.,true,"idle",0.)
	expect(near.model._ouch>.22,"Flash duration")
	near.model.pose(.26,0.,true,"idle",0.)
	expect(near.model._ouch==0.,"Flash ended")
	near.invul=0.
	near.take(p,1.,0.,true,near.position+Vector3.RIGHT)
	expect(near.model._hit_from.x<-.9,"Right flinch")
	near.invul=0.
	near.take(p,1.,0.,true,near.position+Vector3.LEFT)
	expect(near.model._hit_from.x>.9,"Left flinch")
	p.cancel_chain()
	if p.kind==1:
		near.invul=0.
		near.position=p.position+Vector3.FORWARD*(4.48+BODY)
		far.position=p.position+Vector3.FORWARD*(9.02+BODY)
		side.position=p.position+Vector3.FORWARD*(8.98+BODY)
		near.hp=100.
		p.wave(9.,21.,15.)
		p.advance_waves(.17)
		expect(near.hp==100.,"Premature wave contact")
		p.advance_waves(.02)
		expect(near.hp==79. and side.hp==100.,"Wave midpoint")
		p.advance_waves(.20)
		expect(near.hp==79. and side.hp==79. and far.hp==100.,"Wave boundary")

func opening_chest(p):
	var box=g.crates[0]
	expect(g.nearby(p)==box and box.id in g.LOOT.CHAPTER,"Opening upgrade within reach")
	expect(not box.revealed and not box.node.emblem.visible,"Sealed chest")
	send(KEY_E)
	expect(box.revealed and not box.used and box.node.emblem.visible,"First press reveals contents")
	expect(g.mode=="game" and p.levels==[1,1,1],"Reveal preserves levels")
	if p.kind==0:
		send(KEY_Z)
		expect(g.left_box==box and not box.used,"Leave revealed chest")
		send(KEY_E)
		expect(g.left_box==null and g.mode=="game","Reconsider revealed item")
	send(KEY_E)
	expect(g.mode=="upgrade" and g.upgrade_box==box and not box.used,"Second press offers an upgrade")
	var opened_at=g.elapsed
	await frames(3)
	expect(g.mode=="upgrade" and g.elapsed>opened_at,"Combat continues during upgrade selection")
	var slot=p.kind
	if slot==3:
		send(KEY_RIGHT)
		send(KEY_ENTER)
		slot=1
	else:send([KEY_Q,KEY_F,KEY_R][slot])
	var levels=[1,1,1]
	levels[slot]+=1
	expect(g.mode=="game" and box.used and p.levels==levels,"Upgrade selected power")
	expect(g.upgrade_box==null and not box.node.beacon.visible,"Claim removes item")

func test_stall():
	var s=g.intro.stall
	var start:Vector3=g.player.position
	await frames(78)
	expect(g.intro.occupied and s.cabin.door.rotation.y< -1.,"walk through open door")
	await frames(110)
	expect(absf(s.cabin.door.rotation.y)<.1 and g.intro.lift_y> -34.,"occupied stall rides the platform")
	expect(g.player.position==start and g.elapsed==0.,"only the mesh moves with the deck")
	await frames(285)
	expect(g.mode=="intro" and g.elapsed==0.,"live play waits for the deck")
	await frames(11)
	expect(g.mode=="stall" and g.intro.in_stall() and s.held==0 and s.count==0,"match starts at street level")
	send(KEY_Q)
	attack_click()
	await frames(26)
	expect(not g.player.active() and g.player.cds[0]==0. and g.player.hitting<=0.,"no combat in stall")
	send(KEY_SPACE)
	await frames(8)
	send(KEY_SPACE,false)
	expect(s.count==0 and s.feedback=="TOO SOON!","early release")
	await frames(26)
	send(KEY_SPACE)
	await frames(85)
	expect(s.count==0 and s.held==0,"overpressure cannot score")
	send(KEY_SPACE,false)
	await frames(25)
	var moved:=false
	for bot in g.fighters:
		if bot!=g.player and bot.stats.distance>.5:moved=true
	expect(moved and g.time<g.LENGTH[0]-2. and g.elapsed>2.,"rivals and clock live during challenge")
	expect(g.player.alive and g.player.position==start and g.player.hp==100.,"Dylan waits safely inside")
	var pad:=InputEventJoypadButton.new()
	pad.button_index=JOY_BUTTON_A
	for i in 3:
		if i==1:
			pad.pressed=true
			g._input(pad)
		else:send(KEY_SPACE)
		for tick in 80:
			if s.in_zone():break
			await physics_frame
		if i==1:
			pad.pressed=false
			g._input(pad)
		else:send(KEY_SPACE,false)
		expect(s.count==i+1,"release in green "+str(i))
		if i<2:await frames(30)
	var exit_start:float=g.elapsed
	await frames(79)
	expect(not s.visible and g.mode=="game" and g.elapsed>exit_start+1.2 and g.player.active(),"immediate handoff without resetting match")

func begin():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await frames(2)
	var initial=g.cam.transform
	send(KEY_T)
	expect(g.mode=="tour" and not g.preview.visible,"Campus tour entry")
	for site in g.tour.STOPS.size():
		for angle in 3:
			expect(g.tour.index==site and g.tour.view==angle,"Tour view %d/%d"%[site,angle])
			expect(g.cam.transform.is_finite() and g.cam.fov>0,"Valid tour camera")
			send(KEY_SPACE)
		send(KEY_RIGHT)
	expect(g.tour.index==0 and g.tour.view==0,"Tour loop")
	send(KEY_LEFT)
	expect(g.tour.index==g.tour.STOPS.size()-1,"Previous tour stop")
	send(KEY_L)
	expect(g.fx.last_dusk==1.,"Tour dusk")
	send(KEY_ESCAPE)
	expect(g.mode=="menu" and g.preview.visible and g.fx.last_dusk==0.,"Tour exit")
	expect(g.cam.transform.is_equal_approx(initial),"Roster framing restored")
	for i in 4:
		send(KEY_1+i)
		expect(g.kind==i,"Roster selection")
		send(KEY_ENTER)
		expect(g.mode=="intro","Lift")
		if i==0:await test_stall()
		else:expect(not g.intro.occupied,"other heroes skip the outhouse")
		var roster=[]
		for a in g.fighters:
			if a.kind<4:expect(a.kind not in roster,"Repeated hero")
			roster.append(a.kind)
		expect(roster.size()==24,"Roster count")
		for id in 8:expect(roster.count(id)==(1 if id<4 else 5),"Roster distribution")
		var spots=g.layout.entries.duplicate()
		if i==0:
			for bot in g.fighters:
				if bot!=g.player:bot.spawn_delay=80.
		else:
			if i==1:
				await frames(465)
				expect(g.mode=="intro" and g.elapsed==0.,"Ascent before countdown")
				await frames(20)
			else:
				await frames(3)
				send(KEY_SPACE)
			send(KEY_SPACE)
			send(KEY_Q)
			await frames(273)
			expect(g.mode=="intro" and g.elapsed==0. and g.player.cds[0]==0.,"Countdown locks input")
			for bot in g.fighters:
				expect(bot.xz().distance_to(spots[bot.number])<.02 and bot.stats.damage==0.,"Fighter waiting for Go")
				if bot!=g.player:bot.spawn_delay=80.
			await frames(31)
		expect(g.mode=="game","Entry")
		var p=g.player
		await frames(4)
		var a=p.position
		var press=InputEventKey.new()
		press.physical_keycode=KEY_W
		press.keycode=KEY_W
		press.pressed=true
		Input.parse_input_event(press)
		await frames(42)
		press.pressed=false
		Input.parse_input_event(press)
		expect(a.distance_to(p.position)>2.1,"W moves player")
		await frames(5)
		p.position=g.crates[0].at
		await opening_chest(p)
		p.position=g.lobby
		g.yaw=0.
		p.rotation.y=0.
		p.facing=Vector3.FORWARD
		await frames(10)
		send(KEY_SPACE)
		await frames(18)
		expect(p.position.y>1.,"Jump")
		await frames(55)
		send(KEY_SHIFT)
		send(KEY_SHIFT,false)
		send(KEY_SHIFT)
		send(KEY_SHIFT,false)
		expect(p.dodge>0,"Dodge")
		await frames(35)
		attack_click()
		expect(p.hitting>0,"Click response")
		await frames(14)
		attack_click()
		await frames(126)
		expect(p.sequence==4,"Finish combo %d"%i)
		await frames(40)
		attack_click()
		await frames(68)
		expect(p.sequence==2 and p.hitting<=0.,"Short combo %d"%i)
		if i==0:
			g.yaw=-.33
			g.pitch=.46
			p.position=g.lobby
			await frames(4)
			expect(g.hud.data.has("web_point"),"Swing lock on the mall")
		send(KEY_Q)
		expect(p.cds[0]>0,"Primary ability %d"%i)
		await frames(28)
		if i==0:
			expect(p.position.y>1.,"Web swing")
			send(KEY_Q,false)
			expect(p.swing==0.,"Web release")
		await frames(73)
		if p.vibe:
			var host=g.fighters[4]
			host.position=p.position+p.facing*3.
			host.next_think=90.
			host.spawn_delay=0.
		send(KEY_F)
		expect(p.vibe.hacks.selecting if p.vibe else p.cds[1]>0,"Secondary ability %d"%i)
		if p.vibe:
			send(KEY_F,false)
			send(KEY_3)
			expect(p.vibe.hacks.effect==3 and p.cds[1]==18.,"Crash selected")
		await frames(110)
		if p.vibe:
			var suit=p.vibe.suit
			send(KEY_X)
			for letter in "FLIGHT":
				send(letter.unicode_at(0))
				send(letter.unicode_at(0),false)
			send(KEY_ENTER)
			await frames(60)
			expect(suit.flying and suit.overhealth>0.,"flight prompt launches while Quick Hacks recharges")
			send(KEY_F,false)
			send(KEY_F)
			expect(suit.volleys==2 and suit.missiles.size()==3,"F recast fires")
			await frames(ceili(suit.left*60.)+1)
			expect(not suit.active and suit.cooldown>44.,"flight resolves before Night Shift")
		if i==1:
			var target=g.fighters[4]
			target.position=p.position+p.facing*7.
			target.next_think=90.
			target.spawn_delay=0.
		p.charge=100.
		send(KEY_R)
		expect(p.ult>0,"Ultimate %d"%i)
		await frames(110)
		expect(p.ult>0,"Ultimate in progress")
		if i==1:expect(g.fighters[4].twister!=null,"R lifted the aimed rival")
		send(KEY_ESCAPE)
		expect(g.mode=="pause","Paused")
		var frozen=g.elapsed
		await frames(3)
		expect(g.elapsed==frozen,"Pause motion")
		send(KEY_ESCAPE)
		expect(g.mode=="game","Resume")
		p.fined(200)
		await frames(2)
		expect(g.mode=="result","Defeat")
		send(KEY_ENTER)
		expect(g.mode=="intro","Retry lift")
		expect(g.layout.entries!=spots,"Fresh draw on retry")
		expect(g.player.levels==[1,1,1] and not g.crates[0].revealed,"Retry resets upgrades and chest")
		send(KEY_SPACE)
		for bot in g.fighters:
			if bot!=g.player:bot.spawn_delay=80.
		if i==0:
			expect(g.mode=="stall" and g.intro.stall.count==0,"skip lift and reset challenge on retry")
			send(KEY_TAB)
			await frames(79)
			expect(g.elapsed>1.2,"manual flush still costs time")
		else:await frames(305)
		expect(g.mode=="game","Retry")
		g.yaw=0.
		g.player.position=g.lobby
		g.player.rotation.y=0.
		g.player.facing=Vector3.FORWARD
		await frames(10)
		test_reach(g.player)
		for bot in g.fighters:
			if bot!=g.player:bot.die(g.player)
		await frames(3)
		expect(g.mode=="result" and g.won,"Victory")
		expect(g.podium.visible and not g.hud.visible,"Victory podium")
		expect(g.player.stats.kills==23 and g.player.stats.damage>0.,"Winner stats")
		expect(g.eliminations.size()==23 and g.eliminations.back().number==23,"Finish order")
		await frames(150)
		send(KEY_M)
		expect(not g.podium.visible and g.hud.visible and g.eliminations.is_empty(),"Podium cleanup")
		expect(g.mode=="menu","Return to roster")
		print("Tested character ",i,". Issues so far ",errors)
		await frames(5)
	send(KEY_1)
	send(KEY_ENTER)
	send(KEY_SPACE)
	send(KEY_SPACE)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	expect(g.intro.stall.held==0,"focus loss releases pressure")
	await frames(738)
	expect(g.mode=="stall" and g.intro.stall.feedback=="AUTO-FLUSH!","twelve seconds without input auto-flushes")
	await frames(65)
	expect(g.mode=="pause" and not g.intro.visible,"pause at combat handoff while unfocused")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	send(KEY_ESCAPE)
	expect(g.mode=="game" and g.elapsed>13. and g.time<74.,"no second countdown after timeout")
	quit(0 if errors.is_empty() else 1)
