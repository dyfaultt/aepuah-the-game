extends RefCounted
## Preset cameras use the live arena, including its lighting, materials and plants.
## Each shot lists the eye, point of interest and vertical field of view.
const STOPS := [
	["BIBBER","bibber",[
		[Vector3(43,2.97,-16.9), Vector3(43,2.13,-34.6),45.],
		[Vector3(51.8,8.32,-19.7),Vector3(43,2.17,-37.5),43.],
		[Vector3(51.,26.,-59.3),Vector3(43.,1.4,-42.5),51.]]],
	["VILLA","villa",[
		[Vector3(-40,2.89,31.6),Vector3(-40,2.01,48.3),47.5],
		[Vector3(-51,10.9,32.6),Vector3(-40,2.5,51),47.],
		[Vector3(-31.,22.8,71.4),Vector3(-40.,1.,53.),45.]]],
	["CAMBRIDGE","cambridge",[
		[Vector3(38,3.08,30.9),Vector3(38,1.94,48.7),45.],
		[Vector3(51.4,8.9,34.2),Vector3(38.,2.,51.),43.],
		[Vector3(31.,21.,70.5),Vector3(38.,1.,53.),45.]]],
	["HELL HOUSE","hell_house",[
		[Vector3(26.75,3.27,22.66),Vector3(26.,2.14,6.63),45.],
		[Vector3(39.,10.7,18.9),Vector3(26.,2.,3.7),46.],
		[Vector3(19.,21.,-16.),Vector3(26.,1.,1.),44.]]],
	["CHAPMAN GRAND","chapman_grand",[
		[Vector3(13.3,6.5,25.4),Vector3(14.,7.49,48.9),47.],
		[Vector3(-1.6,10.6,32.),Vector3(11.5,7.9,49.),53.],
		[Vector3(24.,24.,74.),Vector3(14.,6.4,54.),48.]]],
	["CHAPMAN COURT","chapman_court",[
		[Vector3(-14,6.3,26.1),Vector3(-14.,6.84,48.),46.],
		[Vector3(-30.,11.,30.),Vector3(-14.,6.28,50.),46.],
		[Vector3(-4.,24.,74.),Vector3(-14.,6.4,54.),48.]]],
	["CHAPMAN UNIVERSITY","chapman_university",[
		[Vector3(0,5.2,1.),Vector3(0,5.65,-27.),46.],
		[Vector3(-28.,8.9,5.8),Vector3(-37,2.62,-11),54.],
		[Vector3(-37,5.42,-12.),Vector3(-43,6.45,-33),49.]]],
	["DODGE COLLEGE","dodge",[
		[Vector3(-139.,1.75,-106.5),Vector3(-167.,8.6,-108.),62.],
		[Vector3(-147,4.31,-136),Vector3(-164,5,-119),53.],
		[Vector3(-132,33,-98),Vector3(-167,2,-122),56.]]],
	["ORANGE CIRCLE","plaza",[
		[Vector3(-.8,1.68,-10.6),Vector3(0,3.,0),61.],
		[Vector3(-46,1.7,-11.5),Vector3(-46,5.8,18),67.],
		[Vector3(1,43,-30),Vector3(0,0,1),61.]]],
	["CITRUS MARKET","market",[
		[Vector3(37,1.9,-141),Vector3(35,3.,-167),60.],
		[Vector3(17,3.5,-145),Vector3(37,3.,-168),54.],
		[Vector3(49,29,-135),Vector3(35,0,-167),52.]]],
	["ORANGE DEPOT","depot",[
		[Vector3(-144,1.9,53.3),Vector3(-168,3.9,53),60.],
		[Vector3(-143,5,31),Vector3(-168,4,52),55.],
		[Vector3(-135,32,72),Vector3(-168,1,53),58.]]],
	["REC PARK","park",[
		[Vector3(142,1.75,0),Vector3(169,3.,0),63.],
		[Vector3(154,4.,-21),Vector3(165,2,0),63.],
		[Vector3(133,31,16),Vector3(168,1,0),62.]]],
	["WILSON FIELD","wilson",[
		[Vector3(-50,2.24,-154.8),Vector3(-52,2.,-171),67.],
		[Vector3(-27,4.2,-160),Vector3(-58,2.,-171),58.],
		[Vector3(-54,27,-135),Vector3(-52,0,-169),59.]]],
	["CITRUS DRIVE-IN","cinema",[
		[Vector3(-42,2.55,157),Vector3(-49,5.05,177.5),57.],
		[Vector3(-76,5.,154),Vector3(-50,4,172),59.],
		[Vector3(-60,21.,132),Vector3(-49,2,168),57.]]],
	["HART PARK PLUNGE","pool",[
		[Vector3(39.5,1.76,159.6),Vector3(45.5,1.63,173.5),55.],
		[Vector3(64.55,4.15,159.51),Vector3(44.505,.93,170.688),58.],
		[Vector3(46,26.,139),Vector3(46,1,169),58.]]]
]
const OUTLYING:=[Vector2(-167,-122),Vector2.ZERO,Vector2(35,-167),Vector2(-168,53),Vector2(169,0),Vector2(-52,-169),Vector2(-49,169),Vector2(45.5,168.5)]
# Each transform moves its original eye and target together, including lot rotation.
var transforms: Array = []
var index := 0
var view := 0
var dusk := false

func select(cam:Camera3D, location:int, angle:int) -> void:
	index=posmod(location,STOPS.size())
	view=posmod(angle,STOPS[index][2].size())
	var shot:Array=STOPS[index][2][view]
	var move:Transform3D=transforms[index] if index<transforms.size() else Transform3D.IDENTITY
	cam.position=move*shot[0]
	cam.look_at(move*shot[1])
	cam.fov=shot[2]

func labels() -> Dictionary:
	var views := ["STREET","ANGLE","ROOF"] if index!=6 else ["MALL","PIAZZA","LIBRARY"]
	return {"site":STOPS[index][0],"count":STOPS.size(),"stop":index+1,"view":views[view],"dusk":dusk}
