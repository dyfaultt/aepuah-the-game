// Open-centred transfer gates, the Night Shift dial and the hard stop glyph.
// Everything is in metres in the world. Occluders and targets still win depth.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
instance uniform vec4 phase; // local seconds, style, opacity, spin direction
const vec3 INK = vec3(.008,.003,.053);
const vec3 CYAN = vec3(.005,1.41,2.82);
const vec3 GOLD = vec3(3.14,.39,.012);
const vec3 UVIOLET = vec3(.36,.045,2.42);
const vec3 ICE = vec3(1.86,1.91,2.14);

float line(float d, float width, float aa) {
	return 1. - smoothstep(width-aa, width+aa, abs(d));
}

float tick(float angle, float count, float coverage, float aa) {
	return line(fract(angle * count)-.5, .5 * coverage, min(.14, aa * count * .21));
}

// A clocked stream of individual 0, 1, / and > glyphs. Smooth edges are
// especially useful as the two gates recede along the same sight line.
float glyph(vec2 p, float which, float aa) {
	vec2 q = abs(p);
	float zero = abs(max(q.x-.245, q.y-.31));
	float one = min(q.x, max(q.x-.16, abs(p.y+.25)+.02));
	float slash = abs(p.x-.51*p.y);
	float arrow = abs(p.x-.15+.87*q.y);
	float d = which < 1. ? zero : which < 2. ? one : which < 3. ? slash : arrow;
	return line(d,.061,aa) * line(p.y,.387,aa);
}

void fragment() {
	vec2 p = (UV-.5)*2.;
	float t = phase.x;
	float style = phase.y;
	float r = length(p);
	float aa = clamp(fwidth(r)*.67,.0017,.036);
	bool shift = abs(style-2.) < .4;
	bool stop = abs(style-3.) < .4;
	float angle = atan(p.y, p.x+.00001)/TAU + .5;
	float a = angle * phase.w;
	float beat = .5 + .5*sin(t*12.);
	float sweep = pow(max(0.,cos(TAU*(a*3.-t*.89))),8.);
	vec3 hue = style < .5 || style > 3.5 ? GOLD : CYAN;
	if (shift) {
		float spectral = .5+.5*cos(TAU*(angle*2.+t*.36));
		hue = mix(UVIOLET, CYAN, smoothstep(.39,.95,spectral));
		hue = mix(hue,GOLD,smoothstep(.955,1.,spectral));
	}
	if (stop) hue = mix(CYAN,vec3(2.53,.031,.47),smoothstep(.36,.54,p.x+.52));
	float belt = r-.656;
	float base = line(belt,.053,aa);
	float mask = tick(a-t*.17, 9., .89, aa);
	float strip = line(belt,.032,aa)*mask;
	float rim = line(r-.583,.0045,aa) + line(r-.713,.005,aa);
	float shutter = tick(a+t*.27,16.,.72,aa);
	float notches = tick(a+t*.27,96.,.44,aa);
	float vernier = line(r-.545,.017+.018*shutter,aa)*notches;
	float x = fract((a+t*.086)*52.);
	float code = floor(fract(floor((a+t*.086)*52.)*.619 + floor(t*7.)*.258)*4.);
	float text = glyph(vec2(x-.5,(r-.784)*10.6),code,min(.12,aa*10.));
	float bracket = line(r-.856,.006,aa)*tick(a+t*.129, 6., .58,aa);
	vec2 q = vec2((fract((a-t*.248)*6.)-.5)*.887,r-.853);
	float diamond = line(abs(q.x)+abs(q.y),.062,aa);
	float pip = line(abs(q.x)+abs(q.y),.027,aa);
	float streak = line(r-.437-.128*beat,.009,aa)*tick(a-t*.35,5.,.22,aa);
	float shine = rim + strip*(.64+.42*sweep) + text + vernier + bracket + diamond + streak;
	float soft = exp(-abs(belt)*13.)*(.49+.23*beat+.25*sweep);
	vec3 color = mix(INK, hue, clamp(.73*shine + .27*sweep + .30*soft,0.,1.));
	color += hue*(soft*.60 + .68*diamond);
	color = mix(color, ICE, clamp(pip + rim*.78 + strip*sweep + text*.73,0.,1.));
	float edge = line(abs(belt)-.047,.007,aa);
	color = mix(color, INK, .73 * edge);
	float alpha = max(base*.93, max(soft,shine));
	if (stop) {
		// Two beveled cuts meet on contact, then peel apart.
		vec2 d = abs(vec2(p.x+p.y,p.x-p.y))*.707;
		float edge = min(d.x,d.y);
		float ends = line(max(d.x,d.y),.55,aa);
		float crossbar = line(edge,.046,aa)*ends;
		shine = line(edge,.012,aa)*ends;
		color = mix(color, mix(hue, ICE, shine), crossbar);
		alpha = max(alpha, crossbar);
	}
	ALBEDO = color;
	ALPHA = clamp(alpha,0.,1.)*phase.z*smoothstep(.5,1.14,-VERTEX.z);
}
