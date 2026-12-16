shader_type spatial;
render_mode unshaded, shadows_disabled;

void vertex(){
	float id=UV.x;
	float phase=id*2.39996;
	float seed=fract(.17+id*.317);
	float t=TIME*(.84+.34*seed);
	float direction=mod(id,4.)<.5?-1.:1.;
	float angle=phase+direction*(t*(1.85+.76*seed)+.22*sin(t*5.+phase)+.043*cos(t*18.));
	vec3 radial=vec3(cos(angle),0.,sin(angle));
	float radius=.565+.09*seed+.116*sin(t*3.7+phase)+.033*cos(t*13.+id);
	float height=.53+.94*fract(id*.618+.13)+.206*sin(t*2.7+phase)+.051*sin(t*14.+id);
	// The highest passes dip down as they cross the face.
	height-=max(0.,height-1.25)*(1.-smoothstep(.18,.76,abs(radial.x)));

	if(UV.y>1.5){
		float side=sign(VERTEX.x);
		float beat=side*(.54+.62*sin(t*91.+phase));
		mat2 flap=mat2(vec2(cos(beat),sin(beat)),vec2(-sin(beat),cos(beat)));
		vec2 hinge=vec2(side*.009,.011);
		VERTEX.xy=hinge+flap*(VERTEX.xy-hinge);
		NORMAL.xy=flap*NORMAL.xy;
	}
	vec3 forward=direction*vec3(-radial.z,0.,radial.x);
	forward.y=.25*cos(t*2.7+phase)+.12*cos(t*14.+id);
	forward=normalize(forward);
	vec3 right=radial*direction;
	mat3 heading=mat3(right,cross(forward,right),forward);
	VERTEX=radial*radius+vec3(0.,height,0.)+heading*VERTEX*(.65+.26*seed);
	NORMAL=heading*NORMAL;
}

void fragment(){
	float glint=smoothstep(.58,.98,dot(NORMAL,vec3(-.43,.66,.61)));
	float rim=1.-max(0.,dot(NORMAL,VIEW));
	if(UV.y>1.5){
		ALBEDO=mix(vec3(.27,.43,.36),vec3(.84,.96,.61),glint+rim*.32);
	}else if(UV.y>.5){
		ALBEDO=mix(vec3(.64,1.54,.018),vec3(.02,.83,.32),rim)+glint*.84;
	}else{
		ALBEDO=vec3(.012,.007,.024)+vec3(.022,.108,.127)*(glint+.34*rim);
	}
}
