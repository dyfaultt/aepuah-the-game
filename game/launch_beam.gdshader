shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_add, fog_disabled, shadows_disabled;
// A finite shaft of dusty light. The depth buffer occludes the shaft at the
// live character and machinery. Looking into the aperture increases scatter.
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 deck;
uniform float lift_time;
uniform float opening;

void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}

void fragment(){
	vec4 limit=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,textureLod(scene_depth,SCREEN_UV,0.).x,1.);
	vec3 eye=CAMERA_POSITION_WORLD-deck;
	vec3 ray=mat3(INV_VIEW_MATRIX)*normalize(limit.xyz);
	float d=min(length(limit.xyz)/max(abs(limit.w),.0001),38.);
	float bottom=-.08;
	float top=max(.65,opening);
	float rise=(ray.y<0.?-1.:1.)*max(.00002,abs(ray.y));
	vec2 stops=vec2(bottom-eye.y,top-eye.y)/rise;
	float a=max(0.,min(stops.x,stops.y));
	float b=min(d,max(stops.x,stops.y));
	float step_size=max(b-a,0.)/28.;
	float jitter=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))));
	float path=a+step_size*jitter;
	float fog=0.;
	float narrow=0.;
	for(int i=0;i<28;i++){
		vec3 p=eye+ray*path;
		vec2 tube=p.xz-.021*p.y*vec2(1.,-.28);
		float cone=1.-clamp(p.y/top,0.,1.);
		float r=length(tube);
		float x=r/(.69+1.48*cone+.93*smoothstep(5.73,6.7,lift_time));
		float band=sin(tube.x*4.6+tube.y*2.+lift_time*.82+.58*p.y);
		float slit=sin(tube.x*11.2-tube.y*4.6+lift_time*.42+.34*p.y);
		float dust=max(.0,.52+.38*band+.29*slit);
		float height=smoothstep(-.08,.6,p.y);
		fog+=(1.-smoothstep(.47,1.14,x))*dust*height;
		narrow+=(1.-smoothstep(.45,.76,x))*(.45+slit*.28)*height;
		path+=step_size;
	}
	float scatter=.03+.23*pow(max(0.,ray.y),3.);
	ALBEDO=vec3(.18,.66,1.)*fog*step_size*scatter+vec3(.92,.91,.78)*narrow*step_size*scatter*.51;
	ALPHA=1.;
}
