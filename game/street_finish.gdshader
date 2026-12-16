shader_type spatial;
uniform sampler2D patina : filter_linear_mipmap, repeat_enable;
uniform int material_kind = 0;
uniform float dusk = 0.;
varying vec3 world;
varying vec3 plane;
varying vec3 pigment;
varying float tint;
varying vec3 extent;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	plane=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	extent=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	pigment=pow(max(COLOR.rgb,vec3(.00001)),vec3(2.2));
	tint=fract(dot(MODEL_MATRIX[3].xyz,vec3(.177,.182,.271)));
}

float h(vec2 p){
	vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
void fragment(){
	vec2 q=abs(plane.y)>.83?world.xz:vec2(abs(plane.x)>.6?world.z:world.x,world.y);
	float fade=1.-smoothstep(22.,74.,length(VERTEX));
	vec4 larger=texture(patina,q*.085);
	vec4 smaller=texture(patina,q*.681);
	float grain=smaller.b-.5;
	float mottled=(larger.r-.5)*.61+(smaller.g-.5)*.39;
	vec3 col=pigment;
	ROUGHNESS=.84;
	if(material_kind==0){
		// Warm plaster, limestone, painted timber and garage trim.
		float base=smoothstep(-.02,1.35,world.y);
		float lightfall=mix(.68,1.,base);
		float streaks=texture(patina,q*vec2(.535,.084)).r-.5;
		float bleaching=.47*mottled+.15*grain+.13*streaks;
		col*=mix(vec3(.83,.88,.97),vec3(1.),base)*lightfall*(.96+bleaching);
		// Limestone block courses on the institutional facades.
		if(extent.y>7. && abs(plane.y)<.1 && max(extent.x,extent.z)>7.){
			vec2 tile=q*vec2(.67,1.48);
			tile.x+=mod(floor(tile.y),2.)*.5;
			vec2 groove=abs(fract(tile)-.5);
			float mortar=smoothstep(.474,.498,max(groove.x,groove.y))*fade;
			col*=1.-.12*mortar+.037*(h(floor(tile))-.5);
		}
	}else if(material_kind==1){
		// Rough asphalt. Center wear follows each street's two wheel tracks.
		float along=extent.x>extent.z?UV.y:UV.x;
		float edge=abs(.5-along)*min(extent.x,extent.z);
		float track=abs(abs(edge-2.17)-.844);
		float wear=1.-smoothstep(.02,.45,track);
		float dust=smoothstep(3.34,4.42,edge+larger.r*.23);
		float seam=1.-smoothstep(.001,.023,abs(larger.r+.03*(larger.g-.5)-.481));
		float fault=seam*smoothstep(.5,.68,larger.g)*fade;
		float aggregate=smaller.b*.5+larger.a*.5;
		col*=.91+.56*mottled+.57*(aggregate-.5)-.089*wear-.32*fault;
		col=mix(col,vec3(.146,.143,.163),dust*.62);
		ROUGHNESS=.77+.18*smaller.g-.12*wear;
	}else if(material_kind==2){
		// Fine gravel and water stains in the concrete. Raised joints at the curbs.
		float fault=(1.-smoothstep(.0,.016,abs(.5-larger.g-.014*smaller.g)))*smoothstep(.51,.664,larger.r);
		col*=.88+.47*mottled+.23*grain-.19*fault*fade;
		col*=mix(vec3(.76,.76,.8),vec3(1.),smoothstep(.0,.077,min(UV.x,1.-UV.x)));
	}else if(material_kind==3){
		// Asphalt shingles with lapped, staggered joints and weathered tabs.
		vec2 tile=(abs(plane.x)>.06?world.zx:world.xz)*vec2(2.28,4.4);
		tile.x+=.4*mod(floor(tile.y),2.);
		vec2 f=fract(tile);
		float seam=smoothstep(.915,.997,f.y)+.46*smoothstep(.976,.999,f.x);
		float tab=.85+.25*h(floor(tile))-.37*seam+.16*(1.-f.y);
		col*=mix(.94,tab,fade)+.46*mottled+.24*grain;
	}else if(material_kind==4){
		// Peeling paint at the edges of road markings.
		float edge=2.*max(abs(UV.x-.5),abs(UV.y-.5));
		float worn=smoothstep(.63,.82,smaller.g+.163*edge);
		col=mix(col,vec3(.15,.15,.18),worn*.75*fade);
		col*=.94+.42*mottled+.14*grain;
	}else if(material_kind==5){
		// Weathered trunk with scars from old palm leaves.
		vec2 wood=vec2(UV.x,world.y);
		float ribs=fract(world.y*5.22+.148*sin(wood.x*26.+larger.r)+.37*larger.r+.289*smaller.g);
		float marks=smoothstep(.70,1.,ribs);
		float stripe=texture(patina,wood*vec2(1.63,.089)).g;
		col*=(.86+.36*ribs-.44*marks+.73*(stripe-.5)+.26*grain);
	}else if(material_kind==6){
		// Window panes retain the hue of the sky and catch a sliver of reflected sun.
		vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
		vec3 reflected=reflect(-eye,plane);
		float glow=smoothstep(-.02,.46,reflected.y);
		float ridge=texture(patina,reflected.xz*.74+reflected.yy*.3).r;
		float low=1.-smoothstep(.02,.036,reflected.y-.14*(ridge-.5));
		vec3 sky=mix(vec3(.38,.57,.775),vec3(.088,.28,.705),glow);
		sky=mix(sky,vec3(.076,.173,.197)*(.39+ridge),low);
		sky=mix(sky,sky*vec3(1.19,.48,.61),dusk);
		float band=fract(UV.x+.51*UV.y+.07*eye.x);
		float sheen=step(.62,band)-step(.695,band)+.67*(step(.718,band)-step(.752,band));
		float lamp=smoothstep(.28,.64,tint)*dusk;
		// Drapes sit just behind the glass and shift against the frame as the viewer moves.
		if(extent.y>.85 && max(extent.x,extent.z)>.82 && abs(plane.y)<.1){
			float u=UV.x+.095*dot(eye,cross(plane,vec3(0.,1.,0.)));
			float drape=smoothstep(.301+.12*tint,.321+.12*tint,abs(u-.5)+.042*sin(UV.y*4.2));
			float folds=.47+.125*cos(u*73.)+.062*cos(u*114.);
			col=mix(col,vec3(.84,.74,.66)*folds,drape*.637);
			float slat=1.-smoothstep(.072,.17,fract(UV.y*22.));
			col*=1.-.22*slat*(1.-drape)*fade;
		}
		col=mix(col,sky,.44)*(.81+.19*UV.y+.22*sheen);
		EMISSION=sky*.07+mix(vec3(1.26,.654,.232),vec3(.98,.382,.137),tint)*lamp*(.63+.42*UV.y);
		ROUGHNESS=.22;
		SPECULAR=.47;
	}else if(material_kind==7){
		// Mown turf, irregular sun-dried patches, and fine blades at grazing angles.
		float mottling=texture(patina,q*.012).r;
		float shade=smoothstep(.405,.663,mottling+mottled*.6);
		float rows=.108*smoothstep(-.27,.31,sin(q.x*1.15+q.y*.623));
		col=mix(vec3(.073,.176,.014),vec3(.242,.352,.022),shade);
		col*=.92+rows+.35*mottled+.039*smaller.g+fade*(.54*grain+.33*(larger.b-.5));
	}else if(material_kind==8){
		// Glints on rippled fountain water.
		float flow=texture(patina,q*.32+TIME*vec2(.056,.086)).g;
		float ripple=flow+texture(patina,q*.49-TIME*vec2(.041,.052)).r;
		col=mix(vec3(.021,.351,.442),vec3(.59,.988,1.),smoothstep(1.037,1.48,ripple));
		EMISSION=vec3(.032,.379,.49)*(.27+.5*dusk);
		ROUGHNESS=.125;
	}else if(material_kind==9){
		// Stretcher bond and shallow, sunlit mortar joints.
		vec2 tile=q*vec2(2.85,6.76);
		tile.x+=.5*mod(floor(tile.y),2.);
		vec2 v=fract(tile);
		vec2 aa=clamp(fwidth(tile),vec2(.008),vec2(.42));
		vec2 groove=smoothstep(vec2(.464,.42)-aa*.5,vec2(.485,.485)+aa*.5,abs(v-.5));
		float brick=h(floor(tile));
		float beam=.78+.18*smoothstep(.0,2.42,world.y);
		vec3 clay=mix(vec3(.26,.042,.046),vec3(.625,.17,.085),brick);
		float edge=1.-smoothstep(.05,.16,v.y);
		float line=max(groove.x,groove.y);
		col=mix(clay*(.93+.19*edge+.61*mottled+.12*grain),vec3(.91,.566,.4),line*.57);
		col*=beam*(1.-.15*smoothstep(.69,.98,v.y));
	}else if(material_kind==10 || material_kind==11){
		// Buff terrazzo with red brick bands and a sealer-worn border.
		vec2 local=world.xz-MODEL_MATRIX[3].xz;
		vec2 p=extent.z>extent.x?local:local.yx;
		float stripe=abs(fract(p.y/4.56)-.5)*4.56;
		vec2 tile=p*vec2(.695,.656);
		tile.y+=.5;
		vec2 uv=fract(tile);
		
		vec2 spread=clamp(fwidth(tile),vec2(.012),vec2(.126));
		vec2 grout=smoothstep(vec2(.48)-spread,vec2(.5)+spread,abs(uv-.5));
		float rim=max(grout.x,grout.y);
		float var_=.84+.107*h(floor(tile))+.26*mottled+(.218*grain+.28*(larger.b-.5))*fade;
		float weather=texture(patina,world.xz*.31).g;
		var_*=.845+weather*.26;
		vec3 tilecol=vec3(.858,.532,.397)*var_*(1.-.187*rim);
		vec2 course=material_kind==10?p*vec2(5.22,3.98):p*vec2(4.26,5.87);
		vec2 width=clamp(fwidth(course)*.66,vec2(.005),vec2(.5));
		vec2 chink=smoothstep(vec2(.456)-width*.5,vec2(.481)+width*.5,abs(fract(course)-.5));
		float crack=max(chink.x,chink.y);
		float value=h(floor(course));
		vec3 brick=mix(vec3(.36,.051,.052),vec3(.553,.132,.086),value);
		brick=mix(brick,vec3(.825,.581,.442),crack*.776);
		brick*=.76+.24*weather+.24*mottled+.17*grain;
		float groutmask=1.-smoothstep(.114,.118+min(.20,fwidth(p.y)),stripe);
		col=material_kind==11?brick:mix(tilecol,brick,groutmask);
		ROUGHNESS=.756;
	}else if(material_kind==12){
		// Hammered bronze fittings and wrought iron.
		col*=.9+larger.r*.185+.172*grain;
		METALLIC=.39;
		ROUGHNESS=.262+.17*larger.r;
		SPECULAR=.66;
		float spec=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),4.);
		EMISSION=vec3(.162,.081,.114)*spec;
	}else if(material_kind==13){
		vec2 wood=vec2(world.z,world.y+world.x);
		float veins=texture(patina,wood*vec2(.22,3.67)).r;
		float polish=smoothstep(.49,.73,veins+.12*larger.g);
		col*=.78+.24*veins+.184*polish+.063*grain;
		ROUGHNESS=.46;
	}
	ALBEDO=max(col,vec3(.003));
}
