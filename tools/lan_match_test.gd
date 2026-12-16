extends SceneTree
## Launched by test-lan.sh. Each process loads the full game in its own
## physics world and connects through the same lobby and RPCs as a laptop.
var g
var hero:int
var host:=3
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
	var iggy=g.fighters[1]
	expect(m.occupied() and m.stall!=null and not dylan.active(),"Dylan occupied at GO")
	if not m.stall:return
	expect(m.stall.count==0 and m.stall.pressure==0. and m.stall.held==0 and m.stall.exit_time<0.,"fresh gauge at GO")
	for i in range(1,4):
		expect(g.fighters[1+i%3].can_hit(g.fighters[i]),"fighter %d targetable at GO"%i)
	if hero==host:dylan.take(iggy,10.,0.)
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
		if dylan.active() or iggy.can_hit(dylan) or dylan.hp!=100. or dylan.stats.casts!=0 or dylan.position.distance_to(start)>.1:
			protected_until_exit=false
		if walking and g.elapsed>=.32:
			walking=false
			key(KEY_W,false)
			if hero!=0:click()
		if not rematch and g.elapsed<1.:
			for i in range(1,4):
				var a=g.fighters[i]
				if a.xz().distance_to(m.SPAWNS[i])>.25:moved[i]=true
				if a.hitting>0.:struck[i]=true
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
	expect(not m.occupied() and m.stall==null and iggy.can_hit(dylan),"Dylan rejoins combat")
	if rematch:
		expect(successes==0 and absf(flush_at-12.)<.15,"rematch auto-flush after 12 seconds")
	else:
		expect(successes==3 and flush_at>0. and flush_at<12.,"three successful releases before timeout")
		for i in range(1,4):
			expect(moved[i] and struck[i],"fighter %d can move and attack in the first second"%i)
	expect(flush_at>=0. and absf(g.elapsed-flush_at-1.28)<.2,"full exit with running round clock")
	print("STALL host=",host," hero=",hero," count=",successes," flush=",flush_at," out=",g.elapsed)

func run():
	hero=int(OS.get_cmdline_user_args()[0])
	var overdrive_test:="--overdrive" in OS.get_cmdline_user_args()
	if overdrive_test:host=2
	elif "--host-dylan" in OS.get_cmdline_user_args():host=0
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	# Test sockets can coexist with a normal room on this machine.
	var offset:=int(OS.get_environment("AEPUAH_TEST_PORT_OFFSET"))
	g.lan.host_port+=offset
	g.lan_lobby.discovery.host_port+=offset
	create_timer(60.).timeout.connect(timeout)
	await physics_frame
	await physics_frame
	if "--expect-lobby" in OS.get_cmdline_user_args():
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
	while g.lan.players.size()<4:await process_frame
	expect(g.lan.players[g.lan.local_id].hero==hero,"preferred fighter")
	tap(KEY_SPACE)
	if overdrive_test:
		await play_overdrive()
		return
	for round_index in 2:
		while not g.lan_match or g.lan_match.finished:await process_frame
		expect(g.lan_lobby.discovery._socket==null,"stop discovery in match")
		var m=g.lan_match
		expect(g.fighters.size()==4 and g.player==g.fighters[hero],"four human slots and local view")
		for i in 4:
			expect(g.fighters[i].kind==i and (hero!=host or g.fighters[i].human),"no rookie or bot")
		expect(g.crates.is_empty() and g.alive==4,"clean start")
		if round_index==1:
			while m.countdown>1.:await physics_frame
			expect(g.player.hp==100. and m.order.is_empty(),"rematch resets deaths")
		while m.countdown>0.:await physics_frame
		await opening(m,round_index==1)
		if round_index==1:
			if hero==host:
				# Let every guest observe the exit before advancing the ring.
				await create_timer(.5).timeout
				# Move the clock to sudden death. Three stand outside,
				# the last player is on the safe path.
				g.fighters[0].position=g.ground(m.FINISH)
				g.elapsed=m.ROUND_SECONDS
			while not m.finished:await physics_frame
			expect(g.fighters[0].alive and g.alive==1 and g.won==(hero==0),"storm and winner replicated")
		else:
			# Four processes can render different frames under load. Observe the
			# whole jump and synchronize each next action to the replicated state.
			var jumped:=[false,false,false,false]
			var origins:Array=g.fighters.map(func(a):return a.xz())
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
			for i in 4:expect(jumped[i],"move and jump %d"%i)
			tap(KEY_F if hero<2 else KEY_Q)
			while g.elapsed<out_at+4. and g.fighters.any(func(a):return a.stats.casts==0):await physics_frame
			for a in g.fighters:expect(a.stats.casts>0,"cast replicated %d"%a.kind)
			expect(g.echoes.size()==1,"Iggy's decoy")
			if hero==host:
				# Place the host directly in front of the Iggy guest.
				while g.fighters[1].casting>0. or g.player.casting>0.:await physics_frame
				g.fighters[1].position=Vector3(1,0.1,10)
				g.player.position=Vector3(-.55,0.1,10)
				g.player.hp=1.
			if hero==1:
				while g.fighters[host].hp>1. and g.elapsed<out_at+6.:await physics_frame
				click()
			# Observe the reliable elimination, independently of which 30 Hz
			# sample includes it. Keep the host spectating for a full second.
			while g.fighters[host].alive and g.elapsed<out_at+8.:await physics_frame
			if hero==host:
				await physics_frame
				expect(m.watching!=hero and not m.finished,"host spectates")
			expect(g.alive==3 and not g.fighters[host].alive and g.fighters[1].stats.kills==1,"remote attack eliminates host")
			if hero==host:
				await create_timer(1.).timeout
				g.fighters[2].fined(200.)
				g.fighters[3-host].fined(200.)
			while not m.finished:await physics_frame
			expect(g.alive==1 and g.fighters[1].alive and g.won==(hero==1),"common winner")
		print("ROUND ",round_index," host=",host," hero=",hero," order=",m.order," won=",g.won)
		expect(g.lan.state=="results","each peer receives the final scoreboard")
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
	print("LAN MATCH CHECKS ",checks," host=",host," hero=",hero," failed ",failures)
	quit(0 if failures.is_empty() else 1)

# A remote Dylan M pilots the suit against another remote player. Everyone
# observes the same host-owned movement, volleys, overhealth and cooldown.
func play_overdrive():
	while not g.lan_match:await physics_frame
	var m=g.lan_match
	while m.countdown>0.:await physics_frame
	var a=g.fighters[3]
	var b=g.fighters[1]
	var suit=a.vibe.suit
	if hero==host:
		# Leave room for both curved paths beside the plaza scenery.
		a.position=g.ground(Vector2(-4.,15.))
		b.position=g.ground(Vector2(7.,15.))
		a.vibe.damage(0,15.)
		a.vibe.damage(1,15.)
	if hero==3:prompt("shield")
	while a.vibe.shield<=0. and g.elapsed<2.:await physics_frame
	expect(a.vibe.shield>0. and not a.vibe.typing,"remote prompt accepted by host")
	while g.elapsed<.7:await physics_frame
	if hero==3:prompt("flight")
	while not suit.active and g.elapsed<3.:await physics_frame
	var activated:float=g.elapsed-suit.age
	expect(suit.active and not a.vibe.typing and suit.overhealth==30. and suit.volleys==3,"remote flight deploys a rank one suit")
	expect(is_equal_approx(suit.duration-suit.ACTIVATE-suit.RELEASE,12.),"twelve pilot seconds beyond startup and landing")
	while suit.active and suit.age<1.:await physics_frame
	var hover:float=a.position.y
	if hero==3:
		tap(KEY_X)
		key(KEY_SPACE)
	if hero==host:
		a.take(b,8.,0.)
		expect(a.vibe.shield==0. and suit.overhealth==30.,"shield protects overhealth")
		a.take(b,8.,0.)
	while suit.active and suit.age<1.9:await physics_frame
	var high:float=a.position.y
	expect(high>hover+1. and a.dodge<=0. and not a.vibe.typing,"Space climbs instead of jumping and prompts stay closed")
	expect(a.hp==100. and suit.overhealth==22. and a.vibe.shield==0.,"overhealth loss replicated exactly once")
	if hero==3:
		key(KEY_SPACE,false)
		key(KEY_CTRL)
	while suit.active and suit.age<2.6:await physics_frame
	if hero==3:key(KEY_CTRL,false)
	expect(a.position.y<high-1. and a.dodge==0.,"Ctrl descends without dodging")
	while suit.active and suit.age<3.:await physics_frame
	if hero==3:tap(KEY_F)
	var saw_shots:=false
	while suit.active and suit.age<5.:
		if not suit.missiles.is_empty():saw_shots=true
		await physics_frame
	expect(m.occupied() and not g.fighters[0].active(),"closer Dylan J stays protected while the guest pilot fires")
	expect(saw_shots and suit.volleys==2,"one F recast sends a visible volley")
	expect(b.hp==82. and a.stats.damage==18. and a.stats.hits==3,"only the nearest rival takes the three hits")
	expect(g.fighters[0].hp==100. and g.fighters[2].hp==100.,"no stray damage to bystanders")
	while suit.active and g.elapsed<activated+15.:await physics_frame
	expect(not suit.active and suit.overhealth==0. and suit.cooldown>44. and a.cds[1]==0.,"suit expires while Quick Hacks stays available")
	expect(absf(g.elapsed-activated-13.2)<.22,"all peers see the full duration")
	if hero==3:
		while g.elapsed<activated+13.7:await physics_frame
		prompt("flight")
		while a.vibe.error=="" and g.elapsed<activated+15.:await physics_frame
		expect(a.vibe.typing and a.vibe.error=="Suit cooling down","host cooldown refusal reaches the remote pilot")
		tap(KEY_ESCAPE)
	while g.elapsed<activated+15.:await physics_frame
	expect(not m.occupied() and g.fighters[0].active(),"stall exit replicates alongside Overdrive shutdown")
	expect(a.vibe.hp==[25.,25.],"both agents recover to full during flight")
	await quick_hacks(a,g.fighters[0])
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

# The closest player has just left the booth. Quick Hacks may now lock
# that fighter while flight still has a long cooldown.
func quick_hacks(a,target):
	var h=a.vibe.hacks
	var start:float=g.elapsed
	if hero==3:tap(KEY_F)
	while not h.selecting and g.elapsed<start+1.:await physics_frame
	expect(h.selecting and h.target==target and h.left>3. and a.vibe.suit.cooldown>40.,"F targets the closest active rival during the flight cooldown")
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
	expect(h.ticks==3 and target.hp==82. and h.age>=2.95,"three host pulses reach the selected client")
	while h.effect==2 and g.elapsed<start+9.:await physics_frame
	expect(h.effect==0 and h.target==null and target.hp==64. and a.stats.damage==54.,"six host pulses, no guest damage, lock released")
	expect(a.cds[1]>11. and a.cds[1]<12.2 and a.vibe.suit.cooldown>30.,"independent timers continue together")
