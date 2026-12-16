// The crowd, numeral mask and ink pass must use exactly the same displacement.
instance uniform vec4 kit : instance_index(5) = vec4(1.,1.,1.,0.);

bool fit_kit(inout vec3 pos,vec2 tags,vec2 guide) {
	if(tags.y>0.)return (int(kit.w)&int(tags.y))!=0;
	float code=-tags.y;
	if(code>11.5) {
		// For these two bones the shared hinge and mount slots contain
		// the posed forearm rotations. Deform in the same space as skin.
		bool left=code<12.5;
		vec3 delta=vec3(guide,code-(left?12.:13.));
		pos+=turn_joint(delta,left?hinge:mount)*pressure.w;
	} else if(code>=8.95) {
		float travel=pressure.z>6.5?code-10.:code-9.;
		pos+=travel*(fabric.xyz*1.15+fabric.w*vec3(.083,0.,.048));
	} else if(code>5.) {
		pos.y+=(code-6.)*.86*blink;
	} else if(code>3.6) {
		// Helmet and visor are rigid.
	} else if(code>2.49) {
		float amount=code>=3.?code-3.:code-2.5;
		pos+=fabric.xyz*amount;
	} else if(code>.9) {
		float height=code-1.25;
		float amount=(1.-smoothstep(.006,.165,height))*smoothstep(.124,.166,length(guide));
		float front=smoothstep(-.015,.135,-guide.y);
		float knee=gather(guide.x)*amount*front;
		pos+=amount*(fabric.xyz+fabric.w*vec3(-guide.y,0.,guide.x));
		// Let the front band ease around the leading knee. The edge
		// on the trailing side still follows the slower spring.
		pos.y+=amount*(.008*cadence.w+.002*sin(21.*guide.x+13.*cadence.y)*cadence.w)+.147*knee;
		pos.z-=.057*knee;
	}
	return true;
}
