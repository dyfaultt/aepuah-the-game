extends Node2D
## Local, camera-projected marks. World geometry and damage still own all
## contact decisions. No HUD state, timers, or per-opponent scene nodes.
const MOVES=preload("res://melee.gd")
const TOSS=preload("res://toss.gd")
const FONT=preload("res://art/Anton.ttf")
const INK:=Color("10142c")
const HIT:=Color("55ffad")
const PET:=Color("1de9ff")
const MISS:=Color("ffbc43")
const ALERT:=Color("ff516e")
const DURATION:=.67
const CLEAR:="IN RANGE"
class Mark:
	var target
	var melee:String
	var pet:String
class Hit:
	var age:=DURATION
	var at:Vector3
	var words:String
	var yours:bool

var marks:Array[Mark]=[]
var hits:Array[Hit]=[]
var used:=0
var slot:=0
var camera:Camera3D
var laptop_only:=false
var next:=MOVES.Footprint.new()
var buddy
var time:=0.
# Independent of the attack preview. A live link can outlast the striker's
# contact frames or be in the middle of a grapple, launcher or recovery.
var combo_targets:Array=[]
var combo_spots:Array[Vector2]=[]
var combo_count:=0
var damage_bursts:=preload("res://damage_bursts.gd").new()

func _init():
	for i in 16:marks.append(Mark.new())
	for i in 8:hits.append(Hit.new())
	combo_targets.resize(3)
	combo_spots.resize(3)

func reset():
	damage_bursts.reset()
	if is_instance_valid(buddy):buddy.end_preview()
	for h in hits:h.age=DURATION
	used=0
	combo_count=0
	combo_targets.fill(null)
	buddy=null
	hide()

func pet_hit(pet,target,amount:float):
	if amount<=0.:return
	var h:=hits[slot]
	slot=(slot+1)%hits.size()
	h.age=0.
	h.yours=pet.fighter.human
	h.at=target.position+Vector3.UP*1.23
	h.words="PET HIT"
	pet.fighter.fx.audio("hit",-5,1.58)

func advance(fx,dt:float):
	var g=fx.game
	used=0
	combo_count=0
	for surface in fx.previews:surface.hide()
	if is_instance_valid(buddy):buddy.end_preview()
	buddy=null
	if g.mode not in ["game","upgrade"] or not is_instance_valid(g.player):
		hide()
		return
	camera=g.cam
	var p=g.player
	time=fx.clock
	var live:=false
	for h in hits:
		if h.age<DURATION:
			h.age+=dt
			live=true
	if p.active():
		_scan(fx,p)
		_scan_combos(p)
	damage_bursts.advance(dt)
	visible=live or used>0 or buddy!=null or combo_count>0 or damage_bursts.active>0
	if visible:queue_redraw()

func _scan_combos(p):
	# Only display chains created by the local player. Prefer their focus
	# if several targets are hit at once and their badges would overlap.
	for t in p.arena.fighters:
		var chain=t.hit_chain
		if chain.left<=0. or chain.source!=p or not t.active() or not t.visible:continue
		var spot:=_combo_spot(p,t)
		if not spot.is_finite():continue
		var slot_id:=combo_count
		for j in combo_count:
			var d:=spot-combo_spots[j]
			if absf(d.x)<190. and absf(d.y)<46.:
				slot_id=j
				break
		if slot_id==combo_count and combo_count<combo_targets.size():
			combo_count+=1
		elif p.aim_target==t:
			slot_id=mini(slot_id,combo_count-1)
		else:continue
		combo_targets[slot_id]=t
		combo_spots[slot_id]=spot

func _combo_spot(p,t)->Vector2:
	var chest:Vector3=t.position+Vector3.UP*1.23
	if camera.is_position_behind(chest):return Vector2.INF
	var view:=get_viewport_rect()
	var head:Vector3=t.position+Vector3.UP*t.bar_height
	var bar:=camera.unproject_position(head)
	if not (view.has_point(bar) or view.has_point(camera.unproject_position(chest)) or view.has_point(camera.unproject_position(t.position))):return Vector2.INF
	if p.arena.ray(camera.global_position,chest):return Vector2.INF
	# Follow the edge of the health bar. Staying on its right during a launch
	# keeps the countdown clear of damage figures and the camera's center.
	var right:Vector3=t.backing.global_basis.x*t.backing.mesh.size.x*.5
	var edge:=camera.unproject_position(head+right)
	var spot:=Vector2(edge.x+102.,bar.y)
	if spot.x>view.end.x-98.:
		spot.x=camera.unproject_position(head-right).x-102.
	spot.x=clampf(spot.x,98.,view.end.x-98.)
	var beside_panel:bool=spot.x>view.end.x-270. or (p.arena.combo_practice and spot.x<423.)
	spot.y=clampf(spot.y,238. if beside_panel else 103.,view.end.y-156.)
	return spot.round()

func _scan(fx,p):
	var committed:bool=p.hitting>0. and not p.contact_done
	var ready:bool=(not p.vibe or (not p.vibe.typing and p.ult<=0.)) and p.ready_to_act() and p.hit_cool<=0. and p.stamina>=17. and not p.landing
	var beat:int=p.combo
	if not committed:
		if p._follow_left>0. or (p.hitting>0. and p.contact_done):
			beat+=1
			ready=beat<4 and p.stamina>=MOVES.COST[beat] and p.stun<=0. and not p.item_busy()
		else:beat=0
	if p.gear.buddy:
		var pet=p.gear.buddy
		if pet.winding or (pet.marker.visible and not pet.landed):buddy=pet
	if not committed and not ready and not buddy:return
	var area:MOVES.Footprint=p.footprint
	if ready:
		next.configure(p.basic_step(beat),p.gear.reach())
		area=next
	# A helper can return while an already committed laptop swing winds up.
	laptop_only=p.vibe!=null and area.shape=="arc"
	var limit:float=maxf(area.reach+2.,6. if p.gear.buddy else 4.)
	# Keep the warning on rivals the normal opener would have reached.
	if laptop_only:limit=maxf(limit,MOVES.STRINGS[3][0][2]*p.gear.reach()+MOVES.BODY_RADIUS)
	for t in p.arena.fighters:
		if t.twister or not p.can_hit(t):continue
		var v:Vector3=t.position-p.position
		if absf(v.y)>6. or p.flat(v).length_squared()>limit*limit:continue
		if camera.is_position_behind(t.position+Vector3.UP):continue
		# Give cover feedback when the rival is still visible, without
		# revealing people on the far side of a building.
		if p.arena.ray(camera.position,t.position+Vector3.UP*1.7):continue
		if p.flat(v).dot(p.facing)<-.45 and area.shape!="circle":continue
		marks[used].target=t
		used+=1
		if used==marks.size():break
	if not used:return
	var forward:Vector3=p.attack_dir
	if ready:
		forward=p.aimed_direction(p.find_focus(area.reach,area.shape),area.shape)
		if p.gear.buddy and not buddy:
			p.gear.buddy.preview(forward,area,beat==3)
			if p.gear.buddy.previewing:buddy=p.gear.buddy
	var can_land:=false
	for i in used:
		var mark:=marks[i]
		mark.melee=read(p,mark.target,area,forward,beat) if committed or ready else ""
		mark.pet=read_pet(buddy,mark.target) if buddy else ""
		if mark.melee==CLEAR:can_land=true
		elif p.vibe and p.vibe.p.target==mark.target and mark.melee=="OUT OF RANGE":
			mark.melee="BASIC OUT OF RANGE"
	# Keep the rival brackets and hit readout during pursuit. Projecting a
	# second full-height ground corridor through the fighters hides the kick.
	var pursuing:bool=p.kind==0 and p.duel.pursuit>0. and not p.is_on_floor()
	if ready and not pursuing:fx.preview(p,forward,area,HIT if can_land else MISS,beat)
	if committed and is_instance_valid(p.cue):
		p.cue.material_override.set_shader_parameter("tint",HIT if can_land else MISS)

func _defense(t,origin:Vector3)->String:
	if t.dodge>0.:return "DODGE"
	if t.invul>0. or t.gear.trip>0. or (t.vibe and t.vibe.shield>0.):return "IMMUNE"
	if t.guarding(origin):return "PARRY" if t.guard_age<.21 else "GUARD"
	return CLEAR

func _height(dy:float,down:float)->String:
	if dy>MOVES.UP:return "JUMP HIGHER"
	if dy< -down:return "TOO HIGH"
	return ""

func read(p,t,area:MOVES.Footprint,forward:Vector3,beat:int)->String:
	if not p.can_hit(t):return ""
	var diff:Vector3=t.position-p.position
	var flat:Vector3=p.flat(diff)
	if not MOVES.overlaps(flat,forward,area.shape,area.reach,area.width,area.half):
		return "OUT OF RANGE" if flat.length()>area.reach+MOVES.BODY_RADIUS else "OFF AIM"
	var dy:=diff.y
	var down:float=MOVES.FLOOR_DOWN if p.is_on_floor() else MOVES.AIR_DOWN
	if p.kind==0 and beat==3:
		var y:=TOSS.crossing_height(p,flat,forward,area)
		if y==INF:return "BLOCKED"
		dy=t.position.y+MOVES.TOSS_CENTER-y
		down=TOSS.drop_limit(p.position.y)
	var height:=_height(dy,down)
	if height:return height
	if not p.arena.sees(p,t):return "BLOCKED"
	return _defense(t,p.position)

func read_pet(pet,t)->String:
	if not pet.fighter.can_hit(t):return ""
	if not pet.covers(t.position,MOVES.BODY_RADIUS):
		if pet.covers(Vector3(t.position.x,pet.center.y,t.position.z),MOVES.BODY_RADIUS):
			return _height(t.position.y-pet.center.y,MOVES.FLOOR_DOWN if pet.fighter.is_on_floor() else MOVES.AIR_DOWN)
		return ""
	if not pet.reachable(t) or not pet.clear_path():return "BLOCKED"
	return _defense(t,pet.center)

func _draw():
	# Always pair color with a word or icon. The labels sit below the feet
	# so health, damage and healing figures above the head remain clear.
	for i in used:
		var mark:=marks[i]
		if not is_instance_valid(mark.target):continue
		var at:Vector3=mark.target.position
		var feet:=camera.unproject_position(at)
		var chest:=camera.unproject_position(at+Vector3.UP*1.08)
		var can_hit:=mark.melee==CLEAR
		var pet_hit_now:=mark.pet==CLEAR
		var good:=can_hit or pet_hit_now
		var tint:=HIT if can_hit else PET if pet_hit_now else MISS
		if good:
			var r:=clampf(chest.distance_to(feet)*.49,25.,68.)
			for side in [-1.,1.]:
				var c:Vector2=chest+Vector2.RIGHT*side*r
				var v:=Vector2(-side*10.,13.)
				var points:=PackedVector2Array([c-v,c,c-Vector2(v.x,-v.y)])
				draw_polyline(points,INK,9.,true)
				draw_polyline(points,tint,4.5,true)
		var label:=mark.melee
		var show_pet:=mark.pet!=""
		if label and show_pet and label==mark.pet and not good:show_pet=false
		if laptop_only:
			if can_hit:label="WEAK MELEE"
			elif label in ["OUT OF RANGE","BASIC OUT OF RANGE"]:label="MELEE  /  MOVE CLOSER"
		var spot:=feet+Vector2(0,26.)
		if label:_tag(spot,label,HIT if can_hit else MISS,false,can_hit)
		if show_pet:_tag(spot+Vector2(0,29. if label else 0.),("PET" if can_hit else "PET ONLY") if pet_hit_now else "PET "+mark.pet,PET if pet_hit_now else MISS,true,false)
	for h in hits:
		if h.age>=DURATION or camera.is_position_behind(h.at):continue
		var at:=camera.unproject_position(h.at)
		var t:=h.age/DURATION
		var tint:=PET if h.yours else ALERT
		var alpha:=1.-smoothstep(.64,1.,t)
		if t<.4:
			for i in 8:
				var dir:=Vector2.from_angle(i*TAU/8.+.23)
				var tip:=at+dir*(49.+t*81.)
				var root:=dir*lerpf(38.,0.,t/.4)
				draw_line(tip-root,tip,INK,8.,true)
				draw_line(tip-root,tip,tint if i%2 else Color.WHITE,4.,true)
		var offset:=Vector2(103.,76.-smoothstep(0.,.89,t)*28.)
		if at.x>1140.:offset.x*=-1.
		_tag(at+offset,h.words,tint,true,false,alpha,1.21+.26*(1.-smoothstep(.04,.3,t)))
	damage_bursts.draw(self,camera,combo_spots,combo_count)
	for i in combo_count:
		var t=combo_targets[i]
		if is_instance_valid(t) and t.active() and t.hit_chain.left>0.:
			_combo(combo_spots[i],t.hit_chain)

func _combo(at:Vector2,chain):
	# Use gameplay time for both readouts, including pauses and a refill.
	var fraction:=clampf(chain.left/maxf(.001,chain.span),0.,1.)
	var reset_flash:bool=chain.flash>0.
	var accent:=HIT if reset_flash else PET if chain.airborne else Color("ffe434")
	if fraction<.25:accent=ALERT
	var mode:="RESET" if reset_flash else "AIR" if chain.airborne else "COMBO"
	var count:="%d HIT%s"%[chain.hits,"S" if chain.hits!=1 else ""]
	var seconds:="%.2fs"%(ceilf(chain.left*100.)*.01)
	draw_set_transform(at,0.)
	draw_colored_polygon(PackedVector2Array([Vector2(-84,-20),Vector2(93,-20),Vector2(84,20),Vector2(-93,20)]),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-82,-17),Vector2(-22,-17),Vector2(-27,5),Vector2(-87,5)]),accent)
	draw_string(FONT,Vector2(-84,1),count,HORIZONTAL_ALIGNMENT_CENTER,58,16,INK)
	draw_string(FONT,Vector2(-24,1),mode,HORIZONTAL_ALIGNMENT_CENTER,60,16,accent)
	draw_string(FONT,Vector2(35,1),seconds,HORIZONTAL_ALIGNMENT_CENTER,49,16,Color("fffae9"))
	draw_rect(Rect2(-86,9,167,7),Color("414961"))
	draw_rect(Rect2(-86,9,167.*fraction,7),accent)
	for k in range(1,4):draw_rect(Rect2(-87.+167.*k*.25,9,2,7),INK)
	draw_set_transform(Vector2.ZERO)

func _tag(at:Vector2,words:String,tint:Color,pet:bool,check:bool,alpha:=1.,size:=1.):
	var w:=FONT.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	var h:=(w+24.+(20. if pet else 0.)+(19. if check else 0.))*.5
	draw_set_transform(at.round(),0.,Vector2.ONE*size)
	var bg:=Color(INK,alpha*.95)
	var c:=Color(tint,alpha)
	draw_colored_polygon(PackedVector2Array([Vector2(-h+6.,-14),Vector2(h+3.,-14),Vector2(h-3.,14),Vector2(-h,14)]),bg)
	draw_line(Vector2(-h+5.,-13),Vector2(-h,13),c,4.,true)
	var x:=-h+14.
	if pet:
		draw_circle(Vector2(x+7,3),5.,c,true,-1,true)
		for a in [-1.2,-.4,.4,1.2]:
			draw_circle(Vector2(x+7.,3.)+Vector2.UP.rotated(a)*9.,2.7,c,true,-1,true)
		x+=20.
	if check:
		draw_polyline(PackedVector2Array([Vector2(x,0),Vector2(x+5,5),Vector2(x+13,-6)]),c,3.,true)
		x+=19.
	draw_string(FONT,Vector2(x,6.5),words,HORIZONTAL_ALIGNMENT_LEFT,-1,17,c)
	draw_set_transform(Vector2.ZERO)
