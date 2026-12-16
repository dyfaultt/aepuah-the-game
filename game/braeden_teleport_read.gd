extends RefCounted
## A projected world cue only. The combat helper owns destination and validity.
## Cache its collision queries at 10 Hz while animating the marker every frame.
const FONT=preload("res://art/Anton.ttf")
const INK:=Color("10142c")
const MINT:=Color("75ffd0")
const AMBER:=Color("ffbd58")
const REFRESH:=.10
var active:=false
var preview:Dictionary={}
var origin:=Vector3.ZERO
var facing:=Vector3.FORWARD
var clock:=0.
var _refresh_left:=0.
var _mode:=-1
var _actor
var _key:="F"

func reset():
	active=false
	preview.clear()
	_refresh_left=0.
	_mode=-1
	_actor=null

func allowed()->bool:
	return is_instance_valid(_actor) and _actor.kind==2 and _actor.active() and _actor.arena.mode in ["game","upgrade"]

func advance(actor,dt:float):
	if actor.kind!=2 or not actor.active():
		reset()
		return
	clock+=dt
	origin=actor.position
	facing=actor.flat(actor.facing).normalized()
	_key="RB" if actor.arena.pad else "F"
	_refresh_left-=dt
	var mode:int=(1 if actor.is_swarm() else 0)+(2 if actor.braeden.swap_ready and actor.braeden.cloud_left>0. else 0)+(4 if actor.braeden.pending==1 else 0)
	if _refresh_left<=0. or _actor!=actor or _mode!=mode:
		preview=actor.braeden.teleport_preview()
		_refresh_left=REFRESH
		_actor=actor
		_mode=mode
	var point:Vector3=preview.get("point",Vector3.INF)
	active=not preview.is_empty() and point.is_finite()

func draw(canvas:Node2D,camera:Camera3D):
	if not active or not is_instance_valid(camera):return
	var point:Vector3=preview.point
	var usable:bool=preview.get("valid",false) and preview.get("ready",false)
	var tint:Color=MINT if usable else AMBER
	var reach:float=preview.get("range",0.)
	var direction:Vector3=point-origin
	direction.y=0.
	direction=direction.normalized() if direction.length_squared()>.01 else facing
	var floor_origin:=origin+Vector3.UP*.075
	var floor_point:=point+Vector3.UP*.085
	# A broken arc shows the actual maximum range, independently of the
	# destination. The route can continue beyond it for an out-of-range swap.
	if reach>0.:
		var angle:=atan2(direction.z,direction.x)
		_ring(canvas,camera,floor_origin,reach,angle-.72,1.44,28,Color(tint,.42),1.4,true)
	var distance:=origin.distance_to(point)
	var pieces:=clampi(ceili(distance*1.5),6,36)
	for i in pieces:
		var a:=float(i)/pieces
		var b:float=minf(1.,a+.48/pieces)
		if a*distance<.9:continue
		_line(canvas,camera,floor_origin.lerp(floor_point,a),floor_origin.lerp(floor_point,b),Color(tint,.44),1.5)
	if preview.get("swarm",false):
		var radius:float=preview.get("radius",3.4)
		_ring(canvas,camera,floor_point,radius,0.,TAU,56,Color(tint,.62),2.,true)
	_ring(canvas,camera,floor_point,.59,0.,TAU,32,Color(tint,.88),2.3,false)
	if camera.is_position_behind(floor_point):
		if preview.get("swap",false):_edge_swap(canvas,camera,floor_point,tint,usable)
		return
	var center:=camera.unproject_position(floor_point)
	var view:=canvas.get_viewport_rect()
	if not view.grow(-35.).has_point(center):
		if preview.get("swap",false):_edge_swap(canvas,camera,floor_point,tint,usable)
		return
	var pulse:=.5+.5*sin(clock*5.2)
	var size:=12.+pulse*2.
	# Four crisp corners mark the exact center; no screen-fixed ability panel.
	for sx in [-1.,1.]:
		for sy in [-1.,1.]:
			var corner:=center+Vector2(sx,sy)*size
			var points:=PackedVector2Array([corner-Vector2(sx*7.,0.),corner,corner-Vector2(0.,sy*7.)])
			canvas.draw_polyline(points,INK,5.5,true)
			canvas.draw_polyline(points,tint.lerp(Color.WHITE,.28+pulse*.28) if usable else tint,2.3,true)
	if usable:
		canvas.draw_circle(center,3.5,INK,true,-1,true)
		canvas.draw_circle(center,1.8,Color.WHITE,true,-1,true)
	else:
		for side in [-1.,1.]:
			var offset:=Vector2(4.,4.*side)
			canvas.draw_line(center-offset,center+offset,INK,5.,true)
			canvas.draw_line(center-offset,center+offset,tint,2.,true)
	var action:="BLINK" if preview.get("swarm",false) else "SWAP" if preview.get("swap",false) else "PLACE"
	var label:="%s %s   %.1f / %.1fm"%[_key,action,distance,reach]
	var label_at:=center+Vector2(0.,32.)
	if label_at.y>view.end.y-46.:label_at.y=center.y-26.
	_text(canvas,label_at,label,15,tint)
	if not usable:
		var reason:String=preview.get("reason","")
		if reason.is_empty():reason="NOT READY" if preview.get("valid",false) else "BLOCKED"
		_text(canvas,label_at+Vector2(0.,19.),reason.to_upper(),13,tint)

func _edge_swap(canvas:Node2D,camera:Camera3D,point:Vector3,tint:Color,usable:bool):
	var view:=canvas.get_viewport_rect()
	var middle:=view.get_center()
	var direction:Vector2
	if camera.is_position_behind(point):
		var local:Vector3=camera.global_transform.affine_inverse()*point
		direction=Vector2(local.x,-local.y)
	else:direction=camera.unproject_position(point)-middle
	if direction.length_squared()<.01:direction=Vector2.DOWN
	direction=direction.normalized()
	# Leave the radar, controls and health bar clear. This follows one world
	# anchor; it is not another permanent ability tile or information panel.
	var safe:=Rect2(72.,110.,maxf(1.,view.size.x-144.),maxf(1.,view.size.y-280.))
	var half:=safe.size*.5
	var limit:=minf(half.x/maxf(.001,absf(direction.x)),half.y/maxf(.001,absf(direction.y)))
	var edge:=safe.get_center()+direction*limit
	if edge.x>view.end.x-280. and edge.y<242.:edge.y=242.
	if is_instance_valid(_actor) and _actor.arena.combo_practice and edge.x<440. and edge.y<265.:edge.y=265.
	var side:=Vector2(-direction.y,direction.x)
	var pulse:=.5+.5*sin(clock*5.2)
	var ink:Color=tint.lerp(Color.WHITE,.25+pulse*.25) if usable else tint
	for offset:float in [0.,-8.]:
		var tip:=edge+direction*(8.+offset)
		var base:=edge+direction*(-3.+offset)
		var arrow:=PackedVector2Array([base+side*7.,tip,base-side*7.])
		canvas.draw_polyline(arrow,INK,6.,true)
		canvas.draw_polyline(arrow,ink,2.5,true)
	var label_at:Vector2
	if absf(direction.x)>.65:label_at=edge+Vector2(-signf(direction.x)*86.,22.)
	else:label_at=edge-Vector2(0.,signf(direction.y)*43.)
	var label:="%s SWAP   %.1f / %.1fm"%[_key,origin.distance_to(preview.point),float(preview.get("range",0.))]
	_text(canvas,label_at,label,15,tint)
	if not usable:
		var reason:String=preview.get("reason","NOT READY")
		_text(canvas,label_at+Vector2(0.,19.),reason.to_upper(),13,tint)

func _line(canvas:Node2D,camera:Camera3D,a:Vector3,b:Vector3,tint:Color,width:float):
	if camera.is_position_behind(a) or camera.is_position_behind(b):return
	var from:=camera.unproject_position(a)
	var to:=camera.unproject_position(b)
	canvas.draw_line(from,to,Color(INK,tint.a*.8),width+2.,true)
	canvas.draw_line(from,to,tint,width,true)

func _ring(canvas:Node2D,camera:Camera3D,center:Vector3,radius:float,start:float,span:float,steps:int,tint:Color,width:float,dashed:bool):
	for i in steps:
		if dashed and i%2==1:continue
		var a:float=start+span*float(i)/steps
		var b:float=start+span*float(i+1)/steps
		_line(canvas,camera,center+Vector3(cos(a),0.,sin(a))*radius,center+Vector3(cos(b),0.,sin(b))*radius,tint,width)

func _text(canvas:Node2D,center:Vector2,words:String,size:int,tint:Color):
	var width:=FONT.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var view:=canvas.get_viewport_rect()
	var x:=clampf(center.x-width*.5,9.,maxf(9.,view.end.x-width-9.))
	var baseline:=Vector2(x,center.y+(FONT.get_ascent(size)-FONT.get_descent(size))*.5)
	canvas.draw_string_outline(FONT,baseline,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color(INK,.94))
	canvas.draw_string(FONT,baseline,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)
