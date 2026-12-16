shader_type canvas_item;
render_mode unshaded;
uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform float age;

const vec3 DEEP = vec3(.033,.034,.102);
const vec3 BLUE = vec3(.15,.91,1.);
const vec3 GOLD = vec3(1.,.56,.08);
const vec3 WHITE = vec3(1.,.985,.94);

float hash(float i) {
	return fract(sin(i * 39.15 + 18.751) * 1736.12);
}

void fragment() {
	vec2 p = UV * vec2(1440.,810.);
	float curve = (p.x - 720.) * .075;
	float u = p.y + curve - 158.;
	float arrive = smoothstep(.0,.185,age);
	float release = smoothstep(.79,.997,age);
	float block = hash(floor((p.y+p.x*.023)*.102) + floor(age*12.)*103.);
	float speed = 1.-arrive + release;
	float jitter = (block-.5)*speed*125.;
	float side = p.x + u*.22 + jitter;
	float entry = (arrive*1790.-163.)-side;
	float exit_edge = side+166.-release*1775.;
	float span = 130.+12.*(1.-arrive)+6.*sin(age*3.14);
	float d = min(min(entry,exit_edge),span-abs(u));
	vec3 c = DEEP;
	float alpha = 1.-smoothstep(0.,.96,-d-8.);
	if (d > -9.) {
		// The two halves crash together. Drift the original illustration
		// independently of the lettering, anchored at the eyes.
		float pan = (1.-arrive)*-180. + (age-.4)*45.;
		vec2 face = vec2(769.,170.) + vec2(p.x-352.-pan+jitter,p.y-201.)/(.825+.08*age);
		vec2 texel = 1./vec2(textureSize(sheet,0));
		vec3 art = texture(sheet,face*texel).rgb;
		float rgb = 2.+15.*speed;
		if (block>.76) art.b = texture(sheet,(face+vec2(rgb,0.))*texel).b;
		float rail = side + 61.*(1.-arrive) - 654.;
		float split = rail + 46.*smoothstep(-39.,-34.,u) - 67.*smoothstep(5.,11.,u);
		float row = floor(u*.37);
		float k = hash(row);
		float ray = fract(side*.0014 + age*(.46+1.8*k)+hash(row+5.));
		float shine = smoothstep(.57,1.,ray);
		float dot_mask = 1.-smoothstep(.14,.26,length(fract(vec2(p.x+p.y,p.y-p.x)*.099)-.5));
		vec3 dark = mix(vec3(.225,.07,.52),DEEP,smoothstep(-40.,220.,split));
		dark += vec3(.055,.016,.128)*dot_mask;
		dark += vec3(.145,.038,.27)*smoothstep(1000.,1450.,side);
		dark += mix(BLUE,vec3(.52,.22,1.),k)*step(.68,k)*shine*.24;
		c = mix(art,dark,smoothstep(-8.,0.,split));
		c += mix(GOLD,BLUE,smoothstep(-80.,60.,u))*exp(-abs(split)*.028)*.54;
		c = mix(c,BLUE,1.-smoothstep(4.,6.,abs(split)));
		c = mix(c,WHITE,1.-smoothstep(1.,2.,abs(split)));
		if (side<250. || abs(u)>94.) c += mix(GOLD,BLUE,k)*step(.56,k)*shine*.28;
		float sheen = 1.-smoothstep(0.,75.,abs(side+u*.32-((age-.13)*2610.)));
		c += WHITE*sheen*.24;
		// Three ink borders with two-colour edge lighting.
		vec3 edge = mix(GOLD,BLUE,smoothstep(260.,940.,side));
		c = mix(DEEP,c,smoothstep(-1.,0.,d));
		c = mix(c,edge,1.-smoothstep(1.5,2.5,abs(d+4.)));
		c = mix(c,WHITE,1.-smoothstep(.5,1.6,abs(d-2.)));
		c = mix(c,WHITE,1.-smoothstep(.5,5.,min(entry,exit_edge)));
	}
	COLOR = vec4(c, alpha);
}
