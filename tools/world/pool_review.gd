extends SceneTree
## Hart Park Plunge, in-game camera and traversal review.
var g
var out:String

func _initialize():call_deferred("run")

func shot(name:String,frame:Transform3D,at:Vector3,look:Vector3,lens:=69.):
	g.cam.position=frame*at
	g.cam.look_at(frame*look)
	g.cam.fov=lens
	g.campus.rooms.focus(g.cam.position,true)
	for i in 4:await process_frame
	RenderingServer.force_draw(false)
	var dest:=out+name+".jpg"
	assert(root.get_texture().get_image().save_jpg(dest,.966)==OK)
	print("SHOT ",dest)

func run():
	seed(714)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.silenced=true
	g.fx.music.stop()
	g.start(true)
	g.hud.hide()
	g.player.model.hide()
	out=ProjectSettings.globalize_path("res://../previews/fixed/pool/")
	DirAccess.make_dir_recursive_absolute(out)

	assert(g.campus.has_node("HartParkWater"))
	var frame:=Transform3D(Basis.IDENTITY,Vector3(45.5,0.,168.5))
	await physics_frame
	await process_frame
	if "walk" in OS.get_cmdline_user_args():
		var paths:=[
			[Vector3(1.93,0.,-19.),Vector3(1.93,0.,13.)],
			[Vector3(-20.3,0.,0.),Vector3(20.3,0.,0.)],
			[Vector3(-1.93,0.,13.),Vector3(-1.93,0.,-19.)],
			[Vector3(20.3,0.,-9.37),Vector3(-20.3,0.,-9.37)]]
		var fails:=0
		for speed in [false,true]:
			for path in paths:
				var p=g.player
				var delta:Vector3=path[1]-path[0]
				p.position=frame*(path[0]+Vector3.UP*.02)
				p.velocity=Vector3.ZERO
				p.facing=delta.normalized()
				var ok:=false
				for step in 850:
					p.walk=delta.normalized()
					p.want_run=speed
					g.tick(1./60.)
					if p.position.distance_to(frame*path[1])<.21:
						ok=true
						break
				print("CROSSING from=",frame*path[0]," to=",frame*path[1]," final=",p.position," sprint=",speed," passed=",ok)
				if not ok:fails+=1
		g.queue_free()
		await process_frame
		quit(fails)
		return
	for dusk in [false,true]:
		g.campus.set_dusk(1. if dusk else 0.)
		g.fx.lighting(1. if dusk else 0.)
		var tag:="dusk" if dusk else "day"
		await shot("wide-"+tag,frame,Vector3(-15.6,6.2,-12.9),Vector3(.5,1.15,.5),62.)
		await shot("water-"+tag,frame,Vector3(-6.,1.76,-8.9),Vector3(0.,1.63,5.),55.)
		await shot("south-"+tag,frame,Vector3(1.05,3.81,-16.23),Vector3(0.,.72,1.),65.)
		await shot("sun-"+tag,frame,Vector3(19.05,4.15,-8.99),Vector3(-.995,.93,2.188),58.)
		await shot("pool-"+tag,frame,Vector3(0.,14.07,-19.12),Vector3(0.,.611,.16),70.)
		await shot("lounge-"+tag,frame,Vector3(-26.11,1.86,-8.172),Vector3(-20.31,1.359,-1.817),67.)
		await shot("arcade-"+tag,frame,Vector3(7.226,1.66,6.44),Vector3(-4.061,1.509,9.95),67.)
	g.queue_free()
	await process_frame
	quit()

