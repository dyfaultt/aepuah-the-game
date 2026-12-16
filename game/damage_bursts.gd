extends RefCounted
## Independent, camera-facing hit figures. The event owns its amount and
## impact point, even if the victim dies before the next rendered frame.
const FONT=preload("res://art/Anton.ttf")
const CAPACITY:=64
const LANES:=[0.,68.,-68.,136.]
const SIDE_SCALE:=.8
const INK:=Color("160d26")
const GOLD:=Color("ffe336")
const RED:=Color("ff5654")
const CREAM:=Color("fff8e5")

class Burst:
	var target
	var age:=1.
	var lifetime:=.97
	var amount:=0.
	var text:=""
	var side:=1
	var lane:=0
	var origin:Vector3
	var anchor:Vector3
	var incoming:=false
	var heavy:=false
	var hidden:=false

var pool:Array[Burst]=[]
var active:=0
var cursor:=0

func _init():
	for i in CAPACITY:pool.append(Burst.new())

func reset():
	for b in pool:
		b.target=null
		b.age=b.lifetime
	cursor=0
	active=0

func push(target,amount:float):
	if amount<=0.:return
	var b:=pool[cursor]
	cursor=(cursor+1)%CAPACITY
	if b.age>=b.lifetime:active+=1
	b.age=0.
	b.amount=amount
	b.target=target
	b.incoming=target==target.arena.player
	b.heavy=amount>=20.
	b.text="-%d"%roundi(amount) if is_equal_approx(amount,roundf(amount)) and amount>=1. else "-%.1f"%maxf(.1,amount)
	b.origin=target.position+Vector3.UP*1.21
	b.anchor=b.origin
	b.hidden=false
	# Alternate per victim, never burning global random numbers. Hits on
	# the same side in a flurry fan into separate arcs.
	b.side=-1 if target.health.impacts%2 else 1
	b.lane=0
	for prior in pool:
		if prior!=b and prior.target==target and prior.side==b.side and prior.age<.34:
			b.lane=maxi(b.lane,prior.lane+1)
	b.lane%=LANES.size()

func advance(dt:float):
	if active==0:return
	for b in pool:
		if b.age>=b.lifetime:continue
		b.age+=dt
		if b.age>=b.lifetime:
			b.target=null
			active-=1
			continue
		if not is_instance_valid(b.target):continue
		var t=b.target
		# Keep up with a launcher but let the figures trail the victim.
		if t.alive and t.position.distance_squared_to(b.origin)<100.:
			b.anchor=b.origin.lerp(t.position+Vector3.UP*1.21,.79)
		if not b.incoming:
			b.hidden=not t.arena.ray(t.arena.cam.global_position,b.anchor).is_empty()

func draw(canvas:Node2D,cam:Camera3D,meters:Array[Vector2],count:int):
	if active==0:return
	var view:=canvas.get_viewport_rect()
	for i in CAPACITY:
		var b:=pool[(cursor+i)%CAPACITY]
		if b.age>=b.lifetime or b.hidden:continue
		var eye:=b.incoming and cam.global_position.distance_squared_to(b.anchor)<1.8
		if not eye and cam.is_position_behind(b.anchor):continue
		var center:=view.size*Vector2(.5,.72) if eye else cam.unproject_position(b.anchor)
		if not view.grow(15.).has_point(center):continue
		var u:=b.age/b.lifetime
		var kick:=1.-pow(1.-u,4.)
		var margin:=90. if eye else clampf(center.distance_to(cam.unproject_position(b.anchor+cam.global_basis.x*.55)),36.,96.)
		var side:=b.side
		if center.x<margin+126.:side=1
		if center.x>view.end.x-margin-126.:side=-1
		var reach:=margin+27.+(84.+b.lane*15.)*kick+76.*u
		var rise:=-(42.+(10. if b.heavy else 0.))*sin(PI*u)+47.*u*u
		# Incoming hits travel by the player's waist, below outgoing hits.
		if b.incoming:
			if not eye:rise+=73.
		else:
			reach=maxf(margin+16.,reach*SIDE_SCALE)
			rise*=SIDE_SCALE
		rise+=LANES[b.lane]*(.83+.17*kick)
		var point:=center+Vector2(side*reach,rise)
		# Preserve a clear strip around each countdown during the launch.
		for j in count:
			var d:=point-meters[j]
			if absf(d.x)<157. and absf(d.y)<57.:point.y=meters[j].y+57.
		point.x=clampf(point.x,57.,view.end.x-57.)
		point.y=clampf(point.y,55.,view.end.y-107.)
		_paint(canvas,b,point,side,u)
	canvas.draw_set_transform(Vector2.ZERO)

func _paint(c:Node2D,b:Burst,point:Vector2,side:int,u:float):
	var pop:=1.-smoothstep(.05,.24,u)
	var alpha:=1.-smoothstep(.63,1.,u)
	var size:=(1.+.23*pop-.26*(1.-smoothstep(0.,.045,u))-.13*u)*(1.12 if b.heavy else 1.)
	var accent:=RED if b.incoming else GOLD if b.heavy else Color("ff9435")
	var ink:=Color(INK,alpha)
	var face:=RED if b.incoming else GOLD if b.heavy else CREAM
	var shadow:=Color("a80d3e") if b.incoming else Color("ed4b15") if b.heavy else Color("e37937")
	var tilt:=side*(.15*u-.11-.09*pop)
	c.draw_set_transform(point.round(),tilt,Vector2.ONE*size)
	var text_size:=38 if b.amount>=3. else 29
	var width:=FONT.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size).x
	var baseline:=Vector2(-width*.5,text_size*.38)
	# Three tapered speed streaks and a short fan of bright impact shards.
	if u<.32:
		var flash:=1.-smoothstep(.07,.32,u)
		for k in range(-1,2):
			var head:=Vector2(-side*width*.26,k*7.)
			var tip:=head+Vector2(-side*(54. if k==0 else 35.)*flash,k*4.)
			c.draw_colored_polygon(PackedVector2Array([tip,head+Vector2.UP*3.,head+Vector2.DOWN*3.]),Color(accent,flash))
		for k in 5:
			var ray:=Vector2.from_angle(-1.31+k*.65)*Vector2(side,1.)
			var base:=ray*(width*.51+4.+u*72.)
			var wing:=ray.orthogonal()*3.5*flash
			var tip:=base+ray*flash*(21. if k%2 else 13.)
			c.draw_colored_polygon(PackedVector2Array([base+wing,tip,base-wing]),Color(CREAM if k%2 else accent,flash))
	c.draw_string_outline(FONT,baseline+Vector2(1.,3.),b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size,9,ink)
	c.draw_string_outline(FONT,baseline,b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size,7,ink)
	c.draw_string(FONT,baseline+Vector2(0.,3.),b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size,Color(shadow,alpha))
	c.draw_string(FONT,baseline,b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size,Color(face.lerp(Color.WHITE,pop*.64),alpha))
