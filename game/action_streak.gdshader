// Transient three-dimensional trails with a brighter core and a tinted edge.
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, depth_draw_never, shadows_disabled;
uniform float clock;
varying flat float age;
varying flat vec3 tint;
varying flat float strength;
void vertex(){
	age=clamp((clock-INSTANCE_CUSTOM.w)/max(.001,MODEL_MATRIX[1].y),0.,1.);
	vec3 a=(VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.)).xyz;
	vec3 b=(VIEW_MATRIX*vec4(INSTANCE_CUSTOM.xyz,1.)).xyz;
	vec2 axis=b.xy-a.xy;
	vec2 side=vec2(axis.y,-axis.x)/max(.01,length(axis));
	vec3 p=mix(a,b,UV.x);
	p.xy+=side*VERTEX.y*(1.-age)*MODEL_MATRIX[0].x;
	p.xy+=axis*sign(VERTEX.x)*.18;
	VERTEX=p;
	tint=COLOR.rgb;
	strength=COLOR.a;
}
void fragment(){
	float d=abs(UV.y*2.-1.);
	vec3 c=mix(vec3(1.,.97,.92),tint,smoothstep(.02,.48,d));
	ALBEDO=c;
	EMISSION=c*.92;
	ALPHA=(1.-smoothstep(.53,1.,d))*(1.-age*age)*strength;
}
