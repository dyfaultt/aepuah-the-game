extends Node3D
## Dense insect spell geometry. Combat owns travel, contact, and lifetime;
## these nodes only draw the projectile and the collapsing departure body.
const FORM=preload("res://braeden_form.gd")
var _kind:="spear"
var _age:=0.
var _batch:MultiMesh
var _paint:ShaderMaterial
var _starts:Array[Transform3D]=[]
var _ends:Array[Transform3D]=[]
var _settled:=false
var _display_node:MultiMeshInstance3D
var _arena:Node

func _init():set_process(false)

static func blink(parent:Node3D,at:Vector3,arriving:bool)->Node3D:
	var effect:Node3D=load("res://braeden_spell_fx.gd").new()
	parent.add_child(effect)
	effect.global_position=at
	var ancestor:Node=parent
	while ancestor:
		if ancestor.has_method("set_mode") and ancestor.has_method("tick"):
			effect._arena=ancestor
			break
		ancestor=ancestor.get_parent()
	effect._build_blink(arriving)
	effect.set_process(true)
	return effect

static func spear(parent:Node3D,at:Vector3,direction:Vector3)->Node3D:
	var effect:Node3D=load("res://braeden_spell_fx.gd").new()
	parent.add_child(effect)
	effect.global_position=at
	var heading:=direction.normalized()
	if heading.is_zero_approx():heading=Vector3.FORWARD
	effect.look_at(at+heading,Vector3.RIGHT if absf(heading.y)>.95 else Vector3.UP)
	effect._build_spear()
	return effect

static func shell(parent:Node3D,rig:Node3D,at:Vector3)->Node3D:
	var effect:Node3D=load("res://braeden_spell_fx.gd").new()
	parent.add_child(effect)
	effect.global_position=at
	effect._build_shell(rig)
	return effect

func _display(count:int)->MultiMesh:
	_paint=ShaderMaterial.new()
	_paint.shader=preload("res://braeden_form.gdshader")
	_paint.set_shader_parameter(&"scatter",.06)
	_paint.set_shader_parameter(&"fury",.92)
	var result:=MultiMesh.new()
	result.transform_format=MultiMesh.TRANSFORM_3D
	result.use_custom_data=true
	result.mesh=FORM.insect_mesh()
	result.instance_count=count
	var display:=MultiMeshInstance3D.new()
	display.multimesh=result
	display.material_override=_paint
	display.custom_aabb=AABB(Vector3(-2.,-.3,-2.),Vector3(4.,3.8,5.))
	display.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(display)
	_display_node=display
	return result

func _build_blink(arriving:bool):
	_kind="blink_in" if arriving else "blink_out"
	_batch=_display(360)
	var rng:=RandomNumberGenerator.new()
	rng.seed=713821
	for i in _batch.instance_count:
		var t:=float(i)/float(_batch.instance_count-1)
		var angle:=t*TAU*3.
		var radius:=.60+.09*sin(t*PI)
		var point:=Vector3(cos(angle)*radius,.08+t*1.95,sin(angle)*radius)
		point+=Vector3(rng.randf_range(-.035,.035),rng.randf_range(-.04,.04),rng.randf_range(-.035,.035))
		var heading:=Basis.from_euler(Vector3(.2,angle+PI*.5,0.))
		_batch.set_instance_transform(i,Transform3D(heading.scaled(Vector3.ONE*rng.randf_range(1.2,1.8)),point))
		_batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	advance(0.)

func _process(dt:float):
	if not _kind in ["blink_in","blink_out"]:return
	# show.gd returns transient props by hiding them on a round reset.
	# Retire these short-lived custom nodes instead of retaining dead effects.
	if not is_visible_in_tree():
		queue_free()
		return
	# Match pause is a game mode rather than SceneTree.paused.
	if is_instance_valid(_arena) and _arena.get("mode")=="pause":return
	advance(dt)

func _build_spear():
	_kind="spear"
	_batch=_display(520)
	var rng:=RandomNumberGenerator.new()
	rng.seed=301731
	for i in _batch.instance_count:
		var t:=float(i%400)/399.
		var angle:=float(i)*2.399963
		# The leading point is the collision position; its dark tapered shaft
		# trails behind, with two deliberate barbs instead of a vague green ray.
		var radius:=sqrt(rng.randf())*(.12+.12*sin(PI*t))*pow(1.-t,.55)+.004
		var point:=Vector3(cos(angle)*radius,sin(angle)*radius,2.30*(1.-t))
		if i>=400:
			var branch:=float((i-400)%60)/59.
			var side:=-1. if i<460 else 1.
			point=Vector3(side*(.07+.24*branch),.04*sin(branch*PI),.34+.51*branch)
		var size:=rng.randf_range(1.14,1.80)*(1.-.25*t)
		var direction:=Basis.from_euler(Vector3(rng.randf_range(-.2,.2),PI+rng.randf_range(-.2,.2),angle))
		_batch.set_instance_transform(i,Transform3D(direction.scaled(Vector3.ONE*size),point))
		_batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	_paint.set_shader_parameter(&"wake",Vector3(0.,0.,.07))

func _build_shell(rig:Node3D):
	_kind="shell"
	var parts:Array=rig._swarm_body._parts if is_instance_valid(rig._swarm_body) else []
	var count:=0
	for part in parts:count+=part.multimesh.instance_count
	_batch=_display(count)
	var rng:=RandomNumberGenerator.new()
	rng.seed=410731
	var offset:=0
	# Remove the current actor position while retaining its complete posed
	# orientation. The supplied departure point works before or after travel.
	var anchor:=Transform3D(Basis.IDENTITY,-rig.global_position)
	for part in parts:
		var source:MultiMesh=part.multimesh
		for i in source.instance_count:
			var start:Transform3D=anchor*part.global_transform*source.get_instance_transform(i)
			var angle:=rng.randf()*TAU
			var radius:=.14+sqrt(rng.randf())*.77
			var point:=Vector3(cos(angle)*radius,.10+rng.randf()*.28,sin(angle)*radius)
			var end:=Transform3D(Basis.from_euler(Vector3(rng.randf()*.5,angle,0.)).scaled(Vector3.ONE*rng.randf_range(.85,1.27)),point)
			_starts.append(start)
			_ends.append(end)
			_batch.set_instance_transform(offset,start)
			_batch.set_instance_custom_data(offset,source.get_instance_custom_data(i))
			offset+=1

func advance(dt:float):
	_age+=dt
	if _kind in ["blink_in","blink_out"]:
		var duration:=.52 if _kind=="blink_in" else .38
		var t:=clampf(_age/duration,0.,1.)
		var arriving:=_kind=="blink_in"
		var width:=lerpf(1.28,.30,smoothstep(0.,1.,t)) if arriving else lerpf(.43,1.10,smoothstep(0.,1.,t))
		var height:=lerpf(.75,1.04,smoothstep(0.,.65,t)) if arriving else lerpf(1.,.16,smoothstep(.1,1.,t))
		_display_node.transform=Transform3D(Basis(Vector3.UP,(1. if arriving else -1.)*t*TAU*1.35).scaled(Vector3(width,height,width)),Vector3.ZERO)
		_display_node.transparency=smoothstep(.62,1.,t)
		if _age>=duration:queue_free()
		return
	if _kind=="spear":
		rotation.z+=dt*9.
		return
	if _settled:return
	var t:=smoothstep(.045,.35,_age)
	for i in _starts.size():
		var start:=_starts[i]
		var end:=_ends[i]
		var current:=start.interpolate_with(end,t)
		# Each strand briefly spirals away before the silhouette pours down.
		var phase:=float(i)*2.399963+_age*11.
		current.origin+=Vector3(cos(phase),.35,sin(phase))*.31*sin(PI*t)
		_batch.set_instance_transform(i,current)
	_paint.set_shader_parameter(&"scatter",.1+.36*sin(PI*t))
	if _age>=.35:
		_settled=true
		_starts.clear()
		_ends.clear()
