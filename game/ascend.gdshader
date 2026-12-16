shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_back;
uniform float progress;
void fragment(){
	float y=1.-UV.y;
	float arc=abs(dot(normalize(NORMAL),normalize(VIEW)));
	float strand=pow(.5+.5*cos(UV.x*50.26548+5.*y-9.*progress),12.);
	float beam=smoothstep(.05,.23,progress)*smoothstep(.02,.16,y+.16)*(1.-smoothstep(.18,.54,progress));
	float arrival=smoothstep(.0,.06,y-1.+progress*6.);
	float spiral=pow(.5+.5*cos(UV.x*12.56637-11.*y+12.*progress),16.)*(1.-smoothstep(.0,.26,y));
	vec3 color=mix(vec3(1.,.48,.055),vec3(1.,.98,.7),strand*.81+arc*.18);
	ALBEDO=color;
	EMISSION=color*1.65;
	ALPHA=arrival*(beam*(arc*.22+strand*.35)+spiral*.62)*(1.-smoothstep(.47,.96,progress));
}
