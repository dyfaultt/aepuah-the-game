extends "res://locations/bungalow.gd"
## Van Bibber. Blue shakes, a shallow cross gable and a projecting diamond-light bay.
const BLUE := "587387"
const TILE := "626279"

func _shutters(x:float,z:float) -> void:
	for side in [-1,1]:
		var p := Vector3(x+side*1.17,1.98,z+.09)
		c._box(p,Vector3(.535,1.73,.105),EDGE)
		for j in 3:
			c._box(p+Vector3((j-1)*.168,0,.061),Vector3(.149,1.71,.028),WHITE)
		for j in [-1,1]:
			c._box(p+Vector3(0,j*.597,.091),Vector3(.58,.116,.048),WHITE)

func _bay() -> void:
	# Clip each diamond strip against the rectangular glazing.
	for d in [-1.,1.]:
		for j in range(-4,5):
			var intercept := j*.49
			var lo := maxf(-.888,(-1.02-intercept)/1.24)
			var hi := minf(.888,(1.02-intercept)/1.24)
			if hi<=lo:continue
			c._beam(Vector3(2.95+d*lo,1.75+lo*1.24+intercept,6.267),
				Vector3(2.95+d*hi,1.75+hi*1.24+intercept,6.267),.032,WHITE,"b")
	c._box(Vector3(2.95,3.04,5.99),Vector3(4.,.137,1.27),WHITE)
	c._box(Vector3(2.95,3.20,5.97),Vector3(4.09,.14,1.38),TILE,Basis(X,.149))

func _porch() -> void:
	sconce(-.11,2.28,5.4)
	c._box(Vector3(-1.38,.03,6.17),Vector3(2.16,.071,1.86),"cfb79b")
	c._box(Vector3(-1.38,.069,6.),Vector3(2.04,.043,1.55),EDGE)
	for side in [-1,1]:
		c._box(Vector3(-.552+side*.168,1.825,6.58),Vector3(.048,3.062,.055),WHITE)
	for j in 5:
		var p := Vector3(-.55,.475+j*.598,6.58)
		for k in 9:
			var a := float(k)*TAU/9.
			var b := float(k+1)*TAU/9.
			c._beam(p+Vector3(cos(a)*.163,sin(a)*.206,0),p+Vector3(cos(b)*.163,sin(b)*.206,0),.027,WHITE,"b")
	c._solid(Vector3(-.55,1.75,6.58),Vector3(.38,3.5,.12))
	# A smooth turn toward the side drive, with level ends on the campus path.
	var curve:=Curve3D.new()
	curve.add_point(Vector3(-1.37,.074,7.),Vector3.ZERO,Vector3(0,0,3.7))
	curve.add_point(Vector3(8.55,.074,12.41),Vector3(-4.95,0,0))
	curve.bake_interval=.17
	var points:=curve.get_baked_points()
	for i in range(points.size()-1):
		var a:=points[i]
		var b:=points[i+1]
		var axis:=a.direction_to(b)
		c._box((a+b)*.5,Vector3(1.19,.024,a.distance_to(b)+.127),PAVE,Basis(U,atan2(axis.x,axis.z)))

func build(campus) -> void:
	c=campus
	preload("res://world/house_bibber.gd").new(c,"bibber",Vector3(-9.25,0,-5.7),Vector3(9.25,3.4,6.56),BLUE,"ffdfab","704233",true).build()
	hip("bibber_shingles",Vector3(0,3.522,-.16),19.46,12.02,1.47,3.68,TILE)
	gable(-5.14,3.33,9.91,2.025,.355,6.873,WHITE,TILE)
	c._box(Vector3(-5.14,4.582,6.89),Vector3(.65,.68,.075),EDGE)
	for i in 5:
		c._box(Vector3(-5.14,4.35+i*.119,6.948),Vector3(.447,.066,.064),SHADE)
	var chimney:=Vector3(1.89,4.62,-.72)
	c._box(chimney,Vector3(.94,1.88,.8),"a45444")
	for j in 4:
		c._box(chimney+U*(.21+j*.168),Vector3(.953,.021,.812),"ce8360")
	c._box(chimney+U*.916,Vector3(1.05,.1,.92),EDGE)
	c._box(chimney+U*1.07,Vector3(.64,.22,.65),SHADE)
	c._box(chimney+U*1.21,Vector3(.885,.063,.84),SHADE)
	c._solid(chimney+U*.15,Vector3(.95,2.18,.84),false)
	_shutters(-5.28,6.56)
	_shutters(7.68,5.35)
	_bay()
	_porch()
	# Satellite shows a separate garage to the right and rear of the house.
	preload("res://world/house_garage.gd").new(c,"garage",Vector3(4.58,0,-13.41),Vector3(10.74,2.98,-7.35),BLUE,"bd8967","543935",true).build()
	hip("bibber_garage",Vector3(7.66,3.09,-10.38),6.81,6.59,1.04,2.71,TILE)
	garage(7.66,-7.35,5.11)
	sidewalk(9.41,-6.55,6.93,1.7,3,1)
	sidewalk(11.51,3.62,3.7,18.75,2,8)
	c._bloomtree(Vector3(-2.54,0,-9.39),9.,false)
	for p in [[-8.01,7.817,1.99,1.31],[-3.29,7.106,.873,.67],[.54,6.33,.961,.92],[4.997,6.652,1.165,.92],[6.89,6.27,1.17,.75],[8.87,6.291,1.22,.93]]:
		shrub(p[0],p[1],p[2],p[3])
	c._flowerbed(Vector3(1.55,.05,6.65),.91,.29,10)
	c._anchor(chimney+U*1.2)
	c._anchor(Vector3(-5.14,5.48,6.91))
	c._anchor(Vector3(8.72,3.54,5.74))
