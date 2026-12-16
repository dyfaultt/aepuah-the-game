shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
#include "garment_fit.gdshaderinc"
#include "kit_fit.gdshaderinc"
void vertex(){
	if(cadence.z>3.5) {
		if(fit_kit(VERTEX,UV,UV2))VERTEX+=NORMAL*.0022;
		else VERTEX=vec3(0.);
	} else {
		drape(VERTEX,NORMAL,UV,UV2);
		contract_arm(VERTEX,NORMAL,UV.y,cadence.z);
		tailor(VERTEX,NORMAL,UV.y);
		close_lids(VERTEX,UV2,UV.x);
		smile(VERTEX,UV.y);
		VERTEX+=NORMAL*.0022;
	}
}
void fragment(){
	ALBEDO=vec3(.021,.009,.044);
}
