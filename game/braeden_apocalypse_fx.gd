extends Node3D
## Presentation only. The controller owns every phase, target, hit and lifetime.
## No autonomous processing, physics, camera writes or permanent environment edits.
const REAPER=preload("res://braeden_reaper.gd")
const FORM=preload("res://braeden_form.gd")
const GAUNTLET=preload("res://braeden_gauntlet.gd")
var giant:Node3D
var _giant_cape:MeshInstance3D
var _game
var _controller
var _phase:="idle"
var _clock:=0.
var _saved_sky:Sky
var _sky:Sky
var _sky_paint:ShaderMaterial
var _rays:Node3D
var _ray_paint:ShaderMaterial
var _storm:MultiMeshInstance3D
var _water:MeshInstance3D
var _water_paint:ShaderMaterial
var _wave:MeshInstance3D
var _wave_paint:ShaderMaterial
var _strikes:Dictionary={}
var _army:Dictionary={}
var _captures:Dictionary={}
var _army_batch:MultiMesh
var _capture_batch:MultiMesh
var _flies_paint:ShaderMaterial
var _ring_paint:StandardMaterial3D
var _impact_paint:StandardMaterial3D
var _shadow_paint:StandardMaterial3D
var _crack_paint:StandardMaterial3D
var _debris_batch:MultiMesh
var _light_baseline:Dictionary={}
var _light_applied:Dictionary={}
var _rim:DirectionalLight3D

func bind(game,controller):
	_game=game
	_controller=controller
	REAPER.materials()
	giant=REAPER.proxy()
	add_child(giant)
	giant.scale=Vector3.ONE*40.
	for piece in giant.find_children("*","MeshInstance3D",true,false):piece.layers=3
	_giant_cape=preload("res://braeden_cape.gd").new()
	giant.add_child(_giant_cape)
	_giant_cape.layers=3
	_rim=DirectionalLight3D.new()
	_rim.light_color=Color("b698ed")
	_rim.light_energy=.65
	_rim.light_cull_mask=2
	_rim.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_rim.rotation_degrees=Vector3(-24.,-55.,0.)
	add_child(_rim)
	_rays=Node3D.new()
	add_child(_rays)
	_ray_paint=ShaderMaterial.new()
	_ray_paint.shader=preload("res://braeden_godray.gdshader")
	for i in 13:
		var a:=float(i)/13.*TAU
		var cone:=CylinderMesh.new()
		cone.top_radius=.6
		cone.bottom_radius=3.5+float(i%3)*1.3
		cone.height=130.
		cone.radial_segments=20
		cone.cap_top=false
		cone.cap_bottom=false
		var ray:=REAPER.mesh(_rays,cone,_ray_paint,Vector3(cos(a)*27.,62.,sin(a)*27.))
		ray.rotation=Vector3(.10*sin(a),0.,.10*cos(a))
		ray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flies_paint=ShaderMaterial.new()
	_flies_paint.shader=preload("res://braeden_form.gdshader")
	_flies_paint.set_shader_parameter(&"scatter",.12)
	_flies_paint.set_shader_parameter(&"fury",.5)
	_storm=_storm_cloud()
	add_child(_storm)
	_water_paint=ShaderMaterial.new()
	_water_paint.shader=preload("res://braeden_beer.gdshader")
	var sea:=PlaneMesh.new()
	sea.size=Vector2(440.,440.)
	sea.subdivide_width=90
	sea.subdivide_depth=90
	_water=REAPER.mesh(self,sea,_water_paint)
	_water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_wave_paint=ShaderMaterial.new()
	_wave_paint.shader=preload("res://braeden_tsunami.gdshader")
	_wave=REAPER.mesh(self,_wave_mesh(),_wave_paint)
	_wave.custom_aabb=AABB(Vector3(-540.,-1.,-540.),Vector3(1080.,30.,1080.))
	_wave.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sky_paint=ShaderMaterial.new()
	_sky_paint.shader=preload("res://braeden_apocalypse_sky.gdshader")
	_sky=Sky.new()
	_sky.sky_material=_sky_paint
	_sky.radiance_size=Sky.RADIANCE_SIZE_32
	_sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
	_ring_paint=REAPER.paint(Color("e4ad46"),0.,.5)
	_ring_paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_paint.emission_enabled=true
	_ring_paint.emission=Color("e8a237")
	_ring_paint.emission_energy_multiplier=1.2
	_impact_paint=REAPER.paint(Color("b39bd9"),0.,.6)
	_impact_paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_impact_paint.emission_enabled=true
	_impact_paint.emission=Color("6c3caf")
	_impact_paint.emission_energy_multiplier=.6
	_shadow_paint=REAPER.paint(Color("05030a"),0.,1.)
	_shadow_paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_crack_paint=REAPER.paint(Color("21122e"),0.,1.)
	_crack_paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_crack_paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	_debris_batch=_debris_shape()
	_army_batch=_army_shape()
	_capture_batch=_capture_shape()
	clear()

func focus()->Vector3:
	return giant.global_position+Vector3.UP*46. if is_instance_valid(giant) else Vector3(0.,60.,0.)

func clear():
	_restore_light()
	if is_instance_valid(_game) and _game.fx and _game.fx.env and _game.fx.env.sky==_sky and _saved_sky:
		_game.fx.env.sky=_saved_sky
	_saved_sky=null
	_phase="idle"
	_clock=0.
	if _giant_cape:_giant_cape.reset()
	hide()
	for node in _strikes.values():node.queue_free()
	for node in _army.values():node.queue_free()
	for node in _captures.values():node.queue_free()
	_strikes.clear()
	_army.clear()
	_captures.clear()
	if _water:_water.hide()
	if _wave:_wave.hide()

func _exit_tree():
	_restore_light()
	if is_instance_valid(_game) and _game.fx and _game.fx.env and _game.fx.env.sky==_sky and _saved_sky:
		_game.fx.env.sky=_saved_sky

func advance(dt:float):
	if not _controller or _controller.phase=="idle":
		if _phase!="idle":clear()
		return
	if is_instance_valid(_game) and _game.mode=="pause":return
	if _phase=="idle":
		_saved_sky=_game.fx.env.sky
		_game.fx.env.sky=_sky
		show()
	_phase=_controller.phase
	_tone_light()
	_clock+=dt
	var age:float=_controller.age
	var origin:Vector3=_controller.origin
	_sky_paint.set_shader_parameter(&"clock_time",_clock)
	_ray_paint.set_shader_parameter(&"clock_time",_clock)
	var arriving:=_phase=="arrival"
	if arriving:
		var reveal:=smoothstep(0.,2.8,age)
		giant.position=origin+Vector3.UP*lerpf(80.,14.,reveal)
		giant.scale=Vector3.ONE*40.
		giant.rotation=Vector3(0.,PI+.08*sin(age*.7),0.)
		_rays.position=origin
		_storm.position=origin
	else:
		giant.position=Vector3(0.,18.,-170.)
		giant.rotation=Vector3(0.,PI-.13,0.)
		_rays.position=giant.position
		_storm.position=giant.position
	_rays.visible=arriving or _phase=="warning"
	_giant_cape.follow(giant.get_child(0).global_transform,dt)
	_storm.rotation.y=_clock*.13
	_water.visible=_phase=="flood"
	_wave.visible=_phase=="flood" and age<6.
	if _water.visible:
		_water.position=Vector3(0.,_controller.water_height,0.)
		_water_paint.set_shader_parameter(&"clock_time",_clock)
		_wave.position=Vector3(origin.x,_controller.water_height,origin.z)
		_wave_paint.set_shader_parameter(&"clock_time",_clock)
		_wave_paint.set_shader_parameter(&"radius",maxf(1.,age*88.))
		_wave_paint.set_shader_parameter(&"height",lerpf(1.35,.22,smoothstep(.15,2.2,age)))
	_sync_strikes()
	_sync_captures()
	_sync_army()

func _storm_cloud()->MultiMeshInstance3D:
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=FORM.insect_mesh()
	batch.instance_count=1100
	var rng:=RandomNumberGenerator.new()
	rng.seed=140291
	for i in batch.instance_count:
		var t:=float(i)/float(batch.instance_count)
		var a:=t*TAU*9.+rng.randf()*.9
		var r:=18.+rng.randf()*23.
		var at:=Vector3(cos(a)*r,6.+t*108.,sin(a)*r)
		var basis:=Basis.from_euler(Vector3(rng.randf(),a,0.)).scaled(Vector3.ONE*rng.randf_range(7.,16.))
		batch.set_instance_transform(i,Transform3D(basis,at))
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=batch
	n.material_override=_flies_paint
	n.custom_aabb=AABB(Vector3(-60.,0.,-60.),Vector3(120.,125.,120.))
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func _wave_mesh()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 160:
		for strip in 8:
			for corner:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var a:=float(i+corner.x)/160.*TAU
				var t:=float(strip+corner.y)/8.
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(float(i+corner.x)/160.,t))
				st.add_vertex(Vector3(cos(a),0.,sin(a)))
	return st.commit()

func _strike_shape(kind:String,radius:float)->Node3D:
	var node:=Node3D.new()
	var tell:=Node3D.new()
	tell.name="Tell"
	node.add_child(tell)
	var ring:=TorusMesh.new()
	ring.inner_radius=radius-.11
	ring.outer_radius=radius+.11
	ring.rings=64
	ring.ring_segments=6
	REAPER.mesh(tell,ring,_ring_paint,Vector3.UP*.23)
	var inner:=REAPER.mesh(tell,ring,_ring_paint,Vector3.UP*.23,Vector3.ONE*.70)
	inner.rotation.y=PI*.25
	for k in 8:
		var a:=float(k)/8.*TAU
		var axis:=Vector3(cos(a),0.,sin(a))
		REAPER.rod(tell,axis*(radius*.82)+Vector3.UP*.23,axis*(radius*1.1)+Vector3.UP*.23,.065,_ring_paint)
	var limb:=Node3D.new()
	limb.name="Limb"
	node.add_child(limb)
	limb.add_child(GAUNTLET.foot() if kind=="foot" else GAUNTLET.fist())
	for piece in limb.find_children("*","MeshInstance3D",true,false):piece.layers=3
	var shock:=REAPER.mesh(node,ring,_impact_paint,Vector3.UP*.23)
	shock.name="Shock"
	var dark_ring:=TorusMesh.new()
	dark_ring.inner_radius=radius-.42
	dark_ring.outer_radius=radius+.42
	dark_ring.rings=64
	dark_ring.ring_segments=6
	var dark_shock:=REAPER.mesh(node,dark_ring,_shadow_paint,Vector3.UP*.19)
	dark_shock.name="DarkShock"
	var shade:=CylinderMesh.new()
	shade.height=.025
	shade.top_radius=radius
	shade.bottom_radius=radius
	shade.radial_segments=48
	var core:=REAPER.mesh(node,shade,_shadow_paint,Vector3.UP*.15)
	core.name="ShadowCore"
	var cracks:=Node3D.new()
	cracks.name="Cracks"
	node.add_child(cracks)
	REAPER.mesh(cracks,_crack_mesh(.17),_impact_paint,Vector3.UP*.24)
	REAPER.mesh(cracks,_crack_mesh(.12),_crack_paint,Vector3.UP*.25)
	var debris:=MultiMeshInstance3D.new()
	debris.name="Debris"
	debris.multimesh=_debris_batch
	var dust:=ShaderMaterial.new()
	dust.shader=preload("res://braeden_impact_debris.gdshader")
	debris.material_override=dust
	debris.custom_aabb=AABB(Vector3(-14.,-3.,-14.),Vector3(28.,20.,28.))
	debris.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(debris)
	var shade_plane:=PlaneMesh.new()
	shade_plane.size=Vector2(42.,42.)
	var shadow_material:=ShaderMaterial.new()
	shadow_material.shader=preload("res://braeden_shadow_impact.gdshader")
	shadow_material.set_shader_parameter(&"damage_radius",radius)
	var smoke:=REAPER.mesh(node,shade_plane,shadow_material,Vector3.UP*.26)
	smoke.name="ShadowSmoke"
	smoke.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func _sync_strikes():
	var keep:Dictionary={}
	for strike in _controller.strikes:
		var id:int=strike.id
		keep[id]=true
		if not _strikes.has(id):
			var made:=_strike_shape(strike.kind,strike.radius)
			add_child(made)
			_strikes[id]=made
		var n:Node3D=_strikes[id]
		n.position=strike.point
		n.position.y=maxf(n.position.y,float(_controller.water_height))
		var age:float=strike.age
		var warning:float=_controller.STRIKE_WARNING
		var expiry:float=warning+_controller.STRIKE_AFTER
		var tell:Node3D=n.get_node("Tell")
		var limb:Node3D=n.get_node("Limb")
		var shock:MeshInstance3D=n.get_node("Shock")
		var dark_shock:MeshInstance3D=n.get_node("DarkShock")
		var cracks:Node3D=n.get_node("Cracks")
		var debris:MultiMeshInstance3D=n.get_node("Debris")
		var core:MeshInstance3D=n.get_node("ShadowCore")
		var smoke:MeshInstance3D=n.get_node("ShadowSmoke")
		tell.visible=age<warning
		tell.rotation.y=-age*.9
		tell.scale=Vector3.ONE*(.93+.07*sin(age*19.))
		var drop:=smoothstep(warning-.44,warning,age)
		var retreat:=smoothstep(warning+.5,expiry,age)
		limb.position.y=lerpf(28.,0.,drop)+retreat*38.
		limb.rotation.z=.10*(1.-drop)
		limb.rotation.y=PI-.22
		if limb.has_node("KnightGauntlet/Fingers"):
			var curl:=smoothstep(warning-.10,warning+.16,age)
			for finger in limb.get_node("KnightGauntlet/Fingers").get_children():finger.rotation.x=-.16*curl
		shock.visible=false
		shock.scale=Vector3.ONE*(1.+maxf(0.,age-warning)*9.)
		shock.transparency=smoothstep(warning+.13,warning+.55,age)
		dark_shock.visible=false
		dark_shock.scale=shock.scale
		dark_shock.transparency=shock.transparency
		core.scale=Vector3.ONE*(.35+.65*drop)
		core.visible=false
		core.transparency=smoothstep(warning+.45,expiry,age)
		cracks.visible=age>=warning
		cracks.scale=Vector3.ONE*lerpf(.35,1.,smoothstep(warning,warning+.2,age))
		for piece in cracks.get_children():piece.transparency=smoothstep(warning+.65,expiry,age)
		debris.visible=age>=warning
		debris.material_override.set_shader_parameter(&"impact_age",maxf(0.,age-warning))
		smoke.material_override.set_shader_parameter(&"impact_age",age-warning)
	for id in _strikes.keys():
		if not keep.has(id):
			_strikes[id].queue_free()
			_strikes.erase(id)

func _army_shape()->MultiMesh:
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=FORM.insect_mesh()
	batch.instance_count=280
	var rng:=RandomNumberGenerator.new()
	rng.seed=229713
	for i in batch.instance_count:
		var a:=rng.randf()*TAU
		var t:=rng.randf()
		var p:=Vector3.ZERO
		if i<55:p=Vector3(cos(a)*.19,1.55+(t-.5)*.36,sin(a)*.16)
		elif i<155:p=Vector3(cos(a)*(.20+.07*t),.75+t*.64,sin(a)*.16)
		elif i<215:
			var side:=-1. if i%2==0 else 1.
			p=Vector3(side*(.29+t*.13),1.35-t*.57,sin(a)*.10)
		else:
			var side:=-1. if i%2==0 else 1.
			p=Vector3(side*.14+cos(a)*.06,.08+t*.72,sin(a)*.08)
		batch.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(0.,a,0.)).scaled(Vector3.ONE*1.7),p))
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	return batch

func _sync_army():
	var keep:Dictionary={}
	for soldier in _controller.army:
		var id:int=soldier.id
		keep[id]=true
		if not _army.has(id):
			var n:=MultiMeshInstance3D.new()
			n.name="ConvertedFlySoldier"+str(id)
			n.multimesh=_army_batch
			n.material_override=_flies_paint
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.custom_aabb=AABB(Vector3(-1.,-.2,-1.),Vector3(2.,2.7,2.))
			add_child(n)
			_army[id]=n
		var body:MultiMeshInstance3D=_army[id]
		body.position=soldier.point+Vector3.UP*(.04*sin(_clock*5.+id))
		var birth:=smoothstep(0.,.45,float(soldier.age))
		body.scale=Vector3(lerpf(1.9,1.,birth),lerpf(.35,1.,birth),lerpf(1.9,1.,birth))
		body.transparency=1.-minf(birth,clampf(float(soldier.get("left",2.)),0.,1.))
		var target=soldier.get("target")
		if is_instance_valid(target):
			var delta:Vector3=target.global_position-body.global_position
			if delta.length_squared()>.01:body.rotation.y=atan2(-delta.x,-delta.z)
	for id in _army.keys():
		if not keep.has(id):
			_army[id].queue_free()
			_army.erase(id)

func _capture_shape()->MultiMesh:
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=FORM.insect_mesh()
	batch.instance_count=180
	for i in batch.instance_count:
		var t:=float(i)/float(batch.instance_count-1)
		var a:=t*TAU*3.
		var point:=Vector3(cos(a)*.75,.2+t*2.4,sin(a)*.75)
		batch.set_instance_transform(i,Transform3D(Basis(Vector3.UP,a).scaled(Vector3.ONE*2.),point))
		batch.set_instance_custom_data(i,Color(fposmod(i*.713,1.),fposmod(i*.319,1.),fposmod(i*.133,1.),1.))
	return batch

func _sync_captures():
	var keep:Dictionary={}
	for capture in _controller.captures:
		var id:int=capture.id
		keep[id]=true
		if not _captures.has(id):
			var flies:=MultiMeshInstance3D.new()
			flies.name="EchoExtraction"
			flies.multimesh=_capture_batch
			flies.material_override=_flies_paint
			flies.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			flies.custom_aabb=AABB(Vector3(-2.,0.,-2.),Vector3(4.,8.,4.))
			add_child(flies)
			_captures[id]=flies
		var body:MultiMeshInstance3D=_captures[id]
		var t:=clampf(float(capture.age)/_controller.CAPTURE_TIME,0.,1.)
		body.position=capture.point
		body.rotation.y=t*TAU
		body.scale=Vector3(1.-t*.4,1.+t,1.-t*.4)
	for id in _captures.keys():
		if not keep.has(id):
			_captures[id].queue_free()
			_captures.erase(id)

func _crack_mesh(width:float)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng:=RandomNumberGenerator.new()
	rng.seed=230499
	for branch in 14:
		var angle:=float(branch)/14.*TAU
		var start:=Vector3(cos(angle)*2.,0.,sin(angle)*2.)
		for segment in 4:
			var r:=3.4+float(segment)*1.7+rng.randf()*.7
			var a:=angle+rng.randf_range(-.12,.12)
			var end:=Vector3(cos(a)*r,0.,sin(a)*r)
			var across:=(end-start).normalized().cross(Vector3.UP)*width*(1.-float(segment)*.14)
			for v:Vector3 in [start-across,start+across,end+across,start-across,end+across,end-across]:
				st.set_normal(Vector3.UP)
				st.add_vertex(v)
			start=end
	return st.commit()

func _debris_shape()->MultiMesh:
	var result:=MultiMesh.new()
	result.transform_format=MultiMesh.TRANSFORM_3D
	result.use_custom_data=true
	var shard:=SphereMesh.new()
	shard.radius=.15
	shard.height=.30
	shard.radial_segments=5
	shard.rings=3
	result.mesh=shard
	result.instance_count=180
	var rng:=RandomNumberGenerator.new()
	rng.seed=245197
	for i in result.instance_count:
		var a:=rng.randf()*TAU
		var at:=Vector3(cos(a),0.,sin(a))*rng.randf_range(.6,3.3)
		var basis:=Basis.from_euler(Vector3(rng.randf(),a,rng.randf())).scaled(Vector3(rng.randf_range(.4,1.7),rng.randf_range(.6,2.),rng.randf_range(.5,1.5)))
		result.set_instance_transform(i,Transform3D(basis,at))
		result.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	return result

func _tone_light():
	if not is_instance_valid(_game) or not _game.fx:return
	var fx=_game.fx
	# Capture any normal dusk update before applying this frame's treatment.
	var live:Dictionary={"sun_energy":fx.sun.light_energy,"sun_color":fx.sun.light_color,"ambient_energy":fx.env.ambient_light_energy,"ambient_color":fx.env.ambient_light_color,"fog_color":fx.env.fog_light_color}
	for key in live:
		if not _light_applied.has(key) or live[key]!=_light_applied[key]:_light_baseline[key]=live[key]
	_light_applied={"sun_energy":float(_light_baseline.sun_energy)*.42,"sun_color":(_light_baseline.sun_color as Color).lerp(Color("bab0d3"),.55),"ambient_energy":float(_light_baseline.ambient_energy)*.84,"ambient_color":(_light_baseline.ambient_color as Color).lerp(Color("958cbe"),.60),"fog_color":(_light_baseline.fog_color as Color).lerp(Color("504f65"),.80)}
	_apply_light(_light_applied)

func _apply_light(values:Dictionary):
	if values.is_empty() or not is_instance_valid(_game) or not _game.fx:return
	var fx=_game.fx
	fx.sun.light_energy=values.sun_energy
	fx.sun.light_color=values.sun_color
	fx.env.ambient_light_energy=values.ambient_energy
	fx.env.ambient_light_color=values.ambient_color
	fx.env.fog_light_color=values.fog_color

func _restore_light():
	_apply_light(_light_baseline)
	_light_baseline.clear()
	_light_applied.clear()
