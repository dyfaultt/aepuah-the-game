shader_type spatial;
// Both levels share the same water surface. All coordinates are local metres.
uniform float dusk = 0.;
uniform sampler2D patina : filter_linear_mipmap, repeat_enable;
varying vec3 p;
varying vec3 enamel;
void vertex(){
	p=VERTEX;
	enamel=pow(COLOR.rgb,vec3(2.2));
}
void fragment(){
	if(p.y<.77){
		ALBEDO=enamel;
		EMISSION=enamel*(.77+1.85*dusk);
		ROUGHNESS=.274;
	}else{
		float r=length(p.xz);
		float phase=TIME*1.75;
		vec2 q=p.xz;
		vec2 ripple=texture(patina,q*.51+vec2(.034,-.056)*TIME).rg-.5;
		ripple+=texture(patina,q*.34+vec2(.041,.046)*TIME).gb-.5;
		float d=r-(p.y<1. ? 1.68 : .63);
		float froth=1.-smoothstep(.01,.27,abs(d+.16*ripple.x));
		float edge=1.-smoothstep(.012,.153,abs(r-(p.y<1. ? 3.61 : 1.34)));
		// Ripples travel away from the stream impact in both directions.
		float wave=sin(abs(d)*28.-phase*3.1+ripple.y*1.97);
		float rings=smoothstep(.74,1.,wave)*exp(-abs(d)*1.9);
		vec3 n=normalize(vec3(ripple.x,.88,ripple.y)+vec3(q.x,0.,q.y)*(.033*wave));
		NORMAL=normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*n);
		float glint=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
		float flecks=smoothstep(.07,.52,ripple.y+.27*ripple.x);
		vec3 base=mix(vec3(.009,.256,.336),vec3(.013,.63,.64),clamp(.64+ripple.x*.77,0.,1.));
		float foam=clamp(.49*rings+(froth+.36*edge)*(.46+1.44*flecks)+.38*flecks,0.,1.);
		base=mix(base,vec3(.81,.996,1.),foam);
		float side=atan(q.x,q.y+.0001);
		vec3 lamp=.52+.48*cos(vec3(0.,2.09,4.19)+3.*side+.24*phase);
		float glow=.58+.49*cos(12.*side+.7*ripple.y);
		vec3 color=mix(vec3(.035,.103,.153),lamp*lamp*vec3(1.4,1.25,1.39),dusk);
		ALBEDO=base*.78;
		ROUGHNESS=.192;
		SPECULAR=.7;
		EMISSION=base*(.11+.44*glint)+color*(.21+glow*exp(-abs(d)*.96))+vec3(.24,.34,.4)*foam;
	}
}
