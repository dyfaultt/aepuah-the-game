shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled, shadows_disabled;
uniform float lift_time;
uniform float height;
uniform float surface;
varying vec3 tint;
varying float intensity;
varying float ember;

void vertex(){
	vec4 r=INSTANCE_CUSTOM;
	float t=lift_time;
	float phase=r.x*6.283185;
	ember=step(.78,r.w);
	float f=fract(t*(.19+r.y*.17)+r.z);
	vec3 p;
	float size;
	if(ember<.5){
		float radius=.48+4.9*r.y*r.y;
		float angle=phase+t*.25;
		float h=fract(r.z+t*.056-height*.047);
		p=vec3(cos(angle)*radius+.09*sin(t*3.+r.w*51.),h*16.-3.6,sin(angle)*radius+.13*cos(r.z*97.+t));
		size=.011+.027*r.w;
		tint=mix(vec3(.27,.78,1.),vec3(.98,.99,.84),r.x);
		intensity=(1.-surface)*(.25+.72*abs(sin(t*1.8+phase)))*(1.-smoothstep(1.4,4.3,radius));
	}else{
		float radius=1.55+(r.y+.28)*f*1.96;
		float h=(.23+3.95*r.y)*f-1.5*f*f;
		p=vec3(cos(phase)*radius,h+.08,sin(phase)*radius);
		size=.009+.017*r.z;
		tint=vec3(1.,.37+.5*r.z,.07)*3.;
		intensity=(1.-f)*smoothstep(.015,.14,f)*smoothstep(.6,1.9,t)*(1.-.35*surface);
	}
	vec4 v=VIEW_MATRIX*MODEL_MATRIX*vec4(p,1.);
	intensity*=smoothstep(.52,1.45,-v.z)*(1.-smoothstep(7.83,8.29,lift_time));
	v.xy+=VERTEX.xy*size*vec2(1.,1.+2.8*ember);
	POSITION=PROJECTION_MATRIX*v;
}

void fragment(){
	float r=length(UV*2.-1.);
	ALBEDO=tint;
	ALPHA=intensity*(1.-smoothstep(.14,1.,r));
}
