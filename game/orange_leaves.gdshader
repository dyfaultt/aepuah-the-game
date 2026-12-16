shader_type spatial;
render_mode cull_disabled;
uniform sampler2D sprays : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D petals : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 swing_clearance = vec4(0.);
varying vec3 pigment;
varying vec3 world;
varying float edge;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	pigment=pow(max(COLOR.rgb,vec3(.0001)),vec3(2.2));
	edge=VERTEX.y;
	vec2 angle=world.xz*vec2(.33,.48);
	float wind=sin(TIME*1.81+angle.x+angle.y)+.66*sin(angle.y*1.56+TIME*1.12);
	VERTEX.x+=wind*.022*smoothstep(.2,1.6,world.y);
}
void fragment(){
	bool bloom=pigment.r>pigment.g&&pigment.b>pigment.g;
	vec4 leaf=bloom?texture(petals,UV):texture(sprays,UV);
	ALPHA=leaf.a;
	// Clip only the leaves directly between the chase camera and Dylan.
	if(swing_clearance.w>0.){
		vec3 axis=swing_clearance.xyz-CAMERA_POSITION_WORLD;
		vec3 delta=world-CAMERA_POSITION_WORLD;
		float u=clamp(dot(delta,axis)/max(dot(axis,axis),.01),0.,1.);
		float gap=length(delta-axis*u);
		float width=mix(.62,1.27,u)*swing_clearance.w;
		ALPHA*=smoothstep(width*.78,width+.20,gap);
	}
	ALPHA_SCISSOR_THRESHOLD=.392;
	float crest=smoothstep(-.48,.52,edge);
	float rim=pow(1.-abs(dot(NORMAL,VIEW)),3.);
	vec3 tint=mix(vec3(.42,.56,.71),vec3(1.52,1.33,1.06),crest);
	vec3 needles=pigment*leaf.rgb*tint*1.37;
	if(bloom){
		float petal=smoothstep(.67,1.,leaf.g);
		needles*=mix(vec3(.91,.71,1.08),vec3(1.61,1.35,1.19),petal);
	}
	ALBEDO=needles;
	EMISSION=needles*(.128+.17*rim);
	ROUGHNESS=.94;
	SPECULAR=.15;
}

