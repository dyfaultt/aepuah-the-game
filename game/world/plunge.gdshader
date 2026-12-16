shader_type spatial;
// Tiled shallow end, lap markings, moving caustics and reflected sky share a
// single opaque pass. The camera and the characters never change movement mode.
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
varying vec2 p;
void vertex(){
	p=VERTEX.xz;
	float t=TIME*1.3;
	float edge=min(16.-abs(p.x),7.2-abs(p.y));
	VERTEX.y+=smoothstep(0.,.65,edge)*(.026*sin(p.x*2.8+p.y*1.2+t)+.014*sin(p.y*4.2-p.x*1.39+t*1.73));
}

float stroke(float d,float width){
	float aa=min(.08,.62*fwidth(d))+.001;
	return 1.-smoothstep(width-aa,width+aa,abs(d));
}

void fragment(){
	float t=TIME;
	vec2 flow=texture(grain,p*.256+vec2(.041,.028)*t).rg-.5;
	flow+=texture(grain,p*.146+vec2(-.015,.051)*t).gb-.5;
	vec2 swell=vec2(sin(1.45*p.y+.78*t+sin(.88*p.x+t)),sin(2.4*p.x+.61*t+sin(p.y*1.9-.62*t)));
	vec2 q=p+.126*flow+.046*swell;
	vec2 gr=abs(fract(q*4.5)-.5);
	float grout=smoothstep(.46,.496,max(gr.x,gr.y))*(1.-smoothstep(.02,.09,fwidth(p.x)+fwidth(p.y)));
	float lane=abs(mod(q.y,2.4)-1.2);
	float mark=max(stroke(lane,.101)*step(abs(q.x),14.65),stroke(abs(q.x)-14.59,.107)*stroke(lane,.49));
	vec3 tile=mix(vec3(.024,.594,.672),vec3(.001,.088,.236),mark*.941);
	tile+=vec3(.05,.14,.132)*grout;
	float rim=min(16.-abs(p.x),7.2-abs(p.y));
	tile*=.78+.22*smoothstep(0.,1.35,rim);
	// Three intersecting wave trains keep the lines in motion at different speeds.
	vec2 k=q*4.6+swell*.74;
	float caustic=sin(k.x+sin(k.y*.92+t)+t*.86)+sin(1.3*k.y+.9*cos(k.x*1.4-t))+.8*cos(dot(k,vec2(.8,-1.))-.79*t);
	float glints=pow(clamp(1.-abs(caustic),0.,1.),5.)*(1.-smoothstep(.03,.23,length(fwidth(p))));
	float froth=1.-smoothstep(.01,.118+.21*abs(flow.x),rim);
	vec2 wr=flow*.34+swell*.11;
	vec3 n=normalize(vec3(wr.x,1.,wr.y));
	NORMAL=normalize(mat3(VIEW_MATRIX)*n);
	float fresnel=pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),3.);
	float sun=smoothstep(.11,.248,wr.y+wr.x*.52);
	vec3 sky=mix(vec3(.15,.54,.87),vec3(.93,.994,1.),sun);
	vec3 pool=mix(tile,sky,.49*fresnel);
	float glitter=.26*glints+.33*froth+.16*sun;
	ALBEDO=pool*.76+vec3(.59,.91,1.)*glitter;
	EMISSION=pool*.218+vec3(.52,.95,1.)*(glitter*.43+fresnel*.13);
	ROUGHNESS=.234;
	SPECULAR=.46;
}

