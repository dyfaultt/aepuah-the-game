// A short wake beneath the hem during the automated ascent.
shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled;
uniform float clock;

void vertex(){
	float x=2.*UV.x-1.;
	float t=UV.y;
	float curl=sin(8.*t-6.*clock+x);
	VERTEX=vec3(.42*x+.046*curl*t,.65-1.48*t,.48+.38*t+.07*curl);
}

void fragment(){
	float s=UV.x*13.;
	float t=UV.y;
	vec3 color=mix(vec3(.76,.018,.045),vec3(.95,.91,.84),mod(floor(s),2.));
	if(s<7. && t<.4){
		vec2 grid=vec2(t*15.,s*9./7.);
		float offset=mod(floor(grid.y),2.)*.5;
		vec2 p=vec2(fract(grid.x+offset),fract(grid.y))-.5;
		p.y*=.7;
		float a=mod(atan(p.x,-p.y)+.628319,1.256637)-.628319;
		float star=1.-smoothstep(.084,.12,length(p)*cos(abs(a)-1.256637));
		if(grid.x<offset || grid.x>6.-offset)star=0.;
		color=mix(vec3(.025,.052,.32),vec3(1.),star);
	}
	float fade=smoothstep(.09,.32,clock)*(1.-smoothstep(.56,1.10,clock));
	ALBEDO=color;
	ALPHA=.59*fade*smoothstep(0.,.05,t)*(1.-smoothstep(.5,1.,t));
}
