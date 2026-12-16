shader_type spatial;
varying vec3 p;
varying float hot;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	hot=COLOR.a;
}
float hash(vec2 n){return fract(sin(dot(n,vec2(32.12,15.77)))*7114.35);}
void fragment(){
	vec2 uv=p.xz+vec2(.63*p.y,0.);
	float grain=hash(floor(uv*vec2(92.,358.)));
	float panel=hash(floor(uv*1.9));
	float amount=(1.-smoothstep(.01,.11,length(fwidth(uv))));
	ALBEDO=COLOR.rgb*(.88+.14*panel+.17*grain*amount);
	ROUGHNESS=.44+grain*.16;
	METALLIC=.53;
	EMISSION=COLOR.rgb*(hot*hot*5.+.057);
}
