extends Node3D
## Each combo beat announces a second strike. Its marker follows the fighter
## during windup and locks in world space on release, letting rivals dodge it.
const SKINS=preload("res://companion_mesh.gd")
const MOVES=preload("res://melee.gd")
const BEAT:=.34
const BREATH:=5.6
const ICE:=Color("75eaff")
const IMPACT:=.133
const FADE_END:=.304
static var areas:={}
var fighter
var species:String
var body:MeshInstance3D
var head:MeshInstance3D
var jaw:MeshInstance3D
var tail:MeshInstance3D
var tip:MeshInstance3D
var mantle:MeshInstance3D
var legs:Array[MeshInstance3D]=[]
var paws:Array[MeshInstance3D]=[]
var fins:Array[MeshInstance3D]=[]
var spray:MeshInstance3D
var spray_end:Vector3
var spray_time:=1.
var accent:Color
var clock:=0.
var stride:=0.
var age:=BEAT
var launch:Vector3
var destination:Vector3
var direction:=Vector3.FORWARD
var frost:=false
var empowered:=false
var marker:MeshInstance3D
var remnant:MeshInstance3D
var fade_left:=0.
var fade_alpha:=0.
var ink:ShaderMaterial
var center:Vector3
var axes:Basis
var square:=false
var half_size:=1.
var zone_distance:=0.
var zone_angle:=0.
var winding:=false
var landed:=false
var finisher:=false
var previewing:=false
var next_side:=0.
var last_angle:=0.
const PET_COLOR:=Color("1de9ff")
var mouth:=Vector3(0,-.154,-.32)

func _part(parent:Node3D,mesh:ArrayMesh,at:=Vector3.ZERO)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	parent.add_child(part)
	part.mesh=mesh
	part.position=at
	part.visibility_range_end=45.
	return part

func setup(actor,id:String):
	fighter=actor
	species=id
	var skin:=SKINS.rig(id)
	body=_part(self,skin.body)
	if id=="shark":
		accent=SKINS.OCEAN
		head=_part(body,skin.head,Vector3(0,0,-.209))
		jaw=_part(head,skin.jaw,Vector3(0,-.112,0))
		tail=_part(body,skin.tail,Vector3(0,0,.52))
		for side in [-1.,1.]:
			var fin:=_part(body,skin.fin,Vector3(.177*side,-.079,-.017))
			fin.rotation.y=-2.12*side
			fins.append(fin)
		mouth=Vector3(0,-.083,-.44)
	else:
		accent=SKINS.TEAL if id=="leia" else SKINS.TOFFEE
		if id=="leia":
			body.scale=Vector3.ONE*.84
			mouth.z=-.27
		else:
			mantle=_part(body,skin.mantle,Vector3(0,.225,-.203))
			mantle.visible=_sky()
			spray=_make_breath()
		head=_part(body,skin.head,Vector3(0,.248,-.331))
		jaw=_part(head,skin.jaw,Vector3(0,-.122,-.081))
		tail=_part(body,skin.tail,Vector3(0,.079,.345))
		for end in [-1.,1.]:
			for side in [-1.,1.]:
				var leg:=_part(body,skin.leg,Vector3(side*.138,-.015,end*.252))
				legs.append(leg)
				paws.append(_part(leg,skin.paw,Vector3(0,-.179,0)))
	tip=_part(tail,skin.tip,Vector3(0,0,.219))
	_make_marker()
	position=_follow_spot()
	rotation.y=fighter.rotation.y
	_pose(0.,0.,0.,0.)

func _follow_spot()->Vector3:
	# Stay on the camera shoulder opposite the fighter. Narrow the offset in doorways.
	var side:Vector3=fighter.basis*Vector3(1.05,0,.28)
	var origin:Vector3=fighter.position+Vector3.UP*.48
	var wall=fighter.arena.ray(origin,origin+side*1.25)
	if wall:side=side.limit_length(maxf(0.,origin.distance_to(wall.position)-.31))
	return fighter.position+side

func _sky()->bool:
	return species=="kiara" and fighter.gear.active=="sky"

# Each shared shape combines the footprint and its raised edge.
static func _area_mesh(square:bool)->ArrayMesh:
	if areas.has(square):return areas[square]
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_uv(Vector2.ZERO)
	for v in [Vector3(-1,0,-1),Vector3(-1,0,1),Vector3(1,0,-1),
			Vector3(1,0,-1),Vector3(-1,0,1),Vector3(1,0,1)]:
		mesh.add_vertex(v)
	# Second plate for the ground projection and two height gauges, with
	# one draw call for the full area even during a jump.
	mesh.set_uv(Vector2(2,0))
	for v in [Vector3(-1,0,-1),Vector3(-1,0,1),Vector3(1,0,-1),
			Vector3(1,0,-1),Vector3(-1,0,1),Vector3(1,0,1)]:
		mesh.add_vertex(v)
	for side in [3,4]:
		for v in [Vector2.ZERO,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE]:
			mesh.set_uv(Vector2(side,v.y))
			mesh.add_vertex(Vector3(v.x,v.y,0))
	var sides:=4 if square else 56
	for i in sides:
		var a:=Vector3.FORWARD.rotated(Vector3.UP,i*TAU/sides)
		var b:=Vector3.FORWARD.rotated(Vector3.UP,(i+1)*TAU/sides)
		if square:
			a=(a+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/sides)).round()
			b=(b+Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/sides)).round()
		for v in [a,b,b+Vector3.UP,a,b+Vector3.UP,a+Vector3.UP]:
			mesh.set_uv(Vector2(1,v.y))
			mesh.add_vertex(v)
	mesh.index()
	areas[square]=mesh.commit()
	return areas[square]

func _make_marker():
	square=species=="leia"
	marker=MeshInstance3D.new()
	marker.mesh=_area_mesh(square)
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.visibility_range_end=47.
	marker.extra_cull_margin=3.
	marker.top_level=true
	ink=ShaderMaterial.new()
	ink.shader=preload("res://pet_area.gdshader")
	ink.render_priority=2
	ink.set_shader_parameter("square",square)
	ink.set_shader_parameter("shark",species=="shark")
	marker.material_override=ink
	add_child(marker)
	marker.hide()
	# Keep the outgoing surface for the overlap between two combo beats.
	remnant=MeshInstance3D.new()
	remnant.mesh=marker.mesh
	remnant.cast_shadow=marker.cast_shadow
	remnant.visibility_range_end=marker.visibility_range_end
	remnant.extra_cull_margin=3.
	remnant.material_override=ink.duplicate()
	remnant.top_level=true
	add_child(remnant)
	remnant.hide()

func _fade_marker():
	if not marker.visible:return
	fade_left=.1
	fade_alpha=ink.get_shader_parameter("opacity")
	remnant.global_transform=marker.global_transform
	var spare:ShaderMaterial=remnant.material_override
	remnant.material_override=ink
	ink=spare
	marker.material_override=ink
	remnant.show()
	marker.hide()

func prepare():
	if not fighter.active():return
	end_preview()
	_fade_marker()
	winding=true
	landed=false
	_plan(fighter.attack_dir,fighter.footprint,fighter.combo==3)
	last_angle=zone_angle
	next_side=0.
	marker.show()

func end_preview():
	if previewing:
		previewing=false
		marker.hide()

func preview(forward:Vector3,area:MOVES.Footprint,finish:bool):
	if winding or age<FADE_END:return
	previewing=true
	_plan(forward,area,finish)
	marker.show()

func _plan(forward:Vector3,area:MOVES.Footprint,finish:bool):
	finisher=finish
	frost=_sky()
	var boost:float=fighter.gear.reach()
	half_size=(1.44 if frost else .98 if square else 1.17 if species=="shark" else 1.09)*boost
	if finisher:half_size*=1.13
	var reach:float=maxf((BREATH if frost else 3.36)*boost,area.reach+1.36*boost)
	var far:=reach-half_size
	var best:=INF
	var bearing:=0.
	zone_distance=far
	# Pick a rival at the edge of the combo when possible. The angle is rolled
	# once, never rerolled while the player is watching or dodging the tell.
	for rival in fighter.arena.fighters:
		if not fighter.can_hit(rival):continue
		var delta:Vector3=rival.position-fighter.position
		var flat:Vector3=fighter.flat(delta)
		var distance:=flat.length()
		if distance<.01 or distance>reach or not fighter.in_height(delta.y):continue
		var aim:=flat/distance
		var alignment:=aim.dot(forward)
		if alignment<.42:continue
		var score:=distance+2.*(1.-alignment)
		if not MOVES.overlaps(flat,forward,area.shape,area.reach,area.width,area.half):score-=1.7
		if score<best and fighter.arena.sees(fighter,rival):
			best=score
			bearing=forward.signed_angle_to(aim,Vector3.UP)
			zone_distance=clampf(distance+.24*half_size,.92*half_size,far)
	# Bias toward a different side if this roll nearly repeats the last one.
	var span:=.69 if best==INF else atan2(.66*half_size,zone_distance)
	# Keep this roll until the fighter commits. Preview and attack target
	# the same spot even after a long standstill or looking away and back.
	if next_side==0.:next_side=randf_range(.45,1.)*(-1. if randi()%2==0 else 1.)
	var offset:=next_side*span
	if absf(bearing+offset-last_angle)<minf(.22,span*.46):offset=-offset
	zone_angle=bearing+offset
	ink.set_shader_parameter("tint",PET_COLOR if fighter.human else ICE if frost else accent)
	ink.set_shader_parameter("preview",previewing)
	ink.set_shader_parameter("frost",frost)
	ink.set_shader_parameter("charge",0.)
	ink.set_shader_parameter("flash",0.)
	ink.set_shader_parameter("opacity",1.)
	_place_marker(forward)

func _place_marker(forward:Vector3=fighter.attack_dir):
	var heading:Vector3=forward.rotated(Vector3.UP,zone_angle)
	var origin:Vector3=fighter.position+Vector3.UP
	var barrier=fighter.arena.ray(origin,origin+heading*zone_distance)
	var distance:=zone_distance
	if barrier:distance=maxf(.01,origin.distance_to(barrier.position)-.16)
	center=fighter.position+heading*distance
	axes=Basis.looking_at(heading,Vector3.UP)
	var plane:=center
	plane.y=maxf(.18,center.y+.12)
	marker.global_transform=Transform3D(axes*Basis.from_scale(Vector3(half_size,1.,half_size)),plane)

	_height_marker()

func _height_marker():
	var floor_y:=MOVES.floor_at(fighter,center)
	var base:=marker.global_position.y
	ink.set_shader_parameter("air",Vector4(center.y-base-(MOVES.FLOOR_DOWN if fighter.is_on_floor() else MOVES.AIR_DOWN),center.y-base+MOVES.UP,floor_y+.12-base,smoothstep(.16,.4,center.y-floor_y)))

func cancel():
	end_preview()
	winding=false
	age=BEAT
	_fade_marker()

func attack():
	if not fighter.active():return
	# A pet acquired while an attack was already in progress waits for the
	# next beat. Never deal surprise damage without first showing the zone.
	if not winding:return
	_place_marker()
	winding=false
	age=0.
	launch=position
	var delta:Vector3=fighter.flat(center-position)
	direction=delta.normalized() if delta.length()>.01 else -axes.z
	var travel:=maxf(0.,delta.length()-.59)
	if frost:travel=maxf(.05,travel-BREATH+.42)
	destination=launch+direction*travel
	destination.y=center.y
	var barrier=fighter.arena.ray(launch+Vector3.UP*.52,destination+Vector3.UP*.52)
	if barrier:destination=barrier.position-Vector3.UP*.52-direction*.24
	ink.set_shader_parameter("charge",1.)
	if fighter.human:fighter.fx.audio("miss",-15,1.82 if frost else 1.46)

func covers(at:Vector3,radius:=0.)->bool:
	if not fighter.in_height(at.y-center.y):return false
	var delta:Vector3=fighter.flat(at-center)
	# A square is the fighter's lane, centered by backing up one half-width.
	if square:return MOVES.overlaps(delta-axes.z*half_size,-axes.z,"line",half_size*2.,half_size,0.,radius)
	return MOVES.overlaps(delta,-axes.z,"circle",half_size,half_size,PI,radius)

func clear_path()->bool:
	var mouth_at:=head.to_global(mouth)
	return fighter.arena.ray(body.global_position,mouth_at).is_empty() and fighter.arena.ray(mouth_at,center+Vector3.UP*.95).is_empty()

func reachable(rival)->bool:
	return fighter.arena.ray(center+Vector3.UP*.95,rival.position+Vector3.UP*.95).is_empty()

func _contact():
	landed=true
	var origin:=center+Vector3.UP*.95
	if not clear_path():return
	if frost:
		spray_time=0.
		spray_end=origin
	fighter.fx.burst(center+Vector3.UP*.32,ICE if frost else accent,8)
	for rival in fighter.arena.fighters:
		if not fighter.can_hit(rival) or not covers(rival.position,MOVES.BODY_RADIUS):continue
		var target:Vector3=rival.position+Vector3.UP*.95
		if not reachable(rival):continue
		var damage:=5. if frost else 7. if finisher else 4.
		var before:float=rival.combat_hp()
		if fighter.pet_hit(rival,damage,.5 if frost else 2. if finisher else .74,origin):
			if fighter.human or rival.human:
				fighter.fx.action_fx.readout.pet_hit(self,rival,before-rival.combat_hp())
			if frost and rival.alive:rival.gear.frozen=maxf(rival.gear.frozen,.94)
			fighter.fx.burst(target,ICE if frost else accent,14 if frost else 5)
		if age>=BEAT:break # A perfect parry cancelled the chain.

func advance(dt:float):
	if fighter.arena.mode=="pause":return
	visible=fighter.active()
	if not visible:return
	clock+=dt
	var was:=position
	var anticipation:=0.
	var spring:=0.
	var bite:=0.
	if fade_left>0.:
		fade_left=maxf(0.,fade_left-dt)
		remnant.material_override.set_shader_parameter("opacity",fade_alpha*smoothstep(0.,.1,fade_left))
		if fade_left<=0.:remnant.hide()
	if winding:
		_place_marker()
		ink.set_shader_parameter("charge",minf(1.,fighter.action_fraction()/MOVES.RELEASE))
	if age<BEAT:
		age=minf(age+dt,BEAT)
		var t:=age/BEAT
		anticipation=sin(PI*minf(1.,t/.22))
		spring=sin(PI*smoothstep(.13,.97,t))
		bite=smoothstep(.11,.39,t)*(1.-smoothstep(.44,.77,t))
		position=launch.lerp(destination,smoothstep(.05,IMPACT/BEAT,t))
		position.y+=spring*(.16 if frost else .604)
		rotation.y=lerp_angle(rotation.y,atan2(-direction.x,-direction.z),minf(1.,dt*32.))
	else:
		var goal:=_follow_spot()
		var distance:=position.distance_to(goal)
		# Catch up after a web swing or air dash, then ease into the heel position.
		var speed:=clampf(distance*11.,0.,26.)
		position=goal if distance>11. else position.move_toward(goal,speed*dt)
		var walk:Vector3=fighter.flat(goal-position)
		var yaw:float=atan2(-walk.x,-walk.z) if walk.length()>.46 else fighter.rotation.y
		rotation.y=lerp_angle(rotation.y,yaw,minf(1.,dt*13.))
	var pace:=minf(1.,fighter.flat(position-was).length()/maxf(.001,dt*4.))
	stride+=dt*pace*17.
	if mantle:
		var changed:=_sky()
		if empowered!=changed:
			empowered=changed
			fighter.fx.burst(position+Vector3.UP*.7,ICE,12)
		mantle.visible=empowered
	_pose(pace,anticipation,spring,bite)
	if spray and spray_time<1.:
		spray_time=minf(1.,spray_time+dt/.18)
		if spray_time<1.:_breathe()
		else:spray.hide()
	if previewing or winding or not marker.visible:return
	if not landed:_height_marker()
	if frost and not _sky():
		cancel()
		return
	if age>=IMPACT and not landed:_contact()
	if age>=FADE_END:
		marker.hide()
		return
	if age>=IMPACT:
		ink.set_shader_parameter("flash",1.-smoothstep(IMPACT,.23,age))
		ink.set_shader_parameter("opacity",1.-smoothstep(.162,FADE_END,age))

func _pose(pace:float,crouch:float,spring:float,bite:float):
	var lift:float=clampf(fighter.airtime*7.,0.,1.)
	var airborne:=maxf(lift,spring)
	var nod:=sin(clock*3.2)
	var swim:=sin(6.2*clock+stride*.35)
	var flight:float=clampf(fighter.velocity.y*.034,-.28,.28)*lift
	var pitch:=flight+spring*(.34-.68*smoothstep(.37,.72,age/BEAT))
	if species=="shark":
		body.position.y=.764+.082*nod-.14*crouch
		body.rotation=Vector3(pitch+.048*nod,-.095*swim,.14*swim)
		head.rotation.x=.21*bite-.19*crouch
		jaw.rotation.x=-.07-.72*bite
		tail.rotation.y=.46*swim
		tip.rotation.y=.39*sin(6.2*clock+stride*.35-.7)
		for i in 2:fins[i].rotation.z=(i*2-1)*(.17*nod-.26-.46*bite)
		return
	var cat:=species=="leia"
	body.position.y=body.scale.y*(.424+.008*nod+.05*absf(sin(stride))*pace-.105*crouch)
	body.rotation.x=pitch-.18*crouch
	head.rotation=Vector3(.052*nod+.24*bite+.11*crouch-.66*pitch,.16*sin(1.7*clock)*(1.-pace)*(1.-bite),0)
	jaw.rotation.x=-.073-.53*bite-.04*nod
	if mantle:mantle.rotation.x=.07*nod-.07-.29*airborne-.156*pace
	tail.rotation.x=(-1.05 if cat else -.54)-.21*nod+.35*airborne
	tail.rotation.y=swim*(.23 if cat else .51)
	tip.rotation=Vector3(.45*nod,.32*swim,0)
	for i in 4:
		var front:=i<2
		var phase:=stride+(PI if i in [0,3] else 0.)
		var swing:=sin(phase)*.71*pace
		var bend:=maxf(0.,cos(phase))*.66*pace+.73*crouch
		var brace:=.3*crouch if front else -.34*crouch
		var stretch:=.84 if front else -.89
		if cat and i==0:stretch+=.54*bite
		legs[i].rotation.x=lerpf(swing+brace,stretch,airborne)
		paws[i].rotation.x=lerpf(-swing*.52+(-bend if front else bend),.47 if front else -.19,airborne)

func _make_breath()->MeshInstance3D:
	var cone:=CylinderMesh.new()
	cone.top_radius=1.
	cone.bottom_radius=.039
	cone.height=1.
	cone.radial_segments=24
	cone.cap_top=false
	cone.cap_bottom=false
	var node:=MeshInstance3D.new()
	node.mesh=cone
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material:=ShaderMaterial.new()
	material.shader=preload("res://frost_breath.gdshader")
	node.material_override=material
	add_child(node)
	node.hide()
	return node

func _breathe():
	var at:=head.to_global(mouth)
	var axis:=at.direction_to(spray_end)
	if absf(axis.y)>.995 or axis.is_zero_approx():return
	var wall=fighter.arena.ray(at,spray_end)
	var reach:=at.distance_to(wall.position) if wall else at.distance_to(spray_end)
	if reach<.08:return
	var right:=axis.cross(Vector3.UP).normalized()
	var side:=right.cross(axis)
	spray.global_transform=Transform3D(Basis(right*half_size,axis*reach,side*half_size),at+axis*reach*.5)
	spray.material_override.set_shader_parameter("age",spray_time)
	spray.show()
