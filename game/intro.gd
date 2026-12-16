extends Control
## Opening lift. All actor capsules stay at their true spawns while the live
## character mesh rides the platform. The match clock begins on the GO beat.
const FACE=preload("res://art/Anton.ttf")
const LIFT=preload("res://launch_lift.gd")
const RISE=preload("res://sound/launch_rise.wav")
const COUNT=preload("res://sound/launch_count.wav")
const COUNT_START:=8.
const DURATION:=COUNT_START+5.
const BREAKTHROUGH:=7.03
const INK:=Color("10132c")
const PAPER:=Color("fff8e5")
const GOLD:=Color("ffdb15")
const RED:=Color("ff2a54")
const CYAN:=Color("41ebff")
const NAMES:=["DYLAN J","IGGY","BRAEDEN","DYLAN M"]
const COLORS:=[Color("ff862d"),Color("39bbff"),Color("bcf421"),Color("bd7cff")]
const HEIGHTS:=[1.97,2.20,1.92,1.72]
var elapsed:=0.
var host
var camera:Camera3D
var mesh:Node3D
var saved_pose:Transform3D
var saved_camera:Transform3D
var saved_fov:=0.
var saved_offset:=0.
var saved_env:Environment
var saved_volume:=0.
var sun_on:=true
var campus_on:=true
var hidden_nodes:Array[Node3D]=[]
var prop_root:LIFT
var stall
var occupied:=false
var local_ride:=true
var speaker:=AudioStreamPlayer.new()
var counter:=AudioStreamPlayer.new()
var dots:ImageTexture
var skip_pad:=false
var lift_y:=0.
var arrived:=false
var countdown:=false
var lead:=0
var go_time:=-1.

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(speaker)
	add_child(counter)
	var tile:=Image.create(12,12,false,Image.FORMAT_RGBA8)
	for x in 12:
		for y in 12:
			var r:=Vector2(x-5.5,y-5.5).length()
			tile.set_pixel(x,y,Color(1.,1.,1.,1.-smoothstep(1.98,2.86,r)))
	dots=ImageTexture.create_from_image(tile)
	hide()
	set_process(false)

func _play(stream:AudioStreamWAV,db:float):
	speaker.stop()
	if host.fx.silenced:return
	speaker.stream=stream
	speaker.volume_db=db
	speaker.play()

func _stash(node:Node3D):
	if is_instance_valid(node) and node.visible:
		hidden_nodes.append(node)
		node.hide()

func begin(arena,lan_ride:=false):
	if host!=null:finish()
	go_time=-1.
	modulate.a=1.
	set_process(false)
	host=arena
	camera=host.cam
	var rider=host.fighters[0] if lan_ride else host.player
	local_ride=rider==host.player
	mesh=rider.model
	lead=rider.kind
	skip_pad=host.pad
	saved_pose=mesh.transform
	saved_camera=camera.transform
	saved_fov=camera.fov
	saved_offset=camera.h_offset
	saved_env=camera.environment
	sun_on=host.fx.sun.visible
	campus_on=host.campus.visible
	if local_ride and host.fx.music:
		saved_volume=host.fx.music.volume_db
		host.fx.music.volume_db=-36.
	elapsed=0.
	arrived=false
	countdown=false
	if not is_instance_valid(prop_root):
		prop_root=LIFT.new()
		host.add_child(prop_root)
	# In the four-player arena the door faces the center of the ring.
	prop_root.global_transform=Transform3D(Basis(Vector3.UP,PI if lan_ride else host.yaw),rider.global_position)
	occupied=lan_ride or (lead==0 and not host.survey and not host.autoplay)
	if occupied:
		if not stall:
			stall=preload("res://outhouse_intro.gd").new()
			prop_root.platform.add_child(stall)
		stall.start(skip_pad)
	prop_root.show()
	# Other players see the closed booth surface at Dylan's spawn. They
	# retain their own camera, environment, controls and ordinary HUD.
	if not local_ride:
		arrived=true
		hide()
		return
	for actor in host.fighters:
		if actor!=host.player:_stash(actor)
	_stash(host.fx.props)
	_stash(host.player.get("helper"))
	_stash(host.player.get("backing"))
	host.fx.sun.hide()
	host.campus.hide()
	camera.environment=prop_root.dark
	camera.h_offset=0.
	show()
	if not lan_ride:
		advance(0.)
		_play(RISE,-2.3)

func present_lan(remaining:float,duration:float,dt:float):
	# Everyone samples the same lift from the host countdown. The solo
	# advance() path would start a different match and run a second clock.
	var first_live:=elapsed<COUNT_START and remaining<=0.
	elapsed=COUNT_START*(1.-remaining/duration)
	if not arrived and elapsed>=BREAKTHROUGH:_surface()
	if first_live and local_ride:
		host.fx.audio("go",-3.)
		if host.fx.music:host.fx.music.volume_db=saved_volume
	_present_booth(dt)

func _present_booth(dt:float):
	lift_y=-LIFT.HEIGHT*(1.-smoothstep(2.12,7.78,elapsed))
	prop_root.animate(elapsed,lift_y,arrived)
	mesh.allow_idle=false
	stall.present(self,dt)
	if local_ride:queue_redraw()

func _surface():
	arrived=true
	camera.environment=saved_env
	host.fx.sun.visible=sun_on
	host.campus.visible=campus_on
	for node in hidden_nodes:
		if is_instance_valid(node):node.show()
	hidden_nodes.clear()

func finish():
	if host==null:return
	if not arrived:_surface()
	prop_root.hide()
	counter.stop()
	occupied=false
	if stall:stall.hide()
	mesh.step_vec=Vector3.ZERO
	mesh.transform=saved_pose
	mesh.allow_idle=true
	mesh.pose(0.,0.,true,"idle",0.)
	if local_ride:
		camera.transform=saved_camera
		camera.fov=saved_fov
		camera.h_offset=saved_offset
		if host.fx.music:host.fx.music.volume_db=saved_volume
	host=null
	if elapsed>=DURATION:
		go_time=0.
		set_process(true)
		queue_redraw()
	else:
		speaker.stop()
		hide()

func _process(dt:float):
	if go_time<0.:return
	go_time+=dt
	if go_time>=.72:
		go_time=-1.
		set_process(false)
		hide()
	else:queue_redraw()

func in_stall()->bool:
	return occupied and elapsed>=COUNT_START

func skip_to_countdown():
	if host==null or countdown:return
	if occupied:counter.stop()
	elapsed=COUNT_START
	advance(0.)

func advance(dt:float)->bool:
	if host==null:return true
	elapsed=minf(DURATION,elapsed+dt)
	if occupied:elapsed=minf(COUNT_START,elapsed)
	if elapsed>DURATION-.000001:elapsed=DURATION
	if elapsed>=BREAKTHROUGH and not arrived:_surface()
	if occupied:
		# Count down over the last five seconds of the ride. The booth
		# delays the player only. Other fighters move as soon as it docks.
		if elapsed>=COUNT_START-5. and not counter.playing and elapsed<COUNT_START and not host.fx.silenced:
			counter.stream=COUNT
			counter.volume_db=-3.
			counter.play(elapsed-(COUNT_START-5.))
		if in_stall():
			if host.mode=="intro":
				host.begin_match(true)
				speaker.stop()
				if not counter.playing:host.fx.audio("go",-3.)
			elif stall.advance(dt,host.fx):return true
		_present_booth(dt)
		return false
	if elapsed>=COUNT_START-.000001 and not countdown:
		countdown=true
		elapsed=maxf(COUNT_START,elapsed)
		_play(COUNT,-1.8)
	lift_y=-LIFT.HEIGHT*(1.-smoothstep(.18,7.78,elapsed))
	prop_root.animate(elapsed,lift_y,arrived)
	_frame_lift()
	if arrived and lift_y<0.:
		# Project the rising deck onto the street socket along the view rays.
		# Both deck and character keep their exact perspective during the final
		# metre, with no hole cut into the arena's static ground or collisions.
		var eye:=prop_root.to_local(camera.global_position)
		var k:=eye.y/(eye.y-lift_y)
		prop_root.platform.transform=Transform3D(Basis.from_scale(Vector3.ONE*k),eye.lerp(Vector3.UP*lift_y,k))
	mesh.allow_idle=false
	mesh.global_transform=prop_root.platform.global_transform
	var t:=elapsed
	if t>=3.46 and t<5.54:
		mesh.pose(dt,0.,true,"intro",smoothstep(3.46,5.13,t))
	elif t>=BREAKTHROUGH and t<7.94:
		mesh.pose(dt,0.,true,"intro",.15*(1.-smoothstep(7.52,7.96,t)))
	elif t>=COUNT_START and t<10.61:
		mesh.pose(dt,0.,true,"intro",smoothstep(COUNT_START,10.32,t))
	else:mesh.pose(dt,0.,true,"idle",0.)
	queue_redraw()
	return elapsed>=DURATION

func _frame_lift():
	# Hard cuts from the tracking crane to the deck, portrait, aperture, street
	# and a continuous orbit that finishes in the player's shoulder camera.
	var t:=elapsed
	var h:float=HEIGHTS[lead]
	var at:=Vector3.UP*h*.5
	var eye:=Vector3.ZERO
	var fov:=56.
	var shift:=0.
	var roll:=0.
	if t<1.75:
		var k:=smoothstep(-.2,2.04,t)
		eye=Basis(Vector3.UP,1.34-1.69*k)*Vector3(0.,10.6-6.75*k,-2.-2.51*k)
		at.y=.48
		fov=53.-7.*k
		roll=.09*(1.-k)
	elif t<3.46:
		var k:=(t-1.75)/1.71
		eye=Basis(Vector3.UP,-.82+.7*k)*Vector3(0.,.295+.43*k,-4.31+1.14*k)
		at.y=h*.515
		fov=49.-5.8*k
		roll=-.054+.075*k
	elif t<5.54:
		var k:=(t-3.46)/2.08
		eye=Basis(Vector3.UP,.53-.79*k)*Vector3(0.,h*(.54+.12*k),-2.41+.46*k)
		at.y=h*(.703+.031*k)
		fov=42.5-4.75*k
		roll=.052-.104*k
		shift=.185*smoothstep(0.,.25,k)
	elif t<BREAKTHROUGH:
		var k:=(t-5.54)/(BREAKTHROUGH-5.54)
		eye=Basis(Vector3.UP,.93-1.12*k)*Vector3(0.,.79-.61*k,2.65-.38*k)
		at.y=h*.82+.77*k
		fov=68.+13.*k
		roll=.085*(1.-k)
	elif t<COUNT_START:
		var k:=smoothstep(0.,1.,(t-BREAKTHROUGH)/(COUNT_START-BREAKTHROUGH))
		eye=Basis(Vector3.UP,.97-.69*k)*Vector3(0.,6.44-4.51*k,-2.83-.98*k)
		eye.y-=lift_y
		at.y=h*.48-lift_y*.46
		fov=53.-6.*k
		roll=.06*(1.-k)
	else:
		var k:=smoothstep(-.08,4.9,t-COUNT_START)
		var impact:=exp(-fmod(t-COUNT_START,1.)*13.)
		var axis:=.28-3.42159*k
		eye=Basis(Vector3.UP,axis)*Vector3(0.,1.93-.92*sin(k*PI)+k*.18,-3.81-.52*sin(PI*k)+.16*impact)
		at.y=h*(.48+.074*sin(k*PI))
		fov=47.+5.6*k+2.*impact
		shift=.175*smoothstep(0.,.32,t-COUNT_START)
		roll=-.032*sin(k*TAU)
	var world:Transform3D=prop_root.platform.global_transform
	camera.global_position=world*eye
	camera.look_at(world*at)
	camera.rotate_object_local(Vector3.BACK,roll)
	camera.fov=fov
	camera.h_offset=shift*(16./9.)*2.*eye.distance_to(at)*tan(deg_to_rad(fov*.5))
	if t>11.76:
		var k:=smoothstep(11.76,12.96,t)
		var tilt:float=host.pitch-.062*clampf(host.player.position.y,0.,2.)
		var view:=Transform3D(Basis(Vector3.RIGHT,tilt),Vector3.UP*host.camera_height()+Vector3.RIGHT*host.CAMERA_SIDE-Vector3.FORWARD.rotated(Vector3.RIGHT,tilt)*host.CAMERA_BACK)
		camera.global_transform=camera.global_transform.interpolate_with(world*view,k)
		camera.fov=lerpf(camera.fov,host.CAMERA_FOV,k)
		camera.h_offset*=1.-k

func _word(s:String,c:Vector2,size_px:int,maxw:float,tint:Color,angle:float=0.,border:int=0,shear:float=.22):
	var w := FACE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x
	var tx := Transform2D(Vector2(minf(1.24,maxw/maxf(1.,w)),0.),Vector2(-shear,1.),Vector2.ZERO).rotated(angle)
	tx.origin = c
	draw_set_transform_matrix(tx)
	var v := Vector2(-w*.5,(FACE.get_ascent(size_px)-FACE.get_descent(size_px))*.5)
	if border: draw_string_outline(FACE,v,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,border,INK)
	draw_string(FACE,v,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,tint)
	draw_set_transform(Vector2.ZERO)

func _ink(p:Array,tint:Color):
	draw_colored_polygon(PackedVector2Array(p),tint)

func _strip(c:Vector2,w:float,h:float,col:Color,a:float=0.,skew:float=.27):
	draw_set_transform(c,a)
	var k := skew*h
	_ink([Vector2(-w*.5+k,-h*.5),Vector2(w*.5,-h*.5),Vector2(w*.5-k,h*.5),Vector2(-w*.5,h*.5)],col)
	draw_set_transform(Vector2.ZERO)

func _spark(center:Vector2,r:float,col:Color):
	# A ticker can land exactly on the first or last frame of this accent.
	# Keep subpixel spikes out of triangulation; use local space for the rest.
	if r<1.: return
	var tip := Vector2.UP*r
	var p := []
	for j in 8:
		p.append(tip.rotated(PI*.25*j) * (1. if j%2==0 else .32))
	draw_set_transform(center)
	_ink(p,col)
	draw_set_transform(Vector2.ZERO)

const TITLES:=["BEAST MODE","THE HEADLINER","THE STINK WIZARD","THE PROMPT ENGINEER"]
const FRAME:=Rect2(0,0,1440,810)

func _bars():
	var reveal:=smoothstep(7.58,8.,elapsed)
	if reveal>=1.:return
	var h:=46.*(1.-reveal)
	draw_rect(Rect2(0,0,1440,h),INK)
	draw_rect(Rect2(0,810-h,1440,h),INK)
	var y:=833.-h
	for i in 3:
		var x:=31.+i*12.
		var pulse:=.69+.31*sin(elapsed*7.-i*.53)
		_strip(Vector2(x,y),13.,18.,Color(CYAN,pulse),0.,.37)
	_word("LIFT",Vector2(97,y),19,50,PAPER)
	draw_rect(Rect2(139,y-3,185,6),Color("313c62"))
	var f:=1.+lift_y/LIFT.HEIGHT
	draw_rect(Rect2(139,y-3,maxf(1.,185*f),6),CYAN)
	draw_rect(Rect2(137+185*f,y-7,5,14),PAPER)
	if f<.999:
		_word("%02d M" % ceili(-lift_y),Vector2(373,y),19,59,CYAN)
	else:_word("LOCKED",Vector2(380,y),19,78,GOLD)
	if host.lan_match:return
	_strip(Vector2(1221,y),85.,28.,PAPER)
	_word("A" if skip_pad else "SPACE",Vector2(1221,y),16,61,INK)
	_word("SKIP LIFT",Vector2(1330,y),18,108,PAPER)

func _title():
	var t:=elapsed-3.46
	if t<.04 or t>2.08:return
	var hero:Color=COLORS[lead]
	var slide:=1.-smoothstep(.04,.39,t)+smoothstep(1.79,2.08,t)
	var c:=Vector2(1066.+705.*slide+12.*t,391.-97.*slide)
	var a:=-.106
	var w:=421. if lead==1 else 527.
	for i in 15:
		var dir:=Vector2.RIGHT.rotated(i*TAU/15.+.059*t)
		var tip:=dir*(1.074+sin(i*72.+t*.71)*.21)
		var offset:=dir.orthogonal()*8.
		_ink([c+dir*60.+offset,c+tip*Vector2(351,167),c+dir*64.-offset],Color(hero,.76))
	var drop:=c+Vector2(-7,11)
	_strip(drop,w+32.,128.,INK,a)
	_strip(c,w+20.,132.,hero,a)
	draw_set_transform(c,a)
	draw_texture_rect(dots,Rect2(-w*.42,-63,w*.84,126),true,Color(INK,.27))
	draw_set_transform(Vector2.ZERO)
	_strip(c+Vector2(12,-54),w+72.,10.,hero,a)
	_strip(c+Vector2(-34,53),w+43.,6.,hero,a)
	_strip(c+Vector2(60,94),313.,43.,INK,a)
	_word(TITLES[lead],c+Vector2(60,93),23,269,hero,a)
	var cap:=String(NAMES[lead])
	var point:=140 if lead==1 else 128
	_word(cap,c+Vector2(-5,4),point,w-26.,INK,a,18)
	_word(cap,c+Vector2(1,-6),point,w-26.,PAPER,a,13)
	for i in 4:
		var q:=Vector2([-.41,.48,.28,-.49][i]*w,[-86,-119,64,108][i])
		_spark(c+q,19.+10.*cos(t*7.+i*2.2),PAPER)

# The dial is drawn as a single moving emblem. Its hands and the bursts
# of ink track the same beat as the first consonant in each spoken cue.
func _emblem(word:String,u:float,go:bool):
	var hot:=go or word=="1" or word=="2"
	var accent:=GOLD if hot else CYAN
	var fill:=RED if hot else Color("0762da")
	var hit:=exp(-u*11.)
	var out:=smoothstep(.47,.72,u) if go else smoothstep(.81,1.,u)
	var scale:=(1.+hit*.83-.21*exp(-u*5.)*sin(u*16.)-.11*out)
	var c:=Vector2(720.,211.-142.*out) if go else Vector2(1002.,388.-6.*sin(u*PI))
	scale*=.68 if go else 1.
	var ang:=-.083-.134*hit+.056*out
	var xf:=Transform2D(ang,Vector2.ONE*scale,0.,c)
	var wide:=1.33 if go else 1.
	draw_set_transform_matrix(xf)
	for i in 14:
		var a:=(i+.287)*TAU/14.
		var d:=Vector2.RIGHT.rotated(a)
		var side:=d.orthogonal()*4.7
		var r:=236.+52.*sin(51.*i)
		var tip:=d*(r+202.*hit+36.*u)*Vector2(wide,1.)
		var base:=d*minf(r-5.,120.+121.*u)*Vector2(wide,1.)
		_ink([base-side,tip,base+side],Color(accent,.94*(1.-out)))
	draw_circle(Vector2(-5,8),153.,INK,true,-1.,true)
	draw_circle(Vector2.ZERO,149.,PAPER,true,-1.,true)
	draw_circle(Vector2.ZERO,143.,INK,true,-1.,true)
	var line:=TAU*(1.-u)-PI*.5
	draw_arc(Vector2.ZERO,159.,-PI*.5,line,90,accent,8.,true)
	for i in 24:
		var hand:=Vector2.UP.rotated(i*TAU/24.)
		draw_line(hand*172.,hand*(190. if i%6==0 else 179.),INK,6.,true)
		draw_line(hand*172.,hand*(190. if i%6==0 else 179.),PAPER,2.,true)
	# Layered angular paper cutout, its shadow and offset halftone print.
	var spikes:=[207.,179.,266.,192.,233.,176.,273.,211.,202.,211.,273.,179.,214.,196.,269.,192.]
	for pass_id in 3:
		var p:=PackedVector2Array()
		var sc:float=[1.08,1.025,1.][pass_id]
		var offset:Vector2=[Vector2(-4.,8.),Vector2.ZERO,Vector2.ZERO][pass_id]
		for j in 32:
			var r:float=spikes[j>>1] if j%2==0 else 107.+12.*sin(7.*j)
			var a:=j*TAU/32.
			var opt:=.79 if j%8!=0 else 1.
			var dir:=Vector2.RIGHT.rotated(a)*Vector2(wide*1.04,.78)
			p.append(dir*(r*sc*opt)+offset)
		draw_colored_polygon(p,[INK,accent,fill][pass_id])
	draw_texture_rect(dots,Rect2(-86,-61,172,122),true,Color(INK,.48))
	for y in [-1.,1.]:
		var tip:=Vector2(y*291.*wide,-y*14.)
		var base:=Vector2(y*51.,-y*30.)
		_ink([base,base+Vector2(0,35.*y),tip],accent)
	var sz:=201 if go else 258
	var w:=FACE.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var v:=Vector2(-w*.5,(FACE.get_ascent(sz)-FACE.get_descent(sz))*.5)
	xf.y-=xf.x*.191
	for i in [0,1,2,3]:
		var shadow:Vector2=[Vector2(-9,22),Vector2(-6,14),Vector2(-2,3),Vector2(1,-5)][i]
		var col:Color=[INK,Color("fb7e1d") if hot else Color("217fff"),accent,PAPER][i]
		var border:int=[23,15,14,0][i]
		draw_set_transform_matrix(xf.translated_local(shadow))
		if border:draw_string_outline(FACE,v,word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,border,INK)
		draw_string(FACE,v,word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
	draw_set_transform(Vector2.ZERO)
	for j in 8:
		var a:=(j+.37)*TAU/8.
		var pos:=Vector2.RIGHT.rotated(a)*Vector2(1.18*wide,.96)
		var r:=(135.+98.*(1.-hit)+23.*sin(j*11.))
		var radius:=(17.+sin(j*3.+u*7.)*9.)*scale*(1.-out)
		_spark(c+pos*r*scale,radius+3.,INK)
		_spark(c+pos*r*scale,radius,PAPER if j%2==0 else accent)

func _draw():
	if go_time>=0.:
		modulate.a=1.-smoothstep(.47,.72,go_time)
		_emblem("GO!",go_time,true)
		return
	if host==null:return
	if in_stall():
		stall.draw_game(self)
		return
	_bars()
	_title()
	if host.lan_match:
		var m=host.lan_match
		var message:String="LOADING PLAYERS" if m.waiting else "MATCH IN  %d"%ceili(m.countdown)
		_strip(Vector2(191,94),325,62,INK,-.04)
		_word(message,Vector2(191,94),39,264,GOLD,-.04)
		return
	if occupied and elapsed>=COUNT_START-5.:
		var seconds:=maxi(1,ceili(COUNT_START-elapsed))
		_strip(Vector2(176,94),287,62,INK,-.04)
		_word("MATCH IN  %d"%seconds,Vector2(176,94),39,232,GOLD,-.04)
	if elapsed<.41:
		draw_rect(FRAME,Color("030616",1.-smoothstep(.02,.41,elapsed)))
	var flash:=1.-smoothstep(0.,.252,absf(elapsed-BREAKTHROUGH))
	if flash>0.:draw_rect(FRAME,Color(1.,1.,.94,flash))
	if countdown:
		_emblem(str(maxi(1,ceili(DURATION-elapsed-.000001))),fmod(elapsed-COUNT_START+.000001,1.),false)
