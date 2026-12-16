shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// Stylised studio reflections. The material stays legible with the cup at
// arm's length and also during the close-up at the start of the ceremony.
void fragment(){
	vec3 n=normalize(NORMAL);
	vec3 ref=reflect(-VIEW,n);
	float band=ref.y+.13*ref.x;
	float wide=pow(max(.0,1.-abs(ref.x+.46)),2.);
	float light=.36+.43*wide+.38*smoothstep(-.23,.0,band);
	vec3 shade=mix(vec3(.33,.079,.011),vec3(1.28,.634,.053),light);
	float strip=pow(max(.0,1.-abs(ref.x+.67)),13.)+pow(max(.0,1.-abs(ref.x-.48)),21.);
	float rim=pow(1.-abs(dot(n,VIEW)),2.);
	ALBEDO=shade+vec3(1.,.844,.323)*(strip*.91+rim*.71);
	EMISSION=vec3(.38,.25,.11)*smoothstep(.77,.92,band);
}
