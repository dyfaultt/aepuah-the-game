shader_type spatial;
render_mode cull_disabled;
uniform float clock_time=0.0;
uniform float radius=1.0;
uniform float height=5.0;
varying float crest;
varying vec3 world;
void vertex(){
	float cross=UV.y;
	float curl=sin(cross*3.14159265);
	VERTEX.xz*=radius+(cross-.5)*14.0+curl*2.0;
	VERTEX.y=pow(max(curl,0.0),1.8)*height;
	crest=curl;
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	float fleck=sin(world.x*2.3+clock_time*3.0)*sin(world.z*2.6-clock_time*2.0);
	float foam=smoothstep(.63,.93,crest+fleck*.11);
	ALBEDO=mix(vec3(.67,.29,.025),vec3(1.0,.94,.74),foam);
	METALLIC=.22*(1.0-foam);
	ROUGHNESS=mix(.20,.85,foam);
	EMISSION=vec3(.13,.07,.015)+vec3(.17,.12,.045)*foam;
}
