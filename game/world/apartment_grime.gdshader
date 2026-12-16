shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// One inexpensive batch for both horizontal and vertical weathering in 201.
// Marks are seeded per surface. Wicking, rings and small splatter share a
// reusable noise texture with the rest of town.
uniform sampler2D patina : filter_linear_mipmap,repeat_enable;
varying flat vec3 mud;
varying flat vec3 params;

void vertex() {
	mud=pow(COLOR.rgb,vec3(2.2));
	params=INSTANCE_CUSTOM.xyz;
}
void fragment() {
	vec2 shift=vec2(params.x,fract(params.x*8.71));
	vec2 d=UV-.5;
	vec3 loose=texture(patina,shift+UV*.81).rgb-.5;
	vec3 fine=texture(patina,shift+UV*2.88).rgb-.5;
	float r=length(d+loose.xy*.144);
	float marbling=(.53*loose.x+.45*loose.y+.31*fine.y+.38*fine.z);
	float mask=1.-smoothstep(.181,.484,r);
	float ring=1.-smoothstep(.016,.061,abs(r-.293+loose.z*.064));
	float drag=texture(patina,shift+UV*vec2(1.64,.182)).x;
	float stain=mask*(.617+marbling*2.44)+ring*.238;
	if(params.z>.5) {
		stain+=mask*(drag-.48)*1.69;
		stain*=1.-smoothstep(.37,.499,max(abs(d.x),abs(d.y)));
	}
	if(params.z<-.5) { stain=.968*(1.-smoothstep(.014,.497,length(d))); }
	ALBEDO=mud*(.855+fine.y*.82);
	ROUGHNESS=.7+loose.z*.49;
	ALPHA=clamp(stain,.0,.976)*params.y;
}
