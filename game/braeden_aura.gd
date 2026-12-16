extends MultiMeshInstance3D
## A cosmetic cloud and fly swarm. Neither is tied to attack timers or gait.
const PUFFS:=36
const FLECKS:=54
static var haze:MultiMesh

static func _build()->MultiMesh:
	var card:=QuadMesh.new()
	var paint:=ShaderMaterial.new()
	paint.shader=preload("res://braeden_dust.gdshader")
	card.material=paint
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=card
	batch.instance_count=PUFFS+FLECKS
	batch.custom_aabb=AABB(Vector3(-1.1,-.3,-1.1),Vector3(2.2,2.3,2.2))
	# Stagger the puffs around his feet without consuming match randomness.
	var rng:=RandomNumberGenerator.new()
	rng.seed=9731
	for i in batch.instance_count:
		batch.set_instance_transform(i,Transform3D.IDENTITY)
		var angle:=fmod(i*.618034,1.)
		var age:=fmod(i*.227+rng.randf()*.08,1.)
		batch.set_instance_custom_data(i,Color(angle,age,rng.randf(),float(i>=PUFFS)))
	return batch

func _init():
	if not haze:haze=_build()
	multimesh=haze
	visibility_range_end=35.
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	preload("res://braeden_swarm.gd").create(self)
