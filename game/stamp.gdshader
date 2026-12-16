shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled, fog_disabled;
uniform float radius=50.;
uniform sampler2D fine : source_color,filter_linear_mipmap;
varying float opacity;
varying float depth_tint;
varying float lit;
varying float focus;
vec2 rotate_p(vec2 xy,float a){
    float c=cos(a),s=sin(a);
    return vec2(c*xy.x-s*xy.y,c*xy.y+s*xy.x);
}
void vertex(){
    vec4 p=INSTANCE_CUSTOM;
    vec3 eye=CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz;
    float eye_radius=length(eye.xz);
    float edge=radius-eye_radius;
    // Eddies pull a few of the closest sheets several metres ahead of
    // the front. Camera-relative arc coordinates avoid allocating a second
    // circumference of near-field sheets every time the radius changes.
    if (INSTANCE_ID<6) {
        float slot=float(INSTANCE_ID);
        float phase=fract(slot/6.+TIME*.103);
        vec2 n=eye.xz/max(.001,eye_radius);
        vec2 flow=vec2(n.y,-n.x);
        float travel=phase*31.-13.8;
        float inset=3.44+.18*sin(TIME*1.42+slot*2.1);
        float h=1.39+.42*sin(TIME*1.81+slot*1.51)+.009*travel*travel;
        vec2 arc=n*(radius-inset)+flow*travel;
        vec3 anchor=vec3(arc.x,h,arc.y);
        vec2 q=VERTEX.xy;
        float fold=.092*sin(q.y*9.7+q.x*2.36+TIME*3.2+slot*4.38);
        vec2 flat_p=rotate_p(q,.45+.22*sin(TIME*2.9+slot));
        vec3 face=normalize(eye-anchor);
        vec3 side=normalize(cross(vec3(0.,1.,0.),face+vec3(.0001,0.,0.)));
        vec3 up=cross(face,side);
        float bank=.53*sin(TIME*3.34+slot);
        vec3 sheet=side*flat_p.x+up*(flat_p.y*.83)+face*(fold+bank*flat_p.x+flat_p.y*.51);
        VERTEX=anchor+sheet*(.53+.07*p.x);
        float d=distance(eye,anchor);
        float glance=abs(dot(face,INV_VIEW_MATRIX[2].xyz));
        float safe_view=1.-smoothstep(.943,.986,glance);
        opacity=(1.-smoothstep(2.7,5.2,abs(travel)))*(1.-smoothstep(6.,11.,abs(edge)))*smoothstep(1.42,2.06,d)*safe_view*smoothstep(9.,23.,radius);
        lit=.95+.82*fold;
        focus=1.;
        depth_tint=.0;
    } else {
        float layer=clamp((p.a-.34)/.66,0.,1.);
        float offset=layer*layer*102.+sin(p.z*39.+TIME*1.75)*.92-.08;
        float y=fract(p.y+TIME*(.068+.092*p.z));
        float swirl=sin(y*TAU+TIME*.4+p.z*32.);
        float r=radius+offset+swirl*1.25;
        float a=p.x*TAU+(TIME*(3.8+p.z*4.)+2.*sin(y*9.+p.x*TAU))/max(6.,r);
        float h=y*(14.+16.*layer)-.56;
        float b=TIME*(1.36+1.17*p.z)+p.x*125.+y*2.;
        vec2 q=VERTEX.xy*(.58+.45*p.z+layer*.45);
        float bank=-.58+.37*sin(b);
        vec2 v=rotate_p(q,bank);
        float fold=.096*sin(TIME*4.3+q.y*8.6+q.x*4.8+p.z*47.);
        vec3 anchor=vec3(cos(a)*r,h,sin(a)*r);
        float d=distance(anchor,eye);
        float turn=b*.58;
        vec3 flip=vec3(cos(turn)*v.x,v.y,sin(turn)*v.x+fold);
        float fade_near=smoothstep(1.65,5.,d);
        VERTEX=anchor+flip*fade_near;
        opacity=fade_near*smoothstep(.01,.07,y)*(1.-smoothstep(.77,.97,y))*(1.-smoothstep(56.,91.,d));
        depth_tint=clamp(layer+.16+.34*smoothstep(18.,50.,d),0.,1.);
        lit=.83+.26*sin(b*1.68)+fold;
        focus=1.-smoothstep(3.,8.,d);
    }
}
void fragment(){
    vec2 uv=vec2(FRONT_FACING?UV.x:1.-UV.x,UV.y);
    vec3 paper=texture(fine,uv).rgb;
    // Tiny distant forms read as fine white leaves. Only the nearest carry
    // a strongly saturated scarlet stamp, preserving the size hierarchy.
    paper=mix(vec3(.98,.68,.82),paper,.17+.83*focus);
    vec3 shade=mix(vec3(1.,.98,.96),vec3(1.,.29,.49),depth_tint);
    ALBEDO=paper*shade*lit;
    EMISSION=paper*vec3(.22,.07,.1);
    ALPHA=opacity*(.99-.33*depth_tint);
}
