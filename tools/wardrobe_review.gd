extends "res://studio_review.gd"
## Standalone review copy uses tools/cast_review.gd as studio_review.gd.
## Sample 60 Hz poses on the same frames, independent of GPU timing.
var pivot:Node3D
var actor:Rig
var out_dir:String
var slot:int
var timeline:=[0,33,71,102,134,156,171,187,205,217,240,257,273,286,309,335,357,385,404,432]
var direction:=0.

func expose():
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im

func save(im:Image,key:String):
	var path:=out_dir.path_join(label+"-"+key+".jpg")
	if im.save_jpg(path,.975)!=OK:push_error("Failed "+path)

func sheet(cols:int,rows:int,width:int,height:int) -> Image:
	return Image.create_empty(cols*width,rows*height,false,Image.FORMAT_RGB8)

func tile(to:Image,source:Image,index:int,cols:int,w:int,h:int):
	var frame:=source.get_region(Rect2i((source.get_width()-w*source.get_height()/h)/2,0,w*source.get_height()/h,source.get_height()))
	frame.resize(w,h,Image.INTERPOLATE_LANCZOS)
	to.blit_rect(frame,Rect2i(0,0,w,h),Vector2i(index%cols*w,index/cols*h))

func stills():
	var fabric:=sheet(3,1,540,700)
	var legs:=sheet(3,1,470,570)
	var heads:=sheet(3,1,460,500)
	for i in 3:
		pivot.rotation.y=PI+[-.23,1.02,3.45][i]
		actor.pose(0.,0.,true,"idle" if i!=1 else "show",0.)
		shot(Vector3(0.,1.755*actor._height,0.),1.82*actor._height,21.6)
		tile(heads,await expose(),i,3,460,500)
		shot(Vector3(0.,1.215*actor._height,0.),2.39*actor._height,21.6)
		tile(fabric,await expose(),i,3,540,700)
		shot(Vector3(0.,.57*actor._height,0.),2.83*actor._height,24.3)
		tile(legs,await expose(),i,3,470,570)
	save(fabric,"cloth")
	save(heads,"head")
	save(legs,"legs")
	pivot.rotation.y=PI
	actor.pose(0.,2.,true,"run",0.)
	shot(Vector3(0.,1.235*actor._height,0.),2.51*actor._height,21.6)
	save(await expose(),"chest")

func advance(f:int):
	var dt:=1./60.
	var speed:=0.
	var grounded:=true
	var action:="idle"
	var progress:=0.
	if f>=72 and f<229:
		speed=(2.2*smoothstep(72.,88.,f)+6.26*smoothstep(111.,131.,f))*(1.-smoothstep(206.,229.,f))
		action="run"
	if f>=252 and f<289:
		var time:=(f-252.)/60.
		actor.vertical_speed=5.55-18.*time
		pivot.position.y=maxf(0.,5.55*time-9.*time*time)
		grounded=false
		speed=3.8
		action="run"
	else:
		pivot.position.y=0.
		actor.vertical_speed=0.
	if f>=335 and f<368:
		action="hit"
		progress=(f-335.)/32.
	if f>=389:action="show"
	direction=PI+.36+1.18*smoothstep(87.,135.,f)-2.84*smoothstep(149.,196.,f)+.97*smoothstep(223.,244.,f)
	pivot.rotation.y=direction
	actor.step_vec=Vector3.FORWARD*speed
	actor.pose(dt,speed,grounded,action,progress)

func figure():
	# A common, neutral stance removes pose and prop differences. Keep the
	# actual body scale, pivots and skin in all three views.
	actor.pose(0.,0.,true,"idle",0.)
	if slot==3:actor.joints.Laptop.hide()
	if slot==2 and actor.get("_aura"):actor._aura.hide()
	actor.body.position=Vector3.ZERO
	actor.body.quaternion=Quaternion.IDENTITY
	for n in 12:actor._bones[n].quaternion=Quaternion.IDENTITY
	for i in 2:
		var s:=float(2*i-1)
		actor._bones[Rig.ARM+i].quaternion=Quaternion.from_euler(Vector3(-.07,-s*.08,s*.125))
		actor._bones[Rig.FORE+i].quaternion=Quaternion(Vector3.RIGHT,.197)
		actor._bones[Rig.THIGH+i].quaternion=Quaternion(Vector3.BACK,s*.065)
		actor._bones[Rig.FOOT+i].quaternion=Quaternion.from_euler(Vector3(0.,-s*.138,-s*.065))
	preload("res://garment_fit.gd").apply(actor._bones)
	var poses:=sheet(4,1,410,806)
	for i in 4:
		pivot.rotation.y=PI+[0.,.7,1.57,3.29][i]
		shot(Vector3(0.,1.026,0.),11.4,11.2)
		tile(poses,await expose(),i,4,410,806)
	save(poses,"figure")
	if slot==2 and actor.get("_aura"):actor._aura.show()

func reset_stride():
	actor.setup(slot)
	actor.phase=0.
	actor.breath=.81
	actor._blink_time=1.53

func stride_study():
	var sequence:=sheet(5,3,320,425)
	var idx:=0
	for f in 206:
		advance(f)
		if f not in [134,138,142,146,150,158,164,170,176,182,188,192,196,200,204]:continue
		shot(Vector3(0.,1.07,0.),5.15,24.)
		tile(sequence,await expose(),idx,5,320,425)
		idx+=1
	save(sequence,"run")
	print("RUN ",label)

func knees():
	# Sample the two most raised knees from above at both sides of the
	# runner. The overhead view exposes contact hidden by the far sleeve.
	var peak:=[0,0]
	var highest:=[0.,0.]
	for f in 198:
		advance(f)
		if f<130:continue
		for side in 2:
			var height:=actor._bones[Rig.SHIN+side].global_position.y
			if height>highest[side]:
				peak[side]=f
				highest[side]=height
	var views:=sheet(4,2,400,339)
	reset_stride()
	for f in 201:
		advance(f)
		for side in 2:
			if absi(f-peak[side])>2:continue
			var s:=float(2*side-1)
			var hip:Vector3=actor._bones[Rig.THIGH+side].global_position
			var middle:Vector3=hip+pivot.basis*Vector3(0.,-.012,-.205)
			for i in 4:
				if f-peak[side]!=[-2,0,0,2][i]:continue
				camera.position=middle+pivot.basis*Vector3(s*[.66,1.16,.27,1.46][i],1.02,[-1.55,-1.2,-1.71,-.834][i])
				camera.look_at(middle)
				camera.fov=21.2
				tile(views,await expose(),side*4+i,4,400,339)
	save(views,"knees")
	print("KNEE ",label," ",peak)

func lineup():
	# A fixed group portrait uses the live poses and each rig's actual scale.
	# The two inside actors are half a step closer to the camera.
	for i in 4:
		var mark:=Node3D.new()
		root.add_child(mark)
		mark.position=Vector3((i-1.5)*.942,0.,[-.13,.065,.144,-.11][i])
		mark.rotation.y=PI+[.237,.128,-.123,-.38][i]
		var person:=Rig.new()
		mark.add_child(person)
		person.setup(i)
		person.phase=0.
		person.breath=[.76,1.96,1.24,2.67][i]
		person._blink_time=2.
		var action:="show" if i==0 else "idle"
		for n in 41:
			person.pose(1./60.,0.,true,action,0.)
		actors.append(person)
	shot(Vector3(0.,1.006,0.),6.22,21.9)
	for frame in 4:await expose()
	save(await expose(),"lineup")
	for i in 4:
		var person:=actors[i]
		var mark:=person.get_parent_node_3d()
		mark.position.x=[-1.547,-.536,.47,1.747][i]
		mark.rotation.y=PI+[.224,.11,-.12,-.20][i]
		person.breath=[1.14,.25,2.44,3.35][i]
		person.pose(0.,0.,true,"show",0.)
	shot(Vector3(.025,1.023,0.),7.08,21.9)
	save(await expose(),"poses")
	# Keep a portrait camera at the same distance from both versions
	# of each face. Match head height without scaling the faces to fit.
	var portraits:=sheet(4,1,530,665)
	for person in actors:person.hide()
	for i in 4:
		var person:=actors[i]
		person.show()
		var mark:=person.get_parent_node_3d()
		mark.position=Vector3.ZERO
		mark.rotation.y=PI+[.19,.20,-.25,-.23][i]
		person.breath=[.66,1.94,.26,.83][i]
		person.pose(0.,0.,true,"show",0.)
		var head:Transform3D=person._bones[Rig.HEAD].global_transform
		var center:=head*Vector3(0,.076,-.026)
		for helper in person._helpers:helper.hide()
		shot(center,1.44*person._height,21.6)
		tile(portraits,await expose(),i,4,530,665)
		person.hide()
	save(portraits,"portraits")
	print("LINEUP ",label)
	quit()

func review():
	var args:=OS.get_cmdline_user_args()
	slot=int(args[0])
	label=args[1]
	out_dir=args[2]
	DirAccess.make_dir_recursive_absolute(out_dir)
	seed(75221+slot)
	root.msaa_3d=Viewport.MSAA_4X
	root.mesh_lod_threshold=.52
	studio()
	if "lineup" in args:
		await lineup()
		return
	pivot=Node3D.new()
	root.add_child(pivot)
	actor=Rig.new()
	pivot.add_child(actor)
	actor.setup(slot)
	actor.phase=0.
	actor.breath=.81
	actor._blink_time=1.53
	if "stride" in args:
		await stride_study()
		quit()
		return
	if "knees" in args:
		await knees()
		quit()
		return
	if "film" in args:
		# Film the same 7.2 seconds of simulation at 30fps on both builds.
		shot(Vector3(0.,1.485,0.),3.46,24.)
		for n in 4:await expose()
		for f in 432:
			advance(f)
			if f%2:continue
			var wide:=smoothstep(48.,103.,f)*(1.-smoothstep(343.,410.,f))
			shot(Vector3(0,lerpf(1.445*actor._height,1.074,wide)+pivot.position.y*.81,0),lerpf(3.51*actor._height,6.17,wide),24.)
			save(await expose(),"%04d"%(f/2))
		# Then let the idle play out uninterrupted and follow with a
		# reverse three-quarter view of fabric braking with the runner.
		actor.setup(slot)
		actor.phase=0.
		actor.breath=.87
		actor._blink_time=1.83
		actor.pose(0.,0.,true,"idle",0.)
		pivot.rotation.y=PI+.2
		for f in 288:
			actor.pose(1./60.,0.,true,"idle",0.)
			if f%2:continue
			var widen:=smoothstep(87.,176.,f)
			var focus:=Vector3(0.,lerpf(1.51*actor._height,1.09,widen),0.)
			var az:float=-.51+.92*smoothstep(0.,283.,f)
			if slot==2:
				var orbit:=1.86*smoothstep(139.,267.,f)
				az+=orbit
				# The controller turns away. Carry the cyclorama around
				# with the camera without rotating the studio lights.
				backdrop.rotation.y=orbit
			camera.position=focus+Vector3.BACK.rotated(Vector3.UP,az)*lerpf(3.21,6.18,widen)
			camera.look_at(focus)
			camera.fov=24.
			save(await expose(),"%04d"%(216+f/2))
		backdrop.rotation.y=0.
		actor.setup(slot)
		actor.phase=0.
		actor.breath=.49
		for f in 206:
			var pace:=8.35*(1.-smoothstep(128.,168.,f))
			pivot.rotation.y=-.66+.93*smoothstep(73.,173.,f)
			actor.step_vec=Vector3.FORWARD*pace
			actor.pose(1./60.,pace,true,"run" if pace>0. else "idle",0.)
			if f<62 or f%2:continue
			shot(Vector3(0.,1.18*actor._height,0.),3.83,24.)
			save(await expose(),"%04d"%(360+(f-62)/2))
		print("FILM ",slot," ",label)
		quit()
		return
	await figure()
	if "figure" in args:
		print("STUDIO ",slot," ",label," ",out_dir)
		quit()
		return
	actor.setup(slot)
	actor.phase=0.
	actor.breath=.81
	actor._blink_time=1.53
	await stills()
	actor.setup(slot)
	actor.phase=0.
	actor.breath=.81
	actor._blink_time=1.53
	var mood:=sheet(3,2,410,332)
	var beats_face:=[6,63,159,290,341 if slot==0 else 353,427]
	var poses:=sheet(5,4,278,357)
	var stop:=sheet(5,3,252,307)
	var footfall:=[167,171,174,179,184,208,216,224,232,241,287,290,294,300,311]
	var changes:=sheet(3,2,410,325)
	var returning:=sheet(4,3,395,333)
	var arrive:=[232,234,236,238,240,242,299,302,305,308,311,316]
	var grips:=sheet(3,5,410,288)
	var focus:=[388,394,395,396,397,398,399,400,401,402,403,404,405,408,432]
	var transition:=[388,389,392,396,401,407]
	shot(Vector3(0,1.17,0),6.16,24.)
	for f in 433:
		advance(f)
		if f in beats_face:
			var face:Transform3D=actor._bones[Rig.HEAD].global_transform
			var centre:=face*Vector3(0.,.117,-.044)
			camera.position=centre+face.basis.orthonormalized()*Vector3(.16,.02,-1.057)*actor._height
			camera.look_at(centre)
			backdrop.rotation.y=atan2(camera.position.x-centre.x,camera.position.z-centre.z)
			camera.fov=21.
			tile(mood,await expose(),beats_face.find(f),3,410,332)
			backdrop.rotation.y=0.
		if f in transition:
			shot(Vector3(.16,1.29*actor._height,0.),2.5,24.) if slot==3 else shot(Vector3(0.,1.47*actor._height,0.),2.88,24.)
			tile(changes,await expose(),transition.find(f),3,410,325)
		if slot==3 and f in arrive:
			var anchor:=Vector3(.23,1.14*actor._height,.28)
			camera.position=anchor+Vector3(1.64,.74,-.49)
			camera.look_at(anchor)
			camera.fov=24.
			tile(returning,await expose(),arrive.find(f),4,395,333)
		if slot==3 and f in focus:
			var target:=Vector3(.235,1.13*actor._height,.306)
			camera.position=target+Vector3(1.42,.61,-.52)
			camera.look_at(target)
			camera.fov=21.
			tile(grips,await expose(),focus.find(f),3,410,288)
		if f in footfall:
			shot(Vector3(0.,1.205+pivot.position.y*.7,0.),4.48,24.)
			tile(stop,await expose(),footfall.find(f),5,252,307)
		if f in timeline:
			shot(Vector3(0,1.11+pivot.position.y*.75,0),6.16,24.)
			tile(poses,await expose(),timeline.find(f),5,278,357)
	var release:=sheet(4,3,395,333)
	var released:=[0,2,4,6,8,10,12,14,16,18,23,38]
	for f in 39:
		actor.pose(1./60.,0.,true,"idle",0.)
		if f in released:
			shot(Vector3(0.,1.29*actor._height,0.),3.09,24.)
			if slot==3:
				var target:=Vector3(.235,1.13*actor._height,.306)
				camera.position=target+Vector3(1.81,.68,-.52)
				camera.look_at(target)
				camera.fov=23.
			tile(release,await expose(),released.find(f),4,395,333)
	save(release,"release")
	save(poses,"motion")
	save(mood,"mood")
	save(stop,"stop")
	actor.setup(slot)
	actor.phase=0.
	pivot.rotation.y=PI+.23
	actor.breath=.87
	actor._blink_time=1.83
	var idle:=sheet(5,3,234,320)
	var hands:=sheet(3,3,366,323)
	var catches:=[158,172,178,182,186,194,205,228,263]
	var eyes:=sheet(3,2,410,312)
	var reactions:=[18,48,85,103,107,126]
	var beats:=[0,32,61,79,96,130,160,172,178,186,194,205,228,260,292]
	for f in 293:
		actor.pose(1./60.,0.,true,"idle",0.)
		if slot in [0,2] and f in catches:
			var hand_pos:Vector3=(actor.hand_global()+actor.limb_global("hand_l"))*.5
			var view:=Vector3(.68,.04,1.27)
			if slot==0 and f>194:
				view=Vector3(1.24,-.22,-.92)
				backdrop.rotation.y=atan2(view.x,view.z)
			camera.position=hand_pos+view
			camera.look_at(hand_pos)
			camera.fov=24. if f>=172 else 32.
			# Ease the framing out while the arms are still spread wide.
			if slot==0 and f<182:
				var reach:=actor.hand_global().distance_to(actor.limb_global("hand_l"))
				camera.fov=maxf(camera.fov,rad_to_deg(2.*atan2(.5*reach+.16,view.length())))
			tile(hands,await expose(),catches.find(f),3,366,323)
			backdrop.rotation.y=0.
		if f in reactions:
			shot(Vector3(0.,1.69*actor._height,0.),1.31,21.)
			tile(eyes,await expose(),reactions.find(f),3,410,312)
		if f in beats:
			shot(Vector3(0.,1.13,0.),5.97,24.)
			tile(idle,await expose(),beats.find(f),5,234,320)
	if slot in [0,2]:save(hands,"hands")
	save(idle,"idle")
	save(eyes,"eyes")
	save(changes,"transition")
	if slot==3:
		save(grips,"grip")
		save(returning,"return")
	reset_stride()
	await knees()
	reset_stride()
	await stride_study()
	print("STUDIO ",slot," ",label," ",out_dir)
	quit()
