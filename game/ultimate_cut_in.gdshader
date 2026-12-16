shader_type canvas_item;
render_mode unshaded;
uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform vec2 focus;
uniform float zoom;
uniform vec4 tint : source_color;
uniform vec4 accent : source_color;
uniform float age;
const vec3 INK=vec3(.047,.052,.155);
const vec3 PAPER=vec3(1.,.978,.886);
const vec3 YELLOW=vec3(1.,.892,.132);

// Work in the same canvas coordinates as the minimap, independent of DPI.
float jitter(float i) {return fract(sin(i*59.239+3.73)*18262.369);}
vec4 edge_streaks(vec2 pos) {
	vec2 p=pos/vec2(720.,405.)-1.;
	float edge=max(abs(p.x),abs(p.y));
	float ray=atan(p.y,p.x)*43.;
	float seed=jitter(floor(ray));
	float start=.74+.125*seed+.16*fract(age*2.6+seed*7.);
	float front=smoothstep(start,start+.136,edge);
	float width=front*(.034+.123*seed);
	float ink=1.-smoothstep(width,width+.03,abs(fract(ray)-.5));
	vec3 color=mix(tint.rgb,PAPER,step(.32,seed));
	return vec4(color,.22*front*ink);
}

// Alternate the two roster colors with a light streak at the leading edge.
vec3 spectrum(float along, float across) {
	float stripe=abs(along)*.0066+across*.0054;
	vec3 color=mix(tint.rgb,accent.rgb,smoothstep(.28,.65,stripe));
	color=mix(color,tint.rgb,smoothstep(.72,1.08,stripe));
	color=mix(color,mix(tint.rgb,PAPER,.6),smoothstep(1.15,1.31,stripe));
	return mix(color,accent.rgb,smoothstep(1.32,1.57,stripe));
}

vec4 cut_in(vec2 pos) {
	// Orthogonal coordinates along a sash from (1200,0) to (1440,240).
	// Both ends extend beyond the viewport at rest.
	vec2 delta=pos-vec2(1320.,120.);
	float along=(delta.x+delta.y)*.70710678;
	float across=(delta.y-delta.x)*.70710678;
	float enter=smoothstep(.0,.205,age);
	float leave=smoothstep(.755,1.,age);
	float travel=leave+enter-1.;
	float rail=abs(across);
	float margin=48.-rail;
	float tip=260.-abs(along-across*.43-520.*travel);
	float blade=min(2.-abs(rail-52.),tip+9.);
	float intensity=smoothstep(-.8,.8,max(min(margin,tip),blade));
	vec3 ink=across<0.?tint.rgb:accent.rgb;
	if (margin>=0. && tip>=0.) {
		float shift=along-250.*travel;
		vec3 fill=spectrum(shift,across);
		float dot_mask=1.-smoothstep(.13,.22,length(fract(delta*.16)-.5));
		fill=mix(fill,INK,.2*dot_mask);
		float motion=fract((shift+across*.25)/143.-age*1.56);
		float dash=step(.78,fract(across*.15))*smoothstep(.1,.95,motion);
		fill=mix(fill,PAPER,dash*.5);
		// The photo slides on the same diagonal, keeping the face upright.
		vec2 slide=vec2(1.)*(travel*176.7767+(age-.42)*5.);
		float scale=zoom*(1.+.047*age+.11*(1.-enter));
		vec2 photo=focus+(delta-slide)/scale;
		vec3 art=texture(sheet,photo/vec2(textureSize(sheet,0))).rgb;
		float vignette=length((delta-slide)/vec2(107.,98.));
		float mask=1.-smoothstep(.74,.99,vignette);
		ink=mix(fill,art,mask);
		// A brief narrow glint travels along the cut.
		float sheen=1.-smoothstep(1.,15.,abs(along-mix(-195.,220.,smoothstep(.12,.6,age))));
		ink=mix(ink,PAPER,sheen*.23);
		vec3 trim=mix(tint.rgb,accent.rgb,smoothstep(-72.,72.,along));
		trim=mix(trim,YELLOW,step(126.,abs(along)));
		float border=min(margin,tip);
		ink=mix(trim,ink,smoothstep(5.5,6.5,border));
		ink=mix(PAPER,ink,smoothstep(4.,5.,border));
		ink=mix(INK,ink,smoothstep(2.,3.,border));
	}
	return vec4(ink,intensity);
}

void fragment() {
	vec2 pos=UV*vec2(1440.,810.);
	vec2 edge=abs(UV*2.-1.);
	float fade=smoothstep(0.,.09,age)*(1.-smoothstep(.72,1.,age));
	vec4 layer=vec4(0.);
	if (max(edge.x,edge.y)>.73) layer=edge_streaks(pos);
	if (pos.x>1120. && pos.y<320.) {
		vec4 portrait=cut_in(pos);
		layer=mix(layer,vec4(portrait.rgb,1.),portrait.a);
	}
	COLOR=vec4(layer.rgb,layer.a*fade);
}
