extends SceneTree
## Optional local benchmark. Separate far-field filtering, projection and
## obstruction costs while using the real game camera, actor pool and map.
const COUNT:=1500
var g
var p
var failures:=0
func _initialize():call_deferred("run")

func bench(label:String,nearby:int,visible:bool):
	for i in range(1,g.fighters.size()):
		var b=g.fighters[i]
		b.spawn_delay=0.
		b.show()
		var offset:=Vector3(i,0.,-65.)
		if i<=nearby:
			offset=Vector3(.98+.06*i,0.,-6.-i*.79) if visible else Vector3(9.+i*.2,0.,-6.-i*.24)
		b.position=p.position+offset
	p.duel.reset()
	# The shared ray query remains unchanged if no contender passes the
	# cheap checks. This assertion measures both first and repeated calls.
	var sentinel:=Vector3(981.,237.,451.)
	g.query.from=sentinel
	for i in 24:p.duel.acquire(p)
	var expected=g.fighters[1] if visible and nearby else null
	var samples:Array[float]=[]
	for pass_index in 5:
		var then:=Time.get_ticks_usec()
		var selected=null
		for i in COUNT:selected=p.duel.acquire(p)
		samples.append(float(Time.get_ticks_usec()-then)/COUNT)
		if selected!=expected:failures+=1
	samples.sort()
	if (g.query.from!=sentinel)!=(expected!=null):failures+=1
	print("AIM BENCH ",label," median %.2fus min %.2fus max %.2fus rays "%[samples[2],samples[0],samples[4]],g.query.from!=sentinel)

func run():
	seed(7355)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=0
	g.start()
	g.stage_survey()
	p=g.player
	p.position=g.campus.position+Vector3(0.,.02,24.)
	g.pitch=-.01
	g.yaw=0.
	g.camera_step(0.)
	await physics_frame
	bench("far",0,false)
	bench("off aim",8,false)
	bench("one",1,true)
	bench("six",6,true)
	bench("crowd",23,true)
	print("AIM BENCH failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
