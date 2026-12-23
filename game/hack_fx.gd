extends RefCounted

## One dynamic surface per actor. All peers build the same effect from the
## selected target and host clock. Camera-facing accents stay readable at range.
const HACKS := preload("res://quick_hacks.gd")
const LOCK := -1
const CYAN := Color("10e6ff")
const GREEN := Color("04df46")
const PINK := Color("ef25e7")
const GOLD := Color("ff8210")

var actor
var lines := ImmediateMesh.new()
var layer := MeshInstance3D.new()
var material := StandardMaterial3D.new()
var _view := Basis.IDENTITY
var _mode := 0
var _clock := 0.
var _last_tick := 0
var _origin := Vector3.ZERO
var _mark := Vector3.ZERO

func _init(fighter):
	actor = fighter
	layer.name = "QuickHacks"
	layer.mesh = lines
	layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(1.55, 1.55, 1.55)
	actor.add_child(layer)
	layer.top_level = true
	layer.global_transform = Transform3D.IDENTITY
	layer.hide()

func reset():
	layer.hide()
	lines.clear_surfaces()
	_clock = 0.
	_mode = 0
	_last_tick = 0

func update(hacks, dt: float):
	var mode: int = LOCK if hacks.selecting else hacks.effect
	if not mode or not is_instance_valid(hacks.target):
		if _mode == 0: return
		# The simulation releases Codex on the sixth tick. Let the last burst
		# dissipate at its impact position after the target is released.
		if _mode != HACKS.CORRUPT or _last_tick < 5 or _clock < 5.86 or _clock >= 6.29:
			reset()
			return
		_clock = maxf(6., _clock + dt)
		_last_tick = 6
	else:
		var source: float = HACKS.TIMEOUT - hacks.left if hacks.selecting else hacks.age
		if mode != _mode:
			_mode = mode
			_clock = source
			_origin = actor.vibe.pos[1]
		else:
			# Smooth the gaps between remote snapshots without advancing a hit.
			_clock = clampf(_clock+dt, source, source+.045)
		if hacks.selecting: _origin = actor.vibe.pos[1]
		_last_tick = hacks.ticks
		_mark = hacks.target.position + Vector3.UP
	_view = actor.arena.cam.global_basis.orthonormalized()
	lines.clear_surfaces()
	lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	match _mode:
		LOCK: _lock()
		HACKS.SIPHON: _siphon(hacks.healed)
		HACKS.CORRUPT: _corrupt()
		HACKS.CRASH: _crash()
	lines.surface_end()
	layer.show()

func _quad(p: Vector3, u: Vector3, v: Vector3, color: Color):
	lines.surface_set_color(color)
	lines.surface_add_vertex(p-u-v)
	lines.surface_add_vertex(p-u+v)
	lines.surface_add_vertex(p+u+v)
	lines.surface_add_vertex(p-u-v)
	lines.surface_add_vertex(p+u+v)
	lines.surface_add_vertex(p+u-v)

func _beam(a: Vector3, b: Vector3, width: float, color: Color, core:=false):
	var at := (a+b)*.5
	var length := (b-a)*.5
	var side := length.cross(_view.z).normalized()*width
	if core: _quad(at,length,side*2.6, Color(color, color.a*.17))
	_quad(at,length,side,color)
	if core: _quad(at,length,side*.39, Color(Color.WHITE,color.a*.94))

func _arc(center: Vector3, radius: float, width: float, angle: float, sweep: float, color: Color):
	var p := center + Vector3(cos(angle),0.,sin(angle))*radius
	for j in 12:
		var a := angle + sweep*(j+1)/12.
		var q := center + Vector3(cos(a),0.,sin(a))*radius
		_beam(p,q,width,color)
		p = q

func _plus(p: Vector3, size: float, alpha: float):
	var u := _view.x*size
	var v := _view.y*size
	var shadow := Color(.01,.15,.16,alpha)
	_quad(p,u*1.15,v*.49,shadow)
	_quad(p,v*1.15,u*.49,shadow)
	_quad(p,u,v*.34,Color(GREEN,alpha))
	_quad(p,v,u*.34,Color(GREEN,alpha))
	_quad(p,u*.72,v*.13,Color(Color.WHITE,alpha))
	_quad(p,v*.72,u*.13,Color(Color.WHITE,alpha))

func _lock():
	# A hairline and moving data packets leave both silhouettes exposed.
	var delta := _mark - _origin
	var tip := smoothstep(0.,.14,_clock)
	_beam(_origin,_origin+delta*tip,.016,Color(CYAN,.64),true)
	for i in 5:
		var t := fmod(_clock*.91+i*.2,1.)*tip
		var p := _origin + delta*t
		_quad(p,_view.x*.054,_view.y*.054,CYAN)
		_quad(p,_view.x*.028,_view.y*.028,Color.WHITE)
	for i in 3:
		var y := sin(_clock*3.)*.72
		_arc(_mark+Vector3.UP*y, .63+.17*(1.-tip), .021, _clock*1.8+i*TAU/3., 1.47, Color(CYAN,.78))

func _siphon(healed: float):
	# Two braids travel from the opponent into the caster, not into Codex.
	var end: Vector3 = actor.position + Vector3.UP*1.23
	var fade := 1. - smoothstep(.58,.8,_clock)
	var span := end - _mark
	var up := Vector3.UP * clampf(.45+span.length()*.09,.5,1.75)
	for strand in 2:
		var prev := _mark
		var head := smoothstep(.0,.40,_clock-.064*strand)
		var tail := smoothstep(.18,.74,_clock-.03*strand)
		for i in 22:
			var t := lerpf(tail,head,(i+1)/22.)
			var phase := t*TAU*1.6 + strand*PI - _clock*6.
			var p := _mark + span*t + (up+_view.x*.36*cos(phase)+_view.y*.21*sin(phase))*sin(t*PI)
			if i > 0 or tail == 0.: _beam(prev,p,.049,Color(GREEN,fade),strand==0)
			if i%11 == 5: _plus(p,.154,fade*smoothstep(.0,.25,head-tail))
			prev = p
	if healed > 0.:
		for i in 7:
			var t := clampf((_clock-.305-i*.025)*3.,0.,1.)
			var a := i*2.4
			_plus(end + Vector3(cos(a)*.66,t*1.2-.39,sin(a)*.66),.157,sin(t*PI))
	_arc(_mark,.55+_clock*.6,.037,_clock*3.,TAU,Color(GREEN,fade))

func _corrupt():
	var fade := 1. - smoothstep(6.,6.29,_clock)
	var tick_age := maxf(0., _clock - _last_tick)
	var burst := 1. - smoothstep(.0,.29,tick_age)
	if _clock < .23: _beam(_origin,_mark,.057,Color(PINK,burst),true)
	# Glitch strips phase upward, splitting away on each damage tick.
	for i in 16:
		var a := i*2.4 + _clock*2.9
		var y := fmod(_clock*.68+i*.137,1.)
		var r := .56 + .42*burst
		var offset := Vector3(cos(a)*r,(y-.5)*2.22,sin(a)*r)
		var flicker := sin(i*37. + floorf(_clock*13.))
		var p := _mark + offset + _view.x*.15*flicker
		var width := .084 + .045*flicker + .13*burst
		var alpha := fade * sin(y*PI)
		_quad(p,_view.x*width,_view.y*.038,Color(PINK,alpha))
		_quad(p+_view.y*.05,_view.x*width*.73,_view.y*.012,Color(Color.WHITE,alpha))
	for i in 3:
		var p := _mark + Vector3.UP*(-.85+i*.8+.08*sin(_clock*3.))
		_arc(p,.69+burst*.23,.021+burst*.025,_clock*3.7+i*2.1,3.9,Color(PINK,fade*.91))
	if burst > 0.:
		_arc(_mark-Vector3.UP*.89,1.35-burst*.87,.057,_clock,TAU,Color(PINK,burst))

func _crash():
	# Deterministic forked flash. All shards share the impact but tumble
	# along different ballistic paths, with no collision or combat state.
	var flash := 1. - smoothstep(.17,.42,_clock)
	var fade := 1. - smoothstep(.43,.8,_clock)
	if flash > 0.:
		var side := (_mark-_origin).cross(_view.z).normalized()
		for fork in 3:
			var p := _origin
			var bias := (.55 if fork == 1 else -.55) if fork else 0.
			for i in 11:
				var t := (i+1)/11.
				var phase := i*23.78+fork*123.7+floorf(_clock*18.)
				var jag := .19*cos(phase) + .085*sin(phase*3.4)
				var q := _origin.lerp(_mark,t)+side*((bias+jag)*sin(PI*t))
				_beam(p,q,.058 if fork == 0 else .021,Color(GOLD,flash),true)
				p = q
	for i in 27:
		var a := i*2.4
		var t := _clock
		var velocity := Vector3(cos(a),.51+sin(i*1.77),sin(a))*(2.36+sin(i*37.))
		var p := _mark + velocity*(t+.03) - Vector3.UP*(t*t*3.85)
		var axis := _view.x.rotated(_view.z,a+t*(6.+i*.28))
		var u := axis*(.063+.12*fade)
		var v := axis.cross(_view.z)*.068
		lines.surface_set_color(Color(GOLD,fade))
		lines.surface_add_vertex(p-u-v)
		lines.surface_add_vertex(p-u+v)
		lines.surface_set_color(Color(Color.WHITE,fade))
		lines.surface_add_vertex(p+u)
	_arc(_mark-Vector3.UP*.87, .58+2.26*_clock, .056, _clock, TAU, Color(GOLD,fade))
