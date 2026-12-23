extends SceneTree
const Video=preload("res://lan_video.gd")
var failures:=[]
var checks:=0
var now:=1000000
var video:=Video.new()

func expect(ok:bool,label:String):
	checks+=1
	if not ok:failures.append(label)

func frames(count:int,step:int):
	for i in count:
		now+=step
		video.frame(now)

func _initialize():
	frames(120,16667)
	frames(1,545000)
	frames(150,16667)
	expect(video.level==0,"ignore single shader hitch")
	frames(80,25000)
	expect(video.level==1,"sustained slow frames lower the budget")
	frames(140,25000)
	expect(video.level==3,"converge to bounded performance level")
	frames(420,16667)
	expect(video.level==3,"no instant oscillation")
	frames(280,16667)
	expect(video.level==2,"recover after sustained headroom")
	frames(100,25000)
	frames(900,16667)
	expect(video.level==3,"do not repeat an unsuccessful probe")
	video.resize()
	frames(680,16667)
	expect(video.level==2,"retry on a new display")
	video.cycle()
	frames(1000,16667)
	expect(video.label()=="PERFORMANCE" and video.level==3,"manual speed preference")
	video.cycle()
	frames(500,40000)
	expect(video.label()=="QUALITY" and video.level==0,"manual detail preference")
	video.cycle()
	expect(video.label()=="AUTO" and video.level==0,"restore automatic settings")
	print("LAN VIDEO CHECKS ",checks," failed ",failures)
	quit(0 if failures.is_empty() else 1)
