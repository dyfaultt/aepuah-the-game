extends RefCounted
## Dylan M has a single stable slot per match. Guests blend the host's
## helper positions, never advancing jobs, checking targets or dealing hits.
enum { FLAGS, ACK, ERROR, NOTICE, NOTICE_TIME, SHIELD, ENEMY, HITS, NEXT_HIT,
	CUE, CUE_AGE, ZAP, START, START_Y, START_Z, END, END_Y,
	END_Z, HACK_TARGET, MENU, MENU_LEFT, EFFECT, AGE, TICKS, HEALED, MAIN }
const TYPING:=1
const LAPTOP:=2
const Suit=preload("res://codex_suit.gd")
const CUES:=["","blink","deploy","shield","attack","parry","ult","ko","reboot","flight"]
const ERRORS:=["","Shield already active","Claude unavailable","Codex unavailable",
	"Both agents busy","No visible loot within 90 m","No enemy within 65 m",
	"Try shield, seek, attack or flight","Suit cooling down","Suit unavailable"]
const NOTICES:=["","Shield online","Codex dispatched","Hit absorbed","Terminal unavailable",
	"Prompt interrupted","Path blocked","Waiting for agents","Claude rebooting","Codex rebooting",
	"No lock within 38 m","Land first","Suit active","Missiles depleted"]

var goals:=PackedVector3Array()
var _zap_id:=0
var _from:=Vector3.ZERO
var _to:=Vector3.ZERO

func clear():
	goals.clear()
	_zap_id=0

func zap(source:Vector3,dest:Vector3):
	_zap_id+=1
	_from=source
	_to=dest

static func size(ult:float)->int:
	return MAIN+10+Suit.SNAPSHOT_SIZE+(16 if ult>0. else 0)

static func _id(actor)->int:
	return actor.number if is_instance_valid(actor) else -1

func capture(a,d:PackedFloat32Array):
	var v=a.vibe
	var p=v.p
	var h=v.hacks
	var flags:=LAPTOP if a.model.vibe_smack else 0
	if v.typing:flags|=TYPING
	var match_state=a.arena.lan_match
	var ack:int=match_state.drivers[a.kind].prompt_ack if match_state else -1
	d.append_array(PackedFloat32Array([flags,ack,ERRORS.find(v.error),NOTICES.find(v.notice),
		v.notice_time,v.shield,_id(v._enemy),v._hits,v._next_hit-v._elapsed,
		CUES.find(v.cue),v.cue_age,_zap_id,
		_from.x,_from.y,_from.z,_to.x,_to.y,_to.z,
		_id(h.target),int(h.selecting),h.left,h.effect,h.age,h.ticks,h.healed]))
	for i in 2:
		var at:Vector3=v.pos[i]
		d.append_array(PackedFloat32Array([at.x,at.y,at.z,v.hp[i],v.respawn[i]]))
	if a.ult>0.:
		for i in 4:
			var at:Vector3=p.sub_pos[i]
			d.append_array(PackedFloat32Array([at.x,at.y,at.z,p.sub_hp[i]]))
	v.suit.capture(d)

static func _fighter(a,index:int):
	var roster:Array=a.arena.fighters
	return roster[index] if index>=0 and index<roster.size() else null

static func _vec(d:PackedFloat32Array,i:int)->Vector3:
	return Vector3(d[i],d[i+1],d[i+2])

static func _text(table:Array,index:int)->String:
	return table[index] if index>=0 and index<table.size() else ""

func receive(a,d:PackedFloat32Array,base:int,blink:bool,origin:Vector3):
	var v=a.vibe
	var p=v.p
	if not a.alive:
		if not goals.is_empty():v.reset()
		goals.clear()
		return
	var first:=goals.is_empty()
	if first:goals.resize(6)
	var flags:=int(d[base+FLAGS])
	var local:bool=a==a.arena.player
	var match_state=a.arena.lan_match
	if local and match_state:
		match_state.local.reconcile(v,bool(flags&TYPING),_text(ERRORS,int(d[base+ERROR])),int(d[base+ACK]))
	else:v.typing=bool(flags&TYPING)
	a.model.vibe_smack=bool(flags&LAPTOP)
	v.notice=_text(NOTICES,int(d[base+NOTICE]))
	v.notice_time=d[base+NOTICE_TIME]
	var before:float=v.shield
	v.shield=d[base+SHIELD]
	var chasing:bool=v._enemy!=null
	v._enemy=_fighter(a,int(d[base+ENEMY]))
	v._hits=int(d[base+HITS])
	v._elapsed=0.
	v._next_hit=d[base+NEXT_HIT]
	var night:bool=p._night
	p._night=a.ult>0.
	var offset:=base+MAIN
	for i in (6 if p._night else 2):
		goals[i]=_vec(d,offset)
		var hp:float=d[offset+3]
		var prev:float=v.hp[i] if i<2 else p.sub_hp[i-2]
		if i<2:
			v.hp[i]=hp
			v.respawn[i]=d[offset+4]
			if first or blink or prev<=0.:v.pos[i]=goals[i]
			offset+=5
		else:
			p.sub_hp[i-2]=hp
			if not night or blink or first:p.sub_pos[i-2]=goals[i]
			offset+=4
		if not first and prev>0. and hp<=0.:v.event("ko",goals[i],goals[i])
		elif not first and i<2 and prev<=0. and hp>0.:v.event("reboot",goals[i],goals[i])
	if not p._night:p.sub_hp.fill(0.)
	v.suit.receive(d,offset)
	var h=v.hacks
	h.target=_fighter(a,int(d[base+HACK_TARGET]))
	h.selecting=bool(d[base+MENU])
	h.left=d[base+MENU_LEFT]
	h.effect=int(d[base+EFFECT])
	h.age=d[base+AGE]
	h.ticks=int(d[base+TICKS])
	h.healed=d[base+HEALED]
	if blink:
		v.event("blink",origin,a.position)
		var radius:float=(3.5+.5*a.levels[0])*a.gear.reach()
		for at in [origin,a.position]:a.fx.ring(at,radius,p.AMBER,.39,false,true)
		if local:a.arena.kick=.14
	if not night and p._night:v.event("ult",a.position,a.position)
	if not first and before>.08 and v.shield<=0.:v.event("shield",a.position,a.position)
	if not first and before<=0. and v.shield>0. and p._night:v.event("shield",v.pos[0],a.position+Vector3.UP)
	if not chasing and v._enemy!=null:v.event("attack",v.pos[1],v._enemy.position+Vector3.UP)
	var sequence:=int(d[base+ZAP])
	if not first and sequence>_zap_id:v.event("zap",_vec(d,base+START),_vec(d,base+END))
	_zap_id=sequence
	var cue:=_text(CUES,int(d[base+CUE]))
	var age:float=d[base+CUE_AGE]
	if cue in ["attack","shield","flight"] and age<.25 and (cue!=v.cue or age+.04<v.cue_age):
		var draft:String=v.typed
		v.typed=cue
		v.event("enter",a.position,a.position)
		v.typed=draft
	v.cue=cue
	v.cue_age=age

func render(a,dt:float,blend:float):
	var v=a.vibe
	if goals.is_empty():return
	for i in 2:v.pos[i]=v.pos[i].lerp(goals[i],blend)
	if v.p._night:
		for i in 4:v.p.sub_pos[i]=v.p.sub_pos[i].lerp(goals[i+2],blend)
	v.framing=move_toward(v.framing,1. if v.typing else 0.,dt*5.7)
	v.visuals.update(v,dt)
	v.audio.update(a)
