extends Control
## Native canvas overlay. Menus and gameplay share the same angled panels,
## portrait sheet, hotkey glyphs and color vocabulary.
signal command(key: String)
const STOPS := preload("res://locations/tour.gd").STOPS
const LOOT=preload("res://loot.gd")
const HEAL_ICONS=preload("res://art/healing.svg")
const GEAR_ICONS=preload("res://art/loot.svg")
var filter:=ColorRect.new()
var guide:=false
var service_hud:=preload("res://service_hud.gd").new()
var vibe_hud:=preload("res://vibe_hud.gd").new()
var vibe_titles:=preload("res://vibe_titles.gd").new()
var cut_in:=preload("res://ultimate_cut_in.gd").new()
var radar := preload("res://neighborhood_map.gd").new()
var data: Dictionary = {}:
	set(value):
		data = value
		radar.sync(value)
		cut_in.sync(value)
		vibe_titles.sync(value)
		if cut_in.visible:radar.hide()
		if value.mode!="pause":guide=false
		filter.visible=value.mode in ["game","upgrade"] and not value.big_map and (value.gear.trip>0. or value.gear.nightmare>0.)
		self_modulate=Color.WHITE
		if value.mode=="game" and value.gear.fighter.service:
			var link=value.gear.fighter.service
			var opacity:=smoothstep(0.,.12,link.view.age)*(1.-smoothstep(.54,link.duel.RESULT_TIME,link.view.result_age))
			self_modulate=Color(1.,1.,1.,opacity)
			radar.hide()
			cut_in.hide()
			vibe_titles.hide()
			vibe_titles.screen.hide()
			filter.hide()
		if filter.visible:
			var bad:bool=value.gear.nightmare>0.
			var left:float=value.gear.nightmare if bad else value.gear.trip
			filter.material.set_shader_parameter("fear",bad)
			filter.material.set_shader_parameter("amount",smoothstep(0.,.48,left))
			filter.material.set_shader_parameter("t",value.elapsed)

const INK := Color("#10142c")
const NAVY := Color("#1d2545")
const LIGHT := Color("#fffae9")
const LEMON := Color("#ffe434")
const PINK := Color("#ff3360")
const MINT := Color("#50f4aa")
const GHOST := Color("#b9caee")
const SHADE := Color(0.012,0.012,0.077,0.64)
const COLORS := [Color("#ffae25"),Color("#54cdff"),Color("#c9fc42"),Color("#d794ff")]
const NAMES := ["DYLAN J","IGGY","BRAEDEN","DYLAN M"]
const TAGS := ["BEAST MODE","THE HEADLINER","THE STINK WIZARD","THE VIBE CODER"]
const POWERS=preload("res://powers.gd")
const KEEPSAKES=preload("res://art/chapters.svg")
const MOVES=POWERS.NAMES
const HINTS := [
	["Hold to swing. Tap on a rival to grapple.","Uppercut on foot. Stomp in the air.","Chain leaps and recover stamina"],
	["Knock them back with a note","Send out a singing decoy","Launch one rival across the map"],
	["Surround yourself in toxic fog","Stun nearby rivals with a can","Spread a second cloud of flies"],
	["Blink and burst at both ends","Duel for half HP. 45s cooldown.","Hover and command six agents"]]
const FACES := [Rect2(159,108,206,206),Rect2(471,102,184,184),Rect2(789,119,213,213),Rect2(316,22,408,408)]
const SKILLS := ["Q","F","R"]
const PAD_SKILLS := ["LB","RB","LT"]
const CENTER := Vector2(720,405)
const VIBE_ART := preload("res://art/dylan_m.png")
const ATLAS := preload("res://art/cast.png")
const ICONS := preload("res://art/powers.svg")
const DISPLAY := preload("res://art/Anton.ttf")

var body := SystemFont.new()
var targets: Dictionary = {}
var hover := ""
var kind := 0
var pad := false
var clock := 0.0
var dot_tile: Texture2D
var _last_cuts := 0
var _last_misses := 0
var _snip_at := -10.0
var _clean := false

func _ready():
	add_child(filter)
	filter.mouse_filter=Control.MOUSE_FILTER_IGNORE
	filter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	filter.show_behind_parent=true
	filter.material=ShaderMaterial.new()
	filter.material.shader=preload("res://trip.gdshader")
	filter.hide()
	add_child(cut_in)
	vibe_titles.install(self)
	add_child(radar)
	body.font_names = PackedStringArray(["Helvetica Neue","Arial","DejaVu Sans"])
	body.font_weight = 700
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var tile := Image.create(16,16,false,Image.FORMAT_RGBA8)
	for x in 16:
		for y in 16:
			var dist := Vector2(x-7.5,y-7.5).length()
			tile.set_pixel(x,y,Color(1,1,1,clampf(3.0-dist,0.0,1.0)))
	dot_tile = ImageTexture.create_from_image(tile)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for key in targets:
			if targets[key].has_point(event.position):
				accept_event()
				command.emit(str(key))
				return

func _begin_draw():
	hover = ""
	for key in targets:
		if targets[key].has_point(get_local_mouse_position()):
			hover = key
			break
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hover != "" else Control.CURSOR_ARROW
	targets.clear()

func _draw():
	_begin_draw()
	kind = clampi(data.get("kind",0),0,3)
	pad = data.get("pad",false)
	clock = Time.get_ticks_msec() * 0.001
	if data.get("mode","") != "late":
		_last_cuts = 0
		_last_misses = 0
		_snip_at = -10.0
	if data.has("lan"):
		data.lan.draw(self)
		return
	match data.get("mode",""):
		"menu": _menu()
		"tour": _tour()
		"game","upgrade": _play()
		"late": _late()
		"pause":
			if guide:_guide()
			else:_pause()
		"result": _results()

func _poly(coords: Array, col: Color):
	var p := PackedVector2Array()
	for i in range(0,coords.size(),2):
		p.append(Vector2(coords[i],coords[i+1]))
	draw_colored_polygon(p,col)
	p.append(p[0])
	draw_polyline(p,col,1,true)

func _bar(x: float,y: float,w: float,h: float,col: Color,skew := 12.0):
	skew = minf(skew,w*0.4)
	_poly([x+skew,y,x+w,y,x+w-skew,y+h,x,y+h],col)

# All text uses visual center Y. A negative shear keeps title angles consistent.
func _type(s: String,x: float,y: float,fs: int,c: Color=LIGHT,max_w: float=0,center=false,stroke=0,shear=0.22,tilt=0.0,wide=1.13):
	var w := DISPLAY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var scale_x: float = minf(wide,max_w / maxf(w,1.0)) if max_w > 0 else wide
	var t := Transform2D(Vector2(scale_x,0),Vector2(-shear,1),Vector2.ZERO)
	t = t.rotated(tilt)
	t.origin = Vector2(x,y)
	draw_set_transform_matrix(t)
	var at := Vector2(-0.5*w if center else 0.0, (DISPLAY.get_ascent(fs)-DISPLAY.get_descent(fs))*0.5)
	if stroke:
		draw_string_outline(DISPLAY,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,stroke,Color(INK,c.a))
	draw_string(DISPLAY,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,c)
	draw_set_transform(Vector2.ZERO)

func _copy(s: String,x: float,y: float,fs: int=17,c: Color=LIGHT,center: bool=false,max_w: float=0):
	var w := body.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var scale_x: float = minf(1.0,max_w/maxf(w,1)) if max_w>0 else 1.0
	draw_set_transform(Vector2(x,y),0,Vector2(scale_x,1))
	draw_string(body,Vector2(-w*0.5 if center else 0.0, (body.get_ascent(fs)-body.get_descent(fs))*0.5),s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,c)
	draw_set_transform(Vector2.ZERO)

func _keycap(key: String,x: float,y: float,w: float=40,col: Color=LIGHT):
	_bar(x-w/2-2,y-15,w+4,30,INK,7)
	_bar(x-w/2,y-13,w,26,col,6)
	_copy(key,x,y,15,INK,true,w-10)

func _button(key: String,title: String,x: float,y: float,w: float,h: float,hot: String="",hot_w: float=55,dark=false,accent: Color=LEMON):
	targets[key] = Rect2(x,y,w,h)
	var over := key == hover
	var fg := INK if not dark else LIGHT
	var bg := (LIGHT if over else accent) if not dark else (Color("#46548b") if over else NAVY)
	if over: y -= 3
	_bar(x+1,y+6,w+2,h+2,INK,h*.28)
	if not dark:
		_bar(x-3,y-3,w+6,h+6,INK,h*.28)
	_bar(x,y,w,h,bg,h*.28)
	if not dark: _bar(x+h*.28,y,w-h*.28,3,LIGHT,1)
	var space := hot_w+20 if hot else 0.0
	_type(title,x+(w-space)*.5,y+h/2,roundi(h*.53),fg,w-space-26,true)
	if hot:
		var at := x+w-hot_w*.5-h*.28-7
		_bar(at-hot_w*.5,y+h*.5-14,hot_w,28,INK,7.0)
		_copy(hot,at,y+h*.5,15,LIGHT,true,hot_w-11)

func _pic(id: int,x: float,y: float,w: float):
	draw_texture_rect_region(VIBE_ART if id==3 else ATLAS,Rect2(x,y,w,w),FACES[id])

func _glyph(i: int,x: float,y: float,w: float):
	if kind==3:
		vibe_hud.glyph(self,i,x,y,w)
		return
	draw_texture_rect_region(ICONS,Rect2(x,y,w,w),Rect2(i*200,kind*200,200,200))

func _stamp(text: String,x: float,y: float,w: float,col: Color):
	_bar(x+3,y+5,w,35,INK)
	_bar(x,y,w,35,col)
	_type(text,x+w*.5,y+17,21,INK,w-29,true)

func _menu():
	var accent: Color = COLORS[kind]
	# Dark offset inks and long strokes make the character feel outside the panel.
	_poly([0,0,797,0,570,810,0,810],SHADE)
	_poly([0,0,782,0,556,810,0,810],accent)
	_poly([0,0,769,0,540,810,0,810],Color("#111638f5"))
	_poly([0,0,717,0,0,337],Color("#232458"))
	_poly([0,0,601,0,0,179],Color("#433385"))
	_poly([0,213,552,0,617,0],Color("#6546c9"))
	draw_texture_rect(dot_tile,Rect2(0,0,576,215),true,Color(1,1,1,.13))
	_poly([691,316,797,0,817,0],accent)
	_poly([760,0,509,810,528,810],Color(0,0,0,.14))
	_poly([12,141,102,53,572,24,509,118,60,165,82,136],INK)
	_type("AEPUAH!",60,107,108,INK,445,false,11,.32,-.068,1.43)
	_type("AEPUAH!",61,99,108,LEMON,445,false,8,.32,-.068,1.43)
	_type("AEPUAH!",64,94,108,LIGHT,445,false,0,.32,-.068,1.43)
	_bar(304,124,243,48,INK,22)
	_bar(299,119,243,48,PINK,22)
	_type("THE GAME",418,142,34,LIGHT,198,true,0,.25,0,1.36)
	# Character strip
	_type("CHOOSE YOUR BROTHER",49,216,26,LIGHT,395)
	_copy("0%d   /   04"%(kind+1),556,218,17,accent,true)
	for i in 4:
		var x := 52.0 + i*139
		var selected := i==kind
		var key := "pick%d"%i
		var focus := hover==key
		var y := 255 - (9 if selected or focus else 0)
		targets[key]=Rect2(x-4,242,132,166)
		draw_rect(Rect2(x+4,y+6,124,151),INK)
		draw_rect(Rect2(x-4,y-4,129,155),LEMON if selected else (LIGHT if focus else Color("#475075")))
		_pic(i,x,y,121)
		if not selected and not focus: draw_rect(Rect2(x,y,121,121),Color(.05,.065,.22,.33))
		draw_rect(Rect2(x,y+119,121,29),LEMON if selected else INK)
		_type(NAMES[i],x+60,y+133,19,INK if selected else LIGHT,108,true)
		if selected:
			_poly([x+48,y+149,x+72,y+149,x+60,y+161],LEMON)
	if kind==3:
		_type(TAGS[kind],52,436,30,accent,445)
		vibe_hud.roster(self)
	else:_type(TAGS[kind],52,446,34,accent,500)
	for i in 3:
		var y := 521.0+i*50 if kind==3 else 503.0+i*55
		var col: Color = vibe_hud.TINT[i] if kind==3 else LEMON if i==2 else accent
		_bar(47,y-23,62,46,col,10)
		_bar(49,y-21,58,42,NAVY,9)
		_glyph(i,58,y-20,40)
		_type(MOVES[kind][i],122,y-10,19,LEMON if i==2 else LIGHT,330)
		_copy(HINTS[kind][i],122,y+13,16,GHOST,false,335)
		_keycap((PAD_SKILLS if pad else SKILLS)[i],483,y,43,col)
	_button("play","PLAY SOLO",44,666,232,65,"A" if pad else "ENTER",42 if pad else 65)
	_button("lan","ONLINE / LAN",286,666,243,65,"L",36,false,MINT)
	_copy("D-PAD   Select       •       Menu   Pause" if pad else "←  →   Select     /     Esc   Pause for controls",51,776,16,GHOST)
	# Place player label below the 3D idle pose.
	_bar(861,738,345,50,INK,17)
	_bar(867,732,345,50,accent,17)
	_bar(1215,732,15,50,accent,8)
	_bar(844,732,15,50,accent,8)
	_type(NAMES[kind],1039,757,34,INK,290,true)
	_bar(1195,30,213,40,INK)
	_copy("SOLO   /   %d RIVALS"%(data.total-1),1301,50,16,LIGHT,true)
	_button("tour","CAMPUS TOUR",1168,83,240,45,"Y" if pad else "T",45,true)
	if kind==0:_button("practice","SWING PRACTICE",1168,141,240,45,"X" if pad else "P",45,true)
	_button("combo_lab","COMBO LAB",1168,199 if kind==0 else 141,240,45,"UP" if pad else "C",45,true)
	# Camera-safe exit button
	targets["quit"]=Rect2(1294,739,116,49)
	_bar(1294,739,116,49,INK if hover!="quit" else PINK)
	_type("QUIT",1352,764,21,LIGHT,99,true)

func _tour():
	_bar(30,28,143,48,PINK)
	_type("%02d   /   %02d"%[data.stop,data.count],101,51,23,LIGHT,114,true)
	_bar(166,28,368,48,INK)
	_type(data.site,350,51,27,LIGHT,328,true)
	_button("menu","BACK",1204,28,208,47,"B" if pad else "ESC",60,true)
	_button("prev_site","PREV",38,720,204,52,"←",48,true)
	_button("next_site","NEXT",252,720,204,52,"→",48)
	_button("angle","VIEW   /   "+data.view,838,720,329,52,"A" if pad else "SPACE",77,true)
	_button("lighting","DAY" if data.dusk else "DUSK",1179,720,219,52,"X" if pad else "L",45,true)

func _time(seconds: float) -> String:
	var sec := maxi(0,ceili(seconds))
	return "%02d:%02d" % [floori(sec/60.0),sec%60]

func _play():
	var a=data.gear.fighter
	if a.service:
		service_hud.draw(self,a.service.duel,a.service.defender.stats.name,a.service.view)
		return
	_combat_hud()
	if a.hacked>0.:service_hud.hacked(self,a.hacked)

func _combat_hud():
	if data.big_map and data.mode=="game":
		_atlas()
		return
	var flash:=clampf(data.flash,0.,1.)
	if flash>0.:
		for j in 4:
			draw_rect(Rect2(0,0,1440,810),Color(1,.05,.21,flash*(.19-.042*j)),false,17.+j*37)
	if data.gear.nightmare>0.:_fear()
	if data.gear.cheese>0.:_cheese()
	if radar.visible:_minimap()
	_objective()
	_status()
	if data.mode=="upgrade":
		_upgrade()
	else:
		_abilities()
		if data.box and not (kind==3 and data.gear.fighter.vibe.typing):_offer(data.box)
	# Keep the small camera dot for combat when the web snaps off-center.
	if not data.has("web_point") or CENTER.distance_squared_to(data.web_point)>625.:
		draw_circle(CENTER,4.,INK)
		draw_circle(CENTER,2.5,LIGHT)
	if data.has("grapple_point"):_grapple_reticle(data.grapple_point)
	if data.has("web_point") and (not data.has("grapple_point") or data.web_point.distance_to(data.grapple_point)>74.):_web_reticle(data.web_point,data.web_held)
	elif data.get("web_seeking",false):
		draw_circle(CENTER,13.,INK,false,4.,true)
		draw_circle(CENTER,13.,LIGHT,false,1.6,true)
		_type("AIM AT A ROOF, TREE OR LAMP",720,444,15,LIGHT,244,true,4)
	if data.gear.active=="flag" and data.gear.flight.on:
		draw_circle(CENTER,10.,INK,false,4.,true)
		draw_circle(CENTER,10.,PINK,false,2.,true)
	if data.has("twister_lock"):
		var point:Vector2=data.twister_lock
		if data.has("lock") and point.distance_to(data.lock)<65.:point.x-=66.
		_type("TWISTER",point.x,point.y-37,17,COLORS[1],110,true,4)
		for size in [10.,6.]:
			var mark:=PackedVector2Array([point+Vector2(-10,-14),point+Vector2(0,-7),point+Vector2(10,-14)])
			draw_polyline(mark,INK if size>6. else COLORS[1],size,true)
	if data.has("lock"):
		var at:Vector2=data.lock.clamp(Vector2(85,55),Vector2(1355,688))
		_type(data.mark,at.x,at.y-38,17,LEMON,126,true,4)
		_diamond(at-Vector2(0,10),11,LEMON)
		draw_circle(at-Vector2(0,10),4.,INK)
	if kind==3 and data.mode=="game":vibe_hud.draw(self,data.gear.fighter)
	var note:String=data.banner
	if kind==3 and note=="NIGHT SHIFT" and data.gear.fighter.ult>0.:note=""
	if data.fine:note="$50 FINE   /   "+data.fine.to_upper()
	if note:
		var w:=clampf(note.length()*11.5+46,160,434)
		var y:=124. if kind==3 and data.ult>0. and data.ult_age<3.47 else 57.
		_bar(720.-w*.5,y-18,w,36,Color(INK,.94),11)
		_type(note,720,y,20,PINK if data.fine else LEMON,w-30,true)

func _grapple_reticle(at:Vector2):
	if not Rect2(18,18,1404,770).has_point(at):return
	var active:bool=data.grappling
	var radius:=14. if active else 21.+sin(clock*5.)
	var tint:=COLORS[0] if active else MINT
	for outline in [true,false]:
		for i in 4:
			var axis:=Vector2.RIGHT.rotated(i*PI*.5+PI*.25)
			var point:=at+axis*radius
			var wing:=axis.orthogonal()*7.
			var left:=point-axis*7.
			draw_polyline(PackedVector2Array([left-wing,point,left+wing]),INK if outline else tint,5.5 if outline else 2.6,true)
	if not active:_type("TAP %s   GRAPPLE"%("LB" if pad else "Q"),at.x,at.y+36.,15,MINT,154,true,4)

func _web_reticle(at:Vector2,held:bool):
	if not Rect2(12,12,1416,786).has_point(at):return
	# Four open arcs leave the precise contact point visible. The ring
	# contracts and changes color when the shot owns this world point.
	var radius:=10. if held else 16.+.65*sin(clock*4.)
	var accent:=COLORS[0]
	draw_circle(at,radius+1.,Color(INK,.19),true,-1.,true)
	for outline in [true,false]:
		var col:=INK if outline else accent if held else LIGHT
		var width:=5. if outline else 2.3
		for i in 4:
			var angle:=i*PI*.5
			var normal:=Vector2.RIGHT.rotated(angle)
			draw_arc(at,radius,angle+.18,angle+PI*.5-.18,12,col,width,true)
			if not held:
				draw_line(at+normal*(radius-3.),at+normal*(radius+4.),INK if outline else accent,width,true)
		draw_circle(at,4.6 if outline else 2.8,INK if outline else LIGHT,true,-1.,true)

func _objective():
	if data.has("lan"):
		data.lan.objective(self)
		return
	if data.get("combo_lab"):
		data.combo_lab.draw(self)
		return
	if data.get("practice",false):
		_bar(26,25,253,41,INK,12)
		_bar(26,25,12,41,COLORS[0],6)
		_type("SWING PRACTICE",51,45,21,LIGHT,132)
		_type("%d KM/H"%data.pace,230,45,18,LEMON,80,true)
		_type(("X" if pad else "P")+"   BACK TO ROOF",35,87,16,LIGHT,141,false,4)
		if data.links_air>1:_type("×%d   CHAIN"%data.links_air,225,87,17,LEMON,104,true,4)
		if data.launch_hint and not data.get("web_seeking",false):
			_bar(505,723,430,41,Color(INK,.9),12)
			_type("JUMP  %s"%("A" if pad else "SPACE"),586,743,19,LEMON,131,true)
			_type("HOLD %s AT A WHITE RING"%("LB" if pad else "Q"),787,743,19,LIGHT,255,true)
		return
	var tint:=LEMON if data.time>10. else PINK
	var w:=clampf(data.event.length()*11.+114,252,342)
	_bar(24,25,w,39,Color(INK,.94))
	_bar(24,25,18,39,tint)
	_type(data.event,52,44,21,LIGHT,w-111)
	_type(_time(data.time),w-19,44,20,tint,56,true)
	var p:Vector2=data.waypoint
	if data.distance<4 or not p.is_finite():return
	var spot:=p.clamp(Vector2(47,58),Vector2(1393,633))
	if spot.y<113 and spot.x<w+70:spot.y=113
	if spot.y<246 and spot.x>1200:spot.y=246
	if spot.y<105 and absf(spot.x-720)<245:spot.y=105
	if absf(spot.x-720)<50 and absf(spot.y-405)<53:spot.y=346
	if spot.x>448 and spot.x<655 and spot.y>182 and spot.y<660:spot.y=172
	if data.mode=="upgrade" and spot.y>508:spot.y=508
	if (p-spot).length()>18.:
		var aim:=(p-spot).normalized()
		var dir:=aim.orthogonal()
		draw_colored_polygon(PackedVector2Array([spot+aim*24,spot+aim*14+dir*6,spot+aim*14-dir*6]),LEMON)
	_diamond(spot,9,LEMON)
	_type("%d m"%data.distance,spot.x,spot.y+22,16,LIGHT,57,true,4)

func _diamond(at: Vector2,r: float,c: Color):
	for stroke in [true,false]:
		var s := r+2.5 if stroke else r
		_poly([at.x,at.y-s,at.x+s,at.y,at.x,at.y+s,at.x-s,at.y],INK if stroke else c)

func _minimap():
	_map_markers(false)
	_type("N",1331,25,16,LIGHT,26,true,4)
	_bar(1283,174,96,30,INK,8)
	_type("FREE" if data.get("practice",false) else "%d LEFT"%data.living,1331,189,17,LIGHT,75,true)

func _site_color(index:int) -> Color:
	if index == data.active_site and not data.get("exploring",false): return LEMON
	if index == 2 and data.party: return Color("e083ff")
	return LIGHT

func _pin(at:Vector2,index:int,legend:=false):
	draw_circle(at,11. if legend else 13.,INK,true,-1,true)
	draw_circle(at,9.45 if legend else 10.5,_site_color(index),true,-1,true)
	_copy(str(index+1),at.x,at.y,13 if legend or index>=9 else 15,INK,true)

func _arrow(at:Vector2,axis:Vector2):
	var side := axis.orthogonal()
	for r in [10.0,7.0]:
		var tip: Vector2 = at+axis*1.5*r
		var left: Vector2 = at-axis*r+side*r
		var right: Vector2 = at-axis*r-side*r
		var base: Vector2 = at-axis*r*.52
		draw_colored_polygon(PackedVector2Array([tip,left,base,right]),INK if r==10 else LIGHT)

func _map_target(point:Vector2,expanded:bool) -> Vector2:
	var projected := radar.project(point)
	if expanded: return projected
	var offset := projected-radar.origin
	# Leave room under the north marker when the goal is off the map.
	var north := offset.y<0. and absf(offset.x)<absf(offset.y)*.24
	return radar.origin+offset.limit_length(58. if north else 70.)

func _map_markers(expanded:bool):
	var center := radar.origin
	for point:Vector2 in data.chests:
		var at := radar.project(point)
		if not expanded and at.distance_squared_to(center)>74.*74.:continue
		draw_circle(at,3.6,INK)
		draw_circle(at,2.2,LEMON)
	for point:Vector2 in data.heals:
		var at:=radar.project(point)
		if not expanded and at.distance_squared_to(center)>74.*74.:continue
		draw_circle(at,5.,INK)
		draw_line(at-Vector2(3,0),at+Vector2(3,0),MINT,2.2)
		draw_line(at-Vector2(0,3),at+Vector2(0,3),MINT,2.2)
	if expanded:
		for i in data.sites.size(): _pin(radar.project(data.sites[i]),i)
	if data.party:
		_diamond(_map_target(data.party_pos,expanded),6,Color("e083ff"))
	if data.get("exploring",false):
		_arrow(radar.project(data.pos),Vector2.UP.rotated(-data.yaw))
		return
	var goal := _map_target(data.goal,expanded)
	draw_circle(goal,11+2*sin(clock*5),LIGHT,false,1.6,true)
	_diamond(goal,7,LEMON)
	for point:Vector2 in data.bots:
		var at := radar.project(point)
		if not expanded and at.distance_squared_to(center)>74.*74.:continue
		draw_circle(at,4.4,INK)
		draw_circle(at,3.,PINK)
	_arrow(radar.project(data.pos),Vector2.UP.rotated(-data.yaw))

func _atlas():
	# The map texture sits directly behind this canvas. Dim only the margins.
	var frame := radar.FULL
	var dim := SHADE.lerp(Color(.74,.03,.13,.66),clampf(data.flash,0.,1.))
	draw_rect(Rect2(0,0,1440,frame.position.y),dim)
	draw_rect(Rect2(0,frame.end.y,1440,810-frame.end.y),dim)
	draw_rect(Rect2(0,frame.position.y,frame.position.x,frame.size.y),dim)
	draw_rect(Rect2(frame.end.x,frame.position.y,1440-frame.end.x,frame.size.y),dim)
	draw_rect(frame.grow(3),INK,false,6)
	draw_rect(frame.grow(1),LIGHT,false,2)
	_map_markers(true)
	_bar(215,30,280,45,LEMON,14)
	_type("ORANGE MAP",355,52,31,INK,236,true)
	_bar(786,38,87,38,INK,12)
	_type("N",814,57,20,LIGHT,24,true)
	_arrow(Vector2(842,57),Vector2.UP)
	draw_rect(Rect2(870,75,356,660),INK)
	draw_rect(Rect2(879,81,341,85),NAVY)
	_bar(876,81,12,85,LEMON,5)
	if data.get("exploring",false):
		_type("EXPLORE ORANGE",1050,108,26,LIGHT,300,true)
		_copy("Free walk    /    %d landmarks"%data.sites.size(),1050,140,17,LEMON,true)
	else:
		_atlas_event()
	_atlas_list()

func _atlas_event():
	_type(data.event,1050,108,26,LIGHT,300,true)
	_diamond(Vector2(928,141),7,LEMON)
	_copy("%d m"%data.distance,974,141,18,LEMON,true)
	_copy("TARGET" if data.get("combo_lab") else "ROOF" if data.get("practice",false) else _time(data.time),1138,141,18,LEMON if data.time>10 else PINK,true)

func _atlas_list():
	for i in data.sites.size():
		var y:float = 182.+i*23.4
		_pin(Vector2(914,y),i,true)
		var party: bool = data.party and i==2
		# The active distance should match the check-in diamond in the street.
		var target: Vector2 = data.goal if i==data.active_site and not data.get("exploring",false) else data.party_pos if party else data.sites[i]
		var tint := _site_color(i)
		_type("CAMBRIDGE   /   3× LOOT" if party else STOPS[i][0],942,y,17,tint,192)
		_copy("%d m"%roundi(data.pos.distance_to(target)),1177,y,15,GHOST if tint==LIGHT else tint,true,65)
		draw_line(Vector2(929,y+11.7),Vector2(1200,y+11.7),NAVY,2.)
	if data.get("exploring",false):
		_arrow(Vector2(913,556),Vector2.UP)
		_copy("Your position",938,556,18,LIGHT)
		_copy("Glassell St   /   North to campus",902,607,17,LIGHT)
		_copy("Chapman Ave   /   Shops",902,639,17,LIGHT)
		_copy("Lomita Ave   /   Drive-in & pool",902,671,17,LIGHT)
		_copy("Release View to close" if pad else "Release Tab to close",720,765,18,LIGHT,true)
		return
	_arrow(Vector2(913,546),Vector2.UP)
	_copy("You",934,546)
	draw_circle(Vector2(1050,546),6,PINK)
	_copy("Nearby rival",1070,546)
	draw_circle(Vector2(913,580),4,LEMON)
	_copy("Chest",934,580)
	_diamond(Vector2(1050,580),7,LEMON)
	_copy("Destination",1070,580)
	draw_rect(Rect2(907,608,12,12),PINK)
	_copy("Fine zone",934,614)
	_type("+",1050,614,26,MINT,24,true)
	_copy("Healing pad",1070,614,17,MINT)
	var hp:float = data.hp
	_vitals(896,643,308,10,NAVY)
	_hp_delta(1046,684,21)
	_type("%d HP"%ceili(hp),941,686,23,LIGHT,87,true)
	_type("FREE" if data.get("practice",false) else "%d LEFT"%data.living,1147,686,23,LIGHT,96,true)
	_copy("Release View to close" if pad else "Release Tab to close",720,765,18,LIGHT,true)

const HEALTH=preload("res://health_feedback.gd")

func _hp_tint(pulse:float)->Color:
	return Color("ff3442") if pulse<0. else Color("3bff70")

func _vitals(x:float,y:float,w:float,h:float,track:Color):
	var state:HEALTH=data.gear.fighter.health
	var pulse:=state.pulse()
	var tint:=_hp_tint(pulse)
	var flash_strength:=absf(pulse)
	var skew:=h*.25
	var hp:float=data.hp
	var cap:float=data.gear.max_hp()
	var filled:=w*clampf(hp/cap,0.,1.)
	var chip:=w*clampf(state.trail(hp)/cap,0.,1.)
	if flash_strength>.01:
		_bar(x-4.,y-4.,w+8.,h+8.,Color(tint,.24*flash_strength),skew+2.)
		_bar(x-2.,y-2.,w+4.,h+4.,Color(tint,.84*flash_strength),skew+1.)
	_bar(x,y,w,h,track,skew)
	if chip>filled+.1:_bar(x,y,chip,h,LEMON,skew)
	if filled>.1:
		_bar(x,y,filled,h,(MINT if hp>30 else PINK).lerp(tint,flash_strength),skew)
		if flash_strength>.01 and filled>skew:_bar(x+skew,y,filled-skew,2.,Color(LIGHT,.65*flash_strength),1.)

func _hp_delta(x:float,y:float,size:int):
	var state:HEALTH=data.gear.fighter.health
	if state.healing>0.:
		var pop:=state.pop(true)
		var rise:=smoothstep(.02,.56,state.heal_age)
		var fs:=size*(.74 if state.healing<3. else 1.)
		_type(state.count(true),x,y-4.*pop-6.*rise,roundi(fs*(1.+.15*pop)),Color("5aff92",state.alpha(true)),size*2.1,true,6)

func _status():
	var g=data.gear
	var cap:float=g.max_hp()
	var hp:float=data.hp
	_bar(28,724,285,57,Color(INK,.95),12)
	_bar(23,711,80,70,INK,14)
	_bar(26,714,74,64,COLORS[kind],13)
	_pic(kind,34,716,59)
	_vitals(103.,737.,154.,16.,Color("3c466a"))
	_bar(99,760,151,8,Color("3c466a"),2)
	var stamina:=151.*clampf(data.stamina/cap,0.,1.)
	if stamina>.1:_bar(99,760,stamina,8,LEMON,2)
	var pulse:float=g.fighter.health.pulse()
	_type(str(ceili(hp)),278,750,23,LIGHT.lerp(_hp_tint(pulse),absf(pulse)*.71),39,true)
	_hp_delta(355,745,34)
	var msg:=""
	if g.frozen>0.:msg="FROZEN   %.1fs"%g.frozen
	elif g.fighter.silence>0.:msg="FORCE QUIT   %.1fs"%g.fighter.silence
	elif data.parried>0.:msg="STUNNED   %.1fs"%data.parried
	elif g.trip>0.:msg="IMMUNE   %.1fs"%g.trip
	elif g.double_hit:msg="2× NEXT HIT"
	elif data.links>1:msg="%d HITS"%data.links
	elif data.buff>0.:msg="+20%% DAMAGE   %ds"%ceili(data.buff)
	if msg:_type(msg,49,693,18,LIGHT,218,false,4)

func _abilities():
	var g=data.gear
	var x:=0.
	for i in 3:
		x=1189.+i*77.
		var web:bool=kind==0 and i==0
		var cooldown:float=data.cds[i] if i<2 else 0.
		var locked:bool=(data.webs==0 if web else cooldown>0.) if i<2 else data.charge<99.99 and data.ult<=0.
		if web and (data.get("web_chain",false) or data.has("grapple_point") or data.get("web_held",false)):locked=false
		if kind==0 and i==1 and data.get("can_drop",false):locked=false
		var override:=""
		if kind==3:
			override=vibe_hud.slot_label(self,g.fighter,i,x)
			if override:locked=true
		var tint:Color=GHOST if locked else vibe_hud.TINT[i] if kind==3 else LEMON if i==2 else LIGHT
		_bar(x,698,76,66,INK,12)
		_bar(x+3,701,70,60,Color("452368") if i==2 else NAVY,11)
		_glyph(i,x+13,702,50)
		var label:=""
		if locked:
			label="%ds"%ceili(cooldown) if i<2 else "%d%%"%floori(data.charge)
			_bar(x+3,701,70,60,Color(INK,.53),11)
		elif i==2 and data.ult>0.:label="%.1fs"%data.ult
		elif web and data.get("web_chain",false):label="LINK"
		elif web and data.levels[i]>1 and data.webs>0:label="×%d"%data.webs
		if override:label=override
		if label:_type(label,x+37,734 if locked else 741,20,LIGHT,54,true,4)
		for j in 3:_bar(x+10+j*16,753,14,4,COLORS[kind] if j<data.levels[i] else Color("536083"),1)
		var key:String=(PAD_SKILLS if pad else SKILLS)[i]
		if web:
			var held:bool=data.get("web_held",false)
			var mark:=data.has("grapple_point")
			var caption:String="RELEASE" if held else key if data.get("grappling",false) else "TAP "+key if mark else "HOLD "+key
			_keycap(caption,x+30,774,72,MINT if mark else COLORS[0] if data.has("web_point") or held else tint)
		elif kind==0 and i==1 and data.has("pursuit"):
			var prompt:String="QUEUED" if data.queued_leg else "STOMP" if data.can_drop else "JUMP" if data.pursuit>0. else "UPPERCUT" if data.grappling and not locked else ""
			if prompt:
				_type(prompt,x+38,684,16,LEMON,92,true,4)
				if data.pursuit>0.:_bar(x+4,695,65.*data.pursuit/1.65,3,LEMON,0)
			_keycap(key,x+30,774,39,tint)
		else:_keycap(key,x+30,774,39,tint)
	x=1111.
	for id in [g.active,g.selected_heal]:
		if id=="":continue
		var col:Color=LOOT.INK[LOOT.rank(id)]
		_bar(x,708,66,56,INK,10)
		_item_icon(id,x+33,735,47)
		var key:="UP" if pad else "H"
		if id in LOOT.HEALS:
			_type("x%d"%g.heals[id],x+51,748,17,LIGHT,28,true,4)
			if g.heals.size()>1:
				_keycap("DOWN" if pad else "J",x-30,743,57 if pad else 32,col)
				_type("NEXT",x-29,716,14,LIGHT,49,true,4)
		else:
			key="LEFT" if pad else "G"
			var cd:float=g.police_cd if id=="drive" else g.flight.cooldown
			if cd>0.:_type("%ds"%ceili(cd),x+32,738,20,LIGHT,54,true,4)
		_keycap(key,x+27,774,49 if pad else 36,col)
		x-=69.
	if not g.joints.is_empty():
		var left:float=g.JOINT_DURATION-g.joints.front()
		_bar(1028,667,151,31,Color(INK,.91),7)
		_item_icon("joint",1046,682,29)
		_type("+%d HP/s   %ds"%[2*g.joints.size(),ceili(left)],1114,682,17,MINT,104,true)

func _backdrop(title: String,tint: Color):
	draw_rect(Rect2(0,0,1440,810),SHADE)
	_bar(283,118,883,621,INK,101)
	_bar(277,109,883,621,tint,101)
	_bar(283,114,870,610,Color("#171935"),99)
	draw_texture_rect(dot_tile,Rect2(416,124,648,150),true,Color(1,1,1,.08))
	_bar(449,169,577,54,INK,38)
	_type(title,720,173,71,tint,625,true,9,.25,-.027)

func _late():
	_backdrop("CUT IT SHORT!",LEMON)
	var n := int(data.get("cuts",0))
	var misses := int(data.get("misses",0))
	if n>_last_cuts or misses>_last_misses:
		_clean = n>_last_cuts
		_snip_at = clock
		_last_cuts = n
		_last_misses = misses
	var seconds := maxf(0.0,data.get("late",12))
	var cursor := clampf(data.get("cursor",.5),0,1)
	if clock - _snip_at < .57:
		_stamp("SNIP!" if _clean else "MISSED!",620,238,192,MINT if _clean else PINK)
	else:
		_stamp("OCCUPIED",620,238,192,PINK)
	_copy("The lift is waiting. Dylan J is still on the toilet.",720,310,22,LIGHT,true,623)
	_copy("Snip three yellow seams as they cross the dotted line.",720,344,19,GHOST,true)
	_type("%.1f s"%seconds,966,400,34,PINK if seconds<=3 else LIGHT,95,true)
	for i in 3:
		_bar(413+52*i,389,48,21,MINT if i<n else Color("#5a607a"),6)
	var track := Rect2(410,438,620,90)
	draw_rect(track.grow(5),LIGHT)
	draw_rect(track,INK)
	draw_rect(Rect2(410,457,620,52),Color("#8b432d"))
	draw_rect(Rect2(410,457,620,29),Color("#c47346"))
	var offset := fmod(clock*137,55)
	for i in 11:
		draw_line(Vector2(415+i*55+offset,464),Vector2(426+i*55+offset,464),Color("#ffac70"),6)
	var seam := Rect2(410+620*cursor-62,447,124,72).intersection(track)
	draw_rect(seam,LEMON)
	draw_rect(seam,INK,false,3)
	for i in 9:
		draw_line(Vector2(720,432+i*12),Vector2(720,439+i*12),INK,7)
		draw_line(Vector2(720,432+i*12),Vector2(720,439+i*12),LIGHT,4)
	var in_zone := absf(cursor-.5)<=.1
	if in_zone:
		draw_rect(track.grow(4),MINT,false,5)
	var spread := 6.0 if clock-_snip_at < .14 else 20.0
	for i in [-1,1]:
		var ring := Vector2(720+spread*i,392)
		draw_line(ring,Vector2(720-spread*i,450),INK,13,true)
		draw_line(ring,Vector2(720-spread*i,450),LIGHT,8,true)
		draw_circle(ring,11,PINK,false,6,true)
	draw_circle(Vector2(720,421),6,INK)
	_button("snip","SNIP!",486,565,288,65,"A" if pad else "SPACE",65)
	_button("skip","SKIP",786,571,152,53,"B" if pad else "TAB",45,true)
	_copy("Auto-flush at zero. You keep all your health.",706,677,18,GHOST,true)

func _pause():
	_backdrop("PAUSED",LEMON)
	_type("HOW TO PLAY",720,248,25,LIGHT,400,true)
	_copy("Hold View for map" if pad else "Hold Tab for map     /     N   Music     /     F11   Fullscreen",720,277,15,GHOST,true)
	var hotkeys := ["Move","Sprint","Jump / mantle","Roll / air dash","Combo","Block / parry","Loot / swap","Camera"]
	var keys := ["Left stick","L3","A","B","RT","Y","X","Right stick"] if pad else ["W A S D","Shift","Space","Shift x2","Left click","Right click","E","Mouse"]
	for i in 8:
		var x := 435.0 + 301*(i%2)
		var y := 310.0 + 42*floori(i/2.0)
		_copy(hotkeys[i],x,y,18,LIGHT)
		_keycap(keys[i],x+184,y,115)
	for i in 3:
		var x := 526.0+i*194
		var web:=kind==0 and i==0
		_keycap(("HOLD " if web else "")+(PAD_SKILLS if pad else SKILLS)[i],x,502,87 if web else 51,vibe_hud.TINT[i] if kind==3 else COLORS[kind])
		_type(MOVES[kind][i],x,539,19,LIGHT,178,true)
	if kind==3 and not data.get("exploring",false):
		_copy("Keyboard X   Open laptop     /     Type shield, seek or attack     /     Enter  Run",707,707,16,LIGHT,true,568)
	_button("guide","LOOT GUIDE   /   ITEM CONTROLS",477,563,486,43,"X" if pad else "I",46,true)
	_button("resume","RESUME",407,625,278,60,"A" if pad else "ESC",58)
	_button("menu","ROSTER",707,625,244,60,"Y" if pad else "M",46,true)

func _results():
	var won := bool(data.get("won",false))
	var place := int(data.get("place",1))
	var accent := LEMON if won else PINK
	_backdrop("GOOD STANDING!" if won else "EGO DEATH" if data.ego else "ELIMINATED",accent)
	_type("LAST BROTHER STANDING" if won else "YOUR DOUBLE WON" if data.ego else "BETTER LUCK NEXT CHAPTER",720,253,27,LIGHT,530,true)
	draw_rect(Rect2(432,294,197,197),accent)
	_pic(kind,437,299,187)
	_bar(423,468,213,46,INK)
	_type(NAMES[kind],530,491,27,accent,187,true)
	var vals := ["#%d / %d"%[place,data.total],str(data.get("kills",0)),_time(data.get("elapsed",0))]
	for i in 3:
		var y := 330.0 + i*66
		_copy(["FINISH","ELIMINATIONS","TIME"][i],667,y,18,GHOST)
		_type(vals[i],925,y,36,LIGHT,118,true)
		draw_line(Vector2(667,y+31),Vector2(1006,y+31),Color(1,1,1,.2),2)
	var s=data.stats
	_type("%d DMG     /     %d ASSISTS     /     %d CHESTS     /     %dm"%[roundi(s.damage),s.assists,s.chests,roundi(s.distance)],712,565,22,accent,532,true)
	_button("retry","PLAY AGAIN",406,613,304,62,"A" if pad else "ENTER",71)
	_button("menu","ROSTER",724,613,231,62,"Y" if pad else "M",43,true)

func _item_icon(id:String,x:float,y:float,w:float):
	var chapter:=id in LOOT.CHAPTER
	var atlas:=KEEPSAKES if chapter else GEAR_ICONS
	var index:=LOOT.CHAPTER.find(id) if chapter else LOOT.IDS.find(id)
	if id in LOOT.HEALS and id!="shrooms":
		atlas=HEAL_ICONS
		index=LOOT.HEALS.find(id)-1
	var frame:=atlas.get_height()
	draw_texture_rect_region(atlas,Rect2(x-w/2.,y-w/2.,w,w),Rect2(index*frame,0,frame,frame))

func _offer(box):
	var use:="X" if pad else "E"
	if not box.revealed or data.left:
		_bar(620,706,200,44,Color(INK,.94))
		_keycap(use,657,728,36,LEMON)
		_type("INSPECT" if data.left else "OPEN CHEST",741,728,20,LIGHT,114,true)
		return
	var id:String=box.id
	var col:Color=LOOT.INK[box.tier]
	var action:="UPGRADE" if id in LOOT.CHAPTER else "SWAP" if data.gear.old_item(id) else "TAKE"
	_bar(468,660,502,116,Color(INK,.96),22)
	_bar(468,660,29,116,col,22)
	_item_icon(id,537,711,63)
	var title:=LOOT.title(id)
	if id in LOOT.HEALS:
		if id=="pupperonies":
			title+=" x%d"%box.quantity
			action="TAKE %d"%mini(data.gear.heal_room(id),box.quantity)
		title+="   %d/%d"%[data.gear.heals.get(id,0),LOOT.LIMITS[id]]
	_type(title,583,684,23,LIGHT,250)
	_type(LOOT.RANK[box.tier],885,684,16,col,109,true)
	_copy(LOOT.info(id),579,710,15,GHOST,false,356)
	_keycap(use,598,748,40,col)
	_type(action,631,748,17,LIGHT,91)
	_keycap("RIGHT" if pad else "Z",778,748,63 if pad else 40)
	_type("LEAVE",823,748,17,LIGHT,88)

func _upgrade():
	# Keep the encounter visible above the cards. Every click resolves one
	# choice, and all numerical previews come from the fighter's power table.
	var box=data.upgrade
	if not box:return
	var accent:Color=COLORS[kind]
	_bar(514,549,412,44,Color(INK,.95))
	_item_icon(box.id,551,571,39)
	_type(LOOT.title(box.id),582,570,19,LOOT.INK[1],188)
	_type("PICK A POWER",843,570,18,LIGHT,132,true)
	var hover_card:=hover.begins_with("level") and not pad
	for i in 3:
		var key:="level"+str(i)
		var lv:int=data.levels[i]
		var full:=lv>=3
		var picked:bool=not full and (key==hover if hover_card else data.selected==i)
		var x:=328.+279*i
		var y:=607.-(7. if picked else 0.)
		var col:Color=accent if picked else GHOST if full else LIGHT
		if not full:targets[key]=Rect2(x,600,269,151)
		# A bright leading edge tracks mouse hover and controller selection.
		draw_rect(Rect2(x+3,y+5,269,142),SHADE)
		draw_rect(Rect2(x,y,269,142),Color("121933f7"))
		draw_rect(Rect2(x,y,269,142),col if picked else Color("475478"),false,3 if picked else 1)
		draw_rect(Rect2(x+1,y+1,267,61),Color(accent,.21 if picked else .08))
		_glyph(i,x+7,y+6,50)
		_type(MOVES[kind][i],x+62,y+20,19,col,193)
		_keycap((PAD_SKILLS if pad else SKILLS)[i],x+83,y+46,39,col)
		_copy("MAX LEVEL" if full else "LEVEL %d   →   %d"%[lv,lv+1],x+115,y+45,15,col)
		var row_y:=y+85
		for label in POWERS.STATS[kind][i]:
			var row:Array=POWERS.STATS[kind][i][label]
			_copy(label,x+14,row_y,16,GHOST,false,124)
			_copy(POWERS.format_stat(row,lv),x+(216 if full else 162),row_y,16,LIGHT,true,50)
			if not full:
				_copy("→",x+197,row_y,17,GHOST,true)
				_copy(POWERS.format_stat(row,lv+1),x+233,row_y,17,MINT,true,51)
			row_y+=32
	_button("leave","LEAVE",639,757,162,35,"X" if pad else "ESC",51,true)

func _cheese():
	# Keep the reticle and the middle of the fight clear. The two short
	# cheese drips slide away with their highlights and outlines.
	var left:float=data.gear.cheese
	var age:=LOOT.CHEESE_DURATION-left
	var fade:=smoothstep(0.,.10,age)*smoothstep(0.,.4,left)
	var gold:=Color(1.,.72,.09,.66*fade)
	var crust:=Color(.92,.29,.04,.77*fade)
	for edge in 2:
		var sheet:=PackedVector2Array([Vector2(-3,-7)])
		for j in 242:
			var x:=float(j*6-3)
			var u:=x*.018
			var drip:=pow(.5+.5*sin(1.84*u+sin(u*2.38)),3.)
			var side:=smoothstep(.12,.91,absf(x-720.)/720.)
			var wave:=sin(u*.7+age*2.15)
			var depth:=(10.+(20.+10.*wave+drip*(51.+9.*wave))*side)*fade
			sheet.append(Vector2(x,depth))
		sheet.append(Vector2(1443,-7))
		if edge==1:draw_set_transform(Vector2(1440,810),PI,Vector2(1.,.65))
		draw_polyline(sheet,Color(INK,.68*fade),7.,true)
		draw_polyline(sheet,crust,4.,true)
		draw_colored_polygon(sheet,gold)
		for j in [9,31,49,66,182,204,225]:
			var at:=sheet[j]-Vector2(0,16)
			draw_circle(at,6.,Color(1.,.93,.43,.92*fade))
			draw_circle(at+Vector2(11,-7),2.,Color(1.,.98,.7,fade))
		draw_set_transform(Vector2.ZERO)
	_type("EASY ON THE CHEESE!",150,91-13*(1.-fade),22,Color(LEMON,fade),223,true,5,.24,-.045)

func _fear():
	# The mushrooms follow the edges of the distorted world, under the HUD.
	for i in 6:
		var side:=1. if i%2==0 else -1.
		var u:float=data.elapsed*1.6+float(i)*3.5
		var x:=720.+side*(483.-i*21.+56.*sin(u))
		var y:=227.+(i/2)*169.+28.*cos(u)
		var p:=Vector2(x,y)
		var cap:=Color("240c31f2")
		draw_set_transform(p,.2*side+.22*sin(u),Vector2.ONE*(.91+.19*cos(u)))
		draw_circle(Vector2(0,28),50.,cap)
		draw_arc(Vector2(0,2),49.,PI,TAU,24,Color("75133a"),68.,true)
		draw_circle(Vector2(-41,-34),12,Color("ec3462"))
		draw_circle(Vector2(18,-55),17,Color("ec3462"))
		draw_circle(Vector2(54,-18),8,Color("ec3462"))
		for sign_ in [-1.,1.]:
			_poly([12*sign_,14,61*sign_,-1,47*sign_,20,25*sign_,23],PINK)
			draw_circle(Vector2(34*sign_,11),6.,LEMON)
		for j in 6:
			var a:float=(j-3)*11.
			_poly([a,35,a+10,35,a+6,49+sin(j*.58)*7],MINT)
		draw_set_transform(Vector2.ZERO)

func _guide():
	draw_rect(Rect2(0,0,1440,810),Color("0e112ae9"))
	_type("LOOT GUIDE",118,81,55,LEMON,410)
	for i in 3:
		_stamp(LOOT.RANK[i],521+i*158,56,149,LOOT.INK[i])
	_button("guide","BACK",1126,50,200,49,"B" if pad else "ESC",60,true)
	_copy("Carry one active item, one pet and a stack of each heal. Keep every passive you find. Swaps leave your old item on the floor.",720,137,20,LIGHT,true,1210)
	for i in LOOT.IDS.size():
		var id:String=LOOT.IDS[i]
		var x:=99.+624.*floori(i/7.)
		var y:=161.+74.*(i%7)
		var col:Color=LOOT.INK[LOOT.rank(id)]
		var heal:=id in LOOT.HEALS
		var held:bool=data.gear.heals.has(id) if heal else data.gear.old_item(id)==id
		var status:="EQUIPPED" if held else LOOT.category(id)
		if heal:status="HEAL   %d/%d"%[data.gear.heals.get(id,0),LOOT.LIMITS[id]]
		_bar(x,y,610,68,NAVY,16)
		_bar(x+2,y,22,68,col,16)
		_item_icon(id,x+61,y+34,56)
		_type(LOOT.title(id),x+104,y+21,22,col,352)
		_type(status,x+528,y+21,17,MINT if held else GHOST,101,true)
		_copy(LOOT.info(id),x+100,y+49,16,LIGHT,false,481)
	var keys:=["X","RIGHT","LEFT","UP","DOWN"] if pad else ["E","Z","G","H","J"]
	for i in 5:
		var x:=153.+248.*i
		_keycap(keys[i],x,706,73,LEMON)
		_type(["OPEN / TAKE","LEAVE","USE ACTIVE","USE HEAL","NEXT HEAL"][i],x+54,706,21,LIGHT,165)
	_copy("Chapter items upgrade one power up to level 3. The match keeps going while you choose.",720,762,18,GHOST,true)
