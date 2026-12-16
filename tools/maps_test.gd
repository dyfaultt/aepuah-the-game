extends SceneTree
## Verify the actual imported textures and shader bindings, including mixed teams.
const Rig=preload("res://avatar.gd")
var failures:=[]
var checks:=0

func _initialize(): call_deferred("run")

func expect(ok:bool,context:String):
	checks+=1
	if not ok: failures.append(context)

func run():
	for i in 4:
		var actor:=Rig.new()
		root.add_child(actor)
		actor.setup(i)
		var mesh:ArrayMesh=actor.joints.Head.mesh
		var raw=mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
		expect(raw is PackedFloat32Array and raw.size()==mesh.surface_get_array_len(0)*2,"missing face UVs %d"%i)
		var shader:ShaderMaterial=actor.joints.Torso.material_override
		var shirt:StandardMaterial3D=actor.joints.Torso.mesh.surface_get_material(0)
		var face:StandardMaterial3D=actor.joints.Head.mesh.surface_get_material(0)
		var tag:=shirt.resource_name.trim_prefix("Shirt_")
		expect(tag.ends_with(str(i)) and tag.length()==2, "wrong print %d"%i)
		expect(face.resource_name=="Complexion_"+tag, "head mismatch %d"%i)
		expect(shader.get_shader_parameter("graphic")==tag.begins_with("C"), "style mismatch %d"%i)
		expect(shader==actor.joints.Head.material_override, "different shader %d"%i)
		for name in ["face_map","textile","relief","garment"]:
			var t:Texture2D=shader.get_shader_parameter(name)
			var size:=1024 if name=="garment" else 512
			expect(t!=null and t.get_width()==size and t.get_height()==size, "missing or incorrectly sized %d %s"%[i,name])
		expect(shader.get_shader_parameter("garment")==shirt.albedo_texture, "wrong albedo %d"%i)
		expect(shader.get_shader_parameter("face_map")==face.albedo_texture, "wrong complexion %d"%i)
		actor.free()
	print("MAPS CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
