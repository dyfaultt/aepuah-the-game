// Projected footprint and curved ribbon. Jumping fighters also get a thin
// outline at contact height and elevation indicators at the arc endpoints.
shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled;
#include "res://action_air.gdshaderinc"
uniform vec4 tint : source_color;
uniform vec4 accent : source_color;
uniform float radius;
uniform float limit;
uniform float life;
uniform float age;
uniform float side;
uniform float altitude;
uniform int style;
// 0 timing cue, 1 hand/foot streak, 2 stomp, 3 music, 4 miasma,
// 5 digital, 6 generic, 7 time-scaled ground marker, 8 lingering aura, 9 outer guide.
varying flat float wall;
void vertex(){
	wall=VERTEX.z;
	float theta=(UV.x*2.-1.)*limit;
	float radial=UV.y;
	float y=.025;
	float front=radius;
	if (style>=2 && style<=6) {
		front=max(.01,radius*min(1.,age/.38));
	}
	if (style==7) {front=radius*min(1.,age/life);}
	if (wall>1.5) {
		y=air.z;
	} else if (wall>.5) {
		radial=1.;
		if (style==1) {
			// The point of contact is the end of the arc, not its center.
			float phase=(UV.x-.5)*side;
			float span=max(.02,sin(UV.x*3.141593));
			y=altitude+.47*phase+span*(.27+.18*side)+.42*span*(UV.y-.5);
			radial=1.-(.26*(1.-UV.y)*span);
		} else if (style==0 || style==7 || style==9) {
			y=UV.y*.055;
		} else {
			float crest=.78+.16*sin(theta*11.+age*8.)+.07*sin(theta*23.-age*7.);
			if(style==2)crest+=pow(.5+.5*cos(theta*21.),5.)*.62;
			if(style==3)crest=.88+.18*cos(theta*15.-age*17.);
			if(style==5)crest=.92+.07*sin(theta*12.);
			y=UV.y*altitude*crest+.02;
			radial=1.-.055*(1.-UV.y);
		}
	}
	VERTEX=wall>2.5?bracket(UV,wall,sin(limit)*radius,-cos(limit)*radius):
		vec3(sin(theta)*radial*front,y,-cos(theta)*radial*front);
}
void fragment(){
	float u=UV.x;
	float v=UV.y;
	float t=clamp(age/life,0.,1.);
	float fade=1.-smoothstep(.52,1.,t);
	float cut=abs(u-.5)*2.;
	float halo=.5+.5*sin(u*62.83185+age*9.);
	float grains=length(fract(FRAGCOORD.xy*.1785)-.5);
	float dots=1.-smoothstep(.21,.33,grains);
	vec3 main=tint.rgb;
	vec3 second=accent.rgb;
	vec3 white=vec3(1.,.97,.85);
	vec3 rgb=main;
	float alpha=0.;
	if(wall>1.5){
		float gap=radius*min(1.-v,(1.-cut)*v*limit);
		vec4 mark=air_mark(UV,wall,gap,main);
		alpha=mark.a;
		rgb=mark.rgb;
	} else if(wall<.5){
		float w=max(.005,.061/radius);
		float rim=smoothstep(1.-1.5*w,1.-.86*w,v);
		float tick=step(.68,fract(u*(style<=1?8.:42.)));
		float gap=radius*(1.-cut)*v*limit;
		float edge=(1.-smoothstep(.018,.046,gap))*step(0.08,v);
		if(style==9){
			alpha=rim*(.44+.56*tick);
		} else if(style==0 || style==1) {
			if(limit>3.14)edge=0.;
			float stripe=smoothstep(.04,.045,abs(v-t));
			alpha=(.13+.095*dots+.23*(1.-stripe))*v + .91*rim+.81*edge+.53*tick*step(.926,v);
			// An ink border keeps the far edge and both sides visible on paving.
			float line=(1.-smoothstep(.012,.029,abs(v-(1.-1.9*w))));
			if(limit<3.14)line=max(line,(1.-smoothstep(.009,.027,abs(gap-.065)))*step(.08,v));
			alpha+=.92*line;
			alpha*=ground_opacity()*(style==1?.68:1.);
			rgb=mix(main,white,rim*.33+edge*.18);
			rgb=mix(rgb,vec3(.028,.009,.056),.94*line);
		} else {
			float band=smoothstep(.89,.99,v);
			float inner=(1.-smoothstep(.004,.016,abs(v-.865)))*tick;
			alpha=.032+band*(.16+.15*dots)+.93*rim+.44*inner;
			rgb=mix(main,white,.5*rim);
			if(style==2){
				// Alternating radial cracks with a second, receding shock front.
				float seam=abs(fract(21.*u+.046*sin(38.*v)+.028*cos(77.*v))-.5);
				float split=(1.-smoothstep(.015,.075,seam))*smoothstep(.38,.88,v);
				float wake=1.-smoothstep(.015,.037,abs(v-.66+.22*t));
				alpha+=.54*split+.23*wake;
				rgb=mix(rgb,second,split);
			}
			if(style==3){
				float pulse=abs(v-.80-.033*sin(TAU*19.*u-age*25.));
				alpha+=.35*(1.-smoothstep(.006,.022,pulse));
				rgb=mix(rgb,second,1.-smoothstep(.02,.09,pulse));
			}
			if(style==4 || style==8){
				// Vapor rolls in opposite directions on the floor and rim.
				float mist=sin(TAU*7.*u+v*12.-age*2.3)+cos(v*24.+age*3.+sin(u*TAU*5.));
				float vapor=smoothstep(.18,1.74,mist)*smoothstep(.19,.71,v);
				alpha+=vapor*.15;
				rgb=mix(rgb,second,vapor*.68);
			}
			if(style==5){
				float circuit=abs(fract(u*32.+.5*floor(v*7.))-.5);
				float node=(1.-smoothstep(.065,.14,circuit))*step(.78,fract(v*7.));
				alpha+=.54*node;
				rgb=mix(rgb,second,node);
			}
			if(style==7)alpha=rim;
		}
	} else if(style==1) {
		float speed=side<0.?1.-u:u;
		float taper=smoothstep(.03,.32,v)*(1.-smoothstep(.96,1.,v));
		float streaks=step(.35,fract(9.*v+u*1.9));
		alpha=taper*smoothstep(t-.28,t+.09,speed)*(.72+.24*streaks);
		rgb=mix(second,main,smoothstep(.1,.7,v));
		rgb=mix(rgb,white,smoothstep(.74,.94,v));
	} else if(style>1 && style!=7 && style!=9) {
		float crest=smoothstep(.9,.96,v);
		float core=(1.-smoothstep(.02,.095,abs(v-.72)));
		float trail=1.-smoothstep(.0,.85,v);
		alpha=.14*trail+.055*dots+.08*halo+.41*crest+.21*core;
		rgb=mix(main,second,v*.56+.24*halo);
		if(style==2) {
			float a=fract(u*47.);
			float spikes=1.-smoothstep(.025,.18*(1.-v)+.08,abs(a-.5));
			alpha=.16*trail+.21*dots*trail+.53*spikes+.23*core;
		}
		if(style==3) {
			float bars=floor(u*96.);
			float level=.46+.19*sin(bars*.83-age*19.)+.21*cos(bars*1.31+age*14.);
			float meter=step(v,level)*step(.26,fract(u*96.))*step(.2,fract(v*10.));
			float staves=step(.81,fract(v*5.+halo*.17));
			alpha=.03+.22*meter+.39*staves+.18*crest;
		}
		if(style==4 || style==8) {
			float curl=.5+.5*cos((v+.1*halo)*19.-age*7.+u*37.7);
			alpha=trail*(.15+.13*dots)+.24*pow(curl,9.)+.08*crest;
		}
		if(style==5){
			vec2 circuit=fract(vec2(u*31.,v*4.));
			alpha=.075+.16*trail+.56*step(.89,max(circuit.x,circuit.y))+.25*crest;
		}
		rgb=mix(rgb,white,crest*.45+core*.22);
	}
	if(style==0)fade=1.;
	if(style==8)fade=(.87+.045*sin(age*4.))*smoothstep(0.,.14,age)*(1.-smoothstep(life-.34,life,age));
	ALBEDO=rgb;
	EMISSION=rgb*(wall>.5 ? .86:.5);
	ALPHA=clamp(alpha*fade,0.,1.);
}
