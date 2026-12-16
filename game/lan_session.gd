extends Node
## One host and up to three clients. Only the host assigns heroes, changes the
## lobby/round state or publishes snapshots. Clients send controls, never IDs.
signal changed()
signal started()
signal lobby_returned()
signal controls_received(hero:int, data:PackedFloat32Array)
signal snapshot_received(data:Dictionary)

const PORT:=28404
const Controls=preload("res://lan_input.gd")
const CAPACITY:=4
const PROTOCOL:=5
const TIMEOUT_MS:=9000
const JOIN_ERROR:="Can't reach that room. Check that you're on the same Wi-Fi and using the same game build."

var state:="offline"
var message:=""
var address:=""
var room_name:=""
var players:Dictionary={}
var local_id:=0
var hosting:=false

var _port:=38584 if isolated_test() else PORT
var _peer:ENetMultiplayerPeer
var _preferred:=0
var _deadline:=0
var _pending:Dictionary={}
var _round_id:=0
var _snapshot_id:=0
var _leaving:=false

# Headless regression runs must not join or displace a live game on this computer.
static func isolated_test()->bool:
	return DisplayServer.get_name()=="headless" and OS.get_environment("AEPUAH_LAN_TEST")=="1"

func _ready():
	multiplayer.server_relay=false
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_failed)
	multiplayer.server_disconnected.connect(_lost_host)
	multiplayer.peer_connected.connect(_peer_arrived)
	multiplayer.peer_disconnected.connect(_peer_left)
	set_process(false)

func _local_address()->String:
	# Prefer the Mac's physical Wi-Fi / Ethernet interface over VPNs.
	var fallback:=""
	for adapter in IP.get_local_interfaces():
		for ip:String in adapter.addresses:
			if ":" in ip or ip.begins_with("127.") or ip=="0.0.0.0":continue
			if adapter.name.begins_with("en") and not ip.begins_with("169.254."):return ip
			if fallback.is_empty():fallback=ip
	return fallback

func host(preferred:int=0):
	if state!="offline":return
	_peer=ENetMultiplayerPeer.new()
	if isolated_test():_peer.set_bind_ip("127.0.0.1")
	if _peer.create_server(_port,CAPACITY-1)!=OK:
		_close("Could not host. Is another game open?")
		return
	multiplayer.multiplayer_peer=_peer
	hosting=true
	local_id=1
	address="127.0.0.1" if isolated_test() else _local_address()
	room_name="ORANGE %03d"%randi_range(100,999)
	players[local_id]={"hero":clampi(preferred,0,CAPACITY-1),"ready":false}
	state="lobby"
	message=""
	changed.emit()

func join_host(ip:String,preferred:int=0):
	if state!="offline":return
	ip=ip.strip_edges()
	if ip=="localhost":ip="127.0.0.1"
	if not ip.is_valid_ip_address() or ip=="0.0.0.0":
		_close("Enter the host's IP address.")
		return
	_peer=ENetMultiplayerPeer.new()
	if _peer.create_client(ip,_port)!=OK:
		_close(JOIN_ERROR)
		return
	state="connecting"
	address=ip
	message=""
	_preferred=clampi(preferred,0,CAPACITY-1)
	_deadline=Time.get_ticks_msec()+TIMEOUT_MS
	set_process(true)
	multiplayer.multiplayer_peer=_peer
	changed.emit()

func leave():
	_close("")

func _close(reason:String):
	var notify:=state in ["playing","results","lobby"] and not reason.is_empty()
	state="offline"
	set_process(false)
	if _peer:
		if multiplayer.multiplayer_peer==_peer:
			multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
		_peer.close()
		_peer=null
	_pending.clear()
	_leaving=false
	players.clear()
	address=""
	room_name=""
	message=reason
	local_id=0
	hosting=false
	_round_id=0
	_snapshot_id=0
	if notify:lobby_returned.emit()
	changed.emit()

func _connected():
	if state!="connecting":return
	local_id=multiplayer.get_unique_id()
	_register.rpc_id(1,PROTOCOL,_preferred)

func _failed():
	if state=="connecting":_close(JOIN_ERROR)

func _lost_host():
	if not hosting and state!="offline":
		_close(JOIN_ERROR if state=="connecting" else "Host disconnected. Join a new game.")

func _peer_arrived(id:int):
	if not hosting:return
	# A connection may have been in flight when the countdown started.
	if state!="lobby":
		_peer.disconnect_peer(id)
		return
	_pending[id]=Time.get_ticks_msec()+TIMEOUT_MS
	set_process(true)

func _process(_dt:float):
	var now:=Time.get_ticks_msec()
	if state=="connecting":
		if now>=_deadline:_failed()
		return
	for id in _pending.keys():
		if now>=_pending[id]:
			_pending.erase(id)
			_peer.disconnect_peer(id)
	if _pending.is_empty():set_process(false)

func _peer_left(id:int):
	if not hosting:return
	_pending.erase(id)
	if not players.erase(id):return
	# ENet may have torn down several channels in the same poll. Wait for
	# their disconnect callbacks before publishing to the remaining peers.
	if not _leaving:
		_leaving=true
		_after_departures.call_deferred()

func _after_departures():
	if not _leaving or not hosting:return
	_leaving=false
	# A smaller roster needs a fresh vote, even if everyone left was ready.
	_reopen("Player left. Ready up again or wait for someone to join.")

func _owner(hero:int)->int:
	for id in players:
		if players[id].hero==hero:return id
	return 0

@rpc("any_peer","call_remote","reliable")
func _register(protocol:int,hero:int):
	var id:=multiplayer.get_remote_sender_id()
	if not hosting or state!="lobby" or not _pending.has(id):return
	_pending.erase(id)
	if protocol!=PROTOCOL or hero<0 or hero>=CAPACITY or players.size()>=CAPACITY:
		_peer.disconnect_peer(id)
		return
	if _owner(hero)!=0:
		for free in CAPACITY:
			if _owner(free)==0:
				hero=free
				break
	players[id]={"hero":hero,"ready":false}
	_publish()

func _publish(reason:String=""):
	message=reason
	for id in players:
		if id!=1:_roster.rpc_id(id,_round_id,players,room_name,reason,state=="results")
	changed.emit()

@rpc("authority","call_remote","reliable")
func _roster(round_id:int,roster:Dictionary,room:String,reason:String,results:bool):
	if hosting or state=="offline" or not roster.has(local_id):return
	var returning:=state in ["playing","results"] and not results
	set_process(false)
	players=roster
	room_name=room
	message=reason
	state="results" if results else "lobby"
	_round_id=round_id
	if returning:lobby_returned.emit()
	changed.emit()

func choose(hero:int):
	if state!="lobby":return
	if hosting:_pick(local_id,hero)
	else:_request_pick.rpc_id(1,_round_id,hero)

@rpc("any_peer","call_remote","reliable")
func _request_pick(round_id:int,hero:int):
	if hosting and round_id==_round_id:_pick(multiplayer.get_remote_sender_id(),hero)

func _pick(id:int,hero:int):
	if state!="lobby" or not players.has(id) or hero<0 or hero>=CAPACITY:return
	if players[id].ready or players[id].hero==hero:return
	var other:=_owner(hero)
	if other!=0:
		if players[other].ready:return
		players[other].hero=players[id].hero
	players[id].hero=hero
	_publish()

func toggle_ready():
	if state not in ["lobby","results"]:return
	var me:Dictionary=players[local_id]
	# Toggle the host's current vote. A second tap can arrive before the
	# guest sees the roster update from the first one.
	if hosting:_toggle_vote(local_id,me.hero)
	else:_request_ready.rpc_id(1,_round_id,me.hero)

@rpc("any_peer","call_remote","reliable")
func _request_ready(round_id:int,hero:int):
	if hosting and round_id==_round_id:_toggle_vote(multiplayer.get_remote_sender_id(),hero)

func _toggle_vote(id:int,hero:int):
	# A swap and a ready click can cross in flight. Never lock an unseen hero.
	if state not in ["lobby","results"] or not players.has(id) or players[id].hero!=hero:return
	if _leaving:return
	players[id].ready=not players[id].ready
	# Don't start a smaller match while a new guest is registering. If the
	# guest times out, the host can retry without a stuck unanimous vote.
	if not _pending.is_empty() and _all_ready():
		players[local_id].ready=false
		_publish("A player is connecting. Host, ready up again once everyone has joined.")
		return
	_publish()
	if can_start():start_match()

func ready_count()->int:
	var count:=0
	for player in players.values():
		if player.ready:count+=1
	return count

func _all_ready()->bool:
	return not players.is_empty() and ready_count()==players.size()

func can_start()->bool:
	return hosting and state in ["lobby","results"] and not _leaving and _pending.is_empty() and _all_ready()

func start_match():
	if not can_start():return
	_peer.refuse_new_connections=true
	for id in players:
		if id!=local_id:_begin.rpc_id(id,_round_id+1)
	_begin(_round_id+1)

@rpc("authority","call_remote","reliable")
func _begin(round_id:int):
	if state not in ["lobby","results"] or round_id!=_round_id+1 or not _all_ready():return
	_round_id=round_id
	_snapshot_id=0
	state="playing"
	message=""
	started.emit()
	changed.emit()

func finish_round():
	# The reliable final snapshot reaches each guest before any rematch votes.
	if state!="playing":return
	state="results"
	for player in players.values():player.ready=false
	changed.emit()

func return_lobby(reason:=""):
	if hosting and state in ["playing","results"]:_reopen(reason)

func _reopen(reason:String):
	# Invalidate requests already in flight before unlocking the new lobby.
	var returning:=state!="lobby"
	_round_id+=1
	state="lobby"
	_peer.refuse_new_connections=false
	for player in players.values():player.ready=false
	_publish(reason)
	if returning:lobby_returned.emit()

func send_controls(data:PackedFloat32Array,reliable:bool=false):
	if hosting or state!="playing":return
	if reliable:_action.rpc_id(1,_round_id,data)
	else:_motion.rpc_id(1,_round_id,data)

@rpc("any_peer","call_remote","reliable")
func _action(round_id:int,data:PackedFloat32Array):
	_accept_controls(round_id,data)

@rpc("any_peer","call_remote","unreliable_ordered")
func _motion(round_id:int,data:PackedFloat32Array):
	_accept_controls(round_id,data)

func _accept_controls(round_id:int,data:PackedFloat32Array):
	if not hosting or state!="playing" or round_id!=_round_id:return
	var id:=multiplayer.get_remote_sender_id()
	if not players.has(id) or data.size() not in [Controls.MOTION_SIZE,Controls.ACTION_SIZE]:return
	for value in data:
		if not is_finite(value):return
	controls_received.emit(players[id].hero,data)

func broadcast_snapshot(data:Dictionary,reliable:bool=false):
	if not hosting or state!="playing" or _leaving:return
	_snapshot_id+=1
	var payload:=data
	var raw:=var_to_bytes(data)
	# Full form/army state must stay within an ordinary ENet datagram.
	if raw.size()>1000:
		payload={"packed":raw.compress(FileAccess.COMPRESSION_FASTLZ),"bytes":raw.size()}
	if reliable:_critical.rpc(_round_id,_snapshot_id,payload)
	else:_snapshot.rpc(_round_id,_snapshot_id,payload)

@rpc("authority","call_remote","reliable")
func _critical(round_id:int,sequence:int,data:Dictionary):
	_accept_snapshot(round_id,sequence,data)

@rpc("authority","call_remote","unreliable_ordered")
func _snapshot(round_id:int,sequence:int,data:Dictionary):
	_accept_snapshot(round_id,sequence,data)

func _accept_snapshot(round_id:int,sequence:int,data:Dictionary):
	# Reliable and ordered-unreliable channels may arrive in either order.
	if hosting or state!="playing" or round_id!=_round_id or sequence<=_snapshot_id:return
	if data.has("packed"):
		var length:=int(data.get("bytes",0))
		if length<=0 or length>65536 or not data.packed is PackedByteArray:return
		var raw:PackedByteArray=data.packed.decompress(length,FileAccess.COMPRESSION_FASTLZ)
		if raw.size()!=length:return
		var decoded=bytes_to_var(raw)
		if not decoded is Dictionary:return
		data=decoded
	_snapshot_id=sequence
	snapshot_received.emit(data)
