shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform vec4 accent : source_color;
uniform float impact;
uniform float shift;
uniform float t;

float hash(float i) {return fract(sin(i*27.517+2.21)*13561.85);}
void fragment() {
	vec2 p = UV*2.-1.;
	float radius = length(p);
	float edge = smoothstep(.24,1.21,radius);
	vec2 uv = SCREEN_UV;
	// Leave the centre stable. Only peripheral strips slip out of sync.
	float amount = impact * edge;
	float stripe = hash(floor(UV.y*65.)+floor(t*20.)*91.);
	uv.x += amount * (stripe-.5)*.033*step(.76,stripe);
	vec3 rgb = texture(scene,uv).rgb;
	if (impact>.001) {
		vec2 drift = p*amount*.011;
		rgb.r = texture(scene,uv+drift).r;
		rgb.b = texture(scene,uv-drift).b;
		float theta = atan(p.y,p.x+.00001)*27.;
		float seed = hash(floor(theta));
		float phase = fract(t*(3.+seed*3.) + seed*51.);
		float r = .35+seed*.28+phase*.41;
		float front = smoothstep(r,r+.35,radius);
		float beam = 1.-smoothstep(.02,.12,abs(fract(theta)-.5));
		rgb = mix(rgb,accent.rgb,.16*amount);
		rgb += mix(accent.rgb,vec3(1.),seed)*front*beam*amount*1.12;
	}
	if (shift>.0) {
		// The suit-up changes the local grade only. Protect the bright,
		// saturated agents and combat tells against the indigo shadows.
		float luma = dot(rgb,vec3(.299,.587,.114));
		vec3 violet = vec3(.065,.035,.22);
		vec3 night = rgb*vec3(.52,.61,.93)+violet*(1.-luma);
		float energy = max(rgb.r,max(rgb.b,rgb.g))-min(rgb.r,min(rgb.g,rgb.b));
		night = mix(night,rgb,.9*smoothstep(.44,.81,energy)*smoothstep(.58,.94,max(rgb.r,rgb.b)));
		night *= 1.-.34*edge;
		night += edge*edge*mix(vec3(.155,.013,.26),vec3(.01,.15,.265),UV.x);
		rgb = mix(rgb,night,shift*(.46+.46*edge));
	}
	COLOR = vec4(rgb,1.);
}
