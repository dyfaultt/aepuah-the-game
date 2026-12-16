extends SceneTree
## Check the fitted roof of every parked vehicle. For the old and revised
## profiles, land a real fighter, then step across the roof in both directions.
const FLEET=preload("res://world/fleet.gd")
const UP:=Vector3.UP
const NAMES:=["sedan","crossover","student","pickup","hatch","van","compact","coupe"]
var errors:=0
var steps:=0
var worst:=0.
var g
func _initialize():call_deferred("run")
func move(axis:Vector3):
	g.player.walk=axis
	if not axis.is_zero_approx():g.player.facing=axis.normalized()
	g.tick(1./60.)
	steps+=1
func run():
	var args:=OS.get_cmdline_user_args()
	seed(int(args[0]) if args.size() else 345123)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.survey=true
	g.kind=int(args[1]) if args.size()>1 else 0
	g.start(true)
	g.fx.silenced=true
	g.fx.music.stop()
	g.hud.hide()
	var p=g.player
	await physics_frame
	await process_frame
	var counts:={}
	var walked:=0
	for row in g.campus.fleet.cars:
		var tr:Transform3D=row[0]
		var i:int=row[1]
		var profile:Array=FLEET.PROFILES[i]
		var roof:=tr*Vector3(0.,profile[3],(profile[5]+profile[7])*.5)
		var name:String=NAMES[i]
		counts[name]=int(counts.get(name,0))+1
		var fault:=false
		var excursion:=0.
		for side in [-1.,1.]:
			var across:Vector3=tr.basis.x*side
			p.position=roof+UP*.165-across*.203
			p.velocity=Vector3.ZERO
			for j in 23:move(Vector3.ZERO)
			var start:Vector3=p.position
			for j in 16:
				move(across*.277)
				excursion=maxf(excursion,absf(p.position.y-roof.y))
			var reached:float=(p.position-start).dot(across)
			if excursion>.064 or reached<.304 or not p.is_on_floor():
				fault=true
				print("MISS ",name," at=",roof," feet=",p.position," excursion=",excursion," progress=",reached," floor=",p.is_on_floor())
		if fault:errors+=1
		else:walked+=1
		worst=maxf(excursion,worst)
		print("CAR ",walked+errors," ",name," origin=",tr.origin," roof=",roof," two_way=",not fault)
		if steps%780==0:await process_frame
	print("PARKING layout=",g.campus.layout_id," hero=",p.kind," vehicles=",walked+errors," tested=",walked," types=",counts.size()," steps=",steps," miss=",errors," worst_m=",worst)
	print("FLEET ",counts)
	g.queue_free()
	await process_frame
	quit(1 if errors or not walked else 0)
