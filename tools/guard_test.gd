extends SceneTree
## Guard impact, break, recovery and successful ultimate presentation.
var failures:=[]
var checks:=0
var game

func expect(ok,why:String):
	checks+=1
	if not ok:failures.append(why)

func _initialize():call_deferred("run")

func run():
	seed(8821)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	for kind in 4:
		game.kind=kind
		game.start()
		game.stage_survey()
		var p=game.player
		var foe=game.fighters[4]
		foe.spawn_delay=0.
		foe.position=p.position+Vector3.FORWARD*2.
		p.facing=Vector3.FORWARD
		p.defend(true)
		game.survey_step(5)
		var shield=p.shield
		expect(p.guard and shield.visible and shield.fade==1. and shield.crack==0.,"full shield")
		p.take(foe,15.,2.)
		expect(p.hp==100. and p.stamina==100. and shield.crack==0.,"parry costs no shield")
		game.survey_step(65)
		p.take(foe,15.,5.)
		p.defend(true)
		expect(p.guard and p.stun<=0. and p.stamina<100. and p.hp>96.,"block absorbs hit")
		game.survey_step(3)
		var first=shield.crack
		expect(first>.1 and first<.3 and shield.flash>0.,"first cracks")
		p.take(foe,20.,0.)
		game.survey_step(1)
		expect(shield.crack>first and is_equal_approx(shield.crack,1.-p.stamina/p.gear.max_hp()),"cracks track stamina")
		p.defend(false)
		game.survey_step(3)
		expect(shield.visible and shield.fade<1. and shield.shatter==0.,"release fades instead of breaking")
		game.survey_step(10)
		expect(not shield.visible,"release completes")
		p.defend(true)
		game.survey_step(18)
		foe.position=p.position+Vector3.FORWARD*2.
		p.take(foe,50.,4.)
		expect(p.stamina==0. and not p.guard and p.stun>1. and shield.shatter>0.,"stamina depletion breaks guard")
		game.survey_step(8)
		expect(shield.visible and shield.material_override.get_shader_parameter("breaking")>0.,"shatter animation")
		p.defend(true)
		expect(not p.guard,"cannot block during guard break stun")
		game.survey_step(18)
		expect(not shield.visible,"shatter fades out")
		game.survey_step(50)
		p.defend(true)
		game.survey_step(4)
		expect(shield.visible and shield.crack>0. and shield.crack<1.,"partial regeneration")
		p.defend(false)
		game.survey_step(220)
		p.defend(true)
		game.survey_step(5)
		expect(shield.visible and shield.crack==0.,"cracks healed")
		p.defend(false)
		p.charge=99.
		p.cast(2)
		game.update_hud()
		expect(not game.hud.cut_in.visible and game.hud.radar.visible,"rejected ultimate")
		p.charge=100.
		p.cast(2)
		game.survey_step(14)
		game.update_hud()
		if kind==3:
			expect(not game.hud.cut_in.visible and game.hud.radar.visible and game.hud.vibe_titles.visible,"live suit-up keeps radar in view")
			expect(p.vibe.suit.active and p.model.overdrive==p.vibe.armor,"armor takes over the hero pose")
		else:
			expect(game.hud.cut_in.visible and game.hud.cut_in.hero==kind and not game.hud.radar.visible,"hero mask and hidden radar")
		game.survey_step(47)
		game.update_hud()
		expect(not game.hud.cut_in.visible and game.hud.radar.visible and p.ult>0.,"radar returns after one second")
	game.menu()
	print("GUARD CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
