shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform float phase;

// Six rounded strands around the open center. The small orbiting accents
// follow match time, so pausing the game also freezes the sigil.
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float aa = max(fwidth(r), 0.012);
	float strand = 1.0;
	for (int i = 0; i < 6; i++) {
		float a = float(i) * PI / 3.0 + phase;
		vec2 spoke = vec2(cos(a), sin(a));
		vec2 q = vec2(dot(p, spoke), dot(p, vec2(-spoke.y, spoke.x)));
		q.x -= 0.298;
		q.y -= clamp(q.y, -0.02, 0.186);
		strand = min(strand, abs(length(q) - 0.168));
	}
	float ink = 1.0 - smoothstep(0.037 - aa, 0.037 + aa, strand);
	float disk = 1.0 - smoothstep(0.54 - aa, 0.54 + aa, r);
	float arc = smoothstep(-0.46, 0.15, cos(3.0 * atan(p.y, p.x + 0.00001) - 9.0 * phase));
	float orbit = 1.0 - smoothstep(0.016 - aa, 0.016 + aa, abs(r - 0.614));
	float halo = 1.0 - smoothstep(0.52, 1.0, r);
	vec3 aqua = vec3(0.01, 1.34, 1.52);
	vec3 color = mix(vec3(0.0, 0.94, 1.24), vec3(0.008, 0.056, 0.135), disk);
	color += ink * vec3(1.36, 2.08, 1.87) + aqua * orbit * arc;
	ALBEDO = color;
	ALPHA = max(disk, max(orbit * arc, halo * halo * 0.61));
}
