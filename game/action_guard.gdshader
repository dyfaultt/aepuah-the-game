// The amber helper projects a shell. Its hex lines are screen-filtered
// so the mesh is still legible on a distant rival.
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, cull_back;
uniform float opacity=1.;
uniform float clock;
float cell(vec2 p){
	const vec2 step_size=vec2(1.7320508,1.);
	vec2 a=abs(mod(p,step_size)-step_size*.5);
	vec2 b=abs(mod(p-step_size*.5,step_size)-step_size*.5);
	vec2 d=(dot(a,a)<dot(b,b))?a:b;
	return max(dot(d,vec2(.8660254,.5)),d.y);
}
void fragment(){
	vec2 p=UV*vec2(15.58846,8.);
	float size=cell(p);
	float fresnel=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),2.0);
	float aa=clamp(fwidth(size),.012,.12);
	float glow=smoothstep(.477-aa,.477+aa,size);
	float scan=pow(max(0.,cos(UV.y*9.+clock*3.)),18.);
	vec3 c=mix(vec3(1.,.24,.015),vec3(1.,.83,.24),glow*.67+fresnel*.32);
	ALBEDO=c;
	EMISSION=c*(.16+glow*.64+fresnel);
	ALPHA=clamp(.052+.20*glow+.13*scan+.63*fresnel,0.,1.)*opacity;
}
