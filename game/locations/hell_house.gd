extends "res://locations/bungalow.gd"
## Lomita's garage projects well beyond the front door and has a lower side porch.
const ROSE := "db958b"
const TILE := "8d7365"

func _solar() -> void:
	var slope:=atan2(1.32,4.97)
	var pitch:=Basis(X,slope)
	var center:=Vector3(-4.46,4.16,.591)
	for i in 5:
		for j in 2:
			var p:=center+pitch*Vector3((i-2)*1.322,0,(j-.5)*1.41)
			c._box(p,Vector3(1.312,.077,1.397),"b7bbbe",pitch)
			c._box(p+pitch.y*.046,Vector3(1.238,.031,1.336),"324761",pitch)
			for k in [-1,0,1]:
				c._box(p+pitch*Vector3(k*.31,.064,0),Vector3(.013,.011,1.33),"728aa0",pitch)
			c._box(p+pitch.y*.065,Vector3(1.24,.011,.016),"728aa0",pitch)

func build(campus) -> void:
	c=campus
	preload("res://world/house_lomita.gd").new(c,"hell",Vector3(-9.,0.,-6.22),Vector3(9.,3.29,6.74),ROSE,"853f40","472632").build()
	hip("lomita_shingles",Vector3(0,3.432,-1.704),18.85,9.94,1.32,2.14,TILE)
	gable(4.97,3.34,9.15,1.532,-1.667,6.915,ROSE,TILE)
	_solar()
	garage(4.97,6.74,5.617)
	sconce(4.97,3.802,6.98)
	c._beam(Vector3(.985,1.51,6.52),Vector3(-.082,3.24,6.52),.155,WHITE,"b")
	c._box(Vector3(.393,3.191,4.758),Vector3(1.24,.173,3.77),WHITE)
	c._box(Vector3(.39,3.324,4.758),Vector3(1.34,.094,3.81),TILE)
	c._solid(Vector3(.39,3.261,4.758),Vector3(1.34,.22,3.81),false)
	c._sign(Vector3(1.628,2.58,6.766),"1927",.18,"552f38")
	c._box(Vector3(-1.224,2.996,3.479),Vector3(2.822,.153,1.48),TILE,Basis(X,.178))
	c._slope(Vector3(-1.224,2.996,3.479),Vector3(2.822,.153,1.48),Basis(X,.178))
	c._box(Vector3(-1.224,2.826,4.188),Vector3(2.89,.15,.146),WHITE)
	c._box(Vector3(-2.232,1.398,4.08),Vector3(.086,2.798,.079),WHITE)
	sconce(-2.14,2.49,2.84)
	c._box(Vector3(-3.87,2.813,-7.126),Vector3(8.19,.137,2.27),WHITE)
	c._solid(Vector3(-3.87,2.813,-7.126),Vector3(8.19,.137,2.27),false)
	for d in [-7.681,-.201]:
		c._box(Vector3(d,1.42,-8.071),Vector3(.15,2.81,.15),WHITE)
		c._solid(Vector3(d,1.42,-8.071),Vector3(.15,2.81,.15))
	sidewalk(-3.87,-7.31,8.17,2.18,4,1)
	sidewalk(5.45,9.43,7.035,5.48,3,3)
	sidewalk(-1.09,5.43,1.56,5.23,1,3)
	sidewalk(.816,7.438,2.259,1.22,2,1)
	shrub(.216,5.71,1.139,1.845)
	c._flowerbed(Vector3(.371,.072,6.47),.58,.39,14)
	c._bloomtree(Vector3(-6.95,0,7.66),7.5,false)
	c._cyl(Vector3(-6.95,.055,7.66),2.57,.109,"735245")
	for j in 22:
		var angle:=TAU*j/22.
		c._cyl(Vector3(-6.95+cos(angle)*1.29,.116,7.66+sin(angle)*1.29),.305,.232,"af7759")
	for j in 6:
		shrub(-9.77,3.1+j*1.49,1.514,2.09)
	c._anchor(Vector3(4.97,5.022,6.89))
	c._anchor(Vector3(-7.424,3.49,3.28))
