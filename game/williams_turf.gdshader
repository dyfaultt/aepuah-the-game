shader_type spatial;
render_mode cull_disabled, vertex_lighting;
varying vec3 tint;
void vertex(){
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float a=.5+.5*sin(2.86*at.x+1.59*at.z+sin(at.z*3.24));
	float b=.5+.5*cos(1.088*at.z-1.74*at.x);
	float f=.26*a+.18*b+.56*UV.x;
	float sway=sin(at.z*1.47+at.x*.64+TIME*1.29);
	VERTEX.x+=UV.y*(sway*.016+.016);
	float range=1.-smoothstep(18.,35.,distance(CAMERA_POSITION_WORLD,at));
	VERTEX.y=mix(-.08,VERTEX.y,range);
	vec3 base=mix(vec3(.032,.087,.004),vec3(.146,.245,.012),f);
	vec3 tip=mix(vec3(.144,.274,.012),vec3(.757,.798,.082),f);
	tint=mix(base,tip,UV.y);
}
void fragment(){
	ALBEDO=tint;
	EMISSION=tint*.115;
	ROUGHNESS=.96;
	SPECULAR=.12;
}
