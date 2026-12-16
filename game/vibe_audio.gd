extends RefCounted
## Short, local cues use the game's existing effects pool and mute control.
## See tools/vibe_sound.py for the source layers and impact timings.
const EXTRA = ["open", "shield", "scan", "swap", "link", "quit", "zap", "deploy", "complete"]
var _last := {}
var _night := false

func _init(fx):
	for cue in EXTRA:
		var id := "vc_" + String(cue)
		var path := "res://sound/" + id + ".wav"
		if not fx.sounds.has(id) and ResourceLoader.exists(path):
			fx.sounds[id] = load(path)

func reset():
	_last.clear()
	_night = false

func update(a):
	if _night and a.ult <= 0.:
		_night = false
		if a.active() and a.human and not a.arena.autoplay:
			a.fx.audio("vc_complete", -6.)

func hit(a):
	# Both ends of a teleport can connect in one tick. Identical samples
	# would sum in phase and clip before the teleport cue reaches its peak.
	if _last.get("hit") == a.arena.elapsed: return
	_last["hit"] = a.arena.elapsed
	a.fx.audio("hit", -5.)

func play(v, label: String):
	var a = v.a
	if not a.human or a.arena.autoplay: return
	# A single blow can KO four agents together. Coalesce simultaneous
	# events before they take voices away from the UI and other fighters.
	if label in ["zap", "reboot", "ko", "shield"]:
		var now: float = a.arena.elapsed
		if now - _last.get(label, -1.) < .12: return
		_last[label] = now
	var fx = a.fx
	match label:
		"open": fx.audio("vc_open", -5.)
		"type": fx.audio("vc_key", -7., .92 + .065 * (v.typed.length() % 4))
		"enter":
			match v.typed:
				"seek": fx.audio("vc_scan", -5.)
				"shield": fx.audio("vc_shield", -5.)
				_: fx.audio("vc_accept", -6.)
		"attack": fx.audio("vc_zap", -9., .78)
		"shield": fx.audio("vc_shield", -10., 1. if v.shield > 0. else .73)
		"deploy": fx.audio("vc_deploy", -10.)
		"blink": fx.audio("vc_blink", -3.)
		"swap": fx.audio("vc_swap", -3.)
		"attach": fx.audio("vc_link", -5.)
		"quit": fx.audio("vc_quit", -4.)
		"ko": fx.audio("vc_glitch", -6., .83)
		"reboot": fx.audio("vc_accept", -6., 1.15)
		"ult":
			_night = true
			fx.audio("vc_boot", -4.)
		"zap": fx.audio("vc_zap", -12.)
