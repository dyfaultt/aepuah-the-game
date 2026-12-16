shader_type spatial;
render_mode cull_disabled;
// UV coordinates run along the sheets, even where they fold over an edge.
// UV2 carries wear and seam occlusion. Vertex alpha enables stitched checks.
uniform sampler2D patina : filter_linear_mipmap,repeat_enable;
void fragment(){
	vec3 fibre=texture(patina,UV*vec2(5.91,4.62)).rgb;
	vec3 soil=texture(patina,UV*vec2(.61,.79)).rgb;
	float cloth=1.+.192*(fibre.b-.5)+.123*(soil.r-.5);
	vec3 pigment=pow(max(COLOR.rgb,vec3(.003)),vec3(2.2));
	vec2 grid=abs(fract(UV*vec2(4.14,4.78))-.5);
	float check=smoothstep(.31,.342,grid.x)+smoothstep(.31,.342,grid.y);
	float thread=max(smoothstep(.456,.49,grid.x),smoothstep(.456,.49,grid.y));
	float loose=1.-smoothstep(2.65,8.5,length(VERTEX));
	pigment=mix(pigment,pigment*vec3(.672,.55,.446),.38*check*COLOR.a);
	pigment=mix(pigment,vec3(.845,.642,.405),.31*thread*COLOR.a*loose);
	float wear=clamp((soil.g-.29)*1.41+(soil.b-.5)*.75+.215*(fibre.r-.5),.0,1.)*UV2.x;
	pigment=mix(pigment,pigment*vec3(.349,.181,.057),wear);
	vec2 m=UV-vec2(.627,.447);
	float patch=length(m*vec2(1.,1.41)+.38*(soil.xy-.5));
	float stain=(1.-smoothstep(.195,.274,patch+.105*(fibre.y-.5)))*UV2.x;
	pigment=mix(pigment,vec3(.135,.066,.018),stain*.753);
	ALBEDO=pigment*cloth*UV2.y;
	EMISSION=ALBEDO*.082;
	ROUGHNESS=.934;
	RIM=.195;
	RIM_TINT=.712;
	if(!FRONT_FACING)NORMAL=-NORMAL;
}
