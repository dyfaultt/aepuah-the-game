extends RefCounted
## The gear belongs to the current fighter for one match. Timers only run
## with the simulation, including during hit-stop but never on the pause menu.
const LOOT=preload("res://loot.gd")
var fighter
var active:=""
var passives:={}
var pet:=""
var buddy
var flight
var heals:Dictionary[String,int]={}
var selected_heal:=""
var joints:Array[float]=[]
const JOINT_DURATION:=60.
const JOINT_INTERVAL:=.5
var spores
var police_cd:=0.
var frozen:=0.:
	set(value):
		if frozen<=0. and value>0.:
			fighter.cancel_chain()
			fighter.guard=false
			fighter.casting=0.
			fighter.dodge=0.
			if fighter.swing>0.:fighter.release_web()
			if not ice:make_cube()
			ice.show()
		if frozen>0. and value<=0. and ice:
			ice.hide()
			fighter.fx.burst(fighter.position+Vector3.UP,Color("8affff"),12)
		frozen=value
var ice
var cheese:=0.
var trip:=0.
var nightmare:=0.
var double_hit:=false
var stats:=1.

func setup(actor):
	fighter=actor
	spores=preload("res://trip_effect.gd").bind(actor)
	flight=preload("res://flight.gd").new()
	flight.setup(actor)

func clear_pet():
	if is_instance_valid(buddy):
		buddy.hide()
		buddy.queue_free()
	buddy=null
	pet=""

func close():
	if is_instance_valid(spores):spores.clear()
	clear_pet()
	if flight:flight.reset()
	if ice:
		ice.hide()
		ice.queue_free()
		ice=null

func make_cube():
	ice=fighter.fx.box(fighter,Vector3.UP*1.12,Vector3(1.66,2.24,1.66),Color("60deffa6"),.35)
	var rim=Color("a4fbff")
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			fighter.fx.box(ice,Vector3(.82*x,0.,.82*z),Vector3(.044,2.24,.044),rim,1.)
			fighter.fx.box(ice,Vector3(0.,1.1*x,.82*z),Vector3(1.68,.045,.045),rim,1.)
			fighter.fx.box(ice,Vector3(.82*z,1.1*x,0.),Vector3(.045,.045,1.68),rim,1.)

func old_item(id:String)->String:
	if id in LOOT.ACTIVE:return active
	if id in LOOT.PETS:return pet
	return id if passives.has(id) else ""

func wants(id:String,rank:int,bot:bool)->bool:
	if id in LOOT.CHAPTER:return fighter.kind<4 and fighter.levels.min()<3
	if id in LOOT.HEALS:
		# Bots leave medicine for later until wounded, then take one stack at a time.
		if bot and (fighter.hp>max_hp()*.75 or not heals.is_empty()):return false
		return heal_room(id)>0
	var old=old_item(id)
	if old==id:return false
	return not bot or old=="" or LOOT.rank(old)<rank

func equip(id:String):
	if id in LOOT.ACTIVE:
		if active in LOOT.CAPES:flight.reset()
		active=id
	elif id in LOOT.PETS:
		clear_pet()
		pet=id
		buddy=preload("res://companion.gd").new()
		fighter.arena.stage.add_child(buddy)
		buddy.setup(fighter,id)
	else:
		passives[id]=true
		if id=="stick" and fighter.kind==2:fighter.refresh_cloud()

func use_active():
	if frozen>0. or not fighter.active():return
	if active in LOOT.CAPES:
		flight.toggle()
	elif active=="drive" and police_cd<=0. and fighter.ready_to_act():
		var arena=fighter.arena
		var mark=arena.summons.target(fighter)
		if mark and arena.summons.police(fighter,mark):
			police_cd=120.
			if fighter.human:arena.announce("TWO COPS DISPATCHED")
		elif fighter.human:arena.announce("AIM AT A RIVAL",.85)

func heal_room(id:String)->int:
	return LOOT.LIMITS.get(id,0)-heals.get(id,0)

func store_heal(id:String,quantity:=1)->int:
	var amount:=mini(quantity,heal_room(id))
	if amount<=0:return 0
	heals[id]=heals.get(id,0)+amount
	selected_heal=id
	return amount

func cycle_heal():
	var start:=LOOT.HEALS.find(selected_heal)
	for i in LOOT.HEALS.size():
		var id:String=LOOT.HEALS[(start+1+i)%LOOT.HEALS.size()]
		if heals.has(id):
			selected_heal=id
			return
	selected_heal=""

func use_heal():
	if selected_heal=="" or not fighter.ready_to_act():return
	var id:=selected_heal
	var message:=""
	match id:
		"shrooms":
			if trip>0. or nightmare>0.:return
			trip=5.
			spores.begin()
			fighter.restore(max_hp())
			message="SHROOMS!   5s IMMUNITY"
		"joint":
			if joints.size()>=LOOT.LIMITS.joint:
				if fighter.human:fighter.arena.announce("BOTH JOINTS ACTIVE",.8)
				else:cycle_heal()
				return
			joints.append(0.)
			message="REGEN +%d HP/s"%(joints.size()*2)
		"pupperonies","protein":
			if fighter.hp>=max_hp():
				if fighter.human:fighter.arena.announce("FULL HEALTH",.8)
				return
			fighter.restore(15. if id=="pupperonies" else max_hp())
		_:return
	heals[id]-=1
	if heals[id]==0:
		heals.erase(id)
		cycle_heal()
	fighter.fx.burst(fighter.position+Vector3.UP,Color("63ffc7"),20 if id=="shrooms" else 10)
	if fighter.human:
		if message!="":fighter.arena.announce(message)
		fighter.fx.audio("loot",0,1.35)

# Each use has an independent half-second clock. Time at full HP consumes
# ticks normally and a long frame can cross multiple tick boundaries.
func _regenerate(dt:float):
	var amount:=0
	for i in range(joints.size()-1,-1,-1):
		var elapsed:=joints[i]
		var after:=minf(JOINT_DURATION,elapsed+dt)
		amount+=floori((after+.000001)/JOINT_INTERVAL)-floori((elapsed+.000001)/JOINT_INTERVAL)
		if after>=JOINT_DURATION-.000001:joints.remove_at(i)
		else:joints[i]=after
	if amount>0 and fighter.hp<100.:
		fighter.restore(minf(amount,100.-fighter.hp))

func resolve_trip(roll:float):
	trip=0.
	var arena=fighter.arena
	if roll<.10:
		nightmare=10.
		double_hit=true
		arena.summons.shadow(fighter)
		if fighter.human:
			arena.announce("BAD TRIP!   FACE YOURSELF",2.)
			fighter.fx.audio("roar",-2,.78)
	elif roll<.20:
		var bonus=.10
		stats+=bonus
		fighter.restore(bonus*100.)
		fighter.stamina+=bonus*100.
		if fighter.human:
			arena.announce("GOOD TRIP!   +%s%% STATS"%str(bonus*100.),2.)
			fighter.fx.audio("power",-3,1.42)

	spores.resolve(roll)

func reach()->float:return 1.30 if passives.has("stick") else 1.
func max_hp()->float:return 100.*stats
func jersey()->float:
	if not passives.has("jersey"):return 0.
	return .3*clampf(1.-fighter.hp/max_hp(),0.,1.)

func hit(target)->float:
	# Only confirmed, damaging hits use up a bad trip's double damage.
	if passives.has("pizza") and randf()<.10:target.gear.cheese=LOOT.CHEESE_DURATION
	var scale=stats*(1.+jersey())
	if double_hit:
		double_hit=false
		scale*=2.
	return scale

func advance(dt:float):
	if not joints.is_empty():_regenerate(dt)
	if police_cd>0.:police_cd=maxf(0.,police_cd-dt)
	if cheese>0.:cheese=maxf(0.,cheese-dt)
	if frozen>0.:frozen=maxf(0.,frozen-dt)
	if nightmare>0.:
		nightmare=maxf(0.,nightmare-dt)
		if nightmare<=0.:double_hit=false
	if trip>0.:
		trip=maxf(0.,trip-dt)
		if trip<=.00001:resolve_trip(randf())
	if spores.visible:spores.step(dt,trip,nightmare)
	if active in LOOT.CAPES:flight.advance(dt)
	if buddy:buddy.advance(dt)
