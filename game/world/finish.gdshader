shader_type spatial;
// One instanced shader for the fit-out of a whole address. Materials read in
// metres on the dominant face; a 6 m wall and a drawer use the same grain.
uniform sampler2D patina : filter_linear_mipmap,repeat_enable;
uniform int override_kind = -1;
varying vec3 w;
varying vec3 side;
varying vec3 paint;
varying flat int kind;
varying flat float salt;
void vertex(){
	w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	side=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	paint=pow(max(COLOR.rgb,vec3(.003)),vec3(2.2));
	kind=override_kind>=0?override_kind:int(INSTANCE_CUSTOM.x+.5);
	salt=fract(dot(MODEL_MATRIX[3].xyz,vec3(12.34,8.29,4.727)));
}
float hash(vec2 st){
	vec3 a = fract(st.xyx * vec3(.1041,.091,.0967));
	a += dot(a,a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}
float joints(vec2 uv,float width){
	vec2 dist=abs(fract(uv)-.5);
	vec2 falloff=smoothstep(vec2(.5-width)-fwidth(uv)*.25,vec2(.5),dist);
	return max(falloff.x,falloff.y);
}
void fragment(){
	vec2 uv=abs(side.y)>.72?w.xz:vec2(abs(side.x)>.58?w.z:w.x,w.y);
	float close=1.-smoothstep(5.,23.,length(VERTEX));
	vec4 mottled=texture(patina,uv*.29);
	float grain=texture(patina,uv*1.38).b-.5;
	vec3 ink=paint*(.99+.12*(mottled.g-.5)+.082*grain);
	ROUGHNESS=.77;
	if(kind==1){
		vec2 plank=uv*vec2(.69,5.45);
		plank.x+=.46*floor(plank.y);
		float curl=texture(patina,vec2(.28,3.48)*uv+vec2(salt,.29*mottled.b)).r-.5;
		ink*=1.+.23*curl+.12*(hash(floor(plank))-.5)-.22*close*joints(plank,.019);
		ROUGHNESS=.52+.26*curl;
	}else if(kind==2){
		vec2 tile=uv*3.12;
		ink*=1.+.055*(hash(floor(tile))-.5);
		float grout=joints(tile,.024)*close;
		ink=mix(ink,vec3(.29,.26,.23),.69*grout);
		ROUGHNESS=.34+.33*grout;
	}else if(kind==3||kind==5){
		ink*=1.+close*(.33*grain+.034*sin(uv.x*583.)*sin(uv.y*493.));
		ROUGHNESS=.97;
		if(kind==5){RIM=.17;RIM_TINT=.61;}
	}else if(kind==4){
		ink*=1.+.08*(mottled.b-.5)+.08*grain;
		ROUGHNESS=.91;
	}else if(kind==6){
		METALLIC=.62;
		ROUGHNESS=.31+grain*.22;
	}else if(kind==7){
		EMISSION=paint*1.66;
	}else if(kind==8){
		vec2 p=uv*vec2(2.7,7.8);
		p.x+=.5*floor(p.y);
		ink=mix(ink*(.86+.21*hash(floor(p))),vec3(.56,.43,.35),.56*joints(p,.062)*close);
	}else if(kind==9){
		ROUGHNESS=.12;
		METALLIC=.42;
	}
	ALBEDO=ink;
	EMISSION+=ink*.106;
}
