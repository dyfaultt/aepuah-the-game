extends RefCounted
## Share the solo HUD's health, abilities, targeting and map. The private
## match adds a live roster, spectator controls and a common scoreboard.
var game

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
	if game.player.alive:h._play()
	else:
		objective(h)
		h._bar(438,692,564,82,h.INK,18)
		var hero:int=game.fighters[m.watching].kind
		h._type("WATCHING   /   "+game.NAMES[hero],720,718,26,h.COLORS[hero],461,true)
		h._copy("Space to switch players     •     Esc for options",720,751,16,h.LIGHT,true,459)
	if m.countdown>0.:
		h._bar(460,298,520,150,Color(h.INK,.94),36)
		h._type("FREE PRACTICE" if m.practice else "ORANGE CIRCLE",720,327,21,h.LEMON,380,true)
		h._type("LOADING PLAYERS" if m.waiting else str(ceili(m.countdown)),720,378,54,h.LIGHT,422,true)
		h._copy("Press Esc, then C to return to your room." if m.practice else "Stay inside the ring. Last one standing wins.",720,424,17,h.GHOST,true,405)
	elif game.elapsed<2.:
		h._type("GO!",720,288,66,h.LEMON,240,true,10)
	elif game.outside>0. and game.player.alive:
		var y:=84 if h.data.banner else 62
		h._bar(523,y,394,46,h.PINK,13)
		h._type("GET BACK INSIDE    /    %d m"%ceili(game.outside),720,y+23,23,h.LIGHT,343,true,4)
	elif not m.practice and game.player.alive and game.player.kind==1 and game.player.charge>=99.99 and not h.data.has("twister_lock"):
		h._type("AIM AT A RIVAL IN THE OPEN",720,97,17,h.GHOST,295,true,4)

func objective(h):
	h._bar(22,22,305,43,h.INK,11)
	h._bar(22,22,16,43,h.PINK if game.time<=15 else h.LEMON,5)
	if game.lan_match.practice:
		h._type("FREE PRACTICE",48,43,21,h.LIGHT,170)
		h._type(h._time(game.elapsed),275,43,20,h.LEMON,68,true)
	else:
		h._type("FINAL RING" if game.time<=0 else "ORANGE CIRCLE",48,43,21,h.LIGHT,170)
		h._type(h._time(maxf(0.,game.time)),275,43,20,h.LEMON,68,true)
	for a in game.fighters:
		var i:int=a.kind
		var y:float=76.+a.number*35.
		var tint:Color=h.COLORS[i] if a.alive else h.GHOST
		h._bar(26,y,221,30,Color(h.INK,.88 if a.alive else .63),7)
		h._bar(26,y,10,30,tint,4)
		h._type(game.NAMES[i],45,y+15,15,tint,82)
		if i==0 and game.lan_match.occupied():
			h._type("OCCUPIED",175,y+15,14,h.LEMON,76,true)
		elif a.alive:
			h._bar(136,y+12,77,7,h.NAVY,2)
			h._bar(136,y+12,maxf(.5,.77*a.hp),7,tint,2)
			if a.vibe and a.vibe.suit.overhealth>0.:
				h._bar(136,y+6,.77*a.vibe.suit.overhealth,4,Color("63ffe4"),2)
		else:h._type("OUT",177,y+14,14,h.GHOST,62,true)
		if i==game.kind:h._type("YOU",228,y+15,11,h.LIGHT,23,true)
	h._type("ESC   OPTIONS",38,93+game.fighters.size()*35,13,h.LIGHT,133,false,4)

func _menu(h,m):
	h.draw_rect(Rect2(0,0,1440,810),h.SHADE)
	h._bar(382,225,676,360,h.INK,55)
	h._type("FREE PRACTICE" if m.practice else "MATCH IN PROGRESS",720,286,43,h.LEMON,515,true)
	h._copy("Return to the room to let friends join." if m.practice else "The fight continues while this menu is open.",720,338,18,h.LIGHT,true)
	h._button("lan_resume","RESUME",510,374,420,60,"ESC")
	if m.practice:
		h._button("lan_change","RETURN TO ROOM",510,449,420,54,"C",45,true)
		h._button("leave_lan","END ROOM",510,515,420,46,"M",45,true)
	else:
		h._button("leave_lan","END ROOM" if m.net.hosting else "LEAVE MATCH",510,454,420,54,"M",45,true)
		h._copy("Leaving ends this round for everyone.",720,547,16,h.GHOST,true)

func _results(h,m):
	var winner:=-1
	for a in game.fighters:
		if a.alive:winner=a.kind
	var tint:Color=h.COLORS[winner] if winner>=0 else h.LEMON
	h._backdrop(game.NAMES[winner]+" WINS!" if winner>=0 else "DRAW!",tint)
	h._copy("ORANGE CIRCLE     /     "+h._time(game.elapsed),720,242,18,h.GHOST,true)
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
