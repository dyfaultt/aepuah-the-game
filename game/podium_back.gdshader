shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float clock=0.;

void vertex(){
	POSITION=vec4(VERTEX.xy*2.,.00001,1.);
}

float random(float x){return fract(sin(x*287.67+19.32)*537.61);}
void fragment(){
	vec2 uv=SCREEN_UV;
	vec2 p=(uv-vec2(.50,.455))*vec2(1.778,1.);
	float r=length(p);
	float a=atan(p.y,p.x+.0001);
	float rays=floor((a+3.14159)*14.+clock*.12);
	float gate=random(rays);
	float grain=fract(sin(dot(floor(uv*vec2(1440.,810.)),vec2(19.37,237.822)))*4573.);
	vec3 violet=mix(vec3(.018,.008,.135),vec3(.179,.043,.547),smoothstep(.0,.36,uv.y));
	vec3 color=mix(violet,vec3(.961,.081,.343),smoothstep(.225,.603,uv.y));
	color=mix(color,vec3(1.,.545,.122),1.-smoothstep(.1,.572,r));
	color+=vec3(.92,.73,.39)*(1.-smoothstep(.0,.355,r));
	color*=.86+.26*gate;
	// Outward sweeping lights cross behind the figures at the reveal.
	for(int i=0;i<4;i++){
		float side=mod(float(i),2.)*2.-1.;
		float start=.50+side*(i>1?.42:.31);
		float axis=start-side*(.61-uv.y)*(.26+.39*sin(clock*.74+float(i)*2.2));
		float glow=1.-smoothstep(.0,.085,abs(axis-uv.x));
		color+=glow*max(0.,.72-uv.y)*vec3(.256,.175,.43);
	}
	vec2 dots=mat2(vec2(.92,-.39),vec2(.39,.92))*p*82.;
	float size=clamp(.47*r,.018,.42);
	color*=1.-.28*smoothstep(.27,.57,r)*(1.-smoothstep(size-.053,size+.053,length(fract(dots)-.5)));
	// Layers of the city line separate the stage and the sunset.
	for(int i=0;i<2;i++){
		float f=float(i);
		float x=uv.x*(40.+f*14.)+f*38.;
		float n=random(floor(x));
		float h=.53+f*.074-n*.116;
		if(uv.y>h){
			float win=step(.46,fract(x*4.))*step(.46,fract(uv.y*77.))*step(.63,random(floor(x*4.)+floor(uv.y*77.)*23.));
			color=mix(vec3(.184,.036,.254),vec3(.041,.025,.142),f);
			color+=vec3(.50,.217,.081)*win*.44;
		}
	}
	ALBEDO=color*(1.+(grain-.5)*.086);
}
