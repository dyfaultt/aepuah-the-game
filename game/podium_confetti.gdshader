shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float clock=0.;
void vertex(){
	vec4 p=INSTANCE_CUSTOM;
	float fall=fract(clock*(.144+.105*p.y)+p.z);
	float t=clock*(4.43+7.*p.x)+34.*p.z;
	float flutter=.30*sin(t*.63)+.49*sin(p.y*15.+clock*1.4);
	vec3 center=vec3((p.x-.5)*16.+flutter,6.18-fall*6.55,-3.86+4.65*p.w);
	vec2 s=VERTEX.xy*vec2(.041,.104)*(.74+.54*p.z);
	float edge=cos(t*1.73);
	VERTEX=center+vec3(s.x*cos(t)*edge-s.y*sin(t),s.x*sin(t)*edge+s.y*cos(t),s.x*sin(t*1.73));
	COLOR.rgb*=.53+.66*abs(edge);
}
void fragment(){
	ALBEDO=COLOR.rgb;
	EMISSION=COLOR.rgb*.41;
}
