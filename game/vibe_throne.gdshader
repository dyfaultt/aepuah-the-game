// Three transparent surfaces share an animation clock. All respect world depth.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
instance uniform vec4 phase; // seconds, surface, visibility, left/right outlet
const vec3 AMBER = vec3(3.3, .63, .024);
const vec3 GOLD = vec3(3.2, 1.52, .078);
const vec3 CYAN = vec3(.02, 1.51, 3.2);
const vec3 HOT = vec3(3.2, 2.87, 1.75);
const vec3 INK = vec3(.015, .004, .038);
varying float fall;

void vertex() {
	fall = .5 - VERTEX.y;
}

float edge(float d, float width, float aa) {
	return 1. - smoothstep(width-aa, width+aa, abs(d));
}

float gem(vec2 p) {
	return abs(p.x) + abs(p.y) * .77;
}

// Folded gold panels, a luminous blue stone and five hovering points.
vec4 diadem(vec2 p, float t, float aa) {
	float sweep = exp(-abs(p.x + p.y*.4 - (fract(t*.53)*4.-2.))*12.);
	p.x = abs(p.x);
	float x = p.x;
	float y = p.y;
	float peak = max(.47-2.31*x, .293-abs(x-.296)*2.83);
	peak = max(peak, 1.23*x-.602);
	float base = -.348 + .148*x;
	float outside = max(max(x-.621-y*.228, (y-peak)*.51), base-y);
	float trim = edge(outside,.023,aa);
	float body = 1.-smoothstep(-aa,aa,outside);
	float shadow = 1.-smoothstep(.048-aa,.048+aa,outside);
	float facets = .42*step(.131+y*.273,x) + .33*step(.343+y*.42,x);
	float band = edge(y-base-.085,.022,aa);
	float stone = gem(p-vec2(0.,-.116));
	vec3 panel = mix(AMBER,GOLD,clamp(.39 + y*.53 + facets,0.,1.));
	panel = mix(panel,INK,.86*band);
	panel = mix(panel,INK,1.-smoothstep(.119-aa,.119+aa,stone));
	panel = mix(panel,CYAN,1.-smoothstep(.075-aa,.075+aa,stone));
	panel = mix(panel,HOT,clamp(trim+edge(stone-.123,.013,aa)+.88*sweep,0.,1.));
	vec3 color = mix(INK,panel,max(body,trim));
	float points = min(gem(p-vec2(0.,.623)),gem(p-vec2(.303,.429))+.021);
	points = min(points,gem(p-vec2(.726,.349))+.011);
	float stars = 1.-smoothstep(.069-aa,.069+aa,points);
	float wing = edge(y-.36*(x-.85),.019,aa)*edge(x-.812,.096,aa);
	float flare = max(stars,wing);
	float shimmer = .65+.26*sin(15.*y-6.*t);
	color = mix(color,mix(GOLD,HOT,shimmer),flare);
	float aura = (.26+.17*shimmer)*exp(-max(0.,outside)*9.) + .36*exp(-points*11.);
	float alpha = max(shadow,max(flare,aura));
	color += GOLD * aura * (1.-shadow);
	return vec4(color,alpha);
}

// Helical filaments descend along the nozzle's real cone. Gaps between
// filaments and the feathered tail let the road show through the exhaust.
vec4 plume(float u, float y, float t, float side) {
	float s = y + .08*sin(t*11. + u*TAU*3.);
	float swirl = u*TAU*5. + y*4.5 - t*4.2;
	float flow = .5+.5*cos(s*18.-t*16.6);
	float thread = pow(.5+.5*cos(swirl),4.);
	float envelope = 1.-smoothstep(.18,.91+.09*flow,y);
	float fire = thread*(.71+.29*flow)+.21*flow;
	float tip = 1.-smoothstep(.02,.12,y);
	vec3 fuel = mix(AMBER,CYAN,side);
	vec3 color = mix(fuel,HOT,clamp(.39*fire+tip,0.,1.));
	float alpha = min(1.,tip+(.28+.84*fire)*envelope);
	return vec4(color,alpha);
}

vec4 pressure(vec2 p, float t, float side, float aa) {
	float r = length(p);
	float theta = atan(p.y,p.x+.00001);
	float blade = smoothstep(-.2,.08,cos(theta*6.+t*4.));
	float ping = pow(.5+.5*sin(theta*3.-t*6.),6.);
	float arc = edge(r-.794,.022,aa) * (.41+.59*blade);
	float dash = edge(r-.892,.009,aa) * smoothstep(.18,.4,cos(theta*22.-t*8.));
	vec3 color = mix(mix(CYAN,AMBER,side),HOT,.81*ping);
	float aura = .29*exp(-abs(r-.794)*17.);
	return vec4(color,min(1.,arc+dash+aura));
}

void fragment() {
	vec2 p = vec2(UV.x-.5,.5-UV.y)*2.;
	float aa = clamp(length(fwidth(p))*.51,.003,.047);
	vec4 result;
	if (phase.y < .5) {
		result = diadem(p,phase.x,aa);
	} else if (phase.y < 1.5) {
		result = plume(UV.x,fall,phase.x,phase.w);
		if (!FRONT_FACING) result.a *= .3;
	} else {
		result = pressure(p,phase.x,phase.w,aa);
	}
	ALBEDO = result.rgb;
	ALPHA = result.a*phase.z*smoothstep(.56,1.15,-VERTEX.z);
}
