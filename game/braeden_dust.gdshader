shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

varying flat float fleck;
varying flat float opacity;
varying flat float phase;
varying flat float shade;

void vertex(){
	vec4 r=INSTANCE_CUSTOM;
	fleck=r.w;
	shade=r.z;
	float f=fract(r.y+TIME*(.35+.17*fleck));
	phase=TAU*r.x+f*3.4;
	float angle=TAU*r.x+f*1.23+.19*sin(phase+TIME*1.65);
	float radius=.29+.13*r.z+.21*sin(PI*f)+.075*fleck;
	vec3 dir=vec3(cos(angle),0.,sin(angle));
	vec3 p=dir*radius;
	p.y=.10+f*(.97+.46*r.z+.21*fleck)+.054*sin(phase+TIME*2.);
	vec4 eye=MODELVIEW_MATRIX*vec4(p,1.);
	float front=smoothstep(.06,.85,(mat3(MODELVIEW_MATRIX)*dir).z);
	float fade=smoothstep(.0,.17,f)*(1.-smoothstep(.53,1.,f));
	opacity=fade*(1.-.63*front)*smoothstep(.3,1.,-eye.z);
	float size=mix(.52+.29*f+.11*r.z,.015+.037*r.z,fleck);
	eye.xy+=VERTEX.xy*size*vec2(1.,.85);
	POSITION=PROJECTION_MATRIX*eye;
}

void fragment(){
	vec2 p=UV*2.-1.;
	float d=length(p);
	if(fleck>.5){
		// Bits of grime suspended in the haze.
		float glint=1.-smoothstep(.04,.33,length(p+vec2(.24,.27)));
		ALBEDO=mix(vec3(.037,.047,.004),vec3(.32,.48,.014),shade)+glint*vec3(.32,.39,.09);
		ALPHA=.64*opacity*(1.-smoothstep(.53,.9,d));
	}else{
		// Uneven, slowly rolling lobes dissolve into each other as they rise.
		float angle=atan(p.y,p.x);
		float edge=d+.081*sin(3.*angle+phase)+.05*sin(5.*angle-phase)+.032*sin(8.*angle+phase);
		float puff=1.-smoothstep(.18,.92,edge);
		float billow=1.-smoothstep(.54,.67,edge);
		float light=clamp(.48-.48*p.y+.25*sin(phase)+.16*shade,0.,1.);
		ALBEDO=mix(vec3(.067,.115,.007),vec3(.35,.58,.018),light);
		ALPHA=opacity*(.117*puff+.061*billow);
	}
}
