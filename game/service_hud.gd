extends RefCounted
## Denial of Service draws from the duel clock. No waiting on UI animations,
## separate hit tests or controls here. Coordinates share the arena's canvas.
const FIELD := Rect2(255,249,930,345)
const MID := Vector2(720,421.5)
const INK := Color("05091e")
const PANEL := Color("111b3a")
const PAPER := Color("f4fbff")
const MUTED := Color("b7c9eb")
const GOLD := Color("ffe541")
const CYAN := Color("41edff")
const RED := Color("ff586f")
const PINK := Color("ff2a9b")
const SIDE := [CYAN,RED]
const DEEP := [Color("1061b3"),Color("b11661")]
var _hits := [0,0]
var _stamp := [-1.,-1.]
var _age := -1.
var _view

func draw(h,d,defender_name:String,view=null):
	_view = d if view == null else view
	var t:float=_view.age
	var names:=["DYLAN M",defender_name]
	for i in 2:
		if t<_age or d.score[i]<_hits[i]:_stamp[i]=-1.
		if d.score[i]>_hits[i] and t>=_age:_stamp[i]=t
		_hits[i]=d.score[i]
	_age=t
	_back(h,t)
	if t<.46 and d.winner<0:
		_connect(h,d)
		return
	_heading(h,d,names)
	_field(h,t)
	if d.kind==0:_race(h,d,names)
	else:_rally(h,d)
	if d.winner<0:_instructions(h,d)
	else:_result(h,d,names)
	if t<.64:_shutters(h,1.-smoothstep(.46,.64,t))

func _shutters(h,cover:float):
	for side in [-1.,1.]:
		var y:float=416.+side*290.*(1.-cover)
		h.draw_rect(Rect2(216,y-278.*cover if side<0 else y,1008,278.*cover),Color(INK,cover))
		h.draw_line(Vector2(213,y),Vector2(1227,y),Color(CYAN if side<0 else RED,cover),cover*11.)
	_star(h,MID,86.*cover,Color(PAPER,cover))

func _connect(h,d):
	# Frame the live camera and keep the sweep between the two cubes visible.
	var t:float=_view.age
	var inbound:bool=d.human_side==1
	var accent:=RED if inbound else CYAN
	var stage:=smoothstep(0.,.16,t)
	var excite:=smoothstep(.32,.46,t)
	var direction:float=-1. if inbound else 1.
	var x:=720.+direction*(stage-1.)*211.
	var title:="INTRUSION DETECTED" if inbound else "TARGET LOCKED"
	var hint:="DEFEND" if inbound else "ATTACK"
	var scan:=smoothstep(.0,.42,t)
	for i in 2:
		var side:=1.-2.*i
		var tint:Color=SIDE[i]
		var center:=Vector2(720.-side*540.*stage,405.)
		# Four signal brackets converge on each fighter.
		for j in 4:
			var v:=Vector2(-1. if j%2==0 else 1.,-1. if j<2 else 1.)
			var at:=center+v*Vector2(142.,218.)*(1.24-.24*stage)
			h.draw_polyline(PackedVector2Array([at-Vector2(0.,v.y*47.),at,at-Vector2(v.x*49.,0.)]),Color(tint,stage),5.,true)
		for j in 11:
			var y:=198.+j*42.
			var offset:=fposmod(161.*j+944.*scan,600.)
			var start:=Vector2(720.-side*(703.-offset),y)
			h.draw_line(start,start+Vector2(side*69.,0.),Color(tint,.16+.37*excite),2.+j%3,true)
	h._bar(x-346.,56.,692.,90.,Color(INK,.95),32.)
	h._bar(x-345.,142.,690.*maxf(.01,scan),7.,accent,3.)
	h._type(title,x-5.,105.,52,RED,573,true)
	h._type(title,x+4.,99.,52,CYAN,573,true)
	h._type(title,x,101.,52,PAPER,573,true,3)
	h._bar(385,668,670,67,INK,23.)
	h._bar(385,668,212,67,accent,23.)
	h._type(hint,489,702,31,INK,168,true)
	h._type("TYPING RACE" if d.kind==0 else "PULSE RALLY",813,702,36,PAPER,361,true)
	var y:=792.-768.*scan
	h.draw_rect(Rect2(0.,y,1440.,3.),Color(accent,.71))
	_gradient(h,Rect2(0.,y+3.,1440.,44.),Color(accent,.17),Color(accent,0.))
	for i in 12:
		var line:=fposmod(83.*i+t*160.,810.)
		var edge:=excite*120.*(1.+sin(i*7.))
		h.draw_rect(Rect2(0,line,edge,3.+i%6),Color(accent,.47))
		h.draw_rect(Rect2(1440.-edge,line+50.,edge,4.+i%7),Color(accent,.47))
	h.draw_rect(Rect2(0,0,1440,810),Color(accent,.14*excite))
	# Bring the shutters together before unfolding the game from the center.
	if t>.34:_shutters(h,smoothstep(.34,.46,t))

func _gradient(h,r:Rect2,a:Color,b:Color):
	var p:=r.position
	var q:=r.end
	h.draw_polygon(PackedVector2Array([p,Vector2(q.x,p.y),q,Vector2(p.x,q.y)]),PackedColorArray([a,a,b,b]))

func _star(h,p:Vector2,r:float,c:Color):
	if r<.2:return
	var rays:=PackedVector2Array()
	for i in 8:
		rays.append(p+Vector2.from_angle(i*PI*.25)*r*(.19 if i%2 else 1.))
	h.draw_colored_polygon(rays,c)

func _back(h,t:float):
	# Open sides reveal the fighters and the walls of the coding cube.
	h.draw_rect(Rect2(0,0,1440,810),Color(INK,.26))
	_gradient(h,Rect2(0,0,1440,244),Color(INK,.91),Color(INK,0.))
	_gradient(h,Rect2(0,589,1440,221),Color(INK,0.),Color(INK,.91))
	for i in 2:
		var side:=1.-2.*i
		var c:Color=SIDE[i]
		var x:=1440.*i
		h.draw_texture_rect(h.dot_tile,Rect2(x+minf(0.,side*223.),0,223,177),true,Color(c,.10))
		# A drifting circuit trace, interrupted by cutouts around the stage.
		for j in 5:
			var y:=190.+j*117.
			var edge:=Vector2(x,y-47.*side)
			var turn:=Vector2(x+side*(38.+8.*j),edge.y)
			var inner:=turn+Vector2(47.*side,47.*side)
			var finish:=Vector2(x+side*238.,y)
			h.draw_polyline(PackedVector2Array([edge,turn,inner,finish]),Color(c,.23),1.5,true)
			var pin:=inner.lerp(finish,fposmod(t*.63+.34*j,1.))
			h.draw_line(pin-Vector2(13.*side,0.),pin,Color(c,.67),2.,true)
			h.draw_rect(Rect2(pin-Vector2(2.,2.),Vector2(4.,4.)),PAPER)
		for j in 3:
			var x0:=x+side*(87.+j*19.)
			h.draw_line(Vector2(x0,0.),Vector2(x0-48.,96.),Color(c,.79-j*.23),9.,true)

func _heading(h,d,names:Array):
	var t:float=_view.age
	var kick:=1.-smoothstep(.46,.67,t)
	for i in 2:
		var side:=1.-i*2.
		var x:=720.-side*(243.+kick*98.)
		var col:Color=SIDE[i]
		# The colored wings slide into opposite sides of the wordmark.
		for j in 3:
			var at:=Vector2(x-j*7.,49.+10.*j)
			h.draw_line(at,at-Vector2(side*(91.-j*25.),0.),Color(col,.89-.24*j),3.,true)
		_contender(h,d,names[i],i)
	h._type("DENIAL OF SERVICE",716.-kick*11.,62.,47,DEEP[0],448,true,8)
	h._type("DENIAL OF SERVICE",724.+kick*11.,58.,47,RED,448,true)
	h._type("DENIAL OF SERVICE",720.,57.,47,PAPER,448,true,3)
	# The same timer changes from the ready count into the live clock.
	var intro:bool=d.intro>0.
	var seconds:float=maxf(0.,d.intro if intro else d.left)
	var urgent:bool=seconds<=2. and not intro and d.winner<0
	var tint:=GOLD if intro else RED if urgent else PAPER
	h._poly([637,117,803,117,815,129,790,212,650,212,625,129],INK)
	h._type("GET READY" if intro else "TIME",720,137,17,tint if intro else MUTED,122,true,0,.05)
	h._type("%.1f"%seconds,720,174,44,tint,117,true,0,.09)
	h.draw_rect(Rect2(660,202,120,4),PANEL)
	h.draw_rect(Rect2(660,202,120.*clampf(seconds/(d.INTRO_TIME if intro else d.limit),0.,1.),4),tint)

func _contender(h,d,name:String,i:int):
	var t:float=_view.age
	var accent:Color=SIDE[i]
	var local:bool=d.human_side==i
	var offset:float=(1.-smoothstep(.46,.66,t))*176.*(i*2.-1.)
	var x:float=(188. if i==0 else 810.) + offset
	h._bar(x,122,442,85,Color(INK,.95),25)
	h._bar(x,201,417,6,accent,2)
	h._bar(x+25,122,417,2,Color(accent,.55),1.)
	h.draw_texture_rect(h.dot_tile,Rect2(x+57,127,307,72),true,Color(accent,.09))
	var face:=x+(66. if i==0 else 378.)
	h._bar(face-62,112,124,95,DEEP[i],27.)
	h._bar(face-54,106,108,101,accent,29.)
	var idx:int=h.NAMES.find(name)
	if idx>=0:h._pic(idx,face-52,103,102)
	else:
		# A rookie uses a simple anonymous profile in place of a roster face.
		h.draw_circle(Vector2(face,143.),19.,INK,true,-1.,true)
		h.draw_arc(Vector2(face,193.),30.,PI,TAU,28,INK,19.,true)
	var who:="YOU" if local else "RIVAL"
	h._bar(face-40,185,79,28,PAPER if local else INK,9.)
	h._type(who,face,199,18,INK if local else MUTED,60,true)
	var label:=x+(146. if i==0 else 105.)
	h._type(name,label,149,30,PAPER,202)
	var bonus:="+%d LETTER%s"%[d.level,"" if d.level==1 else "S"]
	if d.kind!=0:bonus="+%d%% PADDLE"%roundi(100.*(d.sizes[0]/d.sizes[1]-1.))
	var role:="ATTACK  /  "+bonus if i==0 else "DEFENSE  /  WINS TIES"
	h._type(role,label,184,16,accent,204,false,0,.09)
	var number:=x+(381. if i==0 else 55.)
	var pop:=1.-smoothstep(.0,.18,t-float(_stamp[i]))
	h._type(str(d.score[i]),number,162,roundi(44.+7.*pop),accent.lerp(PAPER,pop),55,true,0,.08)

func _field(h,t:float):
	# Full precision collision rectangle inside a cut-corner cabinet bezel.
	h._poly([263,228,1177,228,1209,260,1209,582,1177,615,263,615,231,582,231,260],Color(INK,.94))
	_gradient(h,FIELD,Color(PANEL,.95),Color("090c24"))
	for i in 31:
		var x:=FIELD.position.x+30.*i
		h.draw_line(Vector2(x,249),Vector2(x,594),Color(MUTED,.044))
	for i in 12:
		var y:=FIELD.position.y+30.*i
		h.draw_line(Vector2(255,y),Vector2(1185,y),Color(MUTED,.044))
	for i in 2:
		var x:=255.+i*930.
		var side:=1.-i*2.
		var tint:Color=SIDE[i]
		for j in 2:
			var y:=249.+j*345.
			var sy:=1.-2.*j
			var rail:=PackedVector2Array([Vector2(x-side*17.,y+sy*73.),Vector2(x-side*17.,y+sy*14.),Vector2(x+side*11.,y-14.*sy),Vector2(x+side*201.,y-14.*sy)])
			h.draw_polyline(rail,Color(tint,.21),9.,true)
			h.draw_polyline(rail,tint,3.,true)
			for n in 3:
				h._bar(x+side*(212.+n*14.)-7.,y-sy*14.-4.,12.,8.,Color(tint,.6+.32*sin(t*8.-n)),4.)
	h.draw_rect(FIELD,Color(MUTED,.24),false,1.)

func _race(h,d,names:Array):
	var side:=clampi(d.human_side,0,1)
	var t:float=_view.age
	var word:String=d.words[side]
	var n:=word.length()
	if n==0:return
	var done:int=d.score[side]
	var error:=clampf(float(d.mistake[side])/.28,0.,1.)
	var beat:=1.-smoothstep(.0,.20,t-float(_stamp[side]))
	var accent:Color=SIDE[side]
	var next:=GOLD.lerp(PINK,error)
	var title:="TYPE TO BREAK IN" if side==0 else "TYPE TO DEFEND"
	if error>0.:title="WRONG KEY"
	h._type(title,720,294,29,PINK if error>0. else PAPER,345,true)
	for i in 2:
		var x:=720.+(i*2.-1.)*184.
		for j in 3:
			h._bar(x+j*11.-14.,283,11,21,Color(next,.55+.33*sin(t*7.+j)),6.)
	# Each key remains in the same slot. Error feedback moves only the
	# active key, so the rest of the word stays readable during rapid input.
	var stride:=minf(81.,862./n)
	var w:=stride-8.
	for j in n:
		var current:=j==done
		var filled:=j<done
		var flash:=beat if j==done-1 else 0.
		var x:=720.+(j-(n-1)*.5)*stride
		var y:=391.-flash*5.
		if current:
			x+=error*6.*sin(t*89.)
			y-=8.+2.*sin(t*7.)
		var face:=next if current else accent.lerp(PAPER,flash) if filled else Color("1c2c4b")
		var cap:=Rect2(roundf(x-w*.5),roundf(y-46.),roundf(w),92.)
		h.draw_rect(cap.grow(4.),Color(next,.20) if current else INK)
		h.draw_rect(Rect2(cap.position+Vector2.DOWN*6.,cap.size),DEEP[side] if filled else Color("e88726") if current else Color("3c4d70"))
		h.draw_rect(cap,face)
		h.draw_rect(cap,Color(PAPER,.68 if current else .18),false,2.)
		if filled:
			h.draw_polyline(PackedVector2Array([Vector2(x-5.,y+31.),Vector2(x-1.,y+35.),Vector2(x+6.,y+27.)]),INK,2.5,true)
		if current:
			var ay:=y+65.-beat*6.
			h._poly([x-11.,ay+7.,x,ay-5.,x+11.,ay+7.],next)
		h._type(word[j],x,y-2.,51,INK if current or filled else PAPER,w-13.,true,0,.0)
		if flash>0.:
			_star(h,cap.position+Vector2(w-3.,5.),17.*flash,PAPER)
	# Shared distance scale makes a one-letter lead easy to spot.
	for i in 2:
		var y:=505.+i*43.
		var tint:Color=SIDE[i]
		h._type("YOU" if d.human_side==i else names[i],310,y,20,tint,144,false,0,.12)
		var pitch:=625./n
		for j in n:
			var x:=459.+pitch*j
			var c:=tint if j<d.score[i] else Color("344365")
			h._bar(x,y-7.,pitch-4.,14.,c,5.)
			if i==0 and j<d.level:h._bar(x+4.,y-7.,pitch-8.,3.,PAPER,2.)
		h._type("%d/%d"%[d.score[i],n],1114,y,19,PAPER,57,true,0,.08)

func _rally(h,d):
	var t:float=_view.age
	var glow:=clampf(float(d.boost)/.30,0.,1.)
	var r:float=FIELD.size.y*d.GATE_RADIUS
	var line_tint:=Color(MUTED,.36)
	for j in 23:
		var y:=FIELD.position.y+15.*j
		if absf(y+4.-MID.y)>r+15.:
			h.draw_line(Vector2(720,y),Vector2(720,y+8.),line_tint,2.)
	# Four spinning vanes surround the boost zone without covering the core.
	h.draw_circle(MID,r,Color(GOLD,.06+.13*glow),true,-1.,true)
	h.draw_circle(MID,r,Color(GOLD,.36+.62*glow),false,2.,true)
	if glow>0.:
		h.draw_circle(MID,r+57.*(1.-glow),Color(GOLD,glow),false,4.*glow,true)
	for i in 4:
		var start:=t*1.86+i*PI*.5
		h.draw_arc(MID,r+6.,start,start+.81,14,Color(GOLD,.81),4.,true)
		h.draw_arc(MID,r-6.,-start,-start+.47,10,Color(PAPER,.51),2.,true)
		h.draw_circle(MID+Vector2.from_angle(start)*(r+6.),3.,PAPER)
	for i in 2:
		var side:=1.-2.*i
		var accent:Color=SIDE[i]
		var x:float=FIELD.position.x+FIELD.size.x*(i+side*d.PADDLE_X)
		var y:float=FIELD.position.y+FIELD.size.y*_view.paddles[i]
		var width:float=FIELD.size.x*d.PADDLE_WIDTH
		var height:float=FIELD.size.y*d.sizes[i]
		var hit:=clampf(float(d.impact[i])/.20,0.,1.)
		var area:=Rect2(x-width*.5,y-height*.5,width,height)
		# The bright contact face always matches the collision rectangle.
		h.draw_line(Vector2(x,250),Vector2(x,593),Color(accent,.13),2.)
		h.draw_rect(area.grow(8.),Color(accent,.09+.21*hit))
		h.draw_rect(area.grow(3.),Color(accent,.23))
		h.draw_rect(area,accent.lerp(PAPER,hit))
		h.draw_rect(Rect2(x+side*(width*.5-2.)-2.,area.position.y,4.,height),PAPER)
		for j in 3:
			h.draw_line(Vector2(x-3.,y-8.+j*8.),Vector2(x+3.,y-11.+j*8.),INK,2.,true)
		# Plate and hit sparks sit on the goal side of the paddle.
		var fin_x:=x-side*16.
		h._poly([fin_x,y-height*.39,fin_x-side*9.,y-height*.26,fin_x-side*9.,y+height*.26,fin_x,y+height*.39],Color(accent,.72))
		if hit>0.:
			for j in 6:
				var dir:=Vector2(side,(j-2.5)*.83).normalized()
				h.draw_line(Vector2(x,y)+dir*(13.+(1.-hit)*35.),Vector2(x,y)+dir*(23.+(1.-hit)*44.),Color(accent,hit),3.,true)
		for j in 2:
			var at:=MID+Vector2(side*(j*15.+19.),0.)
			h.draw_polyline(PackedVector2Array([at+Vector2(-8.*side,-11),at,at+Vector2(-8.*side,11)]),Color(GOLD,.27+.14*sin(t*10.-j)),4.,true)
	_core(h,d,glow)

func _core(h,d,glow:float):
	var p:Vector2=FIELD.position+FIELD.size*_view.ball
	var v:Vector2=FIELD.size*d.velocity
	var r:float=FIELD.size.x*d.BALL_RADIUS.x
	var tint:=GOLD.lerp(PAPER,glow)
	if d.intro>0. and v.length_squared()>.01:
		var axis:=v.normalized()
		var tip:=p+axis*(131.+8.*sin(_view.age*11.))
		var edge:=axis.orthogonal()*13.
		h.draw_line(p+axis*62.,tip-axis*19.,GOLD,5.,true)
		h.draw_colored_polygon(PackedVector2Array([tip,tip-axis*24.+edge,tip-axis*24.-edge]),GOLD)
	elif v.length_squared()>.01:
		var trail:=-v.limit_length(1220.)*.084
		var last:=p
		# Stop the trail at walls rather than drawing across the frame.
		for i in 10:
			var q:=p+trail*((i+1)*.1)
			if not FIELD.has_point(q):break
			h.draw_line(last,q,Color(GOLD,.76-i*.073),r*(1.31-.12*i),true)
			last=q
	h.draw_circle(p,r*2.2,Color(GOLD,.11+.22*glow),true,-1.,true)
	h.draw_circle(p,r+3.,INK,true,-1.,true)
	h.draw_circle(p,r,tint,true,-1.,true)
	h.draw_circle(p,r*.64,PAPER,true,-1.,true)
	_star(h,p,r*(1.31+glow*.82),PAPER)

func _instructions(h,d):
	var typing:bool=d.kind==0
	var side:=clampi(d.human_side,0,1)
	var tint:Color=SIDE[side]
	h._bar(246,635,948,60,Color(INK,.95),17.)
	h._bar(246,635,231,60,tint,17.)
	h._type("TYPING RACE" if typing else "PULSE RALLY",360,665,26,INK,180,true)
	if typing:
		var prompt:="Wait for the clock, then type from the highlighted key." if d.intro>0. else "Start at the arrow. Finish first or lead when time runs out."
		h._copy(prompt,815,665,20,PAPER,true,655.)
	else:
		if h.pad:
			h._keycap("D-PAD",543,665,86,tint)
			h._copy("or left stick",602,665,18,PAPER)
		else:
			for i in 2:
				var x:=539.+i*144.
				if i==0:h._copy("or",x+70.,665,17,MUTED,true)
				h._keycap("W" if i==0 else "↑",x-13.,665,34.,PAPER)
				h._keycap("S" if i==0 else "↓",x+24.,665,34.,PAPER)
		var prompt:="Return the core. The ring speeds it up." if d.intro>0. else "First miss loses. Most returns win at zero."
		h._copy(prompt,957,665,19,PAPER,true,395.)
	# Outcome stays legible while the players are reading the controls.
	h._bar(403,721,634,46,Color(INK,.95),15.)
	h._type("LOSER GETS HACKED",591,744,22,RED,254,true)
	h._bar(727,731,9,26,RED,5.)
	h._type("−50% CURRENT HP",847,744,21,PAPER,248,true)

func _result(h,d,names:Array):
	var age:float=_view.result_age
	var who:int=d.winner
	var won:bool=d.human_side==who
	var solo:bool=d.human_side in [0,1]
	var accent:Color=SIDE[who] if not solo else GOLD if won else PINK
	var ink:Color=DEEP[who]
	var punch:=1.-smoothstep(.0,.13,age)
	var shift:=punch*114.*(who*2.-1.)
	var t:=age*6.
	var title:="ACCESS GRANTED" if who==0 else "ACCESS DENIED"
	if d.human_side==1:title="BREACH BLOCKED" if won else "SYSTEM BREACHED"
	var sub:="YOU WIN" if won else "YOU LOSE"
	if not solo:sub=names[who]+" WINS"
	h.draw_rect(FIELD,Color(INK,.93))
	for i in 2:
		var side:=1.-2.*i
		for j in 10:
			var x:=720.+side*(326.+fposmod(29.*j+t*31.,205.))
			h._bar(x-66.,317.+j*19.,73.+31.*sin(j*9.),3.+j%3,Color(accent,.46+.37*sin(j*13.+t)),2.)
	var x:=720.+shift
	h._poly([x-446.,339,x+377.,327,x+366.,351,x+429.,349,x+378.,473,x-415.,498,x-384.,470,x-465.,473],INK)
	h._bar(x-389.,472.,739.,9.,accent,4.)
	h._bar(x-385.,340.,762.,5.,ink,3.)
	h._bar(x-166.,282.,332.,62.,accent,20.)
	h._type(sub,x,313.,34,INK,288.,true)
	h._type(title,x-7.,415.,87,ink,696.,true,9)
	h._type(title,x+3.,409.,87,accent,696.,true)
	h._type(title,x,405.,87,PAPER,696.,true,5)
	h._type(names[1-who]+" HACKED    /    −50% CURRENT HP",x,539,27,RED,693.,true,4)
	_star(h,Vector2(x+355.,335.),21.+sin(t*4.)*8.,PAPER)
	_star(h,Vector2(x-356.,461.),15.+sin(t*3.)*5.,accent)

# A defeated player is immediately back in control. The large loss stamp
# folds into a small strip above the reticle, leaving the arena unobstructed.
func hacked(h,remaining:float):
	if remaining<=0.:return
	var t:=maxf(0.,5.-remaining)
	var fade:=smoothstep(0.,2.55,remaining)
	var burst:=1.-smoothstep(.0,.54,t)
	var settle:=smoothstep(.54,1.19,t)
	var pulse:=.5+.5*sin(t*11.)
	for i in 2:
		var x:=1440.*i
		var side:=1.-2.*i
		var c:=PINK if i==0 else RED
		for j in 4:
			var w:=23.+burst*75.+j*22.
			h.draw_rect(Rect2(x-i*w,0,w,810),Color(c,(.038+.09*burst)*fade))
		# Broken scan fragments drift along the edges, never across the aim.
		for j in 22:
			var y:=fposmod(97.*j+41.*t,810.)
			var len:=(66.+96.*burst)*(1.+sin(3.7*j+t*3.))
			h.draw_line(Vector2(x,y),Vector2(x+side*len,y),Color(PINK,fade*(.11+.09*pulse)),2.+j%4)
		for j in 8:
			var y:=fposmod(144.*j+83.*i-t*42.,810.)
			var dx:=side*(33.+burst*113.)*(1.1+.72*sin(t*4.+j))
			h._poly([x,y,x+dx,y-25.,x,y+12.+j],Color(c,fade*(.12+.29*burst)))
		var origin:=Vector2(28. if i==0 else 1235.,305.+i*102.+11.*sin(t*2.+i))
		var lines:=["> HACKED","  HP × 0.50","> LINK LOST"]
		for j in 3:
			var alpha:=fade*(.17+.21*burst+.13*sin(j*4.+t*7.))
			h.vibe_hud._text(h,lines[j],origin.x+4.*sin(j+t*3.),origin.y+j*23.,18,Color(PINK,alpha),167.)
	var center:=Vector2(720.,195.-8.*settle)
	var width:=357.-147.*settle
	var size:=roundi(56.-27.*settle)
	var glitch:=(burst*19.+3.*pulse)*sin(t*67.)
	h._bar(center.x-width*.5,center.y-size*.66,width,size*1.34,Color(INK,.89*fade),size*.39)
	h._type("HACKED",center.x+glitch-4.,center.y+3.,size,Color(CYAN,.73*fade),width-47.,true)
	h._type("HACKED",center.x-glitch+5.,center.y-1.,size,Color(PINK,fade),width-47.,true)
	h._type("HACKED",center.x,center.y,size,Color(PAPER,fade),width-47.,true)
	if settle<1.:
		h._bar(606.,232.,228.,35.,Color(PINK,1.-settle),11.)
		h._type("−50% CURRENT HP",720.,249.,20,Color(INK,1.-settle),188.,true)
	h.draw_rect(Rect2(center.x-width*.5,center.y+size*.68,width*remaining/5.,3.),Color(PINK,fade))
