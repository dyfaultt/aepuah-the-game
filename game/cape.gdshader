// Anchored at the animated shoulders. The hem flares out with air speed,
// curls past the head on a dive and relaxes when the fighter hovers.
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform bool navy;
uniform float opacity = 1.;
uniform float clock;
uniform float rush;
uniform float dive;
uniform float sway;
varying float flute;

void vertex(){
	float s=UV.x*2.-1.;
	float v=UV.y;
	float drift=clock*7.-v*7.+s*1.6;
	float lengthwise=v*(1.25-.17*s*s+.04*cos(s*9.))*(.78+.22*opacity);
	float angle=.29+.40*rush+2.08*dive+.11*sin(drift)*v;
	flute=cos(12.*s+v*sin(2.6*clock+s*4.));
	float curl=(.014+.05*v)*flute+.049*v*v*sin(drift);
	float x=s*(.265+.32*v)-.29*sway*v*v+.044*v*sin(clock*4.-v*4.);
	float z=.094-.046*s*s+.152*smoothstep(0.,.16,v)+lengthwise*sin(angle)+curl*cos(angle);
	float y=.546-.025*s*s-lengthwise*cos(angle)+curl*sin(angle);
	VERTEX=vec3(x,y,z);
}

void fragment(){
	float x=abs(2.*UV.x-1.);
	float y=UV.y;
	float hem=min((1.-x)*.67,1.-y);
	float seam=1.-smoothstep(.018,.025,hem);
	float bars=1.-smoothstep(.014,.02,abs(y-.14+.115*x));
	vec3 trim=vec3(1.35,.64,.087);
	vec3 cloth=mix(vec3(.26,.003,.046),vec3(1.,.024,.039),y);
	float insignia;
	if(navy){
		trim=vec3(1.14,.96,.72);
		cloth=mix(vec3(.011,.012,.072),vec3(.03,.11,.52),y);
		vec2 p=vec2(x*.43,(.385-y)*1.27);
		float a=mod(atan(p.x,p.y)+.628319,1.256637)-.628319;
		insignia=1.-smoothstep(.048,.053,length(p)*cos(abs(a)-1.256637));
		float streak=step(.5,y)*(1.-smoothstep(.014,.022,abs(x-.118)));
		cloth=mix(cloth,vec3(1.,.019,.028),streak);
	}else{
		// Sunrise and two gilded bands above a split wing.
		vec2 p=vec2(x*.42,(y-.364)*1.28);
		insignia=(1.-smoothstep(.105,.111,length(p)))*step(y,.378);
		float chevron=abs(y-.513+.167*x);
		insignia=max(insignia,(1.-smoothstep(.014,.02,chevron))*step(x,.74));
		insignia=max(insignia,(1.-smoothstep(.009,.014,abs(y-.583+.167*x)))*step(x,.51));
	}
	vec3 tint=mix(cloth,trim,max(max(bars,seam),insignia));
	ALBEDO=tint*(.78+.17*flute+.04*sin(36.*UV.x+UV.y*2.));
	ALPHA=opacity*(1.-smoothstep(opacity,opacity+.42,y));
}
