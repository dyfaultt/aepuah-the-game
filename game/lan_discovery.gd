extends Node
## Browsers use ephemeral ports. Only a lobby host listens on the discovery port.
## The advertised address always comes from the UDP sender, never the payload.
signal changed()

const SESSION=preload("res://lan_session.gd")
const PORT:=28405
const LOOPBACK:="127.0.0.1"
const PROBE_MS:=1000
const EXPIRY_MS:=3500
const MAX_ROOMS:=16
const UNAVAILABLE:="Discovery unavailable. Use the host IP."
const REPLY:="AEPUAH/%d ROOM "%SESSION.PROTOCOL

var rooms:Array=[]
var error:=""
var loopback_only:=SESSION.isolated_test()
var _port:=38585 if SESSION.isolated_test() else PORT
var _query:=("AEPUAH/%d FIND"%SESSION.PROTOCOL).to_ascii_buffer()
var _reply:=PackedByteArray()
var _socket:PacketPeerUDP
var _local_ips:=PackedStringArray()
var _seen:Dictionary={}
var _next_probe:=0

func _ready():
	set_process(_socket!=null)

func _exit_tree():
	_reset()

func _reset():
	set_process(false)
	if _socket:_socket.close()
	_socket=null
	_reply.clear()
	_seen.clear()
	rooms.clear()
	error=""

func stop():
	var dirty:=not rooms.is_empty() or error!=""
	_reset()
	if dirty:changed.emit()

func _open(port:int)->bool:
	_reset()
	_socket=PacketPeerUDP.new()
	if _socket.bind(port,LOOPBACK if loopback_only else "0.0.0.0",16384)!=OK:
		_socket=null
		error=UNAVAILABLE
		changed.emit()
		return false
	set_process(true)
	return true

func browse():
	if _socket and _reply.is_empty():return
	if not _open(0):return
	if not loopback_only:
		_socket.set_broadcast_enabled(true)
		_local_ips=IP.get_local_addresses()
	_next_probe=0
	changed.emit()

func advertise(room_name:String,count:int):
	if not _valid_name(room_name) or count<1 or count>SESSION.CAPACITY:
		_reset()
		error=UNAVAILABLE
		changed.emit()
		return
	var opening:=_reply.is_empty()
	if opening and not _open(_port):return
	_reply=(REPLY+str(count)+" "+room_name).to_ascii_buffer()
	if opening:changed.emit()

func _valid_name(label:String)->bool:
	if label.length()<1 or label.length()>16 or label.strip_edges()!=label:return false
	for c in label:
		if not "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ".contains(c):return false
	return true

func _send(ip:String,port:int,data:PackedByteArray)->bool:
	return _socket.set_dest_address(ip,port)==OK and _socket.put_packet(data)==OK

func _process(_dt:float):
	var now:=Time.get_ticks_msec()
	var dirty:=false
	if _reply.is_empty() and now>=_next_probe:
		_next_probe=now+PROBE_MS
		var sent:=_send(LOOPBACK,_port,_query)
		if not loopback_only:sent=_send("255.255.255.255",_port,_query)
		var status:="" if sent else UNAVAILABLE
		dirty=error!=status
		error=status
	for i in mini(16,_socket.get_available_packet_count()):
		var data:=_socket.get_packet()
		var ip:=_socket.get_packet_ip()
		var port:=_socket.get_packet_port()
		if not _reply.is_empty():
			if data==_query and port>0:_send(ip,port,_reply)
		elif port==_port and (ip==LOOPBACK or ip not in _local_ips):
			# Ignore a second copy of our own loopback room via Wi-Fi.
			if _receive(ip,data,now):dirty=true
	for i in range(rooms.size()-1,-1,-1):
		if now-_seen[rooms[i].ip]>=EXPIRY_MS:
			_seen.erase(rooms[i].ip)
			rooms.remove_at(i)
			dirty=true
	if dirty:changed.emit()

func _receive(ip:String,data:PackedByteArray,now:int)->bool:
	if data.size()>REPLY.length()+18 or 0 in data:return false
	var text:=data.get_string_from_ascii()
	if not text.begins_with(REPLY):return false
	var parts:=text.trim_prefix(REPLY).split(" ",true,1)
	if parts.size()!=2 or parts[0].length()!=1 or not _valid_name(parts[1]):return false
	var count:=int(parts[0])
	if count<1 or count>SESSION.CAPACITY:return false
	var room:={"ip":ip,"name":parts[1],"count":count}
	if _seen.has(ip):
		_seen[ip]=now
		for i in rooms.size():
			if rooms[i].ip==ip and rooms[i]!=room:
				rooms[i]=room
				return true
		return false
	if rooms.size()>=MAX_ROOMS:return false
	_seen[ip]=now
	rooms.append(room)
	return true
