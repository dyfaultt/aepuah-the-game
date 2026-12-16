shader_type spatial;
render_mode cull_disabled;
uniform float clock_time=0.0;
uniform float wave_radius=0.0;
uniform vec2 wave_origin=vec2(0.0);
varying vec3 world;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float ripple=sin(world.x*.38+clock_time*1.7)*.055+sin(world.z*.47-clock_time*1.3)*.045;
	VERTEX.y+=ripple;
}
void fragment(){
	vec2 p=world.xz;
	vec2 drift=p*.32+vec2(sin(p.y*.065),cos(p.x*.052))*1.9+vec2(clock_time*.12,-clock_time*.08);
	float flow=noise(drift)*.72+noise(drift*3.7)*.28;
	float bubbles=noise(drift*9.3);
	float foam=smoothstep(.65,.84,flow)*.85+smoothstep(.84,.96,bubbles)*.14;
	ALBEDO=mix(vec3(.48,.205,.018),vec3(1.0,.85,.48),foam);
	METALLIC=.42;
	ROUGHNESS=mix(.21,.83,foam);
	SPECULAR=.8;
	NORMAL_MAP=normalize(vec3(sin(p.x*.8+clock_time)*.13,sin(p.y*.9-clock_time)*.12,1.0))*.5+.5;
	EMISSION=vec3(.12,.048,.004)*(1.0-foam);
}
