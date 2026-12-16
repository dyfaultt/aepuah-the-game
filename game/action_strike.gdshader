// These lanes and discs share the elevation marks used by the swing arcs.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://action_air.gdshaderinc"

uniform vec4 tint : source_color;
uniform vec4 accent : source_color;
uniform float radius;  // Maximum forward reach, including an offset circle.
uniform float limit;
uniform float width;   // Half-width of a straight or radius of a disc.
uniform float life;
uniform float age;
uniform float side;
uniform float altitude;
uniform int style;
uniform int fighter;
uniform bool lane;
uniform bool finish;
uniform float flight;
uniform vec4 toss; // Release and landing heights, arc lift, normalized start.
varying flat float raised;
const vec3 INK=vec3(.019,.009,.058);
const vec3 PAPER=vec3(1.,.98,.85);

void vertex(){
	raised=VERTEX.z;
	float u=UV.x;
	float v=UV.y;
	float t=clamp(age/life,0.,1.);
	float h=.023;
	float edge=width*v;
	if (raised>2.5) {
		float extent=lane?width:width*.707107;
		VERTEX=bracket(UV,raised,extent,lane?-radius:-extent);
	} else if (raised>1.5) {
		float arc_phase=clamp((u-toss.w)/max(.01,1.-toss.w),0.,1.);
		h=lane && toss.z>0.?mix(toss.x,toss.y,arc_phase)+sin(PI*arc_phase)*toss.z:air.z;
		if(lane) VERTEX=vec3((v*2.-1.)*width,h,-u*radius);
		else VERTEX=vec3(sin(u*TAU)*edge,h,-cos(u*TAU)*edge);
	} else if (raised>.5) {
		if (style==0 || (fighter==0 && finish && lane)) {
			// No extra ribbon during wind-up or on the thrown weight.
			VERTEX=vec3(0.);
		} else if(lane) {
			float arc=sin(PI*u);
			float bend=fighter==1?.11*sin(u*TAU*2.-age*11.):0.;
			float path=(fighter==3?.35*width*side*arc:.0)+(v-.5)*width*.61;
			h=altitude+arc*(.12+.41*(v-.5))+bend;
			VERTEX=vec3(path,h,-radius*u);
		} else {
			float a=u*TAU;
			float top=sin(PI*t);
			float wobble=sin(a*5.+t*6.);
			edge=width*(1.-.18*(1.-v))*(.76+.24*smoothstep(0.,.31,t));
			if (fighter==1) {
				h=altitude+.32+.21*wobble+(.25+.25*top)*(v-.5);
			} else if (fighter==2) {
				float spikes=pow(.5+.5*cos(a*17.),5.);
				h=max(0.,altitude-(finish?.58:.96))+v*(.69+.22*wobble+.55*spikes)*(.75+.46*top);
			} else {
				h=max(0.,altitude-1.15)+v*(.87+.26*wobble)*(.91+.3*top);
			}
			VERTEX=vec3(sin(a)*edge,h,-cos(a)*edge);
		}
	} else if(lane) {
		VERTEX=vec3((v*2.-1.)*width,h,-u*radius);
	} else {
		VERTEX=vec3(sin(u*TAU)*edge,h,-cos(u*TAU)*edge);
	}
}

float band(float d,float size) {
	return 1.-smoothstep(.55*size,size,abs(d));
}
void fragment(){
	float u=UV.x;
	float v=UV.y;
	float t=clamp(age/life,0.,1.);
	float fade=style==0?1.:1.-smoothstep(.43,1.,t);
	float dots=1.-smoothstep(.19,.30,length(fract(FRAGCOORD.xy/5.4)-.5));
	vec3 rgb=tint.rgb;
	float alpha=.0;
	float glow=.46;
	float lateral=abs(2.*v-1.);
	float edge=lane?min(min(u,1.-u)*radius,(1.-lateral)*width):(1.-v)*width;
	if(raised>1.5) {
		vec4 mark=air_mark(UV,raised,edge,tint.rgb);
		alpha=mark.a;
		rgb=mark.rgb;
	} else if (raised<.5) {
		float trim=1.-smoothstep(.023,.057,edge);
		float shadow=band(edge-.081,.046);
		float phase=lane?u:v;
		float front=style==0?t:(fighter==0 && finish && lane?clamp(age/max(.001,flight),0.,1.):min(1.,t*2.));
		float flash=band(phase-front,.067);
		float motif=.0;
		if (lane) {
			// The tips of the arrows point in the direction of travel.
			float tick=fract((u*radius+.45*lateral)*1.23-.36*t)-.5;
			motif=band(tick,.094)*(1.-smoothstep(.42,.56,lateral));
			motif+=step(.66,lateral)*step(.54,fract(u*radius*3.));
		} else {
			float marks=step(.52,fract(24.*u-.9*t));
			motif=marks*band(v-.845,.057)+band(v-.24,.038);
			motif+=step(.96,cos(u*TAU*4.))*smoothstep(.10,.23,v)*(1.-smoothstep(.24,.52,v));
			if(fighter==2 && finish){
				float crack=fract(u*13.+.06*sin(21.*v)+.023*cos(47.*v));
				motif+=step(crack,.14*(1.-v));
			}
		}
		float line=clamp(motif*.63+flash*.79,0.,1.);
		rgb=mix(rgb,PAPER,min(1.,line*.72+trim*.46));
		rgb=mix(rgb,INK,shadow);
		alpha=.10+.08*dots+.19*motif+.32*flash+.91*trim+.87*shadow;
		alpha*=ground_opacity()*(style==1?.75:1.);
	} else {
		glow=.86;
		float pulse=sin(u*TAU*3.-age*21.);
		float envelope=band(v-.5,.55);
		float stripes=step(.41,fract(v*7.-u*1.41+t));
		rgb=mix(tint.rgb,accent.rgb,v*.65+.14*pulse);
		if(lane){
			float moving=1.-smoothstep(.58,1.,t+(1.-u)*.31);
			float core=band(v-.5,.13);
			alpha=(.68+.29*stripes)*envelope*moving;
			rgb=mix(rgb,PAPER,core);
		} else if(fighter==1){
			// Music staff circles the dancer.
			float staff=step(.57,fract(5.*v+.2*pulse));
			alpha=.12+.45*staff+.10*pulse;
			rgb=mix(rgb,PAPER,.78*band(v-.90,.11));
		} else if(fighter==2){
			float curl=sin(v*11.+u*TAU*8.-age*15.);
			alpha=.11+.16*(1.-v)+.09*dots+.19*step(.36,curl)+.25*step(.88,v);
			rgb=mix(rgb,PAPER,.55*step(.91,v));
		} else {
			vec2 cell=fract(vec2(u*31.-2.*t,v*4.));
			float lattice=step(.86,max(cell.x,cell.y));
			alpha=.08+.43*lattice+.12*(1.-v)+.28*step(.94,v);
			rgb=mix(rgb,PAPER,step(.94,v));
		}
	}
	ALBEDO=rgb;
	EMISSION=rgb*glow;
	ALPHA=clamp(alpha*fade,0.,1.);
}
