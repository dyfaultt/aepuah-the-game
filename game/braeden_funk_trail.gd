extends Node3D
## World-space breadcrumbs: moving a marked fighter never drags yesterday's
## flies along with them. Ownership stays on the avatar for round cleanup.
const COUNT:=90
const LIFETIME:=2.
var _batch:MultiMesh
var _display:MultiMeshInstance3D
var _history:Array[Vector4]=[]
var _clock:=0.
var _elapsed:=0.

func _init():
	top_level=true
	_batch=MultiMesh.new()
	_batch.transform_format=MultiMesh.TRANSFORM_3D
	_batch.use_custom_data=true
	_batch.mesh=preload("res://braeden_form.gd").insect_mesh()
	_batch.instance_count=COUNT
	_batch.visible_instance_count=0
	var paint:=ShaderMaterial.new()
	paint.shader=preload("res://braeden_form.gdshader")
	paint.set_shader_parameter(&"scatter",.08)
	_display=MultiMeshInstance3D.new()
	_display.multimesh=_batch
	_display.material_override=paint
	_display.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Instances use world coordinates; refresh bounds to the actual trail.
	add_child(_display)
	for i in COUNT:
		_batch.set_instance_custom_data(i,Color(fposmod(i*.618,1.),fposmod(i*.317,1.),fposmod(i*.73,1.),1.))
	hide()

func clear():
	_history.clear()
	_batch.visible_instance_count=0
	_clock=0.
	_elapsed=0.
	hide()

func advance(dt:float,stacks:int,at:Vector3):
	if stacks<=0:
		if not _history.is_empty():clear()
		return
	if not is_inside_tree():return
	show()
	global_transform=Transform3D.IDENTITY
	_elapsed+=dt
	_clock-=dt
	if _clock<=0. or _history.is_empty():
		_clock=.065
		# Do not draw a continent-spanning line across a teleport.
		if not _history.is_empty():
			var old:Vector4=_history.back()
			if Vector3(old.x,old.y,old.z).distance_to(at)>9.:_history.clear()
		_history.append(Vector4(at.x,at.y,at.z,_elapsed))
	while not _history.is_empty() and _elapsed-_history.front().w>LIFETIME:
		_history.pop_front()
	var count:=clampi(stacks,1,3)*30
	_batch.visible_instance_count=count
	var bounds:=AABB(at-Vector3.ONE,Vector3.ONE*2.)
	for i in count:
		var fraction:=float(i)/float(maxi(1,count-1))
		var slot:=mini(int(fraction*float(_history.size())),_history.size()-1)
		var sample:=_history[slot]
		var age:=clampf((_elapsed-sample.w)/LIFETIME,0.,1.)
		var phase:=float(i)*2.399963
		var seed:=fposmod(float(i)*.317,1.)
		var angle:=phase+_elapsed*(3.+seed*2.)
		var radius:=.11+.18*seed+.16*age
		var point:=Vector3(sample.x,sample.y+.48+.91*seed+.14*sin(angle*.7),sample.z)
		point+=Vector3(cos(angle),.16*sin(angle*1.3),sin(angle))*radius
		var size:=(1.-smoothstep(.60,1.,age))*(1.1+.55*seed)
		var heading:=Basis(Vector3.UP,-angle)
		_batch.set_instance_transform(i,Transform3D(heading.scaled(Vector3.ONE*maxf(.001,size)),point))
		bounds=bounds.expand(point)
	_display.custom_aabb=bounds.grow(.2)
