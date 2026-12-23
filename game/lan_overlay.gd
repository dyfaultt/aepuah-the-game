extends RefCounted
## Share the solo HUD's health, abilities, targeting and map. The private
## match adds a live roster, spectator controls and a common scoreboard.
var game
var map:=preload("res://lan_map.gd").new()

func draw(h):
	var m=game.lan_match
	if not m:return
	if m.finished:
		_results(h,m)
		return
	if m.menu_open:
		_menu(h,m)
		return
	if game.kind==0 and m.occupied():return
	if h.data.big_map:
		map.atlas(h,game)
		return
	var stats:String=m.stats_text()
	if not stats.is_empty():
		# Leave the lower left free for Dylan M's assistants and armor.
		var stats_y:=250 if game.kind==3 else 624
		h._bar(22,stats_y,413,36,Color(h.INK,.9),10)
		h._copy(stats,43,stats_y+18,15,h.LIGHT,false,371)
	if game.player.alive:h._play()
	else:
		if h.radar.visible:h._minimap()
		objective(h)
		h._bar(438,692,564,82,h.INK,18)
		var hero:int=game.fighters[m.watching].kind
		h._type("WATCHING   /   "+game.NAMES[hero],720,718,26,h.COLORS[hero],461,true)
		h._copy("A to switch players     •     Start for options" if h.pad else "Space to switch players     •     Esc for options",720,751,16,h.LIGHT,true,459)
	if m.countdown>0.:
		h._bar(460,298,520,150,Color(h.INK,.94),36)
		h._type("FREE PRACTICE" if m.practice else "LAST BROTHER STANDING",720,327,21,h.LEMON,380,true)
		h._type("LOADING PLAYERS" if m.waiting else str(ceili(m.countdown)),720,378,54,h.LIGHT,422,true)
		h._copy("Press Esc, then C to return to your room." if m.practice else "Stay inside the ring. Last one standing wins.",720,424,17,h.GHOST,true,405)
	elif game.elapsed<2.:
		h._type("GO!",720,288,66,h.LEMON,240,true,10)
	elif game.outside>0. and game.player.alive:
		var y:=84 if h.data.banner else 62
		if game.kind==3 and game.player.vibe.suit.active:
			y=149 if h.data.banner else 103
		var toward:Vector2=game.zone-h.data.pos
		h._bar(523,y,394,46,h.PINK,13)
		h._type("SAFE ZONE    /    %d m   %s"%[ceili(game.outside),map.bearing(toward)],700,y+23,23,h.LIGHT,284,true,4)
		h._arrow(Vector2(878,y+23),toward.normalized().rotated(h.data.yaw))
	elif not m.practice and game.player.alive and game.player.kind==1 and game.player.charge>=99.99 and not h.data.has("twister_lock"):
		h._type("AIM AT A RIVAL IN THE OPEN",720,97,17,h.GHOST,295,true,4)

func objective(h):
	var m=game.lan_match
	var tint:Color=h.PINK if not m.practice and game.time<=15. else h.LEMON
	var title:String="FREE PRACTICE" if m.practice else "FINAL RING" if game.time<=0. else "%d LEFT    /    RING %d m"%[game.alive,ceili(game.radius)]
	h._bar(22,22,307,43,h.INK,11)
	h._bar(22,22,16,43,tint,5)
	h._type(title,48,43,21,h.LIGHT,184)
	h._type(h._time(game.elapsed if m.practice else game.time),275,43,20,tint,68,true)
	for a in game.fighters:
		var i:int=a.kind
		var y:float=76.+a.number*35.
		var color:Color=h.COLORS[i] if a.alive else h.GHOST
		h._bar(26,y,297,30,Color(h.INK,.90 if a.alive else .63),7)
		h._bar(26,y,10,30,color,4)
		h._type(game.NAMES[i],45,y+15,15,color,78)
		if i==0 and m.occupied():
			h._type("OCCUPIED",171,y+15,14,h.LEMON,76,true)
		elif a.alive:
			h._bar(132,y+11,77,8,h.NAVY,2)
			h._bar(132,y+11,maxf(.5,.77*a.hp),8,color,2)
			if a.vibe and a.vibe.suit.overhealth>0.:
				h._bar(132,y+5,.77*a.vibe.suit.overhealth,4,Color("63ffe4"),2)
		else:h._type("OUT",171,y+15,14,h.GHOST,62,true)
		if i==game.kind or a.number==m.watching:
			h._type("YOU" if i==game.kind else "WATCHING",264,y+15,14,h.LIGHT,81,true)
		elif a.alive:
			var delta:Vector2=a.xz()-h.data.pos
			h._copy("%s   %d m"%[map.bearing(delta),roundi(delta.length())],264,y+15,15,h.LIGHT,true,85)
	h._type("START   OPTIONS" if h.pad else "ESC   OPTIONS",38,93+game.fighters.size()*35,13,h.LIGHT,133,false,4)

func _menu(h,m):
	h.draw_rect(Rect2(0,0,1440,810),h.SHADE)
	h._bar(349,144,742,509,h.INK,55)
	h._type("FREE PRACTICE" if m.practice else "MATCH IN PROGRESS",720,203,43,h.LEMON,515,true)
	h._copy("Return to the room to let friends join." if m.practice else "The fight continues while this menu is open.",720,250,18,h.LIGHT,true)
	h._button("lan_resume","RESUME",510,282,420,60,"ESC")
	h._button("lan_stats","STATS   ON" if game.lan_video.show_stats else "STATS   OFF",449,375,207,48,"F3",44,true)
	h._button("lan_graphics","GRAPHICS   "+game.lan_video.label(),665,375,325,48,"F4",44,true)
	var status:String=m.stats_text()
	h._copy(status if status else "Graphics settings apply to this laptop only.",720,458,16,h.GHOST,true,480)
	if m.practice:
		h._button("lan_change","RETURN TO ROOM",510,493,420,54,"C",45,true)
		h._button("leave_lan","END ROOM",510,562,420,46,"M",45,true)
	else:
		h._button("leave_lan","END ROOM" if m.net.hosting else "LEAVE MATCH",510,503,420,54,"M",45,true)
		h._copy("Leaving ends this round for everyone.",720,592,16,h.GHOST,true)

func _results(h,m):
	var winner:=-1
	for a in game.fighters:
		if a.alive:winner=a.kind
	var tint:Color=h.COLORS[winner] if winner>=0 else h.LEMON
	h._backdrop(game.NAMES[winner]+" WINS!" if winner>=0 else "DRAW!",tint)
	h._copy("ORANGE     /     "+h._time(game.elapsed),720,242,18,h.GHOST,true)
	for col in [["PLACE",475],["FIGHTER",647],["KOs",837],["DAMAGE",946]]:
		h._copy(col[0],col[1],296,15,h.GHOST,true)
	var count:int=game.fighters.size()
	for i in count:
		var hero:int=winner if i==0 and winner>=0 else m.order[count-1-i]
		var stats:Dictionary=m.by_hero[hero].stats
		var y:=344.+i*58.
		h._bar(421,y-24,600,50,h.NAVY if hero!=game.kind else Color("354376"))
		h._type(str(i+1) if winner>=0 else "–",475,y,22,h.LEMON,48,true)
		h._pic(hero,536,y-21,42)
		h._type(game.NAMES[hero],597,y,21,h.COLORS[hero],130)
		if hero==game.kind:h._copy("YOU",758,y,14,h.LIGHT,true)
		h._type(str(stats.kills),837,y,22,h.LIGHT,42,true)
		h._type(str(roundi(stats.damage)),946,y,22,h.LIGHT,64,true)
	var net=m.net
	var ready:bool=net.players.get(net.local_id,{}).get("ready",false)
	var caption:="CANCEL VOTE" if ready else "PLAY AGAIN"
	h._button("lan_again","%s    %d/%d"%[caption,net.ready_count(),count],491,570,458,58,"ENTER",74,ready,h.MINT)
	if net.hosting:h._button("lan_change","CHANGE FIGHTERS",417,650,315,43,"C",40,true)
	h._button("leave_lan","CLOSE ROOM" if net.hosting else "LEAVE ROOM",745 if net.hosting else 574,650,279,43,"ESC",53,true)
