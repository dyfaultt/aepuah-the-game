shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Each rigid joint shares one draw. UV.x is the start of a panel's flight,
// UV.y is the radial direction it arrives from. The fighter supplies the clock.
instance uniform vec4 charge = vec4(0.); // assembly, age, salvo pulse, damage flash
instance uniform float deployment = 0.;
varying float lock;
varying float step_height;

void vertex() {
	float t = smoothstep(UV.x, UV.x + .38, charge.x);
	float remaining = 1. - t;
	lock = smoothstep(.7,.94,t) * (1.-smoothstep(.95,1.,t));
	step_height = VERTEX.y;
	if (abs(UV.y) > 7.) {
		vec3 anchor = vec3(.18*sign(UV.y),.42,.168);
		VERTEX = mix(anchor,VERTEX,smoothstep(.02,1.,deployment));
	} else if (remaining > 0.) {
		float yaw = remaining * 1.72;
		float angle = UV.y + yaw;
		vec3 drift = vec3(sin(angle), sin(UV.y*2. - .84)*.51+.48, cos(angle));
		VERTEX *= .49 + .51*t;
		VERTEX.xz = mat2(vec2(cos(yaw),-sin(yaw)),vec2(sin(yaw),cos(yaw))) * VERTEX.xz;
		VERTEX += drift * (1.31 * remaining - .032*lock);
		if (t < .003) VERTEX = vec3(0.);
	}
}

void fragment(){
	float edge = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec3 ice = vec3(.06,.76,1.);
	float light = COLOR.a;
	float lacquer = 1.-smoothstep(.0,.18,light);
	float cast = smoothstep(.4,1.,charge.x);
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
	EMISSION += vec3(1.,.13,.05)*charge.w;
}
