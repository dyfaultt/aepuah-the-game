shader_type spatial;
// Hand-painted float and striped straw on a faded two-color brick wall.
uniform sampler2D patina : filter_linear_mipmap, repeat_enable;
varying vec2 wall;
const vec3 CREAM=vec3(.993,.826,.548);
const vec3 COLA=vec3(.253,.029,.027);
const vec3 CHERRY=vec3(.573,.044,.031);
const vec3 CITRON=vec3(1.,.576,.069);
const vec3 SEA=vec3(.014,.181,.185);

void vertex(){
	wall=(MODEL_MATRIX*vec4(VERTEX,1.)).zy;
}
void fragment(){
	vec2 p=(vec2(UV.x,1.-UV.y)-.5)*vec2(18.7,3.75);
	vec2 q=p-vec2(4.151,0.);
	vec3 color=CHERRY;
	if(p.y< -1.301 || p.y>1.481) color=COLA;
	if(abs(abs(p.x+3.642)-3.4)<1.217 && abs(abs(p.y-1.061)-.084)<.028) color=CITRON;
	float side=p.x-.331*p.y;
	if(side>1.91){
		color=SEA;
		if(side<2.041)color=CREAM;
		if(side<1.996)color=COLA;
		if(side<1.95)color=CITRON;
		// Painted medallion and radiating rays behind the glass.
		vec2 coin=p-vec2(6.943,.1);
		float r=length(coin);
		if(r<1.527 && sin(36.*atan(coin.y,coin.x))>.3)color=CITRON;
		if(r<1.255)color=CREAM;
		if(r<1.184)color=CHERRY;
		if(r<1.106)color=COLA;
		if(r<1.087)color=CHERRY;
		vec2 sun=q+vec2(0.,.116);
		r=length(sun);
		if(r<1.484)color=CREAM;
		if(r<1.426)color=mix(CITRON,vec3(.943,.238,.017),step(.18,sin(28.*atan(sun.y,sun.x))));
		// Footed glass with thick soda, narrow cream reflections and a rolled rim.
		float x=abs(q.x);
		float goblet=.41+.227*(q.y+.638);
		if(q.y> -1.38 && q.y<.404 && (x<goblet || (x<.464 && q.y< -1.15))){
			color=CREAM;
			if(x<goblet-.041 && q.y> -1.251)color=SEA;
			if(x<goblet-.099 && q.y> -1.139)color=COLA;
			if(q.x<0. && q.y>-.98 && x<goblet-.166)color=CHERRY;
			if(q.y> -1.142 && q.y<.286 && abs(x-.491*goblet)<.027)color=CITRON;
		}
		float straw=abs(q.x-.357*q.y-.209);
		if(q.y>.38 && q.y<1.557 && straw<.087)color=mix(CREAM,CHERRY,step(.15,sin(26.*(q.y-.55*q.x))));
		if(q.y>.38 && q.y<1.557 && abs(straw-.094)<.012)color=COLA;
		// Vanilla, sherbet and a cherry.
		vec2 scoop=q-vec2(.175,.687);
		if(length(scoop)<.466)color=COLA;
		if(length(scoop)<.436)color=CREAM;
		if(length(scoop-vec2(.032,.073))<.354)color=vec3(.957,.406,.122);
		if(length(q+vec2(.286,-.599))<.41)color=COLA;
		if(length(q+vec2(.286,-.599))<.377)color=CREAM;
		if(abs(length(q-vec2(.217,1.14))-.408)<.022 && q.x<.203 && q.y>1.061)color=COLA;
		if(length(q-vec2(-.189,1.07))<.19)color=COLA;
		if(length(q-vec2(-.189,1.07))<.167)color=CHERRY;
		if(length(q-vec2(-.243,1.132))<.054)color=CREAM;
		if(x<.791 && abs(q.y-.414)<.084)color=COLA;
		if(x<.754 && abs(q.y-.414)<.052)color=CREAM;
	}
	float edge=min(9.35-abs(p.x),1.875-abs(p.y));
	if(edge<.153)color=CREAM;
	if(edge<.071)color=COLA;
	vec2 uv=wall*vec2(2.85,6.76);
	uv.x+=.5*mod(floor(uv.y),2.);
	vec2 aa=clamp(fwidth(uv),vec2(.008),vec2(.42));
	vec2 joint=smoothstep(vec2(.464,.42)-aa*.5,vec2(.485)+aa*.5,abs(fract(uv)-.5));
	float wear=texture(patina,wall*.22).g*.435+texture(patina,wall*.79).r*.565;
	float chip=.153*max(joint.x,joint.y)+.75*smoothstep(.716,.823,wear);
	ALBEDO=mix(color,vec3(.754,.391,.192),chip)*(.789+.462*wear);
	ROUGHNESS=.927;
}
