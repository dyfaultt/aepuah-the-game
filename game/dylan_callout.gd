extends RefCounted
## Projected accents for Dylan's airborne tricks. All timing comes from the pose,
## so the lettering freezes with the pose and disappears on interruption.
const CYAN:=Color("31e9ff")
const PAPER:=Color("fffdf2")

static func draw(h,pose:Dictionary):
	var p:float=pose.progress
	var mouth:Vector2=pose.mouth
	if not Rect2(0,0,1440,810).has_point(mouth):return
	var swing:=pose.has("text")
	var pop:=smoothstep(0.,.10,p)*(1.-smoothstep(.88,1.,p)) if swing else smoothstep(.26,.36,p)*(1.-smoothstep(.69,.79,p))
	if pop<.01:return
	var hit:=sin(PI*smoothstep(.06,.20,p)) if swing else sin(PI*smoothstep(.31,.46,p))
	var scale:=pop*(1.+.13*hit)
	# Set the balloon opposite the V. Keep the tail just clear of the lips.
	# Keep the text stable through a full somersault. Only the tail
	# tracks the moving mouth while the letters follow the flight path.
	var anchor:Vector2=pose.get("anchor",mouth)
	var side:=-1. if anchor.x>360. else 1.
	var offset:=Vector2(229.*side,-104. if swing else 85.-32.*smoothstep(.35,.79,p))
	var center:Vector2=mouth.lerp((anchor+offset).clamp(Vector2(153,108),Vector2(1287,675)),pop)
	var angle:=-.12-.047*hit
	var tip:Vector2=(mouth-center).rotated(-angle)/scale
	tip-=tip.normalized()*22.
	h.draw_set_transform(center,angle,Vector2.ONE*scale)
	# Offset plates and an ink keyline around the hand-lettered shout.
	_oval(h,Vector2(-7,2),Vector2(119,56),CYAN)
	_oval(h,Vector2(6,7),Vector2(120,57),h.INK)
	_oval(h,Vector2(5,6),Vector2(118,55),h.PINK)
	_oval(h,Vector2.ZERO,Vector2(120,56),h.INK)
	var base:=Vector2(-84.*side,-6.)
	var edge:Vector2=(tip-base).normalized().orthogonal()
	h.draw_colored_polygon(PackedVector2Array([base+edge*25.,tip,base-edge*25.]),h.INK)
	_oval(h,Vector2.ZERO,Vector2(114,50),PAPER)
	h.draw_colored_polygon(PackedVector2Array([base+edge*19.,tip.move_toward(base,17.),base-edge*19.]),PAPER)
	for row in 4:
		for col in range(-8,9):
			var pos:=Vector2(col*10.+(row%2)*5.,22.+row*7.)
			if (pos/Vector2(108,48)).length_squared()<1.:
				h.draw_circle(pos,1.+row*.49,Color("ffb63c"))
	for i in 3:
		var dir:=Vector2(-1.,-.56).rotated((i-1)*.31)
		_ray(h,dir*95.,dir,29. if i==1 else 17.,h.LEMON)
	h.draw_set_transform(Vector2.ZERO)
	if swing:
		var line:String=pose.text
		var parts:=line.rsplit(" ",true,1)
		if line.begins_with("GWEN"):parts=line.split(", ")
		for i in parts.size():
			var at:=center+Vector2(0.,(-16.+32.*i)*scale).rotated(angle)
			h._type(parts[i],at.x,at.y,maxi(1,roundi(28.*scale)),h.INK if i==0 else h.PINK,
				172.*scale,true,0 if i==0 else 4,.16,angle,1.24)
		return
	for i in 2:
		var at:Vector2=center+(Vector2(1,4) if i==0 else Vector2(-1,-1))*scale
		h._type("BOOYAH!",at.x,at.y,maxi(1,roundi(45.*scale)),h.PINK if i==0 else h.LEMON,
			184.*scale,true,maxi(1,roundi(6.*scale)),.23,angle,1.25)

	# Snap the fingers open in a single beat. The wink has its own,
	# slightly later glint beside the eye, clear of the face.
	var snap:=smoothstep(.34,.38,p)*(1.-smoothstep(.53,.63,p))
	if snap>.01:
		h.draw_set_transform(pose.hand,0.,Vector2.ONE*snap)
		for i in 3:
			var dir:=Vector2(.99,.16).rotated((i-1)*.53)
			_ray(h,dir*(28.+7.*hit),dir,32. if i==1 else 21.,h.LEMON if i==1 else PAPER)
	var wink:=sin(PI*smoothstep(.385,.59,p))
	if wink>.01:
		var gleam:Vector2=pose.eye+Vector2(-21.-7.*wink,22.*wink)
		h.draw_set_transform(gleam,.12-.36*wink,Vector2.ONE*wink)
		h._poly([0,-24,5,-6,22,0,5,5,0,24,-5,5,-22,0,-5,-5],h.INK)
		h._poly([0,-16,3,-3,14,0,3,3,0,16,-3,3,-14,0,-3,-3],h.LEMON)
		h.draw_circle(Vector2.ZERO,3.,PAPER)
	h.draw_set_transform(Vector2.ZERO)

static func _ray(h,start:Vector2,dir:Vector2,length:float,color:Color):
	var end:=start+dir*length
	var width:=dir.orthogonal()
	h.draw_colored_polygon(PackedVector2Array([start,end+width*7.,end+dir*4.-width*7.]),h.INK)
	h.draw_colored_polygon(PackedVector2Array([start+dir*7.,end-dir+width*4.,end-width*4.]),color)

static func _oval(h,center:Vector2,radii:Vector2,color:Color):
	var points:=PackedVector2Array()
	for i in 48:points.append(center+Vector2.from_angle(i*TAU/48.)*radii)
	h.draw_colored_polygon(points,color)
