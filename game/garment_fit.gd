extends RefCounted

## Two mesh instances share each elbow or knee rotation. The waist and
## shoulders ease into the parent orientation near their attachment points.
## Gameplay contacts and props keep the exact IK transforms.
const HINGES:=[4,5,8,9]
const MOUNTS:=[0,2,3,6,7]

static func rotation(bone:MeshInstance3D)->Vector4:
	var q:=bone.quaternion
	if q.w<0.:q=-q
	return Vector4(q.x,q.y,q.z,q.w)

static func apply(bones:Array[MeshInstance3D])->void:
	for child in HINGES:
		var hinge:=rotation(bones[child])
		bones[child-2].set_instance_shader_parameter(&"hinge",hinge)
		bones[child].set_instance_shader_parameter(&"hinge",hinge)
	for joint in MOUNTS:
		bones[joint].set_instance_shader_parameter(&"mount",rotation(bones[joint]))
