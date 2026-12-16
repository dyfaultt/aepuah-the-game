shader_type spatial;
uniform float impact_age=0.0;
varying float fade;
void vertex(){
	float seed=INSTANCE_CUSTOM.r;
	float a=seed*6.28318;
	float speed=3.0+INSTANCE_CUSTOM.g*9.0;
	vec3 offset=vec3(cos(a)*speed*impact_age,max(0.0,(4.0+INSTANCE_CUSTOM.b*7.0)*impact_age-10.0*impact_age*impact_age),sin(a)*speed*impact_age);
	VERTEX+=inverse(mat3(MODEL_MATRIX))*offset;
	fade=1.0-smoothstep(.7,1.2,impact_age);
	VERTEX*=max(.001,fade);
}
void fragment(){
	ALBEDO=vec3(.045,.032,.055);
	ROUGHNESS=.9;
	EMISSION=vec3(.13,.025,.22)*.25;
}
