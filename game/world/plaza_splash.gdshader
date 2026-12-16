shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Refractive-looking bands along the veil. The UVs follow the stream so that
// the breakup travels over the lip before accelerating toward the lower bowl.
uniform sampler2D patina : filter_linear_mipmap, repeat_enable;

void vertex(){
	
	float t=UV.y;
	float shimmy=sin(10.*TIME+18.*VERTEX.x+12.*VERTEX.z-16.*t);
	if(UV2.x<.5){
		VERTEX.xz+=normalize(VERTEX.xz)*(.012+.012*t)*shimmy;
	}else{
		VERTEX.y+=.052*sin(3.141593*t)*sin(TIME*5.07+UV2.y*109.);
		VERTEX+=NORMAL*.009*shimmy;
	}
}
void fragment(){
	float t=UV.y;
	vec2 co=vec2(UV.x,UV.y-TIME*1.37);
	vec2 a=texture(patina,co*vec2(11.,.131)).rg;
	vec2 b=texture(patina,co*vec2(7.2,.047)+vec2(.003,.047)*TIME).rg;
	float noise=(a.r+b.g)*.5;
	float highlight=smoothstep(.51,.722,noise);
	float froth=smoothstep(.82,1.,t);
	// Narrow moving strands separate below the fluted enamel lip.
	float streams=sin(UV.x*452.38934+.96*(a.r-.5)+.64*sin(3.6*TIME-5.*t));
	float force=pow(.5+.5*streams,3.);
	float coverage=.045+(.41+.33*noise)*force+.79*highlight*(.34+.62*force);
	if(!FRONT_FACING)coverage*=.62;
	float rim=pow(1.-abs(dot(VIEW,NORMAL)),2.);
	if(UV2.x>.5){
		coverage=.71+.22*highlight-.28*froth;
		highlight=.29+.42*highlight+.26*rim;
	}
	ALBEDO=mix(vec3(.13,.58,.76),vec3(.853,.983,1.),highlight+.14*froth);
	ALPHA=clamp(coverage+.03*rim,.035,.88);
	EMISSION=vec3(.11,.33,.45)*(.34+.58*rim)+vec3(.38,.51,.5)*highlight;
	SPECULAR=.73;
	ROUGHNESS=.16;
}
