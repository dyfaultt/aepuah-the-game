extends RefCounted
## Textures and reusable meshes for the streets, trees and skyline. All
## randomness uses local seeds so scenery changes cannot move a match spawn.
const FINISH=preload("res://street_finish.gdshader")
const CROWN=preload("res://orange_leaves.gdshader")
const AIR=preload("res://orange_breeze.gdshader")

static func prepare(c):
	var grain:=_surface_texture()
	var kinds:=["plain","asphalt","stone","shingle","paint","bark","glass","lawn","water","brick","mall","coping","bronze","wood"]
	for k in kinds.size():
		var m:=ShaderMaterial.new()
		m.shader=FINISH
		m.set_shader_parameter("patina",grain)
		m.set_shader_parameter("material_kind",k)
		c.paint[kinds[k]]=m
	c.lawnmat=c.paint.lawn
	var crown:=ShaderMaterial.new()
	crown.shader=CROWN
	crown.set_shader_parameter("sprays",_spray_texture())
	crown.set_shader_parameter("petals",_spray_texture(true))
	c.paint["crown"]=crown
	c.meshes["spray"]=_spray_mesh()
	c.meshes["frond"]=_frond()
	var octagon:=CylinderMesh.new()
	octagon.radial_segments=8
	octagon.rings=0
	octagon.height=1.
	c.meshes["stop"]=octagon
	c.meshes["body"]=_coachwork(c,[
		[.32,.848,2.02,-2.02,.22],[.47,.953,2.15,-2.15,.18],
		[.779,.94,2.117,-2.1,.18],[.92,.86,1.91,-1.96,.278],
		[1.,.798,1.187,-1.65,.155]])
	c.meshes["cabin"]=_coachwork(c,[
		[.967,.832,1.207,-1.664,.179],[1.405,.706,.565,-1.041,.162]])
	c.meshes["car_top"]=_coachwork(c,[
		[1.388,.73,.619,-1.109,.178],[1.476,.627,.412,-.94,.199]])
	var lamp:=StandardMaterial3D.new()
	lamp.vertex_color_use_as_albedo=true
	lamp.vertex_color_is_srgb=true
	lamp.roughness=.82
	lamp.cull_mode=BaseMaterial3D.CULL_DISABLED
	c.paint["leaf"]=lamp
	var lit:=lamp.duplicate() as StandardMaterial3D
	lit.emission_enabled=true
	lit.emission=Color("ffbf58")
	lit.emission_energy_multiplier=.51
	c.paint["light"]=lit

static func _surface_texture()->ImageTexture:
	# One repeating texture stores surface variation at four spatial scales.
	const W:=256
	var n:=FastNoiseLite.new()
	n.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed=51866
	n.frequency=.035
	n.fractal_octaves=4
	var coarse:=n.get_seamless_image(W,W).get_data()
	n.frequency=.115
	n.fractal_octaves=3
	var medium:=n.get_seamless_image(W,W).get_data()
	var data:=PackedByteArray()
	data.resize(W*W*4)
	var rng:=RandomNumberGenerator.new()
	rng.seed=218831
	for i in W*W:
		data[i*4]=coarse[i]
		data[i*4+1]=medium[i]
		data[i*4+2]=rng.randi()&255
		data[i*4+3]=rng.randi()&255
	var tex:=Image.create_from_data(W,W,false,Image.FORMAT_RGBA8,data)
	tex.generate_mipmaps()
	return ImageTexture.create_from_image(tex)

static func _spray_texture(flower:=false)->ImageTexture:
	# Hand-shaped sprays of small pointed leaves overlap to produce irregular
	# crown outlines. Rasterize once at startup for all tree scales and tints.
	var rng:=RandomNumberGenerator.new()
	rng.seed=6893 if flower else 63342
	var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 256 256">'
	svg+='<circle fill="#b6bbb9" cx="128" cy="128" r="37"/>'
	for j in 31:
		var angle:=j*2.4
		var spoke:=Vector2(cos(angle),sin(angle))*rng.randf_range(58.,109.)
		var center:=Vector2(128.,128.)+spoke
		svg+='<ellipse cx="%.1f" cy="%.1f" rx="18" ry="16" fill="#b3b8bd"/>'%[128.+spoke.x*.63,128.+spoke.y*.63]
		for k in range(24 if flower else 18):
			var pos:=center-spoke*float(k%8)*.084+Vector2(rng.randf_range(-13.,13.),rng.randf_range(-13.,13.))
			var scale_leaf:=rng.randf_range(.39,.927)
			var tone:String=["#8e859f","#d4c2ea","#e8e6fc","#f6f5f9","#ffffff","#ae94d7"][rng.randi_range(0,5)] if flower else ["#828596","#bbc0b3","#dde3bd","#f7f8ef","#fefefe","#e6e8e9"][rng.randi_range(0,5)]
			var path:="M-13 0Q-6 -14 14 -3Q0 10 -13 0"
			if flower:path="M0 -4C9 -13 13 -1 7 0C14 3 7 11 0 6C-9 10 -10 3 -6 0C-15 -5 -5 -12 0 -4"
			svg+='<path transform="translate(%.1f %.1f) rotate(%.1f) scale(%.2f)" d="%s" fill="%s"/>'%[pos.x,pos.y,rad_to_deg(angle)+rng.randf_range(-60.,60.),scale_leaf,path,tone]
			if flower and k%4==1:
				svg+='<circle cx="%.1f" cy="%.1f" r="1.45" fill="#fffacf"/>'%[pos.x,pos.y]
	var tex:=Image.new()
	tex.load_svg_from_string(svg+"</svg>")
	tex.fix_alpha_edges()
	tex.generate_mipmaps()
	return ImageTexture.create_from_image(tex)

static func _spray_mesh()->ArrayMesh:
	var t:=SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Five gently tilted layers bridge vertical and overhead views. Normals
	# face away from the crown center for a single continuous volume of light.
	for i in 5:
		var basis:=Basis(Vector3.UP,i*2.4)*Basis(Vector3.RIGHT,.19+i*.244)
		for k in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
			var v:Vector3=basis*Vector3(k.x-.5,.5-k.y,.081)
			t.set_normal((v+Vector3.UP*.427).normalized())
			t.set_uv(k)
			t.add_vertex(v*1.38)
	return t.commit()

static func _frond()->ArrayMesh:
	# Each leaflet grows out of a central rib. Outer leaflets hang and curl
	# toward the ground, opening gaps in the projected palm shadow.
	var t:=SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng:=RandomNumberGenerator.new()
	rng.seed=7231
	const N:=18
	for j in N:
		var q:=float(j)/N
		var end:=q+1./N
		var a:=Vector3(0,1.03*q-1.23*q*q,q)
		var b:=Vector3(0,1.03*end-1.23*end*end,end)
		var w:=.012*(1.-q*.83)
		var thick:=Vector3.RIGHT*w
		var pale:=Color(.95,.99,.78)
		for point in [a-thick,b-thick,b+thick,a-thick,b+thick,a+thick]:
			t.set_normal(Vector3.UP)
			t.set_color(pale)
			t.add_vertex(point)
		for d in [-1.,1.]:
			var length:=pow(sin(PI*(q+.019)),.61)*rng.randf_range(.199,.245)
			var fold:=Vector3(d*length*.59,-length*.335,length*.349)
			var tip:=Vector3(d*length,-length*rng.randf_range(.962,1.49),length*.94)
			var middle:=a+fold
			var outer:=a+tip
			var tone:Color=Color.WHITE.darkened(rng.randf_range(.01,.18))
			var normal:=Vector3(d*.46,1.,q*.84-.42).normalized()
			for point in [a,b,middle,b,middle,middle+(b-a)*.73,middle,middle+(b-a)*.73,outer]:
				t.set_color(tone)
				t.set_normal(normal)
				t.add_vertex(point)
	return t.commit()

static func breeze(c):
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.instance_count=188
	mm.custom_aabb=AABB(Vector3(-420,-2,-420),Vector3(840,55,840))
	var rng:=RandomNumberGenerator.new()
	rng.seed=1297
	for i in mm.instance_count:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	var mist:=MultiMeshInstance3D.new()
	mist.multimesh=mm
	var shader:=ShaderMaterial.new()
	shader.shader=AIR
	mist.material_override=shader
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(mist)

# Horizontal rings with clipped corners describe the bonnet, the raked
# windshield and the roof. Shared by every car, with per-instance paint.
static func _coachwork(c,rows:Array)->ArrayMesh:
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prior:=PackedVector3Array()
	for row in rows:
		var y:float=row[0]
		var w:float=row[1]
		var front:float=row[2]
		var rear:float=row[3]
		var cut:float=row[4]
		var ring:=PackedVector3Array([
			Vector3(-w+cut,y,front),Vector3(w-cut,y,front),
			Vector3(w,y,front-cut),Vector3(w,y,rear+cut),
			Vector3(w-cut,y,rear),Vector3(-w+cut,y,rear),
			Vector3(-w,y,rear+cut),Vector3(-w,y,front-cut)])
		if not prior.is_empty():
			for i in 8:
				var j:=(i+1)%8
				c._tri(tool,prior[i],ring[i],ring[j],Color.WHITE)
				c._tri(tool,prior[i],ring[j],prior[j],Color.WHITE)
		prior=ring
	for i in range(1,7):
		c._tri(tool,prior[0],prior[i+1],prior[i],Color.WHITE)
	return tool.commit()
