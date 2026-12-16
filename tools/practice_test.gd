extends SceneTree
## Enter practice through the roster on both inputs. Re-enter after an
## interruption, then verify an ordinary four-character round is unaffected.
var g
var errors:=[]
var checks:=0
var capture:=false

func _initialize():call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func press(code,down:=true,pad:=false):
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

func view(label:String):
	if not capture:return
	g.update_hud()
	await RenderingServer.frame_post_draw
	var dir:=OS.get_cmdline_user_args()[1]
	g.get_viewport().get_texture().get_image().save_jpg(dir+"/"+label+".jpg",.95)

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	capture="--capture" in OS.get_cmdline_user_args()
	await physics_frame
	await view("roster")
	for i in 6:
		var pad:bool=i%2==1
		var shortcut:int=JOY_BUTTON_X if pad else KEY_P
		press(shortcut,true,pad)
		var p=g.player
		check(g.mode=="game" and g.swing_practice!=null and g.fighters.size()==2,"roster starts practice")
		var partner=g.fighters[1]
		g.survey_step(10)
		var at:Vector3=p.position
		print("PRACTICE ",i," start ",at," dummy ",partner.position)
		check(p.is_on_floor() and p.position.y>12. and p.kind==0,"Chapman Grand roof "+str(i))
		g.update_hud()
		check(g.hud.data.launch_hint,"roof instructions")
		check(partner.is_on_floor() and partner.position.y<.24 and partner.next_think>50.,"street target "+str(i))
		if i==0:await view("roof")
		press(KEY_SPACE)
		p.walk=p.facing
		g.survey_step(22)
		g.update_hud()
		check(not g.hud.data.launch_hint,"hint clears after jumping")
		press(KEY_Q)
		for step in 28:
			g.yaw+=.022
			g.pitch=.02
			g.survey_step(1)
			if p.web.caught and p.swing>0.:break
		if i==0:check(p.swing>0. and p.web.caught,"roof departure finds a usable web")
		press(shortcut,true,pad)
		g.survey_step(12)
		check(p.swing==0. and g.web_buttons==0 and p.position.distance_to(at)<.15,"clean roof reset")
		check(not p.web.caught and p.web.tension==0. and p.web.slack==0.,"fresh web solver")
		check(not p.duel.active and p.webs==1 and not p.web_chain and p.cds[0]==0.,"fresh ability state")
		check(g.time==g.LENGTH[0] and g.elapsed>0.,"clock suspended during practice")
		if i==0:
			partner.fined(130.)
			g.survey_step(163)
			check(partner.active() and partner.hp==100. and g.pickups.is_empty(),"target returns without loot")
			g.survey_step(100)
			check(g.mode=="game" and partner.stats.casts==0,"passive partner")
		press(KEY_ESCAPE)
		press(KEY_M)
		check(g.mode=="menu" and g.swing_practice==null,"exit via pause")
		g.select_hero(2)
		press(shortcut,true,pad)
		check(g.mode=="menu" and g.player==null,"Dylan only")
		g.select_hero(0)
	g.start()
	g.stage_survey()
	check(g.swing_practice==null and g.fighters.size()==g.ROSTER and g.time<g.LENGTH[0],"ordinary solo restored")
	print("PRACTICE CHECKS ",checks," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
