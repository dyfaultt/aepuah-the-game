// The unit circle or square is the gameplay edge. A short upright rim keeps
// the windup readable even when the camera sees an airborne mark edge-on.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://action_air.gdshaderinc"
uniform bool preview;
uniform vec4 tint : source_color;
uniform bool square;
uniform bool shark;
uniform bool frost;
uniform float charge;
uniform float flash;
uniform float opacity;
varying vec2 coord;
varying float rim;
varying float height;
const vec3 INK=vec3(.013,.006,.05);

void vertex() {
	coord = VERTEX.xz;
	rim = UV.x;
	height = UV.y;
	if(rim>2.5){
		float x=square?1.:.707107;
		VERTEX=vec3((rim<3.5?-1.:1.)*(x-.16*coord.x),mix(max(air.z,air.x),air.y,height),-x)*air.w;
	}else if(rim>1.5)VERTEX.y=air.z;
	else VERTEX.y *= (preview?.12:.23) + .14 * charge + .38 * flash;
}

float dot_at(vec2 p,vec2 c,float size) {
	return 1. - smoothstep(size-.014, size, length(p-c));
}

float badge(vec2 p) {
	p.x=abs(p.x);
	if(frost){
		float a=atan(p.y,p.x+.0001);
		float r=length(p);
		float spoke=abs(sin(3.*a))*r;
		return (1.-smoothstep(.04,.058,spoke))*(1.-step(.4,r));
	}
	if(shark){
		float fin=smoothstep(-.14,-.12,p.y + .27 - p.x*1.44);
		float surf=1.-smoothstep(.022,.047,abs(p.y-.24-.041*cos(20.*p.x)));
		return max((1.-smoothstep(.12,.14,p.y))*fin,surf*step(p.x,.38));
	}
	float pad=dot_at(p,vec2(.074,.133),.136);
	pad=max(pad,dot_at(p,vec2(0.,.044),.112));
	float toes=max(dot_at(p,vec2(.1,-.168),.09),dot_at(p,vec2(.266,-.05),.084));
	return max(pad,toes);
}

void fragment() {
	vec2 p=coord;
	float r=square?max(abs(p.x),abs(p.y)):length(p);
	float a=atan(p.y,p.x+.0001);
	float tick=step(.18,cos(a*16.+charge*2.));
	vec3 color=mix(tint.rgb,vec3(1.),.18*flash);
	float alpha;
	if (rim>2.5){
		float span=air.y-max(air.z,air.x);
		float end=1.-smoothstep(.035,.084,span*min(height,1.-height));
		float dash=step(.43,fract(span*height*3.8))*step(p.x,.41);
		alpha=max(dash*.83,end)*air.w;
		color=mix(INK,color,step(.14,p.x));
	}else if(rim>1.5){
		if(r>1. || air.w<.01)discard;
		float edge=1.-smoothstep(.034,.078,1.-r);
		float line=1.-smoothstep(.088,.129,1.-r);
		color=mix(INK,color,edge);
		float icon=badge(p);
		color=mix(color,vec3(1.),icon);
		alpha=(line+.09+.85*icon)*air.w*(1.-.68*step(air.z,air.x));
	}else if (rim>.5) {
		float glow=smoothstep(.84,.98,height);
		color=mix(color,vec3(1.),.54*glow);
		alpha=(.31+.25*flash)*(1.-height)+glow*(.54+.23*tick);
	} else {
		float edge=1.-r;
		float dark=1.-smoothstep(.034,.055,abs(edge-.096));
		float outline=1.-smoothstep(.023,.052,abs(edge-.023));
		float hatch=tick*(1.-smoothstep(.024,.034,abs(edge-.195)));
		float pulse=1.-smoothstep(.025,.104,abs(r-.8*charge));
		float icon=badge(p);
		color=mix(color,vec3(1.),min(1.,hatch+.62*outline+.5*pulse+icon));
		color=mix(color,INK,dark);
		alpha=(preview?.10:.26)+.16*flash+.28*pulse+.61*hatch+icon+dark+outline;
		if(r>1.)discard;
	}
	// In the air the paw and footprint stay on the ground. Only a thin
	// broken line traces the upper plane, leaving the rival's face clear.
	if(rim<1.5) {
		float edge=step(.955,r);
		float trace=.46*edge*mix(.16,1.,tick)*(1.-step(.5,rim));
		alpha=mix(alpha,trace,air.w);
	}
	ALBEDO=color;
	EMISSION=color*(.28+.29*flash);
	ALPHA=clamp(alpha,0.,1.)*opacity;
}
