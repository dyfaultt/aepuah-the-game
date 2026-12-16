extends SceneTree
# A short, deterministic capture at 30 fps. Use the normal physics update,
# queue inputs at 60 Hz and leave opponents in known positions for comparison.
var game
var p
var rival
func _initialize():call_deferred("record")
func play(n):
	for j in n*2:
		await physics_frame
		game.survey_step(1)
		game.update_hud()
func stage_actor(kind,offset):
	game.autoplay=false
	game.kind=kind
	game.start()
	game.stage_survey()
	game.pitch=-.29
	p=game.player
	rival=game.fighters[4]
	rival.position=p.position+offset
	rival.rotation.y=PI
	rival.facing=Vector3.BACK
func record():
	seed(31337)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.survey=true
	for k in 4:
		stage_actor(k,Vector3(.58,0,-1.63))
		await play(5)
		p.walk=Vector3.RIGHT*.53
		p.strike()
		await play(9)
		p.walk=Vector3.ZERO
		p.buffer_follow()
		await play(64 if k==0 else 58)
		if k==0:
			# Demonstrate the new stun with a fresh opponent and no one else nearby.
			stage_actor(0,Vector3(.58,0,-1.43))
			await play(3)
			rival.strike()
			await play(4)
			p.defend(true)
			await play(12)
			p.defend(false)
			await play(18)
		if k==1 or k==2:
			p.evade(Vector3.LEFT)
			await play(22)
	# Air dash sideways, then strike before landing. The rival starts in
	# the destination lane, so it never has to teleport during the shot.
	for k in [0,3]:
		stage_actor(k,Vector3(-4.2,0,-1.33))
		p.position.x+=3.65
		rival.position.x+=3.65
		await play(4)
		p.jump()
		await play(8)
		p.evade(Vector3.LEFT)
		await play(6)
		p.strike()
		await play(32)
		print("Air strike ",k," hits=",p.landed," p=",p.position," rival=",rival.position)
	game.fx.music.stop()
	for speaker in game.fx.pool:speaker.stop()
	game.queue_free()
	await process_frame
	quit()
