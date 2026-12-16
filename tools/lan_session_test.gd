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
		peer.name="Session"
		device.add_child(peer)
		peers.append(peer)
	var host=peers[0]
	var guest=peers[1]
	guest.join_host("bad address")
	expect(guest.state=="offline" and guest.message!="","bad address")
	host.host(3)
	host.start_match()
	expect(host.state=="lobby" and not host.can_start(),"unready host stays in lobby")
	# Simulate a connection between the ENet handshake and hero registration.
	host._peer_arrived(42)
	host.toggle_ready()
	expect(host.state=="lobby" and host.ready_count()==0,"pending join blocks premature solo start")
	host._peer_left(42)
	expect(host.state=="lobby","aborted join never starts a game")
	host.toggle_ready()
	expect(host.state=="playing" and host.players.size()==1 and host.players[1].hero==3,"host practice")
	expect(host._peer.refuse_new_connections,"no joins during practice")
	host.return_lobby()
	expect(host.state=="lobby" and not host._peer.refuse_new_connections,"host can invite after practice")

	guest.join_host("127.0.0.1",1)
	while guest.players.size()!=2:await process_frame
	host.toggle_ready()
	expect(host.state=="lobby" and host.ready_count()==1,"duel waits for both players")
	guest.toggle_ready()
	while guest.state!="playing":await process_frame
	expect(host.state=="playing" and host.players[guest.local_id].hero==1,"two players launch with sparse heroes")
	host.finish_round()
	guest.finish_round()
	guest.toggle_ready()
	while host.ready_count()!=1:await process_frame
	expect(host.state=="results","duel rematch needs both votes")
	host.toggle_ready()
	while guest.state!="playing":await process_frame
	expect(host.players.size()==2 and host.players[1].hero==3,"duel rematch preserves picks")
	host.return_lobby()
	while guest.state!="lobby":await process_frame
	host.toggle_ready()
	var prior_round:int=host._round_id
	guest.leave()
	while host.players.size()!=1 or host._leaving:await process_frame
	expect(host.state=="lobby" and host.ready_count()==0 and host._round_id>prior_round,"departure clears votes without launching practice")

	host.choose(0)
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
	var action:=PackedFloat32Array([1,0,0,0,1,1,1,1,3,0,49,.5,.5,0,0,165,16./9.,4])
	guest.send_controls(PackedFloat32Array([1,2]),true)
	var invalid:=action.duplicate()
	invalid[0]=NAN
	guest.send_controls(invalid,true)
	guest.send_controls(action,true)
	while controls.is_empty():await process_frame
	expect(controls==[[0,action]],"only valid controls with assigned hero")
	host.broadcast_snapshot({"frame":1},true)
	host._critical.rpc_id(guest.local_id,host._round_id,1,{"frame":-1})
	host.broadcast_snapshot({"frame":2},true)
	while snapshots.size()<2:await process_frame
	expect(snapshots==[{"frame":1},{"frame":2}],"ignore stale snapshot")
	var army_state:=PackedFloat32Array()
	army_state.resize(800)
	army_state.fill(.5)
	var full:={"frame":3,"army":army_state}
	host.broadcast_snapshot(full,true)
	while snapshots.size()<3:await process_frame
	expect(snapshots[2]==full,"compressed full-form snapshot round trips")
	host._critical.rpc_id(guest.local_id,host._round_id,4,{"packed":PackedByteArray([1]),"bytes":70000})
	host.broadcast_snapshot({"frame":4},true)
	while snapshots.size()<4:await process_frame
	expect(snapshots[3]=={"frame":4},"invalid compressed bounds cannot swallow valid sequence")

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
	expect(host.players.size()==3 and host.ready_count()==0 and not host.can_start(),"disconnect aborts round")
	var trio:=[host,peers[2],peers[3]]
	for peer in trio:peer.toggle_ready()
	while not trio.all(func(p):return p.state=="playing"):await process_frame
	expect(trio.all(func(p):return p.players.size()==3 and p._owner(0)==0),"three remaining players restart without Dylan J")
	host.return_lobby()
	while not trio.all(func(p):return p.state=="lobby"):await process_frame
	guest.join_host("127.0.0.1")
	while not peers.all(func(p):return p.players.size()==4):await process_frame
	expect(guest.players[guest.local_id].hero==0,"rejoin vacated slot")
	host.leave()
	while not peers.all(func(p):return p.state=="offline"):await process_frame
	expect(guest.players.is_empty() and guest.message!="","host departure")
	print("LAN SESSION CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
