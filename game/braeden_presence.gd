extends Node3D
## Readable, insect-built attack silhouettes. All timings follow the live
## animation; these effects never award hits or extend the combat window.
var _mesh:Mesh
var _groups:Dictionary={}
var _paint:ShaderMaterial

func bind_mesh(mesh:Mesh):
	_mesh=mesh
	_paint=ShaderMaterial.new()
	_paint.shader=preload("res://braeden_form.gdshader")
	_paint.set_shader_parameter(&"fury",.8)
	var points:Array[Vector3]=[]
	# Three unmistakable hooked talons grow out of the leading hand.
	for finger in 3:
		for i in 80:
			var t:=float(i)/79.
			points.append(Vector3((finger-1)*(.14+.06*t),.09*sin(PI*t)-.20*pow(t,3.),-.03-.84*t))
	_cloud("claw",points,1.48,.025)
	points=[]
	# A wide horizontal crescent, with open space in its center.
	for side:float in [-1.,1.]:
		for i in 180:
			var t:=float(i)/179.
			var angle:=lerpf(-.9,1.4,t)
			points.append(Vector3(side*(.25+sin(angle+1.)*.98),.08*sin(t*PI),-.12-cos(angle)*.91))
	_cloud("wings",points,1.65,.035)
	points=[]
	for i in 300:
		var t:=float(i)/299.
		var angle:=i*2.399963
		var radius:=(1.-t)*.31
		points.append(Vector3(cos(angle)*radius,sin(angle)*radius,.02-t*1.38))
	_cloud("rush",points,1.6,.024)
	points=[]
	for i in 230:
		var angle:=float(i)/229.*PI
		points.append(Vector3(cos(angle)*.69,sin(angle)*.24,cos(angle*2.)*.12))
	# Six inward-facing fangs keep Devour recognizable as a maw when open.
	for tooth in 6:
		var x:=lerpf(-.54,.54,float(tooth)/5.)
		for i in 13:
			var t:=float(i)/12.
			points.append(Vector3(x,.09-.29*t,-.06-.06*t))
	_cloud("upper_jaw",points,1.6,.023)
	var lower:Array[Vector3]=[]
	for point in points:lower.append(point*Vector3(1.,-1.,1.))
	_cloud("lower_jaw",lower,1.6,.023)
	points=[]
	for i in 220:
		var t:=float(i)/219.
		var angle:=i*2.399963
		var radius:=(1.-t)*.12
		points.append(Vector3(cos(angle)*radius,sin(angle)*radius,-.03-1.05*t))
	_cloud("lance",points,1.55,.018)
	points=[]
	for i in 260:
		var t:=float(i)/259.
		var angle:=t*TAU*2.8
		points.append(Vector3(cos(angle)*.78,.18+t*1.85,sin(angle)*.78))
	_cloud("corona",points,1.5,.045)
	reset()

func _cloud(key:String,points:Array[Vector3],size:float,jitter:float):
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=_mesh
	batch.instance_count=points.size()
	var rng:=RandomNumberGenerator.new()
	rng.seed=9327+points.size()
	for i in points.size():
		var at:=points[i]+Vector3(rng.randf_range(-jitter,jitter),rng.randf_range(-jitter,jitter),rng.randf_range(-jitter,jitter))
		var basis:=Basis.from_euler(Vector3(rng.randf()*.6,PI+rng.randf()*.8,rng.randf()*TAU))
		batch.set_instance_transform(i,Transform3D(basis.scaled(Vector3.ONE*size*rng.randf_range(.85,1.18)),at))
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	var display:=MultiMeshInstance3D.new()
	display.name=key
	display.multimesh=batch
	display.material_override=_paint
	display.custom_aabb=AABB(Vector3(-2.,-1.,-2.),Vector3(4.,4.,4.))
	display.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(display)
	_groups[key]=display

func reset():
	for group in _groups.values():group.hide()

func _wrist(rig,side:int)->Transform3D:
	var hand:Vector3=rig.limb_global("hand_l" if side==0 else "hand_r")
	var elbow:Vector3=rig._bones[rig.FORE+side].global_position
	var forward:Vector3=(hand-elbow).normalized()
	if forward.is_zero_approx():forward=Vector3.FORWARD
	var up:=Vector3.RIGHT if absf(forward.y)>.94 else Vector3.UP
	return global_transform.affine_inverse()*Transform3D(Basis.looking_at(forward,up),hand)

func animate(rig,mode:String,p:float,arrival:float):
	reset()
	if arrival<.67:
		var corona:MultiMeshInstance3D=_groups.corona
		corona.show()
		var expand:=smoothstep(0.,.67,arrival)
		corona.transform=Transform3D(Basis(Vector3.UP,arrival*9.).scaled(Vector3.ONE*(.48+1.1*expand)),Vector3(0.,-.15*expand,0.))
		corona.transparency=smoothstep(.40,.67,arrival)
	var load:=smoothstep(.02,.25,p)*(1.-smoothstep(.32,.48,p))
	var release:=smoothstep(.30,.46,p)*(1.-smoothstep(.61,.92,p))
	var envelope:=smoothstep(.04,.16,p)*(1.-smoothstep(.72,.95,p))
	if mode=="hit":
		match clampi(rig.combo_stage,0,3):
			0:
				var claw:MultiMeshInstance3D=_groups.claw
				claw.visible=envelope>.01
				claw.transform=_wrist(rig,0)*Transform3D(Basis.from_scale(Vector3.ONE*(.38+.68*envelope)),Vector3.ZERO)
			1:
				var wings:MultiMeshInstance3D=_groups.wings
				wings.visible=envelope>.01
				wings.transform=Transform3D(Basis(Vector3.UP,1.0*load-1.8*release).scaled(Vector3.ONE*(.40+.65*envelope)),Vector3(0.,1.25,-.12))
			2:
				var rush:MultiMeshInstance3D=_groups.rush
				rush.visible=release>.01
				rush.transform=Transform3D(Basis.from_scale(Vector3(.8,.8,.4+release*.75)),Vector3(0.,1.02,-.25-.3*release))
			3:
				var gape:=smoothstep(.03,.27,p)*(1.-smoothstep(.31,.47,p))
				var bite:=smoothstep(.31,.46,p)*(1.-smoothstep(.61,.88,p))
				for side in 2:
					var jaw:MultiMeshInstance3D=_groups.upper_jaw if side==0 else _groups.lower_jaw
					jaw.visible=envelope>.01
					var sign_y:=1. if side==0 else -1.
					var spread:=.08+.56*gape
					jaw.transform=Transform3D(Basis(Vector3.RIGHT,sign_y*(-.20*gape)).scaled(Vector3.ONE*(.68+.34*envelope)),Vector3(0.,1.15+sign_y*spread,-.42-.71*bite))
	elif mode=="cast" and rig.skill==0:
		var lance:MultiMeshInstance3D=_groups.lance
		lance.visible=envelope>.01
		lance.transform=_wrist(rig,1)*Transform3D(Basis.from_scale(Vector3(.65+.35*envelope,.65+.35*envelope,.17+.96*release)),Vector3.ZERO)
	elif mode=="cast" and rig.skill==1:
		var corona:MultiMeshInstance3D=_groups.corona
		corona.show()
		corona.transparency=0.
		corona.transform=Transform3D(Basis(Vector3.UP,p*TAU*2.).scaled(Vector3(.55+.26*sin(PI*p),1.,.55+.26*sin(PI*p))),Vector3.ZERO)
