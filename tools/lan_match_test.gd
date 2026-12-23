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
		tap(KEY_ENTER)
	while g.lan.players.size()<selected.size():await process_frame
	expect(g.lan.players[g.lan.local_id].hero==hero,"preferred fighter")
	tap(KEY_SPACE)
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
