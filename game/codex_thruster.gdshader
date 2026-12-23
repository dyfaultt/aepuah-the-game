shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
instance uniform vec3 burn = vec3(0.); // clock, thrust, phase
// A tapered ribbon and a central flare. The powered part faces
// the camera around the joint's exhaust axis. All motion uses suit time.
void vertex() {
	vec3 trajectory = normalize((MODELVIEW_MATRIX*vec4(0.,-1.,0.,0.)).xyz);
	vec3 right = vec3(-trajectory.y,trajectory.x,0.);
	right = length(right) < .001 ? vec3(1.,0.,0.) : normalize(right);
	float glow = step(.5,VERTEX.z);
	vec3 tail = trajectory * (VERTEX.y * burn.y);
	vec3 local = mix(right*VERTEX.x+tail,vec3(VERTEX.x,VERTEX.y,0.),glow);
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX[3] + vec4(local,0.));
}
void fragment() {
	float phase = burn.x*30. + burn.z;
	float y = UV.y;
	float halo = step(1.5,UV.x);
	float x = (UV.x - 2.*halo)*2.-1.;
	float spread = .58 + .08*cos(phase-y*22.) + .052*sin(phase*1.31+y*45.);
	float width = abs(x+.048*y*sin(y*21.-phase*.72)) / max(.01,spread*pow(1.-y,.64));
	float flame = pow(1.-smoothstep(.0,1.5,width),2.) * (1.-smoothstep(.25,1.,y));
	float core = (1.-smoothstep(.20,.44,width))*(1.-smoothstep(.18,.79,y));
	float wave = .5+.5*sin(y*27.+phase*.32);
	vec3 color = mix(vec3(.02,.23,1.4),vec3(.03,1.2,1.5),wave);
	ALBEDO = mix(flame*color*1.58 + core*vec3(1.3,1.54,1.6), vec3(.06,.72,1.8),halo);
	float r = length(vec2(x,y*2.-1.));
	ALPHA = mix(1.,pow(max(0.,1.-r),2.),halo) * smoothstep(.01,.25,burn.y);
}
