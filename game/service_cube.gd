extends RefCounted
## Purely visual coding duel enclosure. All panels, rails and flying pixels
## share one draw per fighter. The match clock drives both the lock and release.
const HALF := 1.275
const TILES := 8
const PIXELS := 68
const LAUNCH := .55
static var shell: ArrayMesh
static var channel: ArrayMesh
var _link: MeshInstance3D
var _box := MeshInstance3D.new()
var _light := OmniLight3D.new()
var _side: int

func _init(actor: Node3D, side: int):
	_side = side
	if shell == null: shell = _build()
	_box.name = "ServiceCube"
	_box.mesh = shell
	_box.position.y = HALF + .035
	_box.scale = Vector3.ONE * HALF
	_box.rotation.y = PI * .1
	_box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box.extra_cull_margin = 3.
	actor.add_child(_box)
	_light.name = "TerminalLight"
	_light.light_color = Color("ff8c34") if side == 0 else Color("2ce4ff")
	_light.omni_range = 2.9
	_light.light_specular = .4
	_light.shadow_enabled = false
	_light.position = Vector3(-.63, .31, -.63)
	_box.add_child(_light)
	# One shared world-space link per encounter, including spectator views.
	if side == 0 and actor.get("service"):
		if channel == null: channel = _build_channel()
		_link = MeshInstance3D.new()
		_link.name = "Handshake"
		_link.mesh = channel
		_link.top_level = true
		_link.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_box.add_child(_link)
	update(0., -1., false)

func update(age: float, result_age: float, lost: bool):
	if not is_instance_valid(_box): return
	if _link:
		if age < LAUNCH and result_age < 0.: _pulse(age)
		else:
			_link.hide()
			_link = null
	var rise := maxf(0., age - .07 * _side)
	var release := result_age / preload("res://service_duel.gd").RESULT_TIME
	_box.set_instance_shader_parameter(&"phase", Vector4(rise, release, _side, float(lost)))
	var flash := 1. - smoothstep(.01, .39, release) if release >= 0. else sin(PI * smoothstep(0., .48, rise))
	_light.light_energy = (.82 + .16 * sin(age * 4.) + 2.3 * flash) * (1. - smoothstep(.16, .76, release))
	_light.position.y = -.78 + 1.09 * smoothstep(0., .41, rise)

func _pulse(age: float):
	var a = _box.get_parent()
	if not a.service or not is_instance_valid(a.service.defender):
		_link.hide()
		return
	var laptop: Node3D = a.model.joints.Laptop
	var source := laptop.global_position + Vector3.UP * .14
	var target: Vector3 = a.service.defender.global_position + Vector3.UP * 1.23
	var span := target - source
	var length := span.length()
	_link.visible = length > .05
	if not _link.visible: return
	var up := Vector3.BACK if absf(span.y) > .99 * length else Vector3.UP
	_link.global_transform = Transform3D(Basis.looking_at(span, up), source)
	_link.custom_aabb = AABB(Vector3(-4., -4., -length-4.), Vector3(8., 8., length+8.))
	_link.set_instance_shader_parameter(&"flight", Vector2(age, length))

func dispose():
	if is_instance_valid(_box): _box.queue_free()
	_box = null
	_light = null
	_link = null

# The 3 x 5 characters occupy padded 8 x 8 atlas cells. Filtering the tiny
# atlas keeps the distant rival's code legible without a font or a viewport.
static func _alphabet() -> ImageTexture:
	# 0  1  <  >  /  {  }  =  +  -  [  ]  !  :  x  *
	const GLYPHS := [
		0b111_101_101_101_111, 0b010_110_010_010_111, 0b001_010_100_010_001, 0b100_010_001_010_100,
		0b001_001_010_100_100, 0b011_010_100_010_011, 0b110_010_001_010_110, 0b000_111_000_111_000,
		0b000_010_111_010_000, 0b000_000_111_000_000, 0b111_100_100_100_111, 0b111_001_001_001_111,
		0b010_010_010_000_010, 0b000_010_000_010_000, 0b000_101_010_101_000, 0b101_010_111_010_101]
	var atlas := Image.create(GLYPHS.size() * 8, 8, false, Image.FORMAT_R8)
	for i in GLYPHS.size():
		for y in 5:
			for x in 3:
				if GLYPHS[i] & (1 << (14 - y * 3 - x)):
					atlas.set_pixel(i * 8 + x + 2, y + 1, Color.WHITE)
	return ImageTexture.create_from_image(atlas)

static func _build() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8207
	# A separate pivot and launch seed per tile let the shader fracture all
	# six walls without creating physics objects or per-frame mesh uploads.
	var index := 0
	for face in 6:
		var frame := Basis(Vector3.UP, face * PI * .5)
		if face >= 4: frame = Basis(Vector3.RIGHT, PI * (.5 if face == 4 else -.5))
		var kind := maxf(0., face - 3.)
		for y in TILES:
			for x in TILES:
				var center := (Vector2(x, y) + Vector2(.5, .5)) / TILES
				var pivot := frame * Vector3(center.x * 2. - 1., center.y * 2. - 1., 1.)
				st.set_color(Color(pivot.x * .5 + .5, pivot.y * .5 + .5, pivot.z * .5 + .5))
				st.set_uv2(Vector2(kind, rng.randf()))
				for corner: Vector2 in [Vector2.ZERO, Vector2.DOWN, Vector2.ONE, Vector2.RIGHT]:
					var uv := (Vector2(x, y) + corner) / TILES
					st.set_uv(uv)
					st.add_vertex(frame * Vector3(uv.x * 2. - 1., uv.y * 2. - 1., 1.))
				for n in [0, 1, 2, 0, 2, 3]: st.add_index(index + n)
				index += 4
	for i in PIXELS:
		var wall := Basis(Vector3.UP, (i % 4) * PI * .5)
		var start := wall * Vector3(rng.randf_range(-1., 1.), 0., rng.randf_range(1.005, 1.12))
		st.set_uv2(Vector2(3., rng.randf()))
		for corner: Vector2 in [Vector2.ZERO, Vector2.DOWN, Vector2.ONE, Vector2.RIGHT]:
			st.set_uv(corner)
			st.add_vertex(start)
		for n in [0, 1, 2, 0, 2, 3]: st.add_index(index + n)
		index += 4
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = SOURCE
	mat.set_shader_parameter("alphabet", _alphabet())
	st.set_material(mat)
	return st.commit()

const SOURCE := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
instance uniform vec4 phase; // age, result age, side, lost
uniform sampler2D alphabet : filter_linear, repeat_disable;
varying float reveal;
varying float glow;
varying float opacity;
const vec3 INK = vec3(.009, .004, .037);
const vec3 WHITE = vec3(2.1, 2.3, 2.4);

mat2 spin(float a) {
	return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
}

void vertex(){
	float t = phase.x;
	float end = max(phase.y, 0.);
	float seed = UV2.y;
	float launch = fract(seed * 139.);
	float built = smoothstep(0.,.46,t);
	float climb = phase.w < .5 ? smoothstep(.12,.99,end) : 0.;
	float blast = phase.w > .5 ? max(0.,end-.064-.087*seed) : 0.;
	opacity = 1. - smoothstep(.63,.983,end);
	glow = smoothstep(.01,.11,end) * (1.-smoothstep(.12,.36,end));
	reveal = 0.;
	if (UV2.x > 2.5) {
		// A traveling spray meets the closing lid, then idles along the sides.
		float loop = fract(t*(.32 + .37*launch) + seed);
		float y = mix(built+.15*(seed-.5),loop,smoothstep(.32,.88,t));
		VERTEX.y = -1. + 2.*y + climb*1.8;
		VERTEX.xz *= 1. + blast*(1.4+1.8*seed);
		float speed = 1. + 3.*(climb+blast);
		vec2 size = vec2(.013 + .021 * launch,.021 + .043 * seed * speed);
		VERTEX += mat3(inverse(MODELVIEW_MATRIX)) * vec3((UV-.5)*size,0.);
		opacity *= .12 + .88 * sin(PI*loop);
	} else {
		// The roof sweeps upward from the feet. Clamp the adjoining walls
		// to it so the symbols stay square throughout the assembly.
		if (UV2.x > 1.5) VERTEX.y = 2.*built - 1.;
		else VERTEX.y = min(VERTEX.y, 2.*built - 1.);
		reveal = .5 + .5*VERTEX.y;
		vec3 pivot = COLOR.rgb*2.-1.;
		if (blast > 0. || climb > 0.) {
			vec3 piece = VERTEX - pivot;
			if (phase.w > .5) {
				// Knock the individual shards away from their own hinge.
				piece.xy = spin(blast*(seed-.5)*16.) * piece.xy;
				piece.yz = spin(blast*(launch-.5)*19.) * piece.yz;
				piece *= 1. - smoothstep(.18,.77,blast);
				pivot += normalize(pivot)*blast*(.48 + 2.35*seed);
				pivot.y += blast*(.26+2.8*launch-4.6*blast);
				opacity *= 1.-smoothstep(.22,.81,blast+.13*seed);
			} else {
				// The winning enclosure unlocks upward in a wave.
				float lift = smoothstep(.23*reveal,.72+.25*seed,climb);
				piece.xz *= 1. - lift;
				pivot.xz *= 1. - lift*.4;
				pivot.y += lift*(1.7+.57*launch);
				opacity *= 1. - smoothstep(.28,.89,lift);
				glow += .75*sin(PI*lift);
			}
			VERTEX = pivot + piece;
		}
	}
}

float band(float d, float width, float aa){
	return 1.-smoothstep(width-aa,width+aa,abs(d));
}

float falling_code(vec2 uv, float t){
	float column = floor(uv.x*20.);
	float offset = fract(column*.618+phase.z*.25);
	float clock = t*(1.5 + 2.9*offset) + 13.*offset;
	vec2 cells = vec2(uv.x*20.,uv.y*14.+clock);
	float row = floor(cells.y);
	float id = floor(16.*fract(row*.413+column*.777+floor(t*3.+offset)*.203));
	vec2 p = (fract(cells)-.5)*vec2(.62,.96) + vec2(.4375);
	float glyph = texture(alphabet,vec2((id+p.x)/16.,p.y)).r;
	float trail = fract((row-5.*offset)/9.);
	return glyph * pow(1.-trail,1.65);
}

void fragment(){
	float t = phase.x;
	float end = max(phase.y,0.);
	vec3 tint = phase.z<.5 ? vec3(3.35,.46,.009) : vec3(.005,1.45,3.25);
	vec3 core = phase.z<.5 ? vec3(3.9,1.8,.15) : vec3(.08,2.6,3.5);
	float breakup = phase.w * smoothstep(.07,.26,end);
	vec3 paint;
	float alpha;
	if (UV2.x > 2.5) {
		paint = mix(tint,WHITE,step(.64,UV2.y));
		alpha = .98;
	} else {
		vec2 p = abs(UV-.5)*2.;
		float d = 1.-max(p.x,p.y);
		float w = 1.-min(p.x,p.y);
		float aa = clamp(fwidth(d)*.65,.001,.04);
		float beat = .5 + .5*sin(4.7*t);
		// Hard ink offsets keep the rails readable against the pale streets.
		float edge = band(d,.026,aa);
		float line = band(d-.064,.004,aa);
		float cap = band(d-.049,.031,aa) * band(w,.223,aa);
		float bolts = band(abs(d-.053)+abs(w-.058),.024,aa);
		float ruler = band(d-.096,.010,aa)*band(fract(w*23.)-.5,.12,aa*8.);
		float signal = band(fract((UV.x+UV.y)*2.-1.43*t)-.5,.08,.074);
		float aura = exp(-d*15.)*(.53+.18*beat+.21*signal);
		float trim = edge + line*.77 + cap + ruler*.8;
		float pin = band(d-.011,.004,aa) + bolts + signal*trim;
		float code = 0.;
		float build = smoothstep(0.,.46,t);
		float scan = band(reveal-build,.016,.012)*(1.-smoothstep(.38,.56,t));
		// A short afterglow on each newly stacked course of panels.
		float layer = floor(UV.y*8.)*.125;
		if (UV2.x < .5) {
			float hot = 1.-smoothstep(.1,.39,build-layer);
			scan += hot*band(UV.y-layer,.006,.006)*(1.-smoothstep(.37,.58,t));
		}
		if (UV2.x < .5) {
			// Leave a clear window in front of the fighter's face.
			float sides = smoothstep(.30,.78,p.x) + .5*smoothstep(.57,.89,p.y);
			code = falling_code(UV,t) * (.18 + .91*sides) * smoothstep(.066,.114,d);
			float stripe = band(fract(UV.y-.41*t)-.5,.005,.007);
			trim += stripe*(.085+.32*sides);
		} else {
			// A segmented seal rotates below the boots and around the lid.
			float radius = length(p);
			float a = atan(UV.y-.5,UV.x-.5+.00001)/TAU;
			float marks = band(fract(a*44.+t*.9)-.5,.17,.05);
			float arc = band(fract(a*6.-t*.51)-.5,.39,.008);
			trim += (band(radius-.76,.019,aa)*arc+band(radius-.83,.029,aa)*marks
				+band(radius-.667,.005,aa)) * (UV2.x>1.5 ? .53 : .96);
			scan *= .17;
		}
		float shard = breakup * (.43+.52*UV2.y);
		float flash = min(1.,glow + scan);
		float ink = max(band(d,.042,aa),.8*band(d-.05,.045,aa)*band(w,.24,aa));
		paint = mix(INK,tint,clamp(.21+.81*aura-ink+1.8*trim+code,0.,1.));
		paint = mix(paint,core,clamp(.48*trim+code+shard,0.,1.));
		paint = mix(paint,WHITE,clamp(pin+.71*scan+.54*flash*trim,0.,1.));
		alpha = .066 + aura + max(ink*.90,trim) + .93*code + .37*flash + .89*scan + shard;
		if (!FRONT_FACING) alpha *= .45 + .51*breakup;
	}
	ALBEDO = paint;
	ALPHA = min(alpha,1.)*opacity*smoothstep(.29,.88,-VERTEX.z);
}
"""

# Three continuous strips, two expanding contact seals and 56 data pixels
# are issued together. Their travel is a function of duel time alone.
static func _build_channel() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var index := 0
	for lane in 3:
		st.set_uv2(Vector2(lane, 0.))
		for i in 81:
			for side in [-1., 1.]:
				st.set_uv(Vector2(i / 80., side))
				st.add_vertex(Vector3(side, 0., -i / 80.))
			if i > 0:
				for n in [-2,-1,0,0,-1,1]: st.add_index(index+n)
			index += 2
	for i in 58:
		st.set_uv2(Vector2(mini(5, i+3), i / 58.))
		for uv: Vector2 in [Vector2.ZERO, Vector2.DOWN, Vector2.ONE, Vector2.RIGHT]:
			st.set_uv(uv)
			st.add_vertex(Vector3(uv.x, uv.y, 0.))
		for n in [0, 1, 2, 0, 2, 3]: st.add_index(index+n)
		index += 4
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = HANDSHAKE
	mat.render_priority = 1
	st.set_material(mat)
	return st.commit()

const HANDSHAKE := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
instance uniform vec2 flight;
varying float amount;
varying float color_mix;
const vec3 AMBER = vec3(3.9,.52,.012);
const vec3 CYAN = vec3(.014,1.78,3.35);
const vec3 WHITE = vec3(2.72,2.87,2.93);

vec3 path(float u, float width) {
	// Two short bevels bend the cable over the gap.
	float rise = clamp((u-.075)*5.,0.,1.);
	float drop = clamp((.91-u)*4.35,0.,1.);
	return vec3(.14*sin(TAU*u),rise*drop*.33,-u*flight.y/width)*width;
}

void vertex() {
	float age = flight.x;
	float reach = flight.y;
	float width = clamp(.67+reach*.06,.71,2.44);
	float head = smoothstep(.005,.272,age);
	float tail = smoothstep(.272,.535,age);
	float lane = UV2.x;
	mat3 face = mat3(inverse(MODELVIEW_MATRIX));
	amount = 1.-smoothstep(.42,.55,age);
	if (lane<2.5) {
		float u = UV.x;
		vec3 p = path(u,width);
		float twist = u*8.6-age*14.+lane*PI;
		float spread = lane<.5 ? 0. : .161*sin(PI*u);
		p.xy += width*spread*vec2(cos(twist),sin(twist));
		// Perpendicular to the eye and the cable axis, including in chase view.
		vec2 eye = (face*vec3(0.,0.,1.)).xy;
		vec2 side = length(eye)>.01 ? normalize(vec2(eye.y,-eye.x)) : vec2(0.,1.);
		float taper = .89+.97*(1.-smoothstep(.01,.15,abs(u-head)));
		p.xy += side * UV.y * width * (lane<.5 ? .121 : .062) * taper;
		VERTEX = p;
		color_mix = smoothstep(.32,.76,u);
	} else if (lane<4.5) {
		float arrival = lane-3.;
		float life = clamp((age-arrival*.229)/.3,0.,1.);
		float radius = (.09+.63*(1.-pow(1.-life,2.)))*width;
		VERTEX = path(arrival,width) + face*vec3((UV-.5)*2.*radius,0.);
		// Place the contact seal just outside the defender's chest.
		VERTEX.z += arrival*min(.34,reach*.18);
		amount = smoothstep(0.,.08,life)*(1.-smoothstep(.47,1.,life));
		color_mix = arrival;
	} else {
		float seed = UV2.y;
		float angle = seed*391.+age*3.3;
		float u = fract(13.71*seed);
		float birth = .033 + u*.209;
		float life = clamp((age-birth)/.26,0.,1.);
		vec3 p = path(min(1.,u+life*.12),width);
		p.xy += vec2(cos(angle),sin(angle))*(.065+life*(.27+.55*fract(seed*76.)))*width;
		float size = (.031+.055*fract(seed*29.))*width;
		VERTEX = p + face*vec3((UV-.5)*size,0.);
		amount = sin(life*PI);
		color_mix = u;
	}
}

void fragment(){
	float t = flight.x;
	float lane = UV2.x;
	vec3 hue = mix(AMBER,CYAN,color_mix);
	float alpha = 1.;
	float hot = 0.;
	if (lane<2.5) {
		float u = UV.x;
		float d = abs(UV.y);
		float nose = smoothstep(.005,.272,t)-u;
		float tail = u-smoothstep(.272,.535,t);
		float front = 1.-smoothstep(.0,.073,abs(nose));
		float tick = fract(u*clamp(flight.y*2.8,8.,38.)-t*12.+lane*.2);
		float dash = smoothstep(.02,.08,tick)*(1.-smoothstep(.72,.86,tick));
		float fill = lane<.5 ? 1. : dash;
		float core = 1.-smoothstep(.19,.34,d);
		alpha = smoothstep(-.024,0.,nose)*smoothstep(-.055,.0,tail);
		alpha *= fill*(core+.53*exp(-3.1*d));
		hot = core*(.26+.41*dash+.63*front);
	} else if (lane<4.5) {
		vec2 p = UV*2.-1.;
		float r = length(p);
		float spin = atan(p.y,p.x+.00001)+t*6.;
		float arc = smoothstep(-.45,-.32,sin(spin*6.));
		float ring = 1.-smoothstep(.028,.056,abs(r-.73));
		float rim = 1.-smoothstep(.007,.018,abs(r-.92));
		float flare = exp(-r*5.);
		alpha = ring*arc + .86*rim + .45*exp(-abs(r-.73)*8.) + flare;
		hot = .76*ring*arc+flare;
	} else {
		hot = step(.7,fract(UV2.y*71.));
	}
	ALBEDO = mix(hue,WHITE,clamp(hot,0.,1.));
	ALPHA = clamp(alpha*amount,0.,1.)*smoothstep(.28,.81,-VERTEX.z);
}
"""
