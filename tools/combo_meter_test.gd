extends SceneTree
## Run with --path game --fixed-fps 60 --script ../tools/combo_meter_test.gd.
## Add -- --photos on Metal to inspect the same meter at gameplay scale.
var g
var p
var t
var display
var checks:=0
var errors:=[]
func _initialize():call_deferred("run")

func check(ok:bool,description:String):
	checks+=1
	if not ok:
		errors.append(description)
		push_error(description)

func capture(name:String):
	if "--photos" not in OS.get_cmdline_user_args():return
	g.update_hud()
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var path:=ProjectSettings.globalize_path("res://../previews/combo-meter/")
	DirAccess.make_dir_recursive_absolute(path)
	check(root.get_texture().get_image().save_jpg(path+name+".jpg",.96)==OK,"capture "+name)

func visible_meter(label:String):
	check(display.combo_count==1 and display.combo_targets[0]==t,label+" owns one meter")
	check(display.visible,label+" readout")
	var spot:Vector2=display.combo_spots[0]
	check(display.get_viewport_rect().grow_individual(-94.,-21.,-94.,-21.).has_point(spot),label+" on screen")

func run():
	seed(345123)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.kind=0
	g.start(false,false,true)
	p=g.player
	t=g.fighters[1]
	display=g.fx.action_fx.readout
	g.fx.set_physics_process(false)
	g.fx.action_fx.set_physics_process(false)
	g.fx.afterimages.set_physics_process(false)
	g.combo_practice.input(g,KEY_T,-1)
	await physics_frame
	g.survey_step(12)
	check(display.combo_count==0,"no idle meter")
	p.strike()
	g.survey_step(15)
	visible_meter("jab")
	await capture("jab")
	g.survey_step(22)
	visible_meter("cross")
	check(t.hit_chain.hits==2,"both hits counted")
	await capture("cross")
	t.take(p,5.,0.,false,null,t.CHAIN.POWER)
	g.survey_step(4)
	visible_meter("extension")
	check(t.hit_chain.flash>0.,"reset flash")
	await capture("reset")
	g.first_person=true
	g.survey_step(3)
	visible_meter("first person")
	await capture("first-person")
	g.first_person=false
	g.survey_step(maxi(1,floori(t.hit_chain.left*60.)-4))
	visible_meter("low time")
	await capture("expires")
	g.survey_step(6)
	check(display.combo_count==0,"expires immediately")
	g.combo_practice.input(g,KEY_P,-1)
	g.survey_step(12)
	p.jump()
	t.jump()
	g.survey_step(11)
	p.strike()
	g.survey_step(15)
	visible_meter("air")
	check(t.hit_chain.airborne,"air label")
	await capture("air")
	var start:Vector3=t.position
	t.position=g.cam.position+g.cam.global_basis.z*4.
	display.advance(g.fx.action_fx,0.)
	check(display.combo_count==0,"behind camera")
	t.position=start+g.cam.global_basis.x*30.
	display.advance(g.fx.action_fx,0.)
	check(display.combo_count==0,"off screen")
	t.position=start
	var wall:=StaticBody3D.new()
	var shape:=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(5.,6.,.1)
	wall.add_child(shape)
	g.add_child(wall)
	wall.position=g.cam.position.lerp(t.position+Vector3.UP,.5)
	await physics_frame
	display.advance(g.fx.action_fx,0.)
	check(display.combo_count==0,"solid cover")
	wall.queue_free()
	await physics_frame
	display.advance(g.fx.action_fx,0.)
	visible_meter("back in view")
	g.combo_practice.input(g,KEY_P,-1)
	check(display.combo_count==0,"practice reset")
	g.survey_step(4)
	p.take(t,4.,0.,false,null,p.CHAIN.MELEE)
	display.advance(g.fx.action_fx,0.)
	check(p.hit_chain.left>0. and display.combo_count==0,"rival attack doesn't create a player-owned meter")
	g.combo_practice.input(g,KEY_B,-1)
	p.strike()
	g.survey_step(16)
	check(t.guard and t.hp<100. and display.combo_count==0,"guard chip has no combo meter")
	g.combo_practice.input(g,KEY_B,-1)
	p.strike()
	g.survey_step(16)
	check(t.hp==100. and display.combo_count==0,"dodge has no combo meter")
	g.start()
	g.stage_survey()
	p=g.player
	t=g.fighters[4]
	var second=g.fighters[5]
	for a in g.fighters:
		if a!=p and a!=t and a!=second:a.spawn_delay=99.
	t.position=p.position+Vector3(.05,0.,-2.)
	second.position=t.position+Vector3(.5,0.,-.6)
	for a in [t,second]:
		a.spawn_delay=0.
		a.facing=Vector3.BACK
		a.rotation.y=PI
	g.pitch=-.13
	g.survey_step(6)
	for a in [t,second]:a.take(p,8.,0.,false,null,t.CHAIN.MELEE)
	p.aim_target=second
	g.survey_step(2)
	check(display.combo_count==1 and display.combo_targets[0]==second,"keep the focused rival when badges would overlap")
	second.position+=Vector3.RIGHT*2.3
	g.survey_step(3)
	check(display.combo_count==2,"separate targets have separate meters")
	await capture("group")
	t.take(p,250.,0.,false,null,t.CHAIN.MELEE)
	display.advance(g.fx.action_fx,0.)
	check(display.combo_count==1 and display.combo_targets[0]==second,"remove only the eliminated target")
	g.queue_free()
	await process_frame
	print("COMBO METER CHECKS ",checks," failed ",errors)
	quit(0 if not errors else 1)
