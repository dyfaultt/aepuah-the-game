extends SceneTree
## Use the live characters, lighting, effects and gameplay camera. Arrange a
## repeatable encounter for art checks without changing a normal round.
var g
var label
var path
func _initialize():call_deferred("shoot")
func snap(name):
	for j in 7:await process_frame
	await RenderingServer.frame_post_draw
	var out=path+label+"-"+name+".jpg"
	root.get_texture().get_image().save_jpg(out,.976)
	print("REVIEW ",out)
func shoot():
	var args=OS.get_cmdline_user_args()
	label="review" if args.is_empty() else args[0]
	path=ProjectSettings.globalize_path("res://../previews/art-direction/")
	DirAccess.make_dir_recursive_absolute(path)
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	var film:bool="motion" in args
	if not film:
		g.fx.silenced=true
		g.fx.music.stop()
	g.kind=0
	g.start()
	g.stage_survey()
	var offset=g.campus.position
	var p=g.player
	g.pitch=.002
	g.yaw=.18
	if film:
		await chase(offset,p)
		await lineup(offset,true)
		g.queue_free()
		await process_frame
		quit()
		return
	var z=25.35
	p.position=offset+Vector3(.981,.063,z)
	p.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	p.rotation.y=g.yaw-.113
	p.hp=92.
	p.stamina=81.
	p.model.weight=1.
	p.model.phase=2.
	# Catch the lamp along the left edge of the walk using the live reticle.
	g.camera_step(0.)
	p.cast(0)
	g.survey_step(9)
	assert(p.swing>0. and p.web.caught,"Mall still needs a live attachment")
	for a in g.fighters:
		if a==p:continue
		if a.kind not in [1,2]:
			a.hide()
			continue
		a.position=offset+Vector3(.123,.071,z-6.62) if a.kind==1 else offset+Vector3(2.973,.018,z-7.53)
		a.rotation.y=.14 if a.kind==1 else -.1
		a.model.set_distance(0.)
		a.model.weight=1.
		a.model.phase=.217 if a.kind==1 else 3.38
		a.model.pose(0.,8.8,true,"run",0.)
		a.backing.hide()
	for box in g.pickups:
		if box.at.distance_to(p.position)<26.:box.node.hide()
	var at=offset+Vector3(4.857,.064,19.96)
	var loot=g.drop(at,true,"bid")
	loot.node.rotation.y=-.86
	g.fx.opened(loot.node)
	g.fx.reveal(loot.node,2,"bid")
	for j in 22:g.fx._physics_process(1./60.)
	g.camera_step(0.)
	g.radius=180.
	g.zone=g.map_pos(g.cam.position)+Vector2(-159.458,-75.74)
	g.fx.storm(g.zone,g.radius)
	g.time=84.
	g.alive=7
	g.update_hud()
	await snap("mall")
	g.hud.hide()
	g.fx.wall.hide()
	g.fx.sheets.hide()
	g.fx.red_haze.hide()
	p.hide()
	g.fx.props.hide()
	for a in g.fighters:a.hide()
	g.tour.select(g.cam,6,0)
	await snap("hall")
	await lineup(offset,false)
	g.queue_free()
	await process_frame
	quit()

func lineup(offset,film):
	g.menu()
	g.hud.hide()
	var group=[]
	for i in 4:
		var actor=g.actor_pool[i]
		actor.position=offset+Vector3((i-1.5)*1.24,.056,23.97)
		actor.rotation.y=PI+[-.09,-.07,.18,-.21][i]
		actor.show()
		actor.backing.hide()
		actor.model.position=Vector3.ZERO
		actor.model.setup(i)
		actor.model.ink()
		actor.model.pose(0.,0.,true,"show",0.)
		group.append(actor)
	g.preview.hide()
	g.cam.position=offset+Vector3(0,1.15,29.19)
	g.cam.look_at(offset+Vector3(0,1.05,23.97))
	g.cam.fov=33.
	if film:
		for f in 125:
			var t:=smoothstep(0.,124.,f)
			g.cam.position=offset+Vector3(lerpf(-.48,.21,t),lerpf(1.31,.97,t),lerpf(29.79,28.88,t))
			g.cam.look_at(offset+Vector3(0,1.053,23.97))
			for a in group:a.model.pose(1./30.,0.,true,"show",0.)
			g.fx._physics_process(1./30.)
			await process_frame
		return
	await snap("cast")
	for a in group:a.rotation.y=0.
	await snap("back")

# Run the physics controller at half speed in the movie, including its actual
# anchor selection, camera response, jumps and landing. Survey mode supplies
# the same movement inputs every time and parks the remaining opponents.
func chase(offset,p):
	g.yaw=.171
	g.pitch=-.022
	p.position=offset+Vector3(.71,.07,30.94)
	for a in g.fighters:
		if a.kind>2:continue
		if a.kind==1:a.position=offset+Vector3(-.66,.07,23.5)
		if a.kind==2:a.position=offset+Vector3(2.59,.07,22.5)
		a.walk=Vector3.FORWARD
		a.facing=a.walk
		a.rotation.y=0.
		a.want_run=true
	for box in g.pickups:
		if box.at.distance_to(p.position)<26.:box.node.hide()
	var loot=g.drop(offset+Vector3(4.61,.08,20.17),true,"bid")
	loot.node.rotation.y=-.82
	g.fx.opened(loot.node)
	g.fx.reveal(loot.node,2,"bid")
	g.camera_step(0.)
	for f in 212:
		var aim:=smoothstep(20.,44.,f)*(1.-smoothstep(54.,85.,f))
		g.yaw=.166-.14*smoothstep(20.,123.,f)+.12*aim
		g.pitch=-.012-.194*smoothstep(58.,112.,f)+.12*smoothstep(135.,208.,f)+.13*aim
		await physics_frame
		if f==47:p.cast(0)
		# Release early and steer back onto the path, clear of the lamps.
		if f==69:
			assert(p.swing>0. and p.web.caught,"Chase needs a live attachment")
			p.release_web()
			p.walk=Vector3(.12,0,-1).normalized()
		if f==151:p.walk=Vector3.FORWARD
		g.survey_step(1)
		g.update_hud()
		if f in [33,54,87,177]:
			print("ACTION ",f," ",p.model.prior," ",p.position-offset)
		await process_frame
