shader_type spatial;
render_mode cull_disabled;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 drift=texture(patina,w.xz*.004).xy;
	float scrub=texture(patina,w.xz*.013+drift*.07).r;
	float scatter=texture(patina,w.xz*.058).y;
	vec3 c=pow(COLOR.rgb,vec3(2.2));
	c*=.79+.26*scrub+.145*scatter;
	c=mix(c,c*vec3(.55,.72,.51),smoothstep(.53,.68,scrub+.08*scatter)*.91);
	ALBEDO=c;
	NORMAL=faceforward(NORMAL,-VIEW,NORMAL);
	ROUGHNESS=1.;
	EMISSION=c*.12;
}
