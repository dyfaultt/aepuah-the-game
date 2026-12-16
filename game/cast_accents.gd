extends RefCounted
## Small animated details share the actor's lifetime and mesh cache.
static var curl:ArrayMesh
static var pixels:Array[ArrayMesh]=[]
static func place(parent:Node3D,shape:ArrayMesh)->MeshInstance3D:
	var obj:=MeshInstance3D.new()
	obj.mesh=shape
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.visibility_range_end=39.
	obj.extra_cull_margin=.46
	obj.visible=false
	parent.add_child(obj)
	return obj

static func scent(parent:Node3D)->MeshInstance3D:
	if not curl:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# A soft wide band, a sharp center line, and two trailing filaments.
		for line in 4:
			for j in 49:
				var t:=float(j)/48.
				for side in [-1.,1.]:
					st.set_uv(Vector2(t,side))
					st.set_uv2(Vector2(line,0.))
					st.add_vertex(Vector3(0,t*1.51,t*.44))
				if j==0:continue
				var a:=98*line+2*(j-1)
				for i in [a,a+1,a+2,a+2,a+1,a+3]:st.add_index(i)
		var paint:=ShaderMaterial.new()
		paint.shader=Shader.new()
		paint.shader.code="""shader_type spatial;
		render_mode cull_disabled, unshaded, depth_draw_never;
		void vertex(){
			float t=UV.x;
			float n=max(0.,UV2.x-1.);
			float phase=15.*t-TIME*3.8+n*.34;
			float curve=sin(phase)*(.145+.038*n)+sin(phase*1.97)*.041;
			float width=UV2.x<.5?.148:UV2.x<1.5?.063:.017;
			VERTEX.x+=t*.27+curve*smoothstep(0.,.26,t);
			VERTEX.x+=UV.y*width*sin(PI*pow(t,.79))+.041*n;
			VERTEX.z+=.067*sin(phase*.73);
		}
		void fragment(){
			float core=1.-abs(UV.y);
			float a=UV2.x<.5?.28*core:UV2.x<1.5?.63+.33*core:core;
			float sheen=UV2.x>1.5?1.:smoothstep(.66,.99,core);
			ALBEDO=mix(vec3(.38,1.12,.009),vec3(1.35,1.64,.13),sheen);
			ALPHA=a*smoothstep(0.,.14,UV.x)*(1.-smoothstep(.61,1.,UV.x));
		}"""
		st.set_material(paint)
		curl=st.commit()
	return place(parent,curl)

static func helpers(parent:Node3D)->Array[MeshInstance3D]:
	if pixels.is_empty():
		for col in [Color("09ffde"),Color("ff9721")]:
			pixels.append(preload("res://prop_mesh.gd").ghost(col))
	var pair:Array[MeshInstance3D]=[]
	for pix in pixels:
		pair.append(place(parent,pix))
	return pair
