extends MeshInstance3D
## A shared bar mesh and one reusable heal label. The camera draws each
## impact independently so even a knockout can finish its animation.
const Feedback=preload("res://health_feedback.gd")
const FONT=preload("res://art/Anton.ttf")
static var bar:QuadMesh
var heal:Label3D

func _init():
	if not bar:
		bar=QuadMesh.new()
		bar.size=Vector2(1.09,.123)
		var paint:=ShaderMaterial.new()
		paint.shader=preload("res://health_marker.gdshader")
		bar.material=paint
	mesh=bar
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	heal=_amount()
	hide()

func _amount()->Label3D:
	var n:=Label3D.new()
	n.font=FONT
	n.font_size=60
	n.pixel_size=.0058
	n.outline_size=15
	n.outline_modulate=Color("120e2f")
	n.shaded=false
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.hide()
	add_child(n)
	return n

func tint(color:Color):
	var linear:=color.srgb_to_linear()
	set_instance_shader_parameter(&"team",Vector3(linear.r,linear.g,linear.b))

func display(hp:float,maximum:float,state:Feedback,camera:Vector3):
	var direction:=camera-global_position
	var distance:=direction.length()
	if absf(direction.x)+absf(direction.z)>.001:
		look_at(camera,Vector3.UP,true)
	scale=Vector3.ONE*clampf(distance*.112,.8,2.32)
	set_instance_shader_parameter(&"meter",Vector3(hp/maximum,state.trail(hp)/maximum,state.pulse()))
	heal.visible=state.healing>0.
	if not heal.visible:return
	var words:=state.count(true)
	if heal.text!=words:heal.text=words
	heal.modulate=Color("6eff9a")
	heal.transparency=1.-state.alpha(true)
	heal.scale=Vector3.ONE*((1. if state.healing>=3. else .81)+.20*state.pop(true))
	heal.position=Vector3(0.,.300+.085*smoothstep(0.,.68,state.heal_age),.02)
