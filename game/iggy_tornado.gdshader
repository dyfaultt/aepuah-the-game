shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, depth_draw_never, shadows_disabled;

// Progress follows the pickup through 1.0, then the funnel tears open to 1.25.
uniform float progress = 0.;
varying flat float layer;
varying flat float seed;
varying vec3 outward;
varying float opacity;
varying float turns;

const vec3 INK = vec3(.026,.009,.095);
const vec3 BLUE = vec3(.035,.20,.91);
const vec3 CYAN = vec3(.04,.92,1.);
const vec3 PINK = vec3(1.,.032,.46);
const vec3 WHITE = vec3(1.,1.,.93);

void vertex(){
	layer=VERTEX.x;
	float id=VERTEX.y;
	seed=fract(id*.618034+.17);
	float r=fract(id*.397+.52);
	float bloom=smoothstep(0.,.32,progress);
	float burst=1.-pow(1.-smoothstep(1.,1.25,progress),2.);
	turns=progress*(1.42+1.64*progress);
	opacity=smoothstep(0.,.06,progress)*(1.-smoothstep(1.,1.25,progress));
	float h=UV.y;
	float angle=TAU*UV.x;
	float extra=0.;
	float width=0.;
	float size=0.;
	if(layer>.5 && layer<1.5){
		// Long tapered gusts flare out around the lip as well as at the foot.
		h=.02+.83*seed+UV.x*(.06+.11*r);
		angle=id*2.4+TAU*turns*(.86+.25*r)+UV.x*(1.9+3.5*seed);
		width=(UV.y-.5)*sin(PI*UV.x)*(.06+.17*r);
		extra=.12+.54*r;
		if(id<3.){
			h=.01+UV.x*.055;
			extra+=1.6*(1.-UV.x);
		}
	} else if(layer>1.5){
		// The dust hugs the floor. Small pieces of debris spiral all the
		// way up, fading away before they wrap back to the base.
		float rise=fract(seed+progress*(1.11+.47*r));
		float life=sin(PI*rise);
		angle=id*2.4+TAU*turns*(.77+.36*r);
		h=rise;
		extra=.19+.62*r;
		size=(.09+.16*r)*life;
		if(layer<2.5){
			h=.026+.062*rise;
			extra=.07+1.92*(1.-rise);
			size=(.63+.57*r)*life;
		}
		opacity*=life;
	}
	vec3 radial=vec3(cos(angle),0.,sin(angle));
	float curl=sin(2.*angle+h*8.-TAU*turns);
	float radius=.36+1.25*h+.76*h*h*h+.074*curl+extra;
	radius*=mix(.67,1.,bloom);
	radius+=burst*(.66+1.24*h);
	float y=.035+h*(1.16+5.36*bloom+.22*curl)+width+burst*(1.9-h);
	vec3 center=vec3(.22*sin(h*7.-progress*10.),0.,.16*cos(h*6.-progress*12.))*sin(h*PI);
	vec3 p=center+radial*radius+vec3(0.,y,0.);
	outward=mat3(MODELVIEW_MATRIX)*radial;
	VERTEX=(MODELVIEW_MATRIX*vec4(p,1.)).xyz;
	if(layer>1.5){
		float a=id+progress*11.;
		vec2 corner=UV-.5;
		if(layer>2.5)corner=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*corner;
		VERTEX.xy+=corner*size;
	}
}

void fragment(){
	float alpha=opacity;
	vec3 rgb;
	if(layer<.5){
		// Moving ink and whitecaps on a translucent helical sheet. Keep
		// the sides dense but open a window onto the fighter at the center.
		float rim=1.-smoothstep(.05,.89,abs(dot(normalize(outward),VIEW)));
		float phase=TAU*(UV.x-turns);
		float swell=sin(phase*2.+UV.y*8.)+.5*sin(phase*3.-UV.y*13.);
		float helix=UV.y*7.8-UV.x-progress*1.72+.065*swell;
		float band=fract(helix);
		float swell_light=smoothstep(-.9,.85,swell);
		float cap=smoothstep(.68,.74,band)*(1.-smoothstep(.84,.89,band));
		float line=smoothstep(.905,.93,band)*(1.-smoothstep(.95,1.,band));
		float glint=smoothstep(.50,.57,band)*(1.-smoothstep(.57,.60,band));
		float dots=step(.36,length(fract(FRAGCOORD.xy/5.5)-.5));
		rgb=mix(BLUE,CYAN,.13+.63*band+.23*swell_light);
		rgb=mix(rgb,WHITE,cap*(.38+.58*swell_light)+glint*.37);
		rgb=mix(rgb,INK,line*.92);
		alpha*=.07+.35*rim+.06*dots+.12*glint+.28*cap+.36*line;
		alpha*=1.-smoothstep(.84,1.,UV.y+.05*swell);
	} else if(layer<1.5){
		float lip=smoothstep(.21,.38,UV.y);
		rgb=mix(INK,seed>.79 ? PINK : CYAN,lip);
		rgb=mix(rgb,WHITE,smoothstep(.52,.79,UV.y));
		alpha*=.71+.27*UV.x;
	} else if(layer<2.5){
		vec2 p=UV*2.-1.;
		float d=min(length(p-vec2(.0,.19))/.72,length(vec2(abs(p.x)-.44,p.y+.15))/.53);
		rgb=mix(vec3(.30,.24,.48),vec3(1.,.83,.68),smoothstep(-.08,.01,p.y+.14*p.x));
		rgb=mix(rgb,INK,smoothstep(.84,.96,d));
		alpha*=.77*(1.-smoothstep(.95,1.,d));
	} else {
		vec2 p=abs(UV*2.-1.);
		float d=max(p.x,p.y)+min(p.x,p.y)*(seed>.55 ? 3.7 : .46);
		rgb=seed>.55 ? WHITE : (seed>.32 ? PINK : vec3(.46,.23,.20));
		rgb=mix(rgb,seed>.55 ? CYAN : INK,smoothstep(.62,.75,d));
		alpha*=1.-smoothstep(.86,1.,d);
	}
	rgb=mix(rgb,WHITE,.72*(1.-smoothstep(.0,.085,abs(progress-1.))));
	ALBEDO=rgb;
	EMISSION=rgb*.53;
	ALPHA=clamp(alpha,0.,1.);
}
