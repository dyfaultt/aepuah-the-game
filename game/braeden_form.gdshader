shader_type spatial;
render_mode cull_disabled;

uniform float scatter : hint_range(0.0, 1.0) = 0.0;
uniform vec3 wake = vec3(0.0);
uniform vec3 world_wake = vec3(0.0);
uniform float fury : hint_range(0.0, 1.0) = 0.0;
varying float part;
varying float seed;

void vertex() {
	part = UV.y;
	seed = INSTANCE_CUSTOM.r;
	float age = TIME * (7.0 + seed * 5.0) + seed * 97.0;
	if (part > 1.5) {
		float side = sign(VERTEX.x);
		float beat = side * (0.30 + 0.82 * sin(TIME * 125.0 + seed * 51.0));
		mat2 flap = mat2(vec2(cos(beat), sin(beat)), vec2(-sin(beat), cos(beat)));
		VERTEX.xy = vec2(side * 0.006, 0.005) + flap * (VERTEX.xy - vec2(side * 0.006, 0.005));
		NORMAL.xy = flap * NORMAL.xy;
	}
	vec3 flight = vec3(sin(age), cos(age * 1.31 + seed), cos(age * 0.89));
	VERTEX += flight * (0.003 + INSTANCE_CUSTOM.g * 0.006 + scatter * 0.16);
	VERTEX += wake * (0.15 + INSTANCE_CUSTOM.b * 0.85);
	// A dodge sheds insects opposite actual travel, independent of each
	// insect's heading or its source limb's current rotation.
	if (dot(world_wake, world_wake) > 0.0001) {
		VERTEX += inverse(mat3(MODEL_MATRIX)) * world_wake * (0.15 + INSTANCE_CUSTOM.b * 0.85);
	}
}

void fragment() {
	float rim = pow(1.0 - max(0.0, dot(normalize(NORMAL), normalize(VIEW))), 2.0);
	if (part > 1.5) {
		ALBEDO = mix(vec3(0.012, 0.017, 0.014), vec3(0.033, 0.045, 0.032), seed);
		METALLIC = 0.02;
		ROUGHNESS = 0.86;
		SPECULAR = 0.08;
		EMISSION = vec3(0.022, 0.042, 0.006) * rim * fury;
	} else if (part > 0.5) {
		ALBEDO = vec3(0.075, 0.014, 0.006);
		EMISSION = seed > 0.94 ? vec3(0.16, 0.24, 0.008) * (0.3 + fury) : vec3(0.012, 0.002, 0.0);
		ROUGHNESS = 0.68;
	} else {
		ALBEDO = mix(vec3(0.006, 0.009, 0.010), vec3(0.017, 0.028, 0.021), seed);
		METALLIC = 0.12;
		ROUGHNESS = 0.72;
		SPECULAR = 0.12;
		EMISSION = vec3(0.008, 0.016, 0.003) * rim * (0.4 + fury);
	}
}
