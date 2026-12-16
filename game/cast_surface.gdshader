shader_type spatial;
render_mode cull_disabled;
#include "garment_fit.gdshaderinc"

// UV.x identifies the material, UV.y is the joint section. Weight and
// pigment are authored on the mesh so all parts can share this material.
uniform sampler2D textile : repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap;
uniform bool graphic = false;
uniform sampler2D face_map : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D garment : source_color, repeat_disable, filter_linear_mipmap;
varying vec3 joint;
varying vec2 portrait;
varying float skin;
varying float transition;
varying float hair;
varying float cloth;
varying float metal;
varying float eye;
varying vec3 comb;
varying vec3 rest_normal;
varying float fuzz;

// The exposed deltoid turns with the arm. Build a single rounded field
// in chest space across both skins, feathering out below the armpit and
// toward the neck. Leave the silhouette and contact points untouched.
void shoulder(inout vec3 n,inout vec3 tint,vec3 p,float section,out float fade){
	bool arm=section<2.5;
	if(arm)p=turn_joint(p,mount)+vec3((section-1.5)*.466,.448,0.);
	float width=abs(p.x);
	float blend=smoothstep(.131,.186,width)*(1.-smoothstep(.219,.277,width));
	blend*=smoothstep(.302,.395,p.y)*(1.-smoothstep(.55,.595,p.y));
	 fade=smoothstep(.134,.18,width)*(1.-smoothstep(.235,.292,width))*smoothstep(.307,.398,p.y)*(1.-smoothstep(.518,.570,p.y));
	if(blend<.001)return;
	vec3 muscle=p-vec3(sign(p.x)*.192,.426,-.004);
	vec3 field=normalize(muscle*vec3(.54,1.07,1.));
	if(arm)field=turn_joint(field,vec4(-mount.xyz,mount.w));
	n=normalize(mix(n,field,.86*blend));
	tint=mix(tint,vec3(.799,.366,.223)*(.88+.12*smoothstep(.347,.515,p.y)),.31*blend);
}

void vertex() {
	transition=0.;
	joint=VERTEX;
	portrait=CUSTOM0.xy;
	rest_normal=NORMAL;
	drape(VERTEX,NORMAL,UV,UV2);
	contract_arm(VERTEX,NORMAL,UV.y,cadence.z);
	tailor(VERTEX,NORMAL,UV.y);
	close_lids(VERTEX,UV2,UV.x);
	smile(VERTEX,UV.y);
	// The incisor row falls into the mouth shadow as the lips meet.
	// Without this, subpixel slivers can light up between closed lips.
	if(UV.y<.45 && UV.x<.031 && UV2.x>8. && UV2.x<12.) {
		COLOR.rgb*=mix(vec3(1.),vec3(.025,.008,.006),smoothstep(.23,.68,-pressure.w));
	}
	skin=step(.875,UV.x);
	if(cadence.z<.5 && skin>.5 && (UV.y>5.5 || (UV.y>.5 && UV.y<2.5))) {
		vec3 pigment=COLOR.rgb;
		float fade=0.; shoulder(NORMAL,pigment,VERTEX,UV.y,fade); transition=fade;
		COLOR.rgb=pigment;
	}
	// Merge the bare wrist into the palm where the two surfaces lap.
	// The thumb and the contact pads stay clear of the blend region.
	if(UV.y>3.5 && UV.y<4.5 && cadence.z>1.5 && cadence.z<2.5 && skin>.5) {
		float bridge=smoothstep(.248,.267,-joint.y)*(1.-smoothstep(.293,.312,-joint.y));
		vec3 wrist=vec3(joint.x*1.21,.003,joint.z+.048);
		NORMAL=normalize(mix(NORMAL,normalize(wrist),.84*bridge));
		COLOR.rgb=mix(COLOR.rgb,vec3(.702,.395,.268),.74*bridge);
	}
	hair=step(.625,UV.x)-skin;
	cloth=step(.18,UV.x)-hair-skin;
	metal=step(.095,UV.x)-step(.18,UV.x);
	eye=step(.031,UV.x)-step(.095,UV.x);
	comb=vec3(0.);
	if(hair>.5 && UV2.y>.05) {
		// Decode at the vertices so direction interpolates smoothly through
		// the angle wrap and stays continuous along a curved lock.
		float h=clamp((UV.x-.75)*10.,-1.,1.);
		float a=(UV2.y-.5)*PI/.4;
		vec2 dir=sqrt(max(0.,1.-h*h))*vec2(cos(a),sin(a));
		comb=normalize(mat3(MODELVIEW_MATRIX)*vec3(dir.x,h,-dir.y));
	}
}

void fragment() {
	if(!FRONT_FACING)NORMAL=-NORMAL;
	float denim=step(.375,UV.x)*cloth;
	float vent=step(.299,UV.x)*(1.-step(.37,UV.x))*cloth;
	float athletic=(1.-step(.5,cadence.z))*cloth;
	float fleece=step(2.5,cadence.z)*cloth;
	float worn=step(1.5,cadence.z)*(1.-step(2.5,cadence.z))*cloth;
	// Work in the original mesh coordinates. Blend the front and side
	// projections, rather than dragging a view-space noise over each fold.
	vec3 axis=rest_normal*rest_normal;
	float side=smoothstep(.12,.88,axis.x);
	// Use one yarn coordinate system on both sides of a joint.
	vec3 weave=joint;
	if(UV.y>.5 && UV.y<2.5) weave-=vec3((UV.y-1.5)*.08,-.3315,.017);
	if(abs(UV.y-3.)<.25) weave-=vec3(0.,-.44,-.015);
	vec2 front=weave.xy+weave.z*vec2(.04,.36);
	vec2 profile=weave.zy+weave.x*vec2(-.03,.18);
	// The packed maps contain cotton jersey, twill, skin and rib-knit.
	// Project in rest space. Mips suppress subpixel shimmer during gameplay.
	float knit_band=clamp(fleece*.76+vent+.12*athletic,0.,1.)*(1.-denim);
	vec4 channels=vec4(max(0.,cloth-denim-knit_band),denim,skin,knit_band);
	float density=mix(6.55,10.2,skin);
	vec4 swatch=mix(texture(textile,front*density),texture(textile,profile*density),side);
	vec4 height=mix(texture(relief,front*density),texture(relief,profile*density),side);
	float stain=dot(swatch-vec4(.5),channels);
	float grain=stain*(.69*cloth+.105*skin);
	float h=dot(height-vec4(.5),channels);
	vec2 slope_map=vec2(dFdx(h),dFdy(h));
	float footprint=mix(length(fwidth(front)),length(fwidth(profile)),side);
	float detail=1.-smoothstep(.0015,.0052,footprint);
	NORMAL=normalize(NORMAL-vec3(slope_map,0.)*(.245*cloth+.065*skin)*detail);
	fuzz=clamp(cloth*.57+.22*worn+.23*fleece-.14*athletic+.12*grain,0.,1.);
	if(!graphic && UV.y>5.5 && abs(UV.x-.28)<.01 && cadence.z<.5)
        fuzz=min(1.,fuzz+.32);
    // Use the coordinate painted across each individual lock for both
	// fine strand color and the direction of its broad highlight.
	float line=UV2.x;
	vec2 slope=vec2(dFdx(line),dFdy(line));
	float resolve=1.-smoothstep(.18,.52,length(slope));
	float threads=.113*cos(TAU*line)+.063*sin(2.*TAU*line+.9)*resolve;
	grain+=resolve*hair*threads*dot(comb,comb);
	vec3 pigment=COLOR.rgb*(1.+grain);
	pigment*=vec3(1.,1.-skin*stain*.051,1.-skin*stain*.064);
	// Albedo atlas on the cut panels only. UV2 on other parts carries
	// blink, hair or hardware information. Never texture skin as cloth.
	if(UV.y>5.5 && abs(UV.x-.28)<.01) {
		pigment*=texture(garment,UV2).rgb;
	}
	// The painted complexion is projected from the expression-free head.
	// UV2 remains independent so a blink never stretches the brow region.
	if(skin>.5 && UV.y<.45 && portrait.x>.001) {
		pigment*=texture(face_map,portrait).rgb;
	}
	// The shoulders and thighs turn warmer on the shadow side.
    if(skin>.5 && UV.y>.5){
        float value=clamp((COLOR.g-.314)*1.67,-.22,.12);
        pigment*=1.+value*vec3(.46,.76,.81);
        if(UV.y>5.5 && cadence.z<.5){
            float a=abs(joint.x);
            float c=joint.y-.484-.32*a;
            float level=exp(-pow(abs(c)*81.,2.))*.123-exp(-pow(abs(c-.025)*59.,2.))*.087;
            float dip=exp(-abs(joint.y-.49)*34.-a*68.);
            pigment*=1.+(level-.21*dip)*(1.-smoothstep(.10,.174,a))*smoothstep(.024,.09,-joint.z);
        }
    }
    ALBEDO=pigment*mix(vec3(1.),vec3(.91,.91,.953),skin);
	ALBEDO+=cloth*(.006+.004*denim)*vec3(.78,.84,1.15)+.0027*hair*vec3(1.,.65,.47);
	float rim=pow(clamp(1.-dot(normalize(NORMAL),VIEW),0.,1.),4.);
	vec3 edge=mix(vec3(.39,.44,.84),vec3(.97,.51,.21),smoothstep(-.36,.57,NORMAL.x*.68+NORMAL.y*.73));
	EMISSION=pigment*(.013+.024*hair+.10*eye)+edge*rim*(.011+.003*hair+.012*cloth-.009*eye);
	if(pressure.w>.006) {
		float edge_lit=smoothstep(-.012,.002,abs(joint.x)-.227*(1.-pressure.w));
		EMISSION+=vec3(.04,.8,.97)*edge_lit;
	}
	if(graphic) {
		// Crisp contour and poster-like colour separation in the third set.
		float line=smoothstep(.045,.29,abs(dot(normalize(NORMAL),VIEW)));
		float vivid=dot(ALBEDO,vec3(.21,.72,.07));
		ALBEDO=max(vec3(0.),mix(vec3(vivid),ALBEDO,1.14-.11*skin));
		ALBEDO*=mix(.59+.21*skin,1.,line);
		EMISSION=mix(vec3(.011,.008,.024),EMISSION*.71,line);
	}
	ROUGHNESS=clamp(.68+.23*fuzz+.04*denim-.14*hair-.36*metal-.45*eye-.065*grain,.12,.96);
	SPECULAR=.20+.06*hair+.26*metal-.093*eye;
}

void light() {
	float n=dot(NORMAL,LIGHT);
	float shade=smoothstep(-.129,.329,n);
	float key=mix(max(0.,n),shade*(.21+.79*max(0.,n)),.62);
	// A narrow warm band on turning skin planes, with cooler fabric shadows.
	vec3 bounce=mix(vec3(.065,.059,.14),vec3(.14,.054,.036),skin)*(1.-shade)*smoothstep(-.6,-.065,n);
	// Some light scatters across skin at the edge of a cast shadow.
	float softContact=skin*smoothstep(.04,.124,-joint.z)*(1.-smoothstep(.114,.15,joint.y));
    float crease=0.;
    if(cadence.z<.5 && skin>.5 && UV.y>.5 && UV.y<4.5 && abs(UV.y-3.)>.3){
        float e=abs(joint.y+(UV.y<2.5?.3315:0.));
        crease=.30*(1.-smoothstep(.023,.128,e));
    }
    vec3 energy=LIGHT_COLOR*mix(ATTENUATION,1.,min(.90,.21*skin+.59*transition+.115*softContact+crease))/PI;
	// Warm half-tone on turning skin planes. Keep the dark side of
	// the nose, clavicle and upper arm distinct under a strong fill.
	float wrap=skin*(1.-smoothstep(.04,.47,abs(n)));
	vec3 diffuse=ALBEDO*(1.01*key+bounce);
	diffuse+=vec3(.016,.004,.003)*wrap;
	if(graphic) {
		float band=.59*smoothstep(.005,.098,n)+.285*smoothstep(.59,.685,n)+.125*max(n,0.);
		vec3 shadow=mix(vec3(.101,.116,.21),vec3(.22,.084,.069),skin);
		// Keep the hard bend in the hue on clothing and hair. Broaden the
		// value transition on cheeks, eyelids, and the nasal bridge.
		float planes=.56*smoothstep(-.16,.22,n)+.31*smoothstep(.46,.82,n)+.13*max(n,0.);
		band=mix(band,planes,.88*skin);
		diffuse=mix(diffuse,ALBEDO*(band+shadow*(1.-band)*smoothstep(-.56,-.015,n)),.59-.31*skin);
	}
	DIFFUSE_LIGHT+=diffuse*energy;
	vec3 halfway=normalize(VIEW+LIGHT);
	float ndh=max(0.,dot(halfway,NORMAL));
	float highlight=pow(ndh,35.-19.*fuzz+46.*metal+165.*eye);
	float along=dot(comb,halfway);
	float silk=pow(max(0.,1.-along*along),18.)*pow(ndh,5.);
	float edge=pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),4.8);
	vec3 rim=mix(vec3(.25,.28,.52),vec3(1.,.56,.29),smoothstep(-.34,.55,n));
	// Real catchlights follow the pupils. Limit the wide corneal
	// reflection so it cannot wash out an entire moving iris.
	float spec=highlight*(.044-.017*cloth-.026*fuzz+.27*metal-.017*eye-.006*skin);
	vec3 shine=mix(vec3(spec),vec3(1.,.79,.61)*(.006*highlight+dot(comb,comb)*(.009*highlight+.013*silk)),hair);
	shine+=fuzz*pow(1.-ndh,3.)*.029*vec3(.76,.84,1.);
	SPECULAR_LIGHT+=energy*(edge*rim*(.074-.057*skin-.039*cloth-.071*eye-.032*hair)+shine*shade);
}
