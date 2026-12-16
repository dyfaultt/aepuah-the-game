extends SceneTree
## Companion entrance finder for the photographed layout. This file lives
## outside res:// and is never included in the exported game.
const LAYOUT=2841031568
const PLACES:=[
	["memorial","Memorial Hall"],["library","Leatherby Libraries"],
	["grand","Chapman Grand"],["court","Chapman Court"],
	["bibber","Van Bibber"],["garage","Railway workshop"],
	["villa","Villa"],["cambridge","Cambridge"],["hell","Hell House"],
	["dodge","Dodge College"],["market","Citrus Liquor & Market"],
	["depot","Orange depot"],["soda","Citrus Soda Fountain"],
	["antiques","Orchard Antique Mall"],["park","Recreation park"],
	["boulevard","Orange Plaza"]]
class GuideKeys extends Node:
	var g
	var entries:=[]
	var digits:=""
	var cursor:=-1
	var places:={}
	var on_walk:=false
	var last_target:=Vector3.ZERO
	var original_title:=""
	func setup(game):
		g=game
		original_title=get_window().title
		var sites:Dictionary=g.campus.rooms.sites
		for addr in PLACES:
			append_place(entries.size()+1,addr[0],addr[1])
		for i in g.campus.neighborhood.lots.size():
			var id:="home%02d"%i
			append_place(308+i*7,id,sites[id].rooms.back().name)
	func append_place(number:int,id:String,label:String):
		places[number]=entries.size()
		entries.append([number,id,label])
	func enabled()->bool:
		return g.exploring and g.mode=="game" and g.campus.layout_id==LAYOUT
	func _process(_delta):
		var active:=enabled()
		if on_walk==active:return
		on_walk=active
		digits=""
		get_window().title="Orange on foot   ·   Type a map number and press Return    /    [ ] switch stops" if active else original_title
	func _input(event):
		if not event is InputEventKey or not event.pressed or event.echo:return
		if event.meta_pressed or event.ctrl_pressed or event.alt_pressed:return
		var code:int=event.keycode if event.keycode else event.physical_keycode
		# Keep V tied to the photographed map if the player changes fighters.
		if code==KEY_V and g.mode=="menu" and g.campus.layout_id==LAYOUT:
			cursor=-1
			return
		if not enabled():return
		if code==KEY_BRACKETLEFT or code==KEY_BRACKETRIGHT:
			var dir:=1 if code==KEY_BRACKETRIGHT else -1
			var next:=cursor+dir
			if cursor<0 and dir<0:next=-1
			arrive(posmod(next,entries.size()))
		elif code==KEY_ENTER or code==KEY_KP_ENTER:
			if places.has(int(digits)):
				arrive(places[int(digits)])
			else:
				digits=""
				get_window().title="Use 1–16 or a bungalow number from the photo map"
		elif code==KEY_BACKSPACE:
			digits=""
			get_window().title="Orange on foot   ·   Type a map number and press Return"
		elif (code>=KEY_0 and code<=KEY_9) or (code>=KEY_KP_0 and code<=KEY_KP_9):
			var n:int=code-KEY_0 if code<=KEY_9 else code-KEY_KP_0
			if digits.length()>=3:digits=""
			digits+=str(n)
			get_window().title="Orange on foot    /    "+digits+"    ·    Return to visit"
		else:return
		get_viewport().set_input_as_handled()
	func arrive(index:int):
		digits=""
		cursor=index
		var addr:Array=entries[index]
		# Use the outdoor beginnings of the actual two-way walk tests.
		var at:=Vector3(0.,.03,157.33)
		var target:=Vector3(0.,0.,169.)
		var pitch:=-.061
		if addr[1]!="boulevard":
			var site:Dictionary=g.campus.rooms.sites[addr[1]]
			at=site.frame*site.routes[0][0]
			target=site.frame*site.routes[0][1]
			# Allow space to see the facade, then approach on the same line.
			var step_back:={"memorial":16.,"library":.23,"grand":3.3,"court":3.1,
				"bibber":2.22,"cambridge":2.8,"hell":4.2,"dodge":4.8}
			if step_back.has(addr[1]):
				at+=(at-target).slide(Vector3.UP).normalized()*float(step_back[addr[1]])
				pitch=.185 if addr[1] in ["memorial","library","grand","court","dodge"] else .034
			if addr[1]=="villa":
				at=site.frame*Vector3(0.,0.,12.14)
				target=site.frame*Vector3(0.,0.,4.)
				pitch=.018
		last_target=at
		var player=g.player
		player.mantle.reset()
		player.walk=Vector3.ZERO
		player.velocity=Vector3.ZERO
		player.shove=Vector3.ZERO
		player.dash_buffer=0.
		player.dodge=0.
		player.air_dash=false
		player.airtime=0.
		player.position=at+Vector3.UP*.058
		player.facing=(target-at).slide(Vector3.UP).normalized()
		g.yaw=atan2(-player.facing.x,-player.facing.z)
		g.pitch=pitch
		g.mouse_ready=false
		g.campus.rooms.focus(at+Vector3.UP*1.62,true)
		g.camera_step(0.)
		get_window().title="%02d    /    %s    ·    Orange on foot"%[addr[0],addr[2]]
var g
var keys
func _initialize():call_deferred("run")
func key(code:int):
	var e:=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
# Test the shortcut under normal game physics, from actual W-down to
# W-up. The independent free-walk runner also tests interior paths.
func forward(pressed:bool):
	var event:=InputEventKey.new()
	event.pressed=pressed
	event.keycode=KEY_W
	event.physical_keycode=KEY_W
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func walk_inside(site:Dictionary,number:int):
	var start:Vector3=g.player.position
	var dir:Vector3=g.player.facing
	var distance:=100.
	for door in site.doors:
		if not door.outside:continue
		var aim:Vector3=(door.at-start).slide(Vector3.UP)
		if aim.dot(dir)>0 and absf(aim.dot(dir.cross(Vector3.UP)))<door.width*.42:
			distance=minf(distance,aim.dot(dir))
	if distance>=100.:
		print("MISALIGNED ",number," ",site.id)
		return false
	forward(true)
	var done:=false
	for i in ceili(60.*(distance+1.)/5.65)+36:
		await physics_frame
		if (g.player.position-start).dot(dir)>distance+.341:
			done=true
			break
	forward(false)
	for i in 6:await physics_frame
	print("ENTRY ",number," ",site.id," inside=",done," progressed=",snappedf((g.player.position-start).dot(dir),.01)," door=",snappedf(distance,.01))
	return done

func run():
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	keys=GuideKeys.new()
	root.add_child(keys)
	keys.setup(g)
	if g.campus.layout_id!=LAYOUT or keys.entries.size()!=54:
		push_error("The current project does not match the photo map.")
		quit(1)
		return
	if "--check-guide" not in OS.get_cmdline_user_args():return
	g.fx.music.stop()
	g.fx.silenced=true
	await process_frame
	key(KEY_V)
	await physics_frame
	if not keys.enabled():
		push_error("Could not enter solo walk.")
		quit(1)
		return
	var bad:=0
	var args:=OS.get_cmdline_user_args()
	var capture:=args.find("--photos")
	var out:=""
	if capture>=0 and capture+1<args.size():
		out=args[capture+1].path_join("arrivals")
		DirAccess.make_dir_recursive_absolute(out)
	for i in keys.entries.size():
		var addr:Array=keys.entries[i]
		for ch in str(addr[0]):key(KEY_0+int(ch))
		key(KEY_ENTER)
		for j in 18:await physics_frame
		var error:float=(g.player.position-keys.last_target).slide(Vector3.UP).length()
		var landed:bool=keys.cursor==i and error<.32 and g.player.is_on_floor() and absf(g.player.position.y-keys.last_target.y)<.42
		print("ARRIVAL ",addr[0]," ",addr[1]," grounded=",landed," error=",error," position=",g.player.position)
		if not landed:bad+=1
		if not out.is_empty():
			await process_frame
			RenderingServer.force_draw(false)
			var path:=out.path_join("%02d-%s.jpg"%[i+1,addr[1]])
			if root.get_texture().get_image().save_jpg(path,.942)!=OK:bad+=1
		if "--enter" in args and addr[1] not in ["boulevard","park"]:
			if not await walk_inside(g.campus.rooms.sites[addr[1]],addr[0]):bad+=1
	key(KEY_BRACKETRIGHT)
	if keys.cursor!=0:bad+=1
	key(KEY_BRACKETLEFT)
	if keys.cursor!=53:bad+=1
	key(KEY_ESCAPE)
	key(KEY_M)
	await process_frame
	if g.mode!="menu":bad+=1
	key(KEY_3)
	key(KEY_V)
	await physics_frame
	if not keys.enabled() or g.player.kind!=2:bad+=1
	print("GUIDE entries=",keys.entries.size()," failures=",bad)
	quit(1 if bad else 0)
