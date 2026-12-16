extends RefCounted
## Project the same visible rival the suit would lock if R were pressed now.
## The countdown excludes the time spent building and shedding the armor.
const INK := Color("051226",.96)
const DARK := Color("122d46")
const TEAL := Color("52ffe3")
const SKY := Color("53d9ff")
const WHITE := Color("f3feff")
const AMBER := Color("ffcf54")

func draw(h,a):
	var s=a.vibe.suit
	var boot:=smoothstep(0.,s.ACTIVATE,s.age)
	var power:=smoothstep(0.,.27,s.left)*smoothstep(0.,.2,s.age)
	var remaining:float=s.remaining()
	var time:float=remaining/(s.duration-s.ACTIVATE-s.RELEASE)
	var speed:float=a.velocity.length()
	var boost:=smoothstep(9.,15.,speed)
	var heat:Color=AMBER if remaining<=2. else TEAL
	var shot:=1.-smoothstep(0.,.38,s.salvo_age)
	var scan:=sin(PI*boot)
	# A pair of visor rails unfold briefly at the edges of the screen.
	for sign_x in [-1.,1.]:
		var edge:float=720.+sign_x*(715.-24.*power-13.*shot)
		var at:=Vector2(edge,405.)
		var span:=172.*power
		var corners:=PackedVector2Array([at+Vector2(-sign_x*30.,-span-30.),at+Vector2(0,-span),at+Vector2(0,span),at+Vector2(-sign_x*30.,span+30.)])
		h.draw_polyline(corners,Color(INK,.45*power),4.,true)
		h.draw_polyline(corners,Color(TEAL,power*(.57+.42*scan)),1.6,true)
		for i in 15:
			var tick:=at+Vector2(-sign_x*5.,(i-7.)*18.*power)
			h.draw_line(tick,tick-Vector2(sign_x*(14. if i%7==0 else 6.),0),Color(SKY,power*.69),1.6)
		if boost>0.:
			for i in 13:
				var t:=fposmod(s.age*2.32+i*.387,1.)
				var dir:=Vector2(sign_x,sin(27.*i)*.58)
				var start:=Vector2(720,405)+dir*(397.+410.*t)
				h.draw_line(start,start+dir*(35.+52.*t),Color(SKY,boost*(.18+.36*t)),1.+i%2,true)
	# Upper flight-time tape. Keep the controls visible with either input device.
	var y:=-86.+108.*power
	h._bar(515,y,410,47,INK,13.)
	h._bar(518,y+3,55,41,TEAL,12.)
	h._type(">_",545,y+21,21,INK,33,true,0,.04)
	h._type("CODEX OVERDRIVE",588,y+20,24,WHITE,222)
	h._type("%.1f s"%remaining,865,y+20,23,heat,78,true)
	for i in 24:
		var fill:=clampf(time*24.-i,0.,1.)
		var x:=573.+13.72*i
		h._bar(x,y+37,12.,5.,DARK,2.)
		if fill>.001:h._bar(x,y+37,12.*fill,5.,heat,2.)
	h._bar(510,y+47,420,27,DARK,7.)
	if boot<1.:
		var phase: String=["LINKING FRAME","SEALING ARMOR","LOCKING VISOR","IGNITION"][mini(3,int(4.*s.age/s.ACTIVATE))]
		h.vibe_hud._text(h,"%-18s   %03d%%"%[phase,roundi(boot*100.)],602,y+60,15,TEAL)
	elif not s.piloting():
		h._copy("TOUCHDOWN",720,y+60,15,AMBER,true)
	else:
		h._copy("Aim + LS  Fly     A  Climb     B  Dive     L3  Boost" if h.pad else "Aim + W  Fly     Space  Climb     Ctrl  Dive     Shift  Boost",720,y+60,15,WHITE,true,389)
	# Only the temporary pool is shown here. Base HP remains on the stock strip.
	var x:=-296.+322.*power
	h._bar(x,593,291,78,INK,13.)
	h._type("+%d"%ceili(s.overhealth),x+48,614,26,SKY,59,true)
	h._type("OVERHEALTH",x+89,614,17,WHITE,117)
	h._type("%d m/s"%roundi(speed),x+245,614,16,TEAL,66,true)
	var cap:float=s.max_overhealth
	for i in 10:
		var fill:=clampf(10.*s.overhealth/maxf(1.,cap)-i,0.,1.)
		h._bar(x+16.+i*26.,631,25.,9.,DARK,3.)
		if fill>0.:h._bar(x+16.+i*26.,631,25.*fill,9.,SKY,3.)
	h._copy("Melee   %d%%"%roundi(a.vibe.OVERDRIVE_SCALE*100.),x+18,655,16,TEAL)
	if a.vibe.shield>0.:h._copy("Shield  %.1f s"%a.vibe.shield,x+208,655,16,AMBER,true)
	elif a.vibe.notice_time>0.:h._copy(a.vibe.notice,x+199,655,14,WHITE,true,140)
	# Settle into the chase view before drawing a world-space lock.
	if not s.piloting() or a.vibe.hacks.selecting:return
	_grip(h,a)
	if a.vibe.hacks.effect:return
	var enemy=s.target() if s.volleys>0 else null
	var locked:bool=enemy!=null and a.silence<=0.
	var tint:Color=TEAL if locked else AMBER
	var tag:="NO LOCK"
	if s.volleys==0:tag="EMPTY"
	elif a.silence>0.:tag="LOCKED OUT"
	elif locked:
		tag="LOCK   %d m"%roundi(a.position.distance_to(enemy.position))
		if enemy!=s.lift.target:_reticle(h,a,enemy,shot)
	var row:=830.-110.*smoothstep(s.ACTIVATE,s.ACTIVATE+.22,s.age)*power
	h._bar(488,row,464,60,INK,15.)
	h._keycap("LT" if h.pad else "R",531,row+29,47,TEAL)
	h._type("CHATGPT MISSILES",572,row+19,18,WHITE,164)
	h._copy("Reloading   %.1f s"%s.reload if s.reload>0. and s.volleys else tag,573,row+42,15,tint)
	# Each bank represents one button press and three homing projectiles.
	for i in 3:
		var dx:=758.+i*57.
		var loaded:bool=i<s.volleys
		h._bar(dx,row+10.,53.,40.,DARK,9.)
		for j in 3:
			var dy:=row+27.+absf(j-1)*4.
			var px:=dx+16.+10.*j
			var lit:Color=TEAL if loaded else Color("54728a")
			h._poly([px-5.,dy+7.,px+2.,dy-8.,px+4.,dy+7.,px,dy+3.],lit)
	if s.reload>0. and s.volleys>0:
		h._bar(756,row+51.,167.*(1.-s.reload/s.RELOAD)+1.,3.,SKY,1.)

# E acts on the same candidate as this prompt. Mark a potential passenger
# separately from the longer-range missile lock and show when to let go.
func _grip(h,a):
	var s=a.vibe.suit
	var lift=s.lift
	var holding:=is_instance_valid(lift.target)
	var mark=lift.target if holding else lift.candidate()
	var tint:Color=AMBER if holding else TEAL if mark else SKY
	var text:="GRAB   /   4.5 m"
	if mark:text=("DROP   /   " if holding else "GRAB   /   ")+mark.stats.name
	var center:=Vector2(720,405)
	var radius:=13.+3.*sin(s.age*5.) if mark else 11.
	for i in 4:
		var angle:=PI*.5*i+.32
		h.draw_arc(center,radius,angle,angle+.93,10,INK,4.,true)
		h.draw_arc(center,radius,angle,angle+.93,10,tint,1.8,true)
	h._bar(591,655,258,44,INK,10.)
	h._keycap("X" if h.pad else "E",627,677,41,tint)
	h._type(text,660,677,19,tint,174)
	if holding:
		var cam:Camera3D=a.arena.cam
		var foot:Vector3=mark.position
		var ground:Dictionary=a.arena.ray(foot+Vector3.UP*.1,foot-Vector3.UP*90.)
		if not ground:return
		var height:=maxf(0.,foot.y-ground.position.y)
		if height<.4:return
		h._bar(612,625,216,27,INK,8.)
		h._copy("Ground below    %.1f m"%height,720,638,15,tint,true,182)
		if cam.is_position_behind(ground.position):return
		var at:=cam.unproject_position(ground.position)
		if not Rect2(48,120,1344,458).has_point(at):return
		var r:=clampf(146./maxf(.1,cam.position.distance_to(ground.position)),9.,35.)
		h.draw_arc(at,r,0.,TAU,32,INK,4.,true)
		h.draw_arc(at,r,0.,TAU,32,tint,2.,true)
		h._type("DROP",at.x,at.y+r+12,14,tint,91,true,3)

func _reticle(h,a,enemy,shot:float):
	var cam:Camera3D=a.arena.cam
	var point:Vector3=enemy.position+Vector3.UP
	if cam.is_position_behind(point):return
	var at:=cam.unproject_position(point)
	if not Rect2(52,105,1336,566).has_point(at):return
	var radius:=clampf(790./maxf(1.,point.distance_to(cam.global_position)),30.,100.)+8.*shot
	for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
		var p:Vector2=at+corner*Vector2(radius*.73,radius)
		var pts:=PackedVector2Array([p-Vector2(corner.x*13.,0.),p,p-Vector2(0.,corner.y*13.)])
		h.draw_polyline(pts,INK,5.,true)
		h.draw_polyline(pts,TEAL.lerp(WHITE,shot),2.4,true)
