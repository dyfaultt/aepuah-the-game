shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform int state=0;
uniform sampler2D powers : source_color, filter_linear_mipmap;
varying float variation;
varying float distance_cam;
void vertex(){
    vec3 p=MODELVIEW_MATRIX[3].xyz;
    distance_cam=length(p);
    variation=dot(MODEL_MATRIX[3].xz,vec2(.431,2.309));
    float bob=.033*sin(TIME*2.+variation);
    if (state==3) p.y+=.19;
    else p.y+=state==0?-.45+bob:-.54+bob;
    p.z+=.22;
    POSITION=PROJECTION_MATRIX*vec4(p+vec3(VERTEX.xy,0.),1.);
}
float random(float x){return fract(414.97*fract(x*.1531)*fract(x*.6879));}
float star(vec2 p){
    vec2 v=abs(p);
    float d=sqrt(v.x)+sqrt(v.y);
    return 1.-smoothstep(.78,1.,d);
}
void fragment(){
    vec2 p=(UV-.5)*vec2(2.75,-2.5);
    float close=smoothstep(1.1,2.1,distance_cam);
    float pulse=sin(TIME*3.+variation);
    float lit=state==0?.31:.98;
    vec2 q=p-vec2(0.,state==0?.13:-.15);
    float angle=atan(q.y,q.x);
    float d=length(q);
    float wind=angle*6.5+.24*sin(TIME*1.57+.34*variation);
    float index=floor(wind);
    float draw=fract(wind)-.5;
    float len=.43+.77*random(index+4.);
    float rays=(1.-smoothstep(.002,.029+.04*(1.-d),abs(draw)))*(1.-smoothstep(.19,len,d));
    float falloff=exp(-d*4.8);
    float dust=0.;
    if (abs(p.x)<1.16 && p.y>-.33 && p.y<.84) for(int i=0;i<15;i++){
        float k=float(i);
        float a=random(variation+k*9.);
        float phase=fract(TIME*(.41+.34*a)+k*.754+variation);
        vec2 pos=vec2((a-.5)*(.87+phase*.96),phase*.89-.19);
        pos.x+=.08*sin(k+TIME*2.);
        float t=sin(phase*PI);
        float r=.008+t*(.028+.084*step(.58,a));
        dust+=star((p-pos)/r)*t;
    }
    float high=smoothstep(-.18,.14,q.y);
    float shafts=(rays+pow(max(0.,1.-2.1*abs(draw)),6.)*.39*exp(-d*2.35))*high;
    vec3 color=vec3(1.,.43,.024);
    float shine=(1.+pulse*.064)*falloff*lit;
    float alpha=shine*.85+shafts*lit+.83*dust+(1.-smoothstep(.0,.1,d))*.07;
    vec3 result=color*(2.9+shine*3.8+shafts*1.52)+vec3(1.8,1.7,1.2)*dust;
    if (state!=0 && state!=3) {
        vec2 under=(p+vec2(0.,.231))*vec2(1.6,8.6);
        float flash=1.-smoothstep(.1,1.,length(under));
        result+=vec3(2.,1.4,.17)*flash;
        alpha+=flash*.82;
    }
    // Chapter upgrades use the existing power badge at a distance. Up close
    // the collectible's exact icon takes over for item inspection.
    if(state==2) {
        vec2 icon=p*vec2(1.75,-1.75)+vec2(.5,.59);
        if(all(greaterThanEqual(icon,vec2(0.)))&&all(lessThanEqual(icon,vec2(1.)))){
            vec4 crest=texture(powers,(icon+vec2(2.,0.))/vec2(3.,4.));
            float a=crest.a*smoothstep(4.2,4.55,distance_cam);
            result=mix(result,crest.rgb*vec3(2.,1.65,.93),a);
            alpha=mix(alpha,1.,a);
        }
    }
    ALBEDO=result;
    ALPHA=clamp(alpha,0.,1.)*(.16+.84*close)*(1.-smoothstep(28.,60.,distance_cam));
}
