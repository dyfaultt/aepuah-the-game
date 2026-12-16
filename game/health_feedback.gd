extends RefCounted
## Display state for one fighter. Simulation time keeps the screen and world
## meters in sync through pause, hit-stop, camera changes and repeated hits.
const HOLD:=.49
const DRAIN:=1.31
const RECOVERY:=.83
var damage:=0.
var impacts:=0
var healing:=0.
var hit_age:=DRAIN
var heal_age:=RECOVERY
var _from:=0.
var _to:=0.

func reset():
	damage=0.
	impacts=0
	healing=0.
	hit_age=DRAIN
	heal_age=RECOVERY
	_from=0.
	_to=0.

func lose(before:float,after:float):
	if before<=after:return
	# A second hit freezes whatever is still yellow, then adds the new loss.
	_from=trail(before)
	_to=after
	damage=before-after
	impacts+=1
	hit_age=0.

func gain(actual:float):
	if actual<=0.:return
	# Combine simultaneous ticks from two heals, without turning an entire
	# minute of regeneration into one continually growing number.
	healing=(healing if heal_age<.14 else 0.)+actual
	heal_age=0.

func advance(dt:float):
	if damage>0.:
		hit_age+=dt
		if hit_age>=DRAIN:damage=0.
	if healing>0.:
		heal_age+=dt
		if heal_age>=RECOVERY:healing=0.

func trail(hp:float)->float:
	if damage<=0.:return hp
	return maxf(hp,lerpf(_from,_to,smoothstep(HOLD,DRAIN,hit_age)))

func pulse()->float:
	# Red has priority on simultaneous impact and healing. Light, recurring
	# heals get a shorter green pulse and never interrupt the yellow trail.
	if hit_age<=heal_age and damage>0.:
		return smoothstep(.08,.39,hit_age)-1.
	if healing>0.:
		return 1.-smoothstep(.055,.25 if healing<3. else .43,heal_age)
	return 0.

func alpha(heal:bool)->float:
	return 1.-smoothstep(.56,RECOVERY,heal_age) if heal else 1.-smoothstep(.99,DRAIN,hit_age)

func count(heal:bool)->String:
	return ("+" if heal else "-")+str(maxi(1,roundi(healing if heal else damage)))

func pop(heal:bool)->float:
	return 1.-smoothstep(.012,.18,heal_age if heal else hit_age)
