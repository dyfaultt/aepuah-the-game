extends RefCounted
## Logical abilities end immediately. The actor's reusable visuals have a
## short tail on the match clock; a fresh cast can reclaim them at any time.
const INK=preload("res://hero_finish.gdshader")
enum { SPIRIT, ECHO, STAGE, WEB }

class Tail:
	var ink:ShaderMaterial
	var shield:ShaderMaterial
	var lamp:SpotLight3D
	var energy:=0.
	var duration:=0.
	var left:=0.
	var clock:=0.

	func opacity(value:float):
		ink.set_shader_parameter("opacity",value)
		if shield:shield.set_shader_parameter("opacity",value)
		if lamp:lamp.light_energy=energy*value

var silk:ArrayMesh
var bound:Dictionary[Node3D,Tail]={}

func _ink(style:int)->ShaderMaterial:
	if style==SPIRIT:return preload("res://assistant_model.gd").paint()
	var paint:=ShaderMaterial.new()
	paint.shader=INK
	paint.set_shader_parameter("style",style)
	return paint

func _bind(node:Node3D,ink:ShaderMaterial,seconds:float)->Tail:
	var item:=Tail.new()
	item.ink=ink
	item.duration=seconds
	bound[node]=item
	return item

func echo(node:Node3D):
	var ink:=_ink(ECHO)
	for mesh in node._meshes:
		mesh.material_override=ink
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bind(node,ink,.36)

func stage(node:Node3D,light:SpotLight3D,beam:MeshInstance3D):
	beam.material_override=_ink(STAGE)
	var item:=_bind(node,beam.material_override,.38)
	item.lamp=light
	item.energy=light.light_energy

func web(mesh:MeshInstance3D,tint:Color):
	if not bound.has(mesh):
		if not silk:silk=preload("res://web_strands.gd").build()
		mesh.mesh=silk
		mesh.material_override=_ink(WEB)
		mesh.material_override.set_shader_parameter("tint",tint)
		_bind(mesh,mesh.material_override,.22)
	present(mesh,true)

func spirit(mesh:MeshInstance3D,persistent:bool,shield:ShaderMaterial):
	if not mesh.material_override:mesh.material_override=_ink(SPIRIT)
	mesh.material_override.set_shader_parameter("opacity",1.)
	if persistent:_bind(mesh,mesh.material_override,.25).shield=shield

func present(node:Node3D,active:bool):
	if not active:
		finish(node)
		return
	var item:=bound[node]
	if node.visible and item.left<=0.:return
	item.left=0.
	item.clock=0.
	item.opacity(1.)
	node.show()

func finish(node:Node3D)->bool:
	var item:Tail=bound.get(node)
	if not item:return false
	if node.visible and item.left<=0.:item.left=item.duration
	return true

func advance(dt:float):
	for node in bound:
		if not is_instance_valid(node) or not node.visible:continue
		var item:=bound[node]
		if item.left>0.:
			item.left=maxf(0.,item.left-dt)
			if item.left<=0.:
				node.hide()
				continue
			item.opacity(smoothstep(0.,item.duration,item.left))
		item.clock+=dt
		item.ink.set_shader_parameter("clock",item.clock)
		if item.shield:item.shield.set_shader_parameter("clock",item.clock)

func reset():
	for node in bound.keys():
		if not is_instance_valid(node):
			bound.erase(node)
			continue
		node.hide()
		var item:=bound[node]
		item.left=0.
		item.opacity(1.)
