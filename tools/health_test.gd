extends SceneTree
## True post-mitigation deltas, simultaneous recovery, decay and pooling.
const Feedback=preload("res://health_feedback.gd")
var checks:=0
var failures:=[]
var game
var bursts

func _initialize():call_deferred("run")

func expect(ok:bool,detail:String):
	checks+=1
	if not ok and detail not in failures:
		failures.append(detail)
		push_error(detail)

func arithmetic(hz:int):
	var state=Feedback.new()
	expect(state.trail(36.)==36. and state.pulse()==0.,"no fake initial loss")
	state.lose(100.,85.)
	expect(state.pulse()<0. and state.trail(85.)==100.,"initial hit")
	for i in hz/3:state.advance(1./hz)
	state.lose(85.,58.)
	expect(state.damage==27. and state.count(false)=="-27" and state.trail(58.)==100.,"single strike, combined yellow trail")
	for i in hz/4:state.advance(1./hz)
	state.gain(1.)
	state.gain(1.)
	expect(state.pulse()>0. and state.healing==2. and state.damage==27.,"mixed healing")
	var prev:=100.
	for i in int(hz*.53):
		state.advance(1./hz)
		var chip=state.trail(60.)
		expect(chip>=60. and chip<=prev,"monotonic drain")
		prev=chip
	expect(prev<100. and prev>60.,"visible drain")
	state.lose(60.,53.)
	expect(state.trail(53.)==prev and state.damage==7.,"hit mid-drain")
	state.gain(47.)
	expect(state.trail(100.)==100.,"heal concealed old loss")
	state.advance(1.6)
	expect(state.damage==0. and state.healing==0. and state.trail(100.)==100.,"settled bars")
	state.lose(100.,94.)
	state.gain(0.)
	expect(state.damage==6. and state.healing==0.,"fresh burst")
	state.reset()
	expect(state.pulse()==0. and state.trail(40.)==40.,"reset")

# The renderer may allocate pool slots in any order. Match the exact
# loss for a specific fighter rather than relying on the next ring index.
func active_for(actor)->Array:
	var current:=[]
	for entry in bursts.pool:
		if entry.age<entry.lifetime and entry.target==actor:current.append(entry)
	return current

func pop(actor,amount:float,words:String):
	for entry in active_for(actor):
		if is_equal_approx(entry.amount,amount):
			expect(entry.text==words,"individual text "+words)
			expect(entry.side in [-1,1],"left or right lane "+words)
			return entry
	expect(false,"missing damage pop "+words)
	return null

func mitigation(p,foe):
	foe.defend(true)
	foe.take(p,25.,0.)
	expect(foe.hp==100. and active_for(foe).is_empty(),"perfect parry gives no damage pop")
	game.survey_step(66)
	foe.take(p,25.,0.)
	expect(is_equal_approx(foe.hp,96.5),"held guard allows only chip")
	pop(foe,3.5,"-3.5")
	foe.defend(false)
	foe.restore(100.)
	game.survey_step(90)

func rapid_hits(p,foe):
	# Same tick, including an identical amount twice. Neither an aggregate
	# nor one slot per value can represent this sequence.
	var hits:=[]
	for amount in [7.,.5,11.,7.]:
		foe.take(p,amount,0.)
		var fresh=null
		for entry in active_for(foe):
			if entry not in hits:fresh=entry
		expect(fresh!=null,"a separate pool entry per hit")
		if not fresh:continue
		var words:String="-0.5" if amount==.5 else "-%d"%int(amount)
		expect(is_equal_approx(fresh.amount,amount) and fresh.text==words,"same-tick loss "+words)
		if not hits.is_empty():expect(fresh.side==-hits.back().side,"alternate each hit")
		for other in hits:
			if other.side==fresh.side:expect(other.lane!=fresh.lane,"same-side numbers fan apart")
		hits.append(fresh)
	expect(active_for(foe).size()==4 and hits.size()==4,"four concurrent numbers")
	expect(foe.hp==74.5 and foe.health.damage==7. and foe.health.trail(foe.hp)==100.,"four losses share a trail only")
	game.survey_step(2)
	expect(active_for(foe).size()==4,"all four numbers survive rendering")
	for entry in hits:expect(entry.age>0.,"simulation advances each number")
	await snap("health-flurry")
	var pool_before:Array=bursts.pool.duplicate()
	var life:=0.
	for entry in hits:life=maxf(life,entry.lifetime)
	bursts.advance(life+.01)
	expect(active_for(foe).is_empty(),"expired pops release their slots")
	# Force a full wrap. The count must stop at capacity and one expiration
	# pass must clear every recycled entry without leaving a phantom count.
	for i in pool_before.size()+2:foe.take(p,.25,0.)
	expect(bursts.pool==pool_before and bursts.active==pool_before.size(),"flurry recycles fixed pool")
	expect(active_for(foe).size()==pool_before.size(),"recycled entries track their owner")
	bursts.advance(life+.01)
	expect(bursts.active==0 and active_for(foe).is_empty(),"full pool expires without stale numbers")
	foe.restore(100.)
	game.survey_step(90)
	foe.take(p,15.,0.)
	game.survey_step(3)
	var reused=pop(foe,15.,"-15")
	expect(reused in pool_before and bursts.pool.size()==pool_before.size(),"new hit reuses existing pool")
	foe.take(p,300.,0.)
	expect(foe.health.damage==85. and not foe.visible,"knockout counts only remaining HP")
	pop(foe,85.,"-85")
	expect(active_for(foe).size()==2,"knockout preserves both final impacts")
	game.survey_step(2)
	expect(active_for(foe).size()==2,"numbers persist after the actor hides")
	await snap("health-knockout")

func snap(key:String):
	if not OS.get_cmdline_user_args().has("--photos"):return
	game.update_hud()
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	var out=ProjectSettings.globalize_path("res://../previews/weight/")
	DirAccess.make_dir_recursive_absolute(out)
	root.get_texture().get_image().save_jpg(out+key+".jpg",.965)

func run():
	for hz in [30,60,120]:arithmetic(hz)
	seed(345123)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	game.fx.silenced=true
	game.fx.music.stop()
	for s in game.fx.pool:s.stop()
	await physics_frame
	game.kind=0
	game.start()
	game.stage_survey()
	var p=game.player
	var foe=game.fighters[1]
	for a in game.fighters:
		if a!=p and a!=foe:a.spawn_delay=60.
	foe.spawn_delay=0.
	foe.position=p.position+Vector3(.85,0.,-3.42)
	foe.facing=Vector3.BACK
	foe.rotation.y=PI
	foe.next_think=60.
	game.pitch=-.126
	game.survey_step(13)
	var marker=foe.backing
	bursts=game.fx.action_fx.readout.damage_bursts
	expect(marker.visible,"close meter visible")
	expect(active_for(foe).is_empty() and not marker.heal.visible,"fresh meter has no impact")
	p.restore(100.)
	expect(p.health.healing==0.,"full hp does not flash")
	p.invul=.3
	p.take(foe,20.,0.)
	expect(p.health.damage==0. and active_for(p).is_empty(),"immunity no flash or number")
	p.invul=0.
	foe.invul=.3
	foe.take(p,18.,0.)
	foe.invul=0.
	foe.gear.trip=.3
	foe.take(p,13.,0.)
	foe.gear.trip=0.
	expect(foe.hp==100. and active_for(foe).is_empty(),"immune hits never generate pops")
	foe.take(p,16.,0.)
	var first=pop(foe,16.,"-16")
	p.take(foe,20.,0.)
	var own_hits:=active_for(p)
	expect(own_hits.size()==1 and is_equal_approx(own_hits[0].amount,100.-p.hp),"own pop reflects the first scaled loss")
	game.survey_step(17)
	foe.take(p,22.,0.)
	var second=pop(foe,22.,"-22")
	var prior:float=p.hp
	p.take(foe,24.,0.)
	game.survey_step(6)
	expect(is_equal_approx(p.health.damage,prior-p.hp),"actual last scaled damage")
	var new_hits:=active_for(p)
	expect(new_hits.size()==2,"own and enemy hits have independent slots")
	if own_hits.size()==1 and new_hits.size()==2:
		new_hits.erase(own_hits[0])
		expect(new_hits.size()==1 and new_hits[0].side==-own_hits[0].side and is_equal_approx(new_hits[0].amount,prior-p.hp),"player lanes alternate per fighter")
	expect(p.health.pulse()<0. and p.health.trail(p.hp)==100.,"current impact")
	expect(foe.hp==62. and foe.health.damage==22. and foe.health.trail(foe.hp)==100.,"individual damage with delayed total")
	expect(active_for(foe).size()==2 and first!=second,"two separate live enemy impacts")
	if first and second:
		expect(first.text=="-16" and second.text=="-22" and first.side==-second.side,"keep independent amounts and lanes")
		expect(first.age>second.age and second.age>0.,"independent damage number ages")
	await snap("health-impact")
	p.restore(15.)
	foe.restore(15.)
	game.survey_step(5)
	expect(p.health.healing==15. and p.health.pulse()>0.,"own recover")
	expect(second in active_for(foe) and marker.heal.visible and marker.heal.text=="+15","enemy recovers under fire")
	await snap("health-mixed")
	game.survey_step(32)
	expect(foe.health.trail(foe.hp)>foe.hp and foe.health.trail(foe.hp)<100.,"delayed chip")
	await snap("health-drain")
	game.survey_step(60)
	foe.restore(100.)
	p.restore(100.)
	game.survey_step(5)
	expect(is_equal_approx(p.health.healing,100.-(100.-44.*.82+15.)),"clamped healing")
	expect(foe.health.healing==23. and active_for(foe).is_empty() and marker.heal.visible,"enemy heal visual")
	await snap("health-gain")
	game.survey_step(80)
	p.fined(11.)
	expect(p.health.damage==11. and p.health.pulse()<0.,"fine visual")
	pop(p,11.,"-11")
	mitigation(p,foe)
	await rapid_hits(p,foe)
	game.start()
	game.stage_survey()
	expect(game.player.health.damage==0. and game.player.health.healing==0.,"retry reset")
	expect(active_for(foe).is_empty(),"retry clears damage pops without waiting for expiry")
	expect(foe.backing==marker and foe.health.damage==0.,"pooled rival feedback reset")
	game.queue_free()
	await process_frame
	await process_frame
	print("HEALTH CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
