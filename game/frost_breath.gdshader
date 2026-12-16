shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float age;
varying float distance_along;

void vertex() {
	distance_along = VERTEX.y + .5;
}

void fragment() {
	float d = distance_along;
	float theta = UV.x * 6.2831853;
	float spiral = theta * 5.0 - d * 8.0 + age * 2.8;
	float strand = pow(.5 + .5 * cos(spiral), 14.0);
	float mist = sin(18.0 * d - age * 13.0 + .67 * cos(spiral));
	float wave = pow(.5 + .5 * mist, 11.0);
	float spark = max(strand, wave);
	ALBEDO = mix(vec3(.17, .71, 1.), vec3(1.3, 1.8, 2.), spark);
	ALPHA = (.19 + .58 * spark) * (1.0 - smoothstep(.42, 1., d))
		* smoothstep(.0, .21, age) * (1.0 - smoothstep(.48, 1., age));
}
