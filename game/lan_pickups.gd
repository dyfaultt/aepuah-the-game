extends RefCounted
## Shared street supplies. Only the host changes resources. Guests can
## recover the state of every pad from any one complete snapshot.
const HP:=15
const ULT:=20
const COOLDOWN:=35.
const MINT:=Color("50f4aa")
const GOLD:=Color("ffdc35")
const RADIUS:=1.65
const Props=preload("res://prop_mesh.gd")

# Fixed sites on the city plan, independent of roster or random seed.
# The last four of each type sit on the approaches to the fountain.
const HEALS:=[
	Vector2(-122,-142),Vector2(-25,-142),Vector2(75,-142),
	Vector2(-85,-99),Vector2(9,-105),Vector2(128,-99),
	Vector2(-126,-51),Vector2(82,-51),
	Vector2(-82,6),Vector2(124,6),
	Vector2(-126,42),Vector2(82,42),
	Vector2(-75,92),Vector2(25,92),Vector2(124,92),
	Vector2(-124,142),Vector2(-25,142),Vector2(75,142),
	Vector2(-6,24),Vector2(24,6),Vector2(6,-24),Vector2(-24,-6)]
const BOOSTS:=[
	Vector2(-75,-142),Vector2(25,-142),Vector2(124,-142),
	Vector2(-127,-99),Vector2(-45,-105),Vector2(68,-99),
	Vector2(-84,-51),Vector2(122,-51),
	Vector2(-124,-6),Vector2(82,-6),
	Vector2(-82,54),Vector2(124,54),
	Vector2(-124,104),Vector2(-25,104),Vector2(75,104),
	Vector2(-75,154),Vector2(25,154),Vector2(124,154),
	Vector2(6,40),Vector2(40,-6),Vector2(-6,-40),Vector2(-40,6)]

var spots:Array[Dictionary]=[]
var _state:=PackedByteArray()
var _message:=""
var _until:=0.
var g

func _charge_pad()->ArrayMesh:
	# Match the solo pad's silhouette with a gold bolt in place of the cross.
	var plate:=Props.new()
	for i in 2:
		var turn:=Basis(Vector3.UP,PI*.25*i)
		plate.box(Vector3.UP*.06,Vector3(1.05,.12,1.05),Color("162446"),0.,turn)
		plate.box(Vector3.UP*.135,Vector3(.99,.05,.99),GOLD,1.1,turn)
		plate.box(Vector3.UP*.19,Vector3(.91,.08,.91),Color("452368"),0.,turn)
	for side in [-1.,1.]:
		plate.box(Vector3(.035,.24,.15)*Vector3(side,1.,side),Vector3(.13,.03,.51),GOLD,1.2,Basis(Vector3.UP,-.72))
	plate.box(Vector3.UP*.24,Vector3(.4,.03,.12),GOLD,1.2)
	return plate.bake()

func begin(game):
	clear()
	g=game
	# Show the local player's R icon in the same gold aura as loose loot.
	var icon:=AtlasTexture.new()
	icon.atlas=preload("res://art/powers.svg")
	icon.region=Rect2(400,200*g.kind,200,200)
	var base:=_charge_pad()
	for p in HEALS+BOOSTS:
		var heal:=spots.size()<HEALS.size()
		var at:Vector3=g.ground(p)
		var node=g.fx.chest(at,0 if heal else 2,"pupperonies" if heal else "")
		if heal:
			node.beacon.mesh=g.fx.last_treat
			node.emblem.frame=0
		else:
			node.mesh=base
			node.lid.hide()
			node.glow.hide()
			node.beacon.mesh=Props.TREASURE.marker(3)
			node.beacon.position.y=.85
			node.emblem.frame=0
			node.emblem.hframes=1
			node.emblem.texture=icon
			node.emblem.position.y=.08
			node.emblem.visibility_range_end=36.
			node.emblem.show()
		spots.append({"at":at,"heal":heal,"color":MINT if heal else GOLD,
			"node":node,"available":true,"ready":0.,"toggle":0})
	_state.resize(spots.size())
	_state.fill(0)

func clear():
	# These nodes return to the solo chest pool on a mode change.
	for spot in spots:
		var node=spot.node
		node.hide()
		g.fx.display_loot(node,0,"")
		node.emblem.texture=preload("res://art/loot.svg")
		node.emblem.hframes=10
		node.emblem.position.y=.42
		node.emblem.visibility_range_end=24.
	spots.clear()
	_state.clear()
	_message=""
	_until=0.
	g=null

func _nearest(spot:Dictionary,index:int):
	var best:=RADIUS*RADIUS
	var winner
	# Rotate priority on exact ties so the lowest hero ID has no advantage.
	var count:int=g.fighters.size()
	for j in count:
		var a=g.fighters[(index+g.frame_index+j)%count]
		var d:float=a.position.distance_squared_to(spot.at)
		if d>=best or not a.active() or a.item_busy() or a.parry_time>0.:continue
		if spot.heal:
			if a.hp>=a.gear.max_hp():continue
		elif a.charge>=99.99 or a.ult>0.:continue
		if not g.ray(a.position+Vector3.UP,spot.at+Vector3.UP*.74).is_empty():continue
		best=d
		winner=a
	return winner

func host_step():
	if not g.lan.hosting:return
	for i in spots.size():
		var spot:=spots[i]
		if g.elapsed<spot.ready:continue
		var a=_nearest(spot,i)
		if not a:
			if not spot.available:_show_state(i,0)
			continue
		var before:float=a.hp if spot.heal else a.charge
		if spot.heal:a.restore(HP)
		else:a.gain(ULT)
		var gain:float=(a.hp if spot.heal else a.charge)-before
		spot.ready=g.elapsed+COOLDOWN
		# 0 means available. A claim carries the displayed gain (5 bits),
		# hero (2 bits), and a toggle for a repeat claim on the respawn tick.
		spot.toggle^=128
		_show_state(i,spot.toggle|(a.kind<<5)|maxi(1,roundi(gain)))

func capture()->PackedByteArray:
	return _state.duplicate()

func receive(data:PackedByteArray):
	if g.lan.hosting or data.size()!=spots.size() or data==_state:return
	for i in data.size():
		if _state[i]!=data[i]:_show_state(i,data[i])

func _show_state(i:int,value:int):
	_state[i]=value
	var spot:=spots[i]
	spot.available=value==0
	spot.node.visible=spot.available
	if spot.available:return
	var words:="+%d %s"%[value&31,"HP" if spot.heal else "ULT"]
	if g.cam.position.distance_squared_to(spot.at)<900.:
		g.fx.burst(spot.at+Vector3.UP,spot.color,8)
		g.fx.tag(spot.at+Vector3.UP*2.2,words,spot.color)
	if ((value>>5)&3)==g.kind:
		_message=words
		_until=g.elapsed+1.2
		g.fx.audio("loot",-2.,1. if spot.heal else 1.24)

func banner()->String:
	return _message if g and g.elapsed<_until else ""

func view():
	var eye:Vector3=g.cam.position
	for spot in spots:
		if not spot.available or eye.distance_squared_to(spot.at)>4900.:continue
		var beacon=spot.node.beacon
		if spot.heal:beacon.rotation.y=g.elapsed*1.9
		beacon.position.y=.85+sin(g.elapsed*3.1+spot.at.x)*.13
