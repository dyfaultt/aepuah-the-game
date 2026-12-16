extends MeshInstance3D
## One draw for the whole gag. The caller owns the clock, so pausing or
## replaying the scene reproduces every puff, wingbeat and pressure surge.
static var cloud:ArrayMesh

func _init():
	if not cloud:cloud=_build()
	mesh=cloud
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func pose(t:float,amount:float,pressure:float,cutaway:bool):
	visible=amount>0.
	if visible:
		set_instance_shader_parameter(&"stink",Vector4(t,amount,pressure,float(cutaway)))

static func _build()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Local origins on each side, in order from the louvers down to the
	# lower siding, door jamb and seat. UV2 carries family and particle ID.
	var corners:=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]
	for family in 4:
		var count:int=[3,1,3,1][family]
		var steps:=28 if family==1 else 1
		var index:=0
		for side in [-1.,1.]:
			for start in [Vector3(side*.87,1.88,0.),Vector3(side*.87,.21,-.35),
					Vector3(side*.65,.24,.82),Vector3(side*.32,.56,.02)]:
				for j in count:
					st.set_uv2(Vector2(family,index))
					index+=1
					for k in steps:
						for corner in corners:
							st.set_uv(Vector2(corner.x,(k+corner.y)/steps))
							st.add_vertex(start)
	var paint:=ShaderMaterial.new()
	paint.shader=Shader.new()
	paint.shader.code=VAPOR
	st.set_material(paint)
	var result:=st.commit()
	result.custom_aabb=AABB(Vector3(-2.5,-.5,-1.5),Vector3(5.,5.,3.6))
	return result

const VAPOR:="""
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
instance uniform vec4 stink;
varying float opacity;
varying float age;
varying vec2 face;

void vertex(){
	float t=stink.x;
	float surge=stink.z;
	float part=UV2.x;
	float id=UV2.y;
	float seed=fract(id*.618034+.27*part);
	float phase=TAU*seed;
	float side=sign(VERTEX.x);
	bool seat=abs(VERTEX.x)<.45;
	bool jamb=VERTEX.z>.7;
	bool vent=VERTEX.y>1.8;
	opacity=stink.y*(seat?stink.w:(jamb?1.-stink.w:1.));
	vec3 pos=VERTEX;
	vec2 card=vec2(0.);
	float plume=(seat?.94:(vent?1.19:1.38))*(.70+.30*stink.y+.23*surge);
	vec3 drift=vec3(side*(seat?.16:(jamb?.23:.51)),0.,jamb?.26:.08);
	age=fract(t*(.49+.27*seed)+phase);
	if(part>2.5){
		// Jitter over a looping flight path. A sudden whiff scatters the flies.
		float buzz=t*(3.9+seed)+phase;
		float zig=sin(buzz)+.23*sin(t*17.+id);
		pos+=drift*(.55+.34*cos(buzz*.7)+.67*surge);
		pos+=vec3(.14*zig,.33+.23*sin(1.31*buzz)+.055*cos(4.8*buzz)+.29*surge,.15*cos(buzz));
		if(jamb)pos.y+=.95;
		float tilt=.38*sin(1.6*buzz);
		card=mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt)))*(UV-.5)*(.123+.034*seed);
		age=sin(91.*t+phase);
	}else if(part>.5 && part<1.5){
		// Climb in a loose S, narrowing to a flick of lime at the tip.
		float h=UV.y;
		float wave=12.*h-4.3*t+phase;
		pos+=drift*(1.+.35*surge)*sqrt(h);
		pos.y+=plume*h;
		float width=(.048+.021*sin(wave+.9)+.025*surge)*(seat?.78:1.);
		card.x=(.092*sin(wave)+.024*sin(1.95*wave))*smoothstep(0.,.38,h);
		card.x+=(2.*UV.x-1.)*width*(1.-h*h);
		opacity*=smoothstep(0.,.08,h)*(1.-smoothstep(.58,1.,h));
	}else{
		bool bubble=part>1.5;
		float u=age;
		pos+=drift*sqrt(u)*(1.+.35*surge);
		pos.y+=plume*u;
		pos.z+=.12*sin(4.*u+phase);
		card.x=(bubble?.19:.085)*sin(8.*u+phase)*sqrt(u);
		float size=bubble?.064+.114*seed:.37+.36*u;
		card+=(UV-.5)*size*vec2(bubble?1.:1.27,1.)*(seat?.69:1.)*(1.+.45*surge);
		opacity*=smoothstep(0.,.15,u)*(1.-smoothstep(bubble?.83:.47,1.,u));
	}
	vec4 eye=MODELVIEW_MATRIX*vec4(pos,1.);
	eye.xy+=card;
	// Leave the actor's expression clear from both the door and side angles.
	vec4 head=MODELVIEW_MATRIX*vec4(0.,1.34,-.10,1.);
	face=eye.xy-head.xy*eye.z/min(-.01,head.z);
	opacity*=smoothstep(.25,.68,-eye.z);
	POSITION=PROJECTION_MATRIX*eye;
}

float fill(float d,float aa){
	return 1.-smoothstep(-aa,aa,d);
}

void fragment(){
	vec2 p=2.*UV-1.;
	float aa=clamp(fwidth(p.x)*.62,.008,.14);
	vec3 ink=vec3(.009,.033,.019);
	vec3 moss=vec3(.046,.29,.006);
	vec3 lime=vec3(.55,1.,.018);
	vec3 gold=vec3(1.27,1.38,.27);
	vec3 rgb;
	float alpha;
	if(UV2.x<.5){
		// Lobed puffs with a dark belly, a cel highlight and a softer halo.
		float roll=UV2.y*2.4+age*3.;
		float d=length(p)-.53;
		for(int i=0;i<5;i++){
			float a=roll+TAU*float(i)/5.;
			d=min(d,length(p-.43*vec2(cos(a),sin(a)))-.32-.06*sin(3.*a));
		}
		rgb=mix(ink,mix(moss,lime,smoothstep(-.54,.58,p.y-.25*p.x)),fill(d+.044,aa));
		rgb=mix(rgb,gold,.52*fill(abs(d+.111)-.034,aa)*smoothstep(.16,.43,p.y));
		alpha=(.32+.19*stink.z)*fill(d,aa)+.16*(1.-smoothstep(-.36,.16,d));
	}else if(UV2.x<1.5){
		rgb=mix(ink,mix(moss,lime,smoothstep(-.8,.44,p.x)),fill(abs(p.x)-.77,aa));
		rgb=mix(rgb,gold,.68*fill(abs(p.x-.42)-.117,aa));
		alpha=.83*fill(abs(p.x)-.92,aa);
	}else if(UV2.x<2.5){
		float r=length(p);
		rgb=mix(ink,lime,fill(r-.75,aa));
		rgb=mix(rgb,gold,fill(length(p-vec2(-.23,.35))-.17,aa));
		alpha=fill(r-.87,aa)*(.29+.65*smoothstep(.43,.58,r));
		alpha+=.70*fill(length(p-vec2(-.23,.35))-.17,aa);
	}else{
		// Dark bean body, oversize iridescent wings and two red compound eyes.
		vec2 wing=vec2(abs(p.x)-.44,p.y-.32-.14*age);
		float d=length(vec2(wing.x-.49*wing.y,wing.y*.81))-.30;
		float body=length(vec2(p.x,p.y*.86+.14))-.38;
		rgb=mix(ink,vec3(.68,1.12,1.22),fill(d+.079,aa));
		rgb=mix(rgb,vec3(.011,.004,.027),fill(body,aa));
		rgb=mix(rgb,vec3(1.,.078,.023),fill(length(vec2(abs(p.x)-.154,p.y+.11))-.119,aa));
		alpha=fill(min(d,body),aa);
	}
	ALBEDO=rgb;
	ALPHA=min(1.,alpha)*opacity*mix(1.,smoothstep(.22,.41,length(face)),stink.w);
}
"""
