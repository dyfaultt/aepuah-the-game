// A compact GPU particle stream, shared by all local and AI characters.
// Instance basis encodes sprite diameter, life and shape index. Translation
// stays in world coordinates. INSTANCE_CUSTOM stores initial velocity + time.
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, depth_draw_never, shadows_disabled;
uniform float clock;
varying flat float shape;
varying flat float seed;
varying flat vec3 tint;
varying flat float age;
void vertex(){
	vec3 start=MODEL_MATRIX[3].xyz;
	float elapsed=max(0.,clock-INSTANCE_CUSTOM.w);
	age=clamp(elapsed/max(.002,MODEL_MATRIX[1].y),0.,1.);
	shape=MODEL_MATRIX[2].z-1.;
	seed=fract(dot(start,vec3(13.31,5.17,17.45))+INSTANCE_CUSTOM.w*19.81);
	tint=COLOR.rgb;
	vec3 center=start+INSTANCE_CUSTOM.xyz*elapsed*(1.-age*.35);
	if(shape==1. || shape==4.)center.y-=1.95*elapsed*elapsed;
	if(shape==6.)center.xz+=.135*vec2(cos(elapsed*26.+seed*21.),sin(elapsed*22.));
	vec3 p=(VIEW_MATRIX*vec4(center,1.)).xyz;
	float sz=MODEL_MATRIX[0].x*(1.-smoothstep(.53,1.,age));
	if(shape==0. || shape==5.)sz*=.63+.50*smoothstep(0.,.39,age);
	vec2 a=VERTEX.xy;
	float spin=(seed-.5)*1.3+elapsed*(seed-.5)*3.1;
	if(shape==2.)spin*=.38;
	if(shape==1.){
		vec2 dir=(mat3(VIEW_MATRIX)*INSTANCE_CUSTOM.xyz).xy;
		spin=atan(dir.y,dir.x)-1.5708;
		a.x*=.34;
	}
	p.xy+=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*a*sz;
	VERTEX=p;
}
float disc(vec2 p,vec2 center,vec2 size){return length((p-center)/size);}
void fragment(){
	vec2 p=UV*2.-1.;
	float a=1.;
	vec3 c=tint;
	float glow=.79;
	float dist=length(p);
	vec3 ink=vec3(.039,.019,.067);
	vec3 light=vec3(1.,.99,.94);
	if(shape==0. || shape==5.) {
		// Three-lobed dust with a hard lower shadow, halftone and a warm top highlight.
		float d=min(disc(p,vec2(-.45,.21),vec2(.52,.5)),disc(p,vec2(.44,.14),vec2(.5,.55)));
		d=min(d,disc(p,vec2(-.05,-.15),vec2(.63,.66)));
		float grain=step(.36,length(fract(FRAGCOORD.xy/5.5)-.5));
		c=mix(c,c*vec3(.62,.56,.67),step(.24,p.y+.11*grain));
		c=mix(c,light,step(.33,-p.y-p.x*.32)*.26);
		c=mix(c,c*.3,smoothstep(.89,1.,d));
		a=(1.-smoothstep(.96,1.,d))*(1.-age*.48);
		glow=.01;
		if(shape==5.){a*=.55;glow=.23;}
	} else if(shape==1.){
		float d=abs(p.x)+abs(p.y);
		a=1.-smoothstep(.85,1.,d);
		c=mix(c,light,1.-smoothstep(.18,.63,d));
	} else if(shape==2.) {
		// Beam, two note stems, and two tilted ovals.
		p.y+=p.x*.29;
		float left=disc(p,vec2(-.53,.46),vec2(.36,.25));
		float right=disc(p,vec2(.43,.44),vec2(.36,.25));
		float stem=max(abs(abs(p.x-.18)-.48)/.105,abs(p.y+.12)/.59);
		float beam=max(abs(p.x-.18)/.59,abs(p.y+.62)/.14);
		float n=min(min(left,right),min(stem,beam));
		a=1.-smoothstep(1.24,1.36,n);
		c=mix(c,ink,smoothstep(.93,1.02,n));
	} else if(shape==3.){
		float f=min(abs(p.x),abs(p.y))*3.8+max(abs(p.x),abs(p.y));
		a=1.-smoothstep(.85,1.,f);
		c=mix(light,c,smoothstep(.19,.66,f));
	} else if(shape==4.){
		float b=max(abs(p.x),abs(p.y));
		a=1.-smoothstep(.78,.88,b);
		c=mix(c,light,step(.63,b)*.75);
	} else if(shape==6.){
		float b=disc(p,vec2(.01,.12),vec2(.36,.62));
		float wings=disc(vec2(abs(p.x),p.y),vec2(.53,-.22),vec2(.43,.41));
		a=1.-smoothstep(.91,1.,min(wings,b));
		c=mix(ink,vec3(.81,.99,.56),step(1.,b));
		glow=.05;
	} else {
		a=(1.-smoothstep(.15,1.,dist))*.49;
		c=mix(c,light,.38*(1.-dist));
	}
	if(a<.012)discard;
	ALBEDO=c;
	EMISSION=c*glow;
	ALPHA=a*(1.-smoothstep(.82,1.,age));
}
