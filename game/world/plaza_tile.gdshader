shader_type spatial;
// One continuous glazed facing. UV.x wraps once around the basin.
void fragment(){
	vec2 q=vec2(UV.x*38.,(UV.y-.5)*.865);
	// Square clay tiles set on the bias with narrow cream mortar.
	vec2 uv=vec2(q.x+q.y,q.x-q.y);
	vec2 f=abs(fract(uv)-.5);
	float edge=max(f.x,f.y);
	float aa=clamp(fwidth(edge),.002,.12);
	float joints=smoothstep(.437-aa,.45+aa,edge);
	float seam=smoothstep(.491-aa,.5+aa,edge);
	float chip=fract(sin(dot(floor(uv),vec2(9.77,35.114)))*32546.73);
	vec3 orange=mix(vec3(.514,.052,.02),vec3(.862,.179,.019),chip);
	vec3 tile=mod(floor(uv.x)+floor(uv.y),2.)<1.?orange:vec3(.89,.32,.031);
	vec3 glaze=mix(tile,vec3(1.,.848,.575),joints);
	glaze=mix(glaze,vec3(.407,.203,.101),seam*.59);
	// Pinstripe and central yellow lozenge, bordered in bottle green.
	float medal=abs(fract(q.x+.50)-.5)+abs(q.y);
	float badge=1.-smoothstep(.16-aa,.16+aa,medal);
	glaze=mix(glaze,mix(vec3(1.,.65,.029),vec3(.006,.186,.115),smoothstep(.096-aa,.096+aa,medal)),badge);
	float slope=smoothstep(.38,.45,edge)*(1.-joints);
	NORMAL=normalize(NORMAL+vec3(.066,.12,0.)*slope);
	ROUGHNESS=.23+.29*seam;
	ALBEDO=glaze;
	SPECULAR=.65;
}
