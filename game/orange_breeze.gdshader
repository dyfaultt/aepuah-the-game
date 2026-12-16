shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;
varying vec4 tint;
void vertex(){
	// A small camera-centered field wraps in world space. A player who turns
	// sees the same petals drifting behind them.
	vec4 r=INSTANCE_CUSTOM;
	float t=TIME*(.53+r.y*.29)+r.w*31.;
	float a=t*.82+r.x*5.77;
	vec3 stage=vec3(r.x*32.+t*.69+.65*sin(t),r.y*12.-t*.95,r.z*32.+sin(t*1.59)*.64);
	vec3 path=vec3(mod(stage.x-CAMERA_POSITION_WORLD.x+16.,32.)-16.,0.,mod(stage.z-CAMERA_POSITION_WORLD.z+16.,32.)-16.);
	path.y=mod(stage.y,12.);
	path.xz+=CAMERA_POSITION_WORLD.xz;
	float depth=distance(path,CAMERA_POSITION_WORLD);
	float fade=smoothstep(1.45,3.4,depth)*(1.-smoothstep(10.,15.9,depth))*smoothstep(.02,1.44,path.y)*(1.-smoothstep(7.3,11.9,path.y));
	vec2 v=VERTEX.xy;
	vec2 p=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*v;
	p.x*=.76+.23*sin(a*2.3);
	vec3 world=path+(INV_VIEW_MATRIX[0].xyz*p.x+INV_VIEW_MATRIX[1].xyz*p.y)*(.032+.075*r.z);
	tint=vec4(mix(vec3(1.67,.72,.131),vec3(1.1,.23,.74),step(.65,r.w)),fade*.76);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.);
}
void fragment(){
	vec2 p=(UV-.5)*vec2(1.77,1.05);
	float mask=1.-smoothstep(.24,.48,length(p));
	ALBEDO=tint.rgb;
	ALPHA=tint.a*mask;
}
