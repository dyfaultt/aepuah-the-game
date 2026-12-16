extends RefCounted
## Katella Avenue corner. The dark wood portal wraps the two street elevations.
## Geometry goes into campus.gd's existing batches, including the dusk-lit panes.

const POST := "45414a"
const METAL := "263349"
const TRIM := "f8f2df"
const BONE := "e8d8bf"
const GLASS := ["3a7392", "477394", "285677", "4a88a3", "31516c", "627891"]
const U := Vector3.UP
const F := Vector3.BACK

func _pane(c, p:Vector3, w:float, h:float, idx:int) -> void:
	c._box(p+F*.035,Vector3(w+.14,h+.14,.11),TRIM)
	c._emit("b",p+F*.10,Vector3(w,h,.052),GLASS[idx%GLASS.size()],Basis.IDENTITY,"glass")
	c._box(p+Vector3(0,-h*.375,.135),Vector3(w,h*.25,.018),"679eb6")
	c._box(p+Vector3(0,-h*.25,.15),Vector3(w,.055,.04),TRIM)
	c._box(p+Vector3(0,-h*.5-.066,.114),Vector3(w+.28,.109,.31),TRIM)
	c._box(p+F*.164,Vector3(.062,h,.04),TRIM)

func _balcony(c, x:float, y:float, z:float, top:bool) -> void:
	# A recessed frame around the clear balcony glass.
	for sign_x in [-1.,1.]:
		c._box(Vector3(x+sign_x*1.19,y+1.46,z+.024),Vector3(.51,2.89,.071),"514b53")
	for dy in [.198,2.77]:
		c._box(Vector3(x,y+dy,z+.028),Vector3(1.90,.35,.081),"514b53")
	c._box(Vector3(x,y,z+.53),Vector3(3.14,.19,1.13),TRIM)
	c._solid(Vector3(x,y,z+.53),Vector3(3.14,.19,1.13),false)
	for side in [-1,1]:
		c._box(Vector3(x+side*1.47,y+.56,z+1.01),Vector3(.082,.95,.082),METAL)
		c._box(Vector3(x+side*1.47,y+1.03,z+.54),Vector3(.078,.082,.97),METAL)
	for i in 4:
		c._box(Vector3(x,y+.25+i*.26,z+1.01),Vector3(3.,.088,.08),METAL)
	# Warm porch light on the cladding return, with a recessed diffuser.
	if roundi(absf(x)*4.+y)%3!=0:
		var lantern:=Vector3(x-1.191,y+1.912,z+.181)
		c._box(lantern,Vector3(.196,.571,.176),METAL)
		c._emit("b",lantern+F*.097,Vector3(.107,.413,.044),"ffb068",Basis.IDENTITY,"light")
		for h in [-.148,.136]:
			c._box(lantern+U*h+F*.119,Vector3(.186,.017,.027),POST)
	if roundi(x+y)%2==0:
		c.gardens.basket(c,Vector3(x+.39,y+.928,z+1.192))
	if top:
		# Cantilevered metal sunblind with daylight between slats.
		c._solid(Vector3(x,y+2.82,z+.645),Vector3(3.24,.09,1.15),false)
		for k in 6:
			c._box(Vector3(x,y+2.82,z+.15+k*.2),Vector3(3.24,.09,.145),"a59481")
		for side in [-1,1]:
			c._box(Vector3(x+side*1.29,y+2.73,z+.61),Vector3(.082,.134,1.24),METAL)

func _apartments(c, first:float, count:int, pitch:float, z:float, offset:int) -> void:
	for i in count:
		var x := first+i*pitch
		var flank:=z<1. or z>10.
		if flank:_pane(c,Vector3(x,1.81,z),2.03,2.14,i+offset)
		for j in 3:
			var base := 3.52+j*3.06
			if (i+offset)%2==0:
				_balcony(c,x,base,z,j==2)
				if flank:_pane(c,Vector3(x,base+1.38,z+.045),1.86,2.20,2)
			elif flank:
				_pane(c,Vector3(x,base+1.54,z),1.86,2.36,i+j+offset)

func _portal(c, x:float, z:float, entrance:bool) -> void:
	# x marks the center of a pair of full-height windows on one side of the corner.
	var side := -1. if entrance else 1.
	var pier := x+side*3.01
	# The front lintel laps over the edge of the return.
	var span := 6.905 if entrance else 6.155
	var center := pier+side*(.69-span*.5)
	c._box(Vector3(pier,6.37,z+.39),Vector3(1.38,12.74,.79),POST)
	c._box(Vector3(center,13.95,z+.39),Vector3(span,2.44,.79),POST)
	c._box(Vector3(center,15.2,z+.39),Vector3(span,.11,.86),METAL)
	c._solid(Vector3(center,13.99,z+.39),Vector3(span,2.53,.86),false)
	for row in 36:
		c._box(Vector3(pier,.16+row*.35,z+.79),Vector3(1.38,.028,.028),"372c3b")
	for row in 6:
		c._box(Vector3(center,12.94+row*.36,z+.79),Vector3(span,.028,.028),"372c3b")
	c._box(Vector3(x,7.88,z+.084),Vector3(4.74,9.73,.18),TRIM)
	for j in 2:
		for k in [-1,1]:
			_pane(c,Vector3(x+k*1.15,7.99+j*3.05,z+.18),2.,2.37,j+k+2)
	if entrance:
		for d in [-1.,1.]:
			c._box(Vector3(x+d*1.75,1.405,z+.04),Vector3(1.15,2.81,.31),METAL)
			c._box(Vector3(x+d*1.22,1.41,z+.235),Vector3(.087,2.82,.084),TRIM)
			c._box(Vector3(x+d*1.29,1.43,z+.295),Vector3(.095,.31,.087),POST)
		c._box(Vector3(x,4.18,z+.04),Vector3(4.66,2.68,.31),METAL)
	else:c._box(Vector3(x,2.76,z+.04),Vector3(4.66,5.52,.31),METAL)
	for k in 4:
		var panel := x+(k-1.5)*1.14
		if not entrance or k in [0,3]:c._emit("b",Vector3(panel,1.49,z+.23),Vector3(1.06,2.79,.08),GLASS[k],Basis.IDENTITY,"glass")
		c._emit("b",Vector3(panel,4.17,z+.23),Vector3(1.06,2.36,.08),GLASS[3-k],Basis.IDENTITY,"glass")
	c._box(Vector3(x,2.84 if entrance else 2.37,z+.28),Vector3(4.57,.074,.046),METAL)
	c._box(Vector3(x,5.51,z+.6),Vector3(4.78,.14,1.2),"afbbc3")
	c._solid(Vector3(x,5.51,z+.6),Vector3(4.78,.14,1.2),false)
	for k in [-1,1]:
		c._emit("b",Vector3(x+k*1.52,5.43,z+.83),Vector3(.5,.049,.24),"ffe6b2",Basis.IDENTITY,"light")
	if entrance:
		# Portal canopy truss, brushed kick plates and an LED soffit.
		for d in [-1.,1.]:
			var end:=Vector3(x+1.934*d,5.441,z+1.036)
			c._beam(end-U*.041,Vector3(x+1.934*d,4.648,z+.258),.073,METAL)
			c._box(Vector3(x+1.76*d,.192,z+.269),Vector3(.998,.374,.103),POST)
			c._box(Vector3(x+1.761*d,1.94,z+.328),Vector3(.176,.632,.12),METAL)
			c._emit("b",Vector3(x+1.761*d,1.94,z+.401),Vector3(.081,.527,.038),"ffcb7e",Basis.IDENTITY,"light")
		c._emit("b",Vector3(x,5.409,z+1.088),Vector3(3.38,.047,.068),"ffbb79",Basis.IDENTITY,"light")
		c._sign(Vector3(x,6.08,z+.25),"CHAPMAN GRAND",.68,METAL)
		c._emit("b",Vector3(x,.076,z+2.40),Vector3(4.83,.052,4.80),BONE,Basis.IDENTITY,"mall")

func build(c) -> void:
	var origin:Transform3D = c.frame
	# Through-glazed horizontal strips and occupied rooms replace the infill.
	preload("res://world/grand_rooms.gd").new().build(c)
	for d in [-1.,1.]:
		c._box(Vector3(0,3.46,d*5.235),Vector3(22.91,.17,.22),TRIM)
		c._box(Vector3(d*11.347,3.46,0.),Vector3(.22,.17,10.47),TRIM)
	c._box(Vector3(0,12.99,0),Vector3(22.94,.21,10.73),TRIM)
	c._solid(Vector3(0,12.99,0),Vector3(22.94,.21,10.73),false)
	# Raised frame returns around a glazed corner. The entry canopy faces the walk.
	_apartments(c,-9.62,5,3.24,5.2,0)
	_portal(c,8.88,5.2,true)
	c._solid(Vector3(5.87,6.42,5.65),Vector3(1.38,12.84,.74))
	c._solid(Vector3(11.75,6.42,-.27),Vector3(.74,12.84,1.38))
	c.frame=origin*Transform3D(Basis(U,PI*.5),Vector3(11.3,0,0))
	_portal(c,-2.74,0.,false)
	_apartments(c,3.09,1,3.4,0.,1)
	c.frame=origin*Transform3D(Basis(U,PI),Vector3.ZERO)
	_apartments(c,-9.6,7,3.2,5.2,1)
	c.frame=origin*Transform3D(Basis(U,-PI*.5),Vector3.ZERO)
	_apartments(c,-3.34,3,3.34,11.3,1)
	c.frame=origin
	for x in [-8.6,-1.3,4.8]:
		c._box(Vector3(x,13.50,-1.29),Vector3(3.,.96,2.),"968484")
		c._box(Vector3(x,14.02,-1.29),Vector3(3.18,.13,2.18),TRIM)
		c._solid(Vector3(x,13.53,-1.29),Vector3(3.18,1.11,2.18),false)
		for j in 4:
			c._box(Vector3(x,13.25+j*.145,-.28),Vector3(2.44,.067,.047),METAL)
	for x in [-9.38,2.98]:
		c._box(Vector3(x,.31,5.78),Vector3(3.44,.61,.91),"655364")
		c._box(Vector3(x,.63,5.78),Vector3(3.55,.11,.99),TRIM)
		c._solid(Vector3(x,.34,5.78),Vector3(3.55,.68,.99))
		c._flowerbed(Vector3(x,.67,5.78),1.49,.24,10)
	# Low clipped hedges return toward the sidewalk beside the lobby.
	for side in [-1,1]:
		var base:=Vector3(8.88+side*2.98,.36,7.98)
		c._box(base,Vector3(1.04,.72,3.64),"31603d")
		c._box(base+U*.311,Vector3(1.059,.188,3.67),"689833")
		c._solid(base,Vector3(1.04,.79,3.64))
		for k in 7:
			c._sphere(base+Vector3(.206*side,.4,k*.50-1.5),Vector3(.55,.236,.567),"7ea83c")
	c._anchor(Vector3(10.92,15.16,6.))
	c._anchor(Vector3(-10.08,12.98,5.92))
	c._anchor(Vector3(0,13.02,-5.36))
