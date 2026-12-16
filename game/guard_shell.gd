extends MeshInstance3D
## The bubble uses the same stamina pool and clock as held guard. Each
## triangle has a fixed centre so the shader can separate it on a break.
static var shell:ArrayMesh
var fade:=0.
var flash:=0.
var crack:=0.
var shatter:=0.

static func face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,depth:int):
	if depth>0:
		var u:=(a+b).normalized()
		var v:=(b+c).normalized()
		var w:=(a+c).normalized()
		face(st,a,u,w,depth-1)
		face(st,u,b,v,depth-1)
		face(st,w,v,c,depth-1)
		face(st,u,v,w,depth-1)
		return
	var center:=(a+b+c)/3.
	for point in [a,b,c]:
		st.set_normal(point)
		st.set_color(Color(center.x*.5+.5,center.y*.5+.5,center.z*.5+.5,1.))
		st.add_vertex(point)

func setup(actor):
	if shell==null:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 4:
			var a:=Vector3.FORWARD.rotated(Vector3.UP,j*PI*.5)
			var b:=a.rotated(Vector3.UP,PI*.5)
			face(st,Vector3.UP,b,a,3)
			face(st,Vector3.DOWN,a,b,3)
		shell=st.commit()
	mesh=shell
	position.y=(actor.bar_height-.32)*.5
	scale=Vector3.ONE*(position.y+.21)
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://guard_shell.gdshader")
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_range_end=40.
	extra_cull_margin=1.5
	reset()

func reset():
	fade=0.
	flash=0.
	crack=0.
	shatter=0.
	hide()

func impact(strength:float,broken:bool):
	flash=1.
	crack=clampf(1.-strength,0.,1.)
	if broken:
		shatter=.38
		fade=1.

func advance(actor,dt:float):
	if not actor.guard and fade<=0. and shatter<=0.:return
	flash=maxf(0.,flash-dt*5.2)
	if actor.guard:
		crack=clampf(1.-actor.stamina/actor.gear.max_hp(),0.,1.)
		fade=minf(1.,fade+dt*18.)
	elif shatter>0.:
		shatter=maxf(0.,shatter-dt)
		if shatter<=0.:fade=0.
	else:fade=maxf(0.,fade-dt*6.5)
	visible=fade>0.
	if not visible:return
	material_override.set_shader_parameter("energy",fade)
	material_override.set_shader_parameter("cracks",crack)
	material_override.set_shader_parameter("spark",flash)
	material_override.set_shader_parameter("breaking",1.-shatter/.38 if shatter>0. else 0.)
