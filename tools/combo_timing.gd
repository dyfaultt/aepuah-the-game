extends SceneTree
## Repeatable timing trials, with normal input routing and a counter on
## the first legal tick. Times from the first damaging hit, in seconds.
var g
var p
var t
var lab
var rate:=60
var errors:=[]
var checks:=0
var rows:=0

func _initialize():call_deferred("run")

func check(value:bool,msg:String):
	checks+=1
	if not value:
		errors.append(msg)
		push_error(msg)

func send(e):
	g.survey=false
	g._input(e)
	g.survey=true

func key(k:int,down:=true):
	var e:=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=down
	send(e)

func click(down:=true):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	send(e)

func step():
	var dt:=1./rate
	g.local_clock+=dt
	g.drive(dt)
	g.tick(dt)
	g.fx._physics_process(dt)
	g.fx.action_fx._physics_process(dt)
	g.fx.afterimages._physics_process(dt)

func trial(preset:int,style:String,delay:=0,dodge:=false):
	check(Engine.is_in_physics_frame() and absf(g.get_physics_process_delta_time()-1./rate)<.00001,"physics delta "+str(rate))
	g.combo_preset=preset
	lab.distant=style=="grapple"
	lab.response=lab.Response.STAND if dodge else lab.Response.COUNTER
	key(KEY_P)
	for i in ceili(rate*.2):step()
	if lab.distant:
		key(KEY_Q)
		step()
		key(KEY_Q,false)
		check(p.duel.active,"target acquired")
		for i in rate:
			if p.position.distance_to(t.position)<4.:break
			step()
	click()
	if style=="tap":click(false)
	var first:=-1
	var reply:=-1
	var hits:=0
	var max_chain:=0
	var resets:=0
	var air:=0
	var prev:=-1
	var gaps:PackedStringArray=[]
	var took_off:=false
	var launched:=-1
	var f_press:=false
	var c_height:=0.
	var gap:=0.
	var free:=-1
	for i in ceili(rate*3.3):
		if style=="grapple":
			# Confirm the jab, then weave F. Explicit jump after launch.
			if first>=0 and not f_press and i-first>=roundi(delay*.001*rate):
				key(KEY_F)
				key(KEY_F,false)
				f_press=true
			if launched>=0 and not took_off:
				key(KEY_SPACE)
				key(KEY_SPACE,false)
				took_off=true
		step()
		if not t.alive or not p.alive:break
		if t.duel.launched>0. and launched<0:launched=i
		if t.stats.taken>0. and t.hit_chain.left<=0. and free<0:
			free=i
			if dodge:
				t.request_dash(Vector3.RIGHT)
				check(t.dodge>0. and t.air_dash,"first free frame accepts an air dodge at %d Hz"%rate)
		if t.hit_chain.left>0.:
			max_chain=maxi(t.hit_chain.hits,max_chain)
			resets=maxi(t.hit_chain.refreshes,resets)
			if t.hit_chain.linked and t.position.y>.4 and p.position.y>.4:
				gap=maxf(gap,absf(t.position.y-p.position.y))
		if p.stats.hits>hits:
			if first<0:first=i
			if prev!=-1:gaps.append(str(roundi((i-prev)*1000./rate)))
			prev=i
			hits=p.stats.hits
			if p.position.y>.4 and t.position.y>.4:
				air+=1
				c_height=maxf(c_height,p.position.y)
		if lab.replied and reply<0:reply=i
		if t.stats.hits>0:break
	click(false)
	var lock:float=(free-first)/float(rate) if free!=-1 else -1.
	var value:float=(reply-first)/float(rate) if reply!=-1 else -1.
	if dodge:
		check(max_chain==4 and hits==4 and is_equal_approx(p.stats.damage,71.),"air dodge escapes the fifth hit at %d Hz"%rate)
		print("DODGE hz=",rate," hits=",hits," damage=",p.stats.damage," free_s=",lock)
		return
	print("TRIAL %d,%d,%s,%s,%d,%d,%d,%d,%d,%.3f,%.3f,%.2f,%.2f,%.1f,%s"%[rate,p.kind,lab.TIMINGS[preset],style,delay,hits,max_chain,resets,air,lock,value,gap,c_height,p.stats.damage,"/".join(gaps)])
	rows+=1
	check(hits>0,"contact on "+style)
	check(resets<=1,"one extension")
	if style=="tap":
		check(free>=first and value>=0.,"counter after tap")
		if preset==1:check(max_chain==2,"standard links both basic attacks")
	if style=="grapple" and preset==1 and delay==0:
		check(launched>=0 and resets==1,"grapple jab uppercut at %d Hz"%rate)
		check(air>=2 and max_chain>=4,"two follow-up hits in air at %d Hz"%rate)
		check(gap<2.15,"air height difference within attack range")
	if style=="hold" and preset==1:check(max_chain>=3,"standard links at least three ground hits %d"%p.kind)

func run():
	seed(31337)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.fx.set_physics_process(false)
	g.fx.action_fx.set_physics_process(false)
	g.fx.afterimages.set_physics_process(false)
	print("TRIAL hz,hero,mode,trial,delay_ms,contacts,longest,refills,air_hits,first_free_s,counter_s,max_air_gap_m,contact_altitude_m,damage,gaps_ms")
	for fighter in 4:
		g.kind=fighter
		g.start(false,false,true)
		lab=g.combo_practice
		p=g.player
		t=g.fighters[1]
		for hz in ([60,30,120] if fighter==0 else [60]):
			rate=hz
			Engine.physics_ticks_per_second=rate
			await process_frame
			await physics_frame
			for preset in 3:
				if rate==60:
					trial(preset,"tap")
					trial(preset,"hold")
				if fighter==0:
					for delay in ([0,120,250,400] if rate==60 else [0]):
						trial(preset,"grapple",delay)
					if preset==1:trial(preset,"grapple",0,true)
				await physics_frame
			Engine.physics_ticks_per_second=60
	print("TIMING CHECKS ",checks," trials=",rows," failed ",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
