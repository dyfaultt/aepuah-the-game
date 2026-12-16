extends ColorRect
## The HUD supplies the portrait atlas and the same color coding as the
## ability bar. Age is simulation time, so pausing cannot skip the cut-in.
const ART = preload("res://ultimate_cut_in.gdshader")
# Dylan M assembles the suit on the live rig. The others use portrait crops.
const FOCUS = [Vector2(.52,.41),Vector2(.485,.235),Vector2(.59,.45)]
const ZOOM = [1.45,1.52,1.26]
const ACCENTS = [Color("ff3458"),Color("8950ff"),Color("07cda0")]
var hero := -1

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	material=ShaderMaterial.new()
	material.shader=ART
	hide()

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	material.set_shader_parameter("sheet",get_parent().ATLAS)
	sync(get_parent().data)

func sync(value:Dictionary):
	var t:=float(value.get("ult_age",99.))
	var k:=clampi(value.get("kind",0),0,3)
	visible=k!=3 and value.get("mode","")=="game" and not value.get("big_map",false) and t>=0. and t<1.
	if not visible or not is_inside_tree():return
	if k!=hero:
		hero=k
		var hud=get_parent()
		var crop:Rect2=hud.FACES[k]
		material.set_shader_parameter("focus",crop.position+crop.size*FOCUS[k])
		material.set_shader_parameter("zoom",ZOOM[k])
		material.set_shader_parameter("tint",hud.COLORS[k])
		material.set_shader_parameter("accent",ACCENTS[k])
	material.set_shader_parameter("age",t)
