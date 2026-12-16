shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
    float metal=smoothstep(.17,.51,COLOR.a);
    vec3 pigment=COLOR.rgb;
    vec3 n=normalize(NORMAL);
    vec3 refl=reflect(-VIEW,n);
    float glint=pow(.5+.5*cos(7.*refl.y+3.*refl.x+10.*p.x+4.*p.z),6.);
    float line=p.x+.47*p.z;
    float ring=sin(138.*p.y+4.*sin(8.*line)+2.*sin(2.4*line));
    float grain=ring*.077+sin(p.y*314.+ring*3.+18.*line)*.06+sin(p.y*435.+cos(line*13.)*2.)*.04;
    ALBEDO=pigment*(1.+grain*(1.-metal));
    METALLIC=.39*metal;
    ROUGHNESS=.72-.43*metal;
    vec3 shine=vec3(1.,.60,.082)*(.09+glint*.86);
    EMISSION=pigment*(.06+.17*metal)+shine*metal*smoothstep(.16,1.,pigment.r);
}
