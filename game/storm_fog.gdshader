shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
uniform sampler2D depths : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 center;
uniform float radius;
uniform float immersion;
void vertex(){
    POSITION=vec4(VERTEX.xy,1.0,1.0);
}
// Integrate crimson haze only along the segment outside the safe cylinder.
// An intervening safe section punches a clear window through the downpour.
void fragment(){
    float z=textureLod(depths,SCREEN_UV,0.0).r;
    vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z,1.);
    vec3 view=v.xyz/v.w;
    vec3 dir=normalize(mat3(INV_VIEW_MATRIX)*view);
    vec2 start=CAMERA_POSITION_WORLD.xz-center;
    float horizontal=max(.001,length(dir.xz));
    vec2 axis=dir.xz/horizontal;
    float extent=min(length(view),154.)*horizontal;
    float w=dot(start,axis);
    float delta=max(0.,w*w-dot(start,start)+radius*radius);
    float root=sqrt(delta);
    float safe=clamp(-w+root,0.,extent)-clamp(-w-root,0.,extent);
    float depth=max(0.,extent-safe);
    float high=smoothstep(.16,.74,dir.y);
    float far_depth=depth*(1.-high*.88)*(1.-.81*smoothstep(35.,102.,safe));
    float impact=1.-exp(-far_depth*.069);
    float close=1.-exp(-depth*.43);
    float ripple=sin(7.*dir.y+dir.x*10.+dir.z*8.+TIME*1.1);
    vec3 pink=vec3(1.,.043,.21);
    vec3 crimson=vec3(.47,.001,.094);
    float outside=smoothstep(0.,13.,immersion);
    vec3 ink=mix(pink,crimson,clamp(.5*impact+.46*outside+.115*ripple,0.,1.));
    float vignette=smoothstep(.12,.78,length(SCREEN_UV-.5));
    ALBEDO=ink;
    ALPHA=min(.89,.10*close+.48*impact+outside*(.14+.26*vignette));
}
