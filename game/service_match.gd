extends RefCounted
## Both fighters point to this one encounter. The caster owns its clock.
## Guests only display snapshots and never settle a duel themselves.
const DUEL = preload("res://service_duel.gd")
const CUBE = preload("res://service_cube.gd")
const NET = preload("res://service_net.gd")
var attacker
var defender
var duel
var view
var cubes := []
var _resolved := false
var _sounds := [0., 0.]
var _score := [0, 0]
var _result := false
var _locked := false

func _init(a, b, replica = null):
	attacker = a
	defender = b
	var g = a.arena
	var room = g.lan_match
	if replica:
		duel = replica
	else:
		var side := -1 if g.autoplay else 0 if a == g.player else 1 if b == g.player else -1
		var game_type := randi_range(0, 1)
		if g.combo_practice:
			game_type = g.combo_practice.next_duel
			g.combo_practice.next_duel = 1 - game_type
		if room:
			game_type = room.next_service
			if room.drivers[a.kind].pad or room.drivers[b.kind].pad: game_type = DUEL.RALLY
			room.next_service = 1 - game_type
		elif side >= 0 and g.pad:
			game_type = DUEL.RALLY
		duel = DUEL.new(game_type, a.levels[1], side, randi())
		if room:
			room.service_serial += 1
			NET.bind(duel, room.service_serial, b.kind, g.kind)
	view = NET.View.new() if replica else duel
	if replica: view.update(duel,0.)
	if g.player in [a,b]:
		if g.mode == "upgrade": g.leave_loot()
		_clear_controls()
		g.fx.audio("vc_link" if a == g.player else "vc_glitch", -4., .88)
	for fighter in [a,b]:
		fighter.service = self
		if fighter.vibe:
			fighter.vibe.cancel_input()
			fighter.vibe.framing = 0.
			fighter.model.vibe_typing = true
		if not replica:
			if fighter.kind == 0:
				if room or fighter == g.player: g.end_web_hold()
				fighter.stop_web()
			fighter.duel.interrupt(fighter)
			fighter.cancel_chain()
			fighter.hit_chain.clear()
			fighter.guard = false
			fighter.shove = Vector3.ZERO
			fighter.walk = Vector3.ZERO
			fighter.velocity = Vector3.ZERO
			fighter.dash_buffer = 0.
			fighter.casting = 0.
			fighter._pending_power = -1
			fighter.mantle.reset()
			var other = b if fighter == a else a
			var dir:Vector3 = fighter.flat(other.position - fighter.position).normalized()
			if dir != Vector3.ZERO:
				fighter.facing = dir
				fighter.rotation.y = atan2(-dir.x,-dir.z)
		cubes.append(CUBE.new(fighter, cubes.size()))
	# Keep both symbols inside the protective field.
	a.vibe.pos[1] = a.position + Vector3.UP * 1.66 + a.basis.x * .82

func _clear_controls():
	var g = attacker.arena
	g.mouse_attack = false
	g.trigger_l = false
	g.trigger_r = false
	g.shift_pressed = false
	g.last_shift = -1000
	if g.lan_match: g.lan_match.local.reset()

func step_actor(fighter, dt:float):
	if fighter.vibe:
		fighter.vibe.recover_agents(dt)
		fighter.vibe.visuals.update(fighter.vibe,dt)
	fighter.model.rest = 0.
	fighter.model.pose(dt, 0., true, "idle", 0.)
	if fighter != attacker: return
	duel.advance(dt)
	refresh()
	if duel.done: _settle()

func refresh(dt:=0.):
	if dt > 0.: view.update(duel,dt)
	if not _locked and view.age >= .40 and duel.human_side >= 0:
		_locked = true
		attacker.fx.audio("silk_set", -3., 1.27 if duel.human_side == 0 else .78)
	for i in 2:
		cubes[i].update(view.age, view.result_age if duel.winner >= 0 else -1., duel.winner == 1-i)
		if duel.human_side < 0: continue
		if duel.impact[i] > _sounds[i] or duel.score[i] > _score[i]:
			attacker.fx.audio("guard", -10., 1.63 if i == duel.human_side else 1.19)
		_sounds[i] = duel.impact[i]
		_score[i] = duel.score[i]
	if not _result and duel.winner >= 0 and duel.human_side >= 0:
		_result = true
		attacker.fx.audio("power" if duel.winner == duel.human_side else "cut", -4., .8)

func _settle():
	if _resolved: return
	var loser = defender if duel.winner == 0 else attacker
	var winner = attacker if duel.winner == 0 else defender
	# Settlement bypasses ordinary guard, shield and gear multipliers.
	# It can neither eliminate the loser nor extend a hit chain.
	var loss:float = loser.hp * .5
	loser.health.lose(loser.hp, loss)
	loser.hp = loss
	loser.hacked = 5.
	loser.stats.taken += loss
	winner.stats.damage += loss
	winner.stats.hits += 1
	loser.contributors[winner] = loser.arena.elapsed
	loser.model.hurt()
	loser.fx.action_fx.readout.damage_bursts.push(loser,loss)
	loser.fx.burst(loser.position+Vector3.UP, Color("ff3479"), 18)
	if duel.online and winner == attacker:
		attacker.levels[1] = mini(3, attacker.levels[1] + 1)
	cancel()

func cancel():
	if _resolved: return
	_resolved = true
	for cube in cubes: cube.dispose()
	cubes.clear()
	for fighter in [attacker,defender]:
		fighter.service = null
		if fighter.vibe: fighter.model.vibe_typing = false
	if attacker.arena.player in [attacker,defender]: _clear_controls()
	if attacker.vibe and attacker.vibe.p.target: attacker.vibe.p._recall()

func camera(g):
	# Side-on view keeps the two duellists behind their respective panels.
	var center:Vector3 = (attacker.position+defender.position)*.5 + Vector3.UP*1.29
	var span:Vector3 = attacker.flat(defender.position-attacker.position)
	if span.length_squared() < .01: return
	var axis := span.normalized()
	var normal := axis.cross(Vector3.UP)
	var distance := maxf(3.4, span.length()*.685)
	var eye := center + normal*distance + Vector3.UP*(.19*distance+.12*sin(view.age*1.7))
	var hit:Dictionary = g.ray(center,eye)
	if hit: eye = hit.position + hit.normal*.25
	if eye.distance_squared_to(center) < 1.: return
	var mix := smoothstep(0.,.36,view.age)*(1.-smoothstep(.36,DUEL.RESULT_TIME,view.result_age))
	g.player.model.show()
	# Sweep around the fighter while pulling focus to the midpoint. A straight
	# camera cut can cross the player's body on a backward or side-on cast.
	var near:Vector3 = g.cam.position
	var focus:Vector3 = near - g.cam.basis.z * maxf(1.,near.distance_to(g.player.position+Vector3.UP*1.25))
	var start:Vector3 = near-focus
	var finish := eye-center
	var pivot:Vector3 = focus.lerp(center,mix)
	var arc := wrapf(atan2(finish.x,finish.z)-atan2(start.x,start.z),-PI,PI)
	var angle := atan2(start.x,start.z)+arc*mix
	var reach := lerpf(Vector2(start.x,start.z).length(), Vector2(finish.x,finish.z).length(),mix)
	var offset := Vector3(sin(angle)*reach,lerpf(start.y,finish.y,mix),cos(angle)*reach)
	var close:Dictionary = g.ray(pivot,pivot+offset)
	if close and pivot.distance_squared_to(close.position)>.27:
		offset = close.position + close.normal*.22 - pivot
	g.cam.transform = Transform3D(Basis.IDENTITY,pivot+offset).looking_at(pivot)
	g.cam.fov = lerpf(g.cam.fov,54.,mix)
