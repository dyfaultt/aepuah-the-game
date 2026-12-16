shader_type spatial;
render_mode cull_disabled,fog_disabled;
uniform float agitation = 0.0;
varying vec3 weave_position;
void vertex(){
	weave_position=VERTEX;
	float loose=smoothstep(0.0,0.9,-VERTEX.y);
	VERTEX.x += sin(TIME*2.1+VERTEX.y*5.0+VERTEX.z*7.0)*loose*0.035;
	VERTEX.z += sin(TIME*2.6+VERTEX.x*9.0+VERTEX.y*4.0)*loose*0.048;
}
void fragment(){
	float fold=sin(weave_position.x*41.0+sin(weave_position.y*13.0))*0.5+0.5;
	ALBEDO=mix(vec3(0.008,0.007,0.014),vec3(0.026,0.019,0.038),fold*0.28);
	ROUGHNESS=0.88;
	SPECULAR=0.18;
	float rim=pow(1.0-max(dot(normalize(NORMAL),normalize(VIEW)),0.0),3.0);
	EMISSION=vec3(0.028,0.015,0.047)*rim;
}
