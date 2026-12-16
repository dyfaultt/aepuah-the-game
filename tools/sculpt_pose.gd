extends SceneTree
## Read a repeatable portrait pose directly from the game controllers.
## The Blender studio uses it only as a preview, after GLB export.
const Rig=preload("res://avatar.gd")

func _initialize():
	call_deferred("capture")

func part(node:Node3D)->Dictionary:
	var t:=node.position
	var q:=node.quaternion
	var s:=node.scale
	return {"pos":[t.x,-t.z,t.y],"rot":[q.w,q.x,-q.z,q.y],"scale":[s.x,s.z,s.y]}

func capture():
	var poses:=[]
	for i in 4:
		var mark:=Node3D.new()
		root.add_child(mark)
		var actor:=Rig.new()
		mark.add_child(actor)
		actor.setup(i)
		actor.phase=0.
		actor.breath=[.79,1.12,2.2,2.54][i]
		actor._blink_time=2.
		actor.allow_idle=false
		actor.pose(0.,0.,true,"show" if i in [0,1] else "idle",0.)
		var pose:={"Body":part(actor.body),"Root":part(actor._rig)}
		for key in actor.joints:
			var obj:MeshInstance3D=actor.joints[key]
			var data:=part(obj)
			if obj.get_blend_shape_count()>0:data["grip"]=obj.get_blend_shape_value(0)
			pose[key]=data
		poses.append(pose)
		mark.queue_free()
	var path:=OS.get_cmdline_user_args()[0]
	var out:=FileAccess.open(path,FileAccess.WRITE)
	if not out:
		push_error("Cannot write "+path)
		quit(1)
		return
	out.store_string(JSON.stringify(poses,"  ",true,true))
	out.close()
	print("POSES ",poses.size())
	quit()
