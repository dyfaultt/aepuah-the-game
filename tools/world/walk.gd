extends SceneTree
## This is a continuous walk, not a camera tour. Set position once at the
## trailhead. Drive the same CharacterBody3D that accepts WASD in a match.
var g
var p
var registry
var out:=""
var errors:=0
var steps:=0
var reached:=0
var crossings:={}
var traversals:={}
var door_total:=0
var door_ok:=0
var raised:=0
var descended:=0
var stairs_total:=0
var doubled:=0
var floor4:=0
var floor8:=0
var min4:=99.
var min8:=99.
var max4:=-99.
var max8:=-99.
var drops:=0
var reversing:=false
var sprint:=false
var brake:=false
var peak_speed:=0.
var running_steps:=0
const UP:=Vector3.UP
const DT:=1./60.
func _initialize():call_deferred("run")
func shot(site,tag:String,look:Vector3):
	if out.is_empty() or reversing:return
	g.cam.position=p.position+UP*1.595
	if (look-g.cam.position).slide(UP).length()<.02:look-=site.frame.basis.z
	g.cam.look_at(look)
	g.cam.fov=75.
	registry.focus(g.cam.position,true)
	for i in 2:await process_frame
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_jpg(out+site.id+"-"+tag.validate_filename()+".jpg",.955)
func step(direction:Vector3):
	p.walk=direction
	if sprint:p.want_run=direction.length()>.7
	if direction.length()>.01:p.facing=direction.normalized()
	if g.exploring:
		if direction.length()>.01:g.yaw=atan2(-direction.x,-direction.z)
		g.tick(DT)
	else:
		registry.update(p,DT)
		p.advance(DT)
	if sprint:
		var speed:float=p.velocity.slide(UP).length()
		peak_speed=maxf(peak_speed,speed)
		if speed>7.:running_steps+=1
	steps+=1
func walk(site,route:PackedVector3Array,num:int,visited:Dictionary):
	var tr:Transform3D=site.frame
	var inv:=tr.affine_inverse()
	p.position=tr*route[0]+UP*.05
	p.velocity=Vector3.ZERO
	for i in 16:step(Vector3.ZERO)
	await shot(site,"porch"+str(num),tr*route[1]+UP*1.4)
	for i in range(1,route.size()):
		var target:Vector3=tr*route[i]
		var best:=9999.
		var age:=0
		for j in 3800:
			var delta:Vector3=target-p.position
			var flat:=delta.slide(UP)
			var dist:=flat.length()
			if dist<.109 and absf(delta.y)<.33:break
			if dist+.014<best:
				best=dist
				age=0
			age+=1
			if age>38 or j==3799:
				var obstruction:=""
				for k in p.get_slide_collision_count():
					var col=p.get_slide_collision(k)
					if absf(col.get_normal().y)<.7:obstruction+=str(inv*col.get_position())
				print("STUCK ",site.id," route=",num," leg=",i," local=",inv*p.position," goal=",route[i]," wall=",obstruction)
				await shot(site,"stuck"+str(num),target+UP*1.35)
				errors+=1
				return false
			var before:Vector3=inv*p.position
			# At 8.85 m/s the 48 m/s² controller needs 82 cm to stop.
			# For the second test, release run a metre before the turn.
			var throttle:=clampf(dist*1.7,.18,1. if sprint else .91)
			if brake and dist<1.02:throttle=minf(throttle,.69)
			step(flat.normalized()*throttle if dist>.08 else Vector3.ZERO)
			var after:Vector3=inv*p.position
			if site.id=="dodge" and absf(route[i-1].y-route[i].y)<.002 and route[i].y>=3.99:
				if route[i].y>7.:
					floor8+=1
					min8=minf(min8,after.y)
					max8=maxf(max8,after.y)
				else:
					floor4+=1
					if after.y<3.98 or after.y>4.1 and max4<4.1:
						print("EDGE ",steps," ",before," -> ",after," to ",route[i])
					min4=minf(min4,after.y)
					max4=maxf(max4,after.y)
				if after.y<route[i].y-.04:drops+=1
			for n in site.doors.size():
				if crossings.get(n,0)==3:continue
				var dr=site.doors[n]
				if dr.open<.25 or after.distance_squared_to(dr.local)>12.:continue
				var norm:=Vector3.BACK.rotated(UP,dr.yaw)
				var off:Vector3=after-dr.local
				if absf(off.y)<.45 and absf(off.dot(norm.cross(UP)))<dr.width*.51 and off.dot(norm)*norm.dot(before-dr.local)<=0.:
					crossings[n]=int(crossings.get(n,0))|(1 if norm.dot(after-before)>0. else 2)
			for n in site.stairs.size():
				var st=site.stairs[n]
				var axis:=Vector3.FORWARD.rotated(UP,st[4])
				var foot:Vector3=after-st[0]
				var ds:=foot.dot(axis)-float(st[2])*.5
				if absf(ds)<.178 and absf(foot.y-float(st[3])*.5)<.27 and absf(foot.dot(axis.cross(UP)))<float(st[1])*.51:
					traversals[n]=int(traversals.get(n,0))|(1 if (after-before).dot(axis)>0. else 2)
			if steps%720==0:await process_frame
			for q in site.rooms:
				if visited.has(q.name):continue
				var d:Vector3=tr*q.at-p.position
				if absf(d.y)<.42 and d.slide(UP).length()<.29:
					visited[q.name]=true
					reached+=1
					await shot(site,q.name,tr*q.look)
		if not out.is_empty() and i==route.size()-1:await shot(site,"exit"+str(num),tr*route[i-1]+UP*1.52)
	print("WALK ",site.id," route=",num," legs=",route.size()-1," end=",inv*p.position)
	return true
func avenues():
	# The extra routes are registered only for free-roam QA. They use
	# global street coordinates, never gameplay markers or teleport gates.
	var eye=registry
	g.campus.frame=Transform3D(Basis.IDENTITY,-g.campus.position)
	eye.begin("boulevard",Vector3(-191,0,-191),Vector3(191,.1,191))
	eye.room("Cypress",Vector3(-76,0,-147.5),Vector3(-69,4.2,-157))
	eye.room("Wilson Field",Vector3(-56,0,-147.5),Vector3(-53,4.,-157.))
	eye.room("Tailgate",Vector3(-21.5,0,-148),Vector3(-21.5,.86,-160.9))
	eye.room("Sport utility",Vector3(40.,0,-149.),Vector3(43.,1.19,-158.))
	eye.room("Pick up",Vector3(21.,0,-150.),Vector3(24.,.92,-158.))
	eye.room("Goal",Vector3(-86.,0,-153.9),Vector3(-68.,4.54,-157.))
	eye.route([Vector3(-94.,0,-154.),Vector3(-86.,0,-153.9),Vector3(-76,0,-147.5),Vector3(-56.,0,-147.5),Vector3(-21.5,0,-148.),Vector3(21.,0,-150.),Vector3(40.,0,-149.),Vector3(58.,0,-148.)])
	eye.room("Orange",Vector3(5.47,0,0.),Vector3(0,1.33,0.))
	eye.room("Fountain",Vector3(0.,0,-5.47),Vector3(0,1.55,0.))
	eye.room("Dodge",Vector3(-148.,0,-105.),Vector3(-162,4.,-106.))
	eye.room("Shops",Vector3(41.,0,-.1),Vector3(46.,2.51,10.))
	eye.room("Waiting",Vector3(-150.,0,52.),Vector3(-159.,2.78,53.))
	eye.room("Platform",Vector3(-181.,0,60.),Vector3(-176.,2.24,49.))
	eye.route([Vector3(73.,0,0.),Vector3(41.,0,-.1),Vector3(5.47,0,0),Vector3(5.054,0,-2.093),Vector3(3.868,0,-3.868),Vector3(2.093,0,-5.054),Vector3(0,0,-5.47),Vector3(-2.093,0,-5.054),Vector3(-3.868,0,-3.868),Vector3(-5.054,0,-2.093),Vector3(-5.47,0,0),Vector3(-148.,0,0.),Vector3(-150.,0,52.),Vector3(-148.,0,-105.),Vector3(-148.,0,-147.)])
	eye.route([Vector3(-181.,0,83.),Vector3(-181.,0,60.),Vector3(-181.,0,27.)])
	eye.end()
	g.campus.frame=Transform3D.IDENTITY
func run():
	var args:=OS.get_cmdline_user_args()
	seed(int(args[2]) if args.size()>2 else 345123)
	if args.size()>1 and args[1]!="-":
		out=ProjectSettings.globalize_path("res://../previews/world/walks/"+args[1]+"/")
		DirAccess.make_dir_recursive_absolute(out)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.fx.music.stop()
	g.fx.silenced=true
	g.kind=int(args[5]) if args.size()>5 else 0
	if args.size()>3:g.start(true)
	else:
		g.start()
		g.stage_survey()
	g.hud.hide()
	p=g.player
	print("CHARACTER ",p.kind," ",g.NAMES[p.kind]," roam=",g.exploring)
	assert(p.kind==g.kind)
	for a in g.fighters:
		if a!=p:
			a.spawn_delay=9999.
			a.hide()
	p.model.hide()
	registry=g.campus.rooms
	if args.size()>3:
		avenues()
		for id in ["grand","court"]:
			var tower:Dictionary=registry.sites[id]
			# The fire lane at the back is independent of the front door walk.
			tower.routes.append(PackedVector3Array([Vector3(-10.5,0.,-10.84),Vector3(-5.2,0.,-10.81),Vector3(3.78,0.,-10.66),Vector3(10.37,0.,-10.81)]))
			tower.rooms.append({"name":"Car park","at":Vector3(-5.2,0.,-10.81),"look":Vector3(-7.,1.12,-7.73)})
			tower.rooms.append({"name":"Parking aisle","at":Vector3(3.78,0.,-10.66),"look":Vector3(6.,.953,-7.68)})
	await physics_frame
	await process_frame
	print("MAP ",g.campus.layout_id," buildings=",registry.sites.size()," doors=",registry.doors.size()," bodies=",g.campus.solids.get_child_count())
	var count:=0
	var both:bool="both" in args
	sprint="sprint" in args
	brake="brake" in args
	# A failed preload during a parallel edit once omitted the shops. Empty
	# addresses and missing assets must fail even if all other routes pass.
	var expected:=["memorial","library","bibber","garage","villa","cambridge","hell","grand","court","dodge","market","depot","antiques","soda","park","books","bakery","records"]
	for i in g.campus.neighborhood.lots.size():expected.append("home%02d"%i)
	for id in expected:
		if not registry.sites.has(id):
			errors+=1
			print("MISSING ",id)
		elif id!="park" and registry.sites[id].doors.is_empty():
			errors+=1
			print("NO ENTRANCE ",id)
	for id in registry.sites:
		if args and args[0]!="all" and id not in args[0].split(",") and not id.match(args[0]):continue
		count+=1
		var s=registry.sites[id]
		if id=="antiques" and "wide" in args:
			# Optional second route past the display case. Preserve the
			# original narrow route for regression tests.
			var aisle:PackedVector3Array=s.routes[0].duplicate()
			assert(absf(aisle[16].x-6.007)<.01 and absf(aisle[17].z-8.632)<.01)
			aisle.insert(17,Vector3(6.43,aisle[16].y,4.37))
			aisle.insert(18,Vector3(6.43,aisle[16].y,6.58))
			s.routes[0]=aisle
			print("WIDE antiques clearance +0.423 m")
		if "corner" in args and id in ["dodge","park","home36"]:
			var turn:PackedVector3Array=s.routes[0].duplicate()
			if id=="park":
				# Go around the tree and bike rack on the plaza side.
				turn.insert(17,Vector3(3.2,0.,6.04))
				turn.insert(18,Vector3(6.6,0.,6.04))
			elif id=="dodge":
				# Round the study corner before angling toward the door.
				var anchor:=turn.find(Vector3(-11.,0.,.32))
				assert(anchor>0)
				turn.insert(anchor,Vector3(-12.67,0.,1.16))
			else:
				# Stay left of the desk while lining up with the porch.
				turn.insert(1,Vector3(turn[0].x*1.37,turn[1].y,3.78))
			s.routes[0]=turn
			print("CORNER ",id)
		if id=="dodge" and "endurance" in args:
			var ordinary:PackedVector3Array=s.routes[0].duplicate()
			var back:PackedVector3Array=ordinary.duplicate()
			back.reverse()
			var endurance:PackedVector3Array=ordinary.duplicate()
			for round in 2:
				endurance.append_array(back.slice(1))
				endurance.append_array(ordinary.slice(1))
			s.routes[0]=endurance
		crossings.clear()
		traversals.clear()
		var visited:={}
		var complete:=true
		for i in s.routes.size():
			if not await walk(s,s.routes[i],i,visited):complete=false
			if both and not s.doors.is_empty():
				var reverse_route:PackedVector3Array=s.routes[i].duplicate()
				reverse_route.reverse()
				reversing=true
				if not await walk(s,reverse_route,-i-1,visited):complete=false
				reversing=false
		var missed:=[]
		for q in s.rooms:
			if not visited.has(q.name):missed.append(q.name)
		if missed or not s.routes or not s.rooms:errors+=1
		var untested:=[]
		for n in s.doors.size():
			var hits:int=crossings.get(n,0)
			if hits==3:doubled+=1
			if hits==0 or (both and hits!=3):untested.append(s.doors[n].local)
			var door=s.doors[n]
			print("DOOR ",id," ",n+1," local=",door.local," width=",door.width," exterior=",door.outside," passed=",hits)
		door_ok+=crossings.size()
		door_total+=s.doors.size()
		stairs_total+=s.stairs.size()
		for n in s.stairs.size():
			var result:int=traversals.get(n,0)
			if result&1:raised+=1
			if result&2:descended+=1
			if result!=3:
				errors+=1
				print("STAIR ",id," ",s.stairs[n][0]," directions=",result)
		if untested:
			errors+=1
			print("DOORS ",id," missed=",untested)
		print("SITE ",id," ",s.frame.origin," rooms=",visited.size(),"/",s.rooms.size()," doors=",s.doors.size()," stairs=",s.stairs.size()," props=",s.props," parts=",s.pieces," complete=",complete," missed=",missed)
	print("COVERAGE doors=",door_ok,"/",door_total," upstairs=",raised," downstairs=",descended," total=",stairs_total," cars=",g.campus.fleet.cars.size()," bidirectional=",doubled)
	if drops:errors+=1
	print("SAMPLES 4m=",floor4,"  min=",min4," max=",max4,"  8m=",floor8," min=",min8," max=",max8," drop>4cm=",drops)
	if sprint:
		if running_steps==0:errors+=1
		print("SPRINT peak_mps=",peak_speed," steps_over_7=",running_steps)
	print("FINISH buildings=",count," reached=",reached," steps=",steps," failures=",errors)
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if not errors and count else 1)

