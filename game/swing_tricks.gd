extends RefCounted
## Local poses layered over the ordinary release. Only the mesh rotates,
## keeping the fighter's travel, steering and landing probe in world space.
const PROP=preload("res://prop_mesh.gd")
const COLORS:=[Color("ff2050"),Color("ffdf16"),Color("16c9ff"),Color("ff7618"),Color("fff9f0"),Color("42ff79")]
const PATTERN:=[1,0,4,3,0,5,1,2,3]
static var _slices:Array[ArrayMesh]=[]

static func pose(r,variant:int,p:float):
	if variant<0 or variant>3 or p<=0. or p>=1.:return
	var weight:=smoothstep(0.,.23,p)*(1.-smoothstep(.77,1.,p))
	var release:Array[Quaternion]
	if weight<1.:release=r._rot.duplicate()
	var drift:Basis=r._pivot.slerp(Basis.IDENTITY,weight)
	r._rate=lerpf(r._rate,76.,weight)
	match variant:
		0:_layout(r,p)
		1:_pike(r,p)
		2:_spin(r,p)
		3:_puzzle(r,p)
	# Compose the full turn on top of the fading bank. A shortest-arc
	# interpolation of the root would reverse direction halfway around.
	r._pivot=drift*r._pivot
	if weight<1.:
		for i in release.size():r._rot[i]=release[i].slerp(r._rot[i],weight)

static func _layout(r,p:float):
	# Kick through a wide split, open the chest at inversion, then bring
	# the trailing knee forward to spot the landing.
	var turn:=PI*(smoothstep(.01,.56,p)+smoothstep(.42,1.,p))
	var split:=sin(PI*smoothstep(.06,.86,p))
	var catch:=sin(PI*smoothstep(.51,1.,p))
	r._pivot=Basis(Vector3.RIGHT,turn)*Basis(Vector3.BACK,.32*split)
	r._joint(r.TORSO,.26*split-.29*catch,.24*split,-.18*split)
	r._joint(r.HEAD,.13-.32*split-.22*catch,-.24*split)
	r._leg(0,-.31-.42*split+1.92*catch,-.69+.41*split-.96*catch,-.29,.26+.21*split)
	r._leg(1,1.63-.54*split-1.34*catch,-1.73+1.4*split+.48*catch,-.32,.18+.56*split)
	r._arm(0,1.01-1.43*split-.77*catch,.43,1.08+1.03*split)
	r._arm(1,.35-.94*split+.69*catch,.57-.4*split,.74+.64*split)

static func _pike(r,p:float):
	# Spear both hands ahead, fold toward the shins to gain speed, and
	# press the heels away as the shoulders come back upright.
	var turn:=-TAU*(.31*smoothstep(0.,.51,p)+.69*smoothstep(.25,.99,p))
	var fold:=smoothstep(.13,.43,p)*(1.-smoothstep(.56,.86,p))
	var dive:=sin(PI*smoothstep(.01,.45,p))
	var open:=sin(PI*smoothstep(.54,1.,p))
	r._pivot=Basis(Vector3.RIGHT,turn)*Basis(Vector3.BACK,-.25*sin(PI*p))
	r._joint(r.TORSO,-.22-.47*fold+.33*open,-.09*fold)
	r._joint(r.HEAD,.27*dive-.35*fold+.33*open,.11*fold)
	for i in 2:
		var side:=float(i*2-1)
		r._leg(i,.4+1.44*fold-.53*dive+.27*side,-.87+.55*fold-.28*dive+.43*side*open,-.19,.11+.17*open)
		r._arm(i,1.01+.78*dive+.49*fold-1.81*open,.34+.26*open,.38-.21*fold+.62*open)

static func _spin(r,p:float):
	# The shoulders lead, one heel cuts a horizontal arc, then the arms
	# fan out against the last quarter of the turn.
	var turn:=-TAU*smoothstep(0.,1.,p)
	var sweep:=sin(PI*smoothstep(.06,.90,p))
	var flare:=sin(PI*smoothstep(.47,1.,p))
	var twist:=.47*sin(TAU*p)
	r._pivot=Basis(Vector3.UP,turn)*Basis(Vector3.BACK,.83*sweep)
	r._joint(r.TORSO,-.26,-twist,-.34*sweep)
	r._joint(r.HEAD,.18,-.82*twist,-.46*sweep)
	r._leg(0,.55-.87*sweep+.71*flare,-1.18-.77*sweep,-.21,.26)
	r._leg(1,1.48-.99*sweep-.41*flare,-1.48+1.26*sweep,-.33,.15+.83*sweep)
	r._arm(0,-.47+.81*flare,.43,1.36+.49*flare)
	r._arm(1,1.13-1.59*flare,1.2-.78*flare,.48+.71*flare,.94-.77*flare)

static func _flick(p:float)->float:
	return sin(PI*smoothstep(.29,.41,p))+sin(PI*smoothstep(.58,.70,p))

static func _puzzle(r,p:float):
	# Pull up into a relaxed seated pose. Turn back toward the chase
	# camera long enough for two thumb flicks and one opposite turn.
	var eye:=Vector3.BACK
	var camera:Camera3D=r.get_viewport().get_camera_3d() if r.is_inside_tree() else null
	if camera:eye=(r.to_local(camera.global_position)-r.CENTRE).normalized()
	# Follow the shoulder camera a little when releasing across the
	# view. The projected direction stays continuous through a yaw wrap.
	var facing:=clampf(-.51+eye.x,-1.,.49)
	var turn:=(PI+facing)*smoothstep(0.,.29,p)+(PI-facing)*smoothstep(.675,1.,p)
	var sit:=sin(PI*smoothstep(0.,1.,p))
	var flick:=_flick(p)
	var counter:=sin(PI*smoothstep(.43,.55,p))
	var tilt:=.07*sin(TAU*p)
	r._pivot=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,(.23+clampf(eye.y,-.42,.43))*sit)
	r._joint(r.TORSO,-.17,.11,-.07+tilt)
	r._joint(r.HEAD,-.51+.13*flick,-.16,.09-.19*counter)
	r._leg(0,1.53+.16*sit,-1.48-.28*sit,-.17,.59,-.17)
	r._leg(1,1.03+.21*sit,-.48-.41*sit,-.26,.28,-.42)
	var center:=Vector3(.023,1.23+.042*sit+.019*flick,-.45)
	for i in 2:
		var side:=float(2*i-1)
		var click:=flick if i==1 else counter
		var hold:=Vector3(side*(.204+.02*click),side*(.066+.038*click),.025-.053*click)
		r._reach(i,center+hold,Vector3(side,-1.,.18))
		r._turn_palm(i,Vector3(-side,.16,.04),1.)

static func _slice(row:int)->ArrayMesh:
	# One draw per moving layer, including raised tiles on the end caps.
	var m:=PROP.new()
	m.box(Vector3.ZERO,Vector3(.30,.099,.30),Color("101229"))
	for face in 4:
		var axis:=Basis(Vector3.UP,face*PI*.5)
		for col in 3:
			var shade:Color=COLORS[(face+PATTERN[3*row+col])%6]
			m.box(axis*Vector3(.101*(col-1),0.,-.151),Vector3(.087,.086,.006),shade,.39,axis)
	if row!=1:
		for i in 9:
			var shade:Color=COLORS[((4 if row==2 else 5)+PATTERN[i])%6]
			m.box(Vector3(.101*(i%3-1),.051*(row-1),.101*(floori(i/3.)-1)),Vector3(.087,.006,.087),shade,.39)
	return m.bake()

static func make_cube(r)->Node3D:
	var cube:=Node3D.new()
	cube.name="PuzzleCube"
	cube.hide()
	r.add_child(cube)
	for row in 3:
		if _slices.size()<=row:_slices.append(_slice(row))
		var layer:=MeshInstance3D.new()
		layer.mesh=_slices[row]
		layer.position.y=.102*(row-1)
		cube.add_child(layer)
	return cube

static func update_cube(r,cube:Node3D,variant:int,p:float):
	var size:=smoothstep(.145,.255,p)*(1.-smoothstep(.75,.855,p))
	cube.visible=variant==3 and size>.001
	if not cube.visible:return
	# Follow the displayed palms after the rig's pose smoothing.
	var mid:Vector3=(r.limb_global("hand_l")+r.limb_global("hand_r"))*.5
	var angle:=.09*sin(TAU*p)-.17*_flick(p)
	var grip:Basis=r.body.basis*Basis.from_euler(Vector3(-.38,angle,.07))
	cube.transform=Transform3D(grip.scaled(Vector3.ONE*size),r.to_local(mid)+grip.z*.024)
	cube.get_child(0).rotation.y=-PI*.5*smoothstep(.43,.55,p)
	cube.get_child(2).rotation.y=PI*.5*(smoothstep(.29,.41,p)+smoothstep(.58,.70,p))
