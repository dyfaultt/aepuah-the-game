extends SceneTree
## Launched by test-lan.sh. Each process loads the full game in its own
## physics world and connects through the same lobby and RPCs as a laptop.
var g
var hero:int
var failures:=[]
var checks:=0

func expect(ok:bool,what:String):
	checks+=1
	if not ok:
		failures.append(what)
		push_error(what)

func _initialize():call_deferred("run")

func timeout():
	print("TIMEOUT hero=",hero," mode=",g.mode," network=",g.lan.state," players=",g.lan.players," elapsed=",g.elapsed," checks=",checks)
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

func run():
	hero=int(OS.get_cmdline_user_args()[0])
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	create_timer(45.).timeout.connect(timeout)
	await physics_frame
	await physics_frame
	if "--expect-lobby" in OS.get_cmdline_user_args():
		expect(g.mode=="lan_lobby","shareable build opens in the lobby")
	else:tap(KEY_L)
	tap(KEY_1+hero)
	expect(g.lan_lobby.visible and g.mode=="lan_lobby","roster to lobby")
	var service_test:="--service" in OS.get_cmdline_user_args()
	if hero==(2 if service_test else 3):
		tap(KEY_H)
		print("HOST LISTENING")
	else:
		tap(KEY_J)
		expect(g.lan_lobby.ip.is_visible_in_tree(),"manual join reachable")
		tap(KEY_ESCAPE)
		expect(not g.lan_lobby.ip.is_visible_in_tree(),"return to nearby games")
		while g.lan_lobby.discovery.rooms.is_empty():await process_frame
		expect(g.lan_lobby.selected_ip=="127.0.0.1","automatically select discovered host")
		if service_test:
			tap(KEY_J)
			g.lan_lobby.ip.text="127.0.0.1"
		tap(KEY_ENTER)
	while g.lan.players.size()<4:await process_frame
	expect(g.lan.players[g.lan.local_id].hero==hero,"preferred fighter")
	tap(KEY_SPACE)
	if service_test:
		await play_service()
		return
	for round_index in 2:
		while not g.lan_match or g.lan_match.finished:await process_frame
		expect(g.lan_lobby.discovery._socket==null,"stop discovery in match")
		var m=g.lan_match
		expect(g.fighters.size()==4 and g.player==g.fighters[hero],"four human slots and local view")
		for i in 4:
			expect(g.fighters[i].kind==i and (hero!=3 or g.fighters[i].human),"no rookie or bot")
		expect(g.crates.is_empty() and g.alive==4,"clean start")
		if round_index==1:
			while m.countdown>1.:await physics_frame
			expect(g.player.hp==100. and m.order.is_empty(),"rematch resets deaths")
		while m.countdown>0.:await physics_frame
		if round_index==1:
			if hero==3:
				# Move the clock to sudden death. Three stand outside,
				# the last player is on the safe path.
				g.fighters[0].position=g.ground(m.FINISH)
				g.elapsed=m.ROUND_SECONDS
			while not m.finished:await physics_frame
			expect(g.fighters[0].alive and g.alive==1,"storm and winner replicated")
		else:
			# Four processes can render different frames under load. Observe the
			# whole jump and synchronize each next action to the replicated state.
			var jumped:=[false,false,false,false]
			var release_at:float=g.elapsed+.42
			key(KEY_W)
			tap(KEY_SPACE)
			while g.elapsed<release_at+1.:
				if g.elapsed>=release_at and Input.is_physical_key_pressed(KEY_W):key(KEY_W,false)
				for a in g.fighters:
					if a.position.y>.18 and a.xz().distance_to(m.SPAWNS[a.kind])>.25:jumped[a.kind]=true
				await physics_frame
			key(KEY_W,false)
			for i in 4:expect(jumped[i],"move and jump %d"%i)
			tap(KEY_F if hero<2 else KEY_Q)
			while g.elapsed<4. and g.fighters.any(func(a):return a.stats.casts==0):await physics_frame
			for a in g.fighters:expect(a.stats.casts>0,"cast replicated %d"%a.kind)
			expect(g.echoes.size()==1,"Iggy's decoy")
			if hero==3:
				# Place the host directly in front of the Iggy guest.
				while g.fighters[1].casting>0.:await physics_frame
				g.fighters[1].position=Vector3(1,0.1,10)
				g.player.position=Vector3(-.55,0.1,10)
				g.player.hp=1.
			if hero==1:
				while g.fighters[3].hp>1. and g.elapsed<6.:await physics_frame
				click()
			# Observe the reliable elimination, independently of which 30 Hz
			# sample includes it. Keep the host spectating for a full second.
			while g.fighters[3].alive and g.elapsed<8.:await physics_frame
			if hero==3:
				await physics_frame
				expect(m.watching!=hero and not m.finished,"host spectates")
			expect(g.alive==3 and not g.fighters[3].alive and g.fighters[1].stats.kills==1,"remote attack eliminates host")
			if hero==3:
				await create_timer(1.).timeout
				g.fighters[2].fined(200.)
				g.fighters[0].fined(200.)
			while not m.finished:await physics_frame
			expect(g.alive==1 and g.fighters[1].alive and g.won==(hero==1),"common winner")
		print("ROUND ",round_index," hero=",hero," order=",m.order," won=",g.won)
		expect(g.lan.state=="results","each peer receives the final scoreboard")
		if round_index==0:
			tap(KEY_ENTER)
			continue
		if hero==3:
			await create_timer(.7).timeout
			tap(KEY_C)
		while g.mode!="lan_lobby":await process_frame
		expect(not g.lan_match and g.fighters.is_empty() and not g.lan.players[g.lan.local_id].ready,"back in lobby")
	if hero==3:await create_timer(.45).timeout
	g.leave_lan()
	g.start()
	expect(g.mode in ["stall","intro"] and g.fighters.size()==24 and g.player==g.fighters[0],"solo still works")
	expect(g.fighters.filter(func(a):return a.human).size()==1,"solo bot roles restored")
	print("LAN MATCH CHECKS ",checks," hero=",hero," failed ",failures)
	quit(0 if failures.is_empty() else 1)


# The two duellists are both remote. A third machine hosts and the fourth
# keeps playing, so a host-local shortcut cannot accidentally pass the test.
func play_service():
	while not g.lan_match:await physics_frame
	var m=g.lan_match
	if hero==2:m.next_service=0
	while m.countdown>0.:await physics_frame
	var a=g.fighters[3]
	var b=g.fighters[1]
	if hero==2:
		a.position=g.ground(Vector2(-4.,10.))
		b.position=g.ground(Vector2(2.,10.))
		b.hp=78.
		a.vibe.damage(0,15.)
		a.vibe.damage(1,15.)
	if hero==3:
		tap(KEY_X)
		for code in [KEY_S,KEY_H,KEY_I,KEY_E,KEY_L,KEY_D,KEY_ENTER]:tap(code)
	while a.vibe.shield<=0. and g.elapsed<2.:await physics_frame
	expect(a.vibe.shield>0. and not a.vibe.typing,"remote prompt accepted by host")
	for variant in 2:
		if hero==2 and variant==1:
			# Publish several post-recovery snapshots before skipping the
			# remaining cooldown for the second minigame.
			await create_timer(.55).timeout
			a.cds[1]=0.
		while g.elapsed<.7 or a.cds[1]>.01:await physics_frame
		if hero==3:tap(KEY_F)
		while not a.service:await physics_frame
		var d=a.service.duel
		expect(d.online and d.kind==variant and d.level==variant+1,"same minigame, rank and target")
		expect(d.defender==1 and b.service==a.service and not g.fighters[0].service and not g.fighters[2].service,"only one opponent")
		expect(d.human_side==(0 if hero==3 else 1 if hero==1 else -1),"local role")
		expect(a.service.cubes.size()==2 and a.get_node_or_null("ServiceCube") and b.get_node_or_null("ServiceCube"),"both cubes visible")
		if hero==0:tap(KEY_SPACE)
		if hero==2:
			a.take(g.player,75.,8.)
			b.take(g.player,75.,8.)
			a.fined(100.)
			b.fined(100.)
		var jumped:=false
		while d.intro>0.:
			if g.fighters[0].position.y>.35:jumped=true
			await physics_frame
		expect(jumped,"other clients can play")
		expect(a.hp==100. and b.hp==(78. if variant==0 else 39.),"protected health")
		if variant==0:
			expect(a.vibe.hp[0]>13. and a.vibe.hp[0]<22. and is_equal_approx(a.vibe.hp[0],a.vibe.hp[1]),"synchronized agent recovery during duel")
			if hero==1:tap(d.words[1].unicode_at(0))
			if hero==0:
				# Invalid participant and spoofed stale serial cannot concede.
				g.lan.send_service(PackedInt32Array([d.serial,99,2,0]))
			if hero==3:
				while d.score[1]==0 and d.left>d.limit-1.:await physics_frame
				expect(d.score[1]==1,"opponent letter crosses two connections")
				for letter in d.words[0].substr(1):tap(letter.unicode_at(0))
		else:
			if hero==3:key(KEY_S)
			if hero==1:key(KEY_UP)
			while d.left>d.limit-.32:await physics_frame
			if hero==3:key(KEY_S,false)
			if hero==1:key(KEY_UP,false)
			expect(d.paddles[0]>.6 and d.paddles[1]<.4,"independent paddle motion")
		while a.service:await physics_frame
		expect(d.winner in [0,1] and (variant!=0 or d.winner==0),"host declares winner")
		var loser=b if d.winner==0 else a
		var winner=a if d.winner==0 else b
		expect(loser.hacked>4.6 and winner.hacked==0.,"hacked goes to loser only")
		expect(a.hp==(50. if d.winner==1 else 100.) and b.hp==(19.5 if variant==1 and d.winner==0 else 39.),"exact half applied once")
		expect(a.cds[1]>44. and a.levels[1]==(3 if variant==1 and d.winner==0 else 2),"45 s cooldown and upgrades")
		if variant==0:
			var started:float=g.elapsed
			while b.hacked>0.:await physics_frame
			expect(absf(g.elapsed-started-5.)<.22 and a.vibe.hp==[25.,25.],"hacked clock expires after five seconds and agents heal to full")
			expect(b.hp==39. and a.cds[1]>39.,"five second recovery")
		print("DUEL ",variant," winner=",d.winner," health=",a.hp," ",b.hp," level=",a.levels[1])
	if hero==2:await create_timer(.5).timeout
	g.leave_lan()
	print("LAN MATCH CHECKS ",checks," hero=",hero," failed ",failures)
	quit(int(not failures.is_empty()))
