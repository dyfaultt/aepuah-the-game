extends SceneTree
## Headless checks for the 24-fighter visual pool. Combat rules are tested
## separately, here the animated skin must stay aligned with contact points.
const AVATAR=preload("res://avatar.gd")
const DIGITS:=[63,6,91,79,102,109,125,7,127,111]
const DT:=1./60.
var checks:=0
var errors:=[]
var skins:={}
var kits:={}

func expect(ok:bool,detail:String):
	checks+=1
	if not ok and detail not in errors:
		errors.append(detail)
		push_error(detail)

func _initialize():
	call_deferred("run")

func check_kit(actor,slot:int,style:int):
	var rig=actor._skin
	var display:MeshInstance3D=rig.display
	var mesh:ArrayMesh=display.mesh
	var kit:Vector4=display.get_instance_shader_parameter(&"kit")
	var bits:=int(kit.w)
	var number:=10*DIGITS.find(bits&127)+DIGITS.find((bits>>7)&127)
	expect(number==slot+1,"wrong shirt number at slot "+str(slot))
	var color:=Vector3(kit.x,kit.y,kit.z)
	expect(not kits.has(color),"duplicate jersey color")
	kits[color]=number
	expect(display.is_visible_in_tree(),"hidden rookie")
	expect(mesh.get_surface_count()==1,"rookie must be one surface")
	if skins.has(style):
		expect(skins[style]==mesh,"duplicate mesh for jersey "+str(style))
	else:
		skins[style]=mesh
		var surface:Dictionary=mesh.get("_surfaces")[0]
		expect(surface.get("lods",[]).size()>=4,"missing mesh detail levels")
		var data:=mesh.surface_get_arrays(0)
		var ids:PackedInt32Array=data[Mesh.ARRAY_BONES]
		var weights:PackedFloat32Array=data[Mesh.ARRAY_WEIGHTS]
		var v:=0
		for i in actor._bones.size():
			var source:ArrayMesh=actor._bones[i].mesh
			for vertex in source.surface_get_array_len(0):
				if ids[v]!=i or weights[v]!=1. or weights[v+1]+weights[v+2]+weights[v+3]!=0.:
					expect(false,"incorrect rigid bone weights")
					return
				v+=4
		var tags:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
		var segments:=0
		for tag in tags:
			if tag.y>0.:segments+=1
		expect(segments==112,"missing front or back number panels")
	for part in actor._bones:
		expect(not part.is_visible_in_tree() and actor.trail_visible(part),"duplicate body or missing trail")

func check_cast_mesh(actor):
	# glTF flips V, so check the actual imported tags used by garment_fit.
	const SECTIONS:=[6.,0.,1.,2.,4.,4.,3.,3.,5.,5.,0.,0.]
	for i in actor._bones.size():
		var mesh:ArrayMesh=actor._bones[i].mesh
		var label: String=actor._bones[i].name
		expect(mesh.get_surface_count()==1,"extra material on "+label)
		var data:=mesh.surface_get_arrays(0)
		var uv:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
		var valid:=not uv.is_empty()
		for tag in uv:
			if not is_equal_approx(tag.y,SECTIONS[i]):
				valid=false
				break
		expect(valid,"incorrect joint label on "+label)
		if i==AVATAR.HEAD:
			var combed:=false
			var lids:=0
			if data[Mesh.ARRAY_TEX_UV2]!=null:
				for sample in data[Mesh.ARRAY_TEX_UV2]:
					if sample.x<-.2:lids+=1
					if sample.y>.05 and sample.x>1.:
						combed=true
			expect(combed,"missing hair direction on "+label)
			expect(lids>100,"missing eyelid motion on "+label)

func check_gestures(actor):
	var head:MeshInstance3D=actor._bones[AVATAR.HEAD]
	actor._blink_time=.128
	actor.pose(DT,0.,true,"idle",0.)
	expect(head.get_instance_shader_parameter(&"blink")>.95,"eyes did not close")
	for i in 9:actor.pose(DT,0.,true,"idle",0.)
	expect(head.get_instance_shader_parameter(&"blink")==0.,"eyes did not reopen")
	for side in 2:
		var fore:MeshInstance3D=actor._bones[AVATAR.FORE+side]
		if side==1 and actor.kind==1:
			expect(fore.get_blend_shape_count()==0,"microphone grip must stay fixed")
			continue
		expect(fore.find_blend_shape_by_name("Grip")==0,"missing Grip shape")
		actor.pose(0.,0.,true,"hit",.5)
		expect(fore.get_blend_shape_value(0)==1.,"open hand during a strike")
		actor.pose(DT,0.,true,"idle",0.)
		expect(fore.get_blend_shape_value(0)>.5,"fingers snapped open")
		actor.pose(0.,0.,true,"idle",0.)
		expect(fore.get_blend_shape_value(0)<.3,"fist still closed at rest")
		if actor.kind==3:
			var palm:Vector3=fore.global_basis.x.normalized()*(1. if side==0 else -1.)
			expect(palm.dot(Vector3.DOWN)>.78,"palm turned away from the keyboard")
	actor.setup(actor.kind)

func check_braeden_aura(actor):
	if actor.kind!=2:
		expect(actor._aura==null and actor._scent==null,"Braeden effects on another fighter")
		return
	var aura:MultiMeshInstance3D=actor._aura
	expect(aura.get_parent()==actor and aura.is_visible_in_tree(),"missing idle aura")
	expect(aura.multimesh.instance_count>0,"missing dust")
	expect(aura.find_children("*","MeshInstance3D",false,false).size()==1,"missing fly swarm")
	actor.pose(DT,0.,true,"show",0.)
	expect(actor._scent.is_visible_in_tree() and aura.is_visible_in_tree(),"missing roster effects")
	for speed in [0.,2.,3.4,3.5,9.,3.,0.]:
		actor.pose(DT,speed,true,"run" if speed>0. else "idle",0.)
		expect(aura.is_visible_in_tree() and not actor._scent.visible,"aura changed at speed "+str(speed))
	actor.pose(DT,0.,false,"idle",0.)
	expect(aura.is_visible_in_tree(),"lost aura on jump")
	actor.setup(2)
	expect(actor._aura==aura and aura.is_visible_in_tree(),"aura was rebuilt or hidden on retry")

func check_pose(actor):
	for action in ["run","hit","cast","block","dodge","airdash","parried","intro"]:
		for stage in 4:
			actor.combo_stage=stage
			actor.skill=stage%3
			actor.pose(DT,4.,action!="airdash",action,.43)
			expect(actor.prior==action and actor.hand_global().is_finite(),"invalid pose "+action)
			if actor.kind==2:
				expect(actor._aura.is_visible_in_tree() and not actor._scent.visible,"wrong aura during "+action)
			if not actor._skin:continue
			for i in actor._bones.size():
				var visible=actor._skin.global_transform*actor._skin.get_bone_global_pose(i)
				expect(visible.is_equal_approx(actor._bones[i].global_transform),"skin drift during "+action)

func check_cadence(actor):
	for distance in [5,22,40,60]:
		actor.set_distance(distance*distance)
		var count:=0
		for frame in 16:
			var before=actor.breath
			actor.pose(DT,5.,true,"run",0.)
			if before!=actor.breath:count+=1
		expect(count=={5:16,22:8,40:4,60:2}[distance],"incorrect cadence at "+str(distance))
	var before=actor.breath
	actor.set_distance(120.*120.)
	actor.pose(DT,5.,true,"run",0.)
	expect(not actor.visible and actor.breath==before,"culled rig is still animating")
	actor.set_distance(0.)
	actor.pose(DT,5.,true,"run",0.)
	expect(actor.visible and actor.breath!=before,"close rig did not resume")

func run():
	seed(1205)
	for slot in 24:
		var style:=slot if slot<4 else 4+slot%4
		var actor=AVATAR.new()
		root.add_child(actor)
		actor.setup(style)
		if slot>=4:
			actor.set_variant((slot-4)/4)
			check_kit(actor,slot,style)
		else:
			check_cast_mesh(actor)
			check_gestures(actor)
		check_braeden_aura(actor)
		check_pose(actor)
		check_cadence(actor)
		var body=actor.body
		var skin=actor._skin
		actor.ink()
		actor.hurt()
		actor.set_distance(10000.)
		actor.setup(style)
		expect(actor.body==body and actor._skin==skin,"rig was rebuilt during reset")
		expect(actor.visible and actor.prior=="idle" and actor._ouch==0. and actor._line==null,"stale pooled state")
		if style==0:
			expect(not actor.rope.visible and not actor._bar.visible,"stale props on reset")
			actor.set_distance(10000.)
			actor.combo_stage=3
			actor.pose(DT,0.,true,"hit",.28)
			expect(actor._bar.visible and actor.barbell_origin().is_finite(),"culled release point")
	expect(skins.size()==4 and kits.size()==20,"invalid rookie pool")
	await process_frame
	print("AVATAR CHECKS ",checks," failed ",errors)
	quit(0 if errors.is_empty() else 1)
