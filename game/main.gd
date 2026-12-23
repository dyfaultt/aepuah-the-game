extends Node3D

const WORLD=preload("res://campus.gd")
const LIMIT=WORLD.LIMIT
const ROSTER=24
const OPENING_RADIUS=274.
const ACTOR=preload("res://rival.gd")
const AVATAR=preload("res://avatar.gd")
var DEST=[]
var actor_pool:=[]
var preview_pool:={}
var echo_pool:=[]
var frame_index:=0
var paths_left:=0
var query:=PhysicsRayQueryParameters3D.new()
var web_aim:=preload("res://web_aim.gd").new()
var web_target:=Vector3.INF
var web_buttons:=0
var web_seeking:=false
const GRAPPLE_TAP:=.16
var grapple_mark
var tap_target
var tap_left:=0.
var swing_view:=0.
var dylan_view:=preload("res://dylan_camera.gd").new()
var loot_marks:Array[Vector2]=[]
var loot_dirty:=true
var active_marks:Array[Vector2]=[]
const EVENT=["RUSH AT BIBBER","BROTHERHOOD AT VILLA","CLEANUP AT CAMBRIDGE","FINAL CHAPTER"]
const LENGTH=[87.,82.,86.,60.]
const RADII=[156.,119.,82.,2.]
var layout
var eliminations=[]
var podium
var lobby:Vector3
const NAMES=["DYLAN J","IGGY","BRAEDEN","DYLAN M"]
const TICKETS=["MISSED CHAPTER","NO ABSENCE EXCUSE FORM","MISSED BROTHERHOOD","MISSED RUSH","LATE TO CLEANUP"]
var START=Vector3(0,.16,24)
var campus
var tour=preload("res://locations/tour.gd").new()
var fx
var hud
var intro
var outside=0.
var cam:Camera3D
var stage
var preview
var fighters=[]
const LOOT=preload("res://loot.gd")
const PICKUP_DISTANCE_SQ=2.72*2.72
var summons=preload("res://summons.gd").new()
var ego_death:=false
var crates=[]
var med_pads=[]
var pickups=[]
var upgrade_box
var selection:=0
var left_box

var heal_marks:Array[Vector2]=[]
var echoes=[]
var player
var lan
var lan_lobby
var lan_match
var lan_video:=preload("res://lan_video.gd").new()
var saved_fps:=-1
var grid=AStarGrid2D.new()
var mode="menu"
var kind=0
var yaw=0.
var pitch=-.20
var elapsed=0.
var time=0.
var phase=0
var zone=Vector2.ZERO
var radius=100.
var kills=0
var alive=ROSTER
var banner=""
var banner_time=0.
var fine=""
var fine_time=0.
var flash=0.
var kick=0.
# One physical rig for the lift handoff and the running camera. The
# shoulder offset is proportional to lens width, keeping the reticle clear.
const CAMERA_HEIGHT=1.223
const CAMERA_BACK=3.11
const CAMERA_SIDE=.994
const CAMERA_FOV=48.65
var combat_view=0.
var air_view:=0.
var won=false
var place=ROSTER
var local_clock=0.
var pad=false
var mouse_ready=false
var mouse_attack:=false
var trigger_r=false
var trigger_l=false
var tip_timer=0.
var arrived=false
var party=false
var autoplay=false
var test=false
var survey=false
var room_tone:=preload("res://world/air.gd").new()
var exploring:=false
var in_background:=false
var swing_practice
var combo_practice
var combo_preset:int=1
var first_person:=false
var step=0
var test_match=0
var angle=0.
var musicon=true
var challenge
var spotlights
var warning_pos=Vector3.ZERO
var creature_cd=0.
var creature_life=0.
var creature_t=0.

func _ready():
	var args=OS.get_cmdline_user_args()
	if OS.has_feature("vibe_coder") and "--verify" not in args:kind=3
	survey="--survey" in args
	test="--verify" in args
	if survey or test:seed(31337)
	get_viewport().size_changed.connect(func():
		lan_video.resize()
		scale_world())
	scale_world()
	query.collision_mask=1
	campus=WORLD.new()
	add_child(campus)
	campus.build()
	setup_paths()
	fx=load("res://show.gd").new()
	# The music starts in _ready, so configure silent runs before attaching.
	fx.silenced=survey or test
	add_child(fx)
	cam=Camera3D.new()
	add_child(cam)
	cam.near=.07
	cam.far=410
	cam.current=true
	var canvas=CanvasLayer.new()
	add_child(canvas)
	summons.setup(self)
	hud=load("res://hud.gd").new()
	canvas.add_child(hud)
	hud.command.connect(command)
	intro=load("res://intro.gd").new()
	canvas.add_child(intro)
	intro.visible=false
	podium=load("res://podium.gd").new()
	canvas.add_child(podium)
	podium.hide()
	lan=preload("res://lan_session.gd").new()
	lan.name="LanSession"
	add_child(lan)
	lan_lobby=preload("res://lan_lobby.gd").new()
	lan_lobby.hide()
	canvas.add_child(lan_lobby)
	lan_lobby.setup(lan)
	lan_lobby.back.connect(leave_lan)
	lan.started.connect(begin_lan)
	lan.lobby_returned.connect(open_lan)
	lan.controls_received.connect(func(hero,packet):
		if lan_match:lan_match.controls(hero,packet))
	lan.snapshot_received.connect(func(packet):
		if lan_match:lan_match.receive(packet))
	menu()
	if (OS.has_feature("lan_lobby") or "--lan" in args) and not (survey or test):
		open_lan()
		if DisplayServer.get_name()!="headless":_warm_lan()
	if test:
		autoplay=true
		start()
	if survey:call_deferred("photo_tour")
	print("AEPUAH! The Game | native 3D | ready")

func _warm_lan():
	# Draw one campus frame behind the opaque browser before a connection
	# depends on us. Pay the initial 3D pipeline cost outside the countdown.
	get_viewport().disable_3d=false
	await RenderingServer.frame_post_draw
	if mode=="lan_lobby":get_viewport().disable_3d=true

func scale_world():
	# Bound the 3D pixel cost on Retina / external displays. UI stays native.
	var view=get_viewport()
	var size=Vector2(view.get_texture().get_size())
	if size.x*size.y<=0.:return
	var scale_3d=clampf(sqrt(1728.*972./(size.x*size.y)),.4,1.)
	var level:int=lan_video.level if lan_match else 0
	scale_3d=maxf(.30,scale_3d*lan_video.SCALE[level])
	if fx:fx.sun.directional_shadow_max_distance=lan_video.SHADOW_RANGE[level]
	view.scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR if scale_3d<.999 else Viewport.SCALING_3D_MODE_BILINEAR
	view.scaling_3d_scale=scale_3d

func _process(_dt:float):
	if not lan_match or DisplayServer.get_name()=="headless":return
	if in_background or lan_match.menu_open or lan_match.finished or lan_match.countdown>0.:
		lan_video.reset_window()
	elif lan_video.frame(Time.get_ticks_usec()):scale_world()

func _idle_limit():
	# Give the GPU back to other windows when a second copy is left in
	# the room browser. Never slow a live host, even while spectating.
	if DisplayServer.get_name()=="headless":return
	var limit:=0
	if mode=="lan_lobby":limit=12 if in_background else 30
	elif in_background and mode in ["menu","pause","result","lan_result"]:limit=12
	if limit:
		if saved_fps<0:saved_fps=Engine.max_fps
		Engine.max_fps=mini(saved_fps,limit) if saved_fps>0 else limit
	elif saved_fps>=0:
		Engine.max_fps=saved_fps
		saved_fps=-1

func setup_paths():
	preload("res://quad_people.gd").install(campus)
	lobby=campus.position+Vector3(0,.16,24)
	tour.transforms=campus.transforms
	DEST=campus.neighborhood.goals.slice(0,3)
	DEST.append(campus.neighborhood.offset+Vector2(0,-11))
	grid.clear()
	grid.region=Rect2i(-LIMIT,-LIMIT,LIMIT*2+1,LIMIT*2+1)
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.cell_size=Vector2.ONE
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for r in campus.obstacles:
		var rr=r.grow(.64)
		var start_cell=Vector2i(rr.position.ceil())
		var end_cell=Vector2i(rr.end.floor())
		grid.fill_solid_region(Rect2i(start_cell,end_cell-start_cell+Vector2i.ONE),true)
func free_cell(p:Vector2)->Vector2i:
	var start_at=Vector2i(p.round()).clamp(Vector2i.ONE*(1-LIMIT),Vector2i.ONE*(LIMIT-1))
	if not grid.is_point_solid(start_at):return start_at
	for i in range(1,23):
		for j in range(-i,i+1):
			for d in [Vector2i(i,j),Vector2i(-i,j),Vector2i(j,i),Vector2i(j,-i)]:
				if grid.is_in_boundsv(start_at+d) and not grid.is_point_solid(start_at+d):return start_at+d
	return Vector2i.ZERO
func ground(p:Vector2)->Vector3:return Vector3(p.x,.12,p.y)
func map_pos(p:Vector3)->Vector2:return Vector2(p.x,p.z)

func clear_round():
	if dylan_view.travel>0.:campus.paint["crown"].set_shader_parameter("swing_clearance",Vector4.ZERO)
	swing_practice=null
	if combo_practice:
		combo_practice.close(self)
		combo_practice=null
		combo_preset=1
	trigger_r=false
	trigger_l=false
	if player:player.model.show()
	exploring=false
	first_person=false
	web_aim.reset()
	web_target=Vector3.INF
	web_buttons=0
	web_seeking=false
	grapple_mark=null
	tap_target=null
	tap_left=0.
	dylan_view.reset()
	swing_view=0.
	if podium and podium.visible:podium.finish()
	eliminations.clear()
	if not stage:
		stage=Node3D.new()
		add_child(stage)
	if is_instance_valid(preview):preview.hide()
	summons.clear()
	for actor in fighters:
		if actor.vibe:actor.vibe.reset()
		actor.hit_chain.clear()
		actor.clear_twister()
		actor.gear.close()
		actor.hide()
	if upgrade_box:upgrade_box.reserved=0.
	upgrade_box=null
	left_box=null
	med_pads.clear()
	pickups.clear()
	ego_death=false
	fighters.clear()
	crates.clear()
	echoes.clear()
	loot_dirty=true
	active_marks.clear()
	challenge=null
	spotlights=null
	player=null
	preview=null
	fx.reset()

const SHIFT_WINDOW_MS:=300
var shift_pressed:=false
var last_shift:=-SHIFT_WINDOW_MS-1

func set_mode(m:String):
	if m!="game":room_tone.stop()
	if mode!=m:
		shift_pressed=false
		last_shift=-SHIFT_WINDOW_MS-1
		if player:
			if player.vibe:
				player.vibe.cancel_input()
				player.vibe.hacks.cancel()
			player.dash_buffer=0.
			player.air_jump_requested=false
			player.mantle.held=false
			player.suit_down=false
			player.mantle.buffered=0.
	if m!="game":
		web_seeking=false
		tap_target=null
		tap_left=0.
		if m in ["menu","result"]:end_web_hold()
	if mode=="upgrade" and m!="upgrade" and upgrade_box:
		upgrade_box.reserved=0.
		upgrade_box=null
	mode=m
	_idle_limit()
	# Only the opaque room browser can skip drawing the entire 3D campus.
	get_viewport().disable_3d=m=="lan_lobby"
	if mode!="game":fx.quiet_web()
	summons.set_mode(m)
	if m=="result" and player:player.gear.flight.reset()
	if fx.music:fx.music.stream_paused=not musicon or m=="pause"
	# Retain the full geometry in close-up tour and roster shots.
	get_viewport().mesh_lod_threshold=1.6 if m in ["game","pause","upgrade","result"] else 1.
	hud.visible=m not in ["intro","stall"] and not (exploring and m=="game")
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if m=="game" and not (test or survey) else Input.MOUSE_MODE_VISIBLE
	mouse_ready=false
	mouse_attack=false
	if fx.music:fx.music.volume_db=-13 if mode=="menu" else -21
func menu():
	tour.dusk=false
	START=lobby
	outside=0.
	campus.set_dusk(0.)
	set_mode("menu")
	clear_round()
	fx.lighting(0.)
	cam.fov=43.
	cam.position=START+Vector3(0,1.18,3.74)
	cam.rotation=Vector3(-.063,0,0)
	select_hero(kind)
	update_hud()

func open_lan():
	if lan_match:
		lan_match.close()
		lan_match=null
		scale_world()
		menu()
	set_mode("lan_lobby")
	hud.hide()
	lan_lobby.preferred=kind
	lan_lobby.show()

func leave_lan():
	lan.leave()
	lan_lobby.hide()
	if lan_match:
		lan_match.close()
		lan_match=null
		scale_world()
	menu()

func begin_lan():
	lan_lobby.hide()
	if lan_match:lan_match.close()
	kind=lan.players[lan.local_id].hero
	lan_match=preload("res://lan_match.gd").new()
	lan_video.resize()
	scale_world()
	start()

func aim_camera(actor)->Camera3D:
	if lan_match and lan.hosting and actor!=player:
		return lan_match.cameras[actor.number]
	return cam

func select_hero(k:int):
	kind=posmod(k,4)
	if is_instance_valid(preview):preview.hide()
	if not preview_pool.has(kind):
		preview=AVATAR.new()
		stage.add_child(preview)
		preview.setup(kind)
		preview.ink()
		preview_pool[kind]=preview
	else:
		preview=preview_pool[kind]
		preview.show()
	preview.position=START+Vector3(1.115,-.09,0)
	preview.rotation.y=PI-.28
	preview.pose(0.,0.,true,"show",0.)
	angle=0.
	fx.burst(preview.position+Vector3.UP*.8,[fx.ORANGE,fx.PINK,fx.LIME,fx.MINT][kind],8)
	fx.audio("select",-5,1.+kind*.07)

func start(roam:=false,practice:=false,lab:=false):
	clear_round()
	if lab:combo_practice=preload("res://combo_practice.gd").new()
	if practice and kind==0 and not roam:swing_practice=preload("res://swing_practice.gd").new()
	exploring=roam
	first_person=roam
	# Keep one world, including static bodies, minimap and city navigation.
	# Only match actors and pickups move on a rematch.
	campus.rooms.reset_doors()
	frame_index=0
	elapsed=0.
	time=LENGTH[0]
	phase=0
	radius=OPENING_RADIUS
	zone=Vector2.ZERO
	yaw=0.
	pitch=-.024
	kills=0
	alive=ROSTER
	arrived=false
	won=false
	place=ROSTER
	party=false
	fine_time=0.
	banner_time=0.
	flash=0.
	kick=0.
	combat_view=0.
	air_view=0.
	creature_life=0.
	creature_cd=0.
	creature_t=0.
	fx.lighting(0.)
	outside=0.
	campus.set_dusk(0.)
	if lan_match:
		lan_match.begin(self)
		return
	var types=[0,1,2,3]
	types.erase(kind)
	types.shuffle()
	types.push_front(kind)
	for group in 5:types.append_array([4,5,6,7])
	layout=preload("res://round_layout.gd").new()
	layout.plan(self)
	START=ground(layout.entries[0])
	var heading=layout.caches[0]-layout.entries[0]
	yaw=atan2(-heading.x,-heading.y)
	if actor_pool.is_empty():actor_pool.resize(ROSTER)
	if swing_practice:types[1]=1
	if combo_practice:types[1]=(kind+1)%4
	for i in (1 if exploring else 2 if swing_practice or combo_practice else ROSTER):
		# One permanent slot per hero, then one for each numbered rookie.
		var slot=types[i] if i<4 else i
		if actor_pool[slot]==null:
			actor_pool[slot]=ACTOR.new()
			stage.add_child(actor_pool[slot])
		var a=actor_pool[slot]
		if swing_practice or combo_practice:
			fighters.append(a)
			continue
		a.setup(self,i,types[i],ground(layout.entries[i]))
		a.rotation.y=yaw if i==0 else randf_range(-PI,PI)
		a.facing=-a.basis.z
		fighters.append(a)
	player=fighters[0]
	if combo_practice:
		combo_practice.begin(self)
		return
	if swing_practice:
		swing_practice.begin(self)
		return
	player.model.ink()
	if exploring:
		# Free walk starts on Glassell at the south entrance to Plaza Park.
		player.position=ground(campus.neighborhood.PLAZA+Vector2(0,13.05))
		player.facing=Vector3.FORWARD
		player.rotation.y=0.
		yaw=0.
		alive=1
		radius=1000.
		fx.storm(Vector2.ZERO,radius)
		set_mode("game")
		camera_step(0.)
		return
	# Reserve decoys before combat. Bonus loot can bring F back before a
	# previous echo has timed out, so keep a second slot ready as well.
	if echo_pool.is_empty():
		for j in 2:_new_echo()
		fx.registrar().hide()
		fx.party_lights().hide()
	# Shuffle the entire deck among street-facing caches, with the closest
	# chest offering a chapter upgrade in every round.
	var deck=(LOOT.EQUIPMENT+LOOT.CHAPTER).duplicate()
	deck.shuffle()
	var first=deck.pop_at(deck.find_custom(func(id):return id in LOOT.CHAPTER))
	while deck.size()<layout.caches.size()-1:deck.append("")
	deck.shuffle()
	deck.push_back(first)
	for at in layout.caches:
		var box=drop(ground(at),randf()<.16,deck.pop_back())
		box.node.rotation.y=layout.headings[at]
	var medicine:=LOOT.healing_deck(layout.pads.size())
	for i in layout.pads.size():medical_pad(layout.pads[i],medicine[i])
	if test:
		begin_match()
	else:begin_intro()

func begin_intro():
	set_mode("intro")
	player.show()
	intro.visible=true
	intro.begin(self)

func finish_intro():
	if mode not in ["intro","stall"]:return
	intro.finish()
	if mode=="stall":
		# The round has been live since the deck locked. Only hand back
		# Dylan and the camera, preserving the actual time and world state.
		set_mode("pause" if in_background else "game")
		camera_step(0.)
		update_hud()
	else:begin_match()

func begin_match(in_stall:=false):
	fx.storm(zone,radius)
	if in_stall:
		set_mode("stall")
		return
	set_mode("game")
	camera_step(0.)
	update_hud()

func drop(at:Vector3,premium=false,id=""):
	if id=="":id=LOOT.roll(premium)
	var item=place_pickup(at,id,LOOT.rank(id))
	crates.append(item)
	return item

# Eliminations leave visible loose items. Never manufacture a second
# chest beside an existing drop or stack rewards on the final circle.
func salvage(a):
	if swing_practice or combo_practice:return
	var p=Vector2(free_cell(a.xz()))
	if not layout.clear(p,.65):return
	for item in pickups:
		if not item.used and p.distance_squared_to(map_pos(item.at))<36.:return
	var id=a.gear.active
	if id=="":id=a.gear.pet
	if id=="" and not a.gear.passives.is_empty():id=a.gear.passives.keys().front()
	if id=="":id=LOOT.roll()
	var item=place_pickup(ground(p),id,LOOT.rank(id))
	item.revealed=true
	item.loose=true
	fx.reveal(item.node,item.tier,id,true)
	item.node.mesh=null
	item.node.lid.hide()
	item.node.beacon.position.y=.64

func medical_pad(spot:Vector2,id:String):
	for offset in [Vector2.ZERO,Vector2.RIGHT*3.,Vector2.DOWN*3.,Vector2.LEFT*3.,Vector2.UP*3.]:
		var at=ground(free_cell(spot+offset))
		var clear=true
		for item in pickups:
			if item.at.distance_squared_to(at)<6.25:
				clear=false
				break
		if clear:
			for actor in fighters:
				if actor.position.distance_squared_to(at)<1.69:
					clear=false
					break
		if clear:
			var pad_item=place_pickup(at,id,LOOT.rank(id))
			med_pads.append(pad_item)
			return pad_item
	return null

func place_pickup(at:Vector3,id:String,tier:int)->Dictionary:
	loot_dirty=true
	var exposed=id in LOOT.HEALS
	var node=fx.chest(Vector3(at.x,.11,at.z),tier if exposed else 0,id if exposed else "")
	node.rotate_y(randf_range(-.48,.48))
	var box={"at":node.position,"node":node,"id":id,"tier":tier,"quantity":LOOT.ground_count(id),
		"used":false,"loose":false,"fresh":true,"revealed":exposed,"reserved":0.}
	pickups.append(box)
	return box

func available(a,box,bot:bool)->bool:
	if box.used or box.get("moving",false) or (bot and box.reserved>elapsed):return false
	if not box.revealed:return true
	return a.gear.wants(box.id,box.tier,bot)

func nearby(a):
	var bot=not a.human or autoplay
	var d=PICKUP_DISTANCE_SQ
	var best=null
	for box in pickups:
		if box.used:continue
		var dist=a.position.distance_squared_to(box.at)
		if dist>=d or not available(a,box,bot):continue
		if not ray(a.position+Vector3.UP,box.at+Vector3.UP*.74).is_empty():continue
		best=box
		d=dist
	return best

func leave_loot():
	left_box=upgrade_box if mode=="upgrade" else nearby(player)
	if left_box:left_box.reserved=0.
	upgrade_box=null
	if mode=="upgrade":set_mode("game")

func collect(a,box):
	if not box or box.used or not a.active() or a.parry_time>0. or a.item_busy() or a.summon_type!="":return
	var bot=not a.human or autoplay
	if not bot and mode=="upgrade":return
	if not available(a,box,bot):return
	if not box.revealed:
		a.stats.chests+=1
		box.revealed=true
		fx.opened(box.node)
		fx.reveal(box.node,box.tier,box.id)
		if not bot:
			if a.gear.wants(box.id,box.tier,false):
				box.reserved=elapsed+4.
			else:
				announce("ALL POWERS MAXED" if box.id in LOOT.CHAPTER else LOOT.title(box.id)+"   /   EQUIPPED",1.2)
			fx.audio("select",-5,1.18)
		return
	if not bot and left_box==box:
		left_box=null
		box.reserved=elapsed+4.
		return
	if box.id in LOOT.CHAPTER:
		if bot:
			var slots=[]
			for i in 3:
				if a.levels[i]<3:slots.append(i)
			if not slots.is_empty() and a.upgrade(slots.pick_random()):claim(a,box)
		else:
			upgrade_box=box
			# Keep the chosen find reserved beyond its short inspection window.
			box.reserved=INF
			left_box=null
			selection=player.levels.find_custom(func(level):return level<3)
			set_mode("upgrade")
			update_hud()
	else:claim(a,box)

func can_choose()->bool:
	if not upgrade_box or not player.active() or upgrade_box.used:return false
	if player.position.distance_squared_to(upgrade_box.at)>=PICKUP_DISTANCE_SQ:return false
	return ray(player.position+Vector3.UP,upgrade_box.at+Vector3.UP*.74).is_empty()

func choose(slot:int):
	if mode!="upgrade":return
	if not can_choose():
		leave_loot()
		return
	if not player.upgrade(slot):return
	claim(player,upgrade_box)
	upgrade_box=null
	set_mode("game")
	update_hud()

func claim(a,box):
	var gear=a.gear
	var id=box.id
	var tier=box.tier
	var old=""
	var taken:=0
	if id in LOOT.HEALS:
		taken=gear.store_heal(id,box.quantity)
		if taken==0:return
		box.quantity-=taken
	elif id not in LOOT.CHAPTER:
		old=gear.old_item(id)
		gear.equip(id)
		if old!="":box.tier=LOOT.rank(old)
		if box.fresh:
			a.gain([20.,28.,38.][tier])
			a.stamina=gear.max_hp()
			a.buff=[7.,10.,14.][tier]
			for i in 2:a.cds[i]=maxf(0.,a.cds[i]-4.)
	box.fresh=false
	box.reserved=0.
	if old!="":
		box.id=old
		fx.reveal(box.node,box.tier,old,box.loose)
		if box.loose:
			box.node.mesh=null
			box.node.lid.hide()
	elif id in LOOT.HEALS and box.quantity>0:
		fx.heal_marker(box.node,id,box.quantity)
	else:
		box.used=true
		if box.loose or id in LOOT.HEALS:box.node.hide()
		else:box.node.beacon.hide()
	loot_dirty=true
	if id in LOOT.CHAPTER:return
	if a.kind==3:a.pickup_time=.5
	fx.burst(box.at+Vector3.UP,LOOT.INK[tier],7)
	if a.human:
		if id in ["sky","kiara"] and gear.active=="sky" and gear.pet=="kiara":
			announce("KRYPTO KIARA!   FROST BREATH",1.65)
		elif id=="pupperonies":announce("%s   +%d"%[LOOT.title(id),taken],.85)
		else:announce(LOOT.title(id),.85)
		fx.audio("loot",-2,1.+.12*tier)

func command(key:String):
	if lan_match:
		lan_match.command(key)
		return
	if key=="lan" and mode=="menu":
		open_lan()
		return
	if mode=="upgrade":
		if key=="leave":leave_loot()
		elif key.begins_with("level"):choose(int(key.right(1)))
		return
	match key:
		"play","retry":start()
		"combo_lab":
			if mode=="menu":start(false,false,true)
		"practice":
			if mode=="menu" and kind==0:start(false,true)
		"guide":hud.guide=not hud.guide
		"menu":menu()
		"tour":
			set_mode("tour")
			preview.hide()
			tour.dusk=false
			tour.select(cam,0,0)
		"prev_site":tour.select(cam,tour.index-1,0)
		"next_site":tour.select(cam,tour.index+1,0)
		"angle":tour.select(cam,tour.index,tour.view+1)
		"lighting":
			tour.dusk=not tour.dusk
			var light=1. if tour.dusk else 0.
			campus.set_dusk(light)
			fx.lighting(light)
		"quit":get_tree().quit()
		"left":select_hero(kind-1)
		"right":select_hero(kind+1)
		"resume":set_mode("game")
		_:
			if key.begins_with("pick"):select_hero(int(key.right(1)))

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_IN:
		in_background=false
		_idle_limit()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not (survey or test):
		in_background=true
		_idle_limit()
		if lan_match:
			lan_match.release_controls()
			return
		end_web_hold()
		if mode=="stall":intro.stall.held=0
		if mode in ["game","upgrade"]:set_mode("pause")

func end_web_hold():
	if lan_match:
		lan_match.cancel_web()
		return
	web_buttons=0
	web_seeking=false
	tap_target=null
	tap_left=0.
	if player and player.kind==0:player.stop_web()

func finish_web_press():
	var rival=tap_target
	var tapped:=tap_left>0. and is_instance_valid(rival) and mode=="game"
	end_web_hold()
	if tapped and player.duel.begin(player,rival):
		grapple_mark=rival
		web_target=Vector3.INF
		web_aim.reset()
	elif mode=="game" and player.active():
		# Q can be released and pressed again inside one physics tick.
		# Refresh immediately rather than reusing the last strand's endpoint.
		update_web_aim()

func web_button(e:InputEvent)->int:
	if e is InputEventKey and e.physical_keycode==KEY_Q:return 1
	if e is InputEventJoypadButton and e.button_index==JOY_BUTTON_LEFT_SHOULDER:return 2
	return 0

func begin_web_hold(button:int):
	var first:=web_buttons==0
	web_buttons|=button
	if not first:return
	# Only defer an ambiguous press. A wall or tree fires on key-down.
	tap_target=player.duel.acquire(player)
	if is_instance_valid(tap_target):
		tap_left=GRAPPLE_TAP
		return
	start_swing()

func start_swing():
	if not player.can_aim_web():return
	# A held press can pick up the first lock. Once fired, the same hold
	# never spends a second charge, even if the power recharges mid-swing.
	web_seeking=not web_target.is_finite()
	if not web_seeking:player.cast(0)

func look_pitch(value:float)->float:
	if first_person or (player.vibe and player.vibe.suit.active):return clampf(value,-1.42,1.42)
	var flight:bool=player.gear.flight.on
	return clampf(value,-1.31 if flight else -.92,1.05 if player.kind==0 and not flight else .5)

func _dash():
	if player.vibe and player.vibe.suit.active:return
	var direction:=_movement()
	if direction.length_squared()<.01:direction=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	player.request_dash(direction)

func _shift(pressed:bool,now:int):
	if shift_pressed==pressed:return
	shift_pressed=pressed
	if not pressed:return
	if now-last_shift<=SHIFT_WINDOW_MS:
		last_shift=-SHIFT_WINDOW_MS-1
		_dash()
	else:last_shift=now

func _input(e):
	if test or survey:return
	if mode=="lan_lobby":return
	if lan_match:
		lan_match.input(e)
		return
	if mode=="game" and not exploring and player and player.vibe and player.vibe.input(e):
		get_viewport().set_input_as_handled()
		return
	# Key-up must also work during hit-stop, while paused and over loot cards.
	if web_buttons and not e.is_pressed() and web_button(e):
		web_buttons&=~web_button(e)
		if not web_buttons:finish_web_press()
		return
	if mode=="stall":
		if intro.stall.handle_input(e,fx):get_viewport().set_input_as_handled()
		return
	if mode=="intro":
		if not e.is_pressed() or e.is_echo():return
		if (e is InputEventKey and e.physical_keycode in [KEY_SPACE,KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER]) or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT) or (e is InputEventJoypadButton and e.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]):
			get_viewport().set_input_as_handled()
			intro.skip_to_countdown()
		return
	if e is InputEventMouseMotion and mode in ["game","upgrade"]:
		pad=false
		if mode=="upgrade":return
		if not mouse_ready:mouse_ready=true;return
		yaw-=e.relative.x*.0032
		pitch=look_pitch(pitch-e.relative.y*.0028)
		return
	if exploring and mode=="game" and e is InputEventMouseButton:return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		# Only a press originating in combat may buffer a combo. The HUD
		# consumes card clicks after _input, before the mouse is recaptured.
		mouse_attack=e.pressed and mode=="game"
		if mouse_attack:player.strike()
		return
	if e is InputEventJoypadMotion:
		if absf(e.axis_value)>.34:pad=true
		if exploring:return
		if e.axis==JOY_AXIS_TRIGGER_RIGHT:
			if e.axis_value>.55 and not trigger_r and mode in ["game","upgrade"]:player.strike()
			trigger_r=mode in ["game","upgrade"] and e.axis_value>(.25 if trigger_r else .55)
		if e.axis==JOY_AXIS_TRIGGER_LEFT:
			if e.axis_value>.55 and not trigger_l:
				if mode=="game":player.cast(2)
				elif mode=="upgrade":choose(2)
			trigger_l=mode in ["game","upgrade"] and e.axis_value>(.25 if trigger_l else .55)
		return
	if mode in ["game","upgrade"] and e is InputEventKey and (e.physical_keycode==KEY_SHIFT or e.keycode==KEY_SHIFT):
		if not e.is_echo():
			pad=false
			_shift(e.pressed,Time.get_ticks_msec())
		return
	if not e.is_pressed() or e.is_echo():return
	var k=-1
	var b=-1
	if e is InputEventKey:k=e.physical_keycode;pad=false
	elif e is InputEventJoypadButton:b=e.button_index;pad=true
	else:return
	if mode=="game" and player.vibe and player.vibe.suit.active and (k==KEY_E or b==JOY_BUTTON_X):
		player.vibe.suit.lift.toggle()
		return
	if mode=="game" and combo_practice and combo_practice.input(self,k,b):return
	if mode=="game" and swing_practice and (k==KEY_P or b==JOY_BUTTON_X):
		swing_practice.begin(self)
		return
	if k==KEY_V:
		if mode=="menu":
			start(true)
			return
		if mode=="game":
			first_person=not first_person
			pitch=look_pitch(pitch)
			camera_step(0.)
			return
	if exploring and mode=="game":
		if k==KEY_L:command("lighting")
		if k==KEY_ESCAPE or b==JOY_BUTTON_START:set_mode("pause")
		elif k==KEY_SPACE or b==JOY_BUTTON_A:player.jump()
		elif k==KEY_CTRL or b==JOY_BUTTON_B:_dash()
		if k not in [KEY_N,KEY_F11]:return
	if k==KEY_F11:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if k==KEY_N:
		musicon=not musicon
		fx.music.stream_paused=not musicon or mode=="pause"
	var accept=k==KEY_ENTER or k==KEY_KP_ENTER or b==JOY_BUTTON_A
	var back=k==KEY_ESCAPE or b==JOY_BUTTON_START
	match mode:
		"menu":
			if k in [KEY_A,KEY_LEFT] or b==JOY_BUTTON_DPAD_LEFT:command("left")
			if k in [KEY_D,KEY_RIGHT] or b==JOY_BUTTON_DPAD_RIGHT:command("right")
			if k in [KEY_1,KEY_2,KEY_3,KEY_4]:select_hero(k-KEY_1)
			if accept or k==KEY_SPACE:command("play")
			if k==KEY_ESCAPE:command("quit")
			if k==KEY_T or b==JOY_BUTTON_Y:command("tour")
			if k==KEY_P or b==JOY_BUTTON_X:command("practice")
			if k==KEY_C or b==JOY_BUTTON_DPAD_UP:command("combo_lab")
			if k==KEY_L:command("lan")
		"tour":
			if k in [KEY_A,KEY_LEFT] or b==JOY_BUTTON_DPAD_LEFT:command("prev_site")
			if k in [KEY_D,KEY_RIGHT] or b==JOY_BUTTON_DPAD_RIGHT:command("next_site")
			if k==KEY_SPACE or accept:command("angle")
			if k==KEY_L or b==JOY_BUTTON_X:command("lighting")
			if back or k==KEY_T or b==JOY_BUTTON_B:command("menu")
		"upgrade":
			if k in [KEY_ESCAPE,KEY_Z] or b==JOY_BUTTON_X:leave_loot()
			elif b==JOY_BUTTON_START:set_mode("pause")
			elif k==KEY_CTRL or b==JOY_BUTTON_B:_dash()
			elif k==KEY_SPACE:player.jump()
			elif k in [KEY_Q,KEY_1] or b==JOY_BUTTON_LEFT_SHOULDER:choose(0)
			elif k in [KEY_F,KEY_2] or b==JOY_BUTTON_RIGHT_SHOULDER:choose(1)
			elif k in [KEY_R,KEY_3]:choose(2)
			elif accept:choose(selection)
			else:
				var direction=int(k==KEY_RIGHT or b==JOY_BUTTON_DPAD_RIGHT)-int(k==KEY_LEFT or b==JOY_BUTTON_DPAD_LEFT)
				if direction:
					for j in 3:
						selection=posmod(selection+direction,3)
						if player.levels[selection]<3:break
		"result","pause":
			if mode=="pause" and (k==KEY_I or b==JOY_BUTTON_X or (hud.guide and (back or b==JOY_BUTTON_B))):
				command("guide")
			elif k==KEY_M or b==JOY_BUTTON_Y:menu()
			elif mode=="result":
				if accept:start()
				if back:menu()
			elif accept or back:command("resume")
		"game":
			if back:set_mode("pause");return
			if k==KEY_SPACE or b==JOY_BUTTON_A:player.jump()
			if k==KEY_CTRL or b==JOY_BUTTON_B:_dash()
			if k==KEY_E or b==JOY_BUTTON_X:collect(player,nearby(player))
			if k==KEY_G or b==JOY_BUTTON_DPAD_LEFT:player.gear.use_active()
			if k==KEY_Z or b==JOY_BUTTON_DPAD_RIGHT:leave_loot()
			if k==KEY_H or b==JOY_BUTTON_DPAD_UP:player.gear.use_heal()
			if k==KEY_J or b==JOY_BUTTON_DPAD_DOWN:
				player.gear.cycle_heal()
				var selected:String=player.gear.selected_heal
				if selected!="":announce(LOOT.title(selected)+" x%d"%player.gear.heals[selected],.68)
			if k==KEY_Q or b==JOY_BUTTON_LEFT_SHOULDER:
				if player.vibe:
					player.facing=Vector3.FORWARD.rotated(Vector3.UP,yaw)
					player.walk=_movement()
				if player.kind==0:begin_web_hold(web_button(e))
				else:player.cast(0)
			if k==KEY_F or b==JOY_BUTTON_RIGHT_SHOULDER:
				player.cast(1)
			if k==KEY_R:player.cast(2)

func joy(i:int)->float:
	var n=Input.get_joy_axis(0,i)
	return n if absf(n)>.17 else 0.
func key(i:int)->float:
	if player and player.vibe and player.vibe.masks(i):return 0.
	return float(Input.is_physical_key_pressed(i))
func _movement()->Vector3:
	return Vector3(key(KEY_D)-key(KEY_A)+joy(JOY_AXIS_LEFT_X),0,key(KEY_S)-key(KEY_W)+joy(JOY_AXIS_LEFT_Y)).limit_length().rotated(Vector3.UP,yaw)

func drive(dt):
	if player.vibe and player.vibe.typing:
		player.walk=Vector3.ZERO
		player.want_run=false
		player.defend(false)
		return
	if (trigger_r or mouse_attack) and (player.combo>0 or player.walk_age>=.25):
		player.buffer_follow()
	var turn=0. if mode=="upgrade" else (key(KEY_RIGHT)-key(KEY_LEFT))*1.8
	yaw-=(joy(JOY_AXIS_RIGHT_X)*2.95+turn)*dt
	pitch=look_pitch(pitch-dt*(joy(JOY_AXIS_RIGHT_Y)*1.86+key(KEY_DOWN)-key(KEY_UP)))
	player.facing=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	player.walk=_movement()
	player.mantle.held=key(KEY_SPACE)>0. or (mode=="game" and Input.is_joy_button_pressed(0,JOY_BUTTON_A))
	if player.vibe:player.vibe.suit.pitch=pitch
	player.suit_down=key(KEY_CTRL)>0. or (mode=="game" and Input.is_joy_button_pressed(0,JOY_BUTTON_B))
	player.want_run=key(KEY_SHIFT)>0. or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_STICK)
	# Match a gentle left-stick tilt without reducing ordinary traversal speed.
	if key(KEY_ALT)>0. and not player.want_run:player.walk=player.walk.limit_length(.294)
	player.defend(Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_joy_button_pressed(0,JOY_BUTTON_Y))

func camera_height()->float:
	return CAMERA_HEIGHT+.64*(player.model._height-1.)

func camera_step(dt):
	var dj:bool=player.kind==0 and not player.gear.flight.on
	var combat:bool=player.hitting>0. or (player.casting>0. and player.swing<=0.)
	combat_view=lerpf(combat_view,1. if combat else 0.,1.-exp(-dt*8.))
	var right=Vector3.RIGHT.rotated(Vector3.UP,yaw)
	if dj:dylan_view.step(player,dt,right)
	var flow:=dylan_view.travel if dj else 0.
	var rush:=dylan_view.speed if dj else 0.
	swing_view=lerpf(swing_view,1. if player.swing>0. or player.web_coast else 0.,1.-exp(-dt*5.5))
	var grounded:bool=player.visual_grounded()
	var aerial=player.twister!=null or (not grounded and player.swing<=0. and not player.gear.flight.on)
	# Leave room above the opponent as the funnel opens. Never turn the
	# player's aim with the spinning character.
	var wind:=0.
	var fling:=0.
	if player.kind==1 and player.ult_age<3.42:
		wind=smoothstep(1.,1.5,player.ult_age)*(1.-smoothstep(2.97,3.42,player.ult_age))
		fling=wind*smoothstep(2.35,2.77,player.ult_age)
	elif player.twister:
		wind=smoothstep(0.,.25,player.twister.age)
		if player.twister.flight_time>0.:
			wind*=smoothstep(0.,.44,player.twister.SPIN+player.twister.flight_time-player.twister.age)
	var weight=smoothstep(.04,1.35,player.position.y) if aerial else 0.
	air_view=lerpf(air_view,weight,1.-exp(-dt*12.))
	var tilt=maxf(-1.48,pitch-.118*combat_view*(1.-flow)-.062*clampf(player.position.y,0.,2.)-.19*air_view*(1.-flow))
	if player.kind==1:tilt=minf(1.48,tilt+.12*wind+.14*fling)
	var desk:float=player.vibe.framing if player.vibe else 0.
	if player.vibe:tilt=lerpf(tilt,-.28,desk)
	# Sweep around the helmet as the plates lock. Keep gameplay yaw
	# untouched, including when the player starts steering during assembly.
	var suit=player.vibe.suit if player.vibe else null
	var powered:=0.
	var pan:=0.
	var thrust:=0.
	var shot:=0.
	var bank:=0.
	if suit and suit.active:
		powered=smoothstep(0.,.45,suit.age)*smoothstep(0.,suit.RELEASE,suit.left)
		pan=powered*(1.-smoothstep(1.06,suit.ACTIVATE,suit.age))
		thrust=powered*smoothstep(4.,15.,player.flat(player.velocity).length())
		shot=powered*(1.-smoothstep(.0,.34,suit.salvo_age))
		bank=-.045*thrust*clampf(player.velocity.dot(right)/15.,-1.,1.)
		tilt=lerpf(lerpf(tilt,pitch,powered),.056,pan)
	var orbit:=2.39*pan
	var look=Vector3.FORWARD.rotated(Vector3.RIGHT,tilt).rotated(Vector3.UP,yaw+orbit)
	var pivot=player.position+Vector3.UP*(camera_height()-.51*air_view*(1.-flow))
	if player.twister and player.twister.flight_time==0.:
		pivot+=player.flat(player.twister.center-player.position)*wind
	var retreat=maxf(air_view,combat_view)
	var back:float=CAMERA_BACK+wind*2.25+.64*combat_view+1.34*air_view*(1.-flow)+1.36*swing_view+.63*rush
	if player.vibe:
		back=lerpf(back+.35-.48*desk,5.2+.55*thrust,powered)
		pivot.y=lerpf(pivot.y-.31*desk,player.position.y+1.18,powered)
		back=lerpf(back,3.03,pan)
		pivot.y=lerpf(pivot.y,player.position.y+1.02,pan)
		# Keep the chase camera above the street without displacing the
		# aim line when the pilot looks straight up after takeoff.
		if look.y>.01 and powered>0.:
			back=lerpf(back,minf(back,maxf(1.05,(pivot.y-.4)/look.y)),powered)
	var end=pivot-look*back+right.rotated(Vector3.UP,orbit)*(CAMERA_SIDE-.16*retreat-.22*flow-.77*desk)*(1.-pan)
	if dj:
		end+=dylan_view.drift+look*dylan_view.hit
		end+=dylan_view.close_up*(right*.56-look*.52)
		end+=dylan_view.headroom*(Vector3.UP*.64-look*.72)
	# Preserve shoulder distance when aiming steeply upward from the street.
	if player.kind==0:end.y=maxf(.4,end.y)
	var hit={}
	if dj and (flow>.01 or player.swing>0. or player.duel.active or dylan_view.close_up>.01):
		end=dylan_view.shorten(self,pivot,end,right,dt)
	else:
		dylan_view.boom=0.
		hit=ray(pivot,end)
		if hit:end=hit.position+hit.normal*.24
	end.y=maxf(.4,end.y)
	cam.position=end
	cam.rotation=Vector3(tilt,yaw+orbit,bank)
	if kick>0.:
		if not hit:cam.position-=look*kick
		kick=move_toward(kick,0.,dt*.61)
	var lens:float=65. if player.gear.flight.on else 60. if player.dodge>0 else 51. if player.want_run else CAMERA_FOV+11.*combat_view
	if wind>0.:lens=maxf(lens,CAMERA_FOV+wind*16.+fling*4.)
	if dj:lens=maxf(lens,CAMERA_FOV+6.5*flow+(dylan_view.WIDE_FOV-CAMERA_FOV-6.5)*rush)
	if player.vibe:
		var v=player.vibe
		if v.cue=="blink":
			var jolt:=1.-smoothstep(.02,.31,v.cue_age)
			lens+=jolt*15.
		lens-=2.8*desk
		lens=lerpf(lens,55.+9.*thrust-11.*pan+4.*shot,powered)
	cam.fov=lerpf(cam.fov,lens,1. if dt<=0 else 1.-exp(-dt*9.))
	if flash>.1:cam.position+=Vector3(sin(local_clock*88.),cos(local_clock*69.),0)*.06*flash
	# The short arm used against an interior wall must never show the
	# inside of a character's head. The regular chase view returns outside.
	var eye:bool=first_person or (campus.rooms.active_site!="" and pivot.distance_to(end)<1.23)
	player.model.visible=not eye
	if eye:
		cam.position=player.position+Vector3.UP*clampf(camera_height(),1.54,1.73)
		cam.rotation=Vector3(pitch,yaw,0.)
		cam.fov=73.
	if player.kind==0:
		var center:Vector3=player.position+Vector3.UP*1.1
		var cut:=Vector4(center.x,center.y,center.z,smoothstep(.02,.28,flow)) if not eye else Vector4.ZERO
		campus.paint["crown"].set_shader_parameter("swing_clearance",cut)
	if player.kind==0 and mode=="game" and not autoplay and not exploring:
		update_web_aim()

func update_web_aim():
	grapple_mark=player.duel.target if player.duel.active else player.duel.acquire(player)
	if player.web_committed():
		web_target=player.anchor
		web_aim.reset()
	elif player.can_aim_web():
		web_target=web_aim.target(self,player)
		if web_seeking and web_target.is_finite():
			web_seeking=false
			player.cast(0)
	else:
		web_target=Vector3.INF
		web_aim.reset()
		web_seeking=false

func ray(a:Vector3,b:Vector3):
	query.from=a
	query.to=b
	return get_world_3d().direct_space_state.intersect_ray(query)
func sees(a,b)->bool:
	return ray(a.position+Vector3.UP,b.position+Vector3.UP).is_empty()
func aimed_rival(fighter,reach:float,tolerance:float):
	if not fighter.active():return null
	var camera:Camera3D = aim_camera(fighter)
	var use_camera:bool = fighter.human and not autoplay
	var best = null
	var score := INF
	for other in fighters:
		if other == fighter or other.summon_type != "" or not other.active():continue
		var delta:Vector3 = other.position-fighter.position
		var distance := delta.length()
		if distance > reach or distance < .01:continue
		var alignment:float = fighter.facing.dot(delta/distance)
		if alignment <= .0:continue
		var error := 1.-alignment
		if use_camera:
			# The view is offset over a shoulder. Measure horizontal and vertical
			# distance from its center ray to the visible body.
			var p := camera.to_local(other.position+Vector3.UP)
			if p.z >= 0.:continue
			var gap := (Vector2(p.x,p.y).abs()-Vector2(.31,.8)).max(Vector2.ZERO)
			error = gap.length()/-p.z
			if error > tolerance:continue
			if not ray(camera.global_position,other.position+Vector3.UP).is_empty():continue
		elif alignment < .86:continue
		var rank := error+distance*.00045
		if rank < score and sees(fighter,other):
			score = rank
			best = other
	return best

func closest(a,limit:float,arc:float=-2.):
	var best=null
	for b in fighters:
		if not a.can_hit(b):continue
		var v=b.position-a.position
		var d=v.length_squared()
		if d<limit*limit and (arc< -1. or v.normalized().dot(a.facing)>arc) and sees(a,b):best=b;limit=sqrt(d)
	return best

func cast_to(p:Vector3,dir:Vector3,len_:float):
	var hit=ray(p+Vector3.UP,p+Vector3.UP+dir*len_)
	if hit:return hit.position-Vector3.UP-dir*.52
	return p+dir*len_
func _new_echo():
	var d=AVATAR.new()
	fx.props.add_child(d)
	d.setup(1)
	d.hide()
	echo_pool.append(d)
	fx.bind_echo(d)
	return d

func echo(a,at):
	var d=null
	for slot in echo_pool:
		if not slot.visible:
			d=slot
			break
	if not d:d=_new_echo()
	fx.present(d,true)
	d.position=at
	d.rotation.y=a.rotation.y
	echoes.append({"node":d,"until":elapsed+a.power(1,"Decoy life"),"source":a})
	fx.burst(at+Vector3.UP,fx.PINK,19)
func auto_outside(a):return a.xz().distance_to(zone)>radius
func announce(msg:String,duration=1.6):
	banner=msg
	banner_time=duration
func fined():
	fine=TICKETS.pick_random()
	fine_time=.91
	flash=1.
# Each fighter explores a small patch, then shifts along a separate bearing
# as the ring closes. Only nearby skirmishes interrupt the patrol.
func patrol(a)->Vector2:
	var base:Vector2=layout.entries[a.number]
	var drift=Vector2.UP.rotated(a.number*2.4+floor((elapsed+a.number*.73)/11.)*1.28)
	var local=base+drift*(29.+phase*3.)
	var edge=zone+Vector2.UP.rotated(a.number*2.4+elapsed*.01)*radius*(.35+.11*(a.number%5))
	var roam=local.lerp(edge,smoothstep(40.,252.,elapsed))
	var safe=zone+(roam-zone).limit_length(maxf(0.,radius*.84-2.))
	return safe.clamp(Vector2.ONE*-178.,Vector2.ONE*178.)

func think(a,dt):
	if a.parry_time>0.:return
	a.next_think-=dt
	if a.next_think>0:return
	a.next_think=randf_range(.115,.205)
	a.defend(false)
	# Summons bypass loot, decoys and zone goals, but use the same rookie
	# approach, strike, guard, dodge, routing and separation below.
	if a.summon_type!="":
		if not a.quarry.active():
			a.walk=Vector3.ZERO
			return
		var goal=a.quarry.position
		var dist=a.position.distance_to(goal)
		var direct=sees(a,a.quarry)
		if direct and duel(a,a.quarry,dist):return
		steer(a,goal,dist,direct,true)
		return
	if a.gear.selected_heal!="" and a.hp<a.gear.max_hp()*.47:a.gear.use_heal()
	var target=closest(a,[8.,10.,12.,19.][phase]+float(a.number%3))
	if a.gear.cheese>0. and target and a.position.distance_squared_to(target.position)>10.:
		target=null
	var distance=999. if target==null else target.position.distance_to(a.position)
	var goal=ground(patrol(a))
	var urgent=a.xz().distance_to(zone)>maxf(radius-4.,radius*.8)
	var flee=a.hp<28. and distance<7. and phase<3 and a.number%3!=0
	var fight=target!=null and not flee and (not urgent or distance<3.)
	if fight and (phase<3 or time>30.) and (not target.human or autoplay):
		if (int(elapsed/5.)+a.number)%4==0 or distance>7.5+phase*.9:fight=false
	var hunt=false
	if not urgent:
		for e in echoes:
			if e.source!=a and a.position.distance_to(e.node.position)<e.source.power(1,"Lure radius")*e.source.gear.reach() and a.number%3!=0:
				goal=e.node.position
				fight=false
				hunt=true
				if a.position.distance_to(goal)<2.1:a.strike()
				break
	var box=nearby(a)
	if box:collect(a,box)
	if not urgent and not hunt and distance>4. and not fight and not flee and radius>18.:
		var limit=529. if a.number%2==1 else 169.
		for c in pickups:
			if c.used:continue
			var d=a.position.distance_squared_to(c.at)
			if d<limit and available(a,c,true) and map_pos(c.at).distance_to(zone)<radius-3.:
				fight=false
				goal=c.at
				limit=d
				hunt=true
	if fight:
		goal=target.position
		if duel(a,target,distance):return
	elif not urgent and not hunt:
		if phase==3 and ((alive<=3 and time<30.) or time<16.):
			var nearest=INF
			for b in fighters:
				if not a.can_hit(b):continue
				var dist=a.position.distance_squared_to(b.position)
				if dist<nearest:
					nearest=dist
					goal=b.position
		elif flee:goal=ground(a.xz()+(a.xz()-target.xz()).normalized()*11.)
	if not fight and not hunt:goal=ground(free_cell(map_pos(goal)))
	steer(a,goal,distance,fight,urgent)

func duel(a,target,distance:float)->bool:
	a.facing=a.flat(target.position-a.position).normalized()
	if a.gear.active in LOOT.CAPES:a.gear.flight.bot(target)
	elif a.gear.active=="drive" and a.gear.police_cd<=0. and elapsed>=3.:a.gear.use_active()
	if a.kind<4 and distance<10. and a.charge>=100. and randf()<.33:a.cast(2)
	if a.kind<4 and distance<8. and randf()<.22:
		var use=0 if a.kind==1 or a.kind==2 else 1
		if a.cds[use]>0 or (a.vibe and a.vibe.p.busy()):use=1-use
		if a.kind!=0 or (use==1 and a.duel.in_bot_range(a,target)):a.cast(use)
	if target.hitting>0 and not target.contact_done and target.covers(a.position,a.MOVES.BODY_RADIUS) and a.guard_until<elapsed and randf()<.45:
		a.guard_until=elapsed+1.24
		if randf()<.45:a.evade(-a.facing)
		else:a.defend(true)
	elif distance<a.opener_range()+.12:
		if a.hitting<=0 or randf()<.46:a.strike()
	if distance<1.55:
		a.walk=a.facing.rotated(Vector3.UP,a.angle_bias*1.82)*.65 if distance>1.3 else -a.facing*.53
		return true
	return false

func steer(a,goal:Vector3,distance:float,fight:bool,urgent:bool):
	var dir=a.flat(goal-a.position)
	if dir.length()<.92:a.walk=Vector3.ZERO;return
	if not fight and not ray(a.position+Vector3.UP*.85,goal+Vector3.UP*.85).is_empty():
		dir=route_direction(a,goal,dir)
	else:
		a.path.clear()
	# Avoid snapping to the same grid corner or stacking rivals on the deadline.
	var separation=Vector3.ZERO
	for other in fighters:
		if other==a or not other.active():continue
		var v=a.flat(a.position-other.position)
		if v.length_squared()<1.21:separation+=v.normalized()*(1.1-v.length())*1.6
	a.walk=(dir.normalized()+separation).normalized()
	a.facing=a.walk
	a.want_run=urgent or (fight and distance>5. and a.stamina>26.)
	if a.stamina<12.:a.want_run=false

func route_direction(a,goal:Vector3,direct:Vector3)->Vector3:
	# Share a path search budget between bots. Follow successive points on
	# a cached path between searches, cutting corners only with clear sight.
	var end=map_pos(goal)
	var expired=a.path.is_empty() or a.destination.distance_squared_to(goal)>25. or elapsed>a.renew_at
	if expired and paths_left>0:
		paths_left-=1
		a.path=grid.get_id_path(free_cell(a.xz()),free_cell(end))
		a.destination=goal
		a.path_cursor=1
		a.renew_at=elapsed+randf_range(1.45,2.1)
	if a.path_cursor>=a.path.size():return direct
	var here=a.xz()
	var first=a.path_cursor
	for j in range(first,mini(first+5,a.path.size())):
		if here.distance_squared_to(Vector2(a.path[j]))<1.65:a.path_cursor=j+1
	if a.path_cursor>=a.path.size():return direct
	var next=ground(a.path[a.path_cursor])
	var far=min(a.path_cursor+3,a.path.size()-1)
	while far>a.path_cursor:
		var ahead=ground(a.path[far])
		var side=(ahead-a.position).cross(Vector3.UP).normalized()*.44
		if ray(a.position+Vector3.UP+side,ahead+Vector3.UP+side).is_empty() and ray(a.position+Vector3.UP-side,ahead+Vector3.UP-side).is_empty():
			next=ahead
			break
		far-=1
	return a.flat(next-a.position)

func events(dt):
	time-=dt
	if time<=0 and phase<3:
		phase+=1
		time=LENGTH[phase]
		for bot in fighters:bot.opening=false
		arrived=false
		party=false
		if is_instance_valid(spotlights):spotlights.hide()
		announce(EVENT[phase],2.)
		fx.audio("event")
	if phase==0 and elapsed>16 and not party:
		party=true
		spotlights=fx.party_lights(campus.transforms[2])
		for spot in layout.extras:
			var box=drop(ground(spot),true)
			box.node.rotation.y=layout.headings[spot]
		announce("CAMBRIDGE PARTY!   3X LOOT")
		fx.audio("event")
	var t=clampf(1.-time/LENGTH[phase],0.,1.)
	var old=Vector2.ZERO if phase==0 else layout.stops[phase-1]
	var before=OPENING_RADIUS if phase==0 else RADII[phase-1]
	zone=old.lerp(layout.stops[phase],smoothstep(0.,.94,t))
	radius=lerpf(before,RADII[phase],smoothstep(.08,1.,t))
	if time<0:radius=maxf(.12,RADII[3]+time*.29)
	outside=maxf(0.,player.xz().distance_to(zone)-radius)
	fx.storm(zone,radius,outside)
	for ai in fighters:
		if ai.summon_type=="" and ai.alive and not ai.human and not ai.opening and ai.xz().distance_to(DEST[phase])<9.:
			ai.opening=true
			ai.stats.checkins+=1
			ai.restore(15.)
			ai.gain(28.)
	if not arrived and player.active() and player.xz().distance_to(DEST[phase])<8.:
		arrived=true
		player.gain(28.)
		player.stats.checkins+=1
		player.restore(15.)
		fx.audio("loot")
		announce("CHECKED IN!   +28 ULT")
	match_lighting(smoothstep(80.,248.,elapsed))
	for c in pickups:
		if c.used or c.get("moving",false) or c.at.distance_squared_to(player.position)>4900.:continue
		var n=c.node.beacon
		n.rotation.y=elapsed*1.9
		n.position.y=(.64 if c.loose else .85 if c.id in LOOT.HEALS else 1.42)+sin(elapsed*3.1+c.at.x)*.13
	for i in range(echoes.size()-1,-1,-1):
		var e=echoes[i]
		if elapsed>e.until:
			fx.release(e.node)
			echoes.remove_at(i)
		else:e.node.pose(dt,0.,true,"cast",.6)

func match_lighting(light:float):
	if absf(fx.last_dusk-light)>.024:
		fx.lighting(light)
		campus.set_dusk(light)

func tick(dt):
	campus.rooms.update(player,dt)
	if not survey and not test and not fx.silenced and mode=="game":room_tone.update(self,dt)
	if exploring:
		if not survey:drive(dt)
		player.advance(dt)
		camera_step(dt)
		return
	if tap_left>0.:
		tap_left=maxf(0.,tap_left-dt)
		if tap_left<=.00001:
			tap_left=0.
			tap_target=null
			if web_buttons and mode=="game":start_swing()
	elapsed+=dt
	paths_left=1
	frame_index+=1
	fine_time-=dt
	banner_time-=dt
	flash=maxf(0.,flash-2.4*dt)
	if mode in ["game","upgrade"] and not autoplay and not survey:drive(dt)
	if combo_practice:
		combo_practice.advance(self,dt)
		camera_step(dt)
		return
	if swing_practice:
		swing_practice.advance(self,dt)
		camera_step(dt)
		return
	events(dt)
	office_hours(dt)
	alive=0
	for a in fighters:
		if not a.alive or (mode=="stall" and a==player):continue
		var before=a.xz()
		a.advance(dt)
		a.stats.distance+=a.xz().distance_to(before)
	summons.advance(dt)
	for a in fighters:
		if a.alive and a.summon_type=="":alive+=1
	if mode=="upgrade" and player.alive and not can_choose():leave_loot()
	if mode in ["game","upgrade"]:camera_step(dt)
	if (not player.alive and not test) or alive<=1:
		if mode=="stall":intro.finish()
		place=alive+1 if not player.alive else 1
		won=player.alive and alive<=1
		set_mode("result")
		fx.audio("win" if won else "defeat")
		if won and not test:
			podium.begin(self,finalists())
			hud.hide()
		print("MATCH ",kind," duration=",elapsed," alive=",alive," phase=",phase," won=",won," kills=",kills," position=",player.position)
		if test:
			var report=[]
			for stats in finalists():
				var row=stats.duplicate()
				row.erase("actor")
				report.append(row)
			print("FINALISTS ",JSON.stringify(report))
			test_match+=1
			if alive>1 or not is_finite(player.position.x) or elapsed<6.:
				push_error("Match invariant failed")
				get_tree().quit(1)
			elif test_match>=4:
				print("ALL FOUR MATCHES COMPLETE")
				get_tree().quit()
			else:
				kind=test_match
				start()

func finalists()->Array:
	var rows:=[]
	for a in fighters:
		if a.alive and a.summon_type=="":
			a.stats.survived=elapsed
			rows.append(a.stats)
			break
	for i in range(1,4-rows.size()):rows.append(eliminations[-i])
	return rows

func _physics_process(dt):
	if survey:return
	local_clock+=dt
	if mode=="lan_lobby":return
	if lan_match:
		lan_match.tick(dt)
		return
	if mode in ["intro","stall"]:
		if mode=="stall":
			tick(dt)
			if mode!="stall":return
		if intro.advance(dt):finish_intro()
		return
	if mode=="menu":
		angle+=dt
		preview.rotation.y=PI-.28+sin(angle*.7)*.135
		preview.pose(dt,0.,true,"show",0.)
	elif mode=="result" and podium.visible:
		podium.advance(dt)
		return
	elif mode in ["game","upgrade"]:tick(dt)
	if exploring and mode=="game":
		hud.visible=map_held() or (player.gainer_time>0. and player.model.visible)
		if not hud.visible:return
	if not test:update_hud()

func map_held()->bool:
	return (Input.is_physical_key_pressed(KEY_TAB) or Input.is_joy_button_pressed(0,JOY_BUTTON_BACK))

func update_hud():
	if podium.visible:return
	var d={"mode":mode,"kind":kind,"pad":pad,"total":ROSTER}
	if combo_practice:combo_practice.hud(self,d)
	if swing_practice:swing_practice.hud(self,d)
	if mode=="tour":d.merge(tour.labels())
	if is_instance_valid(player):
		active_marks.clear()
		var way:=Vector2.ZERO
		if not lan_match:
			var goal=ground(DEST[phase])+Vector3.UP*3.5
			way=cam.unproject_position(goal)
			if cam.is_position_behind(goal):
				way=Vector2(34 if cam.to_local(goal).x<0 else 1406,402)
		var active_hits:=0
		for a in fighters:
			if a.hit_chain.source==player:active_hits=maxi(active_hits,a.hit_chain.hits)
			if a!=player and (a.alive if lan_match else a.active() and a.sees_player):active_marks.append(a.xz())
		if loot_dirty:
			heal_marks.clear()
			for c in med_pads:
				if not c.used and not c.get("moving",false):heal_marks.append(map_pos(c.at))
			loot_marks.clear()
			for c in crates:
				if not c.used and not c.get("moving",false):loot_marks.append(map_pos(c.at))
			loot_dirty=false
		var box=upgrade_box if mode=="upgrade" else nearby(player)
		if left_box and left_box!=box:left_box=null
		var gear=player.gear
		if mode=="game" and player.kind==0 and not autoplay:
			var motion=player.model._dylan
			if (player.gainer_time>0. or motion.trick>=0) and player.model.is_visible_in_tree():
				var progress:float=1.-player.gainer_time/player.GAINER_DURATION
				var head:Node3D=player.model.joints.Head
				var mouth:=head.to_global(Vector3(0.,.05,-.084))
				if not cam.is_position_behind(mouth):
					if motion.trick>=0:
						d["quip"]={"progress":motion.trick_progress,"mouth":cam.unproject_position(mouth),
							"anchor":cam.unproject_position(player.position+Vector3.UP*1.25),
							"text":motion.QUIPS[motion.trick]}
					elif progress>.26 and progress<.79:
						d["quip"]={"progress":progress,"mouth":cam.unproject_position(mouth),
							"eye":cam.unproject_position(head.to_global(Vector3(-.045,.115,-.083))),
							"hand":cam.unproject_position(player.model.hand_global())}
			d["web_seeking"]=web_seeking
			d["web_held"]=player.web_committed()
			d["web_chain"]=player.web_chain
			d["grappling"]=player.duel.active
			d["pursuit"]=player.duel.pursuit
			d["can_drop"]=player.duel.can_stomp(player)
			d["queued_leg"]=player.duel.queued_leg>0.
			if is_instance_valid(grapple_mark) and not web_seeking:
				var aim:Vector3=player.duel.point(grapple_mark)
				if not cam.is_position_behind(aim):d["grapple_point"]=cam.unproject_position(aim)
			if web_target.is_finite() and not cam.is_position_behind(web_target):
				d["web_point"]=cam.unproject_position(web_target)
		var mark=null
		if player.kind==1 and (player.heel_cast or player.charge>=99.99):
			mark=player.heel_cast.target if player.heel_cast else player.twister_target()
			if is_instance_valid(mark) and mark.active() and sees(player,mark) and not cam.is_position_behind(mark.position):
				d["twister_lock"]=cam.unproject_position(mark.position+Vector3.UP*(mark.bar_height+.36))
		if gear.active=="drive" and gear.police_cd<=0.:
			mark=summons.target(player)
			if mark:
				d["lock"]=cam.unproject_position(mark.position+Vector3.UP*(mark.bar_height+.36))
				d["mark"]=NAMES[mark.kind] if mark.kind<4 else "ROOKIE %02d"%(mark.number+1)
		d.merge({"levels":player.levels,"webs":player.webs,"upgrade":upgrade_box,"selected":selection,"left":left_box!=null})
		d.merge({"gear":gear,"box":box,"heals":heal_marks,"ego":ego_death,"hp":player.hp,"stamina":player.stamina,"charge":player.charge,"cds":player.cds,
			"ult":player.ult,"ult_age":player.ult_age,"living":alive,"kills":kills,"stats":player.stats,"elapsed":elapsed,"event":EVENT[phase],
			"time":maxf(0.,time),"distance":roundi(player.xz().distance_to(DEST[phase])),
			"waypoint":way,"pos":player.xz(),"yaw":yaw,"goal":DEST[phase],"zone":zone,"radius":radius,"bots":active_marks,
			"active_site":phase if phase<3 else 6,"sites":campus.sites,"layout_id":campus.layout_id,"limit":LIMIT,
			"roads":campus.neighborhood.network,"walks":campus.walks,"piazza":campus.neighborhood.offset+Vector2(-37,-11),
			"party_pos":DEST[2],"exploring":exploring,"big_map":mode!="upgrade" and map_held(),
			"chests":loot_marks,"banner":banner if banner_time>0 else "","fine":fine if fine_time>0 else "",
			"flash":flash,"won":won,"place":place,"buff":player.buff,"party":party,
			"obstacles":campus.obstacles,"links":active_hits,"parried":player.parry_time})
	if lan_match:lan_match.hud(d)
	hud.data=d
	hud.queue_redraw()

func snap(label):
	update_hud()
	for i in 6:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	img.save_png("/private/tmp/aepuah-"+label+".png")
	print("GODOT CAPTURE ",label," fps=",Engine.get_frames_per_second()," calls=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
# Run the same gameplay code on fixed timesteps for reproducible Metal captures.
func survey_step(n):
	for i in n:
		local_clock+=1./60.
		tick(1./60.)
		fx._physics_process(1./60.)
		fx.action_fx._physics_process(1./60.)
		fx.afterimages._physics_process(1./60.)

func stage_survey():
	finish_intro()
	START=ground(map_pos(lobby))
	player.position=START
	yaw=0.
	player.rotation.y=0.
	player.facing=Vector3.FORWARD
	set_mode("game")
	fx.set_physics_process(false)
	fx.action_fx.set_physics_process(false)
	fx.afterimages.set_physics_process(false)
	for a in fighters:
		a.next_think=100.
		a.walk=Vector3.ZERO
	survey_step(10)

func photo_tour():
	preview.pose(.01,0.,true,"show",0.)
	await snap("menu")
	start()
	var times=[.6,1.92,3.68,5.36,7.04,8.8,10.1]
	for i in times.size():
		while intro.elapsed<times[i]:intro.advance(1./60.)
		await snap("intro"+str(i))
	finish_intro()
	await snap("arrival")
	stage_survey()
	await snap("quad")
	pitch=-.30
	var rival=fighters[4]
	rival.position=player.position+Vector3(.60,0,-1.55)
	rival.facing=Vector3.BACK
	rival.rotation.y=PI
	survey_step(3)
	player.strike()
	survey_step(7)
	player.buffer_follow()
	await snap("tell")
	survey_step(6)
	await snap("hit")
	while player.combo<3 and player.hitting>0:
		survey_step(1)
		await get_tree().physics_frame
	survey_step(10)
	await snap("squat")
	survey_step(9)
	await snap("throw")
	survey_step(12)
	await snap("combo")
	survey_step(38)
	player.stamina=100.
	rival.position=player.position+Vector3(.5,0,-1.55)
	rival.shove=Vector3.ZERO
	rival.velocity=Vector3.ZERO
	rival.strike()
	survey_step(9)
	player.defend(true)
	survey_step(15)
	player.defend(false)
	await snap("parry")
	survey_step(59)
	player.jump()
	survey_step(9)
	await snap("jump")
	player.evade(Vector3.LEFT)
	survey_step(13)
	await snap("airdash")
	player.strike()
	survey_step(18)
	await snap("airhit")
	survey_step(57)
	player.evade(Vector3.RIGHT)
	survey_step(17)
	await snap("roll")
	survey_step(24)
	yaw=.36
	pitch=.44
	camera_step(0.)
	player.cast(0)
	survey_step(19)
	await snap("swing")
	player.release_web()
	set_mode("pause")
	await snap("pause")
	set_mode("game")
	for a in fighters:a.next_think=0.
	for i in 100:
		survey_step(1)
		update_hud()
		await get_tree().process_frame
	print("STABLE FPS ",Engine.get_frames_per_second())
	elapsed=57.
	time=8.
	var entrance=campus.neighborhood.chosen[0]
	for entry in [["storm",33.],["deepstorm",48.],["bibber",0.]]:
		player.position=entrance*Vector3(0,.18,18.+entry[1])
		player.position.x=clampf(player.position.x,-LIMIT,LIMIT)
		player.position.z=clampf(player.position.z,-LIMIT,LIMIT)
		player.velocity=Vector3.ZERO
		player.fine_tick=.3
		yaw=atan2(entrance.basis.z.x,entrance.basis.z.z)
		survey_step(3)
		flash=0.
		banner_time=0.
		await snap(entry[0])
	for k in [1,2,3]:
		kind=k
		menu()
		preview.pose(.01,0.,true,"show",0.)
		await snap("menu"+str(k))
		start()
		stage_survey()
		pitch=-.34
		fighters[4].position=player.position+Vector3(.42,0,-1.60)
		fighters[4].rotation.y=PI
		fighters[4].facing=Vector3.BACK
		player.strike()
		survey_step(7)
		player.buffer_follow()
		await snap("aim"+str(k))
		while player.combo<3 and player.hitting>0:
			survey_step(1)
			await get_tree().physics_frame
		survey_step(10)
		await snap("windup"+str(k))
		while not player.contact_done:survey_step(1)
		survey_step(4)
		await snap("finish"+str(k))
		survey_step(40)
		fighters[4].hp=100.
		fighters[4].position=player.position+Vector3(1.,0,-3.)
		fighters[4].rotation.y=PI
		fighters[4].facing=Vector3.BACK
		player.cast(0)
		survey_step(10)
		await snap("power"+str(k))
		survey_step(31)
		player.cast(1)
		survey_step(12)
		await snap("secondary"+str(k))
		survey_step(47)
		player.charge=100.
		player.cast(2)
		survey_step(16)
		banner_time=0.
		await snap("ultimate"+str(k))
	elapsed=118.
	phase=1
	time=22.
	player.position=campus.position+Vector3(-30,.15,4)
	yaw=.63
	pitch=-.1
	fighters[1].position=campus.position+Vector3(-39,.12,0)
	survey_step(60)
	banner_time=0.
	await snap("piazza")
	get_tree().quit()

func office_hours(dt):
	# The Registrar stamps an announced spot, letting everyone escape the circle.
	if elapsed<32.:return
	if not is_instance_valid(challenge):
		challenge=fx.registrar()
		challenge.position=campus.position+Vector3(6,4,9)
		announce("THE REGISTRAR IS HERE!")
		fx.audio("roar",-6)
		creature_cd=3.
	creature_cd-=dt
	creature_t+=dt
	var near=null
	var d=500.
	for b in fighters:
		if not b.active() or b.summon_type!="":continue
		var dist=challenge.position.distance_to(b.position)
		if dist<d:
			near=b
			d=dist
	if near==null:return
	var here=challenge.position
	challenge.look_at(Vector3(near.position.x+.01,here.y,near.position.z),Vector3.UP,true)
	challenge.rotate_z(sin(creature_t*2.)*.13)
	if creature_life>0.:
		creature_life-=dt
		challenge.position.y=3.4+sin(creature_t*10.)*.2
		if creature_life<=0.:
			fx.burst(warning_pos,Color("ff3561"),19)
			fx.ring(warning_pos,3.7,Color("ff1f56"),.42)
			fx.beam(challenge.position,warning_pos,Color("ff3658"),.25,.29)
			for a in fighters:
				if a.active() and a.summon_type=="" and a.position.distance_to(warning_pos)<3.6 and a.invul<=0 and a.position.y<1.:
					a.fined(10.)
			creature_cd=6.8
	elif d>9.:
		challenge.position=here.move_toward(near.position+Vector3.UP*3.9,5.3*dt)
		challenge.position.y=3.35+.43*sin(creature_t*2.15)
	elif creature_cd<=0:
		creature_life=1.58
		warning_pos=ground(near.xz())
		fx.ring(warning_pos,3.6,Color("ff103e"),1.59,true,true)
		fx.ring(warning_pos,3.6,fx.GOLD,1.58,false,true)
		if player.position.distance_to(warning_pos)<8.:
			announce("DODGE THE FINE!",1.3)
			fx.audio("roar",-5,1.15)
	else:challenge.position.y=3.45+.43*sin(creature_t*2.15)
