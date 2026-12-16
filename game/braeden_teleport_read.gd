extends RefCounted
## A placed cloud keeps its swap marker; other F cues use checked cast snapshots.
## No-cloud idle never requests a preview or performs collision queries here.
const INK:=Color("10142c")
const MINT:=Color("b8ffe6")
const AMBER:=Color("efbc71")
const FADE:=.20
const REFRESH:=.10
var active:=false
var anchored:=false
var preview:Dictionary={}
var left:=0.
var _actor
var _refresh_left:=0.
var _committed_swap:=false

func reset():
	active=false
	anchored=false
	preview.clear()
	left=0.
	_actor=null
	_refresh_left=0.
	_committed_swap=false

func allowed()->bool:
	return is_instance_valid(_actor) and _actor.kind==2 and _actor.active() and _actor.arena.mode in ["game","upgrade"]

func show_preview(actor,value:Dictionary,lifetime:=.55):
	if not is_instance_valid(actor) or actor.kind!=2 or not actor.human:return
	reset()
	var swarm:bool=actor.is_swarm()
	_committed_swap=not swarm and value.get("committed",false) and value.get("swap",false)
	# Normal placement becomes visible only once its cloud actually exists.
	if not swarm and not _armed(actor) and not _committed_swap:return
	_actor=actor
	preview=value.duplicate()
	left=maxf(0.,lifetime)
	var point:Vector3=preview.get("point",Vector3.INF)
	active=left>0. and allowed() and point.is_finite()
	if not active:reset()

func advance(actor,dt:float):
	if not is_instance_valid(actor) or actor.kind!=2 or not actor.human or not actor.active() or actor.arena.mode not in ["game","upgrade"]:
		reset()
		return
	# Check this cheap state even when no cue is active. A successful placement
	# arms the marker, and resuming from pause reconstructs it from the cloud.
	if _armed(actor):
		var refresh:bool=not anchored or _actor!=actor
		_actor=actor
		_refresh_left-=dt
		if refresh or _refresh_left<=0.:
			preview=actor.braeden.teleport_preview()
			_refresh_left=REFRESH
		preview.point=actor.last_can
		anchored=true
		_committed_swap=false
		left=0.
		var point:Vector3=preview.get("point",Vector3.INF)
		active=point.is_finite()
		return
	# Expiry or losing the swap hides the persistent marker. An accepted swap
	# already replaced this state with its brief, exact arrival snapshot.
	if anchored:
		reset()
		return
	if not active:return
	if actor!=_actor or not allowed() or actor.is_swarm()!=bool(preview.get("swarm",false)) or (not actor.is_swarm() and not _committed_swap):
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

func _armed(actor)->bool:
	return not actor.is_swarm() and actor.braeden.cloud_left>0. and actor.braeden.swap_ready

func draw(canvas:Node2D,camera:Camera3D):
	if not active or not is_instance_valid(camera):return
	var point:Vector3=preview.point+Vector3.UP*.065
	if camera.is_position_behind(point):return
	var center:=camera.unproject_position(point)
	if not canvas.get_viewport_rect().grow(12.).has_point(center):return
	var usable:bool=preview.get("valid",false) and preview.get("ready",false)
	var tint:Color=MINT if usable else AMBER
	var alpha:=1. if anchored else minf(1.,left/FADE)
	var line:=Color(tint.lerp(Color.WHITE,.35) if usable else tint,.95*alpha)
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
	# Keep the ellipse uniform and readable at maximum cast range without
	# letting a close endpoint fill the screen. Center ticks survive foreshortening.
	var size:=clampf(extent,12.,20.)/maxf(.001,extent)
	for i in ring.size():ring[i]=center+(ring[i]-center)*size
	if ring.size()>1:
		canvas.draw_polyline(ring,Color(INK,.85*alpha),4.5,true)
		canvas.draw_polyline(ring,line,2.,true)
	# A restrained center mark stays readable when the ground ring foreshortens.
	for direction:Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		canvas.draw_line(center+direction*3.,center+direction*8.,Color(INK,.85*alpha),4.5,true)
		canvas.draw_line(center+direction*3.,center+direction*8.,line,2.,true)
	canvas.draw_circle(center,3.,Color(INK,.85*alpha),true,-1,true)
	canvas.draw_circle(center,1.5,Color(Color.WHITE if usable else tint,alpha),true,-1,true)
