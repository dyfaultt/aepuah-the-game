shader_type spatial;
render_mode unshaded, shadows_disabled, cull_back, depth_draw_never;
uniform vec3 tint : source_color;
uniform float progress;
uniform float level;
uniform bool arrival;
varying float stripe;
varying float height;

float phase(float row) { return fract(sin(row * 53.413) * 137.72); }
void vertex() {
	float h = (MODEL_MATRIX * vec4(VERTEX, 1.)).y - level;
	float row = floor(h * 17.);
	stripe = phase(row);
	height = h;
	float offset = (stripe - .5) * progress * 1.72;
	vec3 stretch = vec3(offset, -h * progress * progress * .79, 0.);
	if (arrival) stretch.y *= .33;
	VERTEX += inverse(mat3(MODELVIEW_MATRIX)) * stretch;
}
void fragment() {
	float row = floor(height * 49.);
	float band = phase(row);
	if (band < progress * .97) discard;
	float edge = pow(1. - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.);
	vec3 color = mix(tint, vec3(1.35), .46 * edge + .27 * step(.76, band));
	ALBEDO = color * (1.1 + .63 * stripe);
	ALPHA = (arrival ? .85 : .49 + .31 * edge) * (1. - progress);
}
