extends RefCounted
## Brief, input-triggered destination cue. Combat supplies the checked snapshot.
## Ordinary play never requests a preview or performs collision queries here.
const INK:=Color("10142c")
const MINT:=Color("a9e0cc")
const AMBER:=Color("dfb477")
const FADE:=.20
var active:=false
var preview:Dictionary={}
var left:=0.
var _actor

func reset():
	active=false
	preview.clear()
	left=0.
	_actor=null

func allowed()->bool:
	return is_instance_valid(_actor) and _actor.kind==2 and _actor.active() and _actor.arena.mode in ["game","upgrade"]

func show_preview(actor,value:Dictionary,lifetime:=.55):
	if not is_instance_valid(actor) or actor.kind!=2 or not actor.human:return
	reset()
	_actor=actor
	preview=value.duplicate()
	left=maxf(0.,lifetime)
	var point:Vector3=preview.get("point",Vector3.INF)
	active=left>0. and allowed() and point.is_finite()
	if not active:reset()

func advance(actor,dt:float):
	if not active:return
	if actor!=_actor or not allowed() or actor.is_swarm()!=bool(preview.get("swarm",false)):
		reset()
		return
	left=maxf(0.,left-dt)
	if left<=0.:
		reset()
		return
	# Keep the committed endpoint, rather than jumping to the next placement
	# after a swap. Accepted casts retain their event's readiness and tint.
	if actor.braeden.pending==1 and actor.braeden.prepared.is_finite():
		preview.point=actor.braeden.prepared

func draw(canvas:Node2D,camera:Camera3D):
	if not active or not is_instance_valid(camera):return
	var point:Vector3=preview.point+Vector3.UP*.065
	if camera.is_position_behind(point):return
	var center:=camera.unproject_position(point)
	if not canvas.get_viewport_rect().grow(12.).has_point(center):return
	var usable:bool=preview.get("valid",false) and preview.get("ready",false)
	var tint:Color=MINT if usable else AMBER
	var alpha:=minf(1.,left/FADE)
	var line:=Color(tint,.68*alpha)
	var ring:=PackedVector2Array()
	var extent:=0.
	for i in 33:
		var a:float=TAU*float(i)/32.
		var world:Vector3=point+Vector3(cos(a),0.,sin(a))*.38
		if camera.is_position_behind(world):
			ring.clear()
			break
		var screen:=camera.unproject_position(world)
		ring.append(screen)
		extent=maxf(extent,center.distance_to(screen))
	# A blocked point can be right at the feet. Preserve the projected ground
	# ellipse but cap its size so that a close destination stays restrained.
	var shrink:=minf(1.,20./maxf(.001,extent))
	if shrink<1.:
		for i in ring.size():ring[i]=center+(ring[i]-center)*shrink
	if ring.size()>1:
		canvas.draw_polyline(ring,Color(INK,line.a*.45),2.2,true)
		canvas.draw_polyline(ring,line,1.2,true)
	# A restrained center mark stays readable when the ground ring foreshortens.
	for direction:Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		canvas.draw_line(center+direction*3.,center+direction*6.,Color(INK,.36*alpha),2.5,true)
		canvas.draw_line(center+direction*3.,center+direction*6.,Color(tint,.82*alpha),1.2,true)
