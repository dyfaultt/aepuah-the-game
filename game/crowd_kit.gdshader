shader_type spatial;
render_mode cull_disabled;
#include "garment_fit.gdshaderinc"
#include "kit_fit.gdshaderinc"

void vertex(){
	if(!fit_kit(VERTEX,UV,UV2))VERTEX=vec3(0.);
	if(UV.x>.01)COLOR.rgb=kit.rgb*UV.x;
}
void fragment(){
	if(!FRONT_FACING)NORMAL=-NORMAL;
	float zone=-UV.y;
	float jersey=step(.9,zone)*(1.-step(2.99,zone));
	float wool=step(8.95,zone)*(1.-step(11.5,zone))*(1.-step(6.5,pressure.z));
	float pants=step(2.99,zone)*(1.-step(3.6,zone));
	float visor=step(3.6,zone)*(1.-step(5.,zone));
	vec2 p=(zone>.9 && zone<2.2)?vec2(UV2.x+.45*UV2.y,zone-1.25):UV2;
	float rib=cos(132.*p.y+1.6*sin(47.*p.x));
	float stitch=cos(p.x*501.+2.1*sin(480.*p.y))*cos(p.y*512.);
	float diagonal=cos(dot(p,vec2(430.,385.))+.31*sin(p.y*95.));
	float fade=1.-smoothstep(.0015,.008,max(fwidth(p.x),fwidth(p.y)));
	float edge=pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),3.);
	ALBEDO=COLOR.rgb*(1.+(jersey+wool)*(.056*rib+.23*stitch)*fade+.11*diagonal*pants*fade);
	EMISSION=edge*(.4+.63*visor)*vec3(.085,.057,.094);
	ROUGHNESS=.69+.19*(jersey+wool)+.08*pants-.29*visor;
	SPECULAR=.19+.22*visor;
}
