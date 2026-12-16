extends SceneTree
## Send real viewport events so held mouse state is checked across a live choice.
var game
var errors:=[]
var checks:=0

func _initialize():call_deferred("run")

func expect(ok,why):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func send(event):
	game.survey=false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	game.drive(1./60.)
	game.survey=true

func mouse(button,down,point):
	var event:=InputEventMouseButton.new()
	event.position=game.hud.get_viewport_transform()*point
	event.global_position=event.position
	event.button_index=button
	event.pressed=down
	send(event)

func strafe(down):
	var event:=InputEventKey.new()
	event.physical_keycode=KEY_D
	event.keycode=KEY_D
	event.pressed=down
	send(event)

func run():
	seed(19997)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	await physics_frame
	game.kind=1
	game.start()
	game.stage_survey()
	var player=game.player
	var box=game.crates.front()
	player.position=box.at
	game.collect(player,box)
	game.collect(player,box)
	await process_frame
	await process_frame
	expect(game.mode=="upgrade" and game.hud.targets.has("level1"),"clickable upgrade card")
	var point=game.hud.targets.get("level1",Rect2()).get_center()
	strafe(true)
	expect(player.walk.length()>.95 and game.selection==0,"D strafes while choosing")
	strafe(false)
	mouse(MOUSE_BUTTON_RIGHT,true,point)
	expect(player.guard and game.mode=="upgrade","guard without choosing")
	mouse(MOUSE_BUTTON_RIGHT,false,point)
	expect(not player.guard,"release guard")
	player.begin_beat(1)
	player.hitting=player.hit_length*.7
	mouse(MOUSE_BUTTON_LEFT,true,point)
	expect(box.used and game.mode=="game" and player.levels==[1,2,1],"click spent chapter on second power")
	expect(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT),"click still held in combat")
	game.drive(1./60.)
	expect(not player.queued and player.cds[1]==0.,"held UI click neither chains nor casts")
	mouse(MOUSE_BUTTON_LEFT,false,point)
	mouse(MOUSE_BUTTON_LEFT,true,point)
	expect(player.queued,"fresh click queues follow-up")
	expect(player.levels==[1,2,1],"second click before redraw cannot spend another chapter")
	mouse(MOUSE_BUTTON_LEFT,false,point)
	print("CHAPTER INPUT CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
