extends SceneTree
## Smoke and behavior test for the two-fighter practice mode. Run from the
## game project with --fixed-fps 60 --script ../tools/combo_practice_test.gd
## Optional -- --photos DIR saves representative full-size Metal frames.
var g
var checks:=0
var errors:Array[String]=[]
var photos:=""
func _initialize():call_deferred("run")
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		errors.append(msg)
		push_error(msg)
func shot(label:String):
	if photos.is_empty():return
	g.update_hud()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	var img=root.get_texture().get_image()
	check(img.save_png(photos.path_join(label+".png"))==OK,"save "+label)
func press(code:int,pad:=false,down:=true):
	var e
	if pad:
		e=InputEventJoypadButton.new()
		e.button_index=code
	else:
		e=InputEventKey.new()
		e.physical_keycode=code
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true
func click(down:=true):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	g.survey=false
	g._input(e)
	g.survey=true
func step(n:=1):
	g.survey_step(n)
func run():
	var args:=OS.get_cmdline_user_args()
	var index:=args.find("--photos")
	if index>=0 and args.size()>index+1:
		photos=args[index+1]
		DirAccess.make_dir_recursive_absolute(photos)
	seed(3754)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	await physics_frame
	await shot("roster")
	press(KEY_C)
	step(15)
	var lab=g.combo_practice
	var p=g.player
	var t=g.fighters[1]
	check(g.mode=="game" and lab!=null and g.fighters.size()==2,"lab from roster")
	check(g.combo_preset==1 and lab.response==0 and lab.distant,"Dylan J opens in standard counter setup")
	check(g.grapple_mark==t and p.is_on_floor() and t.is_on_floor(),"ready for grapple")
	check(g.pickups.is_empty() and g.echoes.is_empty(),"clear arena")
	await shot("ready")
	press(KEY_Q)
	step(2)
	press(KEY_Q,false,false)
	check(p.duel.active,"Q tap targets the partner")
	for _frame in 60:
		if p.position.distance_to(t.position)<4.:break
		step()
	click()
	click(false)
	for _frame in 60:
		if t.stats.taken>0.:break
		step()
	check(t.stats.taken>0. and t.hit_chain.left>0.,"buffered punch opens combo")
	await shot("jab")
	press(KEY_F)
	for _frame in 48:
		if t.duel.launched>0.:break
		step()
	check(t.duel.launched>0. and p.duel.pursuit>0.,"uppercut after punch")
	press(KEY_SPACE)
	step(16)
	click()
	click(false)
	step(16)
	check(p.position.y>.3 and t.position.y>.3,"aerial chase")
	check(lab.best>=3 and t.hit_chain.linked and t.hit_chain.refreshes==1,"connected air hit after ability reset")
	await shot("chase")
	press(KEY_P)
	step(12)
	check(lab.scores[1]>=3,"high score survives manual reset")
	check(g.fighters[0]==p and g.fighters[1]==t and p.hp==100. and t.hp==100. and t.hit_chain.left<=0. and not p.duel.active and p.cds[1]<=0.,"reset clears action and reuses pair")
	press(KEY_T)
	step(12)
	check(p.position.distance_to(t.position)<1.7,"close range")
	check(lab.scores==[0,0,0],"independent range scores")
	var trial:int=lab.trial
	for preset in [2,0,1]:
		press(KEY_C)
		step(12)
		check(g.combo_preset==preset and lab.trial==trial+1,"switch timing "+str(preset))
		trial=lab.trial
		click()
		click(false)
		step(15)
		check(t.hit_chain.left>0. and absf(t.hit_chain.span-t.hit_chain.WINDOW[preset])<.001,"actual timer "+str(preset))
		check(not lab.replied and t.hitting<=0.,"no immediate retaliation")
		step(116)
		check(lab.replied and p.stats.taken>0.,"counter after expiry "+str(preset))
		print("LAB timing=",preset," max_hits=",lab.best," reply damage=",p.stats.taken)
	check(lab.scores.count(0)==0,"store confirmed hits for all timings")
	await shot("results")
	var saved:Array=lab.scores.duplicate()
	press(KEY_P)
	step(12)
	check(lab.scores==saved,"retries preserve timing records")
	press(KEY_B)
	step(16)
	check(lab.scores==[0,0,0],"separate block trial")
	check(t.guard and t.guard_age>.21,"guard raised")
	click()
	click(false)
	step(18)
	check(t.stats.taken<5. and t.hit_chain.left<=0.,"blocked opener")
	await shot("guard")
	press(JOY_BUTTON_DPAD_DOWN,true)
	step(13)
	click()
	click(false)
	step(18)
	check(t.hp==100. and t.dodge>0. and t.hit_chain.left<=0.,"evade opener")
	press(KEY_B)
	step(13)
	click()
	click(false)
	step(115)
	check(t.hp<100. and p.hp==100. and not lab.replied,"passive partner")
	t.fined(140.)
	step(168)
	check(t.active() and t.hp==100. and g.eliminations.is_empty() and g.pickups.is_empty(),"KO restart")
	press(JOY_BUTTON_DPAD_RIGHT,true)
	step(12)
	check(lab.distant and g.grapple_mark==t,"far gamepad reset")
	press(KEY_B)
	check(lab.scores[1]>=3,"original setup restores its previous result")
	press(JOY_BUTTON_DPAD_UP,true)
	step(12)
	press(JOY_BUTTON_X,true)
	step(12)
	await shot("controller")
	press(KEY_ESCAPE)
	check(g.mode=="pause","pause lab")
	press(KEY_M)
	check(g.mode=="menu" and not g.combo_practice and g.combo_preset==1,"return to default")
	for i in [1,2,3,0]:
		g.select_hero(i)
		if i==1:g.command("combo_lab")
		else:press(JOY_BUTTON_DPAD_UP,true)
		await physics_frame
		step(15)
		check(g.fighters.size()==2 and g.player.kind==i and g.fighters[1].kind==(i+1)%4,"actor select "+str(i))
		check(g.player.is_on_floor() and g.fighters[1].is_on_floor() and g.sees(g.player,g.fighters[1]),"valid positions "+str(i))
		if i==0:check(g.grapple_mark==g.fighters[1],"new layout grapple")
		else:
			click()
			click(false)
			step(18)
			check(g.fighters[1].hp<100.,"melee from starting position "+str(i))
		if i==1:
			press(KEY_P)
			step(12)
			press(KEY_F)
			step(3)
			check(g.echoes.size()==1,"Iggy decoy")
			press(KEY_P)
			step(12)
			check(g.echoes.is_empty() and not g.echo_pool[0].visible,"decoy cleared")
		press(KEY_ESCAPE)
		press(KEY_M)
		await process_frame
	press(KEY_P)
	check(g.swing_practice!=null and not g.combo_practice,"other practice unaffected")
	press(KEY_ESCAPE)
	press(KEY_M)
	g.start()
	g.finish_intro()
	step(12)
	check(not g.combo_practice and not g.swing_practice and not g.pickups.is_empty() and g.fighters.size()==24 and g.radius<300.,"match unaffected")
	print("COMBO LAB CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
