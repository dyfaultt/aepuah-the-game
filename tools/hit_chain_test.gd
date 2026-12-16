extends SceneTree
## Hit confirmation, interruption and escape checks on the actual 60 Hz fighter
## simulation. Run with --headless --path game --fixed-fps 60
## --script ../tools/hit_chain_test.gd --quit-after 300
var g
var p
var t
var checks:=0
var errors:Array[String]=[]

func _initialize():call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok and why not in errors:
		errors.append(why)
		push_error(why)

func step(frames:=1):
	g.survey_step(frames)

func place(a,at:Vector3,facing:Vector3):
	# Exercise normal pool reinitialization, including the existing gear.
	a.clear_move()
	a.setup(g,a.number,a.kind,at)
	a.next_think=999.
	a.opening=true
	a.facing=facing
	a.rotation.y=atan2(-facing.x,-facing.z)

func standing(a)->bool:
	# The world floor safeguard can establish y=.001 without a slide
	# collision, the same case already recognized by Triple Twister.
	return a.is_on_floor() or (absf(a.position.y)<.004 and is_zero_approx(a.velocity.y))

func pair(opponent:=1):
	g.creature_cd=999.
	g.arrived=true
	g.end_web_hold()
	for a in g.fighters:
		a.spawn_delay=999.
	t=g.actor_pool[opponent]
	place(p,g.campus.position+Vector3(0.,.05,24.),Vector3.FORWARD)
	place(t,p.position+Vector3.FORWARD*1.42,Vector3.BACK)
	step(6)
	check(standing(p) and standing(t) and g.sees(p,t),"test approach is clear on hero "+str(p.kind))

func opener(a):
	a.strike()
	check(a.hitting>0.,"opener accepted on neutral")
	for frame in 30:
		step()
		if a.sequence>0:return
	check(false,"opener never reached contact")

func free_after(a):
	# Test both sides of the first actionable frame. Spare time is a safety
	# bound in case a failed change leaves the fighter disabled indefinitely.
	for i in 180:
		if a.hit_chain.left<=0.:break
		check(not a.ready_to_act(),"active combo meter means action locked")
		step()
	check(a.hit_chain.left<=0. and a.ready_to_act(),"defender free when meter drains")

func defenses():
	pair()
	t.defend(true)
	step(16)
	opener(p)
	check(t.guard and t.hp<100. and t.stamina<100.,"old guard absorbs contact with chip")
	check(t.hit_chain.left<=0. and t.stun<=0.,"chip never starts a combo")
	pair()
	t.defend(true)
	opener(p)
	check(p.parry_time>0. and t.hp==100. and t.stats.parries==1,"fresh guard parries")
	check(t.hit_chain.left<=0. and p.hit_chain.left<=0.,"parry leaves no combo on either fighter")
	pair()
	p.strike()
	# Evade just before contact. Keeping the body in the arc makes the
	# dodge reward distinguish this from simply missing a moving target.
	step(9)
	t.evade(Vector3.RIGHT)
	step(2)
	check(t.stats.dodges==1 and t.hp==100. and t.hit_chain.left<=0.,"dodge reward without combo")
	for immunity in ["trip","invulnerable"]:
		pair()
		if immunity=="trip":
			t.gear.store_heal("shrooms")
			t.gear.use_heal()
		else:t.invul=.4
		opener(p)
		check(t.hp==100. and t.hit_chain.left<=0.,immunity+" prevents combo")
	pair()
	t.facing=Vector3.FORWARD
	t.defend(true)
	opener(p)
	check(t.hp<100. and not t.guard and t.hit_chain.source==p,"unguarded rear contact breaks defense")
	pair()
	t.defend(true)
	step(16)
	t.stamina=4.
	opener(p)
	check(not t.guard and t.stun>0. and t.hit_chain.left<=0.,"guard break keeps its own stun")
	# A guarded skill can do chip without applying its extra status.
	pair(2)
	p.defend(true)
	step(16)
	t.cast(1)
	step(3)
	check(p.guard and p.hp<100. and p.stun<=0. and p.hit_chain.left<=0.,"guarded Review Bomb has no hit stun")
	pair(3)
	t.cast(1)
	check(t.vibe.hacks.effect==2 and not t.vibe.hacks.selecting,"bot commits Corrupt without opening a menu")
	step(60)
	check(p.hp<100. and p.stun<=0. and p.hit_chain.hits==0,"bot Corrupt hits without starting a chain")
	pair(3)
	p.defend(true)
	step(16)
	t.charge=100.
	t.cast(2)
	check(t.vibe.suit.active,"bot equips suit")
	step(100)
	check(t.vibe.suit.active and p.hp==100.,"equipping the suit does no damage")
	step(60)
	check(t.vibe.suit.volleys==2 and p.guard and p.hp<100. and p.hp>97.,"bot launches and guard reduces volley damage")
	check(p.stun<=0. and p.hit_chain.left<=0. and p.hit_chain.hits==0,"guarded volley cannot start a hit chain")

func interrupted():
	pair()
	t.strike()
	step(6)
	p.strike()
	p.cast(1)
	p.request_dash(Vector3.RIGHT)
	check(p.hitting>0. and p._pending_power==1 and p.dash_buffer>0.,"victim has attack, cast and dash queued")
	for i in 16:
		step()
		if p.hp<100.:break
	check(p.hp<100. and p.hit_chain.left>0. and p.hit_chain.source==t,"bot lands first and owns the combo")
	check(p.hitting<=0. and p._pending_power<0 and p.dash_buffer<=0.,"first hit cancels a pending response")
	p.gear.store_heal("protein")
	p.gear.equip("sky")
	var hp:float=p.hp
	var frames:=0
	for i in 180:
		if p.hit_chain.left<=0.:break
		p.strike()
		p.cast(1)
		p.request_dash(Vector3.RIGHT)
		p.jump()
		p.defend(true)
		p.gear.use_heal()
		p.gear.use_active()
		check(not p.guard and p.dodge<=0. and p.hitting<=0. and p.velocity.y<1.,"no defense, jump or trade during stun")
		check(p.stats.casts==0 and not p.gear.flight.on and p.gear.heals.has("protein"),"no queued cast or item escape")
		frames+=1
		step()
	check(frames>0 and p.hit_chain.left<=0.,"bot opener leads to finite stun")
	check(p.hp<hp and t.hp==100. and p.stats.hits==0,"automatic second hit connects before defender retaliation")
	check(is_equal_approx(p.health.damage,hp-p.hp) and is_equal_approx(t.stats.damage,100.-p.hp),"last popup is separate while stats retain both hits")
	p.gear.use_heal()
	check(p.hp==100. and not p.gear.heals.has("protein"),"heal accepted on first free frame")
	p.request_dash(Vector3.LEFT)
	check(p.dodge>0.,"escape accepted on first free frame")

func indirect():
	pair()
	check(p.pet_hit(t,5.,2.,p.position) and t.hit_chain.left<=0.,"pet contact does damage alone")
	pair(2)
	t.cast(0)
	step(2)
	check(p.hp<100. and p.hit_chain.left<=0.,"aura damage cannot open a combo")
	pair(3)
	check(t.vibe.attack(),"automatic command accepted")
	step(34)
	check(p.hp<100. and p.hit_chain.left<=0.,"automated helper cannot open a combo")
	pair()
	var shadow=g.summons.shadow(p)
	shadow.next_think=999.
	shadow.position=p.position+Vector3.RIGHT*1.3
	shadow.facing=Vector3.LEFT
	step()
	opener(shadow)
	check(p.hp<100. and p.hit_chain.left<=0.,"summoned melee cannot lock a player")
	g.summons.clear()

func ownership():
	pair()
	opener(p)
	check(t.hit_chain.hits==1 and t.hit_chain.left>0. and t.hit_chain.span>=t.hit_chain.left,"first hit creates a bounded meter")
	# Send Dylan M's line attack across the lane so only the receiver
	# is hit. An arc can also clip the source, which ends the combo.
	var other=g.actor_pool[3]
	place(other,t.position+Vector3.RIGHT*1.28,Vector3.LEFT)
	var hp:float=t.hp
	var remaining:float=t.hit_chain.left
	opener(other)
	check(hp>t.hp and other.stats.hits==1,"another fighter can still damage the target")
	check(t.hit_chain.source==p and t.hit_chain.hits==1 and t.hit_chain.left<remaining,"third party cannot steal or refill")
	hp=t.hp
	remaining=t.hit_chain.left
	check(p.pet_hit(t,4.,1.,p.position) and t.hp<hp,"pet can still land during combo")
	check(t.hit_chain.hits==1 and t.hit_chain.left<=remaining and t.hit_chain.refreshes==0,"pet cannot extend an owner combo")
	# A third party can also interrupt the attacker rather than the receiver.
	pair()
	opener(p)
	place(other,p.position+Vector3.RIGHT*1.28,Vector3.LEFT)
	opener(other)
	step()
	check(p.hit_chain.source==other and t.hit_chain.left<=0. and t.ready_to_act(),"source interrupted releases the defender")
	pair()
	opener(t)
	t.fined(200.)
	step()
	check(not t.alive and p.hit_chain.left<=0. and p.ready_to_act(),"source KO releases the defender")
	pair()
	opener(p)
	t.fined(200.)
	check(not t.alive and t.hit_chain.left<=0.,"KO clears target meter")
	pair()
	opener(p)
	place(t,t.position,Vector3.BACK)
	check(t.hit_chain.source==null and t.hit_chain.left<=0. and t.hit_chain.hits==0 and t.hit_chain.refreshes==0,"pool reuse clears a live combo")

func pressure():
	# Deliberately bypass the attacker's cooldown and stamina and heal the
	# defender. Even unlimited fresh attacks must grant a real escape turn.
	for preset in 3:
		g.combo_preset=preset
		pair()
		opener(p)
		var limit:=ceili(t.hit_chain.budget*60.)+2
		var hits:=1
		var tag:="preset "+str(preset)
		for frame in mini(limit,300):
			if t.hit_chain.left<=0.:break
			if p.sequence==1:
				p.cancel_chain()
				p.hit_cool=0.
				p.stamina=100.
				t.restore(100.)
				p.strike()
			step()
			hits=maxi(hits,t.hit_chain.hits)
		check(hits>=2,tag+" repeated real contacts before timeout")
		check(t.hit_chain.left<=0. and t.hit_chain.escape>0. and t.ready_to_act(),tag+" budget expires even under pressure")
		var before:float=t.hp
		for i in 16:
			if t.hp<before:break
			if p.hitting<=0. or p.sequence==1:
				p.cancel_chain()
				p.hit_cool=0.
				p.stamina=100.
				p.strike()
			step()
		check(t.hp<before and t.hit_chain.left<=0. and t.ready_to_act(),tag+" immediate new contact cannot re-lock")
		t.defend(true)
		check(t.guard,tag+" guard works during escape")
		t.defend(false)
		p.cancel_chain()
		step(30)
		opener(p)
		check(t.hit_chain.left>0. and t.hit_chain.hits==1,tag+" expiry allows a genuinely new chain")
	g.combo_preset=1

func reset_limit():
	# Use a real opening hit and cast. Force cooldown recovery on later
	# casts to stress the limiter independently of ordinary ability costs.
	pair()
	opener(t)
	var first:float=p.hit_chain.left
	t.cancel_chain()
	step(10)
	t.cast(0)
	check(p.hit_chain.refreshes==0,"a cast request alone never refreshes")
	var before:float=p.hp
	for i in 12:
		step()
		if p.hp<before:break
	check(p.hp<before and p.hit_chain.hits==2 and p.hit_chain.refreshes==1,"confirmed Sound Check refills once")
	check(p.hit_chain.left>first-10./60.,"ability restores time on contact")
	step(12)
	var remaining:float=p.hit_chain.left
	t.cds[0]=0.
	t.casting=0.
	t.cast(0)
	before=p.hp
	for i in 26:
		step()
		if p.hp<before:break
	check(p.hp<before and t.stats.casts==2,"second skill genuinely connects")
	check(p.hit_chain.refreshes==1 and p.hit_chain.left<remaining,"repeated skills cannot grant a second refill")
	free_after(p)

func air():
	pair()
	p.jump()
	t.jump()
	step(18)
	opener(p)
	check(t.hit_chain.linked and t.hit_chain.airborne,"air contact links both airborne fighters")
	t.request_dash(Vector3.RIGHT)
	check(t.dodge<=0. and not t.spent_dash,"rejected air dash does not consume the charge")
	step(8)
	check(not t.is_on_floor() and absf(p.position.y-t.position.y)<.5,"air link keeps both bodies at the same height")
	p.evade(Vector3.LEFT)
	step(3)
	check(p.air_dash and not t.hit_chain.linked,"attacker air dash detaches the juggle")
	step(90)
	check(t.hit_chain.left<=0. and t.is_on_floor() and p.is_on_floor(),"both land after release")

func woven_power(hero:int,slot:int):
	# Use the real player queue with the power pressed during the opener.
	# Every hero must be able to reach their own follow-up on default timing.
	g.kind=hero
	g.start()
	g.stage_survey()
	p=g.player
	pair(4)
	p.strike()
	p.cast(slot)
	var first:=-1
	var gap:=false
	for frame in 90:
		step()
		if t.hp<100. and first<0:first=frame
		if first>=0 and t.hit_chain.left<=0.:gap=true
		if p.stats.hits>=2:
			print("WOVEN hero=",hero," contact_gap_frames=",frame-first," unbroken=",not gap," refreshes=",t.hit_chain.refreshes)
			break
	check(p.stats.casts==1 and p.stats.hits>=2,"ability reached the opponent on hero "+str(hero))
	check(not gap and t.hit_chain.refreshes==1 and t.hit_chain.hits==2,"natural ability refresh on hero "+str(hero))
	check(is_equal_approx(t.hit_chain.span,.72),"woven power refills the full Standard window on hero "+str(hero))

func area():
	pair()
	var second=g.actor_pool[2]
	place(second,p.position+Vector3.RIGHT*1.5,Vector3.LEFT)
	# Stand clear of the first melee and keep a guard facing the wave.
	second.defend(true)
	step(16)
	p.jump()
	step(6)
	p.cast(1)
	for i in 45:
		step()
		if t.hp<100. and second.hp<100.:break
	check(t.hp<100. and t.hit_chain.left>0. and t.hit_chain.source==p,"unguarded rival takes the stomp")
	check(second.hp<100. and second.guard and second.hit_chain.left<=0.,"a single wave resolves each defender separately")

func run():
	seed(93426)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	await physics_frame
	defenses()
	interrupted()
	await process_frame
	indirect()
	ownership()
	pressure()
	reset_limit()
	area()
	air()
	for hero in 4:
		woven_power(hero,[1,0,1,0][hero])
		await process_frame
	print("HIT CHAIN CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
