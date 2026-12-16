extends SceneTree
## Input and interaction checks through the live roster, lab and fighter.
var game
var a
var v
var b
var failed:=[]
var checks:=0

func _initialize():call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed.append(label)
		push_error(label)

func key(code:int,down:=true,physical:=false):
	var e:=InputEventKey.new()
	e.pressed=down
	e.physical_keycode=code
	e.keycode=code
	if code>=KEY_A and code<=KEY_Z:e.unicode=code+32
	game.survey=false
	if physical:
		Input.parse_input_event(e)
		Input.flush_buffered_events()
	else:game._input(e)
	game.survey=true

func press(code:int):
	key(code)
	key(code,false)

func held_blink(direction:int):
	key(direction,true,true)
	press(KEY_Q)
	key(direction,false,true)

func command(value:String,send:=true):
	press(KEY_X)
	for ch in value.to_upper():press(ch.unicode_at(0))
	if send:press(KEY_ENTER)

func advance(n:int):
	game.survey_step(n)
	game.update_hud()

func fresh():
	press(KEY_P)
	advance(4)

func run():
	seed(3493)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.fx.silenced=true
	game.survey=true
	await physics_frame
	press(KEY_4)
	press(KEY_C)
	a=game.player
	b=game.fighters[1]
	v=a.vibe
	game.combo_practice.response=3
	advance(6)
	check(a.kind==3 and v.hp==[25.,25.] and a.charge==100.,"lab starts fully charged")
	v.damage(0,8.)
	v.damage(1,4.)
	advance(60)
	check(is_equal_approx(v.hp[0],19.5) and is_equal_approx(v.hp[1],23.5),"both agents recover 2.5 HP per second")
	advance(136)
	check(v.hp==[25.,25.],"agent healing capped at full")
	fresh()
	var at:Vector3=a.position
	held_blink(KEY_W)
	check(a.position.z<at.z-.5 and a.cds[0]>0.,"W + Q travels forward from the lab spawn")
	fresh()
	at=a.position
	command("shi",false)
	advance(31*60)
	check(v.typing and v.typed=="shi" and v.error=="","half-written prompt survives 31 seconds of live play")
	for code in [KEY_E,KEY_L,KEY_P,KEY_ENTER]:press(code)
	check(v.typing and v.error!="" and v.shield==0.,"mistake can be corrected without activating a shield")
	press(KEY_BACKSPACE)
	press(KEY_D)
	check(v.typed=="shield","physical keystrokes")
	advance(16)
	check(a.position.distance_to(at)<.055 and not a.want_run,"terminal anchors Dylan")
	press(KEY_ENTER)
	check(v.cue=="shield","command enters the correct animation")
	check(not v.typing and v.shield==12.,"shield starts with 12 seconds")
	# Three independent commands can run together without advancing a frame.
	command("attack")
	check(not v.typing and v.cue=="attack" and not v.available(1),"attack starts immediately after shield")
	command("seek")
	check(not v.typing and v.cue=="seek" and v.free_agents()==0 and v.shield==12.,"seek starts immediately after attack")
	command("seek")
	check(v.typing and v.error=="Delivery in progress" and v.typed=="seek","duplicate courier stays in the editor")
	for code in [KEY_A,KEY_T,KEY_T,KEY_A,KEY_C,KEY_K,KEY_ENTER]:press(code)
	check(v.typing and v.error=="Codex unavailable" and v.typed=="attack","correction replaces rejected text and cannot stack attacks")
	advance(215)
	check(v.typing and v.typed=="attack" and v.available(1),"prompt remains open as Codex returns")
	press(KEY_ENTER)
	check(not v.typing and not v.available(1),"resubmission checks current availability")
	a.take(b,95.,22.,true,null,a.CHAIN.FINISH)
	check(a.hp==100. and a.shove==Vector3.ZERO and a.stun==0. and v.shield==0.,"one full block")
	a.take(b,10.,0.,true)
	check(a.hp<100.,"second hit hurts")
	fresh()
	command("shield")
	advance(60)
	command("shield")
	check(v.typing and v.error=="Shield already active" and is_equal_approx(v.shield,11.),"repeating shield cannot stack or refresh it")
	press(KEY_ESCAPE)
	advance(658)
	check(v.shield>0. and v.shield<.05,"unspent shield remains active just before 12 seconds")
	advance(4)
	a.take(b,10.,0.,true)
	check(v.shield==0. and a.hp<100.,"expired shield leaves the next hit unprotected")
	fresh()
	command("attack",false)
	check(v.typed=="attack" and game.combo_preset==1 and not game.combo_practice.distant,"C and T stay inside terminal")
	a.take(b,1.,0.)
	check(not v.typing and v.typed=="" and v.available(1),"damage cancels an unfinished prompt")
	command("attack")
	check(not v.available(1) and v.available(0),"only assigned agent is busy")
	advance(25)
	check(is_equal_approx(b.hp,93.) and not v.available(1),"one nearby contact before the second strike")
	advance(195)
	check(is_equal_approx(b.hp,58.) and b.hit_chain.left<=0. and v.available(1),"six seven-damage contacts with no chain")
	fresh()
	command("attack")
	advance(25)
	v.damage(1,25.)
	advance(210)
	check(is_equal_approx(b.hp,93.) and v.hp[1]==0.,"Codex knockout stops the remaining strikes")
	fresh()
	b.position=a.position+Vector3.RIGHT*66.
	command("attack")
	check(v.typing and v.available(1) and "65" in v.error,"no enemy within 65 m leaves the prompt editable")
	press(KEY_ESCAPE)
	check(game.mode=="game" and not v.typing,"Escape cancels before pause")
	fresh()
	var box=game.pickups[0]
	var spawn:Vector3=box.at
	box.at=a.position+Vector3.RIGHT*91.
	command("seek")
	check(v.typing and v.available(0) and "90" in v.error,"no loot within 90 m leaves the prompt editable")
	box.at=spawn
	press(KEY_ENTER)
	check(not v.typing and not v.available(0),"courier departs on resubmission")
	for i in 20:
		if box.get("moving",false):break
		game.survey_step(1)
	check(box.get("moving",false) and not game.available(a,box,false),"pickup unavailable in transit")
	var transit:Vector3=box.node.position
	advance(68)
	check(box.get("moving",false) and box.node.position.distance_to(transit)>1.,"nearby loot stays in transit for at least 1.15 s")
	advance(20)
	check(game.nearby(a)==box and box.at.distance_to(a.position)<1.6 and v.available(0),"same item delivered to feet")
	press(KEY_E)
	check(box.used and a.gear.heals.get("protein")==1 and game.pickups.size()==1,"E collects original quantity once")
	fresh()
	# A chapter upgrade has a different model and claim path than a heal.
	game.pickups[0].used=true
	var chapter=game.place_pickup(a.position+Vector3(1.4,0.,-24.),"key",1)
	command("seek")
	advance(80)
	check(chapter.moving and chapter.loose and chapter.node.position.y>1.5 and chapter.node.emblem.visible,"lift the actual chapter emblem")
	check(v.visuals.circuits.cargo.visible and not game.available(a,chapter,false),"highlight airborne loot without allowing early claims")
	advance(86)
	check(not chapter.moving and not v.visuals.circuits.cargo.visible and game.nearby(a)==chapter,"clear flight effect and land the same upgrade")
	press(KEY_E)
	check(game.mode=="upgrade" and game.upgrade_box==chapter,"claim delivered chapter with E")
	game.choose(0)
	check(chapter.used and a.levels==[2,1,1] and game.mode=="game","delivered chapter can be applied once")
	fresh()
	box=game.pickups[0]
	var prior:Vector3=box.at
	command("seek")
	advance(36)
	check(box.get("moving",false) and box.node.position!=prior,"Claude is carrying the item before knockout")
	v.damage(0,25.)
	check(box.node.position==prior and box.at==prior and not box.used and game.available(a,box,false),"KO releases carried loot")
	press(KEY_Q)
	check(a.cds[0]==0. and not v.available(0),"Claude offline")
	v.damage(1,30.)
	a.strike()
	check(a.attack_shape=="arc" and a.attack_range<2. and a.model.vibe_smack,"fallback laptop swing")
	advance(296)
	check(v.hp==[0.,0.],"not yet rebooted")
	advance(14)
	check(v.hp==[25.,25.],"agents reboot after five seconds")
	fresh()
	# Test against a rival's real attack footprint, including a deliberate
	# swing at a symbol that misses Dylan himself.
	b.position=a.position+Vector3(-1.25,0.,-1.56)
	b.facing=Vector3.BACK
	b.begin_beat(1)
	b.attack_dir=Vector3.BACK
	b.smack()
	check(v.hp[0]<25. and v.hp[1]==25. and a.hp==100.,"a line strike can pick off just Claude")
	fresh()
	b.position=a.position+Vector3.RIGHT*3.
	a.facing=Vector3.FORWARD
	a.strike()
	check(a.aim_target==b and a.attack_dir.dot(Vector3.RIGHT)>.99,"auto-target a visible opponent off axis")
	advance(17)
	check(b.hp<100.,"auto-aim contact")
	fresh()
	b.position=a.position+Vector3.FORWARD*4.
	press(KEY_F)
	advance(32)
	check(v.p.target==b and a.service and b.service==a.service,"F captures one rival")
	var d=a.service.duel
	check(d.kind==0 and d.human_side==0 and d.score==[1,0],"first lab duel starts with a one-letter advantage")
	press(KEY_ESCAPE)
	var stopped:float=d.age
	await physics_frame
	check(game.mode=="pause" and d.age==stopped,"solo pause holds the duel")
	press(KEY_ESCAPE)
	press(KEY_R)
	press(KEY_P)
	check(a.ult==0. and a.service and a.service.duel==d,"duel blocks abilities and lab commands")
	advance(80)
	for letter in d.words[0].substr(d.score[0]):press(letter.unicode_at(0))
	check(d.winner==0,"type through live game input")
	advance(48)
	check(b.hp==50. and a.hp==100. and b.hacked>4.8 and not a.service and a.cds[1]>44.,"victory, cube release and cooldown")
	advance(301)
	check(b.hacked==0. and b.hp==50.,"penalty fades without a second tick")
	press(KEY_K)
	advance(4)
	press(KEY_F)
	advance(40)
	d=a.service.duel
	check(d.kind==1 and d.level==2 and is_equal_approx(d.sizes[0],.30),"lab alternates to upgraded paddle")
	key(KEY_S)
	advance(64)
	key(KEY_S,false)
	check(d.paddles[0]>.5,"live paddle controls")
	d.forfeit(0)
	advance(48)
	check(a.hp==50. and a.hacked>4.9 and b.hp==100.,"Dylan can be hacked too")
	press(KEY_X)
	check(v.typing,"hacked display leaves control intact")
	press(KEY_ESCAPE)
	fresh()
	b.position=a.position+Vector3.FORWARD*5.
	press(KEY_R)
	check(a.ult>7.9 and v.p.target==null and v.p.sub_hp==[12.,12.,12.,12.],"R spawns four jobs")
	at=a.position
	a.walk=Vector3.RIGHT
	advance(46)
	check(a.position.distance_to(at)>2. and a.ult>7. and b.hp<100.,"chair steers while jobs run")
	check(a.model.position.y>.23 and absf(a.position.y-at.y)<.05,"throne lifts but collider stays on pavement")
	check(v.visuals.circuits.jets[0].visible and v.visuals.circuits.diadem.visible,"throne engines and crown engage")
	a.jump()
	check(a.velocity.y<.05,"seat does not gain jump altitude")
	a.gear.active="sky"
	a.gear.use_active()
	check(not a.gear.flight.on,"cannot start cape flight from throne")
	a.gear.active=""
	at=a.position
	held_blink(KEY_D)
	check(a.position.x>at.x+.5 and a.cds[0]>0. and a.ult>0.,"D + Q blinks the chair to the right")
	check(v.cue=="blink" and a.model.vibe_chair,"blink keeps chair presentation")
	v.damage(4,13.)
	advance(15)
	check(v.p.sub_hp[2]==0.,"destroyed subprocess stays down")
	press(KEY_ESCAPE)
	var left:float=a.ult
	await physics_frame
	await physics_frame
	check(game.mode=="pause" and a.ult==left,"pause holds all jobs")
	press(KEY_ESCAPE)
	a.walk=Vector3.ZERO
	advance(430)
	check(is_zero_approx(a.model.position.y) and not v.visuals.circuits.diadem.visible and not v.visuals.circuits.jets[1].visible,"touchdown hides engines and crown")
	check(not a.model.vibe_chair and is_zero_approx(a.model.rotation.y) and not v.visuals.glow.visible,"chair swivel and light retire")
	check(a.ult<=0. and v.p.sub_hp.max()==0. and v.available(1),"end of shift releases agents")
	fresh()
	command("shi",false)
	press(KEY_ESCAPE)
	v.damage(1,30.)
	fresh()
	check(v.cue.is_empty() and not v.visuals.circuits.disc.visible,"no residual title or dial")
	check(v.hp.min()==25. and not v.typing and v.typed=="" and v.p.target==null,"reset clears all temporary state")
	print("VIBE INPUT CHECKS ",checks," failed ",failed)
	game.queue_free()
	await process_frame
	quit(int(not failed.is_empty()))
