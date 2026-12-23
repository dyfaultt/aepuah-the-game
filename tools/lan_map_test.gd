extends SceneTree
## A sparse room catches any accidental use of hero kind for spectator slots.
## Run with Godot --headless --path game --script ../tools/lan_map_test.gd
const Match=preload("res://lan_match.gd")
const LanMap=preload("res://lan_map.gd")
var checks:=0
var failures:=[]

func _initialize():call_deferred("run")

func expect(ok:bool,label:String):
	checks+=1
	if not ok:failures.append(label)

func key(code:int,down:bool):
	var event:=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.lan.hosting=true
	g.kind=2
	for hero in [1,2,3]:g.lan.players[hero]={"hero":hero,"ready":true}
	var m:=Match.new()
	g.lan_match=m
	g.start()
	m.countdown=0.
	m.waiting=false
	var radar=g.hud.radar
	expect(m.watching==1 and g.player==g.fighters[1],"local slot differs from kind")
	g.fighters[0].position=g.ground(Vector2(-121,-151))
	g.player.position=g.ground(Vector2(15,-10))
	g.fighters[2].position=g.ground(Vector2(16,-10))
	g.update_hud()
	await process_frame
	expect(radar.visible and radar.get_rect()==radar.MINI,"initial minimap")
	expect(radar.project(g.player.xz())==radar.origin,"minimap tracks local fighter")
	expect(LanMap.bearing(Vector2.UP)=="N" and LanMap.bearing(Vector2.RIGHT)=="E","north and east")
	expect(LanMap.bearing(Vector2(-1,1))=="SW" and LanMap.bearing(Vector2.ZERO)=="HERE","diagonal and coincident positions")
	var map:=LanMap.new()
	map._placed.append(radar.origin)
	var close:=map._separate(radar.origin+Vector2.RIGHT,radar.MINI,false)
	expect(close.x>radar.origin.x+14. and close.y==radar.origin.y,"near dot clears the arrow without changing bearing")
	var first:=map._on_rim(radar.origin,Vector2.UP)
	var second:=map._on_rim(radar.origin,Vector2.UP)
	expect(first.distance_to(second)>16. and radar.get_rect().has_point(second),"far rivals sharing a bearing remain distinct")
	var image=radar.texture
	key(KEY_TAB,true)
	g.update_hud()
	await process_frame
	expect(g.hud.data.big_map and radar.get_rect()==radar.LAN_FULL,"hold Tab for full city")
	expect(radar.project(Vector2.ZERO)==radar.LAN_FULL.get_center(),"center on fountain")
	expect(g.hud.data.sites.size()==15 and LanMap.nearest(Vector2.ZERO,g.hud.data.sites)==8,"15 landmarks include Orange Circle")
	for a in g.fighters:
		expect(radar.get_rect().has_point(radar.project(a.xz())),"fighter on map %d"%a.kind)
	expect(radar.texture==image,"reuse street texture")
	key(KEY_TAB,false)
	g.player.alive=false
	m._next_view()
	g.update_hud()
	await process_frame
	var index:int=m.watching
	var viewed=g.fighters[index]
	expect(radar.visible and radar.project(viewed.xz())==radar.origin,"spectator minimap follows survivor")
	key(KEY_TAB,true)
	g.update_hud()
	await process_frame
	expect(m.watching==index and radar.get_rect()==radar.LAN_FULL,"Tab keeps the same spectator target")
	key(KEY_TAB,false)
	key(KEY_SPACE,true)
	key(KEY_SPACE,false)
	g.update_hud()
	await process_frame
	expect(m.watching!=index and g.fighters[m.watching].alive,"Space switches survivor")
	expect(radar.project(g.fighters[m.watching].xz())==radar.origin,"follow new target")
	m._menu(true)
	g.update_hud()
	await process_frame
	expect(not radar.visible,"menu hides map")
	expect(g.hud.targets.has("lan_stats") and g.hud.targets.has("lan_graphics"),"clickable performance controls")
	g.leave_lan()
	g.start(true)
	key(KEY_TAB,true)
	g.update_hud()
	await process_frame
	expect(radar.visible and radar.get_rect()==radar.FULL and not g.hud.data.has("lan"),"solo atlas restored")
	key(KEY_TAB,false)
	print("LAN MAP CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
