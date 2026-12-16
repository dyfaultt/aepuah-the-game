extends Node3D
## All characters share two finite GPU streams, independent of AI randomness.
## Spawned sprites and trails need no per-instance tweens or frame callbacks.
const PARTICLES = preload("res://action_particles.gdshader")
const TRAILS = preload("res://action_streak.gdshader")
const SURFACES = preload("res://action_wave.gdshader")
const MOVES = preload("res://melee.gd")
const STRIKE = preload("res://action_strike.gdshader")
const PARRY = preload("res://action_parry.gdshader")
enum { FAN, LANE, DISC }
const IVORY = Color("fff5d9")
const AMBER = Color("ffaf36")
const CYAN = Color("34f5ff")
const ROSE = Color("ff39a9")
const ACID = Color("a3ff38")
const INDIGO = Color("a36bff")
const COLORS = [AMBER, CYAN, Color("cff500"), INDIGO]
enum { DUST, SHARD, NOTE, STAR, PIXEL, GAS, FLY, ORB }
enum { LEAD, MELEE, CRASH, MUSIC, CLOUD, GRID, PULSE, GROUND, AURA, GUIDE }
var clock := 0.
var rng := RandomNumberGenerator.new()
var sprites: MultiMeshInstance3D
var strokes: MultiMeshInstance3D
var sprite_index := 0
var trail_index := 0
var curved_grid: ArrayMesh
var air_grid: ArrayMesh
var parry_quad: QuadMesh
# One pool per shader keeps all mesh and material resources alive across rounds.
# Only active effects need ticking. A lender can return its cue before expiry.
class Surface extends MeshInstance3D:
	var family: int
	var slot := -1
	var start := 0.
	var life := 0.
	var follow: Node3D
	var offset := 0.
	var sample_distance:=0.
	var lift:=0.
	var throwing:=false

enum { WAVE, STRIKE_ZONE, STARS }
const LIMITS := [64, 48, 24]
const NEAR_SQ := 32.*32.
const FAR_SQ := 62.*62.
var idle := [[], [], []]
var allocated := [0, 0, 0]
var waves: Array[Surface] = []
var eye := Vector3.ZERO
var sprites_until := 0.
var strokes_until := 0.
var particles_left := 0
var streaks_left := 0
var last_ticks := {}
var trail_heads := {}
var game
var readout:=preload("res://target_read.gd").new()
var previews:Array[Surface]

func _ready():
	game = get_parent().get_parent().get_parent()
	rng.seed = 423548
	sprites = _pool(PARTICLES, 1280)
	strokes = _pool(TRAILS, 384)
	curved_grid = _wave_mesh()
	air_grid = _wave_mesh(true)
	parry_quad = QuadMesh.new()
	parry_quad.size=Vector2(1.48,.62)
	add_child(readout)
	previews=[_make_surface(WAVE),_make_surface(STRIKE_ZONE)]
	for family in 3:
		for i in [16,12,3][family]:
			idle[family].append(_make_surface(family))
	reset()

func reset():
	readout.reset()
	for cue in previews:cue.hide()
	while not waves.is_empty():release(waves.back(),true)
	sprite_index=0
	trail_index=0
	sprites.multimesh.visible_instance_count=0
	strokes.multimesh.visible_instance_count=0
	clock=0.
	sprites.material_override.set_shader_parameter("clock",0.)
	strokes.material_override.set_shader_parameter("clock",0.)
	sprites_until=0.
	strokes_until=0.
	last_ticks.clear()
	trail_heads.clear()
	_refresh_budget()

func _refresh_budget():
	var camera:=get_viewport().get_camera_3d()
	if camera:eye=camera.global_position
	particles_left=210
	streaks_left=72

func _pool(shader: Shader, amount: int) -> MultiMeshInstance3D:
	var stream := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = amount
	mm.custom_aabb = AABB(Vector3(-512,-24,-512),Vector3(1024,86,1024))
	mm.visible_instance_count = 0
	stream.multimesh = mm
	var ink := ShaderMaterial.new()
	ink.shader = shader
	stream.material_override = ink
	stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stream)
	return stream

func _physics_process(delta):
	if game.mode=="pause":return
	clock += delta
	_refresh_budget()
	readout.advance(self,delta)
	if clock < sprites_until:
		sprites.material_override.set_shader_parameter("clock", clock)
	elif sprites.multimesh.visible_instance_count > 0:
		sprites.multimesh.visible_instance_count=0
		sprite_index=0
	if clock < strokes_until:
		strokes.material_override.set_shader_parameter("clock", clock)
	elif strokes.multimesh.visible_instance_count > 0:
		strokes.multimesh.visible_instance_count=0
		trail_index=0
	for i in range(waves.size()-1,-1,-1):
		var w := waves[i]
		var t := clock-w.start
		# A queued beat can start between physics ticks. Keep its marker
		# aligned with the fighter even when hit-stop delays contact.
		if w.family!=STARS and is_instance_valid(w.follow) and t<w.life+.13:
			t=minf(t,w.follow.action_fraction()*w.follow.hit_length)
		if t>=w.life or (w.follow!=null and not _follow(w)):
			release(w)
		else:
			w.material_override.set_shader_parameter("age", t)

func _make_surface(family:int) -> Surface:
	var surface:=Surface.new()
	var ink:=ShaderMaterial.new()
	ink.shader=[SURFACES,STRIKE,PARRY][family]
	if family==STARS:
		ink.render_priority=4
		surface.extra_cull_margin=1.
	surface.material_override=ink
	surface.mesh=parry_quad if family==STARS else curved_grid
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.family=family
	surface.hide()
	add_child(surface)
	allocated[family]+=1
	return surface

func _borrow(family:int,life:float) -> Surface:
	var surface: Surface
	if not idle[family].is_empty():
		surface=idle[family].pop_back()
	elif allocated[family]<LIMITS[family]:
		surface=_make_surface(family)
	else:
		# First shed a disposable impact ribbon, never an actor-owned aura or cue.
		for old in waves:
			if old.family==family and old.follow==null and old.life<INF:
				release(old,true)
				surface=idle[family].pop_back()
				break
		if surface==null:return null
	surface.slot=waves.size()
	surface.start=clock
	surface.life=life if life>0. else INF
	surface.material_override.set_shader_parameter("age",0.)
	surface.show()
	waves.append(surface)
	return surface

func release(surface:Surface,immediate:=false):
	if surface.slot<0:return
	# The actor has dropped its reference. Leave the final cloud in place
	# while it dissipates. Its slot can be reclaimed under pool pressure.
	if not immediate and surface.life==INF:
		surface.life=clock-surface.start+.34
		surface.material_override.set_shader_parameter("life",surface.life)
		return
	# Cues can time out a tick before the actor finishes its wind-up. Clear the
	# backlink before allowing that actor's slot to become another fighter's cue.
	if is_instance_valid(surface.follow) and surface.family!=STARS and surface.follow.get("cue")==surface:
		surface.follow.set("cue",null)
	surface.follow=null
	surface.offset=0.
	surface.hide()
	var last:Surface=waves.pop_back()
	if surface!=last:
		last.slot=surface.slot
		waves[last.slot]=last
	surface.slot=-1
	idle[surface.family].append(surface)

func _insert(stream:MultiMesh, index:int, at:Vector3, motion:Vector3, tint:Color, life:float, width:float, shape:int) -> int:
	var basis=Basis.from_scale(Vector3(width,life,1.+shape))
	stream.set_instance_transform(index, Transform3D(basis,at))
	stream.set_instance_color(index,tint.srgb_to_linear())
	stream.set_instance_custom_data(index,Color(motion.x,motion.y,motion.z,clock))
	if stream.visible_instance_count <= index:stream.visible_instance_count=index+1
	return (index+1)%stream.instance_count

func _p(at:Vector3,vel:Vector3,c:Color,life:float,size:float,shape:int):
	if particles_left<=0:return
	particles_left-=1
	sprites_until=maxf(sprites_until,clock+life)
	sprite_index=_insert(sprites.multimesh,sprite_index,at,vel,c,life,size,shape)

func streak(a:Vector3,b:Vector3,c:Color,width=.125,life=.13):
	if streaks_left<=0 or a.distance_squared_to(b)<.00008 or a.distance_squared_to(eye)>NEAR_SQ:return
	streaks_left-=1
	strokes_until=maxf(strokes_until,clock+life)
	trail_index=_insert(strokes.multimesh,trail_index,a,b,c,life,width,0)

func _direction(angle:float) -> Vector3:
	return Vector3(sin(angle),0,-cos(angle))

func _jitter() -> Vector3:
	return Vector3(rng.randf_range(-1.,1.),rng.randf_range(-1.,1.),rng.randf_range(-1.,1.))

func _wave_mesh(air:=false) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	# Aerial attacks include a contact-plane strip and two narrow brackets
	# in the same draw call. Ground effects keep their original two strips.
	for layer in (5 if air else 2):
		var steps := 108 if layer<3 else 1
		for i in steps+1:
			var u := float(i)/steps
			var j := vertices.size()
			vertices.append(Vector3(u,0,layer))
			vertices.append(Vector3(u,1,layer))
			uv.append(Vector2(u,0))
			uv.append(Vector2(u,1))
			if i<steps:
				indices.append_array(PackedInt32Array([j,j+1,j+2,j+2,j+1,j+3]))
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func _surface(at:Vector3,forward:Vector3,arc:float,r:float,life:float,color:Color,secondary:Color,style:int,top:float,sign_:float,family:int=WAVE,reserved:Surface=null) -> Surface:
	var surface:=reserved if reserved else _borrow(family,life)
	if surface==null:return null
	var ink:ShaderMaterial=surface.material_override
	ink.set_shader_parameter("tint",color)
	ink.set_shader_parameter("accent",secondary)
	ink.set_shader_parameter("altitude",top)
	ink.set_shader_parameter("side",sign_)
	ink.set_shader_parameter("limit",arc)
	ink.set_shader_parameter("radius",r)
	ink.set_shader_parameter("life",life if life>0 else 3600.)
	ink.set_shader_parameter("style",style)
	if not reserved and surface.mesh==air_grid:
		surface.mesh=curved_grid
		ink.set_shader_parameter("air",Vector4.ZERO)
	surface.custom_aabb=AABB(Vector3(-r,-.1,-r),Vector3(2*r,3.,2*r))
	surface.position=at+Vector3.UP*.12
	surface.rotation.y=atan2(-forward.x,-forward.z)
	return surface

func ring(at:Vector3,r:float,color:Color,life:float,fixed:bool,ground:bool):
	var d2:=at.distance_squared_to(eye)
	if life>0. and d2>FAR_SQ:return null
	var style := PULSE
	var second := IVORY
	var height := .82
	if fixed and life<=0.:
		style=AURA
		second=Color("42e77d")
		height=1.22
	elif ground or fixed:
		style=GROUND if not fixed else LEAD
	elif color.g>.8 and color.r<.6:
		style=GRID
		second=INDIGO
		height=1.23
	elif color.b>.47 and color.r>.74:
		style=MUSIC
		second=CYAN
		height=1.54
	elif color.g>.83 and color.r<.8:
		style=CLOUD
		second=Color("59ed38")
		height=1.13
	elif color.g<.76 and color.b<.36:
		style=CRASH
		second=Color("ffe039")
		height=1.13
	var layer=_surface(at,Vector3.FORWARD,PI,r,life,color,second,style,height,1.)
	if not fixed and not ground and d2<NEAR_SQ:
		# Keep the maximum reach legible even before the moving edge arrives.
		_surface(at,Vector3.FORWARD,PI,r,.40,color,second,GUIDE,.03,1.)
		var symbol=STAR
		match style:
			GRID:symbol=PIXEL
			MUSIC:symbol=NOTE
			CLOUD:symbol=FLY
			CRASH:symbol=SHARD
		for i in 22:
			var dir=_direction(i*TAU/22.+rng.randf()*.12)
			var c=color if i%2 else second
			_p(at+dir*.14+Vector3.UP*.47,dir*r*2.8+Vector3.UP*rng.randf_range(.6,4.),c,.39+rng.randf()*.21,.19+rng.randf()*.28,symbol if i%3 else STAR)
	return layer

# Both the live guide and the released swing project onto the walkable
# surface. Height limits are measured relative to that surface.
func _aim(cue:Surface,at:Vector3,facing:Vector3,offset:float,actor):
	cue.position=Vector3(at.x,.12,at.z)+facing*offset
	cue.rotation.y=atan2(-facing.x,-facing.z)
	var ink:ShaderMaterial=cue.material_override
	var floor_y:=0.
	if at.y>.18 and actor!=null:
		floor_y=MOVES.floor_at(actor,at+facing*cue.sample_distance)
		cue.position.y+=floor_y
		ink.set_shader_parameter("altitude",cue.lift+maxf(0.,at.y-cue.position.y))
	if at.y-floor_y<=.18 or actor==null:
		if cue.mesh==air_grid:
			cue.mesh=curved_grid
			ink.set_shader_parameter("air",Vector4.ZERO)
		return
	if cue.mesh!=air_grid:cue.mesh=air_grid
	var down:float=MOVES.FLOOR_DOWN if actor.visual_grounded() else MOVES.AIR_DOWN
	var y:=at.y-cue.position.y
	var limits:=Vector4(y-down,y+MOVES.UP,y+1.,smoothstep(.18,.47,at.y-floor_y))
	if cue.family==STRIKE_ZONE:
		var toss:=Vector4.ZERO
		if cue.throwing:
			var launch:Vector3=actor.model.barbell_origin()
			var start:=clampf((launch-at).dot(facing),0.,1.)/maxf(.01,float(ink.get_shader_parameter("radius")))
			var end:=MOVES.toss_end(at.y)-cue.position.y
			toss=Vector4(launch.y-cue.position.y,end,MOVES.TOSS_ARC,start)
			limits.x=end-MOVES.TOSS_CENTER-preload("res://toss.gd").drop_limit(at.y)
			limits.y=end-MOVES.TOSS_CENTER+MOVES.UP
		ink.set_shader_parameter("toss",toss)
	ink.set_shader_parameter("air",limits)
	var bounds:=cue.custom_aabb
	bounds.size.y=maxf(bounds.size.y,y+MOVES.UP+.5)
	cue.custom_aabb=bounds

func _follow(cue:Surface) -> bool:
	var actor=cue.follow
	if not is_instance_valid(actor) or not actor.is_visible_in_tree():return false
	if cue.family==STARS:
		cue.position=actor.global_position+Vector3.UP*cue.offset
	else:
		var direction:Vector3=actor.attack_dir
		if direction.is_zero_approx():direction=-cue.basis.z
		_aim(cue,actor.global_position,direction,cue.offset,actor)
	return true

func _footprint(at:Vector3,facing:Vector3,r:float,arc:float,c:Color,accent:Color,life:float,shape:String,width:float,
		kind:int,combo:int,height:float,slant:float,actor,reserved:Surface=null,preview_beat:=-1) -> Surface:
	var impact:=combo>=0
	var pattern:=LANE if shape=="line" else DISC if shape=="circle" else FAN
	var offset:=r-width if pattern==DISC else 0.
	var lift:=height+maxf(0.,at.y-.12) if not actor or not actor.visual_grounded() else height
	var cue=_surface(at,facing,arc,r,life,c,accent,MELEE if impact else LEAD,lift,slant,
		STRIKE_ZONE if pattern!=FAN else WAVE,reserved)
	if cue==null:return null
	cue.offset=offset
	cue.lift=height
	cue.sample_distance=offset if pattern==DISC else .64*r
	cue.throwing=actor!=null and actor.kind==0 and pattern==LANE and (preview_beat if reserved else actor.combo)==3
	var bound:=maxf(width,r)
	cue.custom_aabb=AABB(Vector3(-bound,-.1,-bound),Vector3(2*bound,lift+2.,2*bound))
	_aim(cue,at,facing,offset,actor)
	if pattern!=FAN:
		var ink:ShaderMaterial=cue.material_override
		ink.set_shader_parameter("lane",pattern==LANE)
		ink.set_shader_parameter("width",maxf(width,.01))
		ink.set_shader_parameter("fighter",kind)
		ink.set_shader_parameter("finish",combo==3)
		ink.set_shader_parameter("flight",MOVES.FLIGHT)
	return cue

func preview(actor,forward:Vector3,area:MOVES.Footprint,color:Color,beat:int):
	var surface:=previews[0 if area.shape=="arc" else 1]
	_footprint(actor.position,forward,area.reach,area.half,color,IVORY,1.,area.shape,area.width,-1,-1,.03,1.,actor,surface,beat)
	surface.material_override.set_shader_parameter("age",.45+.14*sin(clock*4.))
	surface.show()

func tell(at:Vector3,facing:Vector3,r:float,half_angle:float,c:Color,windup:float,actor=null,shape:String="arc",width:float=0.):
	if at.distance_squared_to(eye)>FAR_SQ:return null
	var cue=_footprint(at,facing,r,half_angle,c,IVORY,maxf(.04,windup),shape,width,-1,-1,.03,1.,actor)
	if actor and cue:cue.follow=actor
	return cue

func slash(at:Vector3,facing:Vector3,r:float,half_angle:float,c:Color,kind:int,combo:int,shape:String="arc",width:float=0.,actor=null):
	var d2:=at.distance_squared_to(eye)
	if d2>FAR_SQ:return null
	var style:=clampi(kind,0,4)
	var slant:=1. if combo%2 else -1.
	var height:float=[.87,.96,.91,.58][combo%4]
	if style==1:height+=.16
	if style==3:height=1.15
	var second:Color=COLORS[style] if style<4 else IVORY
	var glyph:int=[SHARD,NOTE,FLY,PIXEL,STAR][style]
	var life:=.26 if combo==3 else .20
	if shape=="line" and style==0 and combo==3:life=MOVES.FLIGHT+.07
	elif shape=="circle":life=.37 if combo==3 else .28
	var ribbon=_footprint(at,facing,r,half_angle,c,second,life,shape,width,style,combo,height,slant,actor)
	if d2>NEAR_SQ or particles_left<=0:return ribbon
	if shape=="line":
		# The thrown weight has a physical travel time and carries its own effects.
		if style!=0 or combo!=3:_jab(at+Vector3.UP*height,facing,r,width,c,second,glyph)
	elif shape=="circle":
		_slam(at+facing*(r-width),width,c,second,glyph,combo==3)
	else:
		var count:=17 if combo==3 else 11
		for i in count:
			var fraction=float(i)/count
			var v=facing.rotated(Vector3.UP,lerpf(-half_angle,half_angle,fraction))
			var p=at+v*r*.93+Vector3.UP*(height+.18+.4*slant*(.5-fraction))
			_p(p,v*rng.randf_range(.6,1.7)+Vector3.UP*rng.randf_range(-.8,2.7),c if i%2 else second,.21+rng.randf()*.14,.12+rng.randf()*.155,glyph if i%2 else STAR)
	return ribbon

func _jab(from:Vector3,dir:Vector3,distance:float,width:float,c:Color,second:Color,glyph:int):
	var right:=dir.cross(Vector3.UP)
	var end:=from+dir*distance
	for i in 10:
		var u:=.26+.067*i
		var point:=from.lerp(end,u)+right*width*.63*sin(i*1.6)+Vector3.UP*.14*cos(i*1.6)
		var motion:=right*rng.randf_range(-.6,.6)+Vector3.UP*rng.randf_range(.15,1.8)+dir*.8
		var tint:=c if i%2 else second
		_p(point,motion,tint,.32,.31 if glyph==NOTE else .17,glyph)
		if i%2==0:streak(point-dir*minf(.5,.18*distance),point,tint,.052,.14)
	_p(end,Vector3.ZERO,second,.18,.87,ORB)

func _slam(center:Vector3,r:float,c:Color,second:Color,glyph:int,finisher:bool):
	var count:=25 if finisher else 16
	for i in count:
		var dir:=_direction(TAU*i/count+clock)
		var mist:=glyph==FLY and i%3==0
		var h:=rng.randf_range(.23,.78)
		var point:=center+dir*r*rng.randf_range(.44,.89)+Vector3.UP*h
		var tint:=c if i%2 else second
		var motion:=dir*r*.48+Vector3.UP*rng.randf_range(.9,2.5)
		var size:=.72 if mist else .34 if glyph==NOTE else .23
		_p(point,motion,tint,.37+rng.randf()*.13,size,GAS if mist else glyph)
		if i%3==0 and glyph!=NOTE:
			streak(center+Vector3.UP*.20+dir*r*.24,point,tint,.085,.16)
	if finisher:
		burst(center+Vector3.UP*.62,c,8)
		if glyph==FLY:dust(center,Vector3.ZERO,"land")

func parried(actor):
	if actor.global_position.distance_squared_to(eye)>FAR_SQ:return null
	# Multiple simultaneous guards on one area attack share a single indicator.
	for active in waves:
		if active.family==STARS and active.follow==actor:
			active.start=clock
			return active
	var mark:=_borrow(STARS,1.)
	if mark==null:return null
	mark.follow=actor
	var height:float=[1.97,2.19,1.94,1.71,2.01][clampi(actor.kind,0,4)]
	mark.offset=height+(.39 if actor.human else .73)
	_follow(mark)
	burst(actor.global_position+Vector3.UP*(height-.17),AMBER,8)
	return mark

func dust(at:Vector3,velocity:Vector3,mode:String):
	var moving=mode=="step"
	if particles_left<=0 or at.distance_squared_to(eye)>(324. if moving else NEAR_SQ):return
	var dodging=mode=="dodge"
	var horizontal=Vector3(velocity.x,0,velocity.z)
	var dir=horizontal.normalized()
	var count=4 if moving else (9 if dodging else 17)
	for i in count:
		var angle=i*TAU/count+rng.randf_range(-.28,.28)
		var radial=_direction(angle)
		var speed=rng.randf_range(2.,4.7) if mode=="land" else rng.randf_range(1.5,3.3)
		var offset=radial*.15
		if moving:offset=offset*.68-dir*.09
		var vel=radial*speed+Vector3.UP*rng.randf_range(.62,1.85)
		if moving:vel=vel*.33-dir*minf(horizontal.length()*.25,1.18)
		if dodging:vel=vel*.68-dir*2.
		var p=at+offset+Vector3.UP*.16
		var c=IVORY if i%3 else Color("ead6c3")
		var sz=rng.randf_range(.16,.34) if moving else rng.randf_range(.32,.63)
		_p(p,vel,c,rng.randf_range(.32,.57),sz,DUST)
		if not moving and i%2==0:
			_p(p,vel*1.4,c,.36,.21,SHARD)

func heel_click(at:Vector3,right:Vector3,beat:int):
	if at.distance_squared_to(eye)>NEAR_SQ:return
	_p(at,Vector3.ZERO,IVORY,.105,.31+.07*beat,STAR)
	for i in 8:
		var dir:=right*cos(i*PI*.25)+Vector3.UP*sin(i*PI*.25)
		var tint:=ROSE if i%2 else CYAN
		streak(at+dir*.07,at+dir*(.26+.055*beat),tint,.036,.10)
		_p(at,dir*(2.1+.3*beat),tint,.135,.12,SHARD)

func burst(at:Vector3,c:Color,count:int):
	if particles_left<=0 or at.distance_squared_to(eye)>NEAR_SQ:return
	for i in count:
		var dir=_direction(i*TAU/count)+Vector3.UP*rng.randf_range(-.54,1.2)
		_p(at,dir*rng.randf_range(2.6,6.8),c if i%3 else IVORY,.28+rng.randf()*.19,.15+rng.randf()*.29,SHARD if i%3 else STAR)
	_p(at,Vector3.ZERO,c,.21,.86,ORB)

func cloud(at:Vector3,radius:float=5.2):
	if particles_left<=0 or at.distance_squared_to(eye)>NEAR_SQ:return
	for i in 8:
		var v=_direction(i*TAU/8.+clock)
		var p=at+v*radius*rng.randf_range(.29,.87)+Vector3.UP*.29
		_p(p,v*.31+Vector3.UP*1.85,ACID,.84,rng.randf_range(.7,1.55),GAS)
		_p(p+Vector3.UP*.28,v*.62+Vector3.UP*1.4,ACID,.81,.235,FLY)

func power(a,slot:int):
	if a.kind>=4 or a.position.distance_squared_to(eye)>NEAR_SQ:return
	var center:Vector3=a.position+Vector3.UP*1.13
	var c:Color=a.color
	var second=COLORS[a.kind]
	var total=33 if slot==2 else 0 if a.kind==0 and slot==0 else 19
	# Quick Hacks already draw an effect between Codex and the locked rival.
	if a.vibe and slot==1:total=3
	var glyph=[SHARD,NOTE,FLY,PIXEL][a.kind]
	for i in total:
		var dir=_direction(i*TAU/total)
		var power_scale=1.27 if slot==2 else .7
		var particle=dir*power_scale*rng.randf_range(.4,1.)+center
		var velocity=dir*power_scale*rng.randf_range(1.,3.4)+Vector3.UP*rng.randf_range(1.,4.8)
		_p(particle,velocity,c if i%2 else second,.34+rng.randf()*.47,rng.randf_range(.12,.33)*power_scale,glyph if i%3 else STAR)
	if a.kind==0:
		var source:Vector3=a.model.hand_global()
		if slot==0:
			for i in 6:
				_p(source,_jitter()*4.,Color.WHITE,.26,.29,SHARD)
			# Face the burst down the arriving line so a wall hit reads as
			# clearly as one on a roof or tree directly overhead.
			var normal:Vector3=(source-a.anchor).normalized()
			if normal.is_zero_approx():normal=Vector3.UP
			var strand:=normal.cross(Vector3.RIGHT if absf(normal.y)>.98 else Vector3.UP).normalized()*.58
			var hook:Vector3=a.anchor+normal*.05
			for i in 8:
				var next:=strand.rotated(normal,TAU/8.)
				streak(hook,hook+strand,IVORY,.044,.49)
				streak(hook+strand*.67,hook+next*.67,IVORY,.026,.42)
				_p(hook,strand*3.,IVORY,.33,.25,STAR)
				strand=next
		elif slot==1:dust(a.position,a.velocity,"jump")
	elif a.kind==1:
		for i in 8:
			var start=center+Vector3.UP*.38+Vector3(a.facing)*.51
			var flight=Vector3(a.facing).rotated(Vector3.UP,rng.randf_range(-.55,.55))*4.+Vector3.UP*2.
			_p(start,flight,CYAN if i%2 else ROSE,.32+.07*i,.35,NOTE)
	elif a.kind==2:
		if slot==1:
			for i in 19:
				var spray=_direction(i*TAU/19.)*rng.randf_range(.7,4.3)+Vector3.UP*rng.randf_range(.85,4.5)
				_p(a.last_can+Vector3.UP*.26,spray,AMBER if i%2 else ACID,.48,.34,SHARD if i%3 else GAS)
		else:cloud(a.position,a.cloud_radius())
	elif a.kind==3:
		for i in 5:
			_p(center+_jitter()*.36,_jitter()*1.8,AMBER if slot==0 else CYAN,.52,.21,PIXEL)

func duel_contact(event:String,at:Vector3):
	if at.distance_squared_to(eye)>NEAR_SQ:return
	if event=="connect":
		for i in 5:_p(at,_jitter()*2.6,IVORY,.17,.18,SHARD)
	elif event=="launch":
		# A tight fan points along the lifted rival's new trajectory.
		for i in 9:
			var side:Vector3=_direction(i*TAU/9.)
			var start:Vector3=at+side*.23
			var end:=start+side*.25+Vector3.UP*(.55+.73*rng.randf())
			streak(start,end,AMBER if i%2 else IVORY,.056,.153)
			_p(start,side*3.1+Vector3.UP*7.1,AMBER,.29,.23,SHARD)
	else:
		# The main shockwave and dust come from the normal impact event.
		for i in 12:
			var side:Vector3=_direction(i*TAU/12.)
			_p(at+side*.48+Vector3.UP*.14,side*5.4+Vector3.UP*rng.randf_range(2.,4.),AMBER if i%2 else IVORY,.32,.27,SHARD)

func _tail(id:int,pos:Vector3,c:Color,width:float,life:=.17):
	if trail_heads.has(id):
		var prior:Vector3=trail_heads[id]
		if prior.distance_squared_to(pos)<4.:
			streak(prior,pos,c,width,life)
	trail_heads[id]=pos

func thrusters(a,dt:float):
	if a.kind>=4 or not a.alive or a.position.distance_squared_to(eye)>NEAR_SQ:return
	var id=a.get_instance_id()
	var rush:=smoothstep(12.,28.,a.velocity.length()) if a.kind==0 and (a.swing>0. or a.web_coast or a.duel.active) else 0.
	if rush>.01:
		for i in 2:
			var foot=a.model.limb_global("foot_l" if i==0 else "foot_r")
			_tail(2*id+i,foot,Color(1.,.77,.43,.53),.034*rush,.082)
	elif a.vibe and a.vibe.suit.active and a.velocity.length_squared()>55.:
		for i in 2:
			_tail(2*id+i,a.model.limb_global("foot_l" if i==0 else "foot_r"),Color(.25,.93,1.,.55),.061,.135)
	else:
		trail_heads.erase(2*id)
		trail_heads.erase(2*id+1)
	var wait=last_ticks.get(id,0.)-dt
	if wait>0.:
		last_ticks[id]=wait
		return
	last_ticks[id]=.05
	var p:Vector3=a.position
	var t=clock*5.
	var dir=_direction(t)
	match a.kind:
		0:
			if rush>.01:
				_p(p+Vector3.UP*.72+_jitter()*.38,-Vector3(a.velocity)*.18,Color.WHITE,.13,.14*rush,SHARD)
			if a.landing:
				var side:Vector3=a.basis.x*(.42 if int(clock*20.)%2 else -.42)
				_p(p+side+_jitter()*.09,Vector3.UP*1.9+side*1.8,AMBER,.195,.27,SHARD)
			if a.ult>0:
				for arm in ["hand_l","hand_r"]:
					_p(a.model.limb_global(arm)+_jitter()*.081,Vector3.UP*1.6,AMBER,.27,.40,ORB)
				_p(p+dir*.47,Vector3.UP*3.1,IVORY,.34,.28,SHARD)
		1:
			if a.casting>0 and a.model.skill!=2:
				_p(p+dir*.73+Vector3.UP*1.2,dir*.91+Vector3.UP*2.,ROSE if sin(t)>0 else CYAN,.73,.37,NOTE)
		2:
			if a.aura>0 or a.ult>0:
				var v=dir.rotated(Vector3.UP,rng.randf()*TAU)
				_p(p+v*a.cloud_radius()*.94,Vector3.UP*2.2,vary_green(),.81,.44,GAS)
				if a.ult>0:
					_p(a.last_can+v*a.cloud_radius()*.63+Vector3.UP*.9,_jitter()+Vector3.UP*1.33,ACID,.9,.29,FLY)
		3:
			var suit=a.vibe.suit
			if suit.active and suit.age<suit.ACTIVATE:
				# The assembly draws particles in towards each arriving plate.
				var level:float=1.84*suit.age/suit.ACTIVATE
				_p(p+dir*1.13+Vector3.UP*level,-dir*3.91+Vector3.UP*.73,CYAN,.24,.114,PIXEL)
			if a.vibe.shield>0.:
				_p(p+dir*.87+Vector3.UP*.58,Vector3.UP*2.,AMBER,.61,.16,PIXEL)

func vary_green()->Color:
	return Color("9fff2e") if rng.randf()>.4 else Color("85ee47")
