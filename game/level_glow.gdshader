shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform float progress;
void fragment(){
	float rim=1.-max(dot(normalize(NORMAL),normalize(VIEW)),0.);
	float power=smoothstep(.06,.18,progress)*(1.-smoothstep(.28,1.,progress));
	ALBEDO=vec3(1.,.59,.12);
	EMISSION=vec3(1.,.73,.17)*(.36+rim);
	ALPHA=power*(.21+rim*.74);
}
