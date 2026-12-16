extends SceneTree
## Metal renders from real tour, free walk and combat modes.
var g
var failures:=[]
var out:String
func _initialize():call_deferred("run")

func capture(id:String)->Image:
	g.campus.rooms.focus(g.cam.position,true)
	for j in 3:await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if im.save_jpg(out+id+".jpg",.965)!=OK:failures.append(id)
	return im

func tab(pressed:bool):
	var event:=InputEventKey.new()
	event.keycode=KEY_TAB
	event.physical_keycode=KEY_TAB
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame

func run():
	out=ProjectSettings.globalize_path("res://../previews/fixed/center/town/")
	DirAccess.make_dir_recursive_absolute(out)
	seed(86243)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.fx.music.stop()
	g.fx.silenced=true
	g.start(true)
	await capture("arrival")
	await physics_frame
	await tab(true)
	if g.mode!="game" or not g.hud.visible or not g.hud.data.get("big_map",false):failures.append("walk map")
	await capture("walk-map")
	await tab(false)
	if g.hud.visible:failures.append("map close")
	g.menu()
	g.command("tour")
	g.survey=true
	g.hud.hide()
	var sheet:=Image.create(960,1440,false,Image.FORMAT_RGB8)
	var original:=Image.create(960,1260,false,Image.FORMAT_RGB8)
	for i in g.tour.STOPS.size():
		for j in 3:
			g.tour.select(g.cam,i,j)
			var im:=await capture(g.tour.STOPS[i][1]+str(j))
			im.resize(320,180,Image.INTERPOLATE_LANCZOS)
			if i<7:original.blit_rect(im,Rect2i(0,0,320,180),Vector2i(j*320,i*180))
			else:sheet.blit_rect(im,Rect2i(0,0,320,180),Vector2i(j*320,(i-7)*180))
	original.save_jpg(out+"homes.jpg",.963)
	sheet.save_jpg(out+"tour.jpg",.963)
	for pose in [
		["orchard",Vector3(18,1.64,-10.0),Vector3(26,2.15,-22.0),57.],
		["stalls",Vector3(-28,1.68,-14.0),Vector3(-25,1.9,-22.0),63.],
		["plaza",Vector3(35,45,-40.0),Vector3(0,0,1.0),56.],
		["crossing",Vector3(1.7,1.83,-48.0),Vector3(-.37,4.,-93.0),55.],
		["main",Vector3(-2.5,4.33,-38.0),Vector3(.7,3.16,-4.0),55.],
		["cypress",Vector3(-112.,2.1,-104.8),Vector3(-164.,6.41,-105.5),52.],
		["park",Vector3(1.42,1.56,-11.0),Vector3(-.1,2.8,0.0),61.],
		["gallery",Vector3(-63.,2.07,0.0),Vector3(-35.,4.03,11.0),64.],
		["hall",Vector3(1.23,1.75,-82.5),Vector3(0,5.,-132.0),58.],
		["late",Vector3(-39,2.,-10.0),Vector3(-23,2.,-20.0),54.],
		["sunset",Vector3(-.24,13.,-39.0),Vector3(0,3.39,-2.0),54.]
	]:
		if pose[0]=="late":g.command("lighting")
		g.cam.position=pose[1]
		g.cam.look_at(pose[2])
		g.cam.fov=pose[3]
		await capture(pose[0])
	g.menu()
	g.survey=false
	g.kind=1
	g.start()
	g.finish_intro()
	await physics_frame
	await tab(true)
	if g.mode!="game" or not g.hud.visible or not g.hud.data.get("big_map",false):failures.append("match map")
	await capture("match-map")
	await tab(false)
	if g.hud.data.big_map:failures.append("match map close")
	print("REVIEW CHECKS 4 failed ",failures)
	g.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
