extends RefCounted
## Two real fighters on the Memorial Hall walk. No altered hit resolution,
## cooldowns or reach. The controls change one variable and restart the trial.
const TIMINGS:=["QUICK","STANDARD","LONG"]
enum Response { COUNTER, BLOCK, DODGE, STAND }
const RESPONSES:=["COUNTER","BLOCK","DODGE","STAND"]
const RESET_DELAY:=2.3
var response:=Response.COUNTER
var distant:=false
var retry:=0.
var trial:=0
var next_duel:=0
var service_level:=1
var best:=0
var replied:=false
var _damage:=0.
var _answer:=false
var _dodging:=false
# Compare verified chains only. Retain high scores through retries and
# keep separate records for each starting range and defensive response.
var _records:={}
var scores:Array

func begin(g):
	distant=g.kind==0
	_restart(g)

func close(g):
	g.end_web_hold()
	g.echoes.clear()
	g.pickups.clear()
	g.eliminations.clear()

func input(g,k:int,b:int)->bool:
	if k==KEY_C or b==JOY_BUTTON_DPAD_UP:
		g.combo_preset=(g.combo_preset+1)%TIMINGS.size()
	elif k==KEY_B or b==JOY_BUTTON_DPAD_DOWN:
		response=(response+1)%RESPONSES.size() as Response
	elif k==KEY_T or b==JOY_BUTTON_DPAD_RIGHT:
		distant=not distant
	elif k==KEY_K and g.kind==3:
		service_level=service_level%3+1
	elif k!=KEY_P and b!=JOY_BUTTON_X:
		return false
	_restart(g)
	return true

func _restart(g):
	close(g)
	g.fx.reset()
	g.web_aim.reset()
	g.dylan_view.reset()
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.trigger_l=false
	g.trigger_r=false
	g.mouse_attack=false
	g.shift_pressed=false
	g.last_shift=-g.SHIFT_WINDOW_MS-1
	g.banner_time=0.
	g.kick=0.
	g.flash=0.
	g.alive=2
	g.kills=0
	g.radius=1000.
	g.fx.storm(Vector2.ZERO,g.radius)
	var p=g.player
	var t=g.fighters[1]
	# Put the distant partner on the camera's center ray so the first
	# grapple can use the same press/release targeting as a normal round.
	var origin:Vector3=g.lobby.slide(Vector3.UP)+Vector3.UP*.025
	var offset:=Vector3(g.CAMERA_SIDE,0.,-10.) if distant else Vector3(.19,0.,-1.47)
	p.setup(g,0,g.kind,origin)
	p.model.ink()
	if p.vibe:
		p.charge=100.
		p.levels[1]=service_level
		g.place_pickup(origin+Vector3(-4.,0.,-4.),"protein",1)
	t.setup(g,1,(g.kind+1)%4,origin+offset)
	t.next_think=INF
	t.facing=-offset.normalized()
	t.rotation.y=atan2(-t.facing.x,-t.facing.z)
	t.sees_player=true
	if response==Response.BLOCK:
		t.defend(true)
		t.guard_age=1. # Already guarding when the test begins.
	g.yaw=0.
	g.pitch=0. if distant else -.065
	retry=0.
	trial+=1
	best=0
	var condition:=int(response)*2+int(distant)
	if not _records.has(condition):_records[condition]=[0,0,0]
	scores=_records[condition]
	replied=false
	_answer=false
	_dodging=false
	_damage=0.
	g.set_mode("game")
	g.camera_step(0.)
	g.update_hud()

func _respond(p,t):
	var gap:Vector3=t.flat(p.position-t.position)
	if gap.length_squared()>.01:t.facing=gap.normalized()
	match response:
		Response.COUNTER:
			# A late follow-up leaves a gap for a genuine attack. Keep
			# trying until the normal combat controller accepts it.
			if t.stats.taken>_damage:
				_damage=t.stats.taken
				_answer=true
			if _answer and t.ready_to_act() and t.hit_cool<=0.:
				t.strike()
				if t.hitting>0.:
					replied=true
					_answer=false
		Response.BLOCK:
			t.defend(true)
		Response.DODGE:
			# During a grapple evade on approach. Other strikes telegraph
			# immediately. Allow one defensive input per attack sequence.
			var threat:bool=(gap.length_squared()<8. if p.duel.active else p.hitting>0. or p.casting>0.)
			if threat and not _dodging and t.ready_to_act():
				t.evade(t.facing.cross(Vector3.UP))
				_dodging=t.dodge>0.
			if not threat:_dodging=false

func advance(g,dt:float):
	var p=g.player
	var t=g.fighters[1]
	if p.alive and t.alive and not p.service:_respond(p,t)
	if p.alive:p.advance(dt)
	if t.alive:t.advance(dt)
	if t.hit_chain.source==p:
		best=maxi(best,t.hit_chain.hits)
		scores[g.combo_preset]=maxi(scores[g.combo_preset],best)
	# Iggy's decoy lives on the normal event clock. Practice skips campus
	# events, so retire and reuse the decoy here.
	for i in range(g.echoes.size()-1,-1,-1):
		var e=g.echoes[i]
		if g.elapsed>e.until:
			g.fx.release(e.node)
			g.echoes.remove_at(i)
		else:e.node.pose(dt,0.,true,"cast",.6)
	if not p.alive or not t.alive:
		retry+=dt
		if retry>=RESET_DELAY:_restart(g)

func hud(g,d:Dictionary):
	var t=g.fighters[1]
	d.merge({"combo_lab":self,"practice":true,"event":"COMBO LAB","active_site":-1,
		"goal":t.xz(),"distance":roundi(g.player.xz().distance_to(t.xz())),
		"rival_hp":ceili(t.hp),"timing":TIMINGS[g.combo_preset],"window_ms":roundi(t.hit_chain.WINDOW[g.combo_preset]*1000.)})

func draw(h):
	var d:Dictionary=h.data
	var pad:bool=h.pad
	var accent:Color=h.COLORS[d.kind]
	h._bar(24,24,301,40,h.INK)
	h._bar(24,24,13,40,accent,5)
	h._type("COMBO LAB",48,44,22,h.LIGHT,146)
	h._type("TRY %02d"%trial,259,44,17,accent,79,true)
	h._bar(24,67,292,32,h.NAVY,8)
	h._keycap("UP" if pad else "C",53,83,36,h.LEMON)
	h._type(d.timing,86,83,17,h.LIGHT,120)
	h._copy("%d ms"%d.window_ms,257,83,16,h.LEMON,true,84)
	h._bar(24,101,286,32,h.NAVY,8)
	h._keycap("DOWN" if pad else "B",62 if pad else 53,117,54 if pad else 36,h.LIGHT)
	h._type(RESPONSES[response],98 if pad else 86,117,17,h.LIGHT,112)
	if replied:h._type("REPLIED",257,117,15,h.PINK,82,true)
	h._bar(24,135,279,33,h.INK,8)
	h._keycap("RIGHT" if pad else "T",62 if pad else 53,151,54 if pad else 36,h.LIGHT)
	h._type("FAR" if distant else "CLOSE",98 if pad else 86,151,16,h.LIGHT,64)
	h._keycap("X" if pad else "P",196,151,32,accent)
	h._type("RESET",227,151,16,h.LIGHT,65)
	if best or d.stats.damage>0.:
		h._bar(24,171,272,31,Color(h.INK,.91),8)
		h._type("BEST  %d"%best,46,186,17,h.MINT,108)
		h._type("RIVAL  %d HP"%d.rival_hp,218,186,16,h.LIGHT,119,true)
	if scores.count(0)<=1:
		var y:=205 if best or d.stats.damage>0. else 171
		h._bar(24,y,272,48,Color(h.INK,.91),8)
		h._copy("BEST CHAIN BY TIMING",160,y+12,13,h.GHOST,true,235)
		for i in TIMINGS.size():
			var label:String="STD" if i==1 else TIMINGS[i]
			var score:String=str(scores[i]) if scores[i] else "–"
			var color:Color=h.LEMON if d.timing==TIMINGS[i] else h.LIGHT
			h._type(label,59+85*i,y+32,15,color,43,true)
			h._bar(86+85*i,y+22,24,20,color,5)
			h._type(score,98+85*i,y+32,15,h.INK,17,true)
	if d.kind==3 and not pad:
		var row:=171+(34 if best or d.stats.damage>0. else 0)+(51 if scores.count(0)<=1 else 0)
		h._bar(24,row,272,32,h.NAVY,8)
		h._keycap("K",53,row+16,36,h.LEMON)
		h._type("F  LV %d    /    %s"%[service_level,"TYPING" if next_duel==0 else "RALLY"],86,row+16,16,h.LIGHT,190)
	if retry>0.:
		h._type("RESET IN %.1f s"%(RESET_DELAY-retry),720,737,21,h.LIGHT,274,true,5)
	elif d.kind==0 and d.stats.casts==0 and d.stats.hits==0 and d.has("grapple_point"):
		h._bar(434,719,572,42,Color(h.INK,.94))
		h._type("TAP LB    /    RT    /    RB    /    A    /    RT" if pad else "TAP Q    /    ATTACK    /    F    /    SPACE    /    ATTACK",720,740,18,h.LEMON,524,true)
