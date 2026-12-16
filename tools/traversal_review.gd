extends SceneTree
## A real parked car and its garage. Only the review camera and movement
## inputs are scripted. Pass "probe" to run the route without rendering.
var g
var p
var car:Transform3D
var probe:bool
var last_state:=""

func _initialize():call_deferred("capture")

func find_drive():
	var best:=1e6
	for part in g.campus.solids.get_children():
		if part.shape!=g.campus.car_shapes[0]:continue
		var lot:Transform3D=part.global_transform
		var point:=lot*Vector3(2.18,0.,-3.06)
		var hit:Dictionary=g.ray(point+Vector3.UP*6.,point)
		# On this seed the opposite row has a jacaranda in front of the camera.
		if hit and hit.position.y<best and lot.basis.z.z<-.99:
			best=hit.position.y
			car=lot
	print("DRIVE ",car," lip ",best)

func trace_at(f:int):
	var at:Vector3=car.affine_inverse()*p.position
	var state:String=p.model._motion.key
	if state!=last_state or f%10==0:
		print("ROUTE ",f," ",at," ",state," floor ",p.is_on_floor())
	last_state=state

func capture():
	probe="probe" in OS.get_cmdline_user_args()
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	for rival in g.fighters:
		if rival!=p:rival.spawn_delay=99.
	g.hud.hide()
	find_drive()
	p.position=car*Vector3(.22,.03,4.43)
	p.facing=-car.basis.z
	p.rotation.y=atan2(-p.facing.x,-p.facing.z)
	g.yaw=p.rotation.y
	g.survey_step(9)
	var aim:Vector3=p.position+Vector3.UP
	for f in 206:
		if not probe:
			# Keep Movie Maker frames fresh even if the window is covered.
			RenderingServer.force_draw(false)
			await physics_frame
		var loc:Vector3=car.affine_inverse()*p.position
		if f==7:p.walk=-car.basis.z
		if f==19:p.jump()
		if f==51:p.walk=Vector3.ZERO
		if f==76:
			p.walk=(car*Vector3(2.42,loc.y,-2.91)-p.position).normalized()
			p.facing=p.walk
		if f==84:
			p.jump()
			p.mantle.held=true
		if f==137:
			p.walk=-car.basis.x
			p.facing=p.walk
			p.mantle.held=false
		if f==166:p.walk=Vector3.ZERO
		g.survey_step(1)
		trace_at(f)
		if probe:continue
		var track:=smoothstep(0.,150.,f)
		var to:=car.basis*Vector3(5.7-track*1.6,1.12+track*.9,2.1+track*2.5)
		aim=aim.lerp(p.position+Vector3.UP*.98-car.basis.z*.29,.20)
		g.cam.position=aim+to
		g.cam.look_at(aim)
		g.cam.fov=37.
		# Show the ledge catch at half speed for close inspection.
		if f>=92 and f<145:
			RenderingServer.force_draw(false)
			await physics_frame
	if not probe:
		p.position=g.campus.global_position+Vector3(0.,.05,35.)
		p.facing=Vector3.FORWARD
		p.velocity=Vector3.ZERO
		p.rotation.y=0.
		g.yaw=0.
		g.pitch=-.13
		g.survey_step(20)
		g.hud.show()
		for f in 198:
			RenderingServer.force_draw(false)
			await physics_frame
			p.walk=Vector3.FORWARD if f<171 else Vector3.ZERO
			if f in [26,112]:
				var stamp:=int(f*1000./60.)
				g._shift(true,stamp-155)
				g._shift(false,stamp-96)
				g._shift(true,stamp)
				g._shift(false,stamp+26)
			if f==95:p.jump()
			g.survey_step(1)
			g.update_hud()
			if f in [32,120]:print("DASH ",f," ",p.model.prior)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
