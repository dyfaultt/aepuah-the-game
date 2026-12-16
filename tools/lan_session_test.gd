extends SceneTree
## Godot --headless --path game --script ../tools/lan_session_test.gd
## Each branch has its own MultiplayerAPI and a real loopback ENet socket.
const SESSION=preload("res://lan_session.gd")
var failures:=[]
var checks:=0
var peers:=[]
var controls:=[]
var snapshots:=[]

func expect(ok:bool,why:String):
	checks+=1
	if not ok:failures.append(why)

func _initialize():call_deferred("run")

func timeout():
	for peer in peers:print(peer.state," ",peer.players," ",peer.message)
	push_error("LAN session test timed out after %d checks"%checks)
	quit(1)

func run():
	create_timer(9.).timeout.connect(timeout)
	for i in 4:
		var device:=Node.new()
		device.name="Laptop%d"%i
		root.add_child(device)
		set_multiplayer(SceneMultiplayer.new(),device.get_path())
		var peer:=SESSION.new()
		peer.host_port+=int(OS.get_environment("AEPUAH_TEST_PORT_OFFSET"))
		peer.name="Session"
		device.add_child(peer)
		peers.append(peer)
	var host=peers[0]
	var guest=peers[1]
	guest.join_host("bad address")
	expect(guest.state=="offline" and guest.message!="","bad address")
	host.host()
	host.start_match()
	expect(host.state=="lobby" and not host.can_start(),"cannot launch alone")
	for client in peers.slice(1):client.join_host("127.0.0.1")
	while not peers.all(func(p):return p.players.size()==4):await process_frame
	for hero in 4:
		expect(host.players.values().any(func(p):return p.hero==hero),"unique hero %d"%hero)
	var original:int=host.players[guest.local_id].hero
	guest.choose(0)
	while not peers.all(func(p):return p.players[1].hero==original):await process_frame
	expect(guest.players[guest.local_id].hero==0,"swap before ready")
	host.toggle_ready()
	guest.choose(original)
	for client in peers.slice(1):client.toggle_ready()
	while not peers.all(func(p):return p.state=="playing"):await process_frame
	expect(host.players[1].hero==original,"ready hero stays locked")
	expect(peers.all(func(p):return p.room_name==host.room_name and p.room_name!=""),"shared room name")

	host.controls_received.connect(func(hero,data):controls.append([hero,data]))
	guest.snapshot_received.connect(func(data):snapshots.append(data))
	var action:=PackedFloat32Array([1,0,0,0,1,1,1,1,3,0,49,4])
	guest.send_controls(PackedFloat32Array([1,2]),true)
	guest.send_controls(PackedFloat32Array([NAN,0,0,0,0,1,1,1,3,0,49]),true)
	guest.send_controls(action,true)
	while controls.is_empty():await process_frame
	expect(controls==[[0,action]],"only valid controls with assigned hero")
	host.broadcast_snapshot({"frame":1},true)
	host._critical.rpc_id(guest.local_id,host._round_id,1,{"frame":-1})
	host.broadcast_snapshot({"frame":2},true)
	while snapshots.size()<2:await process_frame
	expect(snapshots==[{"frame":1},{"frame":2}],"ignore stale snapshot")

	# An old packet arriving as the lobby reopens must not change assignments.
	guest._request_pick.rpc_id(1,guest._round_id,original)
	host.return_lobby()
	while not peers.all(func(p):return p.state=="lobby"):await process_frame
	expect(host.players.values().all(func(p):return not p.ready),"clear ready state")
	for peer in peers:peer.toggle_ready()
	while not peers.all(func(p):return p.state=="playing"):await process_frame
	expect(host.players[1].hero==original,"old request expired")
	for peer in peers:peer.finish_round()
	guest.toggle_ready()
	while host.ready_count()!=1:await process_frame
	expect(host.state=="results","one vote cannot force a rematch")
	guest.toggle_ready()
	while host.ready_count()!=0:await process_frame
	for peer in peers:peer.toggle_ready()
	while not peers.all(func(p):return p.state=="playing"):await process_frame
	expect(host.players[1].hero==original,"unanimous rematch with same heroes")
	guest.leave()
	while not peers.slice(2).all(func(p):return p.state=="lobby"):await process_frame
	expect(host.players.size()==3 and not host.can_start(),"disconnect aborts round")
	guest.join_host("127.0.0.1")
	while not peers.all(func(p):return p.players.size()==4):await process_frame
	expect(guest.players[guest.local_id].hero==0,"rejoin vacated slot")
	host.leave()
	while not peers.all(func(p):return p.state=="offline"):await process_frame
	expect(guest.players.is_empty() and guest.message!="","host departure")
	print("LAN SESSION CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
