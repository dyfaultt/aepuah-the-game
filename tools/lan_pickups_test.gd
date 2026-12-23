extends SceneTree
## Godot --headless --path game --script ../tools/lan_pickups_test.gd
## Exercise the real city, fighter resources and snapshot path without sockets.
const Pickups=preload("res://lan_pickups.gd")
const Match=preload("res://lan_match.gd")
var g
var failures:=[]
var checks:=0

func expect(ok:bool,what:String):
	checks+=1
	if not ok:failures.append(what)

func _initialize():call_deferred("run")

func check_locations(pads):
	var plan=preload("res://round_layout.gd").new()
	plan.blocked=g.campus.obstacles
	plan.roads=g.campus.neighborhood.network
	plan.entries.assign(Match.SPAWNS)
	var origin:=Vector2i(plan.entries[0])
	for spawn in plan.entries:
		expect(not g.grid.get_id_path(origin,Vector2i(spawn)).is_empty(),"connected LAN start %s"%spawn)
	var query:=PhysicsShapeQueryParameters3D.new()
	query.collision_mask=1
	query.shape=CylinderShape3D.new()
	query.shape.height=2.20
	query.shape.radius=.73
	for spot in pads.spots:
		var p:Vector2=g.map_pos(spot.at)
		var label:="LAN pad %s"%p
		expect(plan.reserve(p,0.,plan.pads),label+" clearance, spawn distance and spacing")
		var path=g.grid.get_id_path(origin,Vector2i(p))
		expect(not path.is_empty() and path.back()==Vector2i(p),label+" reachable on foot")
		var floor_hit=g.ray(spot.at+Vector3.UP*2.2,spot.at-Vector3.UP)
		expect(floor_hit and floor_hit.position.y<.2,label+" street-level floor")
		query.transform=Transform3D(Basis.IDENTITY,spot.at+Vector3.UP*1.1)
		expect(g.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty(),label+" headroom")
		expect(spot.available and spot.node.visible and spot.node.emblem.visible and spot.node.beacon.mesh!=null,label+" visible")
		expect(spot.node.emblem.hframes==(3 if spot.heal else 1),label+" correct pooled icon")

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.lan.hosting=true
	g.kind=3
	g.lan.players={1:{"hero":3,"ready":true},2:{"hero":1,"ready":true}}
	g.lan_match=Match.new()
	g.start()
	var pads=g.lan_match.pickups
	await physics_frame
	await physics_frame
	check_locations(pads)
	var p=g.player
	var rival=g.fighters[0]
	var heal=pads.spots.front()
	var boost=pads.spots.back()
	var initial=pads.capture()
	expect(initial.size()==pads.spots.size() and initial.size()<=48,"one byte per pickup")
	g.cam.position=heal.at+Vector3(0.,2.,4.)
	pads.view()
	p.position=heal.at
	pads.host_step()
	expect(heal.available,"a healthy fighter leaves medicine")
	p.hp=61.
	p.position=heal.at+Vector3.UP*2.
	pads.host_step()
	expect(heal.available,"no collection from above")
	p.position=heal.at+Vector3.RIGHT*1.2
	var wall:=StaticBody3D.new()
	var box:=CollisionShape3D.new()
	box.shape=BoxShape3D.new()
	box.shape.size=Vector3(.15,2.,2.)
	wall.add_child(box)
	wall.position=heal.at+Vector3(.6,1.,0.)
	root.add_child(wall)
	await physics_frame
	await physics_frame
	pads.host_step()
	expect(heal.available,"no collection through walls")
	wall.queue_free()
	p.position=heal.at
	rival.hp=70.
	rival.position=heal.at+Vector3.LEFT
	var tag=g.fx.scores[g.fx.score_idx]
	pads.host_step()
	expect(p.hp==76. and p.stats.healing==15. and rival.hp==70.,"nearest eligible fighter gets the only heal")
	expect(not heal.available and not heal.node.visible and pads.banner()=="+15 HP","immediate heal feedback")
	expect(tag.visible and tag.text=="+15 HP","nearby fighters see pickup feedback")
	var first=pads.capture()
	g.elapsed=Pickups.COOLDOWN-.01
	pads.host_step()
	expect(p.hp==76. and rival.hp==70. and pads.banner().is_empty(),"cooldown and banner lifetime")
	g.elapsed=Pickups.COOLDOWN
	pads.host_step()
	var second=pads.capture()
	expect(p.hp==91. and first!=second,"same recipient can claim again on the respawn tick")
	p.position=boost.at
	rival.position=boost.at+Vector3.LEFT
	p.charge=30.
	p.ult=2.
	rival.alive=false
	pads.host_step()
	expect(boost.available,"active ult and dead fighter both leave charge")
	p.ult=0.
	p.charge=96.
	pads.host_step()
	expect(p.charge==100. and pads.banner()=="+4 ULT","ultimate pickup reports actual capped gain")
	var taken=pads.capture()
	g.elapsed+=Pickups.COOLDOWN
	pads.host_step()
	expect(heal.available and boost.available and boost.node.visible,"respawn on host when nobody needs pickup")
	g.lan.hosting=false
	p.charge=30.
	pads.host_step()
	expect(boost.available and p.charge==30.,"guests cannot award resources")
	pads.receive(taken)
	expect(not heal.available and not boost.available and not boost.node.visible,"late guest snapshot restores unavailable pads")
	expect(p.charge==30. and pads.banner()=="+4 ULT","sparse hero ID receives feedback without double credit")
	g.elapsed+=2.
	pads.receive(taken)
	expect(pads.banner().is_empty(),"duplicate guest snapshot does not replay")
	pads.receive(initial)
	expect(heal.available and boost.available and heal.node.visible,"next snapshot restores availability")
	pads.receive(taken)
	g.lan_match.close()
	expect(pads.spots.is_empty() and pads.banner().is_empty(),"clear feedback and pads")
	g.lan.hosting=true
	g.lan.players.erase(2)
	g.lan_match=Match.new()
	g.start()
	var practice=g.lan_match.pickups
	expect(g.lan_match.practice and practice.capture()==initial,"fresh practice resets every pad")
	g.player.position=boost.at
	practice.host_step()
	expect(g.player.charge==50. and practice.banner()=="+20 ULT","practice pickup")
	var first_practice=practice.capture()
	g.player.position=boost.at+Vector3.RIGHT*3.
	g.elapsed+=Pickups.COOLDOWN
	practice.host_step()
	g.player.position=boost.at
	practice.host_step()
	expect(g.player.charge==70. and practice.capture()!=first_practice,"repeat claim survives a dropped availability update")
	g.leave_lan()
	g.start()
	expect(g.lan_match==null and not g.crates.is_empty(),"return to Play Solo")
	for crate in g.crates:
		var node=crate.node
		expect(node.visible and node.lid.visible and node.glow.visible and node.mesh==g.fx.chest_meshes[0][0],"solo chest geometry")
		expect(not node.emblem.visible and node.emblem.visibility_range_end==24. and node.emblem.hframes==10,"solo chest hides LAN marker")
	for pad in g.med_pads:
		expect(pad.node.emblem.visible and pad.node.emblem.hframes==3 and pad.node.emblem.visibility_range_end==36.,"solo healing marker")
	print("LAN PICKUP CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
