extends SceneTree
const Net=preload("res://service_net.gd")
const Duel=preload("res://service_duel.gd")
var fails:=[]
var n:=0
func test(x,label):
	n+=1
	if not x:
		fails.append(label)
		push_error(label)
func key(code,down=true,unicode=0,echo=false):
	var x=InputEventKey.new()
	x.keycode=code
	x.physical_keycode=code
	x.pressed=down
	x.unicode=unicode
	x.echo=echo
	return x
func _init():
	var d=Duel.new(0,2,0,314)
	var letter=d.words[0].unicode_at(2)
	d.input(key(letter))
	test(d.score==[2,0],"live intro")
	d.advance(d.intro)
	d.input(key(letter,true,0,true))
	test(d.score==[2,0],"echo ignored")
	d.input(key(KEY_X,true,letter+32))
	test(d.score==[3,0],"unicode")
	while d.winner<0:d.input(key(d.words[0].unicode_at(d.score[0])))
	test(d.winner==0,"game finish")
	d.advance(1.1)
	test(d.done,"result timeout")
	d=Net.bind(Duel.new(0,3,-1,456),11,2,1)
	var c=Net.receive(null,Net.capture(d),3)
	var b=Net.receive(null,Net.capture(d),2)
	test(c.human_side==0 and b.human_side==1 and d.human_side<0,"online side map")
	test(Net.encode(d,key(KEY_X)).is_empty(),"spectator typing")
	test(Net.encode(c,key(KEY_X)).is_empty(),"early typing")
	d.advance(d.INTRO_TIME)
	c=Net.receive(c,Net.capture(d),3)
	b=Net.receive(b,Net.capture(d),2)
	test(c.words==d.words and c.score==d.score,"same world")
	test(not Net.accept(d,3,PackedInt32Array([10,1,0,65])),"wrong serial")
	test(not Net.accept(d,3,PackedInt32Array([11,1,0,64])),"bad code")
	test(not Net.accept(d,3,PackedInt32Array([11,1,1,32])),"wrong action")
	var p=Net.encode(c,key(d.words[0].unicode_at(d.score[0])))
	test(not Net.accept(d,1,p),"unauthorized sender")
	test(Net.accept(d,3,p) and d.score[0]==4 and c.score[0]==3,"host authority")
	test(not Net.accept(d,3,p),"reject repeated input")
	p=Net.encode(b,key(KEY_Z))
	var scored=Net.accept(d,2,p)
	test(scored and d.mistake[1]>.2 and d.score[1]==0,"mistake")
	while d.winner<0:
		c=Net.receive(c,Net.capture(d),3)
		p=Net.encode(c,key(c.words[0].unicode_at(c.score[0])))
		var ok=Net.accept(d,3,p)
		test(ok,"letter accepted")
		if not ok:break
	b=Net.receive(b,Net.capture(d),2)
	test(d.winner==0 and b.winner==0,"view result")
	test(not Net.accept(d,2,Net.forfeit(c)),"reject late inputs")
	d.advance(1.5)
	test(Net.receive(b,Net.capture(d),2)==null,"clear end")
	d=Net.bind(Duel.new(1,3,-1,888),13,0,3)
	b=Net.receive(null,Net.capture(d),0)
	c=Net.receive(null,Net.capture(d),1)
	test(Net.encode(c,key(KEY_W)).is_empty(),"spectator movement")
	test(not Net.accept(d,0,PackedInt32Array([13,1,1,-99])),"invalid axis")
	test(Net.accept(d,3,Net.encode(d,key(KEY_S))),"host movement")
	test(Net.accept(d,0,Net.encode(b,key(KEY_UP))),"client movement")
	d.advance(d.INTRO_TIME+.2)
	test(d.paddles[0]>.68 and d.paddles[1]<.32,"independent control")
	b=Net.receive(b,Net.capture(d),0)
	test(b.ball.distance_to(d.ball)<.001 and abs(b.paddles[1]-d.paddles[1])<.001,"snapshot")
	test(Net.accept(d,0,Net.release(b)) and d.axes[1]==0. and d.axes[0]==1.,"focus release")
	test(Net.accept(d,0,Net.forfeit(b)) and d.winner==0,"self concede")
	d=Net.bind(Duel.new(1,1,-1,136),14,1,3)
	d.advance(d.INTRO_TIME)
	d.ball=Vector2(.49,.5)
	d.velocity=Vector2(.7,0)
	d.advance(.04)
	test(d.boost>.24 and d.velocity.x>.7,"booster active")
	d.advance(.6)
	test(d.score[1]==1 and d.velocity.x<0,"paddle return")
	d=Net.bind(Duel.new(1,1,-1,744),15,1,3)
	d.advance(d.INTRO_TIME)
	d.left=.02
	d.advance(.1)
	test(d.winner==1,"deadline tie")
	for kind in 2:
		for i in 20:
			var answer=[]
			for hz in [30,60,120]:
				d=Duel.new(kind,1,-1,i)
				for tick in range(6*hz):
					d.advance(1./hz)
					if d.done:break
				answer.append([d.winner,d.score[0],d.score[1],d.done])
			test(answer[0]==answer[1] and answer[1]==answer[2] and answer[2][3],"fixed tick")
	# Guest visuals use the two local frames between 30 Hz snapshots.
	d=Net.bind(Duel.new(1,1,-1,123),15,0,3)
	var view=Net.View.new()
	view.update(d,0.)
	var start=d.ball
	d.intro=0.
	d.advance(1./30.)
	var goal=d.ball
	view.update(d,1./60.)
	test(view.ball.is_equal_approx(start.lerp(goal,.5)),"remote ball midpoint")
	test(is_equal_approx(view.age,1./60.) and d.ball==goal,"presentation leaves simulation untouched")
	view.update(d,1./60.)
	test(view.ball.is_equal_approx(goal),"remote ball reaches snapshot")
	d.advance(5.)
	test(d.done and d.age<=4.76,"bounded play and settlement")
	print("SERVICE CHECKS ",n," failed ",fails)
	quit(1 if fails else 0)
