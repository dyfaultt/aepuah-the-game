extends RefCounted
## Owned by the receiver. Independent of the attacker's four animation beats.
## Numbers are in simulation seconds. The bar shows the current response
## window, clipped to the remaining budget for the entire exchange.
const MELEE:=1
const POWER:=2
const FINISH:=3
const WINDOW:=[.36,.53,.72]
const BUDGET:=[1.05,1.60,1.95]
const POWER_BONUS:=.19
const EXTENSION:=.50
const RELEASE:=.30
const END_LAG:=.16
var source
var left:=0.
var span:=0.
var hits:=0
var refreshes:=0
var airborne:=false
var flash:=0.
var budget:=0.
var escape:=0.
var closing:=false
var linked:=false

func clear():
	source=null
	left=0.
	span=0.
	hits=0
	refreshes=0
	airborne=false
	flash=0.
	budget=0.
	escape=0.
	closing=false
	linked=false

func release():
	clear()
	escape=RELEASE

func advance(dt:float):
	if left<=0.:
		escape=maxf(0.,escape-dt)
		return
	flash=maxf(0.,flash-dt)
	budget-=dt
	left-=dt
	if left<=.00001 or not is_instance_valid(source) or not source.active() or source.stun>0. or source.gear.frozen>0.:
		release()

func contact(a,src,kind:int,move_stun:float):
	if escape>0. or closing or src.summon_type!="" or a.summon_type!="":return
	if not src.active() or src.stun>0. or a.gear.frozen>0. or a.twister or a.parry_time>0.:return
	var preset:int=clampi(a.arena.combo_preset,0,2)
	if left>0.:
		# A third fighter can deal damage but can't take over this timer.
		if source!=src:return
		if kind==POWER:
			if refreshes>0:return
			refreshes+=1
			budget+=EXTENSION
			flash=.22
	else:
		source=src
		budget=BUDGET[preset]
		a.interrupt_for_hit()
	hits+=1
	closing=kind==FINISH
	var duration:float=WINDOW[preset]
	if kind==POWER:
		# An opening launcher or Review Bomb uses its own rated stun.
		# Only a confirmed follow-up gets the longer combo refill.
		duration=move_stun if hits==1 and move_stun>0. else maxf(duration+POWER_BONUS,move_stun)
	if closing:duration=END_LAG
	span=minf(budget,duration)
	left=span
	airborne=(not a.is_on_floor() and a.position.y>.004) or a.velocity.y>1.
	if closing:
		linked=false
		return
	if kind!=MELEE or not airborne or src.is_on_floor() or src.position.y<=.004 or src.gear.flight.on:return
	# Preserve momentum on a launcher until an actual air strike connects.
	# No position edits. Normal sweeps still arbitrate roofs and ceilings.
	linked=true
	src.air_carry=.42
	src.velocity.y=clampf(src.velocity.y,-.65,2.1)
	a.velocity.y=src.velocity.y
	a.duel.launched=0.
	a.shove=a.shove.limit_length(1.4)

func follow_air(a,dt:float):
	if not linked:return
	if a.is_on_floor() or source.is_on_floor() or source.dodge>0. or source.landing or source.swing>0. or source.air_carry<=0. or source.position.distance_squared_to(a.position)>36.:
		linked=false
		return
	# Ease the height difference out instead of pinning both feet together.
	var gap:float=source.position.y+.12-a.position.y
	var goal:float=source.velocity.y+clampf(gap*8.,-5.,5.)
	a.velocity.y=move_toward(a.velocity.y,goal,dt*56.)
