// A weaving gate, an intake helix or a tight magnetic tether.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
instance uniform vec4 phase; // seconds, style, opacity, gate separation
varying flat float lane;

void vertex() {
	float t = phase.x;
	float u = UV.x;
	float i = UV2.x;
	lane = i;
	float side = UV.y;
	if (phase.y > 2.5) {
		float angle = 1.57*i + u*6.2 + t*8.;
		vec2 radial = vec2(cos(angle),sin(angle));
		float width = (.025 + .055*u) * side;
		float cable = .041 + .15*smoothstep(.2,1.,u);
		VERTEX = vec3(radial*(cable+width),-u*phase.w);
	} else if (phase.y > 1.5) {
		float angle = t * 6.6 + i * PI * .5 - (1.-u) * 2.8;
		vec3 radial = vec3(cos(angle),0.,sin(angle));
		float width = .019 + .077 * u;
		VERTEX = radial * (.64 + .68*(1.-u) + .24*sin(phase.w*PI));
		VERTEX.y = .11 + 1.66*phase.w*u + .15*sin(angle*2.)*u;
		VERTEX += normalize(vec3(0.,1.,0.) + radial*.44) * width * side;
	} else {
		float angle = 1.57*i + (u-.5)*5.4 + t*6.;
		vec2 radial = vec2(cos(angle),sin(angle));
		float width = (.093 + .063 * sin(u*PI)) * side;
		float amplitude = .91 - sin(PI*u) * .36;
		VERTEX = vec3(radial*(amplitude+width), -u*phase.w);
	}
}

void fragment() {
	float t = phase.x;
	float u = UV.x;
	float d = abs(UV.y);
	bool orbit = phase.y > 1.5 && phase.y < 2.5;
	float index = orbit ? step(1.5,lane) : min(phase.y,1.);
	vec3 pigment = mix(vec3(2.35,.31,.014),vec3(.02,1.34,2.47),index);
	float chunk = fract(u*(orbit ? 9. : 24.) - t*8. + lane*.36);
	float dash = smoothstep(.09,.21,chunk) * (1. - smoothstep(.79,.94,chunk));
	float edge = smoothstep(.52,.67,d)*(1.-smoothstep(.69,.83,d));
	float center = 1.-smoothstep(.052,.24,d);
	float light = center + edge*dash;
	float bloom = .37*exp(-d*3.);
	float ramp = orbit ? smoothstep(.0,.87,u) : smoothstep(.0,.16,u) * (1.-smoothstep(.8,1.,u));
	float rush = pow(max(0.,cos(u*11.-t*25.+lane*1.88)),6.);
	if (orbit) pigment = mix(vec3(.49,.051,2.2),pigment,smoothstep(.08,.93,u));
	ALBEDO = mix(pigment,vec3(1.81,2.,2.33),center*(.52+.48*rush));
	ALPHA = min(1.,light*(.52+.48*rush)+bloom)*ramp*phase.z*smoothstep(.67,1.65,-VERTEX.z);
}
