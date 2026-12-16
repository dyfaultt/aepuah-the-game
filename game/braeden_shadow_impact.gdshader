shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,fog_disabled;
uniform float impact_age=0.0;
uniform float damage_radius=3.6;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
void fragment(){
	vec2 p=(UV-.5)*42.0;
	float age=max(impact_age,0.0);
	float r=length(p);
	float n=noise(p*.63+vec2(age*2.0,-age))*0.65+noise(p*1.9-age)*0.35;
	float theta=atan(p.y,p.x);
	float ragged=sin(theta*13.0+age*5.0)*.23+sin(theta*21.0)*.12;
	float center=1.0-smoothstep(damage_radius*.55,damage_radius*1.23,r+(n-.5)*1.5);
	float radius=damage_radius+age*29.0;
	float band=abs(r-radius-ragged)-n*1.1;
	float wave=(1.0-smoothstep(.20,1.0+age*3.0,band))*step(0.0,impact_age);
	float smoke=wave*(.35+.65*n);
	float fade=1.0-smoothstep(.55,1.15,age);
	float approach=smoothstep(-.25,0.0,impact_age);
	ALBEDO=mix(vec3(.006,.003,.014),vec3(.19,.065,.31),smoke*.55);
	EMISSION=vec3(.11,.025,.18)*smoke*.28;
	ALPHA=clamp(center*.72+smoke*.82,0.0,.9)*fade*approach;
}
