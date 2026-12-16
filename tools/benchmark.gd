extends SceneTree
## Wall clock render + simulation. One 60 Hz step per drawn frame, no cap.
## Never mix --fixed-fps with this benchmark. Includes the HUD and live effects.
var g
var packed:bool
func _initialize():call_deferred("run")
func run():
	seed(71351)
	packed="--packed" in OS.get_cmdline_user_args()
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.kind=2
	g.start()
	g.stage_survey()
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	print("BENCH target=",root.size," render=",RenderingServer.get_rendering_device()!=null," actors=",g.fighters.size()," scale=",root.scaling_3d_scale," packed=",packed)
	for a in g.fighters:
		var i=a.number
		a.spawn_delay=0.
		if i>=8:
			if packed:
				a.position=g.campus.position+Vector3((i%4-1.5)*1.53,.08,11.-((i-8)/4)*1.65)
			a.next_think=randf()*.21
			continue
		a.position=g.campus.position+(Vector3(0,.08,24) if i==0 else Vector3((i%3-1)*2.2,.08,19-(i/3)*2.8))
		a.facing=Vector3.BACK if i else Vector3.FORWARD
		a.rotation.y=PI if i else 0.
	g.pitch=-.21
	var sample=[]
	var calls=[]
	var tris=[]
	var cpu=[]
	var stamp=0
	var casts=[0,0,0]
	for n in 480:
		var now=Time.get_ticks_usec()
		if n>=120:
			sample.append((now-stamp)*.001)
			calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			tris.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		stamp=now
		for a in g.fighters:
			a.hp=100.
			if a.number>=8:continue
			if n in [12,70,124,184,248,310,372,435]:
				a.stun=0.
				a.charge=100.
				a.stamina=100.
				a.cds=[0.,0.]
				if a.kind<4:
					var slot=2 if n==124 else 1 if n==70 or n==248 else 0
					a.cast(slot)
					if a.casting>0.:casts[slot]+=1
				else:a.strike()
			if a.number>0 and a.number<8 and n%50==0:
				a.position=g.campus.position+Vector3((a.number%3-1)*2.2,.08,19-(a.number/3)*2.8)
				a.shove=Vector3.ZERO
		g.survey_step(1)
		g.update_hud()
		if n>=120:cpu.append((Time.get_ticks_usec()-now)*.001)
		await process_frame
	sample.sort()
	cpu.sort()
	print("BENCH step p95=%.2f p99=%.2f max=%.2f"%[cpu[342],cpu[356],cpu.back()])
	print("BENCH casts Q/F/R=",casts)
	print("BENCH FPS=%.1f ms=%.2f p95=%.2f p99=%.2f step_ms=%.2f draws=%.0f primitives=%.0f nodes=%d"%[
		1000./average(sample),average(sample),sample[342],sample[356],average(cpu),average(calls),average(tris),get_node_count()])
	quit()
func average(s):return s.reduce(func(acc,x):return acc+x,0.)/s.size()
