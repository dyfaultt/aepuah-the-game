extends SceneTree
## Side-on inspection of the live rig in the quad. Record using --write-movie,
## or use --headless --fixed-fps 60 to print the same sequence as telemetry.
## User arguments after -- select swing (default), grapple, uppercut or stomp.
## --rear or --play choose a rear lens or gameplay camera. --moving runs
## the opponent across the grapple, --reverse holds the web for seven seconds.
var g
var actor
var lens:=Camera3D.new()

func _initialize():call_deferred("run")

func button(key,held):
	var event:=InputEventKey.new()
	event.physical_keycode=key
	event.pressed=held
	g.survey=false
	g._input(event)
	g.survey=true

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	actor=g.player
	for rival in g.fighters:
		if rival!=actor:rival.spawn_delay=999.
	var play:bool="--play" in OS.get_cmdline_user_args()
	if not play:g.hud.get_parent().hide()
	g.add_child(lens)
	lens.current=not play
	lens.fov=43.
	g.yaw=-.33
	g.pitch=.48
	actor.facing=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	actor.rotation.y=g.yaw
	g.survey_step(6)
	var mode:="swing"
	for arg in OS.get_cmdline_user_args():
		if arg in ["uppercut","stomp","grapple"]:mode=arg
	if mode=="stomp":g.pitch=-.10
	var opponent=g.fighters[1]
	if mode in ["grapple","uppercut"]:
		g.yaw=0.
		g.pitch=-.065
		actor.rotation.y=0.
		actor.facing=Vector3.FORWARD
		opponent.spawn_delay=0.
		opponent.position=actor.position+actor.facing*(13. if mode=="grapple" else 1.32)
		opponent.facing=-actor.facing
		opponent.rotation.y=PI
		opponent.invul=0.
		opponent.next_think=999.
		opponent.show()
		g.survey_step(5)
	var moving:bool="--moving" in OS.get_cmdline_user_args()
	var reverse:bool="--reverse" in OS.get_cmdline_user_args()
	var last:=""
	var queued:=false
	for frame in (420 if reverse else 228 if mode=="swing" else 100):
		await physics_frame
		if mode=="swing":
			if frame==10:button(KEY_Q,true)
			if frame==122 and not reverse:
				button(KEY_Q,false)
				actor.walk=actor.facing
		elif mode=="grapple":
			if frame==10:print("Grapple ",actor.duel.begin(actor,opponent))
			if actor.duel.active:
				if moving:opponent.walk=Vector3.RIGHT
				if not queued and actor.position.distance_to(opponent.position)<4.4:
					actor.cast(1)
					queued=true
		elif mode=="uppercut" and frame==10:actor.cast(1)
		elif mode=="stomp":
			if frame==8:actor.jump()
			if frame==29:actor.cast(1)
		g.survey_step(1)
		var rig=actor.model
		var path:Vector3=actor.position+Vector3.UP*1.09
		if mode in ["grapple","uppercut"]:
			path+=Vector3(0,.31,-.62)
		var view:=Vector3(4.54 if mode in ["grapple","uppercut"] else 3.71,.23,.27)
		if mode=="swing":
			# On the inspection camera, keep foreground poles and foliage
			# outside the near plane. Gameplay uses its regular collision ray.
			lens.near=2.54
			view=Vector3(3.37,.23,-1.49)
		if "--rear" in OS.get_cmdline_user_args():view=Vector3(-.83,.5,3.63)
		lens.position=path+view.rotated(Vector3.UP,actor.rotation.y if moving else g.yaw)
		lens.look_at(path)
		if play:g.update_hud()
		var next:String=rig._motion.key
		if last!=next or frame%5==0:
			print(frame," ",next," y=%.2f vy=%.2f load=%.2f grip=" % [actor.position.y,actor.velocity.y,actor.web.tension],actor.to_local(rig.hand_global())," toes=",actor.to_local(rig.limb_global("foot_l")),actor.to_local(rig.limb_global("foot_r")))
		last=next
	g.queue_free()
	await process_frame
	quit()
