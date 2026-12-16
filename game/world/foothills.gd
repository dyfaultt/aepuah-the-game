extends RefCounted
## A continuous apron outside the walkable grid, with dry washes, sage
## patches and a broken ridge line below the distant mountains in the sky.
static var land:ArrayMesh
const COUNT:=74
const RINGS:=22
static func build(c):
	if not land:
		var tool:=SurfaceTool.new()
		var relief:=FastNoiseLite.new()
		relief.seed=1988
		relief.frequency=.018
		relief.fractal_octaves=4
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var edges:=[Color("78905a"),Color("a0a166"),Color("bfa370"),Color("bca28a"),Color("8a8883")]
		for side in 4:
			var basis:=Basis(Vector3.UP,side*PI*.5)
			for band in RINGS:
				var s:=float(band)/(RINGS-1.)
				var width:=198.+s*114.
				for i in COUNT+1:
					var p:=basis*Vector3(lerpf(-width,width,float(i)/COUNT),0.,-width)
					var n:=relief.get_noise_2d(p.x,p.z)
					var v:=relief.get_noise_2d(p.x*.6-417.,p.z*.6)
					var height:=1.-absf(relief.get_noise_2d(p.x*.592,p.z*.592))
					var dry:float=clampf((.46+n*.6+v*.6)*4.,0.,3.98)
					var a:Color=edges[floori(dry)]
					var b:Color=edges[floori(dry)+1]
					var tone:=a.lerp(b,dry-floorf(dry)).lerp(Color("8993aa"),smoothstep(.47,1.,s)*.76)
					p.y=-.46+smoothstep(.025,.81,s)*maxf(1.,12.+v*13.+n*11.+height*height*12.)*(1.-smoothstep(.8,1.,s)*.76)
					tool.set_color(tone)
					tool.add_vertex(p)
					if i and band:
						var end:=(side*RINGS+band)*(COUNT+1)+i
						for idx in [end-COUNT-2,end-1,end,end-COUNT-2,end,end-COUNT-1]:tool.add_index(idx)
		tool.generate_normals()
		land=tool.commit()
	var hill:=MeshInstance3D.new()
	hill.name="Canyon"
	hill.mesh=land
	hill.position=-c.position
	hill.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var terrain:=ShaderMaterial.new()
	terrain.shader=preload("res://world/scrub.gdshader")
	terrain.set_shader_parameter("patina",c.paint.plain.get_shader_parameter("patina"))
	hill.material_override=terrain
	c.add_child(hill)

