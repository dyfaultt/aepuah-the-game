extends Node3D
## One reserved trail for the local player, plus three nearby rivals.
## Drawers survive round changes and can be rebound to any of the rigs.
const INK = preload("res://afterimages.gdshader")
const LIFETIME := .31
const CAPACITY := 6
const ROLL_INTERVAL := .077
const AIR_INTERVAL := .060
const BOT_TRAILS := 3

class Trail:
	var actor_id := 0
	var sources: Array[MeshInstance3D] = []
	var poses: Array[MultiMesh] = []
	var ink := ShaderMaterial.new()
	var slot := 0
	var count := 0
	var delay := 0.0
	var last_dodge := 0.0
	var last_stamp := -1.0

	func retire():
		for poses_mesh in poses:poses_mesh.visible_instance_count=0
		slot=0
		count=0
		delay=0.
		last_dodge=0.
		last_stamp=-1.

var trails := {}
var slots: Array[Trail] = []
var clock := 0.0
var game: Node

func _ready() -> void:
	game = get_node("../../..")
	for i in 1+BOT_TRAILS:
		var trail := Trail.new()
		trail.ink.shader = INK
		trail.ink.set_shader_parameter("lifetime", LIFETIME)
		# Preallocate articulated drawers before the first busy dodge.
		_ensure_capacity(trail,13)
		slots.append(trail)

func _ensure_capacity(trail:Trail,amount:int):
	while trail.poses.size()<amount:
		var poses := MultiMesh.new()
		poses.transform_format = MultiMesh.TRANSFORM_3D
		poses.use_custom_data = true
		poses.instance_count = CAPACITY
		poses.visible_instance_count = 0
		var drawer := MultiMeshInstance3D.new()
		drawer.multimesh = poses
		drawer.material_override = trail.ink
		drawer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drawer.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(drawer)
		trail.poses.append(poses)

func reset():
	clock=0.
	for trail in slots:
		trail.retire()
		trail.sources=[]
		trail.actor_id=0
	trails.clear()

func _bind(actor) -> Trail:
	var trail: Trail
	if actor==game.player:
		trail=slots[0]
	else:
		for i in range(1,slots.size()):
			if slots[i].count==0:
				trail=slots[i]
				break
	if trail==null:return null
	trails.erase(trail.actor_id)
	trail.actor_id=actor.get_instance_id()
	trail.ink.set_shader_parameter("tint", actor.color)
	trail.sources=actor.model._meshes
	# Only the articulated meshes, excluding weapons, UI and collision nodes.
	_ensure_capacity(trail,trail.sources.size())
	for i in trail.sources.size():
		trail.poses[i].mesh=trail.sources[i].mesh
	trails[trail.actor_id] = trail
	return trail

# Called immediately after posing the avatar. Joint transforms are frozen
# when sampled, even if the actor changes direction before the next tick.
func sample(actor, dt: float) -> void:
	var flip:bool=actor.gainer_time>0.
	if (actor.dodge<=0. and not flip) or not actor.is_visible_in_tree() or game.mode=="pause":return
	if actor!=game.player:
		var camera := get_viewport().get_camera_3d()
		if camera and (camera.global_position.distance_squared_to(actor.global_position)>18.*18.
			or not camera.is_position_in_frustum(actor.global_position+Vector3.UP)):return
	var trail: Trail = trails.get(actor.get_instance_id())
	if trail == null:
		trail = _bind(actor)
		if trail==null:return
	if actor.dodge > trail.last_dodge or clock - trail.last_stamp > LIFETIME:
		trail.delay = 0.
	trail.last_dodge = actor.dodge
	trail.delay -= dt
	if trail.delay > .00001: return
	var air: bool = actor.air_dash or flip
	trail.delay += (AIR_INTERVAL if air else ROLL_INTERVAL) * (1. if actor==game.player else 1.45)
	trail.last_stamp = clock
	trail.ink.set_shader_parameter("clock", clock)
	trail.count = mini(CAPACITY, trail.count + 1)
	var inverse := global_transform.affine_inverse()
	for i in trail.sources.size():
		var part := trail.sources[i]
		var poses := trail.poses[i]
		var stamp := Color(clock, 2. if flip else float(air), float(actor.model.trail_visible(part)), 1.)
		poses.set_instance_transform(trail.slot, inverse * part.global_transform)
		poses.set_instance_custom_data(trail.slot, stamp)
		if poses.visible_instance_count < trail.count:
			poses.visible_instance_count = trail.count
	trail.slot = (trail.slot + 1) % CAPACITY

func _physics_process(dt: float) -> void:
	if game.mode=="pause":return
	clock += dt
	for trail in slots:
		if trail.count == 0: continue
		if clock - trail.last_stamp >= LIFETIME:
			trail.retire()
		else:
			trail.ink.set_shader_parameter("clock", clock)
