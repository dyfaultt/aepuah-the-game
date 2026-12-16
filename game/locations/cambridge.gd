extends "res://locations/bungalow.gd"
## Current stucco finish, low roof with a step between wings and sunburst garage glazing.
const PUTTY := "acaaa1"

func build(campus) -> void:
	c=campus
	# Full-depth wings flank an inset porch under a continuous eave.
	preload("res://world/house_cambridge.gd").new(c,"cambridge",Vector3(-9.59,0,-5.33),Vector3(9.59,3.41,5.92),PUTTY,"eacda3","3a465e").build()
	hip("cambridge_shingles",Vector3(-3.76,3.54,.205),12.72,11.86,.684,2.81,"827c7b")
	hip("cambridge_wing",Vector3(5.92,3.425,.32),8.35,12.05,.69,1.82,"79747a")
	garage(-6.31,5.74,5.53,true)
	c._sign(Vector3(2.218,2.1,6.048),"5\n6\n0",.114,"58443f")
	sconce(2.49,2.86,4.84)
	c._box(Vector3(2.217,1.69,5.958),Vector3(.11,3.38,.14),WHITE)
	for j in 2:
		var p:=Vector3(2.36,1.889+j*.353,5.037)
		c._box(p,Vector3(.297,.302,.182),"454656")
		c._box(p+F*.103,Vector3(.171,.064,.029),WHITE)
	# Roof vents, rain leader and the offset double sash on the right wing.
	for vent in [Vector3(-6.64,4.35,.51),Vector3(8.28,4.12,.76)]:
		c._cyl(vent,.106,.99,SHADE)
		c._cyl(vent+U*.495,.212,.077,SHADE)
	c._sphere(Vector3(-4.23,4.21,-.9),Vector3(.47,.44,.47),SHADE)
	c._cyl(Vector3(-2.94,1.68,5.84),.065,3.34,"938e88")
	sidewalk(-5.98,9.34,7.47,7.31,3,3)
	sidewalk(.977,6.37,6.53,1.19,3,1)
	sidewalk(3.26,5.282,2.18,1.177,2,1)
	sidewalk(2.,-6.274,3.51,1.9,2,1)
	sidewalk(10.44,3.72,1.248,18.31,1,8)
	sidewalk(7.14,6.86,5.52,.836,4,1)
	for row in 4:
		for col in 3:
			c._box(Vector3(-.8+col*1.63,.049,7.513+row*1.056),Vector3(1.45,.092,.939),"faf2db")
	c._palm(Vector3(.838,0,7.038),5.97,.24,.56)
	# Run of low timber boards alongside the walkway.
	c._box(Vector3(11.32,.36,1.07),Vector3(.26,.72,13.29),"b49578")
	c._solid(Vector3(11.32,.91,1.07),Vector3(.26,1.82,13.29))
	for j in 36:
		c._box(Vector3(11.32,1.262,-5.38+j*.367),Vector3(.149,1.16,.345),["a76343","b67853","974e3c"][j%3])
	for x in [-7.92,8.13]:
		c._anchor(Vector3(x,3.63,6.21))
