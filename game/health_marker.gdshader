shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled, shadows_disabled;
instance uniform vec3 team;
instance uniform vec3 meter;

void fragment(){
	// The same silhouette and left edge as the player meter, in one surface.
	float x = (UV.x-.035*(1.-UV.y))/.965;
	float y = abs(UV.y-.5);
	if(x<0. || x>1.)discard;
	vec3 ink=vec3(.009,.010,.034);
	vec3 pulse=meter.z<0. ? vec3(1.25,.022,.052) : vec3(.06,1.67,.19);
	float strength=abs(meter.z);
	vec3 color=mix(ink,pulse,.39*strength);
	if(y<.32 && x>.022 && x<.978){
		float amount=(x-.022)/.956;
		color=vec3(.047,.055,.14);
		if(amount<meter.y)color=vec3(1.72,1.08,.017);
		if(amount<meter.x){
			color=mix(team*1.22,pulse,strength);
			color+=vec3(.21)*step(UV.y,.29);
		}
	}
	ALBEDO=color;
}
