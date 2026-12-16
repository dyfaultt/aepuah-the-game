extends SceneTree
## Replay genuine buffered melee + cast input on four separately seeded lots.
## Keep the review camera to one side so recovery and follow-through are clear.
var g
const DT:=1./60.
func _initialize():call_deferred("capture")

func capture():
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	for index in 4:
		g.kind=index
		g.start()
		g.stage_survey()
		g.hud.hide()
		var player=g.player
		for actor in g.fighters:
			if actor!=player:
				actor.spawn_delay=90.
				actor.hide()
		var lot:Transform3D=g.campus.neighborhood.chosen[[0,1,5,4][index]]
		var forward:=lot.basis.x*float(1 if index%2==0 else -1)
		g.yaw=atan2(-forward.x,-forward.z)
		player.position=lot*Vector3(0,.045,17.5)-2.1*forward
		player.rotation.y=g.yaw
		player.facing=forward
		player.velocity=Vector3.ZERO
		player.charge=100.
		var after:=0
		var slot:int=[1,0,1,0][index]
		for i in 240:
			if i==38:
				g.mouse_attack=true
				player.strike()
			if i==46:player.cast(slot)
			g.drive(DT)
			if i<35:player.walk=forward
			g.survey_step(1)
			if player.sequence>=4 and player.hitting<=0.:
				g.mouse_attack=false
				after+=1
				if after>24:break
			if i%2==1:continue
			var pan:=smoothstep(30.,175.,i)
			var offset:=Vector3.UP*(.47+.36*pan)+lot.basis.z*(4.62-.91*pan)+forward*(2.29-1.65*pan)
			var aim:Vector3=player.position+forward*.59+Vector3.UP*(1.07-.038*player.position.y)
			g.cam.position=aim+offset
			g.cam.look_at(aim)
			g.cam.fov=37.+minf(5.,player.position.y*2.3)
			await process_frame
		print("ACTION ",index," cast ",player.stats.casts," beats ",player.sequence," end ",after)
		if player.stats.casts!=1 or player.sequence!=4 or after==0:
			push_error("Incomplete follow-through")
	g.queue_free()
	await process_frame
	quit()
