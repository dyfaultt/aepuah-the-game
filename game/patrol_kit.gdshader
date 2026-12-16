shader_type spatial;
render_mode cull_disabled;

void vertex() {
	// Rig 4 has red forearms in its vertex palette, outside the jersey mask.
	vec3 blue = vec3(0.018, 0.05, 0.172);
	if (UV.y > 0.0) VERTEX = vec3(0.0);
	if (UV.x > 0.0) COLOR.rgb = blue * UV.x;
	else if (COLOR.r > 0.20 && COLOR.g < 0.04) COLOR.rgb = blue * (1.75 * COLOR.r);
	else if (VERTEX.y < 0.14 && COLOR.g > 0.5) COLOR.rgb = blue * 0.26;
}

void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.72;
}
