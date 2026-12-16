extends Node2D
## One local caption at a time. All animation uses fighter time, including
## the projection shader, so pause, retry and slow motion stay in sync.
const DISPLAY = preload("res://art/Anton.ttf")
const INK := Color("090923")
const PAPER := Color("fff9ec")
const AMBER := Color("ff9235")
const CYAN := Color("48ecff")
const GOLD := Color("ffe830")
const RED := Color("ff4766")
const LIME := Color("78ffb9")
const CARDS := {
	"blink": ["CUT & PASTE", "CLAUDE   //   BLINK", AMBER, 1.],
	"deploy": ["DEPLOY!", "ENTER   //   FINISHER", GOLD, .48],
	"shield": ["SHIELD ONLINE", "CLAUDE   //   GUARD", AMBER, .32],
	"parry": ["DENIED!", "HIT ABSORBED", AMBER, .52],
	"attack": ["SIC ’EM!", "CODEX   //   ATTACK", CYAN, .34],
	"seek": ["FETCH!", "LOOT   //   TRACKING", GOLD, .35],
	"ko": ["OFFLINE", "AGENT DOWN", RED, .22],
	"reboot": ["BACK ONLINE", "AGENT REBOOTED", LIME, .2],
}
var screen := ColorRect.new()
var age := 0.
var intro := false
var title := ""

func install(h):
	screen.material=ShaderMaterial.new()
	screen.material.shader=preload("res://vibe_screen.gdshader")
	screen.name="VibeScreen"
	screen.show_behind_parent=true
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	screen.hide()
	h.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.add_child(self)
	hide()

func sync(d:Dictionary):
	hide()
	screen.hide()
	if d.get("kind",-1)!=3 or d.get("mode","")!="game" or d.get("big_map",false):return
	var actor=d.gear.fighter
	var v=actor.vibe
	if v==null:return
	title=v.cue
	var suit=v.suit
	var progress:float=suit.age/suit.ACTIVATE
	intro=suit.active and progress<1.08
	age=progress if intro else v.cue_age
	var punch:=0.
	var color:=CYAN
	# Keep the optic and the pilot clear. The screen treatment falls away
	# on takeoff so there is no persistent tint while aiming.
	var flare:=smoothstep(.69,.76,progress)*(1.-smoothstep(.77,.99,progress))
	var grade:=smoothstep(.0,.26,progress)*(1.-smoothstep(.71,1.04,progress))
	if intro:
		punch=.63*(1.-smoothstep(.04,.29,age))+.8*flare
	elif CARDS.has(title):
		punch=float(CARDS[title][3])*(1.-smoothstep(.018,.35,age))
		color=CARDS[title][2]
	if (grade>0. or punch>0.) and d.gear.trip<=0. and d.gear.nightmare<=0.:
		screen.show()
		screen.material.set_shader_parameter("impact",punch)
		screen.material.set_shader_parameter("shift",grade)
		screen.material.set_shader_parameter("accent",color)
		screen.material.set_shader_parameter("t",d.elapsed)
	visible=intro or (age<.94 and CARDS.has(title) and not v.typing)
	if visible:queue_redraw()

func _draw():
	if intro:_overdrive()
	else:_caption()

# Lettering and ink shadows share the same baseline while the plates and
# second colour separate on impact. Keep the title clear of the aiming dot.
func _letters(s:String,point:Vector2,size:int,width:float,fg:Color,accent:Color,opacity:float,split:float):
	var w:=DISPLAY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var sy:=float(size)/60.
	var base:=Vector2(-w*.5,(DISPLAY.get_ascent(size)-DISPLAY.get_descent(size))*.5)
	var mat:=Transform2D(Vector2(width/w,0.),Vector2(-.235,1.),point)
	draw_set_transform_matrix(mat)
	var at:=Vector2(-5.,5.)*sy
	draw_string_outline(DISPLAY,base+at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,roundi(12.*sy),Color(INK,opacity))
	draw_string(DISPLAY,base+at+Vector2.LEFT*split,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(accent,opacity))
	if split>1.:draw_string(DISPLAY,base+Vector2(split,-1.),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(RED,.72*opacity))
	draw_string_outline(DISPLAY,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,roundi(6.*sy),Color(INK,opacity))
	draw_string(DISPLAY,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(fg,opacity))
	draw_set_transform(Vector2.ZERO)

func _slash(at:Vector2,w:float,height:float,c:Color):
	var r:=Vector2(w,0)
	var d:=Vector2(-height*.34,height)
	draw_colored_polygon(PackedVector2Array([at,at+r,at+r+d,at+d]),c)

func _tag(s:String,at:Vector2,tint:Color,opacity:float,fs:int):
	var w:=DISPLAY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var width:=w+27.
	var h:=fs+9.
	var origin:=at-Vector2(width,h)*.5
	_slash(origin+Vector2(-5,4),width+8,h,Color(INK,opacity))
	_slash(origin,width,h,Color(tint,opacity))
	for j in 3:_slash(origin+Vector2(width+6+j*8,0),4.,h,Color(tint,opacity*(1.-.24*j)))
	draw_string(DISPLAY,at+Vector2(-w*.5-3.,(DISPLAY.get_ascent(fs)-DISPLAY.get_descent(fs))*.5),s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(INK,opacity))

func _star(at:Vector2,r:float,c:Color):
	var rays:=PackedVector2Array()
	for j in 8:
		var v:=Vector2.RIGHT.rotated(j*PI*.25)
		rays.append(at+v*Vector2(.7,1.)*r*(.2 if j%2 else 1.))
	if r>.05:draw_colored_polygon(rays,c)

func _overdrive():
	# Stagger the two title plates. On the visor snap the upper label
	# confirms the boot while the lower stripe throws a highlight.
	var arrive:=smoothstep(.02,.17,age)
	var slam:=smoothstep(.135,.25,age)
	var leave:=smoothstep(.93,1.06,age)
	var fade:=arrive*(1.-leave)
	if fade<=0.:return
	var flare:=sin(PI*smoothstep(.68,.86,age))
	position=Vector2(1054.+(1.-arrive)*133.+leave*81.,202.-12.*age)
	rotation=-.077
	scale=Vector2.ONE*(.91+.035*sin(PI*slam)+.064*flare)
	var offset:=126.*(1.-arrive)
	var lower:=91.*(1.-slam)
	_slash(Vector2(-133.-offset,68.),294.,6.,Color(CYAN,fade))
	_slash(Vector2(-157.+offset,78.),138.+flare*174.,3.,Color(PAPER,fade))
	var ready:=age>=.735
	_tag("SUCCESS" if ready else "AGENT ORCHESTRATION",Vector2(-6.,-95.),LIME if ready else CYAN,fade,18)
	_letters("CODEX",Vector2(-32.-offset,-43.),76,196.,PAPER,AMBER,fade,offset*.14)
	_letters("OVERDRIVE",Vector2(9.+lower,26.),79,344.,GOLD,CYAN,fade*slam,lower*.17)
	_star(Vector2(143,-45),17.*slam+14.*flare,Color(PAPER,fade))
	_star(Vector2(124,-68),7.*slam,Color(GOLD,fade))

func _caption():
	var row:Array=CARDS[title]
	var ink:Color=row[2]
	var arrive:=smoothstep(.0,.125,age)
	var out:=smoothstep(.73,.94,age)
	var fade:=1.-out
	var burst:=1.-smoothstep(.05,.245,age)
	var rise:=sin(PI*smoothstep(.04,.26,age))
	position=Vector2(1135.+(1.-arrive)*243.-out*103.,377.-age*37.+(1.-arrive)*30.)
	rotation=-.10-.067*(1.-arrive)+.03*age
	scale=Vector2.ONE*(.94+.07*rise+.08*age-.18*out)
	var w:=clampf(row[0].length()*29.,209.,391.)
	var x:=-w*.5
	# Solid ink spear and short chromatic speed trails. Its tapered tip
	# points back toward the rival without covering their health bar.
	var plate:=PackedVector2Array([Vector2(x-75,26),Vector2(x+29,-15),Vector2(-x+57,-36),Vector2(-x+23,-5),Vector2(-x+51,3),Vector2(-x-21,31),Vector2(x-40,44),Vector2(x-14,24)])
	draw_colored_polygon(plate,Color(INK,.95*fade))
	_slash(Vector2(x-44.+out*150.,34.),w+65.,5.,Color(ink,fade))
	for j in 7:
		var k:=-1. if j%2 else 1.
		var at:=Vector2(k*(w*.5+12.+(1.-burst)*81.)-j*4.,-55.+j*16.)
		_slash(at,21.+burst*(33.+j*8.),2.+j%3,Color(ink if j%3 else PAPER,burst*fade))
	_tag(row[1],Vector2(27.-(1.-arrive)*40.,-46.),ink,fade,17)
	_letters(row[0],Vector2.ZERO,56,w,PAPER,ink,fade,burst*7.)
	_star(Vector2(-x+23,-23),18.*fade*(.6+rise),Color(ink,fade))
	_star(Vector2(x-27,10),9.*fade,Color(PAPER,fade))
