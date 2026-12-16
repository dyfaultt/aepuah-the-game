extends SceneTree
## Scripted camera moves over live game geometry. Review captions are external to the game.
const FACE:=preload("res://art/Anton.ttf")
const SHOTS:=[
	["ORANGE CIRCLE","CENTER   /   CHAPMAN & GLASSELL",Vector3(-13,77,55),Vector3(7,34,31),Vector3(0,0,-11),Vector3(0,0,0),61.,0.,105],
	["PLAZA PARK","CENTER   /   SOUTH ENTRANCE",Vector3(0.,1.65,13.05),Vector3(1.32,1.8,7.3),Vector3(0,2.7,0),Vector3(0,1.98,0),64.,0.,68],
	["OLD TOWNE","WEST   /   CHAPMAN AVE",Vector3(-56.,1.72,-9.7),Vector3(-42.,2.49,-10.63),Vector3(-49,4.1,18.),Vector3(-42,4,18),61.,0.,85],
	["DODGE COLLEGE","NORTHWEST   /   CYPRESS ST",Vector3(-140,1.73,-101),Vector3(-146,2.17,-109),Vector3(-166,7.2,-108),Vector3(-166,6.5,-107),62.,0.,69],
	["CHAPMAN UNIVERSITY","NORTH   /   WILLIAMS MALL",Vector3(-1.2,2.,-74),Vector3(1.39,2.9,-85.2),Vector3(0,8,-132),Vector3(0,7.,-132),54.,0.,69],
	["WILSON FIELD","NORTH   /   ROSE AVE",Vector3(-28.,8.,-153),Vector3(-49.,4.4,-158),Vector3(-52,1.,-170),Vector3(-58,1.45,-173),59.,.02,64],
	["REC PARK","EAST   /   CAMBRIDGE ST",Vector3(157.9,6.7,-32.),Vector3(159.,3.,-13.),Vector3(169.,2.,-11.),Vector3(172.,3.,-10.),59.,.15,63],
	["HART PARK PLUNGE","SOUTH   /   LOMITA AVE",Vector3(62.,4.4,159.51),Vector3(44,2.6,159.3),Vector3(44.5,1.38,171),Vector3(45,1.41,173.5),61.,.29,65],
	["CITRUS DRIVE-IN","SOUTH   /   LOMITA AVE",Vector3(-42,2.55,157),Vector3(-44,3.58,162.),Vector3(-49,5.25,177.5),Vector3(-49,5.89,177.5),55.,.84,75],
	["BACK AT THE CIRCLE","FREE WALK   /   PRESS V AT THE ROSTER",Vector3(-1.69,1.75,-9.33),Vector3(.7,1.93,-6.22),Vector3(0.,2.5,0.),Vector3(0,1.94,0),61.,1.,87]
]
var g
var layer:=CanvasLayer.new()
var plank:=Control.new()
var title:=Label.new()
var sub:=Label.new()
var bar:=ColorRect.new()
var flash:=ColorRect.new()
var frame:=0
var out:=""
var rehearsal:=false
func _initialize():call_deferred("run")

func cards():
	root.add_child(layer)
	layer.layer=120
	layer.add_child(plank)
	plank.position=Vector2(54,661)
	bar.color=Color("10222de8")
	plank.add_child(bar)
	var trim:=ColorRect.new()
	trim.color=Color("ffb03b")
	trim.size=Vector2(7.,97.)
	plank.add_child(trim)
	title.add_theme_font_override("font",FACE)
	title.add_theme_font_size_override("font_size",36)
	title.position=Vector2(25.,31.)
	title.add_theme_color_override("font_color",Color("fff8e8"))
	plank.add_child(title)
	sub.add_theme_font_size_override("font_size",15)
	sub.add_theme_color_override("font_color",Color("ffd799"))
	sub.position=Vector2(25.,10.)
	plank.add_child(sub)
	layer.add_child(flash)
	flash.size=Vector2(1440.,810.)
	flash.color=Color("071220")


func run():
	rehearsal="proof" in OS.get_cmdline_user_args()
	out=ProjectSettings.globalize_path("res://../previews/fixed/center/")
	DirAccess.make_dir_recursive_absolute(out)
	var proof:=Image.create(816,1530,false,Image.FORMAT_RGB8)
	seed(226784)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start(true)
	g.hud.hide()
	g.player.hide()
	if rehearsal:g.fx.music.stop()
	cards()
	flash.modulate.a=1.
	for i in SHOTS.size():
		var take:Array=SHOTS[i]
		var count:int=take[8]
		title.text=take[0]
		sub.text=take[1]
		bar.size=Vector2(maxf(FACE.get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x,sub.get_theme_font("font").get_string_size(sub.text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+53.,97.)
		g.campus.set_dusk(take[7])
		g.fx.lighting(take[7])
		g.cam.fov=take[6]
		for f in count:
			if rehearsal and f not in [10,int(count/2),count-11]:continue
			var t:=float(f)/(count-1)
			var travel:=lerpf(t,smoothstep(0.,1.,t),.46)
			var a:Vector3=take[2]
			var b:Vector3=take[4]
			g.cam.position=a.lerp(take[3],travel)
			g.cam.look_at(b.lerp(take[5],travel))
			g.campus.rooms.focus(g.cam.position,true)
			var alpha:=smoothstep(0.,12.,f)*smoothstep(0.,10.,count-f)
			plank.position.x=52.-24.*(1.-alpha)
			plank.modulate.a=alpha
			var mixin:=smoothstep(0.,13.,f) if i==0 else 1.
			var mixout:=smoothstep(0.,19.,count-1-f) if i==SHOTS.size()-1 else 1.
			flash.modulate.a=1.-mixin*mixout
			g.fx.music.volume_db=linear_to_db(maxf(.000001,mixin*mixout*.27))
			await process_frame
			if rehearsal:
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.resize(272,153,Image.INTERPOLATE_LANCZOS)
				proof.blit_rect(im,Rect2i(0,0,272,153),Vector2i(272*(frame%3),153*i))
			frame+=1
		print("TAKE ",i," ",title.text," ",frame)
	if rehearsal:proof.save_jpg(out+"shotlist.jpg",.962)
	g.queue_free()
	layer.queue_free()
	await process_frame
	quit()
