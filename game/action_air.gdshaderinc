// Heights relative to the projected floor decal. The last component fades
// in across the first 30 cm of a jump. All strips share one draw call.
uniform vec4 air = vec4(0.0);

vec3 bracket(vec2 uv, float layer, float x, float z) {
	float side_sign = layer < 3.5 ? -1.0 : 1.0;
	float h = mix(max(0.025, air.x), air.y, uv.y);
	return vec3(side_sign * (x - uv.x * 0.21), h, z);
}

// A thin edge at contact height and short dashed risers at the corners.
// Antialias the edge in screen space so narrow lanes remain visible at range.
vec4 air_mark(vec2 uv, float layer, float gap, vec3 tint_color) {
	vec3 paper = vec3(1.0,0.97,0.85);
	float aa = clamp(fwidth(gap),0.008,0.064);
	vec3 ink=vec3(.017,.008,.046);
	vec3 color = mix(tint_color,paper,0.21);
	float opacity;
	if (layer>2.5) {
		float span = air.y-max(0.025,air.x);
		float end = (1.0-smoothstep(0.051,0.082,span*min(uv.y,1.0-uv.y)));
		float dash = 1.0-smoothstep(0.18,0.23,abs(fract(span*uv.y*3.25)-0.5));
		opacity = max(end*.92, dash*.95*(1.0-smoothstep(.38,.55,uv.x)));
		color = mix(ink,color,smoothstep(.08,.20,uv.x));
	} else {
		float trim = 1.-smoothstep(.035-aa*.4,.035+aa,gap);
		float shadow = 1.-smoothstep(.089,.089+aa,gap);
		color = mix(ink,color,trim);
		opacity = .78*shadow + .22*trim;
	}
	return vec4(color,opacity*air.w);
}

// Keep the map projection visible but subdued when the target would have
// to leave the floor to reach the attack.
float ground_opacity() {
	return 1.0 - air.w * (0.18 + 0.58 * smoothstep(-0.12,0.04,air.x));
}
