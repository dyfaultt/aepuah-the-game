extends SceneTree
## Author one continuous 360-degree sky. Run once when changing the cloud
## profiles, never at startup. The shader handles time of day and drift.
## godot --headless --path game --script ../tools/world/cloud_atlas.gd
const W:=4096
const H:=704
var rng:=RandomNumberGenerator.new()
var field:=FastNoiseLite.new()
var depth:=PackedFloat32Array()
var elevation:=PackedFloat32Array()

func _initialize():call_deferred("generate")

func lobe(x:float,y:float,rx:float,ry:float,rz:float,z:float,base:float,scale:float):
	# Each projected ellipsoid contributes its front surface. Soften joins
	# with a small smooth maximum to keep the vapor continuous.
	for v in range(maxi(1,floori(y-ry)),mini(H-1,ceili(y+ry))):
		var row:=v*W
		var e:=clampf((v-base)/scale,0.,1.)
		var dy:=(v-y)/ry
		var cap:=1.-dy*dy
		if cap<=0.:continue
		var w:=sqrt(cap)*rx
		for u in range(ceili(x-w),ceili(x+w)):
			var dx:=(u-x)/rx
			var d:=z+sqrt(maxf(0.,cap-dx*dx))*rz
			var k:=row+(u&(W-1))
			var m:=depth[k]
			if m>d+3.:continue
			if m>0.:
				var s:=maxf(0.,3.-absf(m-d))
				d=maxf(d,m)+s*s/12.
			depth[k]=d
			elevation[k]=e

func cloud(x:float,y:float,width:float,height:float,peak:float):
	# Wide base, one irregular tower and a skirt of small fragments.
	var segments:=clampi(ceili(width/height*2.1),5,16)
	var w:=width/segments
	lobe(x,y+height*.095,width*.53,height*.16,height*.30,0.,y,height)
	for i in segments:
		var t:=(i+.5)/segments
		var px:=x+(t-.5)*width+rng.randf_range(-.23,.23)*w
		var amt:=(.23+.77*exp(-pow((t-peak)*2.9,2.)))*rng.randf_range(.74,1.12)
		var h:=height*amt
		var rx:=w*rng.randf_range(.70,1.14)
		var ry:=h*rng.randf_range(.42,.63)
		var py:=y+h-ry
		var rz:=minf(h,rx)*rng.randf_range(.74,1.09)
		lobe(px,py,rx,ry,rz,0.,y,height)
		# Bright secondary lobes at the shoulders and shadow pockets
		# under them come from the depth gradient, not an outline.
		for j in 9:
			var a:=rng.randf_range(-.45,PI+.45)
			var r:=rng.randf_range(.11,.46)*minf(rx,ry)
			var q:=rng.randf_range(.58,1.01)
			var cx:=px+q*rx*cos(a)
			var cy:=py+q*ry*sin(a)
			lobe(cx,cy,r*1.12,r,r,.28*rz,y,height)
			if r>4.:
				var b:=a+rng.randf_range(-1.2,1.2)
				lobe(cx+r*cos(b)*.92,cy+r*sin(b)*.89,r*.39,r*.45,r*.43,.25*rz,y,height)
		var lower_y:=y+rng.randf_range(.025,.13)*height
		lobe(px,lower_y,rx*1.29,minf(.63*ry,.17*height),.64*rz,.63*rz,y,height)
	# Broken streaks along the flanks.
	for k in 8:
		var r:=rng.randf_range(.026,.125)*width
		var dx:=rng.randf_range(.35,.66)*width*(-1. if rng.randf()>.5 else 1.)
		var dy:=rng.randf_range(-.13,.16)*height
		lobe(x+dx,y+dy,r,rng.randf_range(.019,.052)*height,r*.17,0.,y,height)

func at(x:int,y:int)->float:
	return depth[clampi(y,0,H-1)*W+(x&(W-1))]

func bake()->ImageTexture:
	var image:=Image.create(W,H,false,Image.FORMAT_RGBA8)
	for u in W:
		var a:=TAU*(float(u)/W-.5)
		var px:=cos(a)*W/TAU
		var pz:=sin(a)*W/TAU
		var solar:=2.05-a
		var light:=Vector3(sin(solar)*.91,.86,-.38*cos(solar)).normalized()
		var side:=roundi(light.x*13.)
		for v in H:
			# Stretch high, fine-grained ice clouds in the prevailing wind.
			var h:=v+41.*sin(a*3.)+17.*sin(a*6.+v*.012)
			var thin:=field.get_noise_3d(px*.14,h*.65,pz*.14)
			var cirrus:=smoothstep(.115,.77,thin)*smoothstep(106.,290.,v)*(1.-smoothstep(540.,702.,v))
			if v>557 or v<55:
				image.set_pixel(u,v,Color(0.,0.,cirrus,0.))
				continue
			# Continuous domain warp across the meridian.
			var coarse:=field.get_noise_3d(px*.72,v*.56,pz*.72)
			var fine:=field.get_noise_3d(px*3.17,v*4.93,pz*3.17)
			var x:=roundi(u+coarse*13.+fine*3.)
			var y:=roundi(v+field.get_noise_3d(px*.6,v*.73+713.,pz*.6)*8.+fine*2.7)
			var z:=at(x,y)
			if z<=0.:
				image.set_pixel(u,v,Color(0.,0.,cirrus,0.))
				continue
			var e:=elevation[y*W+(x&(W-1))]
			var dx:=at(x-2,y)-at(x+2,y)
			var dy:=at(x,y-2)-at(x,y+2)
			var normal:=Vector3(dx,dy,4.).normalized()
			var lit:=normal.dot(light)
			var shade:=smoothstep(-4.,19.,at(x+side,y+10)-z+light.z*14.)
			var occlusion:=smoothstep(-2.,31.,at(x+side*2,y+24)-z+light.z*25.)
			var crease:=clampf((at(x,y+6)+at(x,y-6)+at(x+6,y)+at(x-6,y)-4.*z)*.027,0.,1.)
			var tone:=.34+.45*lit+.34*e-.16*shade-.13*occlusion-.11*crease+.17*fine+.16*coarse
			var edge:=smoothstep(.012,.63,lit)*(1.-smoothstep(5.,36.,z))
			var alpha:=smoothstep(0.,2.7,z)*(.93+.07*smoothstep(2.,16.,z))
			image.set_pixel(u,v,Color(clampf(tone,0.,1.),alpha,cirrus,edge))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

func generate():
	var start:=Time.get_ticks_msec()
	depth.resize(W*H)
	elevation.resize(W*H)
	rng.seed=923111
	field.seed=4121
	field.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	field.frequency=.042
	field.fractal_type=FastNoiseLite.FRACTAL_FBM
	field.fractal_gain=.54
	field.fractal_octaves=4
	# Centers progress clockwise from the southern plaza, past Memorial
	# at 2048 and round the low afternoon sun at 3200.
	for row in [
		[92,221,443,103,.71],[420,337,171,36,.56],
		[665,162,313,65,.39],[913,259,492,154,.76],
		[1221,205,294,56,.63],[1448,338,207,52,.63],
		[1680,203,408,111,.43],[1770,333,157,29,.71],
		[1933,148,248,41,.45],[2021,342,135,29,.53],
		[2315,244,377,138,.66],[2526,159,353,65,.42],
		[2830,300,283,72,.28],[2951,150,195,41,.57],
		[3339,147,331,60,.74],[3592,288,398,148,.42],
		[3890,164,237,56,.61],[3988,337,95,28,.51]
	]:
		cloud(row[0],row[1],row[2],row[3],row[4])
	var result:=ResourceSaver.save(bake(),"res://world/pacific_sky.res",ResourceSaver.FLAG_COMPRESS)
	print("SKY ATLAS ",error_string(result)," time=",(Time.get_ticks_msec()-start)*.001)
	quit(0 if result==OK else 1)
