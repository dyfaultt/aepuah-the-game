shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_prepass_alpha;
uniform float opacity = 1.;
uniform float clock;
instance uniform vec4 meter = vec4(0.);
instance uniform vec3 motion = vec3(0.);
varying vec2 local;

void vertex() {
	local = VERTEX.xy;
	if (UV.x < 0.) {
		float twist = motion.y;
		VERTEX.xy = mat2(vec2(cos(twist), sin(twist)), vec2(-sin(twist), cos(twist))) * VERTEX.xy;
		float tilt = .33 * sin(motion.x * 2.3);
		VERTEX.xz = mat2(vec2(cos(tilt), sin(tilt)), vec2(-sin(tilt), cos(tilt))) * VERTEX.xz;
		VERTEX *= (.7 + opacity * .3) * (1. + .12 * motion.z);
	} else {
		VERTEX.xy += (UV - .5) * vec2(.74, .091) * (meter.w - 1.);
		if (meter.w < .01) VERTEX = vec3(0.);
	}
}

void fragment() {
	vec3 c = COLOR.rgb;
	if (UV.x < 0.) {
		float beam = abs(fract((local.x + local.y * .73) * .47 - (motion.x + clock) * .63) - .5);
		float glint = 1. - smoothstep(.005, .066, beam);
		c *= 1.02 + local.y * .65 + glint * .51 + motion.z * .45;
		c += vec3(.19, .23, .35) * glint * max(c.r, c.b);
		c = mix(c, vec3(1.6, .39, .35), .65 * meter.z);
	} else {
		float x = (UV.x - .036 * UV.y) / .964;
		if (x < 0. || x > 1.) discard;
		float u = (x - .022) / .956;
		vec3 fill = mix(COLOR.rgb * 1.28, vec3(1.45, .17, .09), meter.z);
		c = vec3(.008, .009, .037);
		if (abs(UV.y - .5) < .30 && u >= 0. && u <= 1. && fract(u * 5.) > .067) {
			c = u < meter.x ? fill : u < meter.y ? vec3(1.27,.48,.05) : vec3(.058,.068,.135);
			c += vec3(.19) * step(.62, UV.y);
		}
	}
	ALBEDO = c;
	ALPHA = opacity;
}
