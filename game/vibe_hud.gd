extends RefCounted
## Drawn on the shared 1440 × 810 canvas. Owns presentation only, including
## the terminal opening animation. Combat and input live on the fighter.
const INK := Color("070e1c")
const BASE := Color("102336")
const WHITE := Color("eefbff")
const DIM := Color("adbfdb")
const ORANGE := Color("ff9658")
const CYAN := Color("65d7ff")
const GOLD := Color("ffe434")
const ALERT := Color("ff7288")
const TINT := [ORANGE,CYAN,GOLD]
const COMMANDS := ["shield","seek","attack"]
const BRIEF := ["Intercept","Fetch","Infect","Pursue"]
const CLAUDE := preload("res://companions/claude.svg")
var mono := SystemFont.new()
var _opened := -1.
var _free_agents := -1
var _basic_changed := -1.

func _init():
	mono.font_names = PackedStringArray(["Menlo","Consolas","DejaVu Sans Mono","Monospace"])
	mono.font_weight = 600

func _text(h,s:String,x:float,y:float,size:int,col:Color,width:=0.):
	var w:=mono.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var sx:=minf(1.,width/maxf(w,1.)) if width>0. else 1.
	h.draw_set_transform(Vector2(x,y),0.,Vector2(sx,1.))
	h.draw_string(mono,Vector2(0,(mono.get_ascent(size)-mono.get_descent(size))*.5),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)
	h.draw_set_transform(Vector2.ZERO)

# Match the physical agents. Their silhouettes stay readable at HUD scale.
func glyph(h,i:int,x:float,y:float,w:float):
	var center:=Vector2(x,y)+Vector2.ONE*w*.5
	h.draw_set_transform(center,0.,Vector2.ONE*w/50.)
	match i:
		0:
			h.draw_texture_rect(CLAUDE,Rect2(-20,-20,40,40),false,ORANGE)
		1:
			h.draw_circle(Vector2(-12,3),10,CYAN,true,-1,true)
			h.draw_circle(Vector2(-2,-4),13,CYAN,true,-1,true)
			h.draw_circle(Vector2(11,2),11,CYAN,true,-1,true)
			h.draw_rect(Rect2(-12,-5,24,18),CYAN)
			h.draw_polyline(PackedVector2Array([Vector2(-10,-6),Vector2(-4,0),Vector2(-10,6)]),INK,3.4,true)
			h.draw_line(Vector2(-1,6),Vector2(9,6),INK,3.4,true)
		2:
			h.draw_circle(Vector2(-3,1),17,GOLD,true,-1,true)
			h.draw_circle(Vector2(4,-5),15,Color("452368"),true,-1,true)
			for n in 2:
				var pt:=Vector2(9,-5) if n==0 else Vector2(17,-16)
				var r:=7. if n==0 else 3.5
				h.draw_colored_polygon(PackedVector2Array([pt+Vector2.UP*r,pt+Vector2(1.5,-1.5),pt+Vector2.RIGHT*r,pt+Vector2(1.5,1.5),pt+Vector2.DOWN*r,pt+Vector2(-1.5,1.5),pt+Vector2.LEFT*r,pt-Vector2.ONE*1.5]),WHITE)
	h.draw_set_transform(Vector2.ZERO)

func roster(h):
	h._bar(49,460,463,34,INK,7)
	h._keycap("KEY X" if h.pad else "X",83,477,54 if h.pad else 39,CYAN)
	_text(h,">",120,477,20,WHITE)
	for i in 3:
		_text(h,COMMANDS[i],147+i*113,477,18,[ORANGE,GOLD,CYAN][i])

# One five-part meter per power instead of another health panel. The
# ability cooldown keeps running behind the KO countdown.
func slot_label(h,a,i:int,x:float)->String:
	var v=a.vibe
	if i<2:
		var respawn:float=v.respawn[i]
		var tint:Color=ALERT if respawn>0. else TINT[i]
		h._bar(x+3,665,73,32,Color(INK,.93),6)
		h._copy("Reboot" if respawn>0. else "Claude" if i==0 else "Codex",x+40,675,14,tint,true,60)
		for j in 5:
			var at:=Vector2(x+10+j*12,687)
			var fill:=clampf(v.hp[i]/5.-j,0.,1.)
			h.draw_rect(Rect2(at,Vector2(10,5)),Color("425572"))
			if fill>0.:h.draw_rect(Rect2(at,Vector2(10*fill,5)),tint)
		if respawn>0.:return "%.1fs"%respawn
		if i==1 and v.p.target!=null:return "%.1fs"%v.p.remaining
		if i==1 and a.ult>0.:return "AUTO"
		if not v.available(i):return "BUSY"
	if a.silence>0.:return "LOCK"
	if i==2 and h.data.charge>=99.99 and a.ult<=0. and (not v.can_start_ultimate() or a.gear.flight.on):return "WAIT"
	return ""

func draw(h,a):
	var v=a.vibe
	if v==null:return
	var t:float=h.data.elapsed
	if is_instance_valid(v.p.target):
		_reveal(h,a)
		if not v.typing:_remote(h,v)
	if v.typing:
		if _opened<0. or _opened>t:_opened=t
		_terminal(h,v,t-_opened)
	else:
		_opened=-1.
		_status(h,a)
		if v._carrying and v._courier<2:_incoming(h,a)
	if a.ult<=0.:_basic_readout(h,a)
	if a.ult>0.:
		_ultimate(h,a)
	elif a.ult_age>=8. and a.ult_age<10.:
		_debrief(h,a.ult_age-8.)

# Show the next basic even during recovery. Q/F cooldowns don't take an
# agent out of the string, only an assignment or a knockout does.
func _basic_readout(h,a):
	var count:int=a.vibe.free_agents()
	var t:float=h.data.elapsed
	if count!=_free_agents or t<_basic_changed:
		_basic_changed=t
		_free_agents=count
	var flash:=1.-smoothstep(0.,.33,t-_basic_changed)
	var x:=26.+roundf(8.*flash)
	var weak:=count==0
	var tint:=ALERT if weak else GOLD if count==1 else CYAN
	var ink:=INK if weak else WHITE
	var badge:=126. if weak else 86.
	var width:=308. if weak else 275.
	h._bar(x,632,width,40,Color(INK,.96),10.)
	if weak:
		# Keep the warning visible without strobing the entire panel.
		h._bar(x+3,635,width-6.,34,ALERT.lerp(WHITE,.26*flash),9.)
		for i in 2:
			h._bar(x+width+1.+i*11.,632,15,40,Color(ALERT,.67+.25*sin(t*6.-i)),10.)
	h._bar(x+3,635,badge,34,INK if weak else tint.lerp(WHITE,.48*flash),9.)
	h._type("WEAK MELEE" if weak else "BASIC",x+4.+badge*.5,652,19,ALERT if weak else INK,badge-21.,true)
	h._copy("Laptop only" if weak else "1 agent" if count==1 else "2 agents",x+badge+13.,652,17,ink,false,94. if weak else 76.)
	if weak:
		h._type("%.1f m"%a.opener_range(),x+width-43.,652,18,INK,51.,true)
	else:
		var percent:=roundi(100.*a.vibe.SOLO_SCALE) if count==1 else 100
		h._type("%d%% DMG"%percent,x+width-56.,652,18,tint,83.,true)

func _status(h,a):
	var v=a.vibe
	var ready:bool=v.cooldown<=0. and a.silence<=0.
	if a.ult<=0.:
		var tint:=CYAN if ready else DIM
		h._bar(26,586,254 if ready else 209,40,Color(INK,.95),10)
		h._keycap("KEY X" if h.pad else "X",65,606,55 if h.pad else 39,tint)
		h._copy("Prompt Engineering" if ready else "Locked" if a.silence>0. else "Ready in %.1fs"%v.cooldown,99,606,17,WHITE,false,163 if ready else 119)
		if not ready:
			h.draw_rect(Rect2(41,622,174*(1.-clampf(v.cooldown/8.,0.,1.)),3),CYAN)
	var y:=609. if a.ult>0. else 563.
	if v.shield>0.:
		h._bar(35,y-16,178,32,Color(INK,.94),8)
		_icon(h,0,Vector2(60,y),ORANGE)
		h._copy("Shield   %.1fs"%v.shield,85,y,16,ORANGE)
		y-=39.
	if v._enemy!=null:
		h._bar(35,y-17,241,34,Color(INK,.94),8)
		_icon(h,2,Vector2(59,y),CYAN)
		h._type("CODEX",78,y,16,CYAN,59.)
		for i in v.ATTACK_TICKS:
			var color:=CYAN if i<v._hits else Color("384c66")
			if i==v._hits:color=color.lerp(WHITE,1.-smoothstep(0.,.27,v._next_hit-v._elapsed))
			h._bar(148.+19.*i,y-6.,16.,12.,color,4.)
		y-=39.
	if v.notice_time>0. and v.notice and v.notice not in ["Shield online","Codex dispatched"] and not (v.notice=="Retrieving loot" and v._carrying):
		var w:=clampf(h.body.get_string_size(v.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+43,165.,390.)
		h._bar(35,y-18,w,36,Color(INK,.94),8)
		h._copy(v.notice,55,y,16,WHITE,false,w-38)

func _icon(h,i:int,p:Vector2,col:Color):
	h.draw_set_transform(p)
	match i:
		0:
			h.draw_polyline(PackedVector2Array([Vector2(0,-9),Vector2(8,-6),Vector2(7,4),Vector2(0,10),Vector2(-7,4),Vector2(-8,-6),Vector2(0,-9)]),col,2.,true)
		1:
			h.draw_circle(Vector2(-2,-2),6.5,col,false,2.,true)
			h.draw_line(Vector2(3,3),Vector2(9,9),col,2.5,true)
		2:
			for dx in [-7.,1.]:
				h.draw_polyline(PackedVector2Array([Vector2(dx,-7),Vector2(dx+6,0),Vector2(dx,7)]),col,2.6,true)
	h.draw_set_transform(Vector2.ZERO)

# Register pressed keys against the match clock, independent of render rate.
# The flash ends before the next key on a slow keyboard, or overlaps the
# cursor stroke on a fast one. Nothing here delays accepting real input.
var _previous := ""
var _pulse_at := -2.
var _error_at := -2.
var _error := ""
const CMD_TINT := [ORANGE,GOLD,CYAN]
const AQUA := Color("49fff2")
const VIOLET := Color("ac79ff")

func _terminal(h,v,age:float):
	var s:String=v.typed
	if age==0.:
		_previous=""
		_error=""
		_pulse_at=-2.
		_error_at=-2.
	if s!=_previous:
		_previous=s
		_pulse_at=age
	if v.error!=_error:
		_error=v.error
		if _error:_error_at=age
	var beat:=1.-smoothstep(0.,.21,age-_pulse_at)
	var shake:=1.-smoothstep(0.,.25,age-_error_at)
	var active:=-1
	if s:
		for i in 3:
			if COMMANDS[i].begins_with(s):
				active=i
				break
	var complete:bool=active>=0 and s==COMMANDS[active] and _error.is_empty()
	var tint:Color=ALERT if _error or (active<0 and s) else AQUA if active<0 else CMD_TINT[active]
	var x:=roundf(28.+shake*sin(age*92.)*9.+beat*2.)
	var y:=roundf(300.+10.*(1.-smoothstep(0.,.16,age)))
	# A CRT line opens into a clipped shell. Keystrokes skip the unfolding
	# so fast players can always see the prompt they are editing.
	var boot:=1. if s else smoothstep(0.,.17,age)
	var extent:=52.+258.*boot
	var w:=414.
	h._poly([x+6,y+8,x+w+6,y+8,x+w+6,y+extent-16,x+w-18,y+extent+8,x+6,y+extent+8],Color(INK,.68))
	h._poly([x,y,x+w,y,x+w,y+extent-24,x+w-24,y+extent,x,y+extent],Color(INK,.965))
	h.draw_polyline(PackedVector2Array([Vector2(x,y+extent),Vector2(x+w-24,y+extent),Vector2(x+w,y+extent-24),Vector2(x+w,y+4)]),Color(tint,.65),2.,true)
	h.draw_rect(Rect2(x,y,w,43),BASE)
	h.draw_rect(Rect2(x,y,w,3),tint)
	h.draw_rect(Rect2(x,y,4,extent),Color(tint,.45))
	# The split masthead slashes kick forward when a prompt changes.
	var tag_x:=x-10.-(1.-boot)*46.+beat*5.
	h._bar(tag_x+3,y-31,218,39,INK,13.)
	h._bar(tag_x,y-35,218,39,tint,13.)
	h._type("PROMPT ENGINEERING",tag_x+18,y-16,20,INK,180)
	for j in 3:
		h._bar(tag_x+212.+j*13.,y-35,18,39,Color(tint,1.-j*.26),13.)
	for j in 3:h.draw_circle(Vector2(x+21+17*j,y+23),5.,[Color("ff635d"),Color("fec049"),Color("2cd361")][j],true,-1.,true)
	_text(h,"dylan@macbook",x+76,y+23,15,WHITE)
	for j in 2:
		var gx:=x+303.+j*58.
		var ok:bool=v.available(j)
		glyph(h,j,gx-16.,y+7,32.)
		h.draw_circle(Vector2(gx+20.,y+23),3.6,h.MINT if ok else ALERT,true,-1.,true)
		if ok and beat>0.:h.draw_circle(Vector2(gx+20.,y+23),5.+7.*(1.-beat),Color(h.MINT,beat),false,1.,true)
	if extent<125.:return
	# The faint trailing letters are a hint only. Enter never completes a command.
	h.draw_rect(Rect2(x+13,y+55,388,63),BASE)
	h.draw_rect(Rect2(x+13,y+55,388,63),Color(tint,.035+beat*.12))
	h.draw_rect(Rect2(x+13,y+55,4,63),tint)
	h._type(">",x+33.+beat*3.,y+87,26,tint,21,true,0,0.)
	var fs:=30
	var pen:=minf(322.,mono.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x)
	if s.is_empty():
		_text(h,"Type a command",x+62,y+87,21,DIM)
	elif active>=0:
		_text(h,COMMANDS[active],x+58,y+87,fs,Color("6d829a"))
	# Punch up the last letter with a brief chromatic split.
	if beat>0. and s:
		_text(h,s,x+58+4.*beat,y+87,fs,Color(tint,.68*beat),322)
		_text(h,s,x+58-3.*beat,y+87,fs,Color(VIOLET,.62*beat),322)
	_text(h,s,x+58,y+87,fs,WHITE,322)
	if fmod(age,.92)<.59 or beat>.04:
		h.draw_rect(Rect2(x+56+pen,y+71-beat*4.,3.,31.+beat*8.),tint)
	if s.length()<12:
		for i in 13:
			var u:=sin(age*8.+i*2.1)
			var height:=3.+absf(u)*(5.+beat*27.)
			h.draw_rect(Rect2(x+317.+i*5.,y+87-height*.5,3,height),Color(tint,.42+.34*beat))
	for i in 3:
		var at:=y+144.+i*40.
		if at+18.>y+extent:break
		var c:Color=CMD_TINT[i]
		var selected:=active==i
		var loading:=smoothstep(.08+.036*i,.21+.036*i,age) if not s else 1.
		var dx:=roundf(x-(1.-loading)*19.+(4.+beat*4. if selected else 0.))
		var ok:bool=v.available(0) if i==0 else v.available(1) if i==2 else v.available(0) or v.available(1)
		if selected:
			h._bar(dx+8,at-18,386,36,c,9.)
			h._bar(dx+398,at-18,13,36,c,7.)
			h.draw_texture_rect(h.dot_tile,Rect2(dx+300,at-18,80,35),true,Color(INK,.16))
			# A single light strip sweeps along each confirmed keypress.
			if beat>0.:
				h._bar(dx+19.+(1.-beat)*335.,at-18,30,36,Color(WHITE,.35*beat),9.)
		_icon(h,i,Vector2(dx+36,at),INK if selected else c)
		_text(h,COMMANDS[i],dx+59,at,19,INK if selected else c)
		var help:="Block 1 hit · up to %d s"%v.ARMOR_TIME
		if i==1:help="Fetch nearest loot · %d m"%v.SEEK_RANGE
		if i==2:help="Nearest · %d × %d dmg · %d m"%[v.ATTACK_TICKS,v.ATTACK_DAMAGE,v.ATTACK_RANGE]
		h._copy(help if ok else "Agent unavailable",dx+159,at,16,INK if selected else WHITE if ok else DIM,false,222)
	if boot<1.:return
	h.draw_line(Vector2(x+13,y+251),Vector2(x+397,y+251),Color("364962"),1.)
	if _error:
		h._copy(_error,x+24,y+278,17,ALERT,false,344)
	else:
		h._keycap("ESC",x+45,y+278,51,DIM)
		h._copy("Close",x+81,y+278,16,DIM)
		h._keycap("ENTER",x+276,y+278,77,tint if complete else WHITE)
		h._copy("Run",x+321,y+278,16,tint if complete else WHITE)
	if age<.46:
		var scan:=y+43.+smoothstep(.13,.46,age)*263.
		h.draw_rect(Rect2(x+4,scan-18,401,18),Color(tint,.055))
		h.draw_rect(Rect2(x+4,scan,401,1),Color(tint,.29))

# Attach a name and distance to the actual moving reward. Keep the tag
# on screen even when the nearest pickup starts behind the player.
func _incoming(h,a):
	var v=a.vibe
	var camera:Camera3D=a.arena.cam
	var item:Vector3=v._box.node.global_position
	var local:=camera.to_local(item)
	var spot:Vector2
	if camera.is_position_behind(item):
		spot=Vector2(-500. if local.x<0. else 1940.,395.)
	else:spot=camera.unproject_position(item)
	if not spot.is_finite():return
	var side:float=-1. if spot.x>1050. or spot.x<80. else 1.
	var clearance:=clampf(520./maxf(1.,-local.z),26.,88.)
	var center:Vector2=(spot+Vector2(side*(127.+clearance),-17.)).clamp(Vector2(146,202),Vector2(1294,460))
	var attach:=center-Vector2(side*91.,0.)
	var arrow:=attach.direction_to(spot)
	var tint:=GOLD
	if attach.distance_to(spot)>25.:
		var tip:=attach+arrow*minf(attach.distance_to(spot)*.52,33.)
		h.draw_line(attach,tip,INK,6.,true)
		h.draw_line(attach,tip,tint,2.,true)
		h.draw_circle(tip,4.,tint)
	var x:=center.x-93.
	var y:=center.y
	h._bar(x,y-21.,186.,45.,Color(INK,.93),9.)
	h._bar(x+3.,y-25.,108.,21.,tint,6.)
	h._type("INBOUND",x+14.,y-15.,15,INK,85.)
	h._type("%d m"%ceili(a.position.distance_to(item)),x+147.,y-11.,16,tint,53.,true)
	h._type(a.arena.LOOT.title(v._box.id),x+12.,y+8.,17,WHITE,158.)

func _remote(h,v):
	var key:="RB" if h.pad else "F"
	var left:float=v.p.remaining
	var travel:=1.-smoothstep(0.,.14,5.-left)
	var x:=roundf(1083.+travel*335.)
	var hold:=clampf(v.hold/.35,0.,1.)
	var tint:=CYAN.lerp(AQUA,hold)
	h._bar(x+4,552,334,107,Color(INK,.62),15.)
	h._bar(x,546,334,107,Color(INK,.965),15.)
	h._bar(x+5,543,224,34,tint,10.)
	h._bar(x+221,543,18,34,tint,9.)
	h._type("REMOTE ACCESS",x+29,560,21,INK,170)
	h._type("%.1f s"%left,x+280,562,21,WHITE if left>1. else ALERT,70,true)
	h._copy("Tap %s   Force Quit"%key,x+24,596,16,WHITE)
	h._copy("Hold %s   Swap"%key,x+24,618,16,AQUA if hold>0. else WHITE)
	# Each segment is one remaining tick. Holding for a swap fills the ring.
	for i in 5:
		var start:=x+20.+i*58.
		var f:=clampf(left-i,0.,1.)
		h._bar(start,636,54,7,BASE,3.)
		if f>.002:h._bar(start,636,f*54,7,tint,3.)
	var center:=Vector2(x+271.,604.)
	h.draw_circle(center,22.,BASE,false,4.,true)
	var arc:=hold if hold>0. else left/5.
	h.draw_arc(center,22.,-PI*.5,-PI*.5+arc*TAU,32,tint,3.,true)
	glyph(h,1,center.x-17.,center.y-17.,34.)

func _reveal(h,a):
	var target=a.vibe.p.target
	var camera:Camera3D=a.arena.cam
	var p:Vector3=target.position+Vector3.UP*1.15
	var delta:=Vector2.ZERO
	if camera.is_position_behind(p):
		delta=Vector2(signf(camera.to_local(p).x)*900.,0.)
		if delta.x==0.:delta.x=900.
	else:delta=camera.unproject_position(p)-h.CENTER
	if not delta.is_finite():return
	var pos:Vector2=h.CENTER+delta
	var spot:=pos.clamp(Vector2(58,94),Vector2(1382,620))
	if spot.x>1190 and spot.y<260:spot.y=260
	if spot.x>1045 and spot.y>493:spot.y=493
	if a.vibe.typing and spot.x<480. and spot.y>220.:spot.x=480.
	if not a.vibe.typing and spot.x<391. and spot.y>467.:spot.x=391.
	var r:=24.+2.*cos(h.clock*6.)
	for stroke in [true,false]:
		var color:=INK if stroke else CYAN
		for i in 4:
			var axis:=Vector2.RIGHT.rotated(i*PI*.5+PI*.25)
			var point:=spot+axis*r
			var side:=axis.orthogonal()*8.
			h.draw_polyline(PackedVector2Array([point+side-axis*8.,point,point-side-axis*8.]),color,6. if stroke else 3.,true)
	if spot.distance_squared_to(pos)>25.:
		var dir:=(pos-spot).normalized()
		var tip:=spot+dir*(r+17.)
		h.draw_colored_polygon(PackedVector2Array([tip,tip-dir*14+dir.orthogonal()*8,tip-dir*14-dir.orthogonal()*8]),CYAN)
	h._type("%d m"%roundi(a.position.distance_to(target.position)),spot.x,spot.y+34.,15,CYAN,65,true,4)

# The portrait cuts away as the two symbols take up their stations.
func _ultimate(h,a):
	var age:float=a.ult_age
	if age<1.:return
	if age<3.47:
		var t:=age-1.
		var leave:=smoothstep(2.09,2.47,t)
		var entry:=smoothstep(0.,.18,t)
		var y:=61.-(1.-entry+leave)*102.
		var fade:=entry-leave
		var pop:=sin(PI*smoothstep(.335,.615,t))
		var ok:=t>.335
		# The two flanks extend from the command line under the success stamp.
		for j in 2:
			var sign_x:=float(j*2-1)
			var tint:=ORANGE if j==0 else CYAN
			var wing:=entry*(1.-leave)
			var end:=720.+sign_x*249.
			for k in 3:
				var w:=(98.-22.*k)*wing
				if w<1.:continue
				var x:=end+(5.+k*4.)*sign_x
				h._bar(minf(x,x+sign_x*w),y-11.+k*10,w,5.,Color(tint,fade*(1.-k*.18)),4.)
		h._bar(463,y-27,514,60,Color(INK,fade),18.)
		h._bar(471,y+27,486,4,Color(GOLD if ok else CYAN,fade),4.)
		var s:="AGENT ORCHESTRATION:"
		_text(h,s.left(floori(t*60.))+("" if ok else "_"),493,y,22,Color(WHITE,fade),268)
		if ok:
			h._bar(780,y-22,182,45,Color(h.MINT,fade),12.)
			h._type("SUCCESS",870,y-1.,roundi(30.+9.*pop),Color(INK,fade),148.,true,0,.19,-.055*pop)
		# Show which jobs are still running, including mid-intro KOs.
		var slide:=1.-smoothstep(.33,.58,t)+leave
		var x:=roundf(1189.+slide*297.)
		h._bar(x-18,252,230,162,Color(INK,.93),15.)
		h._bar(x-8,238,221,37,CYAN,11.)
		h._type("SUBAGENTS",x+12,256,20,INK,157)
		var active:=0
		for hp in a.vibe.p.sub_hp:
			if hp>0.:active+=1
		h._type("%02d"%active,x+168,256,20,INK,38)
		for i in 4:
			var elapsed:=t-.49-.155*i
			if elapsed<0.:break
			var line_y:=292.+i*32.
			var show_hp:bool=a.vibe.p.sub_hp[i]>0.
			var tint:=ORANGE if i<2 else CYAN
			var enter:=1.-smoothstep(0.,.14,elapsed)
			_text(h,BRIEF[i],x+14.+enter*36.,line_y,18,Color(WHITE if show_hp else DIM,1.-enter))
			var center:=Vector2(x+162.,line_y)
			if show_hp:
				h.draw_polyline(PackedVector2Array([center+Vector2(-5,0),center+Vector2(0,5),center+Vector2(9,-6)]),tint,3.+enter*2.,true)
			else:h.draw_line(center-Vector2(7,0),center+Vector2(7,0),ALERT,3.)
	# A live four-way health display and running clock for the chair.
	var dx:=-339.*(1.-smoothstep(1.,1.17,age))
	h._bar(25+dx,629,328,43,INK,10.)
	h._bar(25+dx,629,134,43,GOLD,10.)
	h._type("NIGHT SHIFT",43+dx,650,18,INK,98.)
	for i in mini(4,a.vibe.p.sub_hp.size()):
		var hp:float=a.vibe.p.sub_hp[i]
		var px:=172.+dx+31.*i
		h._bar(px,645.,27.,11.,BASE,3.)
		if hp>.01:h._bar(px,645.,27.*hp/12.,11.,ORANGE if i<2 else CYAN,3.)
		else:h.draw_line(Vector2(px+7.,656.),Vector2(px+20.,645.),ALERT,2.,true)
	h._type("%.1f"%a.ult,316.+dx,650.,18,GOLD,37.,true)
	h.draw_rect(Rect2(152.+dx,667.,189.*a.ult/8.,3.),GOLD)

func _debrief(h,age:float):
	var progress:=smoothstep(0.,.24,age)-smoothstep(1.76,2.,age)
	var x:=roundf(1045.+(1.-progress)*426.)
	var pop:=1.-smoothstep(.49,.78,age)
	var y:=roundf(256.+9.*(1.-progress))
	h._bar(x-1.,y-5.,365.,131.,INK,17.)
	h._bar(x-6.,y-10.,363.,131.,Color("162342"),17.)
	h.draw_texture_rect(h.dot_tile,Rect2(x+252.,y+1.,82.,110.),true,Color(CYAN,.13))
	h._bar(x-11.,y-19.,303.,41.,AQUA,12.)
	h._bar(x+293.,y-19.,21.,41.,AQUA,11.)
	h._type("ALL TASKS COMPLETED",x+14.,y+1.,23,INK,255)
	# Single numerical roll-up, then a stamped punchline.
	var n:=smoothstep(.08,.54,age)
	_text(h,"%d files changed"%roundi(47*n),x+20.,y+43.,16,DIM)
	_text(h,("3,842" if n==1. else str(roundi(3842*n)))+" lines added",x+20.,y+65.,16,DIM)
	if age>.49:
		var size:=roundi(24.+pop*6.)
		h._type("0 LINES WRITTEN BY YOU",x+166.,y+94.,size,GOLD,298.,true,4,.20,-.045-.07*pop)
