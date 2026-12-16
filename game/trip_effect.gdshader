// The wake belongs to its fighter but rotates independently of their heading.
// Build the ribbons in world space and tilt the cutouts in camera space.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, shadows_disabled, depth_draw_never;
instance uniform vec4 phase;
varying vec3 tint;
varying float strength;

vec3 spectrum(float angle){
	vec3 wave=.5+.5*cos(vec3(angle,angle+4.19,angle+2.09));
	return vec3(.08,.08,.13)+1.08*wave*wave;
}

void vertex(){
	float t=phase.x;
	float bad=1.-step(-.5,phase.y);
	float gold=step(.5,phase.y);
	float bloom=phase.z*.87;
	float part=UV2.x;
	float index=UV2.y;
	float rise=smoothstep(0.,.30,t);
	strength=smoothstep(0.,.14,t)*(1.-smoothstep(.54,1.,bloom));
	float spread=.2+.8*rise;
	vec3 root=MODEL_MATRIX[3].xyz;
	vec3 center;
	vec2 cutout=vec2(0.);
	if(part<1.5){
		float trailing=part<.5?UV.x:0.;
		float a=phase.w+2.094395*index+t*2.62-1.89*trailing;
		float y=.43+index*.433+sin(a*2.+.75*t)*.19+.052*cos(a*3.);
		float radius=.748+.060*cos(a+index)+.072*index+.33*bloom;
		center=vec3(cos(a)*radius,y+1.34*bloom,sin(a)*radius)*spread;
		tint=spectrum(index*2.094395-.64+trailing*2.2+sin(.88*t)*.69);
		tint=mix(tint,vec3(1.35,.012,.115),bad);
		tint=mix(tint,vec3(1.6,.71,.04),gold);
		if(part<.5){
			center.y+=(UV.y-.5)*.109*(1.-UV.x);
			center.y+=.086*bad*sin(31.*trailing+t*4.);
		}else{
			float tilt=.36*sin(a+t);
			mat2 rot=mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt)));
			cutout=rot*(UV-.5)*spread*(.262+.025*index)*(1.+.38*bloom);
		}
	}else{
		float u=fract(.567*index+t*.63);
		float a=phase.w+index*2.40-t*1.33+.45*u;
		float radius=.48+.63*fract(index*.38)+bloom*.56;
		center=vec3(cos(a)*radius,u*1.78+.05+bloom,sin(a)*radius)*spread;
		float size=.051+.096*fract(index*.618);
		cutout=(UV-.5)*size*sin(u*PI);
		tint=spectrum(a*3.);
		tint=mix(tint,vec3(1.54,.013,.16),bad);
		tint=mix(tint,vec3(1.71,.83,.02),gold);
	}
	VERTEX=(VIEW_MATRIX*vec4(root+center,1.)).xyz+vec3(cutout,0.);
}

float fill(float dist,float aa){
	return 1.-smoothstep(-aa,aa,dist);
}

void fragment(){
	vec2 p=UV*2.-1.;
	vec3 ink=vec3(.042,.007,.091);
	vec3 light=vec3(1.94,1.73,1.41);
	float bad=1.-step(-.5,phase.y);
	vec3 rgb;
	float alpha;
	if(UV2.x<.5){
		float y=abs(p.y);
		float gleam=1.-smoothstep(.04,.35,y);
		rgb=mix(tint*1.35,light,gleam*(.78-.53*bad));
		alpha=(1.-y*y)*(.84-.56*UV.x)*(1.-smoothstep(.65,1.,UV.x));
	}else if(UV2.x<1.5){
		// Rounded cap with a drooping lip, bone stem, spots, painted rim and face.
		float aa=clamp(fwidth(p.x)*.66,.012,.15);
		float cap=max(length(vec2(p.x,(p.y-.045)*1.13))-.807,-p.y-.033-p.x*p.x*.11);
		float stem=length(vec2(max(abs(p.x)-.085,0.),max(abs(p.y+.30)-.147,0.)))-.314;
		float edge=min(cap,stem);
		vec3 trim=mix(light,vec3(2.05,.068,.154),bad);
		alpha=fill(edge-.126,aa);
		rgb=mix(trim,ink,fill(edge-.074,aa));
		vec3 stalk=mix(mix(vec3(1.14,.56,.256),light,smoothstep(-.69,-.28,p.y)),ink,bad);
		rgb=mix(rgb,stalk,fill(stem,aa));
		vec2 eye=vec2(abs(p.x)-.153,p.y+.326);
		float oval=length(vec2(eye.x*1.72,eye.y))-.097;
		float angry=max(length(vec2(eye.x,1.54*(eye.y-.46*eye.x)))-.139,eye.y-.46*eye.x-.023);
		rgb=mix(rgb,mix(ink,vec3(2.4,.47,.27),bad),fill(mix(oval,angry,bad),aa));
		float smile=abs(length(p+vec2(0.,.411))-.109)-.017;
		rgb=mix(rgb,ink,fill(max(smile,p.y+.491),aa)*(1.-bad));
		rgb=mix(rgb,ink,fill(cap-.053,aa));
		vec3 hat=mix(tint*.54,tint*1.55,smoothstep(.0,.65,p.y-.27*p.x));
		hat=mix(hat,vec3(.158,.001,.07)+tint*.20*p.y,bad);
		float spots=min(length(p-vec2(-.15,.496))-.191,length(p-vec2(.464,.278))-.127);
		spots=min(spots,length(p-vec2(-.584,.149))-.107);
		hat=mix(hat,trim,fill(spots,aa));
		rgb=mix(rgb,hat,fill(cap,aa));
	}else{
		float ray=pow(abs(p.x),.57)+pow(abs(p.y),.57);
		rgb=mix(light,tint*1.63,smoothstep(.28,.86,ray));
		alpha=(1.-smoothstep(.62,1.,ray))+.19*(1.-smoothstep(.1,1.,length(p)));
	}
	ALBEDO=rgb;
	// Keep the crosshair readable as a mushroom passes the aim line.
	vec2 axis=(SCREEN_UV-.5)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.);
	float aim=smoothstep(.024,.076,length(axis));
	ALPHA=min(1.,alpha)*strength*(.12+.88*aim);
}
