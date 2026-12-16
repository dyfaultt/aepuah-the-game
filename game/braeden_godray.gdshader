shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled;
uniform float clock_time=0.0;
uniform vec4 color:source_color=vec4(.72,.83,.29,.065);
void fragment(){
	float edge=pow(max(0.0,1.0-abs(UV.x-.5)*2.0),1.6);
	float bands=.65+.35*sin(UV.x*63.0+UV.y*5.0+clock_time*.6);
	ALBEDO=color.rgb;
	EMISSION=color.rgb*.5;
	float facing=pow(abs(dot(normalize(NORMAL),normalize(VIEW))),2.0);
	ALPHA=color.a*edge*bands*sin(UV.y*3.14159)*facing;
}
