shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_back;
uniform float energy;
uniform float cracks;
uniform float spark;
uniform float breaking;
varying float seed;

vec2 random2(vec2 p){
	return fract(sin(vec2(dot(p,vec2(91.42,8.11)),dot(p,vec2(23.67,71.8))))*3784.12);
}
void vertex(){
	vec3 center=COLOR.rgb*2.-1.;
	seed=fract(dot(center,vec3(43.61,137.74,25.1)));
	float r=mix(.90,1.,energy)+.035*spark;
	VERTEX=mix(VERTEX,center,breaking*.89)*r;
	VERTEX+=center*(.45+seed*1.18)*breaking;
	VERTEX.y+=breaking*(.46-1.79*breaking);
}
void fragment(){
	vec3 n=normalize(NORMAL);
	float edge=1.-max(dot(n,normalize(VIEW)),0.);
	vec2 p=n.xy;
	float lines=0.;
	if(cracks>.001){
		// Two nearest irregular cells form continuous hairline fractures.
		vec2 q=p*3.7+.08*sin(p.yx*27.)+.024*sin(p*83.);
		vec2 cell=floor(q);
		vec2 d=fract(q);
		float first=8.;
		float second=8.;
		for(int x=-1;x<=1;x++){
			for(int y=-1;y<=1;y++){
				vec2 offset=vec2(float(x),float(y));
				vec2 point=offset+.13+.74*random2(cell+offset)-d;
				float distance2=dot(point,point);
				second=min(second,max(first,distance2));
				first=min(first,distance2);
			}
		}
		float path=min(length(p-vec2(.47,.3)),length(p+vec2(.43,.39))+.18);
		float width=.019+.046*cracks;
		lines=(1.-smoothstep(.0,width+min(.09,fwidth(second-first)),second-first))*smoothstep(path,path+.09,cracks*1.55);
	}
	vec3 tint=mix(vec3(.04,.64,1.),vec3(1.,.13,.055),smoothstep(.55,.97,cracks));
	float rim=smoothstep(.38,.98,edge);
	float shine=pow(max(0.,dot(n,normalize(vec3(-.51,.61,.63)))),66.);
	float white=clamp(shine+lines+spark*.56+rim*.64,0.,1.);
	vec3 ink=mix(tint,vec3(.9,1.,1.),white);
	ALBEDO=ink;
	EMISSION=ink*(.14+rim*.64+white*.53);
	float alpha=.10+.46*edge+.41*rim+.54*shine+.87*lines+.19*spark;
	ALPHA=clamp(alpha+breaking*.88,0.,1.)*energy*(1.-smoothstep(.12,.98,breaking+seed*.24));
}
