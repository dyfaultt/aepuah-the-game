extends SceneTree
## Godot --headless --path game --script ../tools/lan_discovery_test.gd
## All sockets bind to loopback. No Wi-Fi broadcasts are sent by this test.
const DISCOVERY=preload("res://lan_discovery.gd")
var checks:=0
var failures:=[]
var changes:=0
var deadline:=0

func expect(ok:bool,why:String):
	checks+=1
	if not ok:failures.append(why)

func _initialize():
	deadline=Time.get_ticks_msec()+10000
	call_deferred("run")

func _process(_delta):
	if Time.get_ticks_msec()>deadline:
		push_error("Discovery timed out after %d checks. %s"%[checks,failures])
		quit(1)
	return false

func device():
	var node:=DISCOVERY.new()
	node.loopback_only=true
	root.add_child(node)
	return node

func run():
	var host=device()
	var clients:=[device(),device(),device()]
	var guest=clients[0]
	guest.changed.connect(func():changes+=1)
	expect(host._socket==null and guest._socket==null,"idle until requested")
	host.advertise("ORANGE 427",1)
	var listener=host._socket
	expect(listener!=null and host.error=="","host listens")
	for client in clients:client.browse()
	while not clients.all(func(c):return c.rooms.size()==1):await process_frame
	for client in clients:
		expect(client.rooms==[{"name":"ORANGE 427","ip":"127.0.0.1","count":1}],"address and occupancy")
		expect(client._socket.get_local_port()!=listener.get_local_port(),"ephemeral port")
	var notifications:=changes
	guest.browse()
	for count in [2,3,4]:
		host.advertise("ORANGE 427",count)
		expect(listener==host._socket,"count update retains listener")
		while not clients.all(func(c):return c.rooms[0].count==count):await process_frame
		notifications+=1
		expect(guest.rooms.size()==1 and changes==notifications,"one room update at %d players"%count)
	host.stop()
	expect(not listener.is_bound(),"host releases discovery port")

	# Invalid announcements cannot add a room, replace its name or extend its lifetime.
	var before:int=guest._seen["127.0.0.1"]
	var bad:=["AEPUAH/4 ROOM 1 OLD","AEPUAH/5 ROOM 1 OVERDRIVE","AEPUAH/6 ROOM 1 CITY",
		DISCOVERY.REPLY+"0 VACANT",DISCOVERY.REPLY+"5 EXTRA",
		DISCOVERY.REPLY+"1 BAD\nNAME",DISCOVERY.REPLY+"2 "+"A".repeat(32),DISCOVERY.REPLY+"1 "]
	for text:String in bad:
		expect(not guest._receive("127.0.0.1",text.to_ascii_buffer(),before+100),"reject "+text)
	expect(guest._seen["127.0.0.1"]==before,"malformed packets ignored")
	while not clients.all(func(c):return c.rooms.is_empty()):await process_frame
	expect(changes==notifications+1,"stale room removed")
	guest.advertise("VILLA 313",2)
	while clients[1].rooms.is_empty():await process_frame
	expect(clients[1].rooms[0].name=="VILLA 313","browser can become host")
	for client in clients:
		client.stop()
		expect(client._socket==null and client.rooms.is_empty() and not client.is_processing(),"stop clears discovery")
	print("LAN DISCOVERY CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
