shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The lower lip stays on the playable boundary. A second wind layer twists
// against the outer veil, carrying light streaks up past the treetops.
varying vec3 local;
varying float arc_len;
varying float cycles;
void vertex(){
    local=VERTEX;
    VERTEX.xz*=1.+.016*smoothstep(-10.,3.,VERTEX.y);
    float r=length(MODEL_MATRIX[0].xyz);
    cycles=max(5.,round(r*.81));
    arc_len=UV.x*cycles;
}
float band(float x,float c,float w){
    return 1.-smoothstep(w*.15,w,abs(x-c));
}
void fragment(){
    float y=local.y+10.;
    float a=arc_len;
    float wind=a*6.283185-TIME*1.87;
    float wave=sin(UV.x*TAU*8.+TIME*.63+y*.81)*.37
        +.21*sin(UV.x*TAU*21.+y*1.46-TIME*.8);
    float w=y+wave*(.37+y*.075);
    float veil=1.-smoothstep(6.,19.6,w);
    float swirl=wind-y*2.04+.27*sin(y*1.28-wind*2.);
    float filament=.5+.5*sin(swirl+.43*sin(wind*2.+y*.74));
    float ribbon=.5+.5*cos(wind*2.-y*2.45+.46*sin(swirl));
    float sparks=pow(filament,16.)*.31+pow(ribbon,23.)*.43;
    float sweep=wind*.5+y*2.22-.23*sin(swirl);
    float streams=pow(.5+.5*sin(sweep),11.)*.71+pow(.5+.5*sin(sweep*3.0+1.7),23.)*.27;
    sparks+=streams*(.64+.36*sin(wind*3.-y));
    float floor_line=band(y,.14,.19)+.50*band(y,.45+.08*wave,.045);
    float shimmer=1.-smoothstep(.12,1.47,y);
    float dotfade=1.-smoothstep(.2,1.,fwidth(a)*22.+fwidth(y)*2.8);
    vec2 dots=vec2(a*22.-y*1.2,y*3.6+TIME*.17);
    float print_ink=(1.-smoothstep(.14,.31,length(fract(dots)-.5)))*dotfade;
    // Garnet core with blush highlights. Transparent between ribbons so
    // nearby silhouettes and collectibles are legible through the front.
    vec3 bright=vec3(1.,.05,.132);
    vec3 dark=vec3(.36,.0003,.028);
    vec3 dye=mix(dark,bright,.28+.24*sin(swirl)+.13*ribbon+.25*print_ink);
    float energy=sparks+.33*print_ink+.3*shimmer;
    ALBEDO=dye+vec3(1.,.148,.26)*energy;
    EMISSION=vec3(1.,.055,.22)*(floor_line*3.45+sparks*.75+.36*shimmer);
    float far_fade=1.-smoothstep(44.,147.,length(VERTEX));
    ALPHA=clamp(veil*far_fade*(.42+.15*ribbon+.21*print_ink+.24*sparks)+floor_line*.85+shimmer*.34,0.,1.);
}
