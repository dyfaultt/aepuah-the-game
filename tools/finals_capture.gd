extends SceneTree
## Find a real podium for the highlights reel. The player uses the standard
## patrol AI, rotating around the perimeter to avoid early fights.
func _initialize():call_deferred("run")
func run():
	seed(71117)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.fx.music.stop()
	await physics_frame
	for hero in [2,2,3,2,3,2]:
		g.kind=hero
		g.start()
		g.finish_intro()
		var p=g.player
		while g.mode in ["game","upgrade"] and g.elapsed<340.:
			await physics_frame
			if g.mode=="upgrade":g.choose(0 if p.levels[0]<3 else 2 if p.levels[2]<3 else 1)
			var near=g.closest(p,14.)
			if p.gear.selected_heal!="" and p.hp<61.:p.gear.use_heal()
			if near and near.position.distance_to(p.position)<7.:
				if p.charge>=100.:p.cast(2)
				if p.aura<=0. and p.cds[0]<=0.:p.cast(0)
			if g.alive>3 and g.radius>18.:
				var item=g.nearby(p)
				if item:g.collect(p,item)

				if g.frame_index%12==0:
					var point=(g.zone+Vector2.UP.rotated(.008*g.elapsed+float(hero))*g.radius*.68).clamp(Vector2(-122,-122),Vector2(122,122))
					var nearest=44.
					for pad in g.med_pads:
						if pad.used or p.gear.selected_heal!="":continue
						var dist=pad.at.distance_to(p.position)
						if dist<nearest and g.map_pos(pad.at).distance_to(g.zone)<g.radius-12.:
							nearest=dist
							point=g.map_pos(pad.at)
					if near:
						var away=near.xz().direction_to(p.xz())
						point=g.zone+(p.xz()+away.rotated(.50)*14.-g.zone).limit_length(g.radius*.9)
						if near.position.distance_to(p.position)<3. and p.stamina>36.:
							p.evade(g.ground(away))
					g.paths_left=1
					g.steer(p,g.ground(g.free_cell(point)),99.,false,g.auto_outside(p) or near!=null)
			else:g.think(p,1./60.)
			g.yaw=atan2(-p.facing.x,-p.facing.z)
			g.tick(1./60.)
		if not g.won and g.alive!=1:continue
		var record=[]
		for row in g.finalists():
			var line=row.duplicate()
			line.erase("actor")
			record.append(line)
		print("FINALISTS ",JSON.stringify(record))
		if g.won:break
	g.queue_free()
	await process_frame
	quit()
