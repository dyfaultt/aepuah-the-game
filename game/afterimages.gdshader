shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never;
uniform vec4 tint : source_color;
uniform float clock;
uniform float lifetime;
varying flat float age;
varying flat float airborne;

void vertex() {
	age = clamp((clock - INSTANCE_CUSTOM.x) / lifetime, 0., 1.);
	airborne = INSTANCE_CUSTOM.y;
	// Collapse retired slots and any hidden accessories before rasterization.
	if (age >= 1. || INSTANCE_CUSTOM.z < .5) VERTEX = vec3(0.);
}

void fragment() {
	float edge = 1. - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float rim = smoothstep(.38, .92, edge);
	// Halftone fill breaks up first, leaving a bright graphic contour.
	vec2 grid = mat2(vec2(.8,.6),vec2(-.6,.8)) * FRAGCOORD.xy / 5.7;
	float stipple = 1. - smoothstep(.19,.31,length(fract(grid)-.5) + age*.12);
	float fade = (1. - smoothstep(.04,1.,age)) * smoothstep(.0,.11,age);
	vec3 pigment = mix(tint.rgb, vec3(.19,.065,.48), age*.54);
	vec3 light = mix(vec3(1.,.94,.80), vec3(.6,.94,1.), min(airborne,1.));
	// The gainer leaves a short run of two-color prints around the turn.
	if (airborne > 1.5) {
		pigment = mix(vec3(1.,.035,.13),vec3(.01,.66,1.),smoothstep(.21,.55,age));
		light = mix(vec3(1.,.86,.21),vec3(.28,1.,1.),smoothstep(.21,.55,age));
		fade *= 1. - smoothstep(.48,.84,age);
	}
	vec3 ink = mix(pigment*.83, light, .12*stipple + .61*rim);
	ALBEDO = ink;
	EMISSION = ink * (.19 + .53*rim);
	ALPHA = fade * (.105 + .13*stipple + .43*rim);
}
