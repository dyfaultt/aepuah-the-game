shader_type spatial;
render_mode cull_disabled;

// Each double owns this material, never recolor the shared roster meshes.
uniform vec4 jersey;
uniform float decay = 0.0;
instance uniform bool face = false;
varying vec3 local_pos;

void vertex() {
	if (jersey.w > 0.0) {
		if (UV.x > 0.0) COLOR.rgb = jersey.rgb * UV.x;
		if (UV.y > 0.0 && (int(jersey.w) & int(UV.y)) == 0) VERTEX = vec3(0.0);
	}
	local_pos = VERTEX;
}

void fragment() {
	if (decay > 0.0) {
		vec3 cell = floor(local_pos * 36.0);
		float dust = fract(sin(dot(cell, vec3(127.1, 311.7, 74.7))) * 43758.5453);
		if (dust < decay) discard;
	}
	if (!FRONT_FACING) NORMAL = -NORMAL;
	float edge = pow(1.0 - clamp(dot(VIEW,NORMAL),0.0,1.0), 3.2);
	float value = dot(COLOR.rgb, vec3(0.25,0.6,0.15));
	ALBEDO = COLOR.rgb * vec3(0.066,0.032,0.12) + vec3(0.006,0.002,0.018);
	EMISSION = vec3(0.19,0.012,0.34) * (edge + 0.40*value);
	ROUGHNESS = 0.68;
	// Eye sockets occupy the same local coordinates on all four lead rigs.
	vec3 eye = vec3(abs(local_pos.x),local_pos.yz) - vec3(0.056,0.155,-0.135);
	if (face && length(eye / vec3(0.031,0.014,0.016)) < 1.0) {
		EMISSION = vec3(3.2,0.022,0.115);
	}
}
