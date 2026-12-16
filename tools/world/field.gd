extends SceneTree
## Free-roam input, rotation, camera, pause, storm and safe restart smoke tests.
## Drive inputs through the game's physical event path, including keyboard state.
var g
var faults:=[]
var checks:=0
var out:=""
func _initialize():call_deferred("run")
func require_it(ok:bool,label:String):
	checks+=1
	if not ok:
		faults.append(label)
		push_error(label)
func key(code:int,pressed:=true):
	var e:=InputEventKey.new()
	e.pressed=pressed
	e.physical_keycode=code
	e.keycode=code
	g._input(e)
func shoot(id:String):
	if DisplayServer.get_name()=="headless":return
	for i in 2:await process_frame
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_jpg(out+id+".jpg",.96)
func run():
	seed(345123)
	out=ProjectSettings.globalize_path("res://../previews/world/play/")
	DirAccess.make_dir_recursive_absolute(out)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.fx.music.stop()
	g.fx.silenced=false
	await process_frame
	for hero in 4:
		key(KEY_1+hero)
		key(KEY_V)
		require_it(g.exploring and g.first_person and g.mode=="game" and not g.hud.visible,"V did not enter exploration")
		var p=g.player
		require_it(p.kind==hero and g.fighters.size()==1,"Choice or field compromised")
		var from:Vector3=p.position
		var w:=InputEventKey.new()
		w.pressed=true
		w.physical_keycode=KEY_W
		w.keycode=KEY_W
		Input.parse_input_event(w)
		Input.flush_buffered_events()
		await process_frame
		for n in 100:g.tick(1./60.)
		w.pressed=false
		Input.parse_input_event(w)
		Input.flush_buffered_events()
		await process_frame
		var distance:=from.distance_to(p.position)
		require_it(distance>3.,"Movement in free walk")
		require_it(g.cam.position.distance_to(p.position+Vector3.UP*1.61)<.189 and not p.model.visible,"First person eye placement")
		var t:float=g.time
		for n in 40:g.tick(1./60.)
		require_it(g.time==t and g.radius>500. and not g.fx.wall.visible and not g.fx.sheets.visible,"Storm or timer advancing")
		if not hero:await shoot("quadrangle")
		key(KEY_V)
		require_it(p.model.visible and not g.first_person,"Restore hero")
		if not hero:await shoot("third")
		key(KEY_V)
		key(KEY_L)
		require_it(g.tour.dusk,"Dusk")
		if not hero:await shoot("amber")
		key(KEY_L)
		var site=g.campus.rooms.sites[["hell","grand","library","dodge"][hero]]
		p.position=site.frame*site.rooms[0].at+Vector3.UP*.04
		p.velocity=Vector3.ZERO
		var aim:Vector3=site.frame*site.rooms[0].look-p.position-Vector3.UP*1.6
		g.yaw=atan2(-aim.x,-aim.z)
		g.pitch=asin(aim.normalized().y)
		for n in 70:g.tick(1./60.)
		require_it(g.room_tone.speaker and g.room_tone.speaker.playing,"No ambient audio at "+site.id)
		require_it(g.campus.rooms.active_site==site.id,"No site at "+site.id)
		await shoot(site.id+"-eyes")
		key(KEY_ESCAPE)
		require_it(g.mode=="pause" and g.hud.visible,"Pause missing")
		g.update_hud()
		key(KEY_ESCAPE)
		require_it(g.mode=="game" and not g.hud.visible,"Resume missing")
		key(KEY_ESCAPE)
		key(KEY_M)
		require_it(g.mode=="menu" and not g.exploring and g.hud.visible,"Return to roster")
		print("FIELD hero=",hero," map=",g.campus.layout_id," site=",site.id," movement=",distance)
		await process_frame
	g.kind=2
	g.start()
	g.finish_intro()
	require_it(g.mode=="game" and g.fighters.size()==24 and not g.exploring and not g.first_person and g.hud.visible,"Normal match after walk")
	key(KEY_V)
	require_it(g.first_person and not g.player.model.visible,"Match eye")
	key(KEY_V)
	require_it(not g.first_person and g.player.model.visible and g.hud.visible,"Match restore")
	print("FIELD CHECKS ",checks," failed ",faults)
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if faults.is_empty() else 1)

