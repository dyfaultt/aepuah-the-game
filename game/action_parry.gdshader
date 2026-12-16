// A single camera-facing badge draws three inked stars on an elliptical orbit.
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, depth_draw_never, shadows_disabled;
uniform float age;
void vertex(){
	vec3 p=(VIEW_MATRIX*MODEL_MATRIX)[3].xyz;
	p.xy+=VERTEX.xy*(1.+.26*(1.-smoothstep(0.,.18,age)));
	VERTEX=p;
}
void fragment(){
	vec2 p=(UV-.5)*vec2(2.38,1.);
	float d=length(p/vec2(.78,.177));
	float a=1.-smoothstep(.047,.136,abs(d-1.));
	vec3 col=vec3(1.,.60,.055);
	for (int i=0;i<3;i++){
		float f=float(i)*TAU/3.+age*9.1;
		vec2 uv=p-vec2(.78*cos(f),.177*sin(f));
		float k=atan(uv.y,uv.x)+.22*sin(2.*f);
		float v=length(uv)/(.155+.011*sin(f));
		vec2 r=vec2(cos(k),sin(k))*v;
		float star=-1.;
		for (int j=0;j<5;j++) {
			float j1=float(j)*TAU/5.;
			vec2 n=vec2(sin(j1),-cos(j1));
			vec2 b=vec2(n.y,-n.x);
			star=max(star,min(dot(n,r),1.-dot(n,r)-abs(dot(b,r))*2.7));
		}
		// A filled center ties the five points into one silhouette.
		star=max(star,.52-v);
		float edge=smoothstep(-.26,-.11,star);
		vec3 ink=vec3(.023,.008,.047);
		vec3 gold=mix(vec3(1.,.42,.015),vec3(1.,1.,.16),1.-smoothstep(-.43,.55,r.y));
		col=mix(col,mix(ink,gold,smoothstep(-.09,-.02,star)),edge);
		a=max(a,edge);
	}
	ALBEDO=col;
	EMISSION=col*.53;
	ALPHA=a*(1.-smoothstep(.88,1.,age));
}
