// A shared envelope for the digital spirits, stage echo, spotlight and web.
shader_type spatial;
render_mode unshaded, depth_prepass_alpha, shadows_disabled;
uniform int style;
uniform float opacity=1.;
uniform float clock;
uniform float sag=0.;
uniform float stress=0.;
uniform vec4 tint : source_color=vec4(1.);
varying float height;
uniform sampler2D blossom : filter_linear_mipmap, repeat_disable;
uniform sampler2D spark : filter_linear_mipmap, repeat_disable;
varying vec3 local_pos;

void vertex(){
	height=VERTEX.y;
	if(style==0){
		local_pos=VERTEX;
		if(UV.x>4.5){
			VERTEX.x+=sin(7.4*UV.y-TIME*4.7)*UV.y*.172;
			VERTEX.z+=cos(7.4*UV.y-TIME*4.7)*UV.y*.049;
		}else if(UV.x>3.5){
			VERTEX.y+=.053*sin(TIME*5.+VERTEX.x*4.);
		}else if(UV.x>2.5){
			float blink=1.-smoothstep(.98,1.,cos(TIME*2.3));
			VERTEX.y=(VERTEX.y+.046)*(.126+.874*blink)-.046;
		}
		VERTEX*=mix(.82,1.,opacity);
		VERTEX.y+=.16*(1.-opacity);
	}else if(style==1){
		height=(MODEL_MATRIX*vec4(VERTEX,1.)).y;
	}else if(style==3){
		// The web recoils toward the fixed anchor when the hand lets go.
		VERTEX.z=mix(-.5,VERTEX.z,opacity);
		if (UV.y>7.){
			// Orient the short launch ticks towards the active 3D camera.
			float burst=smoothstep(.0,.055,clock)*(1.-smoothstep(.37,.54,clock));
			VERTEX=vec3(0.,0.,VERTEX.z)+inverse(mat3(MODELVIEW_MATRIX))*vec3(VERTEX.xy*burst,.025);
		}else{
			VERTEX.xy*=mix(.38,1.,opacity);
			// Sag in world space, preserving both endpoints even on a bank.
			float arc=4.*UV.x*(1.-UV.x)*sag*opacity;
			VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(0.,-arc,0.);
			VERTEX.x+=arc*.31*sin(14.*UV.x-clock*17.);
		}
	}
}

void fragment(){
	float edge=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),2.);
	vec3 color=COLOR.rgb*(.89+COLOR.a*4.);
	float alpha=1.;
	if(style==0){
		alpha=smoothstep(-.44,.0,height*.8+1.18*opacity-.28);
		color*=.83+.17*NORMAL.y;
		if(UV.x>.5 && UV.x<2.5 && local_pos.z>.259){
			vec2 p=(local_pos.xy-vec2(0.,.106))*vec2(5.8,-5.8)+.5;
			float symbol=UV.x<1.5?texture(blossom,p).a:texture(spark,p).a;
			if(all(greaterThanEqual(p,vec2(0.)))&&all(lessThanEqual(p,vec2(1.)))) color=mix(color,vec3(1.32),symbol);
		}
		if(UV.x>4.5)alpha*=1.-smoothstep(.66,1.,UV.y);
		color+=.18*edge*COLOR.rgb;
	}else if(style==1){
		float scan=.5+.5*sin(height*41.-clock*7.);
		color=mix(vec3(.082,.33,1.08),vec3(.42,.91,1.26),.77*edge+.23*scan);
		alpha=.42+.25*edge+.09*scan;
	}else if(style==2){
		float rim=sin(UV.x*37.7+clock*1.55);
		color=vec3(1.1,.105,.67);
		alpha=(.077+.08*edge+.013*rim)*smoothstep(-3.5,-3.2,height)*(1.-smoothstep(2.1,3.5,height));
	}else{
		float sweep=pow(max(0.,cos(UV.x*73.0-clock*22.0)),12.0);
		color=tint.rgb*COLOR.rgb*(1.53+.25*stress+sweep*(.96+stress));
		alpha=mix(1.0,.88,step(.1,UV.y));
		if (UV.y>7.) color=vec3(2.4,1.37,.004);
	}
	ALBEDO=color;
	ALPHA=alpha*opacity;
}
