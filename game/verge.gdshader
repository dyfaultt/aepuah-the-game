shader_type spatial;
render_mode cull_disabled, vertex_lighting, world_vertex_coords;
uniform sampler2D mown : filter_nearest,repeat_disable;
varying vec3 pigment;

void vertex(){
	// Reuse a square patch, snapped by one full metre. The pattern and the
	// breeze live in world space, so a moving camera never drags the lawn.
	VERTEX.xz+=floor(CAMERA_POSITION_WORLD.xz);
	vec2 p=VERTEX.xz;
	float r=distance(CAMERA_POSITION_WORLD,VERTEX);
	float mask=textureLod(mown,p/400.+.5,0.).r;
	float visible=(1.-smoothstep(11.,16.,r))*mask;
	float wind=sin(TIME*1.9+p.x*1.22+p.y*2.34);
	VERTEX.y=mix(-.061,VERTEX.y*(.89+.122*wind),visible);
	VERTEX.x+=UV.y*(.017+.023*wind);
	float grain=sin(p.x*.82+p.y*.92+wind*.1)*.107+.466*UV.x;
	vec3 bottom=mix(vec3(.023,.065,.009),vec3(.135,.229,.015),grain+.2);
	vec3 tip=mix(vec3(.176,.381,.016),vec3(.797,.842,.096),grain+.16);
	pigment=mix(bottom,tip,UV.y);
}
void fragment(){
	ALBEDO=pigment;
	EMISSION=pigment*.087;
	SPECULAR=.1;
	ROUGHNESS=.94;
}
