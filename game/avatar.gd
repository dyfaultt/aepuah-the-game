extends Node3D
## Articulated motion for the Blender rigs. Facing -Z with Y up.
## Body-space poses keep the gameplay collision capsule upright.
const PARTS = ["Torso","Head","ArmL","ArmR","ForeL","ForeR","ThighL","ThighR","ShinL","ShinR","FootL","FootR"]
const GYM = preload("res://gym_props.gd")
const ACCENTS=preload("res://cast_accents.gd")
const STYLES = [preload("res://style_dylan_j.gd"),preload("res://style_iggy.gd"),
	preload("res://style_braeden.gd"),preload("res://style_dylan_m.gd")]
const ROOKIE_STYLES = [preload("res://style_brim.gd"),preload("res://style_ears.gd"),
	preload("res://style_pom.gd"),preload("res://style_crest.gd")]
const SKIN = preload("res://crowd_skin.gd")
# Keep pairs adjacent and parents first. The mesh order, pose solver, and
# rookie skin all use this same index to avoid building strings every tick.
enum { TORSO, HEAD, ARM, ARM_R, FORE, FORE_R, THIGH, THIGH_R, SHIN, SHIN_R, FOOT, FOOT_R }
const CENTRE = Vector3(0,.956,0)
const FIST = Vector3(0,-.335,-.048)
const TOE = Vector3(0,-.052,-.177)

# Set by the fighter before sampling pose() each physics tick.
var step_vec:=Vector3.ZERO
var combo_stage := 0
var hurt_dir := Vector3.FORWARD
var dodge_vec := Vector3.FORWARD
var vertical_speed := 0.
var ledge := Vector3.ZERO
var web_direction := Vector3.UP
var skill := 0
var default_extra := false
var beaming := false
var aim_pitch := 0.

var kind := 0
var joints: Dictionary = {}
var body: Node3D
var phase := 0.
var breath := 0.
var weight := 0.
var rest := 0.
var flip := 0.
var rope: MeshInstance3D
var prior := ""
var _rig: Node3D
var _height := 1.
var _meshes: Array[MeshInstance3D] = []
var _line: ShaderMaterial
var _flash: StandardMaterial3D
var _ouch := 0.
var _hit_from := Vector3.FORWARD
var _landing := 0.
var _landing_force := 0.
var _last_vy := 0.
var _ground := true
var _rate := 1.
var _lift := 0.
var _pivot := Basis.IDENTITY
var _delta := Vector3.ZERO
var _leap := 0.
var _rot:Array[Quaternion]=[]
var _bones:Array[MeshInstance3D]=[]
var _skin:SKIN
var _model_index:=-1
var _stride:=1
var _frame:=0
var _pose_elapsed:=0.
var _casts:=true
static var _serial:=0
static var _outline:ShaderMaterial
static var _fabrics:Dictionary[int,ShaderMaterial]={}
static var _scenes:Dictionary[int,PackedScene]={}
var _flight_side := 0
var _web_hand := 1
const DYLAN_POSE=preload("res://dylan_pose.gd")
var _dylan:DYLAN_POSE
var _cube:Node3D
var _bar:MeshInstance3D
var _bells:Array[MeshInstance3D]=[]
var _bell_pop:=0.
var _scent:MeshInstance3D
var _aura:MultiMeshInstance3D
var _helpers:Array[MeshInstance3D]=[]
var _laptop_home:Transform3D
# The physical agents live in world space. Only props that must follow the
# animated rig live here. Roster previews keep their own idle choreography.
var overdrive
var vibe_live := false
var vibe_smack := false
var vibe_typing := false
var vibe_chair := false
var _chair: MeshInstance3D
var _seat := 0.
var _command_time := 0.
var _tap := 0.
var _tap_side := 0
var _motion:=preload("res://pose_blend.gd").new()
var _pad:MeshInstance3D
var _pad_amount:=0.
var _blink_time:=0.
var _winking:=false
var glove_open:=0.
var _expression:=Vector4.ZERO
var _fabric_motion:=preload("res://fabric_motion.gd").new()
var _lap_amount:=0.
var _present_laptop:=0.
var _slamming:=0.
var _bank:=0.
var gait:=preload("res://locomotion.gd").new()
var _cable_age:=0.
var allow_idle:=true
const PROPS=preload("res://hand_props.gd")

func setup(index:int)->void:
	if _model_index!=index or not is_instance_valid(body):
		_load_rig(index)
	# Reuse every child on retries, clearing transient recoil, props, timing
	# and the player's outline before the actor is assigned a new role.
	_motion.reset(_bones.size())
	_fabric_motion.reset()
	_expression=Vector4.ZERO
	_slamming=0.
	_pad_amount=0.
	_lap_amount=0.
	_present_laptop=0.
	overdrive=null
	vibe_live=false
	vibe_smack=false
	vibe_chair=false
	vibe_typing=false
	_seat=0.
	_command_time=0.
	_tap=0.
	_tap_side=0
	if _chair:_chair.hide()
	_bank=0.
	gait.reset()
	_cable_age=0.
	allow_idle=true
	_line=null
	_flash.next_pass=null
	_ouch=0.
	_hit_from=Vector3.FORWARD
	hurt_dir=Vector3.FORWARD
	dodge_vec=Vector3.FORWARD
	step_vec=Vector3.ZERO
	vertical_speed=0.
	web_direction=Vector3.UP
	_web_hand=1
	_dylan=DYLAN_POSE.new() if index==0 else null
	combo_stage=0
	skill=0
	beaming=false
	aim_pitch=0.
	phase=0.
	weight=0.
	rest=0.
	flip=0.
	_landing=0.
	_landing_force=0.
	_last_vy=0.
	_ground=true
	_flight_side=0
	_bell_pop=0.
	_pose_elapsed=0.
	transform=Transform3D.IDENTITY
	show()
	set_distance(0.)
	set_variant(0)
	_overlay(null)
	breath=randf()*TAU
	_blink_time=1.7+.36*breath
	pose(0.,0.,true,"idle",0.)

func _load_rig(index:int):
	_model_index=index
	_serial+=1
	_frame=_serial
	_skin=null
	_casts=true
	_rot.resize(PARTS.size())
	_bones.clear()
	if is_instance_valid(body):body.queue_free()
	if is_instance_valid(rope):rope.queue_free()
	rope=null
	if is_instance_valid(_chair):_chair.queue_free()
	_chair=null
	if is_instance_valid(_cube):_cube.queue_free()
	_cube=null
	if is_instance_valid(_pad):_pad.queue_free()
	_pad=null
	if is_instance_valid(_aura):_aura.queue_free()
	_aura=null
	if is_instance_valid(_bar):_bar.queue_free()
	for bell in _bells:bell.queue_free()
	_bar=null
	_bells.clear()
	_bell_pop=0.
	joints.clear()
	_meshes.clear()
	default_extra=index>=4
	kind=0 if default_extra else clampi(index,0,3)
	if not _scenes.has(index):
		_scenes[index]=load("res://models/actor%d.glb"%index)
	body=_scenes[index].instantiate() as Node3D
	add_child(body)
	_rig=body.find_child("Rig%dRoot"%index,true,false) as Node3D
	_height=_rig.scale.y
	var names:=PARTS.duplicate()
	if kind==3:names.append("Laptop")
	if kind==2:names.append("Flies")
	for part in names:
		joints[part]=body.find_child("Rig%d%s"%[index,part],true,false)
	var _fabric:ShaderMaterial
	if not default_extra:
		if not _fabrics.has(index):
			_fabric=ShaderMaterial.new()
			_fabric.shader=preload("res://cast_surface.gdshader")
			_fabric.set_shader_parameter(&"textile",preload("res://fibres/pigment.png"))
			_fabric.set_shader_parameter(&"relief",preload("res://fibres/height.png"))
			var shirt:StandardMaterial3D=joints.Torso.mesh.surface_get_material(0)
			_fabric.set_shader_parameter(&"garment",shirt.albedo_texture)
			var complexion:StandardMaterial3D=joints.Head.mesh.surface_get_material(0)
			_fabric.set_shader_parameter(&"face_map",complexion.albedo_texture)
			_fabric.set_shader_parameter(&"graphic",shirt.resource_name.begins_with("Shirt_C"))
			_fabrics[index]=_fabric
		else:_fabric=_fabrics[index]
	for obj in body.find_children("*","MeshInstance3D",true,false):
		_meshes.append(obj)
		if not default_extra:obj.material_override=_fabric
	_scent=null
	_helpers.clear()
	if kind==2:
		_scent=ACCENTS.scent(body)
		# Anchor the haze at foot level through crouches and slides.
		_aura=preload("res://braeden_aura.gd").new()
		add_child(_aura)
		_pad=PROPS.controller(self)
	if kind==3:
		_helpers=ACCENTS.helpers(body)
		_laptop_home=joints.Laptop.transform
		_chair=ACCENTS.place(self,PROPS.chair())
		_chair.name="NightShift"
		_chair.visibility_range_end=74.
		_chair.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for part in PARTS:_bones.append(joints[part])
	if default_extra:
		_skin=SKIN.new()
		_rig.add_child(_skin)
		_skin.bind_rig(index,_bones)
	if kind==0 and not default_extra:
		_bar=GYM.weight(self,true)
		for i in 2:_bells.append(GYM.weight(self,false))
		rope=PROPS.cable(self)
		_cube=DYLAN_POSE.TRICKS.make_cube(self)
	_flash=StandardMaterial3D.new()
	_flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
	_flash.render_priority=1

func set_variant(index:int):
	if _skin:
		_skin.set_variant(index)
		# Distribute the initial support leg across the roster. A change
		# of dye during a stride must never interrupt a planted step.
		if gait.speed==0. and weight==0.:
			phase=fposmod((_model_index-4+4*index)*2.39996323,TAU)

func set_distance(distance_sq:float):
	# The player and nearest fighters sample every tick. Farther animations
	# run at 30/15/7.5 Hz on a 60 Hz clock. Physics and attacks stay full rate.
	var stride:=1
	if distance_sq>86.*86.:stride=0
	elif distance_sq>55.*55.:stride=8
	elif distance_sq>34.*34.:stride=4
	elif distance_sq>17.*17.:stride=2
	if stride==_stride:return
	if (_stride==0)!=(stride==0):visible=stride!=0
	_stride=stride
	var casts:=stride==1 or stride==2
	if casts==_casts:return
	_casts=casts
	var mode:=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _skin:_skin.display.cast_shadow=mode
	else:
		for m in _meshes:m.cast_shadow=mode

func trail_visible(part:MeshInstance3D)->bool:
	# The combined rookie skin always contains every rigid part.
	return is_visible_in_tree() if _skin else part.is_visible_in_tree()

func _overlay(mat:Material):
	if _skin:_skin.display.material_overlay=mat
	else:
		for m in _meshes:m.material_overlay=mat

func ink():
	if _outline==null:
		_outline=ShaderMaterial.new()
		_outline.shader=preload("res://ink.gdshader")
	_line=_outline
	_flash.next_pass=_line
	if _ouch<=0.:_overlay(_line)

func hurt():
	# Freeze the local incoming direction, even if the player turns during recoil.
	_hit_from=Vector3(hurt_dir.x,0,hurt_dir.z).normalized()
	if _hit_from.is_zero_approx():_hit_from=Vector3.FORWARD
	_ouch=.50
	_flash.albedo_color=Color(1.,.025,.045,.60)
	_overlay(_flash)

func limb_global(which:String)->Vector3:
	var side:=0 if which.ends_with("_l") else 1
	var foot:=which.begins_with("foot")
	var joint:Node3D=_bones[(FOOT if foot else FORE)+side]
	return joint.to_global(TOE if foot else FIST)

func heel_contact()->Vector3:
	# Inside edges of Iggy's rubber soles, mirrored across his stance.
	const HEEL:=Vector3(.067,-.085,.058)
	return (_bones[FOOT].to_global(HEEL)+_bones[FOOT_R].to_global(HEEL*Vector3(-1.,1.,1.)))*.5

func hand_global()->Vector3:
	if _motion.key in ["swing","grapple"] and _web_hand==0:return limb_global("hand_l")
	return limb_global("hand_r")

# Targets are quaternions. Interpolate on the short arc when the mic or shoulder
# crosses an Euler wrap, particularly on a rapid reversal between combo stages.
func _joint(n:int,x:float,y:=0.,z:=0.):
	_rot[n]=Quaternion.from_euler(Vector3(x,y,z))

func _arm(i:int,pitch:float,bend:float,spread:=.10,yaw:=0.,flare:=0.):
	var side:=float(2*i-1)
	_joint(ARM+i,pitch,side*yaw,side*spread)
	_joint(FORE+i,bend,0.,side*flare)

func _leg(i:int,hip:float,knee:float,ankle:float,spread:=.03,yaw:=0.):
	var side:=float(2*i-1)
	_joint(THIGH+i,hip,side*yaw,side*spread)
	_joint(SHIN+i,knee)
	_joint(FOOT+i,ankle,-side*.08)

func _plant(i:int,forward:float,raise:float,splay:=.04,toe:=0.):
	# Two-bone solve from hip to ankle, including the mesh's 1.5 cm knee offset.
	var down:=.860+_lift-raise
	var reach:=clampf(forward*forward+down*down,.012,.859*.859)
	var k:=acos(clampf((reach-.44*.44-.42*.42)/(2.*.44*.42),-1.,1.))
	var h:=atan2(forward,down)+atan2(.42*sin(k),.44+.42*cos(k))-.034
	var s:=-k+.069
	_leg(i,h,s,toe-h-s,splay)

func _brace(lower:float,lead:float,width:float):
	_lift=-lower
	_plant(0,lead,0.,width)
	_plant(1,-lead,0.,width)

func _reach(i:int,goal:Vector3,pole:Vector3,overhead:=false):
	# Solve the elbow plane in torso-parent space so the leading hand still
	# meets the trail's contact point when the shoulders twist and dip.
	var upper:Node3D=_bones[ARM+i]
	var fore:Node3D=_bones[FORE+i]
	var torso:Quaternion=_rot[TORSO]
	var pivot:Vector3=CENTRE+torso*upper.position
	var direction:=goal-pivot
	var axis:=direction.normalized()
	var a:=fore.position.length()
	var b:=FIST.length()
	var d:=clampf(direction.length(),.105,a+b-.0008)
	var c:=(d*d+a*a-b*b)/(2.*d)
	var plane:=(pole-axis*axis.dot(pole)).normalized()
	var elbow:=axis*c+plane*sqrt(maxf(0.,a*a-c*c))
	# An overhead catch points almost opposite the rest bone. Route via
	# forward so its shortest rotation cannot flip at the top of the arc.
	var pivot_q:=Quaternion(Vector3.RIGHT,PI*.5) if overhead else Quaternion.IDENTITY
	var upper_q:=Quaternion(pivot_q*fore.position.normalized(),(torso.inverse()*elbow).normalized())*pivot_q
	var fore_q:=Quaternion(FIST.normalized(),((torso*upper_q).inverse()*(axis*d-elbow)).normalized())
	_rot[ARM+i]=upper_q
	_rot[FORE+i]=fore_q

func _gait(speed:float,delta:float,ground_stride:bool):
	var owner_3d:=get_parent_node_3d()
	var heading:=owner_3d.rotation.y if owner_3d else 0.
	gait.update(speed,delta,phase,heading,_height,_model_index)
	phase=gait.clock*TAU
	_bank=gait.bank
	weight=gait.intensity
	gait.pose(self,ground_stride)

func _flight():
	var rising:=smoothstep(-3.,6.5,vertical_speed)
	var hang:=1.-smoothstep(0.,8.,absf(vertical_speed))
	var reach:=smoothstep(1.4,8.,-vertical_speed)
	var side:=float(_flight_side*2-1)
	_joint(TORSO,-.12-.17*rising-.074*reach,side*(.13-.26*rising),side*.07*hang-.14*_bank)
	_joint(HEAD,.05+.21*rising-.119*reach,-side*.07,.08*hang+.08*_bank)
	_leg(_flight_side,.43+rising*.94+hang*.22,-.99-.50*hang,-.17,.11)
	_leg(1-_flight_side,-.14+.41*(1.-rising),-1.01-.27*rising+.51*reach,.05-.16*reach,.11)
	_arm(_flight_side,-.28-.57*rising+.36*reach,.38,.55+.42*hang+.19*reach)
	_arm(1-_flight_side,1.12*rising+.17,.48+.79*rising,.64+.3*hang+.17*reach)
	_lift=0.
	_leap=0.

func _cape(speed:float,diving:bool):
	var bank:=clampf(step_vec.x/12.,-1.,1.)
	var rise:=clampf(vertical_speed/8.,-1.,1.)
	var coast:=smoothstep(0.,12.,speed)
	var b:=sin(breath*1.35)
	_leap=0.
	_lift=0.
	_rate=15.
	if beaming:
		var strain:=.018*sin(breath*7.)
		_joint(TORSO,-.42+strain,.02,-.16*bank)
		_joint(HEAD,.42+aim_pitch-strain,-.02,.16*bank)
		for i in 2:
			_arm(i,-.91+strain,1.73,.64-strain,.18)
			_leg(i,.24-.69*i,-.73+.2*i,-.33,.19)
		return
	if diving:
		var drop:=smoothstep(2.,16.,-vertical_speed)
		_joint(TORSO,-.41-.17*drop,-.26,.12-.23*bank)
		_joint(HEAD,-.40+.17*drop,.08,.16*bank)
		_arm(1,.56+.127*drop,.14,.18)
		_arm(0,-1.38-.31*drop,.74-.19*drop,.45+.04*b)
		_leg(1,-.36,-.64,-.33,.14)
		_leg(0,1.14,-1.62,.27,.17)
		return
	var pitch:=-.12-.79*coast+.15*rise
	_joint(TORSO,pitch,.1*coast,-.31*bank+.04*b)
	_joint(HEAD,-pitch*.86,-.08*coast,.15*bank)
	var lift:=maxf(0.,rise)*(1.-coast)
	_arm(0,-.46-.36*coast,.14,.54+.11*b+.48*lift)
	_arm(1,-.29+2.79*coast,.29-.14*coast,.54-.39*coast+.48*lift)
	_leg(0,.38-.86*coast+.07*b+.54*lift,-.80+.56*coast-.36*lift,-.29,.13)
	_leg(1,-.16-.45*coast,-.32-.14*coast,-.39,.07)

func _open_palm(blend:float):
	_turn_palm(0,Vector3(.02,.91,-.49),blend)

func _turn_palm(i:int,toward:Vector3,blend:float):
	# Roll around the forearm without displacing the hand's IK target.
	var q:Quaternion=_rot[TORSO]*_rot[ARM+i]*_rot[FORE+i]
	var axis:=q*FIST.normalized()
	var palm:Vector3=(q*(Vector3.RIGHT if i==0 else Vector3.LEFT)).slide(axis)
	_rot[FORE+i]*=Quaternion(FIST.normalized(),palm.signed_angle_to(toward.slide(axis),axis)*blend)

# Character select is held for much longer than the action poses. Widen
# the free knee on that side, while keeping both soles flat on the ground.
# Values are lead, spread, lateral weight transfer and foot turnout.
const DISPLAY_STANCE:=[Vector4(.117,.097,.057,.22),Vector4(-.11,.076,-.058,.19),
	Vector4(.083,.087,-.041,.24),Vector4(-.099,.062,.044,.146)]

func _pose_feet():
	var pose:Vector4=DISPLAY_STANCE[kind]
	_lift=-.024
	_delta.x=pose.z*_height
	for i in 2:
		var side:=float(i*2-1)
		var lateral:=side*pose.y-pose.z
		var z:=side*pose.x
		var turnout:=pose.w*(1.-side*pose.z*5.)
		var vertical:=-(gait.HIP+_lift-gait.ANKLE)
		var target:=Vector3(lateral,vertical,-z)
		var sole:=Quaternion(Vector3.UP,-side*turnout)
		gait.solve_leg(self,i,Quaternion.IDENTITY,target,sole)

func _perform(p:float,cinematic:bool):
	var rise:=smoothstep(.09,.46,p) if cinematic else 1.
	var load_up:=(1.-smoothstep(.16,.39,p))*smoothstep(0.,.16,p) if cinematic else 0.
	var accent:=sin(PI*smoothstep(.34,.63,p)) if cinematic else 0.
	var b:=sin(breath)
	var left:=Vector3(-1,-1,.3)
	if not default_extra and not cinematic:_pose_feet()
	else:_brace(.028+.088*load_up,.083,.098+.03*rise)
	_joint(TORSO,.025*rise-.24*load_up,.23*(1.-rise)-.055,.028*b)
	_joint(HEAD,-.02+.12*accent,.19+.05*b,-.043)
	_arm(0,-.19,.38,.22)
	_arm(1,.12,.46,.23)
	if default_extra:
		_arm(0,.35,1.32,.08,.38)
		_arm(1,.47,1.41,.07,.37)
	elif kind==0:
		# One flex on the roster, two at full extension on the lift.
		_joint(TORSO,.036*rise-.24*load_up,-.15*rise,-.06*rise+.019*b)
		_joint(HEAD,.036,.25+.046*b,.084)
		_arm(1,.09,.26,lerpf(.17,1.39,rise)+.059*b,.12,rise*(1.94+.08*b))
		if cinematic:_arm(0,.06,.20,.18+1.23*rise,.09,rise*(1.93+.09*b))
	elif kind==1:
		_joint(TORSO,.093*rise-.31*load_up,-.18*rise,.085*rise)
		_joint(HEAD,.09*rise,.22,-.07)
		_reach(1,Vector3(.29-.112*rise,1.11+.411*rise+.026*b,-.334),Vector3(.84,-1,-.24))
		# Roll the mic towards the mouth without moving the elbow or wrist.
		var q:Quaternion=_rot[TORSO]*_rot[ARM_R]*_rot[FORE_R]
		var axis:Vector3=q*FIST.normalized()
		var before:Vector3=(q*Vector3.FORWARD).slide(axis)
		var after:=Vector3(-.138,.101,.162).slide(axis)
		var roll:=before.signed_angle_to(after,axis)
		_rot[FORE_R]*=Quaternion(FIST.normalized(),roll)
		_reach(0,Vector3(-.341-.234*rise,1.02+.25*rise+.28*accent+.013*b,-.16-.37*rise),left)
		_open_palm(rise)
	elif kind==2:
		_joint(TORSO,-.09-.21*load_up,.28*rise,.07)
		_joint(HEAD,-.075+.14*rise,-.26*rise,-.22*rise+.04*b)
		_reach(0,Vector3(-.39-.16*rise,.94+.52*rise+.027*b+.17*accent,-.29*rise),left)
		_open_palm(rise)
		_arm(1,-.2,.42,.28)
	elif kind==3:
		_typing()
		if not cinematic:
			_joint(TORSO,-.019,.135,.085)
			_joint(HEAD,.062,-.03,-.18+.038*b)
			_reach(0,Vector3(-.432,1.11+.014*b,-.393),left)
			_arm(1,-.23,.63,.168,.19)
		if cinematic:
			_joint(HEAD,-.36+.46*rise,.075,.06*b)
			_reach(1,Vector3(.14+.24*rise,1.17+.49*rise,-.36-.3*rise),Vector3(1,-1,.2))

func vibe_key():
	_tap=.17
	_tap_side=1-_tap_side

func _typing():
	_joint(TORSO,-.028+.018*sin(breath),.015,.0)
	_joint(HEAD,-.32+.065*sin(breath*1.7)+.24*smoothstep(.71,.99,sin(breath*.72)),.12*sin(breath*.63),.034)
	if vibe_typing:_joint(HEAD,-.398+.021*sin(breath*1.7),.05*sin(breath*.63),.034)
	for i in 2:
		var n:=sin(breath*6.+i*PI)
		var side:=2.*i-1.
		var key:=Vector3(side*(.143+.018*n),.242+.009*n,-.289+.013*n)
		if vibe_typing:
			# No automatic typing during text entry. Each physical keystroke
			# presses one hand into the deck, then lifts it back to home row.
			var press:=sin(PI*_tap/.17) if i==_tap_side else 0.
			key=Vector3(side*(.139-.023*press),.258-.031*press,-.303-.022*press)
		_reach(i,CENTRE+_rot[TORSO]*key,Vector3(.74*side,-1,.24))
		_turn_palm(i,_rot[TORSO]*Vector3(-.17*side,-1.,0.),1.)

func _laptop_swing(side:float, wind:float, strike:float, finish:bool):
	# Both hands follow the corners of the closed lid through the same arc.
	var deck:MeshInstance3D=joints.Laptop
	var arc:=side*(wind-.8*strike)
	deck.position=Vector3(.266*arc,.24+.27*wind,-.286-.255*strike)
	deck.rotation=Vector3(.32*wind-.12*strike,-.62*arc,-.47*arc)
	if finish:
		deck.position=Vector3(0.,.27+.557*wind-.17*strike,-.286-.24*strike)
		deck.rotation=Vector3(.9*wind,0.,.08*side)
	deck.set_instance_shader_parameter(&"pressure",Vector4(1.755,0.,0.,0.))
	for i in 2:
		var s:=float(2*i-1)
		var grip:=deck.transform*Vector3(s*.217,.018,.04)
		_reach(i,CENTRE+_rot[TORSO]*grip,Vector3(s,-1,.2))
		_turn_palm(i,_rot[TORSO]*(deck.basis*Vector3(-s,0.,0.)),1.)

# A palm-up summons, a quick sweep and a deliberate closing of the fist.
# Hold the other wrist over its armrest as the shoulders shift with the order.
func _order() -> float:
	var t := fposmod(_command_time, 2.42)
	return smoothstep(.30, .57, t) * (1. - smoothstep(.72, 1.39, t))

func _command():
	var b:=sin(breath)
	var order_value:=_order()
	var watch:=sin(_command_time*2.6)
	_lift=-.323
	_joint(TORSO,.31+.014*b-.078*order_value,.043+.103*order_value,-.027+.027*order_value)
	_joint(HEAD,-.296-.029*order_value,.062*watch+.049*order_value,-.032-.047*order_value)
	_reach(0,Vector3(-.555+.117*order_value,1.469+.04*watch-.095*order_value,-.217-.236*order_value),
			Vector3(-1.,-1.,.21))
	_turn_palm(0,Vector3(.18,.86-.53*order_value,-.38-.62*order_value),1.)
	_reach(1,Vector3(.446,1.184,-.358),Vector3(.84,-1.,.17))
	_turn_palm(1,Vector3(-.13,-1.,0.),1.)
	# A planted-looking, wide stance with the boots hanging free of the hull.
	_leg(0,1.577,-1.344,-.11+.024*b,.085,-.411)
	_leg(1,1.63,-1.257,-.121-.022*b,.066,-.362)

func make_barbell(parent:Node3D)->Node3D:
	return GYM.weight(parent,true)

func barbell_origin()->Vector3:
	if is_instance_valid(_bar) and _bar.visible:return _bar.global_position
	return (limb_global("hand_l")+hand_global())*.5

func _grips(attack:bool,p:float,dt:float):
	# Orient the grips from the final animated fists, including recoil and gait.
	var press:=attack and combo_stage==3
	_bar.visible=press and p<.46
	var active:=attack and not press
	_bell_pop=move_toward(_bell_pop,1. if active else 0.,1. if dt==0. else dt*15.)
	for i in 2:
		var obj:MeshInstance3D=_bells[i]
		obj.visible=_bell_pop>.001 and not press
		if obj.visible:
			var s:=float(i*2-1)
			var grip:=to_local(_bones[FORE+i].to_global(FIST))
			var swing:=sin(PI*p) if combo_stage%2==i else .0
			var rot:=Basis.from_euler(Vector3(.16*swing,s*.29*swing,s*(1.26-.37*swing)))
			obj.transform=Transform3D(rot.scaled(Vector3.ONE*_bell_pop),grip)
	if _bar.visible:
		var left:=to_local(limb_global("hand_l"))
		var right:=to_local(hand_global())
		var axis:=(right-left).normalized()
		if axis.is_zero_approx() or absf(axis.y)>.98:axis=Vector3.RIGHT
		var z:=axis.cross(Vector3.UP).normalized()
		var size:=.12+.88*smoothstep(0.,.095,p)
		_bar.transform=Transform3D(Basis(axis,z.cross(axis),z).scaled(Vector3.ONE*size),(left+right)*.5)

func _squat_throw(p:float):
	# Front rack, deep squat, overhead press, snap release and recovery.
	var squat:=smoothstep(0.,.18,p)*(1.-smoothstep(.19,.34,p))
	var press:=smoothstep(.19,.33,p)
	var launch:=smoothstep(.32,.425,p)
	var down:=smoothstep(.48,.70,p)
	var rest_pose:=smoothstep(.66,.97,p)
	var arms:=Vector3(.435,1.435,-.345)
	arms+=Vector3(0,-.10,-.19)*squat+Vector3(.015,.47,-.022)*press
	arms+=Vector3(-.10,-.28,-.372)*launch+Vector3(.12,-.72,.18)*down
	arms=arms.lerp(Vector3(.315,1.21,-.36),rest_pose)
	var lean:=-.15-.38*squat+.25*press-.46*launch-.29*down+.53*rest_pose
	_brace(.041+.39*squat+.127*down-.109*rest_pose,.015,.26-.10*press)
	_delta=Vector3(0,0,.16*squat-.135*launch+.117*rest_pose)
	_joint(TORSO,lean)
	_joint(HEAD,-.87*lean-.13*down)
	for i in 2:
		var s:=float(i*2-1)
		_reach(i,Vector3(s*arms.x,arms.y,arms.z),Vector3(s*.74,-1.,.25))
	_leap=.041*sin(PI*smoothstep(.21,.58,p))

func _attack_feet(p:float,speed:float,grounded:bool):
	var kick:=(kind==1 and combo_stage>=2) or (kind==2 and combo_stage==2) or (default_extra and combo_stage==3)
	var locked:=smoothstep(.02,.21,p)*(1.-smoothstep(.71,.97,p)) if kick else 0.
	if not grounded:
		# Carry jump momentum through the torso while the legs scissor to balance.
		var rise:=smoothstep(-5.,7.,vertical_speed)
		var front:=(_flight_side+combo_stage)%2
		var accent:=sin(PI*p)
		var engaged:=combo_stage%2 if kind==1 else 1
		if kick:front=1-engaged
		var knee:=.61+.62*rise+.28*accent
		if kind==0 and combo_stage==3:knee+=.48*sin(PI*smoothstep(0.,.36,p))
		_leg(front,knee,-1.25-.42*accent,.04,.16)
		if not kick:_leg(1-front,-.23+.29*rise,-.65-.47*rise,-.15,.14)
		_delta.y+=.045*accent
		_lift*=.12
		return
	if speed<.18:return
	# Short combat footwork in actor space. The attack direction stays independent
	# of movement, including when backing away or crossing laterally.
	var amount:=smoothstep(.13,2.25,speed)*(1.-locked)
	if combo_stage==3 and kind in [0,2]:amount*=.42
	if amount<.005:return
	var forward:=-step_vec.z
	var sideways:=step_vec.x
	if step_vec.length_squared()<.02:forward=speed
	for i in 2:
		var thigh:Quaternion=_rot[THIGH+i]
		var shin:Quaternion=_rot[SHIN+i]
		var foot:Quaternion=_rot[FOOT+i]
		var s:=float(2*i-1)
		var cycle:=phase+i*PI
		var planted:=sin(cycle)
		var rise:=maxf(0.,-cos(cycle))
		var slide:=planted*clampf(sideways*.060,-.22,.22)
		var width:=.13+s*slide
		var stride:=clampf(forward*.060,-.34,.34)
		_plant(i,planted*stride+s*.05,.176*rise,width,-rise*.21)
		_rot[THIGH+i]=thigh.slerp(_rot[THIGH+i],amount)
		_rot[SHIN+i]=shin.slerp(_rot[SHIN+i],amount)
		_rot[FOOT+i]=foot.slerp(_rot[FOOT+i],amount)

func _mantle(p:float):
	# Pull by the sill, draw a knee through, push off and settle the trail foot.
	# The lip is in avatar space, so the two wrists stay put as the hips rise.
	var pull:=smoothstep(.06,.52,p)
	var over:=smoothstep(.38,.81,p)
	var stand:=smoothstep(.64,1.,p)
	var fold:=sin(PI*smoothstep(.05,.97,p))
	var lead:=_flight_side
	var side:=float(lead*2-1)
	_lift=-.067-.30*fold+.06*stand
	_delta.z=-.092*fold
	_joint(TORSO,-.32-.79*fold+.23*stand,side*(.14-.32*over+.16*stand),.12*side*fold)
	_joint(HEAD,.24+.47*fold,-.12*side*(1.-stand))
	var grip:=(ledge-_delta)/_height-Vector3.UP*_lift
	for i in 2:
		var sign_x:=float(2*i-1)
		var release:=smoothstep(.40 if i==lead else .5,.79 if i==lead else .87,p)
		_reach(i,grip+Vector3(sign_x*.247,.034,-.027),Vector3(.6*sign_x,.15,.94))
		_turn_palm(i,Vector3.DOWN,.86)
		var arm_q:=_rot[ARM+i]
		var elbow_q:=_rot[FORE+i]
		_arm(i,-.49 if i==lead else .62,.60 if i==lead else .95,.23+.18*fold)
		_rot[ARM+i]=arm_q.slerp(_rot[ARM+i],release)
		_rot[FORE+i]=elbow_q.slerp(_rot[FORE+i],release)
	_leg(lead,1.15+.98*pull-.47*over,-1.77-.47*fold,.31,.23)
	_leg(1-lead,.18+.91*over,-.86-.97*fold,.19,.127)
	for i in 2:
		var land:=smoothstep(.49 if i==lead else .67,.84 if i==lead else 1.,p)
		var thigh:=_rot[THIGH+i]
		var shin:=_rot[SHIN+i]
		var ankle:=_rot[FOOT+i]
		_plant(i,.136 if i==lead else -.16,0.,.123)
		_rot[THIGH+i]=thigh.slerp(_rot[THIGH+i],land)
		_rot[SHIN+i]=shin.slerp(_rot[SHIN+i],land)
		_rot[FOOT+i]=ankle.slerp(_rot[FOOT+i],land)

func _air_dash(p:float):
	var path:=Vector3(dodge_vec.x,0,dodge_vec.z).normalized()
	if path.is_zero_approx():path=Vector3.FORWARD
	var side:=1. if path.x>=0. else -1.
	var drive:=smoothstep(0.,.19,p)*(1.-smoothstep(.63,1.,p))
	var turn:=atan2(-path.x,-path.z)
	var bank:=side*sin(PI*p)
	_pivot=Basis(Vector3.UP,turn*drive)
	_delta=path*(.16*drive)
	_joint(HEAD,.38*drive,-.22*bank,.12*bank)
	_lift=0.
	match kind:
		0:
			# Lead with one fist while the opposite knee drives forward.
			_joint(TORSO,-.19-.77*drive,.33*bank,.24*bank)
			_arm(1,1.41+1.11*drive,.54-.47*drive,.18)
			_arm(0,-.4-.64*drive,1.02,.34)
			_leg(0,.55+.62*drive,-1.26,.24,.15)
			_leg(1,-.39-.14*drive,-.67+.34*drive,-.07,.08)
		1:
			# A sideways stage leap. Both arms spread into an airborne flourish.
			_joint(TORSO,-.12-.18*drive,.29*bank,.39*bank)
			_arm(0,.23-.78*drive,.16,.69+1.28*drive)
			_arm(1,.47+.78*drive,.25,.65+.94*drive)
			_leg(0,.48+1.11*drive,-.71+.46*drive,.13,.10)
			_leg(1,-.36-.53*drive,-1.09+.32*drive,.13,.16)
		2:
			# Feet-first reclined dive, a loose arm flailing behind.
			_joint(TORSO,.13+.50*drive,-.32*bank,.17*bank)
			_joint(HEAD,-.16-.42*drive,.32*bank,-.13*bank)
			_arm(0,-.56-.64*drive,.33,.27+.41*drive)
			_arm(1,.91+.99*drive,.84,.35+.52*drive)
			_leg(0,.51+1.12*drive,-1.68,.11,.19)
			_leg(1,.74+.74*drive,-.69+.57*drive,.19,.05)
		3:
			# The laptop is pulled close as the whole rig blinks forward.
			_typing()
			_joint(TORSO,-.2-.37*drive,.11*bank,.22*bank)
			_leg(0,.47+.54*drive,-1.14-.52*drive,.10,.12)
			_leg(1,-.13-.27*drive,-.85,.17,.13)
			_pivot=_pivot*Basis.from_scale(Vector3(1.-.16*drive,1.-.07*drive,1.+.19*drive))

func _parried(p:float,grounded:bool):
	var recoil:=sin(PI*smoothstep(0.,.27,p))
	var sag:=smoothstep(.12,.32,p)*(1.-smoothstep(.74,1.,p))
	var sway:=sin(p*TAU*2.3)*sag
	if grounded:_brace(.074+.12*sag,.23,.14)
	_joint(TORSO,.36*recoil-.56*sag,.25*sway,.19*sway)
	_joint(HEAD,.32*recoil-.43*sag,-.31*sway,.24*sway)
	for i in 2:
		var s:=float(i*2-1)
		_arm(i,-.15-.53*recoil+.21*sag+s*.15*sway,.38+.27*recoil,.20+.88*recoil,.15)
	_delta.z=.18*recoil
	_delta.x=.105*sway

func _strike(p:float):
	# Each clip has distinct preload, extension, follow-through and guard return.
	var stage:=clampi(combo_stage,0,3)
	var wind:=smoothstep(.0,.21,p)*(1.-smoothstep(.19,.43,p))
	var snap:=smoothstep(.184,.437,p)
	var pass_through:=smoothstep(.414,.674,p)
	var return_to_guard:=smoothstep(.63,.99,p)
	var energy:=snap*(1.-return_to_guard)
	var follow:=pass_through*(1.-return_to_guard)
	var finish:=stage==3
	var sign_:=float(2*(stage%2)-1)
	var arm_index:=stage%2
	var strength:=1.1 if finish else 1.
	_brace(.079+.10*wind+.035*energy,-.18,.105)
	_joint(TORSO,-.16-.23*energy+.085*wind,sign_*(.55*energy-.48*wind+.17*follow),.086*sign_*wind)
	_joint(HEAD,.08+.18*energy,sign_*(-.4*energy+.21*wind),-.08*energy)
	_delta.z=.07*wind-.19*energy*strength
	_delta.x=sign_*(.11*wind-.074*energy)
	_arm(0,.27,1.92,.09,.42)
	_arm(1,.32,1.96,.10,.48)
	if kind==3:
		if vibe_smack:
			_laptop_swing(sign_,wind,energy,finish)
			return
		# Dylan M stays with the keyboard while the agents take his command.
		_typing()
		_joint(TORSO,-.045-.12*energy,sign_*(.15*energy-.14*wind),.04*follow)
		_joint(HEAD,-.33+.32*energy,.045,-.08*sign_*follow)
		var point:=Vector3(sign_*.12,1.19,-.334)
		match stage:
			0:point+=Vector3(-.05,.27*wind-.045*energy,-.06*energy)
			1:point+=Vector3(.24*wind-.12*follow,.13*wind+.37*energy,-.43*energy)
			2:point+=Vector3(-.34*wind+.54*energy,.35*energy,-.27*energy)
			3:
				point+=Vector3(.09,.71*wind+.29*energy,-.51*energy)
				_reach(0,Vector3(-.28-.28*energy,1.18+.15*energy,-.31-.22*energy),Vector3(-1,-1,.15))
		_reach(arm_index,point,Vector3(sign_,-1,.2))
		_delta*=.22
		return
	if kind==1:
		# Stage choreography, mic sweep, left step kick, turning red heel finish.
		_joint(TORSO,-.04-.16*energy,sign_*(.48*energy-.43*wind),-.21*sign_*energy)
		if stage==0:
			_arm(1,.54,1.97,.08,.44,.12)
			_reach(0,Vector3(-.29-.43*wind+.23*energy,1.11+.30*wind+.52*energy,-.30-.64*energy),Vector3(-1,-1,.27))
		elif stage==1:
			_arm(0,-.26,.49,.41+energy*.97)
			_reach(1,Vector3(.24+.46*wind-.25*energy-.54*follow,1.29+.46*wind+.16*energy,-.25-.72*energy),Vector3(.95,-.32,.32))
		else:
			_kick(1 if finish else 0,p,wind,energy,follow,finish)
			if finish:
				_leap=.28*sin(PI*smoothstep(.22,.81,p))
				_pivot=Basis(Vector3.UP,TAU*smoothstep(.47,.957,p))
			_arm(1,.57,1.92,.09,.41,.19)
			_arm(0,-.28,.42,.25+.97*energy)
		return
	if kind==2:
		# Ragged, off-axis smacks. Braeden winds up the entire torso before a slam.
		var right:=stage!=1
		var side:=1. if right else -1.
		_brace(.12+.051*wind+.049*energy,-.1,.16)
		_joint(TORSO,-.29-.19*energy,side*(.74*energy-.58*wind),-.23*side*wind+.21*side*follow)
		_arm(0,-.32,.62,.41)
		_arm(1,-.18,.42,.42)
		var target:=Vector3(.31*side,.98,-.38)
		if stage==1:
			# Compress into a hunch, then spread both arms to release the odor.
			_brace(.13+.17*wind-.09*energy,.05,.19)
			_joint(TORSO,-.36-.42*wind+.56*energy,-.13*wind,.11*follow)
			_joint(HEAD,-.13+.25*energy,-.28*energy)
			for i in 2:_arm(i,.41-.67*energy,1.23*wind+.37,.18+1.15*energy,.17)
		elif stage==0:
			target+=Vector3(side*(.42*wind-.29*energy-.57*follow),.35*wind+.24*energy+.17*follow,-.63*energy)
			_reach(1 if right else 0,target,Vector3(side,.18,.7))
		elif stage==2:
			_kick(1,p,wind,energy,follow,false)
			_leg(1,.41+1.14*energy,-.66-.86*wind+.42*energy,-.02,.06+.81*wind-.24*follow)
		else:
			_joint(TORSO,-.16+.42*wind-.92*energy,.15*energy-.21*wind,.07*energy)
			_joint(HEAD,.24+.4*energy)
			_brace(.049+.32*energy,.11,.22)
			for i in 2:
				var s:=float(i*2-1)
				_reach(i,Vector3(s*(.28-.14*energy),1.15+.89*wind-.71*energy,-.29-.58*energy),Vector3(s,.17,.39))
		return
	if finish:
		if default_extra:_kick(1,p,wind,energy,follow,false)
		else:_squat_throw(p)
		return
	var target:=Vector3(.18*sign_,1.25,-.32)
	var elbow_hint:=Vector3(sign_,-.83,.5)
	if stage==2 and not default_extra:
		# A wide left hook comes through center, with the shoulders still
		# following the hand even after contact.
		_joint(TORSO,-.24,-.86*energy+.52*wind-.14*follow,.16*energy)
		target+=Vector3(-.61*wind+.17*energy+.32*follow,.21*wind+.13*energy,-.66*energy)
		elbow_hint=Vector3(-1.,.2,.14)
	else:
		target+=Vector3(sign_*(.24*wind-.14*energy-.05*follow),.06*wind+(.22 if stage==0 else .10)*energy,-.77*energy+.21*wind)
	if not default_extra:
		# Separate the loaded hands as the shoulders cross, keeping both bells
		# clear of the chest during the opposite hand's recovery.
		_reach(1-arm_index,Vector3(-sign_*.50,1.33+.10*wind,-.438-.056*energy),Vector3(-sign_,-1.,.1))
	_reach(arm_index,target,elbow_hint)
	_leap=.027*energy

func _kick(i:int,p:float,wind:float,energy:float,follow:float,high:bool):
	var side:=2.*i-1.
	var tuck:=smoothstep(.0,.22,p)*(1.-smoothstep(.62,.99,p))
	var knee:=wind+.6*follow
	_brace(.038+.072*wind,.016,.053)
	_joint(TORSO,-.14+.42*energy,.18*side*(energy-wind),-.23*side*energy)
	_joint(HEAD,.086-.31*energy,-.22*side*energy,.16*side*energy)
	_arm(i,-.43*energy,.29,.29+.71*energy)
	_arm(1-i,.48,1.53,.18,.34)
	var hip:=.29+tuck*1.04+.51*energy+.21*knee+(.29 if high else .0)*energy
	_leg(i,hip,-.41-1.36*knee-.21*tuck+.42*energy,-.13+.21*energy,.064+.16*knee,.18*signf(follow)*follow)
	_delta.x=-side*.092*tuck

func _evade(p:float):
	var path:=Vector3(dodge_vec.x,0,dodge_vec.z).normalized()
	if path.is_zero_approx():path=Vector3.FORWARD
	var axis:=Vector3.UP.cross(path).normalized()
	var side:=1. if path.x>=0. else -1.
	var tuck:=smoothstep(0.,.25,p)*(1.-smoothstep(.69,.99,p))
	var fall:=sin(PI*p)
	var recovery:=sin(PI*smoothstep(.66,1.,p))
	var spin:=smoothstep(.065,.94,p)
	_lift=-.14*fall
	_delta=path*(.12*tuck-.12*recovery)
	_joint(HEAD,-.33*tuck,-.28*path.x,0.)
	if kind==0:
		# Offset shoulder roll. The roll axis is transverse to travel, even
		# on a left/right evade. Dylan springs up out of the tuck.
		var power:=0. if default_extra else 1.
		var roll_axis:=(axis+path*side*.24*power).normalized()
		_pivot=Basis(roll_axis,TAU*spin)*Basis(Vector3.UP,.27*side*tuck)
		_joint(TORSO,-.69*tuck,.31*side*tuck,.27*side*tuck)
		_leap=.075*sin(PI*spin)*power
		for i in 2:
			var s:=float(2*i-1)*side
			_leg(i,.39+(1.42+.23*s)*tuck,-.79-1.52*tuck,.35+.11*tuck,.08)
			_arm(i,.41+(.94+.19*s)*tuck,1.04+.83*tuck,.16+.11*(1.-tuck),.27)
	elif kind==1:
		# A dancer's turning hop. One knee draws up as his free arm sweeps
		# out. Hold the mic close so it doesn't clip his head on the turn.
		_pivot=Basis(Vector3.UP,-TAU*spin*side)*Basis(axis,.27*fall)
		_joint(TORSO,-.11*fall,-.27*side*recovery,.11*side*fall)
		_joint(HEAD,.082,-.67*side*sin(TAU*spin),.11*side)
		_leg(0,.24+1.15*tuck,-.62-.84*tuck,.18,.12+.44*tuck)
		_leg(1,.3-.69*tuck,-.6+.41*tuck,.21-.64*tuck)
		_arm(0,.31+1.31*fall,.52,.3+1.22*tuck)
		_arm(1,.58,1.95,.07,.39,.18)
		_leap=.31*sin(PI*spin)
	elif kind==2:
		# A low skating slide with one shoe out in front. One trailing
		# hand catches his weight and a deep stagger sells the recovery.
		var leading:=0 if side<0 else 1
		_lift=-.45*tuck
		_pivot=Basis(Vector3.UP,atan2(-path.x,-path.z)*tuck)
		_joint(TORSO,-.22+.71*tuck,.46*side*tuck,.28*side*tuck)
		_joint(HEAD,-.47*tuck,-.42*side*tuck,-.12*side*tuck)
		_leg(leading,.34+.92*tuck,-.65+.38*tuck,.18,.1+.15*tuck)
		_leg(1-leading,.39+.78*tuck,-.72-1.34*tuck,.33,.14+.48*tuck)
		_arm(leading,.17+1.1*tuck,.49,.54,.28)
		_arm(1-leading,-.18-.67*tuck,.21,.21)
	else:
		# A compressed digital sidestep with a quick snap back to typing.
		_pivot=Basis(axis,.44*fall)*Basis(Vector3.UP,.44*side*tuck)
		_joint(TORSO,-.16-.25*tuck,-.41*side*tuck,.14*side*recovery)
		_joint(HEAD,.25*tuck,.14*side*tuck,0.)
		_leg(0,.38+.73*fall,-.68-.45*fall,.26,.05+.12*tuck)
		_leg(1,.46-.86*tuck,-.79-.52*fall,.38,.11)
		_arm(0,.33-.86*fall,.24,.41)
		_arm(1,.18+.67*fall,1.34+.45*fall,.06,.24)
		# Only the mesh contracts. Hit detection remains entirely in rival.gd.
		var jump_cut:=smoothstep(.16,.35,p)*(1.-smoothstep(.59,.8,p))
		_pivot=_pivot.scaled(Vector3(1.-.34*jump_cut,1.-.17*jump_cut,1.+.25*jump_cut))
		_leap=.13*sin(PI*spin)

func _special(p:float):
	var wind:=sin(PI*smoothstep(0.,.50,p))
	var hit:=smoothstep(.18,.48,p)*(1.-smoothstep(.70,1.,p))
	match kind:
		0:
			_joint(TORSO,-.33*wind+.26*hit,-.33*wind,.04*hit)
			if skill==0:
				_arm(0,-.32,.29,.55+.32*hit)
				_arm(1,1.43+1.14*hit,.58-.39*hit,.16)
			elif skill==1:
				_arm(0,1.32+.65*hit,.65,.58)
				_arm(1,1.27+.61*hit,.74,.55)
				_leg(0,.68+.57*hit,-1.28,.31,.18)
				_leg(1,.33,-.48,.13,.23)
			else:
				_arm(0,.13,.38,.26+1.14*hit,0.,1.89*hit)
				_arm(1,.13,.38,.26+1.14*hit,0.,1.89*hit)
		1:
			_joint(TORSO,-.16*wind+.21*hit,-.16,.08)
			_joint(HEAD,.1+.11*hit,.16,-.12)
			_arm(1,.51,2.04,.07,.39,.17)
			if skill==0:
				_arm(0,.34+1.19*hit,.43,.41+.62*hit,.35)
			elif skill==1:
				# Point the echo toward the front of the stage.
				_joint(TORSO,-.14*hit,.38*wind-.59*hit,.1)
				_reach(0,Vector3(-.34+.31*hit,1.34+.16*hit,-.39-.59*hit),Vector3(-1,-1,.15))
		2:
			_joint(TORSO,-.29-.16*wind,.43*(hit-wind),-.11)
			_joint(HEAD,.21,.13,.1)
			if skill==0:
				_arm(0,-.29+.53*hit,.47+1.09*hit,.52+.23*hit)
				_arm(1,.36+.66*hit,.43+1.09*wind,.57+.45*hit)
			elif skill==1:
				# Draw the can beside his ear, then pitch across the body.
				_joint(TORSO,-.22-.31*hit,.69*(hit-wind),-.24*hit)
				_reach(1,Vector3(.35-.52*hit,1.36+.44*wind,-.22+.42*wind-.69*hit),Vector3(1,.4,.2))
				_arm(0,.36-.67*hit,.39,.52+.52*hit)
			else:
				_brace(.07+.16*wind,.0,.21)
				_joint(TORSO,-.48*wind+.24*hit,-.13,.06)
				for i in 2:_arm(i,-.31+.69*hit,.68+.38*hit,.17+1.78*hit)
		3:
			_typing()
			if skill==0:
				_reach(0,Vector3(-.17-.27*hit,1.19+.27*hit,-.33-.16*hit),Vector3(-1,-1,.27))
			elif skill==1:
				_reach(1,Vector3(.15+.27*hit,1.18+.34*hit,-.33-.54*hit),Vector3(1,-1,.27))
			elif p<1.:
				_joint(HEAD,-.33+.46*hit,.04,.08*hit)
				for i in 2:
					var s:=float(2*i-1)
					_reach(i,Vector3(s*(.15+.57*hit),1.18+.42*hit,-.33-.08*hit),Vector3(s,-1,.27))

func land_slam():
	_slamming=.38

func _impact_landing():
	var p:=1.-_slamming/.38
	var drive:=smoothstep(.0,.24,p)*(1.-smoothstep(.33,1.,p))
	_brace(.075+.385*drive,.215,.192)
	_joint(TORSO,-.17-.76*drive,.38*drive,.19*drive)
	_joint(HEAD,.083+.4*drive,-.16,-.09*drive)
	_reach(1,Vector3(.27,.95-.921*drive,-.47),Vector3(1.,-.28,.27))
	_arm(0,-.39-.74*drive,.51+.62*drive,.38+.24*drive)
	_delta=Vector3(.082*drive,0,-.123*drive)

func _web_idle():
	# Grab high, push off, fold the knees wide around the cable, and rock
	# gently from the grip point. Only the visible rig leaves the capsule.
	var f:=flip
	var spring:=sin(PI*smoothstep(0.,.27,f))
	var curl:=smoothstep(.19,.71,f)
	var rise:=smoothstep(.11,.64,f)
	var hold:=smoothstep(.57,1.,f)
	var angle:=PI*smoothstep(.18,.84,f)+.116*sin(PI*smoothstep(.72,.98,f))
	var sway:=sin(breath*.61)
	_pivot=Basis(Vector3.BACK,.081*sway*hold)*Basis(Vector3.RIGHT,angle+.062*cos(breath*.53)*hold)
	_lift=-.196*spring
	_leap=.56*rise+.125*sin(PI*rise)+.042*hold*sin(breath*.83)
	_delta.x=.074*sway*hold
	_joint(TORSO,-.33*spring-.30*sin(PI*curl)+.076*hold,.085*sway*hold,.025*sway)
	_joint(HEAD,.54*spring-.36*curl+.082*hold,.23*hold*sin(breath*.47),-.083*hold)
	for i in 2:
		var side:=float(2*i-1)
		_leg(i,.16+.55*spring+(1.25+.09*side)*curl,-.36-.94*spring-1.79*curl,.09+.43*curl,.12+.615*curl,side*.068*hold)
		var grip:=Vector3(side*(.064-.024*rise),1.902-.939*curl+.063*side*hold,-.205-.167*curl)
		_reach(i,grip,Vector3(side,.04-.58*curl,.11),true)
	rope.visible=f>.085

func _gaming():
	# Pivot on alternating feet to show the gamepad to the chase camera.
	var turn:=smoothstep(.02,.91,flip)
	var lean:=smoothstep(.22,1.,flip)
	var beat:=.5+.5*sin(breath*1.67)
	var shift:=sin(breath*.88)*lean
	var tap:=sin(breath*5.7)
	_pivot=Basis(Vector3.UP,turn*(2.32+.036*shift))
	_lift=-.036-.062*lean-.027*beat*lean
	for i in 2:
		var s:=float(2*i-1)
		var step:=sin(PI*smoothstep(.04+.38*i,.51+.38*i,flip))
		_plant(i,s*.071,.094*step,.112+.054*lean)
	_joint(TORSO,-.09-.21*lean-.031*beat,-.088+.096*shift,-.079*shift)
	_joint(HEAD,-.17-.226*lean+.071*sin(breath*.57),.187*shift,.052*tap)
	var target:=Vector3(.081*shift,1.112+.059*beat+.011*tap,-.44)
	var tilt:=Basis.from_euler(Vector3(-.49+.121*beat,-.32*shift,.193*shift+.026*tap))
	for i in 2:
		var s:=float(i*2-1)
		var pinch:=tilt*Vector3(.107*s,-.009+.009*sin(breath*(7. if i==0 else 10.)),.034)
		_reach(i,target+pinch,Vector3(s*.89,-1.,.57))

func _held_props(dt:float,mode:String):
	if not is_inside_tree():return
	if _cube:DYLAN_POSE.TRICKS.update_cube(self,_cube,_dylan.trick,_dylan.trick_progress)
	if rope:
		if mode=="swing":_cable_age=0.
		_cable_age=move_toward(_cable_age,1. if mode=="hang" and rope.visible else 0.,dt*9. if dt>0 else 1.)
		rope.visible=_cable_age>.005
		if rope.visible:
			var near_hand:=to_local(limb_global("hand_l"))
			var far_hand:=to_local(hand_global())
			rope.position=(near_hand+far_hand)*.5
			rope.set_instance_shader_parameter(&"split_grip",(far_hand-near_hand)*.5)
			rope.scale=Vector3(_cable_age,1.,_cable_age)
	if _pad:
		var show_pad:=mode=="gaming" and flip>.051
		_pad_amount=move_toward(_pad_amount,1. if show_pad else 0.,dt*(6.7 if show_pad else 11.) if dt>0 else 1.)
		_pad.visible=_pad_amount>.003
		if _pad.visible:
			var a:=to_local(limb_global("hand_l"))
			var b:=to_local(hand_global())
			var axis:=(b-a).normalized()
			var up:=body.basis*Vector3(0,.87,-.49)
			var z:=axis.cross(up).normalized()
			if z.length_squared()>.5:
				var orientation:=Basis(axis,z.cross(axis),z)
				_pad.transform=Transform3D(orientation.scaled(Vector3.ONE*_pad_amount),.5*(a+b)+orientation*Vector3(0,.009,-.047))

func _recoil(dt:float):
	# Impulse is immediate and recovers with a quiet opposite movement.
	# Tilt away from the incoming side, or back on a frontal hit.
	var elapsed:=.5-_ouch
	var shock:=smoothstep(-.02,.052,elapsed)*(1.-smoothstep(.08,.33,elapsed))
	var settle:=.18*sin(PI*smoothstep(.2,.5,elapsed))
	var k:=shock-settle
	var x:=_hit_from.x
	var z:=_hit_from.z
	var bend:=Vector3(-.41*z,-.29*x,.49*x)*k
	_rot[TORSO]=Quaternion.from_euler(bend)*_rot[TORSO]
	_rot[HEAD]=Quaternion.from_euler(Vector3(-z*.19,-x*.29,x*.16)*k)*_rot[HEAD]
	_delta-=_hit_from*.11*k
	_ouch=maxf(0.,_ouch-dt)
	_flash.albedo_color=Color(1.,.015,.03,.57*smoothstep(0.,.46,_ouch))
	if _ouch<=0.:_overlay(_line)

func _floor_offset(check_tuck:bool)->float:
	# Find ground contact in avatar space, without changing the game capsule.
	# A toe or heel lands first depending on the current shoe rotation.
	var inv:=global_transform.affine_inverse()
	var low:=10.
	for side in 2:
		var foot:Transform3D=inv*_bones[FOOT+side].global_transform
		var sole:=foot.origin.y-.095*foot.basis.y.y
		var toe:=sole-.207*foot.basis.z.y
		var heel:=sole+.093*foot.basis.z.y
		low=minf(low,minf(toe,heel)-absf(foot.basis.x.y)*.065)
		if check_tuck:
			var elbow:Transform3D=inv*_bones[FORE+side].global_transform
			low=minf(low,minf(elbow.origin.y-.079,(elbow*FIST).y-.072))
			var knee:Transform3D=inv*_bones[SHIN+side].global_transform
			low=minf(low,knee.origin.y-.101)
	if check_tuck:
		var head:Transform3D=inv*_bones[HEAD].global_transform
		low=minf(low,(head*Vector3(0.,.19,0.)).y-.202*_height)
		var upper:Transform3D=inv*_bones[TORSO].global_transform
		low=minf(low,minf(upper.origin.y-.187,(upper*Vector3(0.,.42,0.)).y-.211))
	return low

func _glance(dt:float,mode:String):
	# Let the eyes find the target just before the head turns. Keep the
	# torso shader's pressure data independent from the face instance.
	var t:=breath/30.
	var gaze:=clampf(-gait.bank*1.35,-1.,1.)
	var raise:=0.
	var focus:=.57*weight
	if mode=="idle":
		match kind:
			0:
				gaze=smoothstep(.22,.34,rest)*(1.-smoothstep(.88,1.37,rest))
				raise=sin(PI*smoothstep(.18,1.53,rest))
			1:
				gaze=smoothstep(.74,.96,cos(10.*t-.7))
				raise=.78*smoothstep(.31,.99,cos(10.*t-1.13))
			2:
				gaze=-smoothstep(.24,.36,rest)*(1.-smoothstep(1.11,1.5,rest))
				raise=sin(PI*smoothstep(.26,1.49,rest))
			3:
				gaze=.76*tanh(4.*sin(32.*t+.9))
				raise=.82*smoothstep(.62,.99,cos(11.*t-.54))
		gaze+=.16*tanh(5.*cos(41.*t))
	elif mode=="command":
		focus=.91
		gaze=.31*sin(_command_time*2.6)+.27*_order()
	elif mode=="show":
		raise=.52+.29*cos(39.*t)
	elif mode=="gainer":
		focus=0.
		gaze=0.
		raise=_dylan.peace
	elif mode=="strain":
		focus=1.
	elif mode=="jump" and _dylan and _dylan.trick>=0:
		raise=.8
	elif mode in ["hit","cast","landing","impact"]:
		focus=.95
	if _ouch>0.:focus=1.
	var target:=Vector4(clampf(gaze,-1.,1.),raise-.85*focus,.41*raise-focus,0.)
	if kind==0 or kind==2:target=Vector4(target.x,target.z,target.y,0.)
	# Open into the characteristic smile on a greeting. Relax the mouth
	# as attention shifts to a landing, the controller or the keyboard.
	var closed:=.755+.245*focus
	if mode=="idle":
		match kind:
			0:closed=.923-.78*raise
			1:closed=.47+.453*sin(10.*t-.33)
			2:closed=.41-.35*raise+.42*smoothstep(2.1,3.2,rest)
			3:closed=.64-.38*raise
	elif mode=="show":
		closed=.08+.08*sin(39.*t)
	elif mode=="gainer":
		closed=1.-_dylan.peace
	elif mode=="jump" and _dylan and _dylan.trick>=0:
		closed=.23+.21*cos(_dylan.trick_progress*24.)
	if _ouch>0.:closed=1.
	var rate:=16. if closed > -_expression.w else 9.
	target.w=lerpf(_expression.w,-closed,1.-exp(-rate*dt)) if dt>0. else -closed
	var eyes:=1.-exp(-dt*31.) if dt>0. else 1.
	_expression=Vector4(lerpf(_expression.x,target.x,eyes),lerpf(_expression.y,target.y,eyes),
			lerpf(_expression.z,target.z,eyes),target.w)
	_bones[HEAD].set_instance_shader_parameter(&"pressure",_expression)

func _blink(dt:float):
	if _dylan and _dylan.wink>0.:
		# Negative closure drives a single eyelid. Keep a natural blink
		# from closing the other eye or leaving the wink on after a cancel.
		_blink_time=2.8
		_winking=true
		_bones[HEAD].set_instance_shader_parameter(&"blink",-_dylan.wink)
		return
	var was_blinking:=_blink_time<.19 or _winking
	_winking=false
	_blink_time-=dt
	if _blink_time<0.:
		_blink_time=3.4+sin(breath*2.+kind)
	if not was_blinking and _blink_time>=.19 and dt>0.:return
	var shut:=smoothstep(0.,.106,_blink_time)*(1.-smoothstep(.121,.19,_blink_time))
	_bones[HEAD].set_instance_shader_parameter(&"blink",shut)

func _fingers(dt:float,mode:String):
	# FK and IK both finish at the wrist. Curl the individual fingers in
	# local space, keeping the live grip anchors in exactly the same place.
	var curl:=Vector2(.14,.14)
	match mode:
		"run":curl=Vector2(.29,.29)
		"hit","block","hang","impact":curl=Vector2.ONE
		"swing","grapple":
			curl[_web_hand]=1.
			if _dylan:curl[1-_web_hand]=.14+.86*_dylan.brace
		"uppercut","stomp":curl=Vector2.ONE
		"command":curl=Vector2(.09+.71*_order(),.37)
		"terminal":curl[_tap_side]=.14+.22*sin(PI*_tap/.17)
		"gaming":curl=Vector2.ONE*(.22+.47*smoothstep(.064,.238,flip))
		"cast","airdash":curl=Vector2.ONE if kind==0 else Vector2(.06,.06)
		"show","intro":
			match kind:
				0:curl=Vector2(1. if mode=="intro" else .26,1.)
				1:curl=Vector2(.24 if mode=="show" else 0.,.23)
				2:curl=Vector2(.205 if mode=="show" else 0.,.23)
				3:curl=Vector2(.32,.14)
	for side in 2:
		# Iggy's microphone is permanently seated in his right hand.
		if side==1 and kind==1:continue
		var fore:=_bones[FORE+side]
		if fore.get_blend_shape_count()==0:continue
		if side==1 and _dylan:
			# Peace and Grip are both relative to the open hand.
			var peace:=_dylan.peace
			if fore.get_blend_shape_value(1)!=peace:fore.set_blend_shape_value(1,peace)
			curl[side]*=1.-peace
		var old:=fore.get_blend_shape_value(0)
		var amount:=move_toward(old,curl[side],dt*12.) if dt>0. else curl[side]
		if old!=amount:fore.set_blend_shape_value(0,amount)

func pose(dt:float,speed:float,grounded:bool,action:String,progress:float)->void:
	gait.plant=-1
	if not is_instance_valid(body):return
	# The throw's release point depends on the authored hand positions.
	var throwing:=kind==0 and not default_extra and combo_stage==3 and action=="hit"
	if dt>0. and not throwing:
		if _stride==0:
			if _ouch>0.:
				_ouch=maxf(0.,_ouch-dt)
				if _ouch<=0.:_overlay(_line)
			return
		_frame+=1
		if _stride>1 and _frame%_stride!=0 and action!="heels":
			_pose_elapsed+=dt
			return
	if dt>0.:dt+=_pose_elapsed
	_pose_elapsed=0.
	var p:=clampf(progress,0.,1.)
	var b:=sin(breath)
	breath=fposmod(breath+dt*2.78,TAU*30.)
	_delta=Vector3.ZERO
	_pivot=Basis.IDENTITY
	_leap=0.
	_lift=0.
	_rate=37.
	_slamming=maxf(0.,_slamming-dt)
	if kind==3:
		_tap=maxf(0.,_tap-dt)
		_command_time=_command_time+dt if vibe_chair else 0.
		_seat=move_toward(_seat,1. if vibe_chair else 0.,dt*5. if dt>0. else 1.)
		_chair.visible=_seat>.001
		if _chair.visible:
			_chair.scale=Vector3.ONE*(_height*smoothstep(0.,.85,_seat))
			_chair.set_instance_shader_parameter(&"cadence",_command_time)
		if vibe_chair:action="command"
		elif vibe_typing:action="terminal"
	var mode:=action
	var tag:=-1
	if _ground and not grounded:
		_flight_side=1 if sin(phase)>0. else 0
	elif not _ground and grounded and _last_vy<-1.5:
		_landing_force=clampf(-_last_vy/9.,.33,1.)
		_landing=.27
	_ground=grounded
	_last_vy=vertical_speed
	_landing=maxf(0.,_landing-dt)
	var stride_pose:=grounded and action in ["run","idle"] and _landing<=0. and _slamming<=0. and (flip<=0. or action=="run")
	_gait(speed,dt,stride_pose)
	if not grounded:
		_flight()
		if action in ["run","idle"]:mode="jump"
	elif _landing>0. and action in ["idle","run"]:
		mode="landing"
		var squash:=sin(PI*pow(1.-_landing/.27,.60))*_landing_force
		_brace(.055+.177*squash,.136,.103)
		_joint(TORSO,-.14-.42*squash)
		_joint(HEAD,.085+.12*squash)
		_arm(0,-.27,.35,.36+.25*squash)
		_arm(1,-.32,.46,.36+.25*squash)
	elif kind==3 and not vibe_live and action=="idle" and weight<.05:
		_typing()
	if kind==3:
		joints.Laptop.transform=_laptop_home
		for i in 2:
			var obj:=_helpers[i]
			obj.visible=action=="show" or action=="intro" and p>.32
			if not obj.visible:continue
			var side:=float(i*2-1)
			var bob:=sin(breath+PI*i)
			obj.position=Vector3(side*(.389+.018*bob),1.626-i*.195+.036*bob,-.084)
			obj.rotation=Vector3(-.05,PI+side*.18,.23*side+.053*b)
			obj.scale=Vector3.ONE*.44*(smoothstep(.32,.55,p) if action=="intro" else 1.)
		var typing:=action in ["cast","intro","show","hit","airdash","terminal"] or (not vibe_live and action=="idle" and weight<.05 and grounded)
		# The hands leave the deck on the first running frame. Retire the
		# prop with that pose and keep the opening effect on the return.
		_lap_amount=move_toward(_lap_amount,1.,dt*8. if dt>0. else 1.) if typing else 0.
		joints.Laptop.visible=_lap_amount>.002
		if joints.Laptop.visible:
			# The terminal opens at full keyboard scale as the panels come online.
			var lid:=.013*sin(breath*2.4) if typing else 0.
			joints.Laptop.set_instance_shader_parameter(&"pressure",Vector4(lid,0.,0.,1.-_lap_amount))
	if kind==2:
		# Only the roster pose holds the extra curl in his palm.
		_scent.visible=action=="show"
		if _scent.visible:
			_scent.position=Vector3(-.549,1.51+.027*b,-.29)
			_scent.scale=Vector3(-.76,.434,.34)
			joints.Flies.position.x=-.48
		else:
			joints.Flies.position.x=0.
		var frenzy:=1. if action in ["hit","cast","intro"] else 0.
		joints.Flies.rotation=Vector3(.21*sin(breath),breath*1.2,.2*b)
		joints.Flies.position.y=1.801+.056*b if action=="show" else 1.57+b*.18
		joints.Flies.scale=Vector3.ONE*(.72 if action=="show" else 1.+.21*frenzy*sin(PI*p))
	match action:
		"command":_command()
		"terminal":_typing()
		"show","intro":
			_perform(p,action=="intro")
			_rate=26.
		"hit":
			_strike(p)
			_attack_feet(p,speed,grounded)
			# Follow the contact with a short shoulder overshoot and a later
			# head counter-rotation. Keep the bar's release position exact.
			if kind!=0 or combo_stage!=3:
				var drum:=sin(PI*smoothstep(.4,.83,p))
				var side:=1. if combo_stage%2==0 else -1.
				_rot[TORSO]*=Quaternion.from_euler(Vector3(-.052,side*.11,-side*.078)*drum)
				_rot[HEAD]*=Quaternion(Vector3.UP,-side*.143*drum)
				_delta.z-=.043*drum
			_rate=96.
		"block":
			if grounded:
				var advance:=smoothstep(.14,2.3,speed)
				_lift=-.139+.018*b-.052*advance
				for i in 2:
					var tread:=phase+i*PI
					_plant(i,(.16 if i==0 else -.16)+cos(tread)*.135*advance,.102*advance*maxf(0.,sin(tread)),.151)
			_joint(TORSO,-.26+.031*b,.19+.055*cos(breath*.59),-.05+.051*_bank)
			_joint(HEAD,-.04-.029*b,-.13,-.04*b)
			for i in 2:_arm(i,.83+.033*b,1.71-.061*b,.115,.56,-.13)
		"mantle":
			_mantle(p)
			_rate=95.
		"dodge":
			_evade(p)
			_rate=72.
		"airdash":
			_air_dash(p)
			_rate=75.
		"cape","dive":
			_cape(speed,action=="dive")
		"parried":
			_parried(p,grounded)
			_rate=40.
		"stun":
			var dazed:=sin(2.77*breath)
			if grounded:_brace(.18-.055*dazed,-.19,.153)
			_joint(TORSO,-.27+.21*dazed,-.08+.22*b,.15*b)
			_arm(0,-.38-.13*b,.42+.16*b,.55+.13*dazed)
			_arm(1,-.31+.16*b,.62,.32+.11*b)
			_joint(HEAD,.18-.27*b,.19*dazed,-.14*dazed)
		"launched":DYLAN_POSE.launched(self,p)
		"cheer":
			var bounce:=sin(breath*2.7)
			_joint(TORSO,.12+.13*bounce,.14*b,.085*b)
			_joint(HEAD,.28+.12*bounce,-.18*b,-.04*b)
			_arm(0,2.37+.28*b,.56+.18*bounce,.56)
			_arm(1,2.67-.18*b,.46+.21*bounce,.66)
		"heels":
			mode="cast"
			STYLES[1].heels(self,p)
			# Keep the cast crossfade, then follow the exact contact beats.
			_rate=300.
		"cast":
			_special(p)
			var anticipation:=sin(PI*smoothstep(0.,.44,p))
			var push:=sin(PI*smoothstep(.23,.89,p))
			var side:=-1. if skill==1 else 1.
			_delta+=Vector3(.047*side*anticipation,-.034*anticipation,.052*anticipation-.068*push)
			_rot[HEAD]*=Quaternion.from_euler(Vector3(-.083*anticipation+.076*push,-.116*side*push,0))
			_rate=58.
	if _dylan:_dylan.sample(self,dt,speed,grounded,mode,p)
	if action=="hit":tag=combo_stage
	elif action=="cast":tag=skill
	var waiting:=allow_idle and grounded and action=="idle" and speed<.05 and _ouch<=0. and _slamming<=0.
	rest=rest+dt if waiting else 0.
	if _slamming>0. and grounded and action in ["run","idle"]:
		mode="impact"
		_impact_landing()
	if rope or _pad:
		var idle:=rest>2.85
		flip=move_toward(flip,1.,dt*(1.19 if rope else .97)) if idle else 0.
		if idle:
			_delta=Vector3.ZERO
			if rope:
				mode="hang"
				_web_idle()
			else:
				mode="gaming"
				_gaming()
	if overdrive:mode=overdrive.pose(self,mode,dt)
	if _ouch>0.:_recoil(dt)
	var root:=Transform3D(_pivot,_delta+Vector3.UP*_lift*_height)
	var striding:=stride_pose and mode in ["run","idle"]
	if default_extra:
		_blink_time-=dt
		if _blink_time<0.:_blink_time=3.6+sin(breath*2.+_model_index)
		glove_open=.52*(1.-weight) if mode in ["idle","run"] else .64 if mode in ["jump","landing","show","intro"] else 0.
		ROOKIE_STYLES[_model_index-4].animate(self,dt,mode)
	elif not (kind==3 and vibe_live and mode=="idle"):STYLES[kind].animate(self,dt,mode)
	_motion.sample(dt,mode,tag,_rate,_bones,_rot,_skin,root,_leap,striding)
	_fabric_motion.update(self,dt,speed,grounded)
	if not default_extra:
		preload("res://garment_fit.gd").apply(_bones)
		_glance(dt,mode)
		_blink(dt)
		if mode=="strain":_bones[HEAD].set_instance_shader_parameter(&"blink",smoothstep(.25,.76,p))
		_fingers(dt,mode)
	var center:=CENTRE*_height
	var base:=_motion.root
	# The feet travel in an arc around the hips when leaving an inversion.
	# Blend the hip height, not the rotating point at the bottom of the rig.
	var arc:=center-base.basis*center
	body.transform=Transform3D(base.basis,arc+base.origin)
	var height:=base.origin.y
	if is_inside_tree() and grounded and mode!="command" and (not striding or _motion.floor_fade<1.):
		var inverted:=mode=="hang" or (base.basis.y.y<.51 and mode!="dodge")
		var foot_y:=_floor_offset(mode=="dodge" or inverted)
		var support:=1.-smoothstep(.12,.47,flip) if mode=="hang" else 1.
		height-=foot_y*support
	if _motion.floor_fade<1.:
		height=lerpf(_motion.start_y,height,_motion.floor_fade)
	_motion.before_y=height
	body.position.y=arc.y+height+_motion.lift*_height
	_held_props(dt,mode)
	if kind==3 and is_inside_tree():
		_present_laptop=move_toward(_present_laptop,1. if action=="show" else 0.,dt*3.55 if dt>0. else 1.)
		var laptop:Node3D=joints.Laptop
		if _present_laptop>0. and laptop.visible:
			var mix_hand:=smoothstep(.49,1.,_present_laptop)
			var grip:Vector3=joints.Torso.to_local(limb_global("hand_l"))+Vector3(.045,.073,-.103)
			laptop.position=laptop.position.lerp(grip,mix_hand)
			# Carry the underside on the thumb pad. Clear the high knuckle
			# as the palm rolls upward, then settle the deck into the hand.
			var progress_lid:=_present_laptop
			var sweep:=smoothstep(.585,.755,progress_lid)*(1.-smoothstep(.786,.925,progress_lid))
			var lift:=.022*mix_hand+.021*sweep
			if action!="show":
				lift+=.009*smoothstep(.58,.71,progress_lid)*(1.-smoothstep(.94,1.,progress_lid))
			laptop.position.y+=lift
			laptop.rotation=laptop.rotation.lerp(Vector3(.078,-.45,-.063),mix_hand)
	if is_instance_valid(_bar) and is_inside_tree():_grips(action=="hit",p,dt)
	prior=action
