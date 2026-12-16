extends SceneTree
## Score a controlled three-way encounter using the live hit and loot paths.
var g
var errors=[]
var checks=0
func check(value,why):
	checks+=1
	if not value:
		push_error(why)
		errors.append(why)
func _initialize():call_deferred("run")
func run():
	seed(390301)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.kind=1
	g.start()
	g.finish_intro()
	var p=g.player
	var b=g.fighters[1]
	var c=g.fighters[2]
	await physics_frame
	var site=g.crates[0]
	p.position=site.at
	g.collect(p,site)
	g.collect(p,site)
	g.choose(0)
	check(p.stats.chests==1 and p.stats.upgrades==1,"one chest opened and one upgrade spent")
	g.elapsed=5.
	p.fined(11.)
	p.restore(24.)
	check(p.stats.taken==11. and p.stats.healing==11.,"healing excludes overheal")
	p.cast(0)
	check(p.stats.casts==1,"successful cast")
	p.cast(0)
	check(p.stats.casts==1,"cooldown cannot double count")
	p.casting=0.
	p.position=g.lobby
	p.facing=Vector3.FORWARD
	b.position=p.position+p.facing*6.
	g.yaw=0.
	g.camera_step(0.)
	p.charge=100.
	p.cast(2)
	check(p.stats.casts==2 and p.stats.ultimates==1,"ultimate counted once")
	p.clear_twister()
	p.casting=0.
	p.ult=0.
	p.dodge=.1
	p.take(b,19.,0.)
	p.take(b,19.,0.)
	check(p.stats.dodges==1 and p.stats.taken==11.,"one dodge for two incoming hits")
	p.dodge=0.
	p.facing=(b.position-p.position).normalized()
	p.defend(true)
	p.take(b,20.,0.)
	check(p.stats.parries==1 and b.stats.damage==0.,"perfect parry")
	p.defend(false)
	for i in range(3,g.ROSTER):g.fighters[i].die(null)
	g.elapsed=7.
	c.take(b,10.,0.,true)
	g.elapsed=8.
	c.take(p,500.,0.,true)
	check(b.stats.assists==1 and p.stats.kills==1,"recent contribution assists")
	check(c.stats.taken==100. and is_equal_approx(p.stats.damage+b.stats.damage,100.),"overkill excluded")
	check(g.crates.size()==g.layout.caches.size(),"no duplicate sealed chests")
	check(g.pickups.any(func(box):return box.loose and box.revealed),"visible loose drops")
	g.elapsed=11.
	b.take(p,900.,0.,true)
	g.tick(1./60.)
	check(g.won and g.podium.visible and g.podium.rows.size()==3,"winner triggers ceremony")
	check(g.podium.rows[1].actor==b and g.podium.rows[2].actor==c,"finishing order")
	check(p.stats.hits==2 and p.stats.kills==2 and p.stats.survived>11. and c.stats.survived==8.,"damage ledger and survival times")
	g.start()
	check(not g.podium.visible and g.eliminations.is_empty(),"retry clears standings")
	for a in g.fighters:check(a.stats.damage==0. and a.stats.kills==0 and a.contributors.is_empty(),"clean pooled stats")
	print("STANDINGS CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
