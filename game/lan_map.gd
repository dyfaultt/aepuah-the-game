extends RefCounted
## The solo and LAN views share one cached street texture. LAN draws the
## selected humans and available supplies, with no solo objective markers.
const DIRECTIONS:=["N","NE","E","SE","S","SW","W","NW"]
const RIM:=70.
var _placed:=PackedVector2Array()

static func bearing(delta:Vector2)->String:
	if delta.length_squared()<.25:return "HERE"
	return DIRECTIONS[posmod(roundi(Vector2.UP.angle_to(delta)/(PI*.25)),8)]

static func nearest(pos:Vector2,sites)->int:
	var best:=-1
	var dist:=INF
	for i in sites.size():
		var d:=pos.distance_squared_to(sites[i])
		if d<dist:
			best=i
			dist=d
	return best

func minimap(h,g):
	_markers(h,g,false)
	var center:Vector2=h.radar.origin
	h._type("N",center.x,16,15,h.LIGHT,22,true,4)
	var site:=nearest(h.data.pos,h.data.sites)
	if site>=0:
		h._bar(1212,190,208,32,h.INK,8)
		h._type(h.STOPS[site][0],1316,206,16,h.LIGHT,180,true)
	h._type("HOLD  VIEW    /    MAP" if h.pad else "HOLD  TAB    /    MAP",1318,238,15,h.LIGHT,187,true,4)

func atlas(h,g):
	h._atlas_frame()
	h._bar(392,25,273,49,h.LEMON,16)
	h._type("ORANGE MAP",528,49,32,h.INK,245,true)
	h._bar(883,33,166,39,h.INK,10)
	h._type("NORTH",947,52,18,h.LIGHT,78,true)
	h._arrow(Vector2(1011,52),Vector2.UP)
	# Distances use the position of the viewed fighter, even after elimination.
	var site:=nearest(h.data.pos,h.data.sites)
	for i in h.data.sites.size():
		h._pin(h.radar.project(h.data.sites[i]),i,false,i==site)
	_markers(h,g,true)
	_players(h,g)
	_landmarks(h,site)
	var tip:="Release View to close" if h.pad else "Release Tab to close"
	if not g.lan_match.practice:tip+="     •     Match stays live"
	h._bar(450,746,540,41,h.INK,12)
	h._copy(tip,720,766,18,h.LIGHT,true,496)

func _markers(h,g,expanded:bool):
	var radar=h.radar
	var focus:Vector2=radar.project(h.data.pos)
	var watched=g.fighters[g.lan_match.watching]
	for spot in g.lan_match.pickups.spots:
		if not spot.available:continue
		var at:Vector2=radar.project(g.map_pos(spot.at))
		if not expanded and at.distance_squared_to(focus)>RIM*RIM:continue
		_supply(h,at,spot.heal,spot.color,8. if expanded else 6.)
	_placed.clear()
	_placed.append(focus)
	for a in g.fighters:
		if not a.alive or a==watched:continue
		var point:Vector2=radar.project(a.xz())
		var tint:Color=h.COLORS[a.kind]
		if not expanded and point.distance_squared_to(focus)>RIM*RIM:
			var axis:Vector2=(point-focus).normalized()
			var edge:=_on_rim(focus,axis)
			# Off-map bearings are triangles. Nearby fighters use dots.
			var side:=axis.orthogonal()
			for r in [9.,5.5]:
				var triangle:=PackedVector2Array([edge+axis*r,edge-axis*r*.8-side*r*.78,edge-axis*r*.8+side*r*.78])
				h.draw_colored_polygon(triangle,h.INK if r>6. else tint)
			continue
		var at:=_separate(point,radar.get_rect(),expanded)
		if at!=point:
			h.draw_line(at,point,h.INK,3.,true)
			h.draw_line(at,point,tint,1.4,true)
		if expanded:
			h.draw_rect(Rect2(at-Vector2.ONE*17,Vector2.ONE*34),h.INK)
			h.draw_rect(Rect2(at-Vector2.ONE*14,Vector2.ONE*28),tint)
			h._pic(a.kind,at.x-11,at.y-11,22)
		else:
			h.draw_circle(at,7.,h.INK,true,-1,true)
			h.draw_circle(at,4.7,tint,true,-1,true)
	if expanded:
		h.draw_circle(focus,19.,h.INK,true,-1,true)
		h.draw_circle(focus,16.,h.COLORS[watched.kind],true,-1,true)
	h._arrow(focus,Vector2.UP.rotated(-h.data.yaw))

func _open(at:Vector2,separation:float)->bool:
	for point in _placed:
		if at.distance_squared_to(point)<separation*separation:return false
	return true

func _on_rim(center:Vector2,axis:Vector2)->Vector2:
	# Spread nearly identical bearings just enough to keep each color visible.
	for turn in [0.,.28,-.28,.56,-.56]:
		var at:=center+axis.rotated(turn)*RIM
		if _open(at,17.):
			_placed.append(at)
			return at
	return center+axis*RIM

func _separate(point:Vector2,frame:Rect2,expanded:bool)->Vector2:
	# When fighters share a street corner, give overlapping icons a short
	# leader line instead of obscuring one fighter with the next.
	var spacing:=38. if expanded else 19.
	var bounds:=frame.grow(-17.) if expanded else frame.grow(-8.)
	var offset:=point-_placed[0]
	# Preserve a close attacker's true bearing from the player whenever possible.
	var outward:=offset.normalized() if not offset.is_zero_approx() else Vector2.UP
	for i in 9:
		var at:=point if i==0 else point+outward.rotated(PI*.25*(i-1))*spacing
		if i==1 and offset.length_squared()<spacing*spacing:at=_placed[0]+outward*spacing
		if not bounds.has_point(at) or not _open(at,spacing-.5):continue
		if not expanded and at.distance_squared_to(frame.get_center())>RIM*RIM:continue
		_placed.append(at)
		return at
	return point

func _supply(h,at:Vector2,heal:bool,tint:Color,r:float):
	h.draw_circle(at,r+1.,h.INK,true,-1,true)
	if heal:
		h.draw_line(at-Vector2.RIGHT*r*.72,at+Vector2.RIGHT*r*.72,tint,r*.42)
		h.draw_line(at-Vector2.UP*r*.72,at+Vector2.UP*r*.72,tint,r*.42)
	else:
		h.draw_colored_polygon(PackedVector2Array([
			at+Vector2(.38,-.9)*r,at+Vector2(-.68,.15)*r,at+Vector2(-.06,.15)*r,
			at+Vector2(-.38,.9)*r,at+Vector2(.68,-.15)*r,at+Vector2(.06,-.15)*r]),tint)

func _players(h,g):
	var m=g.lan_match
	var watched=g.fighters[m.watching]
	h.draw_rect(Rect2(35,77,338,656),h.INK)
	h._bar(30,77,348,53,h.NAVY,12)
	h._bar(30,77,16,53,h.COLORS[watched.kind],6)
	h._type("FIGHTERS",60,103,24,h.LIGHT,164)
	h._type("PRACTICE" if m.practice else "%d LEFT"%g.alive,306,103,19,h.LEMON,100,true)
	var y:=164.
	var row:=minf(76.,236./g.fighters.size())
	for a in g.fighters:
		var tint:Color=h.COLORS[a.kind] if a.alive else h.GHOST
		h.draw_rect(Rect2(55,y-21,42,42),tint)
		h._pic(a.kind,57,y-19,38)
		h._type(h.NAMES[a.kind],111,y-10,18,tint,124)
		if a.alive:
			h._bar(109,y+9,106,8,h.NAVY,2.)
			h._bar(109,y+9,maxf(.5,1.06*a.hp),8,tint,2.)
			h._copy("%d"%ceili(a.hp),237,y+13,14,h.LIGHT,true,31)
		else:h._type("OUT",111,y+13,14,h.GHOST,60)
		if a==watched:
			h._type("YOU" if g.player.alive else "WATCHING",307,y,16,h.LIGHT,90,true)
		elif a.alive:
			var delta:Vector2=a.xz()-h.data.pos
			h._copy("%s   %d m"%[bearing(delta),roundi(delta.length())],306,y,16,h.LIGHT,true,93)
		y+=row
	h.draw_line(Vector2(54,y-28),Vector2(353,y-28),h.NAVY,2.)
	h._arrow(Vector2(71,y),Vector2.UP.rotated(-h.data.yaw))
	h._copy("Facing "+bearing(Vector2.UP.rotated(-h.data.yaw)),99,y,17,h.LIGHT)
	if not g.player.alive:h._copy("A to switch" if h.pad else "Space to switch",284,y,15,h.GHOST,true,143)
	if g.fighters.size()<=2:
		if m.practice:
			var site:=nearest(h.data.pos,h.data.sites)
			if site>=0:
				h._type("NEAR "+h.STOPS[site][0],56,292,19,h.LEMON,295)
			h._copy("Move with the left stick." if h.pad else "Move with WASD.",56,340,17,h.LIGHT)
			h._copy("Aim with the right stick." if h.pad else "Aim with the mouse.",56,374,17,h.LIGHT)
		else:
			h._copy("Arrows on the minimap rim point",56,366,16,h.GHOST,false,294)
			h._copy("toward distant rivals.",56,389,16,h.GHOST)
	y=451.
	h._bar(30,y-24,348,48,h.NAVY,12)
	h._type("FREE PRACTICE" if m.practice else "SAFE ZONE",59,y,22,h.LIGHT,194)
	h._type(h._time(g.elapsed if m.practice else g.time),305,y,20,h.LEMON,80,true)
	if m.practice:
		h._copy("No closing ring or time limit",56,y+54,17,h.GHOST)
		h._copy("Esc, then C to return to the room",56,y+90,16,h.LIGHT)
	else:
		var delta:Vector2=h.data.zone-h.data.pos
		var dist:float=delta.length()-h.data.radius
		var text:="Inside    /    %d m to the edge"%floori(-dist) if dist<=0. else "Outside    /    %d m %s to safety"%[ceili(dist),bearing(delta)]
		h._copy(text,56,y+54,17,h.MINT if dist<=0. else h.PINK,false,296)
		h.draw_circle(Vector2(68,y+91),10.,h.LIGHT,false,2.5,true)
		h._copy("Ring radius   %d m"%ceili(h.data.radius),92,y+91,16,h.LIGHT)
	h._bar(30,562,348,46,h.NAVY,12)
	h._type("PICKUPS",59,585,21,h.LIGHT,152)
	h._type("NEAREST",308,585,16,h.GHOST,94,true)
	_pickups(h,m)

func _pickups(h,m):
	var supply=m.pickups
	for heal in [true,false]:
		var near:=Vector2.INF
		for spot in supply.spots:
			if spot.heal!=heal or not spot.available:continue
			var delta:Vector2=Vector2(spot.at.x,spot.at.z)-h.data.pos
			if delta.length_squared()<near.length_squared():near=delta
		var y:=634. if heal else 671.
		var color:Color=supply.MINT if heal else supply.GOLD
		_supply(h,Vector2(70,y),heal,color,12.)
		h._type("+%d HP"%supply.HP if heal else "+%d ULT"%supply.ULT,94,y,19,color,108)
		var where:="RESPAWNING"
		if near.is_finite():where="%s   %d m"%[bearing(near),roundi(near.length())]
		h._copy(where,296,y,16,h.LIGHT,true,115)
	h._copy("Walk over a pickup to collect it.",56,708,16,h.GHOST,false,295)

func _landmarks(h,closest:int):
	h.draw_rect(Rect2(1067,77,338,656),h.INK)
	h._bar(1062,77,348,53,h.NAVY,12)
	h._bar(1062,77,16,53,h.LEMON,6)
	h._type("LANDMARKS",1092,103,24,h.LIGHT,171)
	h._type("NEAREST",1345,103,16,h.LEMON,97,true)
	for i in h.data.sites.size():
		var y:float=155.+39.5*i
		var delta:Vector2=h.data.sites[i]-h.data.pos
		var tint:Color=h.LEMON if i==closest else h.LIGHT
		if i==closest:h._bar(1073,y-18,326,36,h.NAVY,8)
		h._pin(Vector2(1092,y),i,true,i==closest)
		h._type(h.STOPS[i][0],1113,y,16,tint,166)
		h._copy(bearing(delta),1301,y,13,h.GHOST,true,35)
		h._copy("%d m"%roundi(delta.length()),1360,y,15,tint,true,62)
