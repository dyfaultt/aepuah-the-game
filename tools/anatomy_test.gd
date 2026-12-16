extends SceneTree
## Exercise both sides of each elbow and knee after Godot imports the GLBs.
## The animated skin relies on matching sections around the child pivot.
const Rig=preload("res://avatar.gd")
var failures:=[]
var checks:=0

func expect(ok:bool,detail:String):
	checks+=1
	if not ok and detail not in failures:failures.append(detail)

func edge(mesh:Mesh,offset:Vector3)->Array:
	var data:=mesh.surface_get_arrays(0)
	var p:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var tint:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var points:=[]
	for i in p.size():
		var local:=p[i]-offset
		if absf(local.y)<.00003:
			points.append([local,n[i],tint[i]])
	return points

func check_pair(rig:Rig,child:int):
	var lower:=rig._bones[child]
	var upper:=rig._bones[child-2]
	var label:="%d %s "%[rig._model_index,Rig.PARTS[child]]
	var a:=edge(upper.mesh,lower.position)
	var b:=edge(lower.mesh,Vector3.ZERO)
	expect(a.size()>=24 and a.size()==b.size(),label+"missing section")
	for v in a:
		var best:=.001
		var match_index:=-1
		for i in b.size():
			var dist:float=v[0].distance_to(b[i][0])
			if dist<best:
				best=dist
				match_index=i
		expect(best<.00008,label+"separated rim")
		if match_index<0:continue
		var w=b[match_index]
		expect(v[1].dot(w[1])>.9995,label+"discontinuous surface normals")
		expect(v[2].is_equal_approx(w[2]),label+"discontinuous tint")
		b.remove_at(match_index)
	expect(b.is_empty(),label+"extra rim vertices")

func _initialize():
	call_deferred("run")

func run():
	var rig:=Rig.new()
	root.add_child(rig)
	for slot in 4:
		rig.setup(slot)
		for child in [Rig.FORE,Rig.FORE_R,Rig.SHIN,Rig.SHIN_R]:
			check_pair(rig,child)
	print("ANATOMY CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
