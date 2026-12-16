extends SceneTree
## Real fighter, targeting, collision and damage regression for both Braeden forms.
## Run --headless --path game --fixed-fps 60 --script ../tools/braeden_test.gd.
const MOVES=preload("res://melee.gd")
class PreviewProbe:
	extends "res://braeden_combat.gd"
	var queries:=0
	func teleport_preview()->Dictionary:
		queries+=1
		return super.teleport_preview()
var game
var p
var target
var second
var wall:StaticBody3D
var errors:Array[String]=[]
var checks:=0

func _initialize():call_deferred("run")

func expect(ok:bool,why:String):
	checks+=1
	if not ok:
		errors.append(why)
		push_error(why)

func near(actual:float,want:float,why:String,tolerance:=.025):
	expect(absf(actual-want)<=tolerance,"%s (%s vs %s)"%[why,actual,want])

func step(n:=1):game.survey_step(n)

func place(actor,at:Vector3):
	actor.clear_move()
	actor.setup(game,actor.number,actor.kind,at)
	actor.next_think=999.
	actor.opening=true
	actor.facing=Vector3.FORWARD if actor==p else Vector3.BACK
	actor.rotation.y=0. if actor==p else PI

func start():
	game.set_mode("game")
	game.elapsed=0.
	game.creature_cd=999.
	game.arrived=true
	game.end_web_hold()
	wall.position=Vector3.UP*250.
	wall.force_update_transform()
	for actor in game.fighters:actor.spawn_delay=999.
	place(p,game.campus.position+Vector3(0.,.05,24.))
	target=game.fighters[4]
	second=game.fighters[5]
	step(6)

func foe(actor,offset:Vector3):
	place(actor,p.position+offset)

func transform(level:=1):
	p.levels[2]=level
	p.charge=100.
	p.cast(2)
	near(p.ult,20.,"ultimate starts at twenty seconds")
	near(p.charge,0.,"ultimate spends its meter")
	step(214)
	expect(p.is_swarm(),"transformation changes combat form")

func normal_clouds():
	start()
	var origin:Vector3=p.position
	p.cast(1)
	near(p.position.distance_to(origin),0.,"placing F does not teleport")
	expect(p.braeden.swap_ready and p.braeden.cloud_left>7.9,"placed cloud offers one recast")
	near(p.cds[1],10.,"placement starts cooldown")
	var cloud:Vector3=p.last_can
	expect(cloud.distance_to(origin)>2.,"cloud is a separate position")
	foe(target,cloud-origin)
	step(24)
	near(target.hp,100.,"inactive cloud is not an invisible damage source")
	p.cast(0)
	for i in 28:
		step(1)
		if target.hp<100.:break
	expect(target.hp<100.,"Q activates the remote cloud")
	expect(target.hit_chain.left<=0.,"cloud ticks do not create hit chains")
	step(23)
	var life:float=p.braeden.cloud_left
	var cooldown:float=p.cds[1]
	p.cast(1)
	step(14)
	expect(p.position.distance_to(cloud)<.25,"F recast reaches the placed cloud")
	expect(p.last_can.distance_to(origin)<.25,"cloud exchanges positions with Braeden")
	expect(not p.braeden.swap_ready and p.braeden.cloud_left<life,"swap consumes recast without resetting lifetime")
	expect(p.cds[1]<cooldown,"swap preserves the original cooldown")
	expect(p.invul<=0.,"normal swap grants no damage immunity")
	var pos:Vector3=p.position
	p.cast(1)
	step(2)
	expect(p.position.distance_to(pos)<.05,"no second swap from one cloud")
	foe(target,Vector3.FORWARD*1.4)
	expect(game.closest(target,4.)==p,"normal swap remains visible to target acquisition")
	var hp:float=p.hp
	p.take(target,12.,0.)
	expect(p.hp<hp,"normal swap does not prevent committed damage")
	step(480)
	expect(p.braeden.cloud_left<=0. and not p.braeden.swap_ready,"cloud and recast expire")

func basic_contact():
	p.stamina=100.
	p.begin_beat(0)
	p.smack()
	p.cancel_chain()

func funk():
	start()
	foe(target,Vector3.FORWARD*1.4)
	target.hp=300.
	for i in 3:
		basic_contact()
		expect(target.braeden.funk_for(p)==i+1,"clean basic builds Funk stack "+str(i+1))
	var hp:float=target.hp
	basic_contact()
	near(hp-target.hp,30.,"basic after three Funk stacks adds eighteen damage")
	expect(target.braeden.funk_for(p)==0,"Funk payoff consumes all stacks without reapplying")
	for i in 3:basic_contact()
	target.guard=true
	target.guard_age=1.
	hp=target.hp
	basic_contact()
	expect(target.hp<hp and target.braeden.funk_for(p)==3,"blocked chip cannot consume a prepared Funk payoff")
	target.guard=false
	target.invul=1.
	basic_contact()
	expect(target.braeden.funk_for(p)==3,"immune target cannot consume Funk")
	target.invul=0.
	step(306)
	expect(target.braeden.funk_for(p)==0,"Funk expires after five seconds without exposure")
	start()
	foe(target,Vector3.FORWARD*2.)
	p.cast(0)
	for i in 28:
		step(1)
		if target.hp<100.:break
	expect(target.braeden.funk_for(p)==1,"first damaging cloud tick applies Funk")
	step(27)
	expect(target.braeden.funk_for(p)==1,"rapid cloud ticks respect one-second stack gate")
	step(54)
	expect(target.braeden.funk_for(p)==2,"sustained exposure earns another Funk stack")
	step(81)
	expect(target.braeden.funk_for(p)==3,"sustained exposure reaches the three-stack cap")
	step(48)
	expect(target.braeden.funk_for(p)==3,"cloud never detonates the prepared basic payoff")
	foe(second,Vector3.RIGHT*1.4)
	expect(second.braeden.funk_for(p)==0,"Funk belongs to the exposed victim")
	p.die(null)
	step(1)
	expect(target.braeden.funk_for(p)==0,"source death removes its following flies from victims")

func transformation():
	start()
	p.charge=99.
	p.cast(2)
	expect(not p.is_swarm() and p.charge==99.,"insufficient ult meter is preserved")
	transform()
	var names:Array=[]
	for i in 4:names.append(p.basic_step(i)[0])
	expect(names==["FLY CLAW","WING SWEEP","BROOD RUSH","DEVOUR"],"four distinct swarm basics replace the normal chain")
	for i in 4:
		p.stamina=100.
		p.begin_beat(i)
		expect(p.move_title==names[i] and p.attack_damage==p.basic_step(i)[5],"live swarm beat "+str(i))
		expect(p.covers(p.position+p.attack_dir*(p.attack_range-.01)),"swarm footprint reaches its displayed far edge "+str(i))
		p.cancel_chain()
	p.impact_pause=0.
	p.stamina=100.
	p.begin_beat(2)
	p.ult=.025
	step(2)
	expect(not p.is_swarm() and p.basic_step(0)[0]=="FLY SWAT","expiry restores normal attacks")
	expect(p.hitting<=0. and p._pending_power<0,"form expiry cannot continue a stale transformed attack")
	start()
	transform()
	var remaining:float=p.ult
	game.set_mode("pause")
	game.survey=false
	game._physics_process(.5)
	game.survey=true
	near(p.ult,remaining,"pause freezes transformation timer")
	game.set_mode("game")
	step(120)
	near(p.ult,remaining-2.,"transformation advances on simulation time",.05)

func spear_hits():
	start()
	transform()
	p.hp=40.
	foe(target,Vector3.FORWARD*4.)
	foe(second,Vector3.FORWARD*8.)
	var miss=game.fighters[6]
	foe(miss,Vector3(2.5,0.,-6.))
	p.cast(0)
	near(target.hp,100.,"spear has a real windup")
	step(45)
	near(target.hp,74.,"spear hits the first target once")
	near(second.hp,74.,"spear pierces the second target once")
	near(miss.hp,100.,"spear misses a rival outside the lane")
	near(p.hp,40.+26.*1.25*.18,"extra pierced targets have quarter healing weight")
	step(30)
	near(second.hp,74.,"expired spear cannot hit again")
	start()
	transform()
	p.hp=40.
	foe(target,Vector3.FORWARD*4.)
	target.hp=5.
	p.cast(0)
	step(32)
	near(p.hp,40.9,"lifesteal credits actual health removed, not overkill")
	start()
	transform()
	p.hp=40.
	foe(target,Vector3.FORWARD*4.)
	target.invul=1.
	p.cast(0)
	step(35)
	near(p.hp,40.,"immune target grants no lifesteal")
	near(target.hp,100.,"immune target takes no spear damage")

func spear_cover_and_cancel():
	start()
	transform()
	foe(target,Vector3.FORWARD*7.)
	wall.position=p.position+Vector3(0.,1.5,-3.)
	wall.force_update_transform()
	p.cast(0)
	step(42)
	near(target.hp,100.,"spear stops at world cover")
	start()
	transform()
	foe(target,Vector3.FORWARD*4.)
	p.cast(0)
	p.interrupt_for_hit()
	step(35)
	near(target.hp,100.,"interrupting the windup cancels spear contact")
	expect(p.braeden.spear_left<=0.,"interrupted spear state clears")

func failed_destinations():
	for swarm_mode in [false,true]:
		start()
		if swarm_mode:transform()
		wall.position=p.position+Vector3(0.,1.5,-.48)
		wall.force_update_transform()
		var before:Vector3=p.position
		var casts:float=p.stats.casts
		p.cast(1)
		step(24)
		expect(p.position.distance_to(before)<.1,"blocked destination cannot teleport "+str(swarm_mode))
		expect(p.cds[1]<=0. and p.stats.casts==casts,"blocked destination spends no cooldown or cast "+str(swarm_mode))
		expect(not p.braeden.swap_ready and p.braeden.shell_left<=0.,"blocked destination creates no orphan cloud or shell "+str(swarm_mode))

func direct_healing():
	start()
	foe(target,Vector3.FORWARD*1.4)
	p.hp=40.
	basic_contact()
	near(p.hp,40.,"normal basics do not grant swarm lifesteal")
	start()
	transform()
	foe(target,Vector3.FORWARD*1.4)
	p.hp=40.
	basic_contact()
	near(p.hp,40.+13.*.18,"swarm basic heals from confirmed direct damage")
	expect(target.braeden.funk_for(p)==0,"swarm basics do not add normal-form Funk")
	p.hp=99.
	basic_contact()
	near(p.hp,100.,"lifesteal never exceeds maximum health")
	start()
	p.cast(1)
	step(24)
	p.cast(0)
	step(24)
	var normal_cd:Array=p.cds.duplicate()
	transform()
	expect(p.cds[0]<=0. and p.cds[1]<=0.,"transformation gives fresh swarm ability cooldowns")
	step(60)
	p.ult=.025
	step(2)
	expect(p.cds[0]>0. and p.cds[0]<normal_cd[0] and p.cds[1]>0. and p.cds[1]<normal_cd[1],"normal cooldowns tick in the background and restore on exit")

func cyclone():
	start()
	transform()
	p.hp=40.
	var origin:Vector3=p.position
	foe(target,Vector3.FORWARD*12.)
	p.cast(1)
	near(p.position.distance_to(origin),0.,"Cyclone Shift telegraphs before teleporting")
	step(35)
	expect(p.position.distance_to(origin)>3. and p.position.distance_to(origin)<=12.4,"Cyclone Shift respects its increased blink range")
	expect(target.hp<100.,"arrival explosion damages nearby enemies")
	near(p.hp,40.+(100.-target.hp)*.18,"arrival explosion heals from its direct damage")
	expect(p.braeden.shell_left>0.,"departure leaves a short lived swarm")
	foe(second,origin-p.position)
	var hp:float=p.hp
	step(32)
	expect(second.hp<100.,"departure swarm damages someone who walks into it")
	near(p.hp,hp,"departure swarm does not lifesteal")
	expect(second.hit_chain.left<=0.,"departure swarm cannot extend a combo")
	step(180)
	expect(p.braeden.shell_left<=0.,"departure swarm retires")
	start()
	transform()
	origin=p.position
	p.cast(1)
	p.interrupt_for_hit()
	step(24)
	expect(p.position.distance_to(origin)<.1 and p.braeden.shell_left<=0.,"interruption cancels a pending teleport and shell")

func defensive_and_reset():
	start()
	transform()
	foe(target,Vector3.FORWARD*1.5)
	p.hp=50.
	p.evade(Vector3.RIGHT)
	expect(p.dodge>0. and p.dodge_duration==.45,"swarm dodge preserves the normal defensive window")
	p.take(target,20.,0.)
	near(p.hp,50.,"swarm dodge avoids a committed hit")
	step(29)
	p.take(target,20.,0.)
	expect(p.hp<50.,"swarm model does not grant immunity after dodge")
	start()
	transform()
	p.hp=40.
	foe(target,Vector3.FORWARD*1.5)
	p.pet_hit(target,10.,0.,p.position)
	near(p.hp,40.,"pet damage never heals the swarm")
	start()
	p.cast(1)
	step(24)
	p.cast(1)
	step(14)
	p.die(null)
	expect(p.braeden.cloud_left<=0. and p.braeden.funk_marks.is_empty(),"death clears cloud and victim marks")
	place(p,game.campus.position+Vector3(0.,.05,24.))
	expect(p.braeden.funk_marks.is_empty() and not p.braeden.swap_ready and p.ult<=0.,"pooled retry has no previous ability state")
	transform()
	p.cast(1)
	step(20)
	p.die(null)
	expect(p.braeden.shell_left<=0. and p.braeden.spear_left<=0.,"death clears swarm effects")
	place(p,game.campus.position+Vector3(0.,.05,24.))
	expect(not p.is_swarm() and p.basic_step(0)[0]=="FLY SWAT","retry restores normal form")

func teleport_previews():
	start()
	p.braeden.prepared=Vector3(7.,3.,9.)
	var remembered:Vector3=p.braeden.prepared
	var casts:float=p.stats.casts
	var timers:Array=p.cds.duplicate()
	var preview:Dictionary=p.braeden.teleport_preview()
	expect(preview.valid and preview.ready and not preview.swap and not preview.swarm,"normal placement preview is available")
	expect(preview.point.is_finite() and p.position.distance_to(preview.point)<=preview.range+.1,"normal preview shows a finite point within range")
	for i in 3:p.braeden.teleport_preview()
	expect(p.braeden.prepared==remembered and p.stats.casts==casts and p.cds==timers and p.braeden.cloud_left==0.,"reading preview does not mutate combat state")
	var previous:Vector3=preview.point
	p.walk=Vector3.RIGHT
	step(12)
	p.walk=Vector3.ZERO
	preview=p.braeden.teleport_preview()
	expect(preview.point.distance_to(previous)>.3,"placement preview follows player movement")
	p.facing=Vector3.FORWARD.rotated(Vector3.UP,.32)
	previous=preview.point
	preview=p.braeden.teleport_preview()
	expect(preview.point.distance_to(previous)>1.,"placement preview follows aim changes")
	p.velocity=Vector3.ZERO
	var origin:Vector3=p.position
	var predicted:Vector3=preview.point
	p.cast(1)
	near(p.last_can.distance_to(predicted),0.,"normal F places the cloud at the exact preview point",.001)
	near(p.position.distance_to(origin),0.,"normal placement preview is not an immediate blink")
	preview=p.braeden.teleport_preview()
	expect(preview.swap and not preview.ready,"new cloud preview advertises the recast lock")
	step(25)
	preview=p.braeden.teleport_preview()
	expect(preview.valid and preview.ready and preview.swap,"recast preview becomes ready despite placement cooldown")
	near(preview.point.distance_to(predicted),0.,"swap preview remains anchored to the existing cloud",.001)
	p.position=predicted+Vector3.RIGHT*(preview.range+2.)
	p.velocity=Vector3.ZERO
	preview=p.braeden.teleport_preview()
	expect(not preview.valid and preview.ready and not str(preview.reason).is_empty(),"out-of-range swap distinguishes geometry from resource readiness")
	near(preview.point.distance_to(predicted),0.,"out-of-range indicator still points at the real cloud",.001)
	var before:Vector3=p.position
	casts=p.stats.casts
	timers=p.cds.duplicate()
	p.cast(1)
	expect(p.position==before and p.stats.casts==casts and p.cds==timers and p.braeden.swap_ready,"invalid swap preview agrees with rejection without spending")
	p.position=origin
	p.velocity=Vector3.ZERO
	preview=p.braeden.teleport_preview()
	p.cast(1)
	near(p.position.distance_to(preview.point),0.,"normal swap arrives at the exact preview point",.001)
	step(24)
	preview=p.braeden.teleport_preview()
	expect(not preview.ready and not preview.swap,"consumed recast shows placement cooldown")

	start()
	transform()
	preview=p.braeden.teleport_preview()
	expect(preview.valid and preview.ready and preview.swarm and not preview.swap,"swarm preview advertises the aimed blink")
	near(float(preview.range),12.,"swarm preview exposes the increased level-one blink range")
	near(float(preview.radius),3.4,"swarm preview exposes arrival explosion radius")
	p.walk=Vector3.LEFT
	step(12)
	p.walk=Vector3.ZERO
	preview=p.braeden.teleport_preview()
	predicted=preview.point
	before=p.position
	p.cast(1)
	near(p.position.distance_to(before),0.,"swarm preview precedes the actual windup")
	p.walk=Vector3.RIGHT
	step(5)
	preview=p.braeden.teleport_preview()
	expect(not preview.ready and str(preview.reason)=="BLINKING","committed blink preview reports its windup")
	near(preview.point.distance_to(predicted),0.,"committed preview stays fixed while the caster moves",.001)
	p.walk=Vector3.ZERO
	for i in 20:
		step(1)
		if p.braeden.shell_left>0.:break
	near(p.flat(p.position-predicted).length(),0.,"swarm arrives at the committed preview point",.025)
	preview=p.braeden.teleport_preview()
	expect(not preview.ready,"blink cooldown cannot be mistaken for readiness")

	for swarm_mode in [false,true]:
		start()
		if swarm_mode:transform()
		wall.position=p.position+Vector3(0.,1.5,-.48)
		wall.force_update_transform()
		preview=p.braeden.teleport_preview()
		expect(not preview.valid and preview.ready and not str(preview.reason).is_empty(),"blocked preview rejects unsafe destination "+str(swarm_mode))
		expect(preview.point.is_finite(),"blocked preview keeps a drawable destination "+str(swarm_mode))
		casts=p.stats.casts
		p.cast(1)
		expect(p.stats.casts==casts and p.cds[1]<=0.,"blocked preview matches rejected F "+str(swarm_mode))
		wall.position=Vector3.UP*250.
		wall.force_update_transform()
		p.cds[1]=3.
		preview=p.braeden.teleport_preview()
		expect(preview.valid and not preview.ready,"clear destination is distinct from cooldown availability "+str(swarm_mode))
		p.cds[1]=0.
		p.guard=true
		preview=p.braeden.teleport_preview()
		expect(preview.valid and not preview.ready,"guarded player sees destination but cannot cast "+str(swarm_mode))

func teleport_levels():
	for swarm_mode in [false,true]:
		for level in range(1,4):
			start()
			p.position=game.campus.position+Vector3(0.,.05,40.)
			p.velocity=Vector3.ZERO
			step(6)
			if swarm_mode:transform()
			p.levels[1]=level
			var expected:float=([12.,15.,18.] if swarm_mode else [18.,21.,24.])[level-1]
			var origin:Vector3=p.position
			var preview:Dictionary=p.braeden.teleport_preview()
			var label:="swarm" if swarm_mode else "normal"
			label+=" level "+str(level)
			expect(preview.valid and preview.ready,"open lane supports longer F range: "+label)
			near(preview.range,expected,"new F maximum range: "+label)
			near(p.flat(preview.point-origin).length(),expected,"preview reaches the new distance: "+label)
			p.cast(1)
			if swarm_mode:step(14)
			var actual:Vector3=p.position if swarm_mode else p.last_can
			near(p.flat(actual-origin).length(),expected,"F actually reaches the new distance: "+label)
			near(p.flat(actual-preview.point).length(),0.,"longer F still agrees with its preview: "+label)

func teleport_display():
	start()
	var readout=game.fx.action_fx.readout
	readout.reset()
	var original=p.braeden
	var probe:=PreviewProbe.new()
	probe.reset(p)
	p.braeden=probe
	for i in 12:readout.advance(game.fx.action_fx,.1)
	expect(not readout.teleport.active and not readout.visible,"idle combat displays no teleport cue")
	expect(probe.queries==0,"idle display performs no teleport destination queries")
	p.braeden=original
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	expect(readout.teleport.active and readout.visible,"pressing F shows the placed cloud marker")
	var origin:Vector3=p.position
	var committed:Vector3=p.last_can
	near(readout.teleport.preview.point.distance_to(committed),0.,"normal F cue marks the actual placed cloud",.001)
	p.position+=Vector3.RIGHT
	p.facing=Vector3.RIGHT
	readout.advance(game.fx.action_fx,.1)
	near(readout.teleport.preview.point.distance_to(committed),0.,"armed marker stays on the placed cloud while the player moves",.001)
	step(90)
	expect(readout.teleport.active and readout.visible,"armed cloud marker persists beyond the short activation pulse")
	expect(readout.teleport.preview.valid and readout.teleport.preview.ready,"armed cloud marker becomes ready after its recast lock")
	p.position=committed+Vector3.RIGHT*(p.power(1,"Target range")+2.)
	readout.advance(game.fx.action_fx,.12)
	expect(readout.teleport.active and not readout.teleport.preview.valid,"walking out of range changes the armed marker to unavailable")
	near(readout.teleport.preview.point.distance_to(committed),0.,"unavailable armed marker remains fixed on the actual cloud",.001)
	var rejected_casts:float=p.stats.casts
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	expect(readout.teleport.active and not readout.teleport.preview.valid and p.stats.casts==rejected_casts,"failed swap keeps the amber marker on its armed cloud without spending")
	p.position=origin
	readout.advance(game.fx.action_fx,.12)
	expect(readout.teleport.preview.valid and readout.teleport.preview.ready,"returning in range restores the armed marker's ready state")
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	expect(readout.teleport.active and readout.teleport.preview.valid and readout.teleport.preview.ready,"accepted swap cue stays green despite the original placement cooldown")
	near(readout.teleport.preview.point.distance_to(p.position),0.,"swap event cue matches its landing point",.001)
	step(80)
	expect(not readout.teleport.active and p.braeden.cloud_left>0.,"used swap hides after its final pulse even while its cloud remains")
	start()
	readout.reset()
	p.cast(1)
	step(80)
	expect(readout.teleport.active,"an unused cloud keeps its marker")
	p.braeden.cloud_left=.02
	step(3)
	expect(not readout.teleport.active,"unused cloud expiry removes the armed marker")

	start()
	readout.reset()
	p.cds[1]=3.
	var casts:float=p.stats.casts
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	expect(not readout.teleport.active,"failed normal placement cannot show a marker without a cloud")
	expect(p.stats.casts==casts,"rejected attempt cue spends no cast")
	readout.advance(game.fx.action_fx,1.2)
	expect(not readout.teleport.active,"rejected attempt cue also expires")
	start()
	readout.reset()
	wall.position=p.position+Vector3(0.,1.5,-.48)
	wall.force_update_transform()
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	expect(not readout.teleport.active,"blocked normal placement leaves no phantom cloud marker")

	start()
	transform()
	readout.reset()
	readout.advance(game.fx.action_fx,0.)
	expect(not readout.teleport.active,"idle swarm form also has no teleport marker")
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	expect(readout.teleport.active and readout.teleport.preview.valid and readout.teleport.preview.ready,"accepted swarm blink cue uses the success color during windup")
	committed=p.braeden.prepared
	p.walk=Vector3.RIGHT
	p.facing=Vector3.LEFT
	step(4)
	near(readout.teleport.preview.point.distance_to(committed),0.,"pending blink cue stays at the committed point while moving",.001)
	p.walk=Vector3.ZERO
	step(16)
	expect(readout.teleport.active,"blink cue survives its short windup and arrival")
	near(readout.teleport.preview.point.distance_to(committed),0.,"arrival does not shift the cue to the next possible blink",.001)
	step(25)
	expect(readout.teleport.active,"blink destination stays visible well after arrival")
	readout.advance(game.fx.action_fx,1.2)
	expect(not readout.teleport.active,"swarm blink cue expires after the event")
	p.cds[1]=3.
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	expect(readout.teleport.active and not readout.teleport.preview.ready,"failed swarm blink still shows a brief unavailable destination cue")
	readout.advance(game.fx.action_fx,1.2)
	expect(not readout.teleport.active,"failed swarm blink cue also expires")

	start()
	readout.reset()
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	game.set_mode("pause")
	readout._process(0.)
	expect(not readout.teleport.active and not readout.visible,"pause hides the live destination cue")
	game.set_mode("game")
	readout.advance(game.fx.action_fx,0.)
	expect(readout.teleport.active,"resume restores the still-armed cloud marker")
	start()
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	p.alive=false
	readout._process(0.)
	expect(not readout.teleport.active,"dead fighters have no teleport cue")
	start()
	p.cast(1)
	readout.advance(game.fx.action_fx,0.)
	readout.reset()
	expect(not readout.teleport.active and readout.teleport.preview.is_empty(),"round readout reset clears the cue and snapshot")
	var other=game.actor_pool[0]
	readout.teleport.advance(other,0.)
	expect(not readout.teleport.active,"other heroes have no Braeden teleport marker")

func cue_nodes(id:String)->Array:
	return game.fx.props.get_children().filter(func(node):return node is AudioStreamPlayer3D and node.stream and node.stream.resource_path.ends_with("/"+id+".wav"))

func audio_lifecycle():
	start()
	game.fx.silenced=false
	game.fx.music.stop()
	transform()
	await process_frame
	await physics_frame
	var loop=p.braeden.wingbeat
	expect(is_instance_valid(loop) and loop.get_parent()==p and loop.playing,"unsilenced transformation attaches a playing spatial wingbeat to its fighter")
	expect(loop.stream is AudioStreamWAV and loop.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and loop.stream.loop_end>0,"wingbeat imports as a loopable waveform")
	expect(cue_nodes("hive_awaken").size()==1,"transformation plays one awaken cue")
	game.set_mode("pause")
	loop._process(0.)
	expect(loop.stream_paused,"pause suspends the wingbeat")
	game.set_mode("game")
	loop._process(0.)
	expect(not loop.stream_paused and loop.playing,"resume continues the existing wingbeat")
	p.cast(0)
	step(20)
	expect(cue_nodes("hive_spear").size()==1,"released spear plays its spatial cue")
	step(30)
	p.cast(1)
	step(20)
	expect(cue_nodes("hive_shift").size()==1,"committed Cyclone Shift plays its spatial cue")
	step(35)
	p.stamina=100.
	p.begin_beat(3)
	step(60)
	expect(cue_nodes("hive_finish").size()==1,"swarm finisher plays its spatial cue")
	p.ult=.01
	step(2)
	expect(not loop.playing,"form expiration stops the wingbeat")
	start()
	transform()
	expect(p.braeden.wingbeat==loop and loop.playing,"a later transformation reuses and restarts its wingbeat node")
	p.die(null)
	expect(not loop.playing,"fighter death stops the wingbeat immediately")
	start()
	transform()
	start()
	expect(not loop.playing,"fighter reset stops the previous form audio")
	p.cast(1)
	step(26)
	p.cast(1)
	expect(cue_nodes("hive_swap").size()==1,"normal cloud swap plays its spatial cue")
	var samples:Array=[]
	var longest:=0.
	for id in ["hive_awaken","hive_spear","hive_shift","hive_finish","hive_swap"]:
		for node in cue_nodes(id):
			samples.append(weakref(node))
			longest=maxf(longest,node.stream.get_length())
			expect(node.playing and node.stream.get_length()>0.,"one-shot audio is loaded and playing: "+id)
	# The Dummy mixer uses wall time even when fixed-fps simulation runs faster.
	var until:=Time.get_ticks_msec()+int((longest+.4)*1000.)
	while Time.get_ticks_msec()<until:await process_frame
	expect(samples.all(func(sample):return sample.get_ref()==null),"completed one-shot cues free their audio nodes")
	game.fx.silenced=true

func run():
	seed(80217)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.autoplay=false
	game.kind=2
	game.start()
	game.stage_survey()
	p=game.player
	wall=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(8.,3.,.3)
	collision.shape=shape
	wall.add_child(collision)
	game.add_child(wall)
	await physics_frame
	if "--cue-only" in OS.get_cmdline_user_args():
		teleport_display()
		print("BRAEDEN CUE CHECKS ",checks," failed ",errors)
		game.queue_free()
		await process_frame
		quit(0 if errors.is_empty() else 1)
		return
	if "--audio-only" in OS.get_cmdline_user_args():
		await audio_lifecycle()
		print("BRAEDEN AUDIO CHECKS ",checks," failed ",errors)
		game.queue_free()
		await process_frame
		quit(0 if errors.is_empty() else 1)
		return
	if "--reticle-only" in OS.get_cmdline_user_args():
		teleport_previews()
		teleport_levels()
		teleport_display()
		print("BRAEDEN TELEPORT CHECKS ",checks," failed ",errors)
		game.queue_free()
		await process_frame
		quit(0 if errors.is_empty() else 1)
		return
	normal_clouds()
	funk()
	transformation()
	await process_frame
	spear_hits()
	spear_cover_and_cancel()
	failed_destinations()
	direct_healing()
	cyclone()
	defensive_and_reset()
	teleport_previews()
	teleport_levels()
	teleport_display()
	print("BRAEDEN CHECKS ",checks," failed ",errors)
	game.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
