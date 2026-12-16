shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Each rigid joint shares one draw. UV.x is the start of a panel's flight,
// UV.y is the radial direction it arrives from. The fighter supplies the clock.
instance uniform vec4 charge = vec4(0.); // assembly, age, salvo pulse, damage flash
instance uniform float deployment = 0.;
varying float lock;
varying float step_height;

void vertex() {
	float t = smoothstep(UV.x, UV.x + .25, charge.x);
	float remaining = 1. - t;
	lock = smoothstep(.75,.985,t) * (1.-smoothstep(.986,1.,t));
	step_height = VERTEX.y;
	if (abs(UV.y) > 7.) {
		vec3 anchor = vec3(.18*sign(UV.y),.42,.168);
		VERTEX = mix(anchor,VERTEX,smoothstep(.02,1.,deployment));
	} else if (remaining > 0.) {
		// Open paired shells from opposite sides. Each plate arcs around the
		// pilot, levels off, then snaps the last few centimetres onto its rail.
		float side = UV.y < 0. ? -1. : 1.;
		float yaw = side * remaining * 1.09;
		float angle = UV.y + yaw;
		float arc = sin(t * PI);
		vec3 drift = vec3(sin(angle), .24 + .29*cos(UV.y*2.), cos(angle));
		mat2 hinge = mat2(vec2(cos(yaw),-sin(yaw)),vec2(sin(yaw),cos(yaw)));
		VERTEX *= smoothstep(.0,.18,t) * (.74 + .26*t);
		VERTEX.xz = hinge * VERTEX.xz;
		NORMAL.xz = hinge * NORMAL.xz;
		VERTEX += drift * (1.32 * remaining - .029*lock);
		VERTEX.y += arc * .19;
	}
}

void fragment(){
	float edge = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec3 ice = vec3(.06,.76,1.);
	float light = COLOR.a;
	float lacquer = 1.-smoothstep(.0,.18,light);
	float cast = smoothstep(.52,.76,charge.x);
	// Studio-strip reflections hold their shape when the pilot rolls.
	vec3 n = reflect(-VIEW,NORMAL);
	float strip = smoothstep(.85,.965,abs(dot(n,normalize(vec3(.36,.82,.43)))));
	float scan = 1.-smoothstep(.0,.041,abs(step_height - fract(charge.y*.80)*1.57 + .55));
	ALBEDO = COLOR.rgb;
	METALLIC = .42 * lacquer;
	ROUGHNESS = mix(.23,.32,COLOR.r);
	SPECULAR = .66;
	EMISSION = COLOR.rgb * (.13+light*(2.35 + .38*sin(charge.y*6.2)));
	EMISSION += vec3(.50,.74,1.)*lacquer*strip*.35;
	EMISSION += ice * (.35*edge + lock*1.4 + scan*cast*(.052+light*.38) + charge.z*(.04+.33*light));
	// Pulse the optic and the luminous rails together after the final seal.
	float surge = smoothstep(.715,.763,charge.x) * (1.-smoothstep(.775,.99,charge.x));
	EMISSION += vec3(.14,.88,1.) * surge * (light*1.35 + edge*.58);
	EMISSION += vec3(1.,.13,.05)*charge.w;
}
