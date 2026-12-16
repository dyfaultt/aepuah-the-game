extends RefCounted
## State College Boulevard. A double-height limestone portal, brick tower,
## arcades, recessed balconies and tiled pavilion roofs distinguish Court.

const LIMESTONE := "fff1d2"
const SAND := "e7bb84"
const GOLD := "c69363"
const CLAY := "b35539"
const CHOCOLATE := "884f43"
const SHADOW := "493547"
const IRON := "372f3d"
const GLASS := ["456080","3e7895","3d526e","6593a8","497594"]
const F := Vector3.BACK
const U := Vector3.UP
const SIDEWAYS := Basis(Vector3(1,0,0),Vector3(0,0,1),Vector3(0,-1,0))

func _arch(c, p:Vector3, w:float, jamb:float, border:float, trim:String, fill:String) -> void:
	# A round cap and a flat reveal, layered once for the surround and once for the opening.
	var top := p+U*jamb
	c._emit("round",top,Vector3(w+border*2,.095,w+border*2),trim,SIDEWAYS)
	c._box(p+U*(jamb*.5),Vector3(w+border*2,jamb,.11),trim)
	c._emit("round",top+F*.07,Vector3(w,.054,w),fill,SIDEWAYS)
	c._box(p+U*(jamb*.5)+F*.075,Vector3(w,jamb,.066),fill)

func _window(c, p:Vector3, idx:int, crown:bool) -> void:
	c._box(p+F*.038,Vector3(1.68,1.72,.095),LIMESTONE)
	c._emit("b",p+F*.112,Vector3(1.49,1.53,.06),GLASS[idx%5],Basis.IDENTITY,"glass")
	c._box(p+F*.17,Vector3(.065,1.53,.062),LIMESTONE)
	c._box(p+Vector3(0,.37,.169),Vector3(1.49,.07,.067),LIMESTONE)
	c._box(p+Vector3(0,-.88,.12),Vector3(1.91,.15,.28),LIMESTONE)
	if crown:
		c._emit("roof",p+Vector3(0,1.08,.11),Vector3(2.07,.51,.28),LIMESTONE)
		c._emit("roof",p+Vector3(0,1.05,.26),Vector3(1.6,.34,.046),SAND)
		for d in [-1,1]:
			c._box(p+Vector3(d*.61,-1.03,.1),Vector3(.19,.27,.2),GOLD)

func _rail(c, p:Vector3, w:float) -> void:
	if w>2. and p.y>7.:
		c.gardens.basket(c,p+Vector3(-.368,.642,.192))
	c._box(p+U*.73,Vector3(w,.077,.084),IRON)
	c._box(p+U*.12,Vector3(w,.077,.084),IRON)
	for i in 8:
		c._box(p+Vector3(w*(float(i)/7.-.5),.43,0),Vector3(.048,.6,.054),IRON)

func _loggia(c, x:float, z:float) -> void:
	# Street balconies sit behind the two stories of stonework below and the arcade above.
	c._box(Vector3(x,6.73,z+.17),Vector3(3.4,13.46,.43),GOLD)
	c._solid(Vector3(x,6.72,z+.43),Vector3(3.44,13.44,.56))
	for row in 2:
		var bottom := .22+row*2.62
		for d in [-1,1]:
			_arch(c,Vector3(x+d*.755,bottom,z+.46),1.21,1.51,.13,"f9dcae",SHADOW)
			_rail(c,Vector3(x+d*.755,bottom,z+.62),1.2)
		c._box(Vector3(x,bottom-.07,z+.4),Vector3(3.5,.16,.54),LIMESTONE)
	for row in 2:
		var bottom := 5.47+row*2.62
		c._box(Vector3(x,bottom+1.18,z+.414),Vector3(2.95,2.36,.083),SHADOW)
		c._box(Vector3(x,bottom+1.1,z+.47),Vector3(1.64,2.08,.04),"3a495e")
		c._box(Vector3(x,bottom+1.1,z+.50),Vector3(.07,2.08,.039),"8c796e")
		c._box(Vector3(x,bottom,z+.43),Vector3(3.42,.21,.52),LIMESTONE)
		_rail(c,Vector3(x,bottom,z+.62),2.87)
		var pendant:=Vector3(x+(1.086 if row==0 else -1.086),bottom+1.709,z+.588)
		c._box(pendant,Vector3(.236,.428,.17),IRON)
		c._emit("b",pendant+F*.092,Vector3(.171,.347,.054),"ffb457",Basis.IDENTITY,"light")
		c._box(pendant+U*.211,Vector3(.301,.071,.244),IRON)
		c._box(pendant-U*.21,Vector3(.29,.061,.226),IRON)
		for d in [-1.,1.]:c._box(pendant+U*.038*d+F*.112,Vector3(.202,.015,.041),IRON)
	c._box(Vector3(x,10.67,z+.46),Vector3(3.52,.21,.56),LIMESTONE)
	for k in [-1,0,1]:
		var p := Vector3(x+k*.96,10.76,z+.44)
		_arch(c,p,.80,1.33,.075,"e9c99b",SHADOW)
		c._emit("round",p+Vector3(0,2.16,.05),Vector3(.30,.093,.30),"a7724e",SIDEWAYS)
		for i in 4:
			c._cyl(p+Vector3((i-1.5)*.188,.27,.164),.078,.53,LIMESTONE)
		c._box(p+Vector3(0,.56,.154),Vector3(.85,.09,.15),LIMESTONE)
	c._box(Vector3(x,13.48,z+.2),Vector3(3.64,.24,.87),LIMESTONE)

func _tile_mesh(c) -> void:
	# A shallow four-sided roof shared by the three towers.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector3(-.5,0,.5),Vector3(.5,0,.5),Vector3(.5,0,-.5),Vector3(-.5,0,-.5)]
	for j in 4:
		c._tri(tool,corners[j],U,corners[(j+1)%4],Color.WHITE)
	c.meshes["court_tile"]=tool.commit()

func _pavilion(c, x:float, y:float, w:float, z:float) -> void:
	var p := Vector3(x,y,z)
	c._box(p-U*.35,Vector3(w,.72,w),SAND)
	c._box(p-U*.25,Vector3(w+.22,.15,w+.22),LIMESTONE)
	c._box(p+U*.024,Vector3(w+.43,.18,w+.43),LIMESTONE)
	c._emit("court_tile",p+U*.1,Vector3(w+.44,.85,w+.44),CLAY)
	c._solid(p-U*.30,Vector3(w+.43,.81,w+.43),false)
	c._roof_mesh("court_tile",p+U*.1,Vector3(w+.44,.85,w+.44))
	for d in [-1,1]:
		for j in [-1,1]:
			c._beam(p+U*.96,p+Vector3(d*(w*.5+.23),.09,j*(w*.5+.23)),.103,"de8351")
	c._emit("cone",p+U*1.21,Vector3(.15,.69,.15),IRON)

func _gate(c) -> void:
	# Keep the fanlight over the portal. Only the upper arch is infilled.
	c._emit("b",Vector3(0,8.34,5.30),Vector3(4.34,11.44,.887),CHOCOLATE,Basis.IDENTITY,"brick")
	c._box(Vector3(0,4.32,5.79),Vector3(4.42,3.84,.3),LIMESTONE)
	for side in [-1.,1.]:
		c._box(Vector3(side*1.734,1.21,5.43),Vector3(.907,2.42,.99),LIMESTONE)
		c._solid(Vector3(side*1.757,1.21,5.60),Vector3(.932,2.42,1.23),false)
		c._box(Vector3(side*1.454,1.70,6.011),Vector3(.312,3.40,.19),"dbb382")
	for k in 18:
		var a:=PI*float(k)/18.
		var b:=PI*float(k+1)/18.
		var center:=Vector3(0,3.41,6.04)
		c._beam(center+Vector3(cos(a),sin(a),0)*1.525,center+Vector3(cos(b),sin(b),0)*1.525,.37,"dbb382")
		# Upper semicircle of stained glass in the stone reveal.
		var x:=(float(k)+.5)/9.-1.
		var h:=sqrt(1.-x*x)*1.36
		c._emit("b",center+Vector3(x*1.36,h*.5,.071),Vector3(.16,h+.048,.043),"3a6d86",Basis.IDENTITY,"glass")
	c._box(Vector3(0,2.93,6.142),Vector3(2.77,1.06,.084),IRON)
	for j in range(-2,3):
		var angle := j*PI/6.
		c._beam(Vector3(0,3.41,6.16),Vector3(sin(angle)*1.36,3.41+cos(angle)*1.36,6.16),.061,IRON)
	for d in [-1,1]:
		c._box(Vector3(.67*d,2.925,6.21),Vector3(1.21,.85,.069),"77adc7")
		var p := Vector3(d*1.96,0.,6.08)
		c._box(p+U*2.69,Vector3(.34,5.38,.38),LIMESTONE)
		c._box(p+U*.41,Vector3(.51,.82,.57),SAND)
		c._box(p+U*3.43,Vector3(.51,.24,.51),SAND)
		c._box(p+Vector3(0,2.15,.24),Vector3(.24,.65,.26),IRON)
		c._emit("b",p+Vector3(0,2.15,.375),Vector3(.174,.47,.039),"ffdb8f",Basis.IDENTITY,"light")
	c._box(Vector3(0,5.70,6.03),Vector3(4.61,1.09,.58),LIMESTONE)
	c._box(Vector3(0,6.28,6.02),Vector3(4.82,.21,.81),SAND)
	c._sign(Vector3(0,5.74,6.35),"CHAPMAN COURT",.644,"793a36")
	for k in [-1,0,1]:
		var p := Vector3(k*1.19,10.41,5.89)
		_arch(c,p,.96,1.66,.11,LIMESTONE,"345879")
		c._box(p+Vector3(0,.90,.13),Vector3(.061,1.85,.054),LIMESTONE)
		c._box(p+Vector3(0,1.63,.13),Vector3(.98,.073,.054),LIMESTONE)
		for j in 2:
			var pane:=Vector3(k*1.19,7.43+j*1.47,5.86)
			c._box(pane-F*.05,Vector3(1.111,1.418,.088),LIMESTONE)
			c._emit("b",pane,Vector3(.986,1.29,.089),"455668",Basis.IDENTITY,"glass")
			c._box(pane+F*.053,Vector3(.047,1.29,.042),LIMESTONE)
	c._box(Vector3(0,10.31,5.90),Vector3(3.79,.21,.36),LIMESTONE)
	_pavilion(c,0.,14.04,4.65,3.52)

func build(c) -> void:
	var origin:Transform3D = c.frame
	_tile_mesh(c)
	preload("res://world/court_rooms.gd").new().build(c)
	c._footprint(Vector3(0,6.95,5.64),Vector3(4.49,13.9,1.21))
	c._solid(Vector3(0,8.15,5.64),Vector3(4.49,11.5,1.21),false)
	c._solid(Vector3(0,13.09,0),Vector3(23.36,.35,10.48),false)
	for height in [.34,2.61,5.22]:
		var col:=LIMESTONE if height>2 else GOLD
		for d in [-1.,1.]:
			c._box(Vector3(d*11.55,height,0.),Vector3(.22,.166,10.28),col)
			c._box(Vector3(d*6.55,height,5.06),Vector3(10.26,.166,.28),col)
		c._box(Vector3(0.,height,-5.06),Vector3(23.36,.166,.28),col)
	for height in [12.92,13.17]:
		c._box(U*height,Vector3(23.36,.19,10.48),LIMESTONE)
	_gate(c)
	for d in [-1,1]:
		var bay:float = d*6.72
		_loggia(c,bay,5.01)
		# Deepen the window reveal with stepped sill brackets rather than
		# adding a second window over the transparent street glazing.
		for j in 5:
			var sill:=Vector3(d*3.61,.714+j*2.61,5.17)
			c._box(sill-U*.068,Vector3(1.878,.131,.32),LIMESTONE)
			for s in [-1.,1.]:c._box(sill+Vector3(s*.602,-.184,.02),Vector3(.136,.205,.228),GOLD)
		c._box(Vector3(d*10.,6.78,5.10),Vector3(3.,13.56,.60),CHOCOLATE)
		c._box(Vector3(d*10.,5.25,5.42),Vector3(2.52,10.5,.095),SAND)
		for i in 5:
			var y := 1.55+i*2.61
			if i==4:
				c._emit("roof",Vector3(d*3.61,y+1.08,5.12),Vector3(2.07,.51,.28),LIMESTONE)
				c._emit("roof",Vector3(d*3.61,y+1.05,5.27),Vector3(1.6,.34,.046),SAND)
			_window(c,Vector3(d*10.,y,5.47),i+2,false)
		c._box(Vector3(d*10.,12.19,5.78),Vector3(2.05,.14,.76),"205151",Basis(Vector3.RIGHT,.24))
		c._solid(Vector3(d*10.,6.81,5.33),Vector3(3.03,13.62,.44))
		_pavilion(c,d*9.92,13.67,3.34,3.78)
		c._anchor(Vector3(d*10.,13.75,5.57))
		# Slender cypress trees flank the gateway and repeat down the courtyard side.
		for x in [d*4.69,d*8.58]:
			c._cyl(Vector3(x,.79,5.94),.19,1.58,"82513c")
			c._sphere(Vector3(x,3.81,5.94),Vector3(.89,6.32,.87),"245b3a")
			c._sphere(Vector3(x-.083,4.87,5.99),Vector3(.72,5.32,.68),"457838")
		c._box(Vector3(bay,.33,5.98),Vector3(5.42,.64,.69),GOLD)
		c._box(Vector3(bay,.66,5.98),Vector3(5.60,.137,.82),LIMESTONE)
		c._box(Vector3(bay,.81,5.98),Vector3(5.34,.28,.67),"397139")
		c._solid(Vector3(bay,.48,5.98),Vector3(5.60,.96,.82))
		c._flowerbed(Vector3(bay,.835,5.98),2.44,.13,10)
		c.frame=origin*Transform3D(Basis(U,d*PI*.5),Vector3(d*11.50,0,0))
		_loggia(c,0.,0.)
		for i in 5:
			for col in [-1,1]:
				_window(c,Vector3(col*3.36,1.55+i*2.61,0),i+1,i==4)
		c.frame=origin
	c.frame=origin*Transform3D(Basis(U,PI),Vector3.ZERO)
	for d in [-1,1]:
		_loggia(c,d*5.65,5.01)
		c._anchor(Vector3(d*5.65,13.48,5.52))
	c.frame=origin
	c._box(Vector3(0,.06,8.03),Vector3(4.51,.064,3.93),LIMESTONE)
	c._anchor(Vector3(0.,14.23,6.04))
