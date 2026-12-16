extends Node3D
## The lift carries the whole cabin. Everything is built in seat space, facing +Z.
## Each rigid assembly is a single indexed mesh, including the lettering.
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("11122f")
const EDGE:=Color("17335c")
const BLUE:=Color("085386")
const TEAL:=Color("009eb0")
const MINT:=Color("60f7d8")
const SUN:=Color("ffbf25")
const LEMON:=Color("fff06a")
const RUST:=Color("c04826")
const PAPER:=Color("fff7d9")
const SHADE:=Color("8fb9ca")
const HINGE:=Vector3(-.64,0,.78)
const HOOK:=Vector3(0,1.472,.849)
const FRONT:=Basis(X,PI*.5)
var door:=Node3D.new()
var _front:=Node3D.new()
var _placard:=Node3D.new()
var _sheet:=Node3D.new()
var _st:=SurfaceTool.new()
var _paint:=ShaderMaterial.new()
var _box:=BoxMesh.new().get_mesh_arrays()
var _round:Array

func _ready():
	add_child(_front)
	_front.add_child(door)
	door.add_child(_placard)
	add_child(_sheet)
	door.position=HINGE
	_placard.position=HOOK-HINGE
	_sheet.position=Vector3(-.585,1.02,.391)
	var drum:=CylinderMesh.new()
	drum.radial_segments=16
	drum.rings=0
	drum.height=1.
	_round=drum.get_mesh_arrays()
	# A small amount of self-light preserves the ink, enamel and safety
	# colors as the platform passes from the dark shaft into the sunshine.
	_paint.shader=Shader.new()
	_paint.shader.code="""shader_type spatial;
		void fragment(){
			vec3 ink=COLOR.rgb;
			ALBEDO=ink*.63;
			EMISSION=ink*(.34+.44*COLOR.a);
			ROUGHNESS=.68;
			SPECULAR=.14;
		}"""
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_shell()
	_roof()
	_inside()
	_bake(self)
	_paper()
	_bake(_sheet,_sheet.position)
	_jambs()
	_bake(_front)
	_panel()
	_bake(door,HINGE)
	_sign()
	_bake(_placard,HOOK)
	_st=null
	_round.clear()
	_box.clear()
	pose(0.,false,0.,0.)

func pose(open:float,cutaway:bool,pressure:float,t:float):
	_front.visible=not cutaway
	door.rotation.y=-2.04*open
	# Loose hardware reacts to the rumble independently of the cabin.
	_placard.rotation.z=-.065+pressure*(.083*sin(22.*t)+.034*sin(37.*t))
	_sheet.rotation.x=-.1-pressure*(.42+.36*sin(24.*t))

func _bake(parent:Node3D,origin:=Vector3.ZERO):
	_st.set_material(_paint)
	_st.index()
	var part:=MeshInstance3D.new()
	part.mesh=_st.commit()
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.position=-origin
	parent.add_child(part)
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)

func _stamp(form:Array,p:Vector3,s:Vector3,c:Color,b:=Basis.IDENTITY,glow:=0.):
	var pts:PackedVector3Array=form[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=form[Mesh.ARRAY_NORMAL]
	_st.set_color(Color(c.srgb_to_linear(),glow))
	for i in form[Mesh.ARRAY_INDEX]:
		_st.set_normal((b*(normals[i]/s)).normalized())
		_st.add_vertex(p+b*(s*pts[i]))

func _bar(p:Vector3,s:Vector3,c:Color,b:=Basis.IDENTITY):
	_stamp(_box,p,s,c,b)

func _disc(p:Vector3,d:float,h:float,c:Color,b:=FRONT):
	_stamp(_round,p,Vector3(d,h,d),c,b)

func _stud(p:Vector3,r:=.024):
	_disc(p,2.35*r,.012,INK)
	_disc(p+Z*.009,1.75*r,.015,SUN)
	_disc(p+Y*.005+Z*.018,.83*r,.004,LEMON)

# Extrude a counterclockwise silhouette, with a separate dark cut edge.
func _badge(p:Vector3,points:PackedVector2Array,depth:float,c:Color,edge:Color,glow:=0.):
	var offset:=Z*depth
	_st.set_color(Color(c.srgb_to_linear(),glow))
	_st.set_normal(Z)
	var tris:=Geometry2D.triangulate_polygon(points)
	for i in range(tris.size()-1,-1,-1):
		var xy:=points[tris[i]]
		_st.add_vertex(p+Vector3(xy.x,xy.y,0.))
	_st.set_color(Color(edge.srgb_to_linear(),0.))
	for i in points.size():
		var a:=p+Vector3(points[i-1].x,points[i-1].y,0.)
		var b:=p+Vector3(points[i].x,points[i].y,0.)
		_st.set_normal((b-a).cross(Z).normalized())
		for v in [a,b,b-offset,a,b-offset,a-offset]:_st.add_vertex(v)

func _plate(p:Vector3,w:float,h:float,r:float,d:float,c:Color,edge:=INK):
	var a:=w*.5
	var b:=h*.5
	_badge(p,PackedVector2Array([Vector2(a-r,b),Vector2(r-a,b),Vector2(-a,b-r),Vector2(-a,r-b),
		Vector2(r-a,-b),Vector2(a-r,-b),Vector2(a,r-b),Vector2(a,b-r)]),d,c,edge)

func _shell():
	_bar(Y*.016,Vector3(1.72,.05,1.55),INK)
	_bar(Y*.032,Vector3(1.64,.042,1.48),BLUE)
	for j in 9:
		_bar(Vector3(0,.054,.59-.148*j),Vector3(1.49,.01,.137),EDGE if j%2 else Color("24446b"))
	# A continuous dark frame divides the door, side ribs and interior.
	_bar(Vector3(0,1.16,-.723),Vector3(1.6,2.28,.088),INK)
	for j in 7:
		var x:=(j-3)*.21
		_bar(Vector3(x,1.17,-.677),Vector3(.204,2.27,.03),Color("167488") if j%2 else Color("166581"))
		_bar(Vector3(x,1.17,-.769),Vector3(.202,2.25,.028),TEAL if j%2 else BLUE)
	for side in [-1.,1.]:
		var wall:Vector3=X*.772*side
		_bar(wall+Y*1.16,Vector3(.095,2.28,1.46),INK)
		_bar(wall+Y*1.21-X*.047*side,Vector3(.02,2.11,1.36),Color("147d91"))
		_bar(wall+Y*.42-X*.061*side,Vector3(.02,.74,1.36),BLUE)
		_bar(wall+Y*.79-X*.07*side,Vector3(.028,.051,1.37),EDGE)
		for j in 3:
			_bar(wall+Y*(1.78+.11*j)-X*.057*side,Vector3(.027,.063,.898),EDGE)
		for j in 5:
			var z:=(j-2)*.245
			_bar(Vector3(side*.82,1.16,z),Vector3(.036,2.22,.233),Color("00899e") if j%2 else TEAL)
			_bar(Vector3(side*.84,1.06,z-.071),Vector3(.029,1.68,.051),Color("26cbc3"))
			_bar(Vector3(side*.856,1.08,z-.085),Vector3(.007,1.64,.013),MINT)
		# Louvered upper vents on both sides.
		_bar(Vector3(side*.853,1.88,0),Vector3(.04,.402,.936),INK)
		for j in 3:
			_bar(Vector3(side*.873,1.792+j*.11,0),Vector3(.058,.058,.849),TEAL,Basis(Z,.25*side))
		for end in [-1.,1.]:
			var post:=Vector3(.756*side,1.15,.686*end)
			_bar(post,Vector3(.212,2.27,.193),INK)
			_bar(post,Vector3(.188,2.25,.211),BLUE)
			_bar(post+X*.094*side,Vector3(.026,2.21,.142),Color("15b6bc"))
			_bar(post+Z*.109*end,Vector3(.133,2.21,.018),TEAL)
			_bar(post+Vector3(.049*side,0,.121*end),Vector3(.022,2.21,.009),MINT)
			for h in [.155,2.15]:
				var pos:=Vector3(post.x,h,post.z)
				_bar(pos,Vector3(.24,.167,.248),INK)
				_bar(pos+Y*.027,Vector3(.25,.069,.254),SUN)
				_bar(pos+Y*.056,Vector3(.254,.021,.258),LEMON)
			if end>0:
				for h in [.12,.602,1.54,2.11]:_stud(Vector3(post.x,h,.82),.029)

func _roof():
	# Asymmetric ridge. Each eave has a yellow underside and inked fascia.
	_bar(Y*2.27,Vector3(1.73,.131,1.57),INK)
	_bar(Y*2.252,Vector3(1.756,.044,1.602),Color("007183"))
	_badge(Vector3(0,2.31,.791),PackedVector2Array([Vector2(-.87,0),Vector2(.87,0),Vector2(-.18,.224)]),1.55,BLUE,EDGE)
	var ridge:=Vector3(-.18,2.554,0.)
	for side in [-1.,1.]:
		var edge:=Vector3(.949*side,2.332,0.)
		var down:=ridge.direction_to(edge)
		var roof:=Basis(Z,atan2(down.y*side,down.x*side))
		var middle:=(edge+ridge)*.5
		var length:=edge.distance_to(ridge)+.031
		_bar(middle,Vector3(length,.152,1.792),INK,roof)
		_bar(middle+roof.y*.003,Vector3(length-.023,.094,1.813),RUST,roof)
		_bar(middle+roof.y*.025,Vector3(length-.027,.061,1.827),SUN,roof)
		_bar(middle+roof.y*.046,Vector3(length-.03,.014,1.839),LEMON,roof)
		for i in 6:
			var at:=middle+roof.y*.078+Z*(.708-i*.283)
			_bar(at,Vector3(length-.014,.038,.267),Color("214b73") if i%2 else BLUE,roof)
			_bar(at+Z*.122+roof.y*.006,Vector3(length-.011,.053,.018),TEAL,roof)
	_bar(ridge+Y*.054,Vector3(.16,.081,1.808),INK)
	_bar(ridge+Y*.066,Vector3(.101,.076,1.826),TEAL)

func _inside():
	# Porcelain pedestal, dark water well and oval seat. Hips rest at y=.60.
	var base:=Vector3(0,0,-.18)
	for row in [[.073,.503,.057,SHADE],[.20,.409,.24,PAPER],[.323,.53,.084,SHADE],
		[.376,.632,.105,PAPER],[.439,.67,.038,INK],[.47,.682,.052,PAPER],[.499,.475,.011,EDGE]]:
		_stamp(_round,base+Y*row[0],Vector3(row[1],row[2],row[1]*1.085),row[3])
	_bar(Vector3(0,.552,-.564),Vector3(.706,.702,.162),INK)
	_bar(Vector3(0,.563,-.543),Vector3(.679,.656,.162),SHADE)
	_bar(Vector3(0,.88,-.544),Vector3(.706,.064,.211),PAPER)
	_bar(Vector3(-.256,.784,-.441),Vector3(.128,.051,.043),SUN,Basis(Z,-.18))
	# Spare rolls at the back and a loose sheet on the near side.
	for i in 2:
		var spare:=Vector3(-.558+.033*i,.171+.223*i,-.36)
		_disc(spare-Y*.086,.255,.041,SHADE,Basis.IDENTITY)
		_disc(spare+Y*.009,.253,.198,PAPER,Basis.IDENTITY)
		_disc(spare+Y*.11,.095,.005,EDGE,Basis.IDENTITY)
	var roll:=_sheet.position-Z*.105
	_bar(roll-X*.099,Vector3(.072,.182,.197),EDGE)
	var axis:=Basis(Z,PI*.5)
	_disc(roll,.231,.22,PAPER,axis)
	_disc(roll+X*.11,.121,.01,RUST,axis)
	_disc(roll+X*.116,.078,.011,INK,axis)
	# A warm strip light in the ceiling and a safety rail behind the sitter.
	_bar(Vector3(0,2.207,-.23),Vector3(.88,.076,.181),EDGE)
	_stamp(_box,Vector3(0,2.161,-.23),Vector3(.807,.04,.14),PAPER,Basis.IDENTITY,1.)
	_bar(Vector3(0,1.9,-.643),Vector3(1.391,.061,.053),SUN)
	for x in [-.634,.634]:
		_bar(Vector3(x,1.9,-.625),Vector3(.078,.107,.068),EDGE)
		_stud(Vector3(x,1.9,-.585))

func _paper():
	var p:=_sheet.position
	for i in 5:
		var b:=Basis(X,.34*sin(i*1.71)-.13)
		var edge:=p-b.y*.074
		_bar((p+edge)*.5,Vector3(.208,.077,.007),PAPER,b)
		if i==2:
			for j in 6:
				_bar(edge+X*(.032*j-.08)+b.z*.005,Vector3(.018,.007,.002),SHADE,b)
		p=edge
	for j in 4:_bar(p+X*(.051*j-.077),Vector3(.052,.033+.025*sin(3.65*j),.007),PAPER)

func _jambs():
	for side in [-1.,1.]:
		var p:=Vector3(.643*side,1.13,.742)
		_bar(p,Vector3(.061,2.191,.093),INK)
		_bar(p+Z*.048,Vector3(.032,2.14,.027),SUN)
	_bar(Vector3(0,2.197,.744),Vector3(1.31,.033,.097),INK)

func _panel():
	_bar(Vector3(0,1.127,.735),Vector3(1.234,2.098,.079),INK)
	for i in 5:
		var x:=(i-2)*.238
		var c:Color=[Color("0092a9"),TEAL,Color("21bfbb"),Color("04adba"),TEAL][i]
		_bar(Vector3(x,1.122,.77),Vector3(.23,2.036,.043),c)
		_bar(Vector3(x-.101,1.124,.792),Vector3(.016,2.001,.008),MINT)
		_bar(Vector3(x+.102,1.122,.792),Vector3(.021,2.016,.007),Color("077991"))
		_bar(Vector3(x,1.122,.695),Vector3(.229,2.036,.018),Color("167583"))
	# The player sees the inside face on the way in and the way out.
	var warning:=Vector3(.055,1.633,.674)
	_bar(warning,Vector3(.426,.426,.031),INK,Basis(Z,PI*.25))
	_bar(warning-Z*.02,Vector3(.374,.374,.014),SUN,Basis(Z,PI*.25))
	_bar(warning+Vector3(0,.047,-.031),Vector3(.063,.165,.012),INK)
	_disc(warning+Vector3(0,-.106,-.031),.073,.013,INK)
	_bar(Vector3(.453,.777,.667),Vector3(.139,.271,.056),INK)
	_bar(Vector3(.397,.777,.633),Vector3(.203,.064,.072),SUN)
	_bar(Vector3(-.045,.388,.682),Vector3(.811,.328,.032),INK)
	for j in 3:
		_bar(Vector3(-.045,.31+j*.096,.662),Vector3(.723,.041,.03),BLUE)
	# Hinges and brass latch.
	for h in [.528,1.79]:
		_plate(Vector3(-.494,h,.818),.247,.095,.032,.019,INK)
		_plate(Vector3(-.506,h+.012,.827),.198,.05,.018,.012,SUN)
		_disc(Vector3(-.633,h,.81),.081,.21,INK,Basis.IDENTITY)
		_disc(Vector3(-.633,h,.81),.088,.137,SUN,Basis.IDENTITY)
		_stud(Vector3(-.426,h,.834),.02)
	_plate(Vector3(.46,.736,.827),.149,.297,.033,.036,INK)
	_plate(Vector3(.46,.74,.838),.112,.249,.026,.019,EDGE)
	_disc(Vector3(.46,.777,.867),.108,.068,RUST)
	_plate(Vector3(.36,.78,.918),.294,.089,.03,.055,INK)
	_plate(Vector3(.355,.792,.926),.259,.056,.019,.016,SUN)
	_disc(Vector3(.46,.683,.84),.049,.018,LEMON)
	_plate(Vector3(-.045,.388,.806),.81,.322,.047,.029,INK)
	for i in 3:
		_bar(Vector3(-.045,.31+i*.096,.823),Vector3(.723,.045,.045),TEAL,Basis(X,.25))
	_bar(Vector3(0,.146,.81),Vector3(1.191,.088,.033),BLUE)
	_bar(Vector3(0,.18,.83),Vector3(1.181,.019,.012),MINT)
	_moon()
	_stud(HOOK,.033)

func _moon():
	# A sleepy illustrated crescent and starbursts, cut as solid enamel.
	var at:=Vector3(-.014,1.817,.82)
	var moon:=PackedVector2Array()
	for i in 25:
		var a:=lerpf(.923,TAU-.923,i/24.)
		moon.append(Vector2(cos(a),sin(a)))
	for i in range(1,16):
		var a:=(i/16.-.5)*PI
		moon.append(Vector2(.603-.551*cos(a),.797*sin(a)))
	_badge(at,Transform2D.IDENTITY.scaled(Vector2.ONE*.303)*moon,.031,INK,INK)
	_badge(at+Z*.013,Transform2D.IDENTITY.scaled(Vector2.ONE*.275)*moon,.014,SUN,RUST,.38)
	_badge(at+Y*.013+Z*.019,Transform2D.IDENTITY.scaled(Vector2.ONE*.255)*moon,.01,LEMON,SUN,.47)
	# Wink and lopsided toothy grin.
	var eye:=at+Vector3(-.101,.037,.05)
	for k in [-1.,1.]:
		_bar(eye+Vector3(.027*k,0,0),Vector3(.071,.026,.012),INK,Basis(Z,-k*.48))
	_disc(eye+Vector3(-.072,-.04,0),.038,.011,Color("ff7046"))
	var grin:=at+Vector3(-.087,-.073,.052)
	_badge(grin,PackedVector2Array([Vector2(-.076,.017),Vector2(-.041,-.04),Vector2(.014,-.047),Vector2(.046,-.012),Vector2(.053,.043),Vector2(.016,.018)]),.019,INK,INK)
	_bar(grin+Vector3(-.001,.002,.006),Vector3(.071,.018,.011),PAPER,Basis(Z,.08))
	for star in [Vector3(.202,.035,.109),Vector3(.333,.161,.05),Vector3(.297,-.155,.043)]:
		var pts:=PackedVector2Array()
		for k in 8:
			var a:=k*PI*.25
			pts.append(Vector2(.77*cos(a),sin(a))*star.z*(1. if k%2==0 else .34))
		var center:=at+Vector3(star.x,star.y,0)
		_badge(center,Transform2D.IDENTITY.scaled(Vector2.ONE*1.32)*pts,.03,INK,EDGE)
		_badge(center+Z*.013,pts,.014,PAPER,SUN,.65)

func _sign():
	var p:=HOOK-Y*.349
	for side in [-1.,1.]:
		_bar(HOOK+Vector3(.196*side,-.101,-.032),Vector3(.025,.445,.015),INK,Basis(Z,side*1.12))
	_plate(p,1.1,.391,.06,.043,INK)
	_plate(p+Z*.009,1.049,.342,.051,.013,PAPER)
	_plate(p+Z*.017,1.005,.302,.039,.01,Color("ed1641"),RUST)
	for side in [-1.,1.]:_stud(p+Vector3(.46*side,0,.026),.022)
	var text:=TextMesh.new()
	text.font=preload("res://art/Anton.ttf")
	text.font_size=64
	text.pixel_size=.01
	text.text="OCCUPIED"
	text.depth=.012
	text.curve_step=3.
	var bounds:=text.get_aabb()
	var size:=Vector3(.825/bounds.size.x,.206/bounds.size.y,1.)
	var at:=p+Z*.026-bounds.get_center()*size
	var glyphs:=text.get_mesh_arrays()
	_stamp(glyphs,at-Y*.013,size,Color("8e1539"))
	_stamp(glyphs,at+Z*.007,size,PAPER,Basis.IDENTITY,.9)
