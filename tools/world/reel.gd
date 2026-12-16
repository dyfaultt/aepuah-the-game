extends SceneTree
## Original first-person location reel. The shot list, rehearsal frames and
## lower thirds are offline review tooling. No additions to the match HUD.
const UP:=Vector3.UP
const FACE:=preload("res://art/Anton.ttf")
const ROUTE:=[
	# Address, registry waypoint, display title, seconds, metres, pan, daylight mix.
	["memorial","quad","ORANGE ON FOOT",4,10.,-.04,0.],
	["memorial","Orchestra","MEMORIAL HALL",3,3.31,-.055,0.],
	["library","Rotunda","LEATHERBY LIBRARIES",3,1.48,.22,0.],
	["bibber","reading","VAN BIBBER",3,1.07,-.182,0.],
	["garage","railway","THE RAILWAY WORKSHOP",3,.664,.245,0.],
	["villa","sale","VILLA",3,.67,-.224,.04],
	["home01","parlor","315  /  THE RECORD COLLECTOR",3,.88,.207,.05],
	["dodge","entry","DODGE COLLEGE",4,6.79,-.069,.02],
	["dodge","lobby","MARION KNOTT STUDIOS",3,2.63,-.24,.02],
	["dodge","set","SOUNDSTAGE",3,.8,.26,.03],
	["market","storefront","CITRUS LIQUOR & MARKET",3,2.85,-.086,.05],
	["park","basket","PICKUP COURTS",3,1.93,.255,.12],
	["court","Potters room","CHAPMAN COURT",3,1.05,-.256,.07],
	["grand","suite","GRAND  /  UNIT 201",4,3.87,.07,.08],
	["grand","Expired kitchen","JACKSON’S SHITHOLE",3,.62,-.304,.08],
	["grand","Couch surf","THE LIVING ROOM",3,.66,.212,.08],
	["cambridge","decks","CAMBRIDGE FM",3,.67,-.241,.27],
	["hell","hearth","HELL HOUSE",3,1.21,.148,.42],
	["soda","Cherry booths","CITRUS SODA FOUNTAIN",2,.57,-.215,.37],
	["depot","coffee","THE DEPOT",2,.43,.157,.32],
	["plaza","fountain","ORANGE PLAZA",3,3.92,.111,.64]
]
var g
var p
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
	rehearsal="--rehearse" in OS.get_cmdline_user_args()
	out=ProjectSettings.globalize_path("res://../previews/world/proof/")
	if rehearsal:DirAccess.make_dir_recursive_absolute(out)
	seed(345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start(true)
	g.hud.hide()
	p=g.player
	g.fx.music.volume_db=-9.
	if rehearsal:
		g.fx.music.stop()
		g.fx.silenced=true
	cards()
	for i in ROUTE.size():
		var row:Array=ROUTE[i]
		var id:String=row[0]
		var point:String=row[1]
		var site=g.campus.rooms.sites[id if id!="plaza" else "memorial"]
		var tr:Transform3D=site.frame
		var at:=Vector3.ZERO
		var look:=Vector3.ZERO
		match point:
			"quad":
				at=tr*Vector3(0.,0.,32.)
				look=tr*Vector3(0.,6.76,.1)
			"entry":
				at=tr*site.routes[0][0]
				look=tr*Vector3(-16.82,2.378,5.49)
			"suite":
				var door=site.rooms.filter(func(q):return q.name=="Unit 201")[0]
				at=tr*Vector3(6.31,door.at.y,.061)
				look=tr*Vector3(-3.,door.at.y+1.46,0.)
			"fountain":
				at=Vector3(0.,.06,157.33)
				look=Vector3(.02,1.337,169.)
			_:
				var q=site.rooms.filter(func(w):return w.name==point)[0]
				at=tr*q.at
				look=tr*q.look
		g.campus.set_dusk(row[6])
		g.fx.lighting(row[6])
		p.position=at+UP*.038
		p.velocity=Vector3.ZERO
		p.walk=Vector3.ZERO
		var ahead:Vector3=(look-at).slide(UP).normalized()
		p.facing=ahead
		g.yaw=atan2(-ahead.x,-ahead.z)
		for j in 12:g.tick(1./60.)
		g.campus.rooms.focus(p.position+UP*1.62,true)
		title.text=row[2]
		sub.text="AEPUAH!    /    V0.14.1" if i==0 else ("%02d   /   ORANGE, CA"%[i+1])
		if id=="plaza":sub.text="PRESS V AT THE ROSTER TO WALK"
		bar.size=Vector2(maxf(FACE.get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x,sub.get_minimum_size().x)+52.,97.)
		var count:int=row[3]*30
		var distance:float=row[4]
		for f in count:
			var t:=f/float(count-1)
			var ease:=t*t*(3.-2.*t)
			var rate:=distance/float(row[3])/5.65
			var turn:float=row[5]*(1.-2.*ease)
			p.walk=ahead*rate*(.775+.45*sin(PI*t))
			for tick in 2:
				if not rehearsal:await physics_frame
				var eye:Vector3=p.position+UP*1.622
				var aim:Vector3=(look-eye).normalized()
				g.yaw=atan2(-aim.x,-aim.z)+turn
				g.pitch=asin(aim.y)+.043*cos(PI*t)
				if point=="entry":g.pitch+=.325*(1.-smoothstep(.05,.62,t))
				if point=="suite":g.yaw+=.52*(1.-smoothstep(0.,.45,t))
				g.tick(1./60.)
				if not rehearsal:g.room_tone.update(g,1./60.)
			plank.modulate.a=smoothstep(0.,9.,f)*smoothstep(0.,7.,count-f)
			plank.position.x=54.-32.*pow(1.-plank.modulate.a,2.)
			var mix_in:=smoothstep(0.,12.,frame)
			var mix_out:=smoothstep(0.,21.,count-f) if id=="plaza" else 1.
			flash.modulate.a=1.-mix_in*mix_out
			g.fx.music.volume_db=linear_to_db(.358*maxf(.00001,mix_in*mix_out))
			if rehearsal and f in [10,int(count/2),count-9]:
				await process_frame
				RenderingServer.force_draw(false)
				root.get_texture().get_image().save_jpg(out+"%02d-%03d.jpg"%[i,f],.932)
			frame+=1
		print("TAKE ",i," ",point," frame=",frame," travel=",snappedf(p.position.distance_to(at),.01)," dy=",snappedf(p.position.y-at.y,.01))
	print("REEL ",frame)
	g.queue_free()
	layer.queue_free()
	await process_frame
	await process_frame
	quit()
