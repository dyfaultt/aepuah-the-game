extends SceneTree
## Launched by test-lan.sh. Each process loads the full game in its own
## physics world and connects through the same lobby and RPCs as a laptop.
var g
var hero:int
var host:int
var failures:=[]
var checks:=0

func expect(ok:bool,what:String):
	checks+=1
	if not ok:
		failures.append(what)
		push_error(what)

func _initialize():call_deferred("run")

func timeout():
	print("TIMEOUT host=",host," hero=",hero," mode=",g.mode," network=",g.lan.state," players=",g.lan.players," elapsed=",g.elapsed," checks=",checks)
	quit(1)

func key(code:int,pressed:=true):
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.keycode=code
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code:int):
	key(code)
	key(code,false)

func prompt(command:String):
	tap(KEY_X)
	for c in command.to_upper():tap(c.unicode_at(0))
	tap(KEY_ENTER)

func click():
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	g._input(event)
	event.pressed=false
	g._input(event)

# The host clock advances throughout the minigame. Observe real input edges
# and the snapshots on each machine, without setting any minigame state.
func opening(m,rematch:bool):
	var dylan=g.fighters[0]
	var rivals:Array=g.fighters.slice(1)
	expect(m.occupied() and m.stall!=null and not dylan.active(),"Dylan occupied at GO")
	if not m.stall:return
	expect(m.stall.count==0 and m.stall.pressure==0. and m.stall.held==0 and m.stall.exit_time<0.,"fresh gauge at GO")
	for rival in rivals:
		expect(rival.active() and dylan.can_hit(rival),"fighter %d targetable at GO"%rival.kind)
	if hero==host and not rivals.is_empty():dylan.take(rivals[0],10.,0.)
	if hero==0:
		tap(KEY_TAB) # Solo skip must not work in LAN.
		tap(KEY_F)
	if not rematch:key(KEY_W)
	var start:Vector3=dylan.position
	var protected_until_exit:=true
	var moved:=[false,false,false,false]
	var struck:=[false,false,false,false]
	var walking:=not rematch
	var pressing:=false
	var releases:=0
	var next_press:=.55
	var flush_at:=-1.
	var successes:=-1
	while m.occupied() and m.stall:
		var s=m.stall
		if dylan.active() or rivals.any(func(a):return a.can_hit(dylan)) or dylan.hp!=100. or dylan.stats.casts!=0 or dylan.position.distance_to(start)>.1:
			protected_until_exit=false
		if walking and g.elapsed>=.32:
			walking=false
			key(KEY_W,false)
			if hero!=0:click()
		if not rematch and g.elapsed<1.:
			for a in rivals:
				if a.xz().distance_to(m.SPAWNS[a.kind])>.25:moved[a.kind]=true
				if a.hitting>0.:struck[a.kind]=true
		if s.exit_time>=0. and flush_at<0.:
			flush_at=g.elapsed-s.exit_time
			successes=s.count
		if hero==0 and not rematch and s.exit_time<0.:
			if pressing and s.held!=0 and s.in_zone():
				key(KEY_SPACE,false)
				pressing=false
				releases+=1
				# Give feedback time to clear, including the guest round trip.
				next_press=g.elapsed+.36
			elif not pressing and releases<3 and s.count==releases and g.elapsed>=next_press:
				key(KEY_SPACE)
				pressing=true
		await physics_frame
	if walking:key(KEY_W,false)
	if pressing:key(KEY_SPACE,false)
	expect(protected_until_exit,"only Dylan stays protected and locked until exit")
	expect(not m.occupied() and m.stall==null and dylan.active() and rivals.all(func(a):return a.can_hit(dylan)),"Dylan rejoins combat")
	if rematch:
		expect(successes==0 and absf(flush_at-12.)<.15,"rematch auto-flush after 12 seconds")
	else:
		expect(successes==3 and flush_at>0. and flush_at<12.,"three successful releases before timeout")
		for a in rivals:
			expect(moved[a.kind] and struck[a.kind],"fighter %d can move and attack in the first second"%a.kind)
	expect(flush_at>=0. and absf(g.elapsed-flush_at-1.28)<.2,"full exit with running round clock")
	print("STALL host=",host," hero=",hero," count=",successes," flush=",flush_at," out=",g.elapsed)

# A hero ID identifies a kit, not its position in a partial roster.
func exercise_controls():
	var jumped:={}
	var origins:={}
	for a in g.fighters:origins[a.kind]=a.xz()
	var out_at:float=g.elapsed
	var release_at:=out_at+.42
	key(KEY_W)
	tap(KEY_SPACE)
	while g.elapsed<release_at+1.:
		if g.elapsed>=release_at and Input.is_physical_key_pressed(KEY_W):key(KEY_W,false)
		for a in g.fighters:
			if a.position.y>.18 and a.xz().distance_to(origins[a.kind])>.25:jumped[a.kind]=true
		await physics_frame
	key(KEY_W,false)
	for a in g.fighters:expect(jumped.has(a.kind),"move and jump %d"%a.kind)
	# Use Braeden's thrown can instead of a lingering cloud when he's to
	# deliver the next melee hit. The cloud alone could eliminate the host.
	tap(KEY_F if hero<2 or (hero==2 and not origins.has(1)) else KEY_Q)
	while g.elapsed<out_at+4. and g.fighters.any(func(a):return a.stats.casts==0):await physics_frame
	for a in g.fighters:expect(a.stats.casts>0,"cast replicated %d"%a.kind)
	expect(g.echoes.size()==int(origins.has(1)),"decoy only with Iggy")

func check_supplies(m):
	# Position a guest beside a distant HP pad on the authoritative host.
	# All four processes must receive both the heal and the spent pad.
	var pad:Dictionary=m.pickups.spots[0]
	var guest=m.by_hero[2]
	if hero==host:
		await create_timer(.3).timeout
		guest.position=pad.at
		guest.velocity=Vector3.ZERO
		guest.hp=50.
	var deadline:float=g.elapsed+2.
	while pad.available and g.elapsed<deadline:await physics_frame
	expect(not pad.available and is_equal_approx(guest.hp,65.),"distant guest consumes one shared heal")
	if hero==2:expect(m.pickups.banner()=="+15 HP","guest receives pickup confirmation")

func guest_wins(m,by_hero:Dictionary):
	var attacker
	for candidate in [1,2,0,3]:
		if candidate!=host and by_hero.has(candidate):
			attacker=by_hero[candidate]
			break
	var owner=by_hero[host]
	var deadline:float=g.elapsed+5.
	if hero==host:
		while attacker.casting>0. or owner.casting>0.:await physics_frame
		attacker.position=Vector3(1,0.1,10)
		owner.position=attacker.position+attacker.facing*1.55
		owner.hp=1.
	if hero==attacker.kind:
		while owner.hp>1. and g.elapsed<deadline:await physics_frame
		click()
	while owner.alive and g.elapsed<deadline:await physics_frame
	expect(g.alive==by_hero.size()-1 and not owner.alive and attacker.stats.kills==1,"remote attack eliminates host")
	if hero==host and by_hero.size()>2:
		await physics_frame
		expect(g.fighters[m.watching].alive and not m.finished,"host spectates a survivor")
		await create_timer(1.).timeout
		for a in g.fighters:
			if a.alive and a!=attacker:a.fined(200.)
	while not m.finished:await physics_frame
	expect(g.alive==1 and attacker.alive and g.won==(hero==attacker.kind),"common winner")
	expect(m.order[0]==host and (hero!=host or g.place==by_hero.size()),"host placed last")

func storm_finish(m):
	# The first fighter may be a guest, and may not be Dylan J.
	var survivor=g.fighters[0]
	if hero==host:
		await create_timer(.5).timeout
		survivor.position=g.ground(m.FINISH)
		g.elapsed=m.ROUND_SECONDS
	while not m.finished:await physics_frame
	expect(survivor.alive and g.alive==1 and g.won==(hero==survivor.kind),"storm and winner replicated")

func run():
	var args:=OS.get_cmdline_user_args()
	hero=int(args[0])
	var overdrive_test:="--overdrive" in args
	# The first digit hosts. Keep the original four-player invocation valid.
	var lineup:="0312" if "--host-dylan" in args else "3012"
	for arg in args:
		if arg.begins_with("--heroes="):lineup=arg.trim_prefix("--heroes=")
	host=int(lineup[0])
	var selected:=[]
	for digit in lineup:selected.append(int(digit))
	selected.sort()
	var practice:=selected.size()==1
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	create_timer(60.).timeout.connect(timeout)
	await physics_frame
	await physics_frame
	if "--expect-lobby" in args:
		expect(g.mode=="lan_lobby","shareable build opens in the lobby")
	else:tap(KEY_L)
	tap(KEY_1+hero)
	expect(g.lan_lobby.visible and g.mode=="lan_lobby","roster to lobby")
	if hero==host:
		tap(KEY_H)
		print("HOST LISTENING")
	else:
		tap(KEY_J)
		expect(g.lan_lobby.ip.is_visible_in_tree(),"manual join reachable")
		tap(KEY_ESCAPE)
		expect(not g.lan_lobby.ip.is_visible_in_tree(),"return to nearby games")
		while g.lan_lobby.discovery.rooms.is_empty():await process_frame
		expect(g.lan_lobby.selected_ip=="127.0.0.1","automatically select discovered host")
		if overdrive_test:
			tap(KEY_J)
			g.lan_lobby.ip.text="127.0.0.1"
		tap(KEY_ENTER)
	while g.lan.players.size()<selected.size():await process_frame
	expect(g.lan.players[g.lan.local_id].hero==hero,"preferred fighter")
	tap(KEY_SPACE)
	if overdrive_test:
		await play_overdrive()
		return
	for round_index in (1 if practice else 2):
		while not g.lan_match or g.lan_match.finished:await process_frame
		expect(g.lan_lobby.discovery._socket==null,"stop discovery in match")
		var m=g.lan_match
		var by_hero:={}
		for a in g.fighters:by_hero[a.kind]=a
		expect(g.fighters.map(func(a):return a.kind)==selected,"only selected fighters spawn in hero order")
		for i in g.fighters.size():
			var fighter=g.fighters[i]
			expect(fighter.number==i and fighter.xz().distance_to(m.SPAWNS[fighter.kind])<.1,"dense index and original spawn")
		expect(g.player==by_hero.get(hero) and g.player.human,"local fighter and controls")
		expect(g.fighters[m.watching]==g.player,"camera starts on local fighter")
		if hero==host:expect(g.fighters.all(func(a):return a.human),"no bot fills a free slot")
		expect(g.crates.is_empty() and g.alive==selected.size(),"clean start")
		expect(m.pickups.spots.size()==44 and m.pickups.spots.all(func(p):return p.available),"city supplies reset")
		expect(m.countdown>0. and g.elapsed==0. and not m.finished,"room has a countdown")
		expect(m.occupied()==selected.has(0),"outhouse only for a selected Dylan J")
		if round_index==1:
			while m.countdown>1.:await physics_frame
			expect(g.player.hp==100. and m.order.is_empty(),"rematch resets deaths")
		while m.countdown>0.:await physics_frame
		expect(not m.waiting and g.fighters.all(func(a):return a.active() or a.kind==0),"only selected peers needed at GO")
		if selected.has(0):await opening(m,round_index==1)
		else:expect(not m.occupied() and m.stall==null,"no phantom outhouse")
		if round_index==0:
			await exercise_controls()
			if practice:
				var starting_radius:float=g.radius
				g.elapsed=m.ROUND_SECONDS+1.
				await physics_frame
				await physics_frame
				expect(g.lan.state=="playing" and not m.finished and not g.won and g.alive==1,"no automatic solo winner")
				expect(g.radius==starting_radius and g.radius>=m.OPEN_RADIUS,"practice has no storm")
				tap(KEY_ESCAPE)
				tap(KEY_C)
				break
			if selected.size()==4:await check_supplies(m)
			await guest_wins(m,by_hero)
		else:
			await storm_finish(m)
		print("ROUND ",round_index," host=",host," hero=",hero," order=",m.order," won=",g.won)
		expect(g.lan.state=="results","each peer receives the final scoreboard")
		expect(m.order.size()==selected.size()-1,"only selected rivals eliminated")
		expect(g.place>=1 and g.place<=selected.size() and g.won==(g.place==1),"place within active roster")
		if round_index==0:
			tap(KEY_ENTER)
			continue
		if hero==host:
			await create_timer(.7).timeout
			tap(KEY_C)
	while g.mode!="lan_lobby":await process_frame
	expect(not g.lan_match and g.fighters.is_empty() and not g.lan.players[g.lan.local_id].ready,"back in lobby")
	if hero==host:await create_timer(.45).timeout
	g.leave_lan()
	g.start()
	expect(g.mode in ["stall","intro"] and g.fighters.size()==24 and g.player==g.fighters[0],"solo still works")
	expect(g.fighters.filter(func(a):return a.human).size()==1,"solo bot roles restored")
	print("LAN MATCH CHECKS ",checks," roster=",lineup," host=",host," hero=",hero," failed ",failures)
	quit(0 if failures.is_empty() else 1)

# A remote Dylan M pilots the suit against another remote player. Everyone
# observes the same host-owned aim, pickup, drop, volleys and overhealth.
func play_overdrive():
	while not g.lan_match:await physics_frame
	var m=g.lan_match
	while m.countdown>0.:await physics_frame
	var a=g.fighters[3]
	var b=g.fighters[1]
	var suit=a.vibe.suit
	if hero==host:
		# Keep both missile arcs over the cross street. Dylan J's booth
		# must be closer to the pilot than the intended target.
		a.position=g.ground(m.SPAWNS[0]+Vector2(-6.,-7.))
		b.position=g.ground(m.SPAWNS[0]+Vector2(5.,-7.))
		# Grant the host-side meter so the test can exercise R during the opening.
		a.charge=100.
		a.vibe.damage(0,15.)
		a.vibe.damage(1,15.)
	if hero==3:prompt("shield")
	while a.vibe.shield<=0. and g.elapsed<2.:await physics_frame
	expect(a.vibe.shield>0. and not a.vibe.typing,"remote prompt accepted by host")
	while g.elapsed<.7:await physics_frame
	if hero==3:tap(KEY_R)
	while not suit.active and g.elapsed<3.:await physics_frame
	var activated:float=g.elapsed-suit.age
	expect(suit.active and not a.vibe.typing and suit.overhealth==30. and suit.volleys==3 and a.charge==0.,"remote R spends the meter and deploys a rank one suit")
	expect(is_equal_approx(suit.duration-suit.ACTIVATE-suit.RELEASE,12.),"twelve pilot seconds beyond startup and landing")
	while suit.active and suit.age<suit.ACTIVATE+.18:await physics_frame
	var hover:float=a.position.y
	if hero==3:
		tap(KEY_X)
		key(KEY_SPACE)
	if hero==host:
		a.take(b,8.,0.)
		expect(a.vibe.shield==0. and suit.overhealth==30.,"shield protects overhealth")
		a.take(b,8.,0.)
	while suit.active and suit.age<suit.ACTIVATE+1.:await physics_frame
	var high:float=a.position.y
	expect(high>hover+1. and a.dodge<=0. and not a.vibe.typing,"Space climbs instead of jumping and prompts stay closed")
	expect(a.hp==100. and suit.overhealth==22. and a.vibe.shield==0.,"overhealth loss replicated exactly once")
	if hero==3:
		key(KEY_SPACE,false)
		key(KEY_CTRL)
	while suit.active and suit.age<suit.ACTIVATE+1.75:await physics_frame
	if hero==3:key(KEY_CTRL,false)
	# Allow remote interpolation to settle after the pilot releases Ctrl.
	while suit.active and suit.age<3.65:await physics_frame
	expect(a.position.y<high-1. and a.dodge==0.,"Ctrl descends without dodging")
	expect(a.position.distance_to(g.fighters[0].position)<a.position.distance_to(b.position),"occupied Dylan J is closer than the eligible rival")
	if hero==3:tap(KEY_R)
	var saw_shots:=false
	while suit.active and suit.age<5.3:
		if not suit.missiles.is_empty():saw_shots=true
		await physics_frame
	expect(m.occupied() and not g.fighters[0].active(),"closer Dylan J stays protected while the guest pilot fires")
	expect(saw_shots and suit.volleys==2,"one R recast sends a visible volley")
	expect(b.hp==82. and a.stats.damage==18. and a.stats.hits==3,"only the nearest rival takes the three hits")
	expect(g.fighters[0].hp==100. and g.fighters[2].hp==100.,"no stray damage to bystanders")
	# F must still open Quick Hacks in flight. Cancel, then move into grab range.
	if hero==3:tap(KEY_F)
	while not a.vibe.hacks.selecting and suit.age<6. and suit.active:await physics_frame
	expect(a.vibe.hacks.selecting and a.vibe.hacks.target==b and suit.volleys==2,"F opens Quick Hacks in flight")
	while suit.age<5.95 and suit.active:await physics_frame
	if hero==3:tap(KEY_ESCAPE)
	while suit.age<6.3 and suit.active:await physics_frame
	expect(not a.vibe.hacks.selecting and a.cds[1]==0.,"midair cancellation leaves Quick Hacks ready")
	await airlift(a,b)
	while suit.active and g.elapsed<activated+15.:await physics_frame
	expect(not suit.active and suit.overhealth==0. and a.cds[1]==0. and a.ult<=0.,"suit expires while Quick Hacks stays available")
	expect(absf(g.elapsed-activated-(suit.ACTIVATE+12.+suit.RELEASE))<.22,"all peers see the full duration")
	while g.elapsed<activated+15.:await physics_frame
	expect(not m.occupied() and g.fighters[0].active(),"stall exit replicates alongside Overdrive shutdown")
	expect(a.vibe.hp==[25.,25.],"both agents recover to full during flight")
	await quick_hacks(a,b)
	# Skip the quiet part of the round once each peer has seen the final tick.
	for seconds in [50.,100.]:
		if hero==host:
			await create_timer(.65).timeout
			g.elapsed=seconds
		while g.elapsed<seconds or a.levels[1]<(2 if seconds==50. else 3):await physics_frame
		expect(a.levels[1]==(2 if seconds==50. else 3),"timed upgrade at %d seconds"%seconds)
	print("OVERDRIVE hero=",hero," hover=",hover," high=",high," damage=",a.stats.damage," level=",a.levels[1])
	if hero==host:await create_timer(.5).timeout
	g.leave_lan()
	print("LAN MATCH CHECKS ",checks," hero=",hero," failed ",failures)
	quit(int(not failures.is_empty()))

# Only one peer sends input. The guest being carried must see the same
# movement as the other observers, even when trying to jump or cast.
func airlift(a,b):
	var suit=a.vibe.suit
	if hero==3:
		g.yaw=-PI*.5
		g.pitch=-.35
		key(KEY_W)
		while suit.active and suit.age<7.5 and a.xz().distance_to(b.xz())>3.:await physics_frame
		key(KEY_W,false)
		while suit.active and suit.age<7.65 and suit.lift.candidate()!=b:await physics_frame
		expect(suit.lift.candidate()==b,"guest sees the pickup available before pressing E")
		tap(KEY_E)
	while suit.active and suit.age<7.85 and not suit.lift.target:await physics_frame
	expect(suit.lift.target==b and b.carried_by==a,"host selects and replicates a single passenger")
	if hero==1 and b.carried_by:
		tap(KEY_SPACE)
		tap(KEY_Q)
	var origin:Vector3=a.position
	while suit.active and suit.age<8.:await physics_frame
	if hero==3:
		g.yaw=PI
		g.pitch=.79
		key(KEY_W)
	# Slow guests may receive the final hover and drop in the same poll.
	# Observe the passenger throughout the climb, then compare positions.
	var airborne:=false
	while suit.active and suit.age<9.6:
		if hero==3 and suit.age>=8.92 and Input.is_physical_key_pressed(KEY_W):key(KEY_W,false)
		if b.carried_by==a and b.position.y>2. and b.position.distance_to(a.position)<3.:airborne=true
		await physics_frame
	if hero==3:key(KEY_W,false)
	expect(a.position.y>origin.y+3. and a.position.z>origin.z+3.,"forward thrust follows yaw and pitch")
	expect(airborne and b.cds[0]==0.,"passenger follows the climb and cannot cast")
	var drop:Vector3=b.position
	if hero==3:tap(KEY_E)
	while suit.active and suit.age<10.85:await physics_frame
	expect(not suit.lift.target and not b.carried_by and b.position.y<drop.y-1.,"E drops the passenger into free fall")
	expect(a.position.y>origin.y+3. and b.xz().distance_to(Vector2(drop.x,drop.z))<2.,"pilot hovers over the drop point")

func quick_hacks(a,target):
	var h=a.vibe.hacks
	var start:float=g.elapsed
	var hp:float=target.hp
	if hero==3:tap(KEY_F)
	while not h.selecting and g.elapsed<start+1.:await physics_frame
	expect(h.selecting and h.target==target and h.left>3. and not a.vibe.suit.active,"F targets the closest active rival after landing")
	while g.elapsed<start+.5:await physics_frame
	if hero==3:
		tap(KEY_X)
		tap(KEY_ESCAPE)
	while h.selecting and g.elapsed<start+1.5:await physics_frame
	expect(not h.selecting and not a.vibe.typing and not g.lan_match.menu_open and a.cds[1]==0.,"Escape closes the selector without spending cooldown")
	while g.elapsed<start+1.:await physics_frame
	if hero==3:tap(KEY_F)
	while not h.selecting and g.elapsed<start+2.:await physics_frame
	expect(h.selecting and h.target==target,"the pilot can immediately acquire another lock")
	while g.elapsed<start+1.5:await physics_frame
	if hero==3:tap(KEY_2)
	while h.effect==0 and g.elapsed<start+2.5:await physics_frame
	expect(not h.selecting and h.effect==2 and h.target==target and a.cds[1]>17.,"remote choice commits Corrupt and starts its own cooldown")
	while h.effect==2 and h.ticks<3 and g.elapsed<start+6.:await physics_frame
	expect(h.ticks==3 and target.hp==hp-18. and h.age>=2.95,"three host pulses reach the selected client")
	while h.effect==2 and g.elapsed<start+9.:await physics_frame
	expect(h.effect==0 and h.target==null and target.hp==hp-36. and a.stats.damage==54.,"six host pulses, no guest damage, lock released")
	expect(a.cds[1]>11. and a.cds[1]<12.2 and a.charge<100.,"Quick Hacks cooldown and recharge remain independent")
