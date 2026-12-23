extends RefCounted
## A target is fixed while choosing. Keep the panel out of the center of
## the camera and attach the indicator to the real opponent as they move.
const INK:=Color("070d21",.97)
const NAVY:=Color("142441",.97)
const WHITE:=Color("f2fbff")
const STEEL:=Color("a8c8e8")
const SKY:=Color("67deff")
const TONES:=[SKY,Color("5cffbf"),Color("ff75ed"),Color("ffcc53")]
const LABELS:=["","SIPHON","CORRUPT","CRASH"]
const BUTTONS:=["","LEFT","UP","RIGHT"]

func draw(h,a):
	var q=a.vibe.hacks
	if not q.selecting and q.effect==0:return
	if not is_instance_valid(q.target):return
	var camera:Camera3D=a.arena.cam
	var pt:Vector3=q.target.position+Vector3.UP
	var spot:=camera.unproject_position(pt) if not camera.is_position_behind(pt) else Vector2(-1,-1)
	var dist:float=a.position.distance_to(q.target.position)
	var tone:Color=TONES[q.effect]
	var age:float=q.TIMEOUT-q.left if q.selecting else q.age
	if Rect2(56,80,1328,622).has_point(spot):
		var size:=clampf(780./maxf(1.,pt.distance_to(camera.position)),27.,133.)
		_mark(h,spot,size,tone,age)
	if not q.selecting:
		_result(h,q,tone)
		return
	# Slide the selector onto the right edge in three offset steps.
	var x:=980.+482.*(1.-smoothstep(.0,.18,age))
	var y:=246.
	var name:String=q.target.stats.name
	h._bar(x-8.,y-5.,430.,59.,INK,15.)
	h._bar(x-4.,y-1.,422.,51.,SKY,13.)
	h._type("QUICK HACKS",x+20.,y+23.,28,INK,210.)
	h._bar(x+292.,y+3.,118.,43.,INK,10.)
	h._type("%.1f s"%q.left,x+350.,y+24.,23,SKY if q.left>1. else TONES[3],89.,true)
	h._bar(x-9.,y+52.,416.,36.,INK,9.)
	h.vibe_hud._text(h,"LOCKED",x+10.,y+70.,15,SKY)
	h._copy(name,x+104.,y+70.,17,WHITE,false,180.)
	h._copy("%d m"%roundi(dist),x+352.,y+70.,16,STEEL,true)
	h._bar(x-9.,y+87.,406.*q.left/q.TIMEOUT+1.,3.,SKY,1.)
	for i in range(1,4):
		var value:=roundi(a.power(1,q.STATS[i]))
		var axis:float=y+126.+(i-1)*67.
		var slide:=1.-smoothstep(i*.026,.17+i*.026,age)
		var u:=x-10.-(i-1)*6.+slide*330.
		var c:Color=TONES[i]
		h._bar(u,axis-31.,411.,62.,INK,12.)
		h._bar(u+3.,axis-28.,7.,56.,c,5.)
		h._bar(u+12.,axis-28.,392.,56.,NAVY.lerp(c,.05),11.)
		h._keycap(BUTTONS[i] if h.pad else str(i),u+52.,axis,58 if h.pad else 42,c)
		_icon(h,i,Vector2(u+108.,axis),c)
		h._type(LABELS[i],u+145.,axis-10.,19,c,128.)
		var info:String=["","Steal health","Damage over 6 s","Instant damage"][i]
		h._copy(info,u+144.,axis+12.,16,WHITE,false,164.)
		if i==2:value*=q.TICKS
		h._type(str(value),u+338.,axis-3.,30,c,60.,true)
		h._copy("HP" if i==1 else "DMG",u+376.,axis+5.,12,c,true,37.)
	h._bar(x-21.,y+295.,390.,31.,INK,8.)
	h._copy("B   Cancel" if h.pad else "Esc   Cancel",x+2.,y+310.,15,STEEL)
	h._copy("%d s cooldown on use"%q.COOLDOWN,x+248.,y+310.,15,STEEL,true,198.)

func _mark(h,p:Vector2,r:float,c:Color,age:float):
	var expand:=1.-smoothstep(0.,.3,age)
	var ext:=Vector2(r*.68,r*1.04)+Vector2.ONE*(expand*42.+2.5*sin(age*6.))
	for sign_xy in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
		var joint:Vector2=p+ext*sign_xy
		var pts:=PackedVector2Array([joint-sign_xy*Vector2(14.,0),joint,joint-sign_xy*Vector2(0,14.)])
		h.draw_polyline(pts,INK,5.,true)
		h.draw_polyline(pts,c,2.5,true)
	var scan:=p+Vector2.UP*ext.y*cos(age*6.)
	h.draw_line(scan-Vector2.RIGHT*ext.x,scan+Vector2.RIGHT*ext.x,Color(c,.56),2.)

func _icon(h,i:int,p:Vector2,c:Color):
	h.draw_set_transform(p)
	match i:
		1:
			h._poly([-5,-16,5,-16,5,-5,16,-5,16,5,5,5,5,16,-5,16,-5,5,-16,5,-16,-5,-5,-5],c)
		2:
			for j in 3:
				var y:float=-11.+j*10.
				h._bar(-15.+(-4. if j==1 else 3.),y-2.,29.,6.,c,3.)
			h.draw_line(Vector2(5,-17),Vector2(-3,16),WHITE,2.,true)
		3:h._poly([-3,-18,12,-18,2,-3,14,-3,-10,19,-4,3,-15,3],c)
	h.draw_set_transform(Vector2.ZERO)

func _result(h,q,tone:Color):
	var tick:=1.-smoothstep(0.,.26,fposmod(q.age,1.))
	var y:=737.-9.*tick
	var dot:bool=q.effect==q.CORRUPT
	h._bar(542.,y-24.,356.,52.,INK,13.)
	h._bar(553.,y-20.,134.,43.,tone.lerp(WHITE,.34*tick),11.)
	h._type(LABELS[q.effect],620.,y+1.,20,INK,110.,true)
	if dot:
		for i in q.TICKS:
			var lit:bool=i<q.ticks
			var c:Color=tone if lit else NAVY
			if i==q.ticks-1:c=c.lerp(WHITE,tick)
			h._bar(697.+i*19.,y-6.,16.,14.,c,3.)
		h._type("%.1f s"%(q.DURATION-q.age),850.,y+1.,18,tone,62.,true)
	else:
		var title:="+%d HP"%roundi(q.healed) if q.effect==1 else "EXECUTED"
		h._type(title,781.,y+1.,21,WHITE,160.,true)
