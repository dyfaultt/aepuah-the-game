extends SceneTree
func _initialize():call_deferred("run")
func run():
	seed(345123)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.hud.hide()
	var c=g.campus
	var seen:={}
	for group in c.get_children():
		if not group is MultiMeshInstance3D or not (group.name.begins_with("spray") or group.name.begins_with("bloom") or group.name.begins_with("lance") or group.name.begins_with("s_")):continue
		var mm=group.multimesh
		for j in mm.instance_count:
			var world:Transform3D=group.global_transform*mm.get_instance_transform(j)
			if world.origin.y<.6 or world.origin.y>15.:continue
			for id in c.rooms.sites:
				var site=c.rooms.sites[id]
				var bounds:AABB=world*mm.mesh.get_aabb()
				if site.aabb.size.y<.5 or not site.aabb.grow(-.23).intersects(bounds):continue
				var over:Vector3=site.aabb.intersection(bounds).size
				if minf(over.x,over.z)<.12:continue
				var label=id+" "+str(group.name).get_slice("_block",0)
				if not seen.has(label):seen[label]=[0,0.,Vector3.ZERO,Vector3.ZERO]
				seen[label][0]+=1
				if seen[label][1]<minf(over.x,over.z):
					seen[label][1]=minf(over.x,over.z)
					seen[label][2]=site.frame.affine_inverse()*world.origin
					seen[label][3]=bounds.size
	for id in seen:print("GROWTH ",id," ",seen[id])
	g.queue_free()
	await process_frame
	quit()
