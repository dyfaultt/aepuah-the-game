extends Control
## Ceremony and two-page results board. Each entry is a final stats snapshot
## in rank order. The gameplay fighters never move or change equipment.
const STAGE=preload("res://podium_stage.gd")
const FACE=preload("res://art/Anton.ttf")
const INK:=Color("10142c")
const PAPER:=Color("fff9ea")
const GOLD:=Color("ffe434")
const NAVY:=Color("202849")
const STEEL:=Color("b6c8ef")
const ACCENTS:=[GOLD,Color("a8e6ff"),Color("ff9863")]
const COLUMNS:=[720.,286.,1154.]
const HEADERS:=[513.,539.,552.]
const KEYS:=[
	["kills","assists","damage","survived","hits","taken","healing","chests"],
	["casts","ultimates","parries","dodges","upgrades","checkins","distance","rate"]]
const LABELS:=[
	["KILLS","ASSISTS","DAMAGE","SURVIVED","HITS","TAKEN","HEALED","CHESTS"],
	["CASTS","ULTS","PARRIES","DODGES","UPGRADES","CHECK-INS","DISTANCE","DMG/MIN"]]
const TARGETS:={
	"page": Rect2(132,740,308,52),
	"retry": Rect2(555,734,330,59),
	"menu": Rect2(1000,740,308,52)}
var game
var rows:Array=[]
var stage
var elapsed:=0.
var page:=0
var _body:=SystemFont.new()
var _time:=""
var _values:Array=[]
var _hover:=""

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=MOUSE_FILTER_STOP
	_body.font_names=PackedStringArray(["Helvetica Neue","Arial","DejaVu Sans"])
	_body.font_weight=700
	set_process_input(false)
	hide()

func begin(g,standings:Array):
	if game!=null:finish()
	if standings.size()<3:return
	game=g
	rows=standings.slice(0,3)
	if not is_instance_valid(stage):
		stage=STAGE.new()
		game.add_child(stage)
	stage.begin(game,rows)
	elapsed=0.
	page=0
	_time=_duration(game.elapsed)
	for row in rows:
		var stats:=[]
		for group in KEYS:
			var labels:=[]
			for key in group:
				var v:float=row.get(key,0.)
				match key:
					"survived":labels.append(_duration(v))
					"rate":labels.append(str(roundi(float(row.damage)*60./maxf(1.,row.survived))))
					"distance":labels.append("%dm"%roundi(v))
					_:labels.append(str(roundi(v)))
			stats.append(labels)
		_values.append(stats)
	show()
	set_process_input(true)
	queue_redraw()

func advance(dt:float):
	if game==null:return
	elapsed+=dt
	stage.animate(elapsed)
	_hover=_target(get_local_mouse_position())
	mouse_default_cursor_shape=CURSOR_ARROW if _hover.is_empty() else CURSOR_POINTING_HAND
	queue_redraw()

func finish():
	set_process_input(false)
	if is_instance_valid(stage) and stage.visible:stage.finish()
	hide()
	_hover=""
	_values.clear()
	rows=[]
	game=null

func _duration(t:float)->String:
	var seconds:=floori(maxf(0.,t))
	return "%d:%02d"%[seconds/60,seconds%60]

func _target(point:Vector2)->String:
	if elapsed<1.88:return ""
	for key in TARGETS:
		if TARGETS[key].has_point(point):return key
	return ""

func _page():
	page=1-page
	game.fx.audio("select",-5,1.04+.07*page)
	queue_redraw()

func _input(event:InputEvent):
	if not visible or game==null or not event.is_pressed() or event.is_echo():return
	if (event is InputEventKey and event.physical_keycode==KEY_TAB) or (event is InputEventJoypadButton and event.button_index==JOY_BUTTON_X):
		game.pad=event is InputEventJoypadButton
		get_viewport().set_input_as_handled()
		_page()

func _gui_input(event:InputEvent):
	if game==null:return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		var key:=_target(event.position)
		if key.is_empty():return
		accept_event()
		game.pad=false
		if key=="page":_page()
		else:game.command(key)

func _cut(x:float,y:float,w:float,h:float,color:Color,skew:=9.):
	draw_colored_polygon(PackedVector2Array([Vector2(x+skew,y),Vector2(x+w,y),Vector2(x+w-skew,y+h),Vector2(x,y+h)]),color)

func _type(word:String,x:float,y:float,size_:int,color:Color,max_w:float,shear:=.17,stroke:=0,angle:=0.):
	var natural:=FACE.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x
	var sx:=minf(1.15,max_w/maxf(natural,1.))
	var m:=Transform2D(Vector2(sx,0),Vector2(-shear,1),Vector2.ZERO).rotated(angle)
	m.origin=Vector2(x,y)
	draw_set_transform_matrix(m)
	var at:=Vector2(-natural*.5,(FACE.get_ascent(size_)-FACE.get_descent(size_))*.5)
	if stroke>0:draw_string_outline(FACE,at,word,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,stroke,INK)
	draw_string(FACE,at,word,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,color)
	draw_set_transform(Vector2.ZERO)

func _label(word:String,x:float,y:float,size_:int,color:Color,max_w:float):
	var width:=_body.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x
	var sx:=minf(1.,max_w/maxf(width,1.))
	draw_set_transform(Vector2(x,y),0.,Vector2(sx,1.))
	draw_string(_body,Vector2(-width*.5,(_body.get_ascent(size_)-_body.get_descent(size_))*.5),word,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,color)
	draw_set_transform(Vector2.ZERO)

func _heading():
	var entry:=smoothstep(.42,1.04,elapsed)
	if entry<=0.:return
	var x:=213.-430.*(1.-entry)
	var title:String="VICTORY!" if game.won else "FINALISTS"
	var tint:=GOLD if game.won else PAPER
	var edge:=PackedVector2Array([Vector2(x-265,48),Vector2(x+206,17),Vector2(x+170,81),Vector2(x+236,78),Vector2(x-253,139)])
	draw_colored_polygon(edge,INK)
	_type(title,x+8.,85.,81,Color("ae2e56"),339,.25,13,-.08)
	_type(title,x+10.,79.,81,tint,339,.25,3,-.08)
	var tx:=1234.+412.*(1.-entry)
	_cut(tx-169.,34.,357.,56.,INK,14.)
	_cut(tx-169.,34.,11.,56.,GOLD,9.)
	_type("%d FIGHTERS"%game.ROSTER,tx-63.,62.,22,PAPER,141.)
	_cut(tx+31.,49.,7.,26.,Color("747eae"),5.)
	_type(_time,tx+99.,62.,25,GOLD,93.)

func _spark(p:Vector2,r:float):
	var points:=PackedVector2Array()
	for j in 8:
		var d:=Vector2.RIGHT.rotated(j*TAU/8.)
		points.append(p+d*Vector2(.71,1.)*r*(.19 if j%2 else 1.))
	draw_colored_polygon(points,Color("fffde5"))

func _rank(i:int,offset:float):
	var x:float=COLUMNS[i]
	var y:float=HEADERS[i]+offset
	var top:=599.+offset
	var you:bool=int(rows[i].number)==0
	var color:Color=ACCENTS[i]
	var w:=424. if i==0 else 404.
	draw_rect(Rect2(x-w*.5,y+6.,w,727.+offset-y),INK)
	draw_rect(Rect2(x-w*.5+4.,top-6.,w-8.,125.),Color("242946") if i!=0 else Color("2e2b41"))
	_cut(x-w*.5-6.,y-4.,w+12.,top-y+1.,INK,16.)
	_cut(x-w*.5-1.,y,w+2.,top-y-10.,color,13.)
	_cut(x-w*.5+12.,y,w-19.,3.,PAPER,1.)
	var ny:float=(y+top-10.)*.5
	var fs:=40 if i==0 else 28
	_type(str(rows[i].name).to_upper(),x-(19. if you else 0.),ny,fs,INK,w-121.)
	if you:
		_cut(x+w*.5-78.,ny-13.,56.,26.,INK,6.)
		_label("YOU",x+w*.5-50.,ny,14,PAPER,45.)
	for j in 8:
		var cell_x:float=x+(j%4-1.5)*(w-17.)*.25
		var cell_y:=top+18.+(j/4)*61.
		var value:String=_values[i][page][j]
		_type(value,cell_x,cell_y,25,color if j==0 else PAPER,86.,.048)
		_label(LABELS[page][j],cell_x,cell_y+22.,13,STEEL,88.)
		if j%4<3:
			var line_x:=cell_x+(w-17.)*.125
			draw_line(Vector2(line_x,cell_y-7.),Vector2(line_x,cell_y+25.),Color("444967"),1.,true)
	draw_line(Vector2(x-w*.5+15.,top+54.),Vector2(x+w*.5-15.,top+54.),Color("464762"),1.,true)

func _button(key:String,label:String,shortcut:String,offset:float):
	var slot:Rect2=TARGETS[key]
	var x:=slot.get_center().x
	var y:=slot.get_center().y+offset
	var w:=slot.size.x
	var h:=slot.size.y
	var hot:=key==_hover
	var primary:=key=="retry"
	if hot:y-=3.
	var bg:=PAPER if hot else GOLD if primary else NAVY
	var fg:=INK if hot or primary else PAPER
	_cut(x-w*.5,y-h*.5,w,h,bg,14.)
	_cut(x-w*.5+23.,y-14.,63.,28.,fg,7.)
	_label(shortcut,x-w*.5+54.,y,14,bg,52.)
	_type(label,x+28.,y,27 if primary else 21,fg,w-110.)

func _draw():
	if game==null:return
	_heading()
	if elapsed>.93:
		var p:Vector2=stage.camera.unproject_position(stage.cup.global_position+Vector3(.235,.504,0))
		var r:=pow(maxf(0.,cos(3.33*elapsed+1.8)),8.)*19.
		if r>1.:_spark(p,r)
	var slide:=1.-smoothstep(1.39,1.96,elapsed)
	if slide>=1.:return
	draw_rect(Rect2(0,573.+slide*329.,1440,260.),INK)
	for i in [1,2,0]:
		var shift:=1.-smoothstep(1.37+.037*i,1.94+.037*i,elapsed)
		_rank(i,shift*329.)
	var offset:=(1.-smoothstep(1.61,2.06,elapsed))*110.
	_button("page","MORE STATS" if page==0 else "MATCH STATS","X" if game.pad else "TAB",offset)
	_button("retry","PLAY AGAIN","A" if game.pad else "ENTER",offset)
	_button("menu","ROSTER","Y" if game.pad else "M",offset)
