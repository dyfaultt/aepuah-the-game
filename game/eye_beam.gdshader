shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
uniform float opacity=1.;
void vertex(){
	// Face the beam toward the camera while keeping both endpoints pinned.
	vec3 axis=normalize(MODEL_MATRIX[2].xyz);
	vec3 side=cross(axis,normalize(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz));
	float width=.102*mix(.4,1.,opacity);
	VERTEX=vec3(0.,0.,.5-UV.y);
	VERTEX+=transpose(mat3(MODEL_MATRIX))*side*width*(UV.x*2.-1.)/max(.01,length(side));
}
void fragment(){
	float x=abs(UV.x*2.-1.);
	float core=1.-smoothstep(.08,.19,x);
	float flare=1.-smoothstep(.18,1.,x);
	ALBEDO=mix(vec3(1.35,.018,.054),vec3(1.8,.88,.54),core);
	ALPHA=opacity*(core+.53*flare*flare);
}
