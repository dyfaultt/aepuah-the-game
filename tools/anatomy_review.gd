extends "res://studio_review.gd"

## Same camera, rotations, joint origins and lights in each version.
## Run in the review copy of the project, alongside studio_review.gd.
var output:String
var actor:Rig
var pivot:Node3D

func tile(sheet:Image,i:int,cols:int,w:int,h:int):
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	var width:=int(float(w)*im.get_height()/h)
	var cell:=im.get_region(Rect2i((im.get_width()-width)/2,0,width,im.get_height()))
	cell.resize(w,h,Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(cell,Rect2i(0,0,w,h),Vector2i(i%cols*w,i/cols*h))

func save(sheet:Image,name:String):
	var path:=output.path_join(label+"-"+name+".jpg")
	if sheet.save_jpg(path,.982)!=OK:
		push_error("Failed to save "+path)
		quit(1)
		return
	print("SAVED ",path)

func align():
	actor.pose(0.,0.,true,"idle",0.)
	actor.body.position=Vector3.ZERO
	actor.body.quaternion=Quaternion.IDENTITY
	for n in 12: actor._bones[n].quaternion=Quaternion.IDENTITY
	for i in 2:
		var s:=float(2*i-1)
		actor._bones[Rig.ARM+i].quaternion=Quaternion.from_euler(Vector3(-.07,-s*.08,s*.13))
		actor._bones[Rig.FORE+i].quaternion=Quaternion(Vector3.RIGHT,.19)
		actor._bones[Rig.THIGH+i].quaternion=Quaternion(Vector3.BACK,s*.059)
		actor._bones[Rig.FOOT+i].quaternion=Quaternion.from_euler(Vector3(0.,-s*.138,-s*.059))
	preload("res://garment_fit.gd").apply(actor._bones)

func bends():
	var sheet:=Image.create_empty(4*338,2*358,false,Image.FORMAT_RGB8)
	for row in 2:
		actor._bones[Rig.ARM].visible=row==0
		actor._bones[Rig.THIGH].visible=row==1
		var joint:=Rig.FORE if row==0 else Rig.SHIN
		for i in 4:
			var bend:float=[.09,.88,1.56,2.15][i]*(1 if row==0 else -1)
			actor._bones[joint].quaternion=Quaternion(Vector3.RIGHT,bend)
			actor._bones[joint-2].quaternion=Quaternion.from_euler(Vector3(-.42*bend,0.,-.106))
			preload("res://garment_fit.gd").apply(actor._bones)
			pivot.rotation.y=PI+[.36,1.17,1.57,2.12][i]
			var middle:=actor._bones[joint].global_position
			shot(middle,1.31 if row==0 else 1.64,22.)
			await tile(sheet,row*4+i,4,338,358)
	save(sheet,"bends")

func portrait_views():
	var sheet:=Image.create_empty(4*375,478,false,Image.FORMAT_RGB8)
	for i in 4:
		var head:=actor._bones[Rig.HEAD]
		actor.pose(0.,0.,true,"idle",0.)
		for helper in actor._helpers:helper.hide()
		head.set_instance_shader_parameter(&"pressure",Vector4(0.,0.,0.,-1. if i in [0,3] else 0.))
		head.set_instance_shader_parameter(&"blink",0.)
		for n in [Rig.TORSO,Rig.HEAD]:actor._bones[n].quaternion=Quaternion.IDENTITY
		pivot.rotation.y=PI+[0.,0.,-.69,1.39][i]
		var center:=head.global_transform*Vector3(0.,.105,-.005)
		shot(center,1.11*actor._height,21.9)
		await tile(sheet,i,4,375,478)
	save(sheet,"face")

func review():
	var args:=OS.get_cmdline_user_args()
	output=args[0]
	DirAccess.make_dir_recursive_absolute(output)
	root.msaa_3d=Viewport.MSAA_4X
	root.mesh_lod_threshold=.46
	studio()
	pivot=Node3D.new()
	root.add_child(pivot)
	for slot in 4:
		seed(75221+slot)
		label=args[1]+str(slot)
		actor=Rig.new()
		pivot.add_child(actor)
		actor.setup(slot)
		actor.phase=0.
		actor.breath=.81
		actor._blink_time=1.53
		actor.allow_idle=false
		align()
		if slot==3:actor.joints.Laptop.hide()
		if slot==2:actor._aura.hide()
		for helper in actor._helpers:helper.hide()
		for frame in 3:await process_frame
		var neutral:=Image.create_empty(4*397,794,false,Image.FORMAT_RGB8)
		for i in 4:
			pivot.rotation.y=PI+[.0,.61,1.57,3.22][i]
			shot(Vector3(0.,1.014,0.),10.98,11.6)
			await tile(neutral,i,4,397,794)
		save(neutral,"figure")
		for n in actor._meshes:
			if n not in [actor._bones[Rig.TORSO],actor._bones[Rig.ARM],actor._bones[Rig.FORE],actor._bones[Rig.THIGH],actor._bones[Rig.SHIN]]:n.hide()
		actor._bones[Rig.TORSO].layers=2
		camera.cull_mask=1
		await bends()
		actor._bones[Rig.TORSO].layers=1
		for n in actor._meshes:
			n.visible=n in [actor._bones[Rig.TORSO],actor._bones[Rig.HEAD]]
		await portrait_views()
		actor.queue_free()
		await process_frame
	quit()
