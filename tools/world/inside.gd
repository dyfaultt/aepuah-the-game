extends SceneTree
## Release profiling. Uncapped solo first-person mode, one g.tick per render.
## Seed and viewpoint IDs are shared with the photo atlas.
const VIEWS=[
	["memorial","Orchestra"],["library","Rotunda"],["home00","parlor"],
	["bibber","reading"],["garage","railway"],["cambridge","decks"],
	["villa","sale"],["hell","hearth"],["grand","Expired kitchen"],
	["court","Potters room"],["dodge","lobby"],["dodge","Folino"],
	["market","storefront"],["market","coolers"],["park","basket"],
	["depot","coffee"],["soda","Cherry booths"],["antiques","Clock booth"]]
const COUNT=180
func _initialize():call_deferred("run")
func run():
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	seed(345123)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start(true)
	g.fx.music.stop()
	g.fx.silenced=true
	g.hud.hide()
	var p=g.player
	await physics_frame
	print("INSIDE ",g.campus.layout_id," ",root.size," samples=",COUNT)
	for view in VIEWS:
		var site=g.campus.rooms.sites[view[0]]
		var way=site.rooms.filter(func(q):return q.name==view[1])
		if way.size()!=1:
			print("MISSING ",view)
			quit(1)
			return
		var point=way[0]
		p.position=site.frame*point.at+Vector3.UP*.03
		p.velocity=Vector3.ZERO
		var aim:Vector3=site.frame*point.look-p.position-Vector3.UP*1.59
		var heading:=atan2(-aim.x,-aim.z)
		g.pitch=asin(aim.normalized().y)
		var sample:=[]
		var draw:=0.
		var start:=0
		for i in range(-60,COUNT):
			g.yaw=heading+.58*sin(i*TAU/COUNT)
			g.tick(1./60.)
			await process_frame
			var now:=Time.get_ticks_usec()
			if i>=0:
				sample.append((now-start)/1000.)
				draw+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			start=now
		sample.sort()
		var mean:float=sample.reduce(func(a,b):return a+b,0.)/COUNT
		print("ROOM %s / %s fps=%.1f mean=%.2f p95=%.2f p99=%.2f draws=%d delta=%.2f"%[view[0],view[1],1000./mean,mean,sample[int(.95*COUNT)],sample[int(.99*COUNT)],roundi(draw/COUNT),p.position.distance_to(site.frame*point.at)])
	print("COMPLETE ",VIEWS.size())
	g.queue_free()
	await process_frame
	quit()
