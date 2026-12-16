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

func button(index:int):
	for down in [true,false]:
		var event:=InputEventJoypadButton.new()
		event.button_index=index
		event.pressed=down
		game.survey=false
		game._input(event)
		game.survey=true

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
	command("flight",false)
	check(v.typing and v.typed=="flight" and not v.suit.active,"typing F stays in the editor")
	press(KEY_ENTER)
	check(v.typing and v.error=="Try shield, seek or attack" and not v.suit.active and a.charge==100.,"removed flight prompt cannot bypass meter")
	press(KEY_ESCAPE)
	press(KEY_R)
	check(a.charge==0. and v.suit.active and a.stats.ultimates==1 and a.stats.casts==1,"R spends a full meter once")
	advance(45)
	check(v.visuals.circuits.disc.visible and not v.suit.piloting(),"assembly has its own launch effect")
	press(KEY_R)
	check(v.suit.volleys==3 and is_equal_approx(v.suit.remaining(),12.),"no early recast or time cost")
	advance(45)
	check(v.suit.flying and is_equal_approx(v.suit.remaining(),12.),"twelve usable seconds after assembly")
	check(v.visuals.agents[1].visible and v.visuals.agents[0].visible,"assistants remain visible in flight")
	press(KEY_ESCAPE)
	var stopped:float=v.suit.age
	await physics_frame
	check(game.mode=="pause" and v.suit.age==stopped,"pause holds the suit")
	press(KEY_ESCAPE)
	press(KEY_R)
	press(KEY_X)
	check(a.ult>0. and not v.typing and v.suit.active,"suit blocks terminal")
	check(v.suit.volleys==2 and v.suit.missiles.size()==3 and a.stats.ultimates==1,"R recast sends one volley")
	advance(60)
	check(is_equal_approx(b.hp,82.) and v.suit.missiles.is_empty(),"volley reaches the lab dummy")
	press(KEY_F)
	check(v.hacks.selecting and v.hacks.target==b and v.suit.active,"F still opens Quick Hacks while flying")
	press(KEY_ESCAPE)
	check(not v.hacks.busy() and game.mode=="game" and a.cds[1]==0.,"Escape closes the selector for free")
	press(KEY_K)
	advance(4)
	press(KEY_F)
	press(KEY_3)
	check(v.hacks.effect==3 and a.cds[1]==18. and b.hp==72.,"key 3 commits level two Crash")
	advance(22)
	press(KEY_R)
	check(v.suit.active and v.suit.overhealth==30. and is_equal_approx(v.suit.remaining(),12.),"R works during the hack cooldown")
	for input in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT]:
		fresh()
		button(JOY_BUTTON_RIGHT_SHOULDER)
		check(v.hacks.selecting and not v.suit.active,"RB opens the selector")
		button(JOY_BUTTON_B)
		check(not v.hacks.busy() and a.dodge==0. and a.cds[1]==0.,"B cancels without a dodge")
		button(JOY_BUTTON_RIGHT_SHOULDER)
		button(input)
		var option:int=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT].find(input)+1
		check(v.hacks.effect==option and a.cds[1]==18. and a.stats.casts==1,"D-pad selects hack %d"%option)
	for code in [KEY_1,KEY_2]:
		fresh()
		press(KEY_F)
		press(code)
		check(v.hacks.effect==code-KEY_1+1 and a.cds[1]==18.,"number keys select a hack")
	fresh()
	press(KEY_R)
	advance(92)
	check(a.model.overdrive==v.armor and v.suit.piloting(),"Overdrive armor follows the rig")
	press(KEY_E)
	advance(16)
	check(v.suit.lift.target==b and b.carried_by==a and v.visuals.circuits.tether.visible,"E grabs with a visible link")
	held_blink(KEY_D)
	check(a.cds[0]==0. and v.suit.lift.target==b,"no blink through walls with a passenger")
	game.pitch=.58
	key(KEY_W,true,true)
	game.drive(1./60.)
	advance(29)
	key(KEY_W,false,true)
	game.drive(1./60.)
	advance(12)
	check(a.position.y>3. and b.position.y>2. and a.velocity.length()<.1,"W follows aim with passenger, release hovers")
	button(JOY_BUTTON_X)
	advance(3)
	check(b.carried_by==null and not v.visuals.circuits.tether.visible and v.suit.active,"pad X drops without resetting the lab")
	press(KEY_F)
	press(KEY_3)
	check(v.hacks.effect==3 and a.cds[1]==18. and v.suit.volleys==3,"Crash works in flight without spending volleys")
	advance(30)
	a.gear.active="sky"
	a.gear.use_active()
	check(not a.gear.flight.on,"cannot start cape flight while armored")
	a.gear.active=""
	at=a.position
	held_blink(KEY_D)
	check(a.position.x>at.x+.5 and a.cds[0]>0. and a.ult>0.,"D + Q still blinks after dropping a rival")
	advance(roundi(v.suit.left*60.)+2)
	check(a.model.overdrive==null and not v.suit.active and not v.visuals.circuits.disc.visible,"suit and launch effects retire")
	check(a.ult<=0. and v.suit.overhealth==0. and a.cds[1]>0.,"shutdown leaves the hack cooldown running")
	press(KEY_R)
	check(not v.suit.active and a.stats.ultimates==1,"no second activation without charge")
	fresh()
	command("shi",false)
	press(KEY_ESCAPE)
	v.damage(1,30.)
	fresh()
	check(v.cue.is_empty() and not v.visuals.circuits.disc.visible,"no residual title or dial")
	check(v.hp.min()==25. and not v.typing and v.typed=="" and not v.suit.active and v.suit.missiles.is_empty(),"reset clears all temporary state")
	print("VIBE INPUT CHECKS ",checks," failed ",failed)
	game.queue_free()
	await process_frame
	quit(int(not failed.is_empty()))
