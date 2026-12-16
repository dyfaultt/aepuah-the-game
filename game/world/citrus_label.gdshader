shader_type spatial;
// West Plaza end wall. The painted fruit, sunrise and citrus groves
// follow the mortar bond and weathering on the adjacent brick.
uniform sampler2D patina : filter_linear_mipmap, repeat_enable;
varying vec2 wall;
const vec3 GREEN=vec3(.007,.121,.109);
const vec3 JADE=vec3(.044,.329,.155);
const vec3 CREAM=vec3(1.,.786,.419);

void vertex(){
	wall=(MODEL_MATRIX*vec4(VERTEX,1.)).zy;
}

vec3 leaf(vec2 q,vec2 dir,vec3 under) {
	vec2 p=vec2(dot(q,dir),dot(q,vec2(-dir.y,dir.x)));
	float mid=p.y-.097+.081*p.x*p.x;
	float bound=abs(mid)+.373*p.x*p.x;
	vec3 paint=mid<0.?GREEN:JADE;
	if(abs(mid)<.024)paint=CREAM;
	return mix(under,paint,1.-smoothstep(.468,.482,bound));
}

vec3 fruit(vec2 p,float n,vec3 under) {
	float d=length(p*vec2(.98,1.));
	vec3 paint=vec3(.92,.069,.008);
	paint=mix(paint,vec3(1.,.242,.009),smoothstep(.063,.101,.84-length(p-vec2(-.157,.224))+.19*n));
	if(length(p+vec2(.372,-.489))<.384)paint=vec3(1.,.494,.026);
	if(length((p-vec2(-.511,.671))*vec2(.575,1.))<.062)paint=CREAM;
	if(d>.938)paint=vec3(.493,.054,.005);
	if(d>.969)paint=CREAM;
	return mix(under,paint,1.-smoothstep(.988,1.,d));
}

void fragment(){
	vec2 p=(vec2(UV.x,1.-UV.y)-.5)*vec2(18.73,5.85);
	vec3 grit=texture(patina,wall*.673).rgb;
	float wear=texture(patina,wall*.19).r;
	vec2 sun=p-vec2(-4.391,-1.414);
	float a=atan(sun.y,sun.x);
	vec3 paint=mix(vec3(.023,.38,.459),vec3(.422,.714,.487),smoothstep(-.8,.8,sin(a*28.)));
	if(length(sun)<1.879)paint=CREAM;
	if(p.y<-.643+.36*sin(p.x*1.317)+.151*sin(p.x*.48)+.097*sin(p.x*3.31)){
		paint=vec3(.055,.228,.303);
	}
	if(p.y< -1.28+.321*sin(p.x*.84)){
		float stripes=sin(sun.x*4.25/(1.+abs(sun.y)));
		paint=mix(GREEN,JADE,step(.1,stripes));
	}
	// Sign painter's reserved panel and gold hairline.
	if(p.x> -2.464){
		paint=GREEN;
		if(abs(abs(p.y)-1.326)<.032&&p.x>-.757&&p.x<7.652)paint=CREAM;
	}
	paint=leaf((p-vec2(-6.355,1.594))*.715,vec2(-.938,.347),paint);
	paint=leaf((p-vec2(-4.664,1.708))*.791,vec2(.828,.562),paint);
	paint=leaf((p-vec2(-2.715,1.077))*.615,vec2(.945,.327),paint);
	paint=leaf((p-vec2(-1.904,-1.611))*.693,vec2(.971,-.232),paint);
	paint=leaf((p-vec2(-7.576,-1.291))*.739,vec2(-.791,-.611),paint);
	paint=fruit((p-vec2(-6.293,-.326))*.581,grit.x,paint);
	paint=fruit((p-vec2(-3.625,-.772))*.713,grit.y,paint);
	float frame=min(9.365-abs(p.x),2.925-abs(p.y));
	if(frame<.228)paint=CREAM;
	if(frame<.102)paint=GREEN;
	vec2 tile=wall*vec2(2.85,6.76);
	tile.x+=.5*mod(floor(tile.y),2.);
	vec2 aa=clamp(fwidth(tile),vec2(.008),vec2(.42));
	vec2 joint=smoothstep(vec2(.464,.42)-aa*.5,vec2(.485)+aa*.5,abs(fract(tile)-.5));
	float scuff=clamp(.136*max(joint.x,joint.y)+.642*smoothstep(.721,.864,wear*.5+grit.g*.5),0.,1.);
	ALBEDO=mix(paint,vec3(.652,.224,.103),scuff)*(.74+.31*grit.b+.26*wear);
	ROUGHNESS=.91;
}
