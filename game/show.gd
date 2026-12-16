extends Node3D
# Shared environment, geometry and transient effects
const ORANGE=Color("ff822d")
const MINT=Color("26ffe3")
const LIME=Color("a2ff23")
const PINK=Color("ff54c9")
const GOLD=Color("ffdc35")
var mats={}
var sun:DirectionalLight3D
var env:Environment
var sky_material:ShaderMaterial
var red_haze:MeshInstance3D
var wall:MeshInstance3D
var sheets:MultiMeshInstance3D
var _storm_cutaway:=false
var _storm_values:=Vector4(0.,0.,1000.,0.)
var last_dusk=-1.0
var sounds={}
var music:AudioStreamPlayer
var slipstream:=AudioStreamPlayer.new()
var voice:=AudioStreamPlayer.new()
const RELEASE_LINES:=["quip_here","quip_mj","quip_tough","quip_gwen"]
var airflow:=0.
var taut:=false
var creak_delay:=0.
const DYLAN_SOUNDS:=["silk_cast","silk_set","silk_exit","silk_pull","slipstream","drive_up","launch_pop","drop_air","drop_hit","street_land","booyah"]
const STALL_SOUNDS:=["outhouse_door","outhouse_toot","outhouse_squeak","outhouse_flush"]
var props:Node3D
var action_fx
var afterimages
var finishing=preload("res://finishing_fx.gd").new()
var pool:Array=[]
var sound_idx=0
var silenced=false
const PROPS=preload("res://prop_mesh.gd")
const ACTION=preload("res://action_fx.gd")

class Loot extends MeshInstance3D:
	var lid:=MeshInstance3D.new()
	var beacon:=MeshInstance3D.new()
	var glow:MeshInstance3D
	var opened_at:=0.
	var emblem:=Sprite3D.new()

class Ray extends MeshInstance3D:
	var age:=0.
	var lifetime:=0.
	var width:=0.

class Score extends Label3D:
	var height:=0.
	var age:=0.

var chest_meshes: Array
var pad_meshes: Dictionary={}
var last_treat:ArrayMesh
var chests: Array[Loot] = []
var chest_count:=0
var opening: Array[Loot] = []
var ghost_meshes: Dictionary
var ghosts: Array[MeshInstance3D] = []
var beams: Array[Ray] = []
var beam_idx:=0
var scores: Array[Score] = []
var score_idx:=0
var unit_cube:=BoxMesh.new()
var bounce:DirectionalLight3D
var registrar_prop:Node3D
var party_prop:Node3D

func _ready():
	silenced=silenced or DisplayServer.get_name()=="headless"
	env=Environment.new()
	var we=WorldEnvironment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	sky_material=ShaderMaterial.new()
	sky_material.shader=load("res://cali.gdshader")
	sky_material.set_shader_parameter("pacific",preload("res://world/pacific_sky.res"))
	env.sky.sky_material=sky_material
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=5.0
	env.tonemap_exposure=1.045
	env.ssao_enabled=true
	env.ssao_radius=1.16
	env.ssao_intensity=2.68
	env.ssao_power=1.51
	env.ssao_light_affect=.56
	env.ssao_sharpness=.94
	env.fog_enabled=true
	env.fog_density=.00086
	env.fog_sky_affect=.03
	env.fog_light_energy=1.0
	env.glow_enabled=true
	env.glow_intensity=.41
	env.glow_strength=.74
	env.adjustment_enabled=true
	env.adjustment_saturation=1.10
	env.adjustment_contrast=1.18
	we.environment=env
	add_child(we)
	sun=DirectionalLight3D.new()
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_split_1=.108
	sun.directional_shadow_split_2=.255
	sun.directional_shadow_split_3=.552
	sun.directional_shadow_blend_splits=true
	sun.directional_shadow_max_distance=83.
	sun.directional_shadow_fade_start=.8
	sun.shadow_bias=.034
	sun.shadow_normal_bias=.96
	sun.shadow_blur=1.11
	add_child(sun)
	# Soft, unshadowed fill across the opposite side of the key. Parenting
	# it to the sun keeps both lights out of the dark elevator sequence.
	bounce=DirectionalLight3D.new()
	bounce.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	bounce.light_cull_mask=1
	bounce.light_specular=.28
	sun.add_child(bounce)
	lighting(0.)
	build_storm()
	for i in 10:
		var s=AudioStreamPlayer.new()
		add_child(s)
		pool.append(s)
	add_child(voice)
	for name_ in ["jump","step","hit","guard","power","miss","loot","go","fine","cut","win","defeat","event","select","roar","track","heel_click","twister","twister_pop"]+DYLAN_SOUNDS+STALL_SOUNDS+RELEASE_LINES:
		var path="res://sound/"+name_+".wav"
		if ResourceLoader.exists(path):
			sounds[name_]=load(path)
	add_child(slipstream)
	if sounds.has("slipstream"):
		slipstream.stream=sounds.slipstream
		slipstream.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		slipstream.stream.loop_end=roundi(slipstream.stream.get_length()*slipstream.stream.mix_rate)
	music=AudioStreamPlayer.new()
	add_child(music)
	if sounds.has("track") and not silenced:
		music.stream=sounds.track
		music.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		music.stream.loop_end=music.stream.get_length()*music.stream.mix_rate
		music.volume_db=-13
		music.play()
	props=Node3D.new()
	add_child(props)
	action_fx=ACTION.new()
	props.add_child(action_fx)
	afterimages=preload("res://afterimages.gd").new()
	props.add_child(afterimages)
	for i in 3:chest_meshes.append(PROPS.chest(i))
	last_treat=preload("res://healing_props.gd").make("pupperonies",1)
	for id in PROPS.LOOT.HEALS:
		var icon=PROPS.shrooms() if id=="shrooms" else preload("res://healing_props.gd").make(id)
		pad_meshes[id]=[PROPS.heal_pad(PROPS.LOOT.rank(id)),null,icon]
	registrar()
	for color in [ORANGE,MINT]:ghost_meshes[color]=PROPS.ghost(color)
	for i in 2:
		var ghost_prop:=MeshInstance3D.new()
		props.add_child(ghost_prop)
		ghosts.append(ghost_prop)
	for i in 12:
		beams.append(_new_ray())
	for i in 24:
		scores.append(_new_score())
	reset()

func audio(id:String,db=0.,pitch=1.):
	if silenced or not sounds.has(id):return
	var s=pool[sound_idx]
	sound_idx=(sound_idx+1)%pool.size()
	s.stream=sounds[id]
	s.pitch_scale=pitch
	s.volume_db=db
	s.play()

func quip(id:String):
	if silenced or not sounds.has(id):return
	voice.stream=sounds[id]
	voice.volume_db=-5. if id=="booyah" else -8.
	voice.play()

func reset():
	_storm_cutaway=false
	voice.stop()
	quiet_web()
	# Keep the effect tree and its rendering resources. A round returns all
	# borrowed slots, including those on a still-playing final attack.
	for n in props.get_children():
		if n!=action_fx and n!=afterimages:n.hide()
	finishing.reset()
	chest_count=0
	opening.clear()
	score_idx=0
	beam_idx=0
	action_fx.reset()
	afterimages.reset()
	wall.hide()
	sheets.hide()
	red_haze.hide()

func release(n:Node3D):
	if n is ACTION.Surface:action_fx.release(n)
	elif not finishing.finish(n):n.hide()

func present(n:Node3D,active:bool):
	finishing.present(n,active)

func bind_echo(n:Node3D):
	finishing.echo(n)

func spirit_alpha(n:MeshInstance3D,alpha:float):
	n.material_override.set_shader_parameter("opacity",alpha)

func _physics_process(dt:float):
	if get_parent().mode=="pause":return
	web_audio(get_parent(),dt)
	finishing.advance(dt)
	for s in scores:
		if not s.visible:continue
		s.age+=dt
		if s.age>=.56:
			s.hide()
			continue
		var u:=1.-s.age/.56
		s.position.y=s.height+.9*(1.-u*u)
		s.transparency=maxf(0.,1.-u*.56/.26)
	for beam_node in beams:
		if not beam_node.visible:continue
		beam_node.age+=dt
		if beam_node.age>=beam_node.lifetime:
			beam_node.hide()
			continue
		var w:=beam_node.width*(1.-.95*beam_node.age/beam_node.lifetime)
		beam_node.scale=Vector3(w,w,beam_node.scale.z)
		beam_node.transparency=smoothstep(.55,1.,beam_node.age/beam_node.lifetime)
	for i in range(opening.size()-1,-1,-1):
		var p:=opening[i]
		p.opened_at+=dt
		var u:=minf(1.,p.opened_at/.26)-1.
		p.lid.rotation.x=-1.94*(1.+u*u*(2.7*u+1.7))
		if u>=0.:opening.remove_at(i)

func lighting(dusk:float):
	if abs(dusk-last_dusk)<.025:return
	last_dusk=dusk
	sun.rotation_degrees=Vector3(-38+dusk*22,59.+dusk*20.,0)
	sun.light_color=Color("ffe2b9").lerp(Color("ff8b4f"),dusk)
	sun.light_energy=lerpf(2.26,1.12,dusk)
	bounce.global_rotation_degrees=Vector3(-25.,-133.,0.)
	bounce.light_color=Color("ffd0c2").lerp(Color("a0bfff"),dusk)
	bounce.light_energy=lerpf(.265,.172,dusk)
	env.ambient_light_color=Color("babffa").lerp(Color("aaa2ff"),dusk)
	env.ambient_light_energy=lerpf(.51,.405,dusk)
	env.fog_light_color=Color("d2c4df").lerp(Color("c47ac1"),dusk)
	sky_material.set_shader_parameter("dusk",dusk)
	sky_material.set_shader_parameter("horizon",Color("ffe9cb").lerp(Color("ff955a"),dusk))
	sky_material.set_shader_parameter("zenith",Color("195ee0").lerp(Color("312583"),dusk))
	sky_material.set_shader_parameter("cloudcolor",Color("fffbfc").lerp(Color("ffaaa1"),dusk))

func build_storm():
	red_haze=MeshInstance3D.new()
	red_haze.mesh=QuadMesh.new()
	red_haze.mesh.size=Vector2(2,2)
	red_haze.extra_cull_margin=800.
	red_haze.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fog=ShaderMaterial.new()
	fog.shader=load("res://storm_fog.gdshader")
	fog.render_priority=-101
	red_haze.material_override=fog
	add_child(red_haze)
	wall=MeshInstance3D.new()
	var cyl=CylinderMesh.new()
	cyl.top_radius=1.016
	cyl.bottom_radius=1.
	cyl.height=20
	cyl.cap_top=false
	cyl.cap_bottom=false
	cyl.radial_segments=160
	wall.mesh=cyl
	var sm=ShaderMaterial.new()
	sm.shader=load("res://barrier.gdshader")
	wall.material_override=sm
	wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wall)
	sheets=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=PlaneMesh.new()
	mm.mesh.orientation=PlaneMesh.FACE_Z
	mm.mesh.size=Vector2(.44,.59)
	mm.mesh.subdivide_depth=2
	mm.instance_count=10500
	mm.custom_aabb=AABB(Vector3(-396,-2,-396),Vector3(792,40,792))
	sheets.multimesh=mm
	var paper=ShaderMaterial.new()
	paper.shader=load("res://stamp.gdshader")
	paper.render_priority=3
	paper.set_shader_parameter("fine",load("res://fine.svg"))
	sheets.material_override=paper
	sheets.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in mm.instance_count:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_custom_data(i,Color(randf(),randf(),randf(),randf()))
	add_child(sheets)

func storm(center:Vector2,r:float,player_depth=0.):
	_storm_values=Vector4(center.x,center.y,r,player_depth)
	# The full-screen depth pass has zero contribution inside a clear 154 m
	# camera radius. The sheet particles extend outward from the storm wall.
	var cam:=get_viewport().get_camera_3d()
	var edge:=r
	if cam:edge-=center.distance_to(Vector2(cam.position.x,cam.position.z))
	red_haze.visible=edge<154. and not _storm_cutaway
	red_haze.material_override.set_shader_parameter("center",center)
	red_haze.material_override.set_shader_parameter("radius",r)
	red_haze.material_override.set_shader_parameter("immersion",player_depth)
	wall.visible=edge<320. and not _storm_cutaway
	sheets.visible=edge<160. and not _storm_cutaway
	wall.position=Vector3(center.x,9.95,center.y)
	wall.scale=Vector3(r,1,r)
	sheets.position=Vector3(center.x,0,center.y)
	var amount:=clampi(int(3200.+56.*r),3200,10500)
	if edge>90.:amount=roundi(amount*(1.-smoothstep(90.,160.,edge)))
	if sheets.multimesh.visible_instance_count!=amount:sheets.multimesh.visible_instance_count=amount
	sheets.material_override.set_shader_parameter("radius",r)

func set_storm_cutaway(active:bool):
	# An aerial story/command camera can sit outside a perfectly safe player.
	# Hide only the three storm draw calls; damage and map radius stay live.
	if active==_storm_cutaway:return
	_storm_cutaway=active
	storm(Vector2(_storm_values.x,_storm_values.y),_storm_values.z,_storm_values.w)

func mat(c:Color,glow:float):
	var k=Vector2i(c.to_rgba32(),int(glow*10))
	if mats.has(k):return mats[k]
	var m=StandardMaterial3D.new()
	m.albedo_color=c
	if glow>0:
		m.emission_enabled=true
		m.emission=c
		m.emission_energy_multiplier=glow
	if c.a<1:
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
	mats[k]=m
	return m

func item(parent:Node3D,mesh:Mesh,at:Vector3,c:Color,glow=0.):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=mat(c,glow)
	parent.add_child(n)
	n.position=at
	if glow>0 or c.a<1:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func box(parent:Node3D,at:Vector3,size:Vector3,c:Color,glow=0.):
	var b=BoxMesh.new()
	b.size=size
	return item(parent,b,at,c,glow)

func _new_chest() -> Loot:
	var p:=Loot.new()
	props.add_child(p)
	p.lid.name="Lid"
	p.lid.position=Vector3(0,.62,-.4)
	p.add_child(p.lid)
	p.beacon.name="Beacon"
	p.beacon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(p.beacon)
	p.emblem.texture=preload("res://art/loot.svg")
	p.emblem.hframes=10
	p.emblem.pixel_size=.0041
	p.emblem.position.y=.42
	p.emblem.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	p.emblem.shaded=false
	p.emblem.render_priority=2
	p.emblem.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emblem.visibility_range_end=24.
	p.beacon.add_child(p.emblem)
	p.glow=item(p,unit_cube,Vector3(0,.61,0),GOLD,3.5)
	p.glow.name="Glow"
	p.glow.scale=Vector3(1.21,.045,.79)
	for piece in [p,p.lid,p.beacon,p.glow]:
		piece.visibility_range_end=70.
		piece.visibility_range_end_margin=3.
	chests.append(p)
	return p

func chest(at:Vector3,tier,id=""):
	var p:=chests[chest_count] if chest_count<chests.size() else _new_chest()
	chest_count+=1
	display_loot(p,int(tier),id)
	p.transform=Transform3D(Basis.IDENTITY,at)
	p.lid.rotation=Vector3.ZERO
	p.beacon.transform=Transform3D(Basis.IDENTITY,Vector3(0,.84 if id in PROPS.LOOT.HEALS else 1.4,0))
	p.beacon.show()
	p.show()
	return p

func display_loot(p:Loot,tier:int,id:String):
	var pad=id in PROPS.LOOT.HEALS
	var meshes:Array=pad_meshes[id] if pad else chest_meshes[tier]
	p.lid.visible=not pad
	p.glow.visible=not pad
	p.emblem.hide()
	p.mesh=meshes[0]
	p.lid.mesh=meshes[1]
	p.beacon.mesh=meshes[2]
	p.glow.material_override=mat(PROPS.LOOT.INK[tier],2.2)
	if pad:heal_marker(p,id,PROPS.LOOT.ground_count(id))

# Reuse each pooled chest's billboard. Depth testing keeps it behind walls.
func heal_marker(p:Loot,id:String,quantity:int):
	if id=="pupperonies" and quantity==1:p.beacon.mesh=last_treat
	p.emblem.texture=preload("res://art/supply.svg")
	p.emblem.hframes=3
	p.emblem.frame=quantity if id=="pupperonies" else 0
	p.emblem.position.y=.85
	p.emblem.visibility_range_end=36.
	p.emblem.show()

func reveal(p:Loot,tier:int,id:String,loose:=false):
	display_loot(p,tier,id)
	var chapter=id in PROPS.LOOT.CHAPTER
	p.beacon.mesh=PROPS.TREASURE.marker(3 if loose else 2 if chapter else 1)
	p.emblem.position.y=.25 if loose else -.48
	p.emblem.visibility_range_end=4.5 if chapter and not loose else 24.
	p.glow.hide()
	p.beacon.show()
	p.emblem.texture=load("res://art/chapters.svg") if id in PROPS.LOOT.CHAPTER else preload("res://art/loot.svg")
	var atlas=PROPS.LOOT.CHAPTER if id in PROPS.LOOT.CHAPTER else PROPS.LOOT.EQUIPMENT+["shrooms"]
	p.emblem.hframes=atlas.size()
	p.emblem.frame=atlas.find(id)
	p.emblem.show()

func opened(p:Loot):
	p.opened_at=0.
	opening.append(p)
	p.beacon.hide()
	p.glow.hide()

func ring(at:Vector3,r:float,c:Color,life=.44,fixed=false,ground=false):
	return action_fx.ring(at,r,c,life,fixed,ground)

func tell(at:Vector3,facing:Vector3,reach:float,half_angle_radians:float,color:Color,windup_seconds:float,actor=null,shape:String="arc",width:float=0.):
	return action_fx.tell(at,facing,reach,half_angle_radians,color,windup_seconds,actor,shape,width)

func slash(at:Vector3,facing:Vector3,reach:float,half_angle_radians:float,color:Color,kind:int,combo_stage:int,shape:String="arc",width:float=0.,actor=null):
	return action_fx.slash(at,facing,reach,half_angle_radians,color,kind,combo_stage,shape,width,actor)

func parried(actor):
	return action_fx.parried(actor)

func dust(at:Vector3,velocity:Vector3,mode:String):
	action_fx.dust(at,velocity,mode)

func power(a,slot:int):
	action_fx.power(a,slot)

func quiet_web():
	slipstream.stop()
	airflow=0.
	creak_delay=0.
	taut=false

func web_audio(g,dt:float):
	if silenced or g.mode!="game" or not g.player or g.player.kind!=0 or not g.player.alive:
		if airflow>0. or slipstream.playing:quiet_web()
		return
	var a=g.player
	creak_delay=maxf(0.,creak_delay-dt)
	if a.swing<=0. or a.web.tension<.22:taut=false
	elif not taut and a.web.tension>.59 and creak_delay<=0.:
		taut=true
		creak_delay=.59
		audio("silk_pull",-9.,.96+minf(.26,a.velocity.length()*.01))
	var fast:bool=a.swing>0. or a.web_coast or a.duel.active or a.landing
	var goal:=smoothstep(7.,29.,a.velocity.length()) if fast else 0.
	airflow=lerpf(airflow,goal,1.-exp(-dt*(9. if fast else 6.)))
	if airflow<.01:
		airflow=0.
		if slipstream.playing:slipstream.stop()
	elif slipstream.stream:
		slipstream.volume_db=linear_to_db(.225*airflow)
		slipstream.pitch_scale=.77+.42*airflow
		if not slipstream.playing:slipstream.play()

func duel_event(a,event:String,point:Vector3):
	if event=="launch" or event=="slam" or event=="connect":
		action_fx.duel_contact(event,point)
	if not a.human:return
	var view=a.arena.dylan_view
	match event:
		"shot":audio("silk_cast",-4.,1.09 if a.duel.active else 1.)
		"connect","catch":audio("silk_set",-6.,1.15 if event=="connect" else .97)
		"release":audio("silk_exit",-7.,.94+.16*minf(1.,a.velocity.length()/24.))
		"land":
			view.hit=maxf(view.hit,.061)
			audio("street_land",-7.)
		"windup":audio("drive_up",-4.)
		"launch":
			view.hit=.137
			audio("launch_pop",-4.)
		"drop":audio("drop_air",-5.)
		"slam":
			view.hit=.19
			audio("drop_hit",-3.)

func thrusters(a,dt:float):
	action_fx.thrusters(a,dt)

func limb_trail(p1:Vector3,p2:Vector3,color:Color):
	action_fx.streak(p1,p2,color)

func _new_ray()->Ray:
	var n:=Ray.new()
	n.mesh=unit_cube
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	props.add_child(n)
	return n

# A swing owns one web through its entire lifetime. Brief helper and hazard
# beams share a separate ring of slots that shrink and retire together.
func beam(a:Vector3,b:Vector3,c:Color,lifetime=.2,width=.038,reuse=null):
	var n:Ray
	if lifetime>0.:
		if a.distance_squared_to(action_fx.eye)>62.*62.:return null
		n=beams[beam_idx]
		beam_idx=(beam_idx+1)%beams.size()
		n.age=0.
		n.lifetime=lifetime
		n.width=width
		n.transparency=0.
		n.material_override=mat(c,1.1)
	elif is_instance_valid(reuse):
		n=reuse
	else:
		n=_new_ray()
	if lifetime<=0.:finishing.web(n,c)
	var d:=b-a
	var length:=d.length()
	var upright:=Vector3.RIGHT if absf(d.y)>.99*length else Vector3.UP
	var basis_:Basis=Basis.looking_at(d,upright) if length>.001 else Basis.IDENTITY
	n.transform=Transform3D(basis_*Basis.from_scale(Vector3(width,width,maxf(.01,length))),(a+b)*.5)
	n.show()
	return n

func burst(at:Vector3,c:Color,count=10):
	action_fx.burst(at,c,count)

func ghost(parent:Node3D,color:Color,borrow:=true):
	var g:MeshInstance3D
	if parent==props and borrow:
		for slot in ghosts:
			if not slot.visible:
				g=slot
				break
	if g==null:
		g=MeshInstance3D.new()
		parent.add_child(g)
		if parent==props and borrow:ghosts.append(g)
	if not ghost_meshes.has(color):ghost_meshes[color]=PROPS.ghost(color)
	g.mesh=ghost_meshes[color]
	g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.transform=Transform3D.IDENTITY
	g.show()
	var hexes:ShaderMaterial
	if color.g<.84 and color.r>.8 and parent!=props:
		var shell=SphereMesh.new()
		shell.radius=.72
		shell.height=1.44
		shell.radial_segments=24
		shell.rings=16
		var shield=item(g,shell,Vector3.ZERO,color,1.)
		hexes=ShaderMaterial.new()
		hexes.shader=preload("res://action_guard.gdshader")
		shield.material_override=hexes
	finishing.spirit(g,not borrow or parent is CharacterBody3D,hexes)
	return g

func _exit_tree():
	music.stop()
	for s in pool:s.stop()

func registrar():
	if is_instance_valid(registrar_prop):
		registrar_prop.transform=Transform3D.IDENTITY
		registrar_prop.show()
		return registrar_prop
	# A flying filing cabinet with a mortarboard, folders and a blood-red tie.
	var n:=MeshInstance3D.new()
	n.mesh=PROPS.registrar()
	props.add_child(n)
	registrar_prop=n
	return n

func party_lights(frame:=Transform3D.IDENTITY):
	if party_prop:
		party_prop.transform=frame
		party_prop.show()
		return party_prop
	var lights=Node3D.new()
	props.add_child(lights)
	party_prop=lights
	lights.transform=frame
	for i in 6:
		var c=[MINT,PINK,GOLD][i%3]
		var lamp=OmniLight3D.new()
		lamp.light_color=c
		lamp.light_energy=7.
		lamp.omni_range=6.
		lamp.distance_fade_enabled=true
		lamp.distance_fade_begin=39.
		lamp.distance_fade_length=15.
		lights.add_child(lamp)
		lamp.position=Vector3(28.+4.*i,2.6,47)
		var cone=CylinderMesh.new()
		cone.top_radius=1.44
		cone.bottom_radius=.12
		cone.height=19.
		cone.radial_segments=12
		var ray_=item(lights,cone,lamp.position+Vector3.UP*9.,Color(c,.17),.68)
		ray_.rotate_z(-.36+i*.14)
	return lights

func stage_light(parent:Node3D):
	var rig=parent.get_node_or_null("DanceSpotlight")
	if rig:
		finishing.present(rig,true)
		return rig
	rig=Node3D.new()
	rig.name="DanceSpotlight"
	parent.add_child(rig)
	var spot=SpotLight3D.new()
	spot.light_color=Color("ff90da")
	spot.light_energy=29.
	spot.spot_angle=24.
	spot.spot_range=10.
	spot.distance_fade_enabled=true
	spot.distance_fade_begin=39.
	spot.distance_fade_length=15.
	spot.position=Vector3(0,7,0)
	spot.rotation.x=-PI*.5
	rig.add_child(spot)
	var beam_shape=CylinderMesh.new()
	beam_shape.top_radius=.10
	beam_shape.bottom_radius=2.35
	beam_shape.height=7.
	beam_shape.cap_bottom=false
	beam_shape.cap_top=false
	var cone=item(rig,beam_shape,Vector3(0,3.5,0),Color(1.,.12,.76,.09),.5)
	finishing.stage(rig,spot,cone)
	return rig

func _new_score() -> Score:
	var n=Score.new()
	n.font=preload("res://art/Anton.ttf")
	n.font_size=56
	n.pixel_size=.0058
	n.outline_size=13
	n.outline_modulate=Color("170e31")
	n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	n.shaded=false
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	props.add_child(n)
	return n

func tag(at:Vector3,words:String,tint:Color):
	var n:=scores[score_idx]
	score_idx=(score_idx+1)%scores.size()
	n.text=words
	n.position=at
	n.modulate=tint
	n.transparency=0.
	n.height=at.y
	n.age=0.
	n.show()

func cloud(at:Vector3,radius:float=5.2):
	action_fx.cloud(at,radius)

func level_up(a):
	# A column lands on the fighter. The outline lingers after the light recedes.
	if not a.column:
		var shape=CylinderMesh.new()
		shape.top_radius=.25
		shape.bottom_radius=.86
		shape.height=10.
		shape.cap_bottom=false
		shape.cap_top=false
		a.column=item(a,shape,Vector3.UP*5.,GOLD,.2)
		var column_ink=ShaderMaterial.new()
		column_ink.shader=preload("res://ascend.gdshader")
		a.column.material_override=column_ink
		a.glow=ShaderMaterial.new()
		a.glow.shader=preload("res://level_glow.gdshader")
	a.column.show()
	a.glow.next_pass=a.model._line
	update_level(a,0.)

func update_level(a,dt):
	var before=a.glow_time
	a.glow_time=maxf(0.,before-dt)
	var progress=1.-a.glow_time/1.2
	if before>1. and a.glow_time<=1.:
		burst(a.position+Vector3.UP*.3,GOLD,14)
	a.column.visible=a.glow_time>0.
	a.column.material_override.set_shader_parameter("progress",progress)
	a.glow.set_shader_parameter("progress",progress)
	if a.model._ouch<=0.:a.model._overlay(a.glow if a.glow_time>0. else a.model._line)
