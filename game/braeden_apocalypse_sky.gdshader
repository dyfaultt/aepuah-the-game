shader_type sky;
uniform float clock_time=0.0;
uniform float wrath=1.0;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
float flies(vec2 p){
	vec2 cell=floor(p);float h=hash(cell);vec2 q=fract(p)-vec2(.25+hash(cell+7.1)*.5,.25+hash(cell+3.8)*.5);
	q+=vec2(sin(clock_time*1.7+h*20.0),cos(clock_time*2.3+h*30.0))*.20;
	float angle=h*6.283; q=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)))*q;
	float body=1.0-smoothstep(.025,.070,length(q*vec2(1.8,1.0)));
	float wings=1.0-smoothstep(.035,.09,length(vec2(abs(q.x)-.08,q.y+.015)*vec2(1.0,2.0)));
	float group=noise(cell*.085+vec2(clock_time*.015,0.0));
	return max(body,wings*.8)*step(.25+group*.65,h);
}
void sky(){
	vec3 d=normalize(EYEDIR);
	vec2 uv=SKY_COORDS;
	// Direction-space cloud bands are continuous across sky cubemap faces.
	float curl=sin(d.x*6.0+d.y*9.0+sin(d.z*7.0)+clock_time*.035);
	float fine=sin(d.z*17.0-d.y*15.0+curl*2.0)*sin(d.x*13.0+d.y*11.0);
	float n=.5+curl*.27+fine*.12;
	float horizon=pow(1.0-clamp(abs(d.y),0.0,1.0),3.0);
	vec3 base=mix(vec3(.006,.009,.016),vec3(.045,.058,.047),n);
	base+=vec3(.05,.040,.018)*horizon;
	float halo=pow(max(dot(d,normalize(vec3(-.25,.80,-.32))),0.0),22.0);
	base+=vec3(.17,.23,.09)*halo*(.3+n);
	float cloud=smoothstep(.40,.73,n);
	base*=1.0-cloud*.65;
	float swarm=max(flies(uv*vec2(170.0,80.0)+vec2(clock_time*.7,0)),flies(uv*vec2(95.0,48.0)-vec2(clock_time*.4,clock_time*.1))*.7);
	base=mix(base,vec3(.001,.002,.002),swarm*.85);
	COLOR=base*wrath;
}
