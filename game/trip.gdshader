shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform float t;
uniform float amount;
uniform bool fear;

void fragment(){
	vec2 p=(UV-.5)*vec2(1.78,1.);
	float radius=length(p);
	float angle=atan(p.y,p.x+.00001);
	float edge=smoothstep(.11,.84,radius);
	float ripple=sin(29.*radius-4.*t+2.*sin(6.*angle+1.6*t));
	vec2 wave=vec2(cos(18.*p.y+2.4*t),sin(p.x*15.+t*2.1));
	vec2 uv=SCREEN_UV+amount*edge*(.009*wave+.019*p*ripple);
	vec2 offset=p*edge*.018*amount;
	vec3 base=vec3(texture(scene,uv+offset).r,texture(scene,uv).g,texture(scene,uv-offset).b);
	float luma=dot(base,vec3(.22,.63,.15));
	vec3 result;
	if(fear){
		float fog=.5+.25*sin(4.*angle+3.*ripple)+.25*cos(36.*p.x+wave.y-t);
		result=mix(vec3(luma)*vec3(.48,.75,.65),vec3(.12,.013,.19),edge*.97);
		result+=vec3(.18,.62,.14)*fog*edge*edge;
		result+=vec3(.5,.02,.19)*smoothstep(.6,.95,radius)*max(0.,ripple);
	}else{
		vec3 tint=.5+.5*cos(2.9*t+10.*radius+2.*ripple+vec3(0.,2.1,4.2));
		result=mix(base,tint*(.38+1.1*luma),.15+.57*edge);
		result+=edge*pow(abs(ripple),10.)*tint*.35;
	}
	COLOR=vec4(mix(base,result,amount),1.);
}
