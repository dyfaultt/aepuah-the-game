extends RefCounted
## Optional single-player rooftop practice. The ordinary fighters and
## input system run unchanged. No match objectives, fines or storm clock.
const SPAWN:=Vector3(0,13.12,3.65)
const RETRY:=2.25
var roof:=Transform3D.IDENTITY
var street:=Vector3.ZERO
var retry:=0.
var links:=0
var latched:=false
var shown_speed:=0.
var opening_yaw:=INF

func partner(g):
	var a=g.fighters[1]
	a.setup(g,1,1,street)
	a.facing=(roof.origin-street).slide(Vector3.UP).normalized()
	a.rotation.y=atan2(-a.facing.x,-a.facing.z)
	a.next_think=INF
	a.sees_player=true
	retry=0.
	g.eliminations.clear()

func begin(g):
	roof=g.campus.neighborhood.chosen[4]
	# The training partner waits on the street running along the facade.
	# Extend along the longer side of that road, including rotated lots.
	var front:Vector3=roof*Vector3(0.,.1,g.campus.neighborhood.SETBACK)
	var side:Vector3=roof.basis.x
	if front.dot(side)>0.:side=-side
	street=front+side*22.
	if not g.layout.clear(g.map_pos(street),.72):street=front+side*8.
	g.end_web_hold()
	g.fx.reset()
	g.web_aim.reset()
	g.dylan_view.reset()
	g.combat_view=0.
	g.air_view=0.
	g.swing_view=0.
	g.banner_time=0.
	g.trigger_l=false
	g.trigger_r=false
	g.kick=0.
	g.alive=2
	g.radius=1000.
	g.fx.storm(Vector2.ZERO,g.radius)
	g.player.setup(g,0,0,roof*SPAWN)
	g.player.model.ink()
	g.player.facing=roof.basis.z
	g.yaw=atan2(-g.player.facing.x,-g.player.facing.z)
	g.player.rotation.y=g.yaw
	g.pitch=-.17
	partner(g)
	links=0
	latched=false
	shown_speed=0.
	g.set_mode("game")
	g.camera_step(0.)
	opening_yaw=g.yaw
	g.update_hud()

func _face_opening(g,side:Vector3):
	# Aim the *spawn* down the avenue. Once the player moves the camera,
	# all acquisition and shots use the ordinary match controls.
	var front:float=g.yaw
	var preferred:=signf(roof.basis.x.dot(side))
	var fallback:=INF
	var down:=INF
	var fallback_pitch:float=g.pitch
	var tall:=false
	# Check a more level view if the first ray only finds a low roof.
	# A shallow line across the street stays visible through takeoff.
	# Some practice roofs face a gap between buildings. Only if there is
	# no opening in either normal view, look further along the avenue.
	for sweep in 4:
		if sweep==2 and is_finite(fallback):break
		g.pitch=-.17 if sweep%2==0 else -.08
		for i in range(0 if sweep<2 else 11,11 if sweep<2 else 19):
			g.yaw=front+.1*ceilf(i*.5)*preferred*(1. if i%2 else -1.)
			g.camera_step(0.)
			if not g.web_target.is_finite():continue
			var grip:Vector3=roof.affine_inverse()*g.web_target
			if grip.z<=g.campus.neighborhood.SETBACK:continue
			var slope:=(SPAWN.y-grip.y)/grip.distance_to(SPAWN)
			tall=grip.y>=6.
			if slope<down or tall:
				down=slope
				fallback=g.yaw
				fallback_pitch=g.pitch
			if tall:break
		if tall:break
	g.pitch=fallback_pitch
	g.yaw=fallback if is_finite(fallback) else front
	g.player.rotation.y=g.yaw
	g.player.facing=-g.player.basis.z
	g.web_aim.reset()
	g.camera_step(0.)

func advance(g,dt:float):
	var p=g.player
	var a=g.fighters[1]
	p.advance(dt)
	# A rebuilt campus can take a physics step to register its new
	# colliders. Pick once, with the feet planted and the input untouched.
	if is_finite(opening_yaw):
		if g.yaw!=opening_yaw or g.pitch!=-.17 or p.walk!=Vector3.ZERO or g.web_buttons!=0 or p.velocity.y>0.:
			opening_yaw=INF
		elif p.is_on_floor():
			_face_opening(g,(street-roof.origin).slide(roof.basis.z))
			opening_yaw=INF
	if a.alive:a.advance(dt)
	else:
		retry+=dt
		if retry>=RETRY and p.position.distance_to(street)>2.:partner(g)
	# Free starts are for rehearsal only. The flight, transitions and
	# combat cooldowns still follow the same timing as a match.
	if p.swing<=0.:p.refresh_webs()
	if p.is_on_floor():links=0
	if p.swing>0. and p.web.caught:
		if not latched:links+=1
		latched=true
	else:latched=false
	shown_speed=lerpf(shown_speed,p.velocity.length(),1.-exp(-dt*9.))

func hud(g,d:Dictionary):
	var home:Vector2=g.map_pos(roof.origin)
	d.merge({"practice":true,"links_air":links,"pace":roundi(shown_speed*3.6),
		"launch_hint":g.player.is_on_floor() and g.player.position.distance_squared_to(roof*SPAWN)<5.,
		"event":"CHAPMAN GRAND","goal":home,"active_site":4,
		"distance":roundi(g.player.xz().distance_to(home))})
