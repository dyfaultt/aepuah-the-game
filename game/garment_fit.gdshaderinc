// Blend the shared sections across each seam in joint space. Both shells
// reach the same orientation at the crease. Keep the bind pose intact for
// non-animated meshes and the reduced-detail silhouette passes.
instance uniform vec4 hinge : instance_index(0) = vec4(0.,0.,0.,1.);

instance uniform vec4 mount : instance_index(1) = vec4(0.,0.,0.,1.);
instance uniform float blink : instance_index(2) = 0.;

instance uniform vec4 cadence : instance_index(4) = vec4(0.);
instance uniform vec4 pressure : instance_index(6) = vec4(0.);

void close_lids(inout vec3 pos,vec2 travel,float material_id) {
	if(travel.x<-.0004 && (material_id>.875 || material_id<.031)) {
		// A lifted cheek narrows the eye slightly. A full blink overrides
		// this expression, so the two lids still meet at the same line.
		float squint=(cadence.z<.5?.047:.039)*smoothstep(-.74,-.09,pressure.w);
		float closure=blink<0. ? -blink*step(pos.x,0.) : blink;
		float amount=mix(squint,1.,closure);
		pos.yz+=travel*(amount/64.);
		pos.z-=.0065*min(-travel.x,1.)*4.*amount*(1.-amount);
	}
}

vec3 turn_joint(vec3 p, vec4 q) {
	return p + 2. * cross(q.xyz, cross(q.xyz,p) + q.w*p);
}

// A contracting biceps shortens and rises towards the shoulder. The
// flexor surface follows the actual elbow plane, including an IK reach.
// Use the same displacement on the ink pass and on the shirt sleeve.
void contract_arm(inout vec3 p,inout vec3 normal,float section,float style){
	if(section<.5 || section>2.5 || style>3.5)return;
	float along=p.y+.3315;
	if(along<=.042 || along>=.279)return;
	vec3 fore=turn_joint(vec3(0.,-1.,0.),hinge);
	float effort=smoothstep(-.94,.47,fore.y);
	if(effort<.001)return;
	vec2 dir=fore.xz/max(.001,length(fore.xz));
	vec2 axis=vec2(.08*(section-1.5),.017)*(1.-smoothstep(.02,.35,along));
	vec2 radial=normalize(p.xz-axis+vec2(.000001));
	float facing=dot(dir,radial);
	float centre=.168+.014*effort;
	float t=(along-centre)/.055;
	float belly=exp(-t*t)*smoothstep(.042,.093,along)*(1.-smoothstep(.232,.279,along));
	float strength=(style<.5?.025:style>1.5 && style<2.5?.003:.002)*effort;
	float lobe=smoothstep(-.31,.95,facing);
	float rise=strength*belly;
    // Shorten the distal belly as it contracts. Preserve the radial tendon.
    if(style<.5){
        float base=(along-.104)/.043;
        float indent=.012*effort*exp(-base*base)*smoothstep(.042,.076,along);
        p.xz-=indent*radial*smoothstep(-.49,.85,facing);
        // The medial head slides towards the shoulder during supination.
        p.y+=.012*belly*lobe*effort;
        normal.y-=indent*base*42.*lobe;
    }
	p.xz+=rise*(radial*(.12+.51*lobe)+dir*.47*lobe);
	normal.y+=rise*(.12+.98*lobe)*t*28.;
	normal.xz-=rise*8.*(dir-radial*facing)*lobe;
	normal=normalize(normal);
}

void tailor(inout vec3 pos, inout vec3 norm, float section) {
	if(section < .45)return;
	// The waist follows the pelvis at the hip, then gradually joins the
	// spine. Keep part of the upper sleeve and waistband with the torso.
	if((section<3.5 || section>5.5) && mount.w<.99998) {
		float lift=pos.y;
		float keep=section>5.5?1.-smoothstep(-.048,.211,lift):
			section>2.5?.91*smoothstep(-.173,.003,lift):
			(cadence.z<.5?.50*smoothstep(-.058,.124,lift):.48*smoothstep(-.098,.086,lift));
		if(keep>.001){
			vec4 pull=normalize(mix(vec4(0.,0.,0.,1.),vec4(-mount.xyz,mount.w),keep));
			pos=turn_joint(pos,pull);
			norm=turn_joint(norm,pull);
		}
	}
	// The collar portion of a lifting deltoid rides up the acromion.
    // This offset is in chest space and fades out before the lower belly.
    if(cadence.z < .5 && section>.5 && section<2.5 && pos.y>-.118){
        vec3 arm=turn_joint(vec3(0.,-1.,0.),mount);
        float abduction=smoothstep(.38,.92,abs(arm.x));
        vec3 p=turn_joint(pos,mount);
        float height=smoothstep(.008,.079,p.y);
        float offset=exp(-pow(abs((p.x*(section-1.5)*2.+.006)/.057),2.));
        pos+=turn_joint(vec3(0.,.019*height*offset*abduction,0.),vec4(-mount.xyz,mount.w));
    }
    if(section < 5.5 && hinge.w < .99998) {
		bool lower=section > 3.5;
		bool leg=abs(section - 3.) < .27 || section > 4.5;
		vec3 pivot=lower?vec3(0.):leg?vec3(0.,-.44,-.015):vec3((section-1.5)*.08,-.3315,.017);
		vec3 local=pos-pivot;
		// Separate axial forearm roll from flexion. Share only the
		// swing with the upper arm, and introduce palm rotation toward
		// the wrist. Both meshes evaluate one orientation at the rim.
		float dist=lower?-local.y:local.y;
		float extent=leg?.159:.133;
		bool bare_arm=(!leg && cadence.z<.5);
		float reach=bare_arm?.241:.193;
		if(dist<extent || (bare_arm && dist<.147) || (lower && !leg && dist<reach)) {
			vec4 rest=vec4(0.,0.,0.,1.);
			vec4 twist=vec4(0.,hinge.y,0.,hinge.w);
			twist=dot(twist,twist)>.000001?normalize(twist):rest;
			vec4 swing=vec4(hinge.x*twist.w+hinge.z*twist.y,0.,
				hinge.z*twist.w-hinge.x*twist.y,dot(hinge.yw,twist.yw));
			vec3 axis=vec3(-swing.z,0.,swing.x);
			float bend=length(axis);
			vec3 outer=axis/max(bend,.0001);
			vec4 roll=rest;
			vec3 center=vec3(0.);
			if(lower){
				float u=smoothstep(.009,reach,dist);
				roll=normalize(mix(rest,twist,u));
				if(bare_arm){
					// Distribute large rolls over both halves of the radius.
					// A single quaternion lerp accelerates sharply at midarm.
					u=mix(u,clamp(dist/reach,0.,1.),.57);
					vec4 middle=normalize(rest+twist);
					roll=normalize(mix(u<.5?rest:middle,u<.5?middle:twist,u<.5?2.*u:2.*u-1.));
				}
				// The wrist sits forward of the elbow. Roll about the
				// forearm centreline so the radius does not bow sideways.
				float drift=cadence.z<.5?.143*max(0.,dist):.047*smoothstep(.01,.24,dist);
				center=vec3(0.,0.,leg?0.:-drift);
				// Check contact in the bent arm's plane after the palm roll.
				// Cloth uses its unrolled coordinates for the seam instead.
				if(bare_arm)local=turn_joint(local-center,roll)+turn_joint(center,twist);
				norm=turn_joint(norm,roll);
				swing.xyz*=-1.;
			}
			float across=dot(outer,local)/(leg?.073:.053);
			float bone=smoothstep(-.73,.82,across);
			// As the elbow closes, the flexors meet before the upper
			// and lower bones can fold into a sharp inside corner.
			float flesh=bare_arm?smoothstep(.41,.86,bend):0.;
			float width=mix(extent+.014*flesh,leg?.087:.071,bone);
			float amount=1.-smoothstep(-width,width,dist);
			float edge=1.-smoothstep(.0,leg?.062:.043,abs(dist));
			float contact=1.-smoothstep(-.76,-.15,across);
			local+=outer*(bend*edge*(.002*bone-.006*contact));
			float pad=flesh*(1.-smoothstep(.027,.132,abs(dist)))*(1.-smoothstep(-.94,.11,across));
			local-=outer*.010*pad;
			if(pad>.001)norm=normalize(mix(norm,normalize(norm-outer*.86),pad*.5));
			vec3 lateral=vec3(outer.z,0.,-outer.x);
			local+=lateral*(dot(local,lateral)*edge*bend*.032);
			if(lower && !bare_arm)local=turn_joint(local-center,roll)+turn_joint(center,twist);
			vec4 h=normalize(mix(rest,swing,amount));
			local=turn_joint(local,h);
			norm=turn_joint(norm,h);
			if(lower){
				twist.xyz*=-1.;
				local=turn_joint(local,twist);
				norm=turn_joint(norm,twist);
			}
			pos=pivot+local;
		}
	}
}

// Offset in this joint's fitted rest space plus torsional lag. Cadence
// carries chest expansion, slow turbulence, outfit ID and forward speed.
instance uniform vec4 fabric : instance_index(3) = vec4(0.);


float gather(float x) {
	float side=smoothstep(-.085,.085,x);
	return mix(pressure.x,pressure.y,side);
}

void drape(inout vec3 p, inout vec3 norm, vec2 tags, vec2 guide) {
	float zone=tags.y;
	float fabric_style=cadence.z;
	float run=cadence.w;
	float rise=cadence.x;
	if(zone<.45) {
		// Keep the roots, eyebrows and scalp fixed. Only the projecting
		// fringe, crown and nape move, within a few millimetres.
		if(pressure.w>0.)p.x=clamp(p.x,-.227*(1.-pressure.w),.227*(1.-pressure.w));
		if(guide.x>8. && guide.x<12. && (tags.x>.875 || tags.x<.031 || (tags.x>.73 && tags.x<.77 && p.y<.099 && p.z<-.041))) {
			// A negative fourth channel closes the lips on the head.
			p.yz+=vec2(guide.y,guide.x-10.)*(max(-pressure.w,0.)/64.);
			if(tags.x<.031)p.z+=.005*smoothstep(.86,.97,-pressure.w);
		} else if(guide.x>5.8 && guide.x<6.2 && abs(guide.y)<.001) {
			// A small hinge rotation, with every key and the base fixed.
			float a=pressure.x+.92*smoothstep(.03,.99,pressure.w);
			mat2 rotate_lid=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
			vec2 pin=vec2(-.023,-.116);
			p.yz=pin+rotate_lid*(p.yz-pin);
			norm.yz=rotate_lid*norm.yz;
		} else if(tags.x>.03 && tags.x<.095 && guide.x>2.8) {
			// Move the pupil, iris and glint on the measured lens slope.
			float look=pressure.x*.00163;
			p.x+=look;
			p.z+=look*guide.y+look*look*5.;
			if(guide.x>3.5)p.z+=blink*.012;
		} else if(tags.x>.63 && tags.x<.87 && guide.y< -1.5) {
			float arch=(p.x<0.?pressure.y:pressure.z)*.00253;
			arch*=1.-.68*smoothstep(.054,.088,abs(p.x));
			p.y+=arch;
			p.z+=arch*(guide.y+3.);
		} else if(tags.x>.63 && tags.x<.87 && guide.y>.04) {
			float tips=smoothstep(.118,.175,length((p-vec3(0.,.206,.024))*vec3(1.,.94,1.)));
			p+=tips*(fabric.xyz*.18+vec3(-p.z,0.,p.x)*fabric.w*.24);
		}
		return;
	}
	float gain=0.;
	float height=p.y;
	float radial=length(p.xz);
	float pleat=sin(34.*p.x+21.*p.z+cadence.y*11.);
	if(zone>5.5) {
		// Chest expansion lifts the print, piping, tape and teeth together.
		// Only breathe beneath the clavicle to avoid opening a neck seam.
		float rib=smoothstep(.12,.36,height)*(1.-smoothstep(.46,.61,height));
		p.z+=rib*(rise-.44)*.009*clamp(p.z*8.,-.46,1.);
		p.x+=rib*p.x*(rise-.44)*.021;
		p.y+=rib*rise*.003;
		float hem=1.-smoothstep(.035,.242,height);
		float loose=fabric_style<.5?.36:fabric_style<1.5?.68:fabric_style<2.5?1.:.51;
		// Pin the pelvis liner inside the waist, let the hem clear it.
		gain=hem*loose*smoothstep(.104,.161,radial);
		float lift=gain*(run*.009+abs(fabric.w)*.03);
		p.y+=lift*(1.+.33*pleat);
		float thigh=gather(p.x)*smoothstep(.03,.132,-p.z)*gain;
		bool long_tee=fabric_style>1.5 && fabric_style<2.5;
		bool pullover=fabric_style>2.5 && fabric_style<3.5;
		// The oversized tee has seven more centimetres of cloth to clear.
		// Keep some give low on the hip when the knee is only partway up.
		p.y+=thigh*(long_tee?.165:(pullover?.151:.092));
		p.z-=thigh*(long_tee?.063:(pullover?.123:.057));
		if(fabric_style<.5 && guide.x>1.)p+=guide.y*(fabric.xyz+vec3(0.,.008*run,-abs(fabric.z)));
		p.xz*=1.+gain*(.026*run+.019*pleat*run+abs(fabric.y)*1.2);
		if(fabric_style>.5 && fabric_style<1.5) {
			float hood=smoothstep(.124,.192,p.z)*smoothstep(.21,.32,height);
			gain+=hood*(1.-smoothstep(.363,.6,height))*.93;
			p.z+=hood*(.004*run+.003*pleat*run);
			if(guide.x>1. && guide.y>.1) {
				// The last points of each cord swing out from the placket.
				p+=guide.y*(fabric.xyz*1.12+vec3(.007*run*pleat,abs(fabric.y)*.44,-.014*run-abs(fabric.z)*1.7));
			}
		} else if(fabric_style>1.5 && fabric_style<2.5) {
			// Padded headphones settle as one object around the neck.
			if(guide.x>1.)gain+=.24;
		} else if(fabric_style>2.5) {
			gain+=smoothstep(.508,.604,height)*smoothstep(.088,.125,radial)*.34;
		}
	} else {
		bool lower=zone>3.5;
		bool leg=abs(zone-3.)<.27 || zone>4.5;
		float dist=lower?-height:height+(leg?.44:.3315);
		if(leg && !lower && fabric_style>1.5 && fabric_style<3.5) {
			// Tuck the top of the trouser leg under the waistband as the
			// hip closes. Keep the side seam and outer quad at full width.
			float compression=smoothstep(.27,.59,mount.x)*smoothstep(-.27,-.116,height);
			float fold=compression*smoothstep(.008,.15,-p.z);
			p.y+=fold*(fabric_style>2.5?.053:.037);
			p.z+=fold*(fabric_style>2.5?.097:.041);
		}
		if(fabric_style<.5) {
			if(leg && !lower && tags.x<.875)gain=.49*smoothstep(.043,.218,-height);
		} else if(fabric_style>1.5 && fabric_style<2.5 && !leg) {
			if(!lower && tags.x<.875)gain=.80*smoothstep(.082,.205,-height);
		} else {
			// Sleeves and trousers have zero relative travel at the shared
			// joint. Their middle folds trail the limb and the cuff catches up.
			float length_m=leg?.44:(lower?.30:.3315);
			float t=clamp(-height/length_m,0.,1.);
			gain=(leg?.29:.53)*sin(PI*t);
			if(lower && leg)gain+=.49*smoothstep(.58,.94,t);
			if(lower && !leg)gain*=1.-smoothstep(.70,.87,t);
			// The crease axis is shared between the two sides of the hinge.
			// Compress inside a bend, stretch over the outside.
			float bend=clamp(length(hinge.xyz)*1.15,0.,1.);
			float near_fold=smoothstep(.008,.035,dist)*(1.-smoothstep(.046,.167,dist));
			float inside=smoothstep(-.04,.08,p.z*(leg?1.:-1.));
			float fold=near_fold*bend*sin(123.*dist+13.*p.x+1.5*bend);
			p.xz*=1.+fold*(.009+.026*inside);
			p.y+=(lower?1.:-1.)*.005*near_fold*inside*bend;
			norm.y+=fold*(lower?-.078:.078);
			norm=normalize(norm);
		}
	}
	p+=gain*(fabric.xyz+fabric.w*vec3(-p.z,0.,p.x));
}

// The cheek and lower lid rise together. Apply the same displacement
// field to the teeth, tear line and lip surfaces after blinking so they
// stay seated even during a simultaneous grin and blink.
void smile(inout vec3 p, float section) {
	// Props have no breathing channel. Their local axes can overlap
	// the face even though they attach to a different bone.
	if(section>.45 || cadence.x<=0. || p.y<.024 || p.y>.135 || p.z>-.026)return;
	float style=cadence.z;
	float grin=smoothstep(-.83,-.12,pressure.w);
	float cheek=grin*(style<.5?.95:style<1.5?.63:style<2.5?.70:.39);
	float front=smoothstep(.026,.067,-p.z);
	float width=abs(p.x);
	float pad=smoothstep(.011,.041,width)*(1.-smoothstep(.057,.089,width))*front;
	float low=smoothstep(.026,.071,p.y)*(1.-smoothstep(.088,.131,p.y));
	float corner=smoothstep(.024,.05,p.y)*(1.-smoothstep(.062,.092,p.y));
	float eye_line=smoothstep(.086,.105,p.y)*(1.-smoothstep(.106,.123,p.y));
	float cheek_lift=cheek*pad;
	float apple=style<.5?.0011*smoothstep(.064,.085,p.y)*(1.-smoothstep(.092,.107,p.y)):0.;
	p.y+=cheek_lift*(.0029*low+.0013*corner+.00075*eye_line+apple);
	p.z-=cheek_lift*(.0027*low+.63*apple);
	p.x+=sign(p.x)*cheek_lift*(.0021*corner+.00074*low);
}
