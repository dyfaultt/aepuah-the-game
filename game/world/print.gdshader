shader_type spatial;
// Original silk-screen motifs. Ink and paper read in local coordinates
// at every parcel rotation. Paper grain is band limited at a walking distance.
varying vec2 xy;
varying flat int plate;
varying flat vec3 ink;
void vertex(){
	xy=VERTEX.xy*vec2(2.8,2.);
	ink=pow(COLOR.rgb,vec3(2.2));
	plate=int(INSTANCE_CUSTOM.x+.5);
}
float blot(vec2 p,float r,float aa){return 1.-smoothstep(r-aa,r+aa,length(p));}
float rim(vec2 p,float r,float w,float aa){return 1.-smoothstep(w-aa,w+aa,abs(length(p)-r));}
void fragment(){
	vec2 p=xy;
	float a=clamp(fwidth(p.x)+fwidth(p.y),.002,.07)*.55;
	vec3 paper=vec3(1.,.818,.537);
	vec3 ochre=vec3(1.,.41,.046);
	vec3 tomato=vec3(.884,.084,.035);
	vec3 jade=vec3(.091,.524,.419);
	vec3 c=ink;
	vec2 q=p+vec2(.28,0.);
	if(plate==0){
		c=mix(paper,ochre,blot(p-vec2(-.67,.388),.456,a));
		c=mix(c,jade,step(p.y,-.49+.094*cos(p.x*3.9)));
		if(abs(p.x-.21)<.482-.257*p.y+.13*sin(p.y*6.)&&abs(p.y)<.741){
			c=ink;
			if(abs(p.y+.346)<.053||abs(p.y-.55)<.032)c=tomato;
		}
	}else if(plate==1){
		c=mix(tomato,ink,blot(q,.918,a));
		c=mix(c,paper,rim(q,.673,.012,a)*.57+rim(q,.76,.014,a)*.5);
		c=mix(c,ochre,blot(q,.282,a));
		c=mix(c,ink,blot(q,.056,a));
		if(abs(p.x-.803-p.y*.311)<.048&&abs(p.y-.15)<.64)c=paper;
	}else if(plate==2){
		c=mix(ink,jade,blot(q+vec2(.36,-.326),.416,a));
		for(int i=0;i<7;i++){
			float angle=float(i)*.8976;
			vec2 axis=vec2(cos(angle),sin(angle));
			c=mix(c,paper,blot(p-vec2(.28,0.)-.49*axis,.267,a));
		}
		c=mix(c,ochre,blot(p-vec2(.28,0.),.315,a));
	}else if(plate==3){
		c=mix(paper,tomato,blot(q-vec2(-.18,.29),.55,a));
		if(p.y<.128*sin(p.x*4.7))c=jade;
		if(p.y<.128*sin(p.x*4.7+1.7)-.228)c=ink;
		if(abs(p.y-.128*sin(p.x*4.7-1.2)+.544)<.042)c=paper;
	}else if(plate==4){
		c=mix(paper,jade,blot(q,.821,a));
		c=mix(c,ink,blot(p-vec2(.4,.04),.702,a));
		c=mix(c,ochre,rim(p-vec2(.4,.04),.58,.03,a));
		c=mix(c,paper,blot(abs(p-vec2(.4,.04))-.144,.079,a));
	}else if(plate==5){
		c=mix(ochre,tomato,step(p.y,-.438));
		if(abs(p.x)<1.021&&abs(p.y)<.561)c=ink;
		if(abs(p.x+.517)<.29&&abs(p.y-.54)<.225)c=ink;
		c=mix(c,paper,blot(p,.519,a));
		c=mix(c,ink,blot(p,.416,a));
		c=mix(c,jade,blot(p+vec2(.162,-.126),.154,a));
	}else if(plate==6){
		c=mix(ink,ochre,blot(p*vec2(.71,1.),.726,a));
		vec2 h=p+vec2(.5,.117);
		if(abs(p.x)<.804&&abs(p.y-.2)<.329&&abs(fract((h.x-.47*h.y)*1.56)-.5)<.103)c=paper;
		if(abs(p.y+.72)<.04)c=tomato;
	}else if(plate==7){
		c=mix(paper,ochre,blot(q,.786,a));
		for(int i=0;i<3;i++){
			vec2 h=p+vec2(float(i-1)*.722,0.);
			c=mix(c,i==0?jade:(i==1?tomato:ink),blot(h-vec2(0.,clamp(h.y,-.56,.56)),.266,a));
			c=mix(c,paper,blot(abs(h)-vec2(.081,.408),.026,a));
		}
	}else if(plate==8){
		c=mix(ink,paper,blot(q,.73,a));
		c=mix(c,ink,blot(q-vec2(.29,.142),.621,a));
		c=mix(c,ochre,blot(p-vec2(.87,.52),.133,a));
		c=mix(c,jade,rim(q+vec2(.126,-.034),.863,.018,a));
	}else{
		vec2 b=floor((p+2.)*4.);
		c=mix(ink,paper,mod(b.x+b.y,2.));
		if(abs(p.x)<.175-p.y*.31&&abs(p.y+.154)<.47)c=tomato;
		c=mix(c,tomato,blot(p-vec2(0.,.37),.346,a));
		if(abs(p.x)<.392&&abs(p.y-.017)<.067)c=ochre;
	}
	float grain=fract(52.982*fract(dot(floor(p*271.),vec2(.06711,.00584))));
	ALBEDO=c*(1.+(grain-.5)*.137*(1.-smoothstep(.005,.042,a)));
	ROUGHNESS=.87;
}
