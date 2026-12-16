shader_type sky;
uniform vec3 horizon : source_color = vec3(0.99,0.87,0.72);
uniform vec3 zenith : source_color = vec3(0.04,0.29,0.83);
uniform vec3 cloudcolor : source_color = vec3(1.,0.99,0.97);
uniform float dusk = 0.;
// Baked geometric data, not sRGB. Light, coverage, cirrus and silver lining.
uniform sampler2D pacific : filter_linear_mipmap, repeat_enable;

float hash(vec2 p){
	vec3 k=fract(p.xyx*.1031);
	k+=dot(k,k.yzx+33.33);
	return fract((k.x+k.y)*k.z);
}
float noise(vec2 p){
	vec2 i=floor(p), u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
float hills(vec2 p){
	return noise(p)*.57+noise(p*2.37)*.245+noise(p*5.44)*.117+noise(p*13.9)*.048+noise(p*40.)*.02;
}
void sky(){
	vec3 d=normalize(EYEDIR);
	vec3 sun=LIGHT0_ENABLED ? LIGHT0_DIRECTION : normalize(vec3(.68,.6,.4));
	float viewdot=max(0.,dot(d,sun));
	float y=max(0.,d.y);
	// Sun-bleached marine layer, then a band of saturated blue above town.
	vec3 middle=mix(vec3(.115,.402,1.15),vec3(.39,.132,.59),dusk);
	vec3 air=mix(horizon,middle,smoothstep(-.05,.33,y));
	air=mix(air,zenith,smoothstep(.12,.88,y));
	vec3 warm=mix(vec3(1.,.79,.45),vec3(1.5,.46,.155),dusk);
	float core=pow(viewdot,510.);
	float scatter=pow(viewdot,12.);
	air+=warm*(scatter*.225+pow(viewdot,63.)*.59+core*1.72);
	air+=warm*3.6*smoothstep(.99968,.99978,viewdot);
	// The upper and lower decks shear past each other. Keep the seam
	// continuous at due south and fade the high veil out before the pole.
	// A slow reversing breeze keeps the cloud edge continuous on time rollover.
	float drift=.053*sin(TIME*(TAU/3600.));
	vec3 frost=mix(vec3(.84,.86,1.24),vec3(.96,.45,.70),dusk);
	if (y>.04 && y<.881) {
		float az=atan(d.x,-d.z)/TAU+.5;
		float elev=asin(y)*(.92599);
		vec2 st=vec2(az-drift,elev);
		vec4 mist=textureLod(pacific,st,AT_CUBEMAP_PASS ? 3. : 0.);
		if (!AT_CUBEMAP_PASS) {
			float veil=textureLod(pacific,vec2(az-drift*2.,elev),.5).b;
			air=mix(air,frost,veil*(.43+.23*scatter)*(1.-smoothstep(.835,.88,y)));
		}
		vec3 shade=mix(vec3(.31,.376,.862),vec3(.30,.07,.36),dusk);
		vec3 inner=mix(vec3(.74,.68,1.08),vec3(.86,.17,.33),dusk);
		vec3 pearl=cloudcolor*mix(vec3(1.39,1.28,1.22),vec3(1.63,1.27,.78),dusk);
		vec3 bank=mix(shade,inner,smoothstep(-.12,.48,mist.r));
		bank=mix(bank,pearl,smoothstep(.32,.91,mist.r));
		bank+=warm*(.15*scatter+mist.a*(1.12+scatter*.87)+core*.55);
		air=mix(air,bank,mist.g*smoothstep(.066,.243,y));
	}
	// Project the last few wisps in the tangent plane above the player.
	// A web swing looking straight up never sees a pinched texture pole.
	if (y>.68 && !AT_CUBEMAP_PASS){
		vec2 overhead=vec2(.313-drift*2.,.603)+d.xz*vec2(.123,.394);
		float feathers=textureLod(pacific,overhead,.5).b;
		air=mix(air,frost,feathers*.24*smoothstep(.68,.90,y));
	}
	// Aerial perspective separates the ridges. Break up long slopes with
	// weathered gullies and slant warm light across the exposed faces.
	if(!AT_CUBEMAP_PASS && d.y<.23){
		vec2 az=d.xz/max(.001,length(d.xz));
		for(int i=0;i<3;i++){
			float k=float(i);
			vec2 ridge=az*(6.+k*2.8)+vec2(18.1,8.91)*k;
			float high=1.-abs(2.*noise(az*2.3+k+.9)-1.);
			float crest=.015-.027*k+hills(ridge)*(.134+.069*high-.016*k);
			if (d.y<crest+.0022){
				float foot=1.-smoothstep(crest-.077,crest,y);
				vec3 range_color=mix(vec3(.094,.185,.433),vec3(.113,.039,.196),dusk);
				range_color=mix(range_color,horizon,.294-.115*k+.084*foot+.135*viewdot);
				// Offset the samples along the ridge to find the warm side
				// of each fold. Distant contours recede into the haze.
				vec2 tangent=vec2(-az.y,az.x);
				vec2 gully=ridge*3.6+vec2(-.6,.7)*noise(ridge*12.+y*13.);
				float bend=noise(gully*1.31+vec2(y*16.,-y*22.));
				vec2 uv=gully+tangent*(.28*bend+y*7.)+az*(y*16.);
				float slope=noise(uv+tangent*.35)-noise(uv-tangent*.35);
				float lit=smoothstep(.025,.49,-slope*dot(tangent,sun.xz));
				float rock=noise(uv*6.)-.5;
				range_color+=mix(vec3(.088,.060,.039),vec3(.116,.037,.02),dusk)*(lit+.39*rock)*(.38+.24*k);
				air=mix(air,range_color,1.-smoothstep(crest,crest+.0022,d.y));
			}
		}
	}
	COLOR=air;
}
