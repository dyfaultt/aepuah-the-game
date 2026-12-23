extends "res://hud.gd"
## Reuse the roster's portraits, type, hotkeys and click targets. The session
## owns all choices once connected, including swaps and the ready locks.
signal back

var session
var preferred := 0
var ip := LineEdit.new()
var discovery := preload("res://lan_discovery.gd").new()
var manual := false
var selected_ip := ""
var joining := ""
var _pulse := 0.

func setup(network):
	session = network
	# Headless test instances exercise real sockets without advertising to Wi-Fi.
	discovery.loopback_only = DisplayServer.get_name()=="headless"
	add_child(discovery)
	discovery.changed.connect(_rooms_changed)
	session.changed.connect(_refresh)
	visibility_changed.connect(_refresh)
	command.connect(_act)
	ip.position = Vector2(639,614)
	ip.size = Vector2(411,62)
	ip.max_length = 45
	ip.placeholder_text = "Host IP address"
	ip.clear_button_enabled = true
	ip.add_theme_font_override("font",body)
	ip.add_theme_font_size_override("font_size",24)
	ip.add_theme_color_override("font_color",LIGHT)
	ip.add_theme_color_override("font_placeholder_color",GHOST)
	ip.add_theme_color_override("caret_color",MINT)
	var field := StyleBoxFlat.new()
	field.bg_color = INK
	field.border_color = Color("576490")
	field.set_border_width_all(2)
	field.content_margin_left = 20
	field.content_margin_right = 16
	ip.add_theme_stylebox_override("normal",field)
	var focus := field.duplicate()
	focus.border_color = MINT
	focus.draw_center = false
	ip.add_theme_stylebox_override("focus",focus)
	ip.focus_entered.connect(queue_redraw)
	ip.focus_exited.connect(queue_redraw)
	add_child(ip)
	_refresh()

func _refresh():
	if not is_visible_in_tree():
		discovery.stop()
		manual = false
	elif session.state == "offline":
		discovery.browse()
	elif session.hosting and session.state == "lobby":
		discovery.advertise(session.room_name,session.players.size())
	else:
		discovery.stop()
	ip.visible = manual and session.state == "offline"
	if not ip.is_visible_in_tree():ip.release_focus()
	_rooms_changed()

func _rooms_changed():
	# Keep the same room selected as replies arrive in different orders.
	var rooms := discovery.rooms
	var current := rooms.find_custom(func(r):return r.ip == selected_ip)
	if current < 0 or rooms[current].count >= session.CAPACITY:
		var available := rooms.find_custom(func(r):return r.count < session.CAPACITY)
		if available >= 0:selected_ip = rooms[available].ip
		elif current < 0:selected_ip = "" if rooms.is_empty() else rooms[0].ip
	set_process(is_visible_in_tree() and session.state == "offline" and not manual and rooms.is_empty())
	targets.clear()
	queue_redraw()

func _process(dt):
	_pulse = fmod(_pulse+dt,1.5)
	queue_redraw()

func _room_index()->int:
	return discovery.rooms.find_custom(func(r):return r.ip == selected_ip)

func _act(key:String):
	ip.release_focus()
	match key:
		"back":
			if session.state != "offline":
				manual = false
				session.leave()
			elif manual:
				manual = false
				session.message = ""
				_refresh()
			else:back.emit()
		"host":
			if session.state == "offline":session.host(preferred)
		"manual":
			manual = not manual
			session.message = ""
			_refresh()
			if manual:
				ip.grab_focus()
				ip.select_all()
		"previous","next":
			if not discovery.rooms.is_empty():
				var delta := 1 if key == "next" else -1
				selected_ip = discovery.rooms[posmod(_room_index()+delta,discovery.rooms.size())].ip
		"join":
			if session.state != "offline":return
			if manual:
				joining = ip.text.strip_edges()
				if joining.is_empty():ip.grab_focus()
				else:session.join_host(joining,preferred)
			elif _room_index() >= 0:
				var room:Dictionary = discovery.rooms[_room_index()]
				if room.count >= session.CAPACITY:return
				joining = room.name
				session.join_host(room.ip,preferred)
		"ready":
			if session.state == "lobby":session.toggle_ready()
		_:
			if key.begins_with("pick"):
				var hero := int(key.right(1))
				if session.state == "offline":preferred = hero
				elif session.state == "lobby":session.choose(hero)
	queue_redraw()

func _input(event:InputEvent):
	if not is_visible_in_tree() or not session:return
	if event is InputEventMouseMotion:
		queue_redraw()
		return
	if not event is InputEventKey or not event.pressed or event.echo:return
	var k:int = event.keycode
	var action := ""
	if k == KEY_ESCAPE:action = "back"
	elif k in [KEY_ENTER,KEY_KP_ENTER]:
		action = "join" if session.state == "offline" else "ready"
	elif ip.has_focus():return
	elif k == KEY_J and session.state == "offline":action = "manual"
	elif k == KEY_H:action = "host"
	elif k in [KEY_LEFT,KEY_RIGHT] and session.state == "offline" and not manual:
		action = "previous" if k == KEY_LEFT else "next"
	elif k == KEY_SPACE:action = "ready"
	elif k in [KEY_1,KEY_2,KEY_3,KEY_4]:action = "pick%d"%(k-KEY_1)
	else:return
	get_viewport().set_input_as_handled()
	if action:_act(action)

func _draw():
	if not session:return
	_begin_draw()
	var lobby:bool = session.state == "lobby"
	var connecting:bool = session.state == "connecting"
	var mine:Dictionary = session.players.get(session.local_id,{})
	var selected:int = mine.get("hero",preferred)
	var locked:bool = mine.get("ready",false)
	var accent:Color = COLORS[selected]
	draw_rect(Rect2(0,0,1440,810),Color("111638"))
	_poly([0,0,1020,0,0,491],Color("232458"))
	_poly([0,0,805,0,0,241],Color("433385"))
	_poly([0,296,710,0,789,0],Color("6546c9"))
	draw_texture_rect(dot_tile,Rect2(0,0,1440,510),true,Color(1,1,1,.085))
	_type("PLAY WITH FRIENDS",92,77,69,LIGHT,505,false,9,.28,-.025)
	_stamp(session.room_name if lobby else "1–%d PLAYERS"%session.CAPACITY,627,56,214,LEMON)
	var hint := "Practice alone or play across the city with friends on the same Wi-Fi."
	var exit_title := "BACK" if manual else "SOLO MENU"
	if connecting:
		hint = "Connecting to the host. Your fighter will be reserved automatically."
		exit_title = "CANCEL"
	elif lobby:
		hint = "You’re playing as %s. "%NAMES[selected].capitalize()
		hint += "Your choice is locked. Unready to switch." if locked else "Click a portrait to switch, then ready up."
		exit_title = "CLOSE LOBBY" if session.hosting else "LEAVE"
		_type("%d / %d CONNECTED"%[session.players.size(),session.CAPACITY],1000,77,24,MINT,212,true)
	_copy(hint,98,147,21,LIGHT,false,1050)
	_type("LAN %d    /    FULL CITY"%session.PROTOCOL,1243,147,19,MINT,213,true)
	_button("back",exit_title,1127,50,232,49,"ESC",52,true)
	for i in 4:
		var owner := 0
		if lobby:
			for id in session.players:
				if session.players[id].hero == i:owner = id
		_card(i,owner,i == selected,not connecting and not locked)
	_poly([0,546,1440,514,1440,810,0,810],INK)
	_poly([0,539,1440,507,1440,514,0,546],accent)
	if lobby:
		_room(locked)
	elif connecting:
		_type("CONNECTING",720,635,47,MINT,490,true)
		_copy(joining,720,703,23,LIGHT,true,530)
	else:
		_connect_options()
	var notice:String = session.message if session.message else discovery.error
	if notice:_copy(notice,720,779,18,LEMON,true,1250)

func _card(hero:int,owner:int,selected:bool,editable:bool):
	var lobby:bool = session.state == "lobby"
	var ready_to_play:bool = owner != 0 and session.players[owner].ready
	var key := "pick%d"%hero
	var clickable := editable and not ready_to_play and not selected
	var focus := clickable and hover == key
	var x := 96. + 324*hero
	var y := 205. - (10 if selected or focus else 0)
	var accent:Color = COLORS[hero]
	var rim := LEMON if selected else LIGHT if focus else MINT if ready_to_play else Color("475075")
	if clickable:targets[key] = Rect2(x-5,190,286,310)
	draw_rect(Rect2(x+5,y+8,284,279),INK)
	draw_rect(Rect2(x-5,y-5,286,286),rim)
	_pic(hero,x,y,276)
	if not (selected or focus or owner):draw_rect(Rect2(x,y,276,276),Color(.05,.065,.22,.4))
	_keycap(str(hero+1),x+30,y+28,41,accent)
	if selected:_stamp("YOUR PICK" if not lobby else "YOU / HOST" if owner==1 else "YOU",x+135,y+11,132,LEMON)
	elif owner == 1:_stamp("HOST",x+167,y+11,100,accent)
	_bar(x-7,y+217,290,61,INK,15)
	_type(NAMES[hero],x+138,y+246,35,accent,252,true)
	if lobby:
		var label := "READY" if ready_to_play else "PICKING" if owner else "OPEN"
		var tint := MINT if ready_to_play else LIGHT if owner else GHOST
		_bar(x+54,y+264,168,34,tint,10)
		_type(label,x+138,y+281,20,INK,151,true)

func _connect_options():
	_type("START A ROOM",98,573,25,GHOST,410)
	_button("host","HOST GAME",92,614,434,63,"H",49,false,MINT)
	_copy("Friends on your Wi-Fi will see your room.",98,717,18,GHOST,false,442)
	draw_line(Vector2(578,558),Vector2(578,735),Color("37416a"),2)
	_type("JOIN BY ADDRESS" if manual else "NEARBY GAMES",639,573,25,GHOST,327)
	var rooms := discovery.rooms
	if manual:
		_button("join","JOIN",1066,614,280,63,"ENTER",75)
	elif rooms.is_empty():
		_bar(636,614,711,63,NAVY,17)
		for i in 3:
			var pulse := .5+.5*cos((_pulse-.18*i)*TAU/1.5)
			draw_circle(Vector2(691+20*i,646),5.+pulse,MINT.lerp(NAVY,(1.-pulse)*.75))
		_type("LOOKING FOR GAMES ON YOUR WI-FI" if not discovery.error else "SEARCH UNAVAILABLE",762,646,25,LIGHT,540)
	else:
		var slot := _room_index()
		if slot < 0:return
		if rooms.size() > 1:
			_button("previous","<",1081,552,70,41,"",0,true)
			_copy("%d / %d"%[slot+1,rooms.size()],1215,573,17,LIGHT,true,112)
			_button("next",">",1276,552,70,41,"",0,true)
		var room:Dictionary = rooms[slot]
		if room.count < session.CAPACITY:
			_button("join","JOIN %s     %d/%d"%[room.name,room.count,session.CAPACITY],636,614,711,63,"ENTER",75)
		else:
			_bar(636,614,711,63,NAVY,17)
			_type("%s    /    ROOM FULL"%room.name,990,646,26,GHOST,637,true)
	_button("manual","FIND NEARBY GAMES" if manual else "JOIN BY ADDRESS",638,697,298,41,"J",42,true)
	if not manual:_copy("Use if your room doesn’t appear.",954,718,16,GHOST,false,392)

func _room(locked:bool):
	var count:int = session.ready_count()
	_type("ROOM NAME",98,573,22,GHOST,430)
	_type(session.room_name,95,632,56,MINT,500)
	_copy("Manual join address    "+session.address,98,708,18,GHOST,false,516)
	var total:int = session.players.size()
	_type("%d / %d READY"%[count,total],690,573,24,GHOST,360)
	var width := 244. / total
	for i in total:
		_bar(1107+i*width,564,width-7,16,MINT if i<count else NAVY,5)
	var title := "UNREADY" if locked else "READY UP"
	var help := "When everyone here is ready, only the chosen fighters spawn."
	if session.hosting and total == 1:
		title = "START PRACTICE"
		help = "Wait for friends to join, or practice alone with your fighter."
	elif session.hosting and not locked:
		if count == total-1:title = "START MATCH"
		if total == session.CAPACITY:
			help = "The room is full. The countdown starts when everyone is ready."
		else:
			help = "Wait until all your friends have joined. Open slots stay empty."
	_button("ready",title,680,607,666,68,"SPACE",82,locked)
	_copy(help,690,715,18,LIGHT,false,652)
