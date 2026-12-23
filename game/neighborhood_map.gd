extends TextureRect
## One north-up map of the Orange arena, reused for the radar and full view.
## Bake the road and collision geometry just once per layout. A single moving
## window on the texture clips the map and shades the fine storm as it moves.
const MAP_SIZE := 896
const MINI := Rect2(1248,22,166,166)
const FULL := Rect2(220,81,648,648)
const LAN_FULL := Rect2(396,81,648,648)
const SHADER := """
shader_type canvas_item;
render_mode unshaded;
uniform vec2 center;
uniform float span;
uniform float limit;
uniform vec3 safe;
uniform bool expanded;
uniform float map_width;

void fragment(){
	vec2 p = UV - 0.5;
	vec2 world = center + p*span;
	vec2 coords = world/(2.0*limit) + 0.5;
	vec3 land = texture(TEXTURE,coords).rgb;
	vec3 ink = vec3(.063,.078,.173);
	vec3 paper = vec3(1.,.98,.914);
	float edge = (0.5 - length(p))*map_width;
	float d = (distance(world,safe.xy)-safe.z)*map_width/span;
	land = mix(land,vec3(1.,.055,.235),.57*smoothstep(-.5,.5,d));
	land = mix(paper,land,smoothstep(.5,1.65,abs(d)));
	if (max(abs(world.x),abs(world.y)) > limit) {
		land = vec3(.136,.163,.273);
	}
	float alpha = 1.;
	if (!expanded) {
		land = mix(paper,land,smoothstep(5.,6.,edge));
		land = mix(ink,land,smoothstep(2.,3.,edge));
		alpha = smoothstep(0.,1.,edge);
	}
	COLOR = vec4(land,alpha);
}
"""

var _layout_id: int
var _pixels: float
var _base: ImageTexture
var _surface := ShaderMaterial.new()
var _focus: Vector2
var _scale: float
var origin: Vector2

func _init():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_behind_parent = true
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_surface.shader = Shader.new()
	_surface.shader.code = SHADER
	material = _surface
	hide()

func sync(state: Dictionary):
	visible = state.get("mode","") in ["game","upgrade"]
	if not visible: return
	var expanded: bool = state.get("big_map",false)
	var frame := (LAN_FULL if state.has("lan") else FULL) if expanded else MINI
	var limit := float(state.limit)
	if _base == null or _layout_id != state.layout_id:
		_bake(state,limit)
		_layout_id = state.layout_id
	if size != frame.size or position != frame.position:
		position = frame.position
		size = frame.size
		origin = frame.get_center()
		_surface.set_shader_parameter("expanded",expanded)
		_surface.set_shader_parameter("map_width",size.x)
	_focus = Vector2.ZERO if expanded else state.pos
	var span := limit*2.10 if expanded else 100.
	_scale = size.x/span
	_surface.set_shader_parameter("span",span)
	_surface.set_shader_parameter("center",_focus)
	_surface.set_shader_parameter("safe",Vector3(state.zone.x,state.zone.y,state.radius))

func project(at: Vector2) -> Vector2:
	return origin + (at-_focus)*_scale

func _rect(area: Rect2) -> Rect2i:
	return Rect2i((area.position*_pixels+Vector2.ONE*(MAP_SIZE*.5)).round(),(area.size*_pixels).round())

func _disc(img: Image,at: Vector2,radius: float,tint: Color):
	var center := Vector2i((at*_pixels+Vector2.ONE*(MAP_SIZE*.5)).round())
	var r := roundi(radius*_pixels)
	for y in range(-r,r+1):
		var dx := roundi(sqrt(r*r-y*y))
		img.fill_rect(Rect2i(center.x-dx,center.y+y,2*dx+1,1),tint)

func _bake(state: Dictionary,limit: float):
	_pixels = MAP_SIZE/(2.*limit)
	_surface.set_shader_parameter("limit",limit)
	var img := Image.create(MAP_SIZE,MAP_SIZE,false,Image.FORMAT_RGBA8)
	img.fill(Color("84bf65"))
	for walk: Rect2 in state.walks:
		img.fill_rect(_rect(walk),Color("ffdda0"))
	# Draw all sidewalks first so the asphalt runs continuously at junctions.
	for street: Rect2 in state.roads:
		img.fill_rect(_rect(street.grow(2.2)),Color("fae6c3"))
	for street: Rect2 in state.roads:
		img.fill_rect(_rect(street),Color("505877"))
		# Avenues are laid down before cross streets, which erase the paint at junctions.
		if street.size.x>limit*1.9 and absf(street.get_center().y)<limit*.9:
			for x in range(ceili(street.position.x)+12,floori(street.end.x)-9,5):
				img.fill_rect(_rect(Rect2(x,street.get_center().y-.25,2.5,.5)),Color("ebcc78"))
	# The outdoor destinations are largely flat surfaces, with no building
	# footprint for the collision pass below to pick up.
	img.fill_rect(_rect(Rect2(-76.5,158.5,55,21)),Color("706b7c"))
	img.fill_rect(_rect(Rect2(17.,157.,57.,23.)),Color("f5cf96"))
	img.fill_rect(_rect(Rect2(29.,161.,33.,15.)),Color("2daeca"))
	for lane in 5:
		img.fill_rect(_rect(Rect2(29.,163.7+lane*2.4,33.,.43)),Color("9ce5f8"))
	for court in [Rect2(162.2,-48.,17.,32.),Rect2(162.2,-14.38,17.,16.6)]:
		img.fill_rect(_rect(court),Color("416e94"))
		img.fill_rect(_rect(court.grow(-.8)),Color("43a5a7"))
		img.fill_rect(_rect(Rect2(court.position.x,court.get_center().y-.25,17.,.5)),Color("fdf2d0"))
	var circle:=Vector2.ZERO
	_disc(img,circle,19.4,Color("505877"))
	_disc(img,circle,14.1,Color("f8dcb1"))
	_disc(img,circle,13.4,Color("569657"))
	for side in [Vector2(2,14), Vector2(14,2)]:
		img.fill_rect(_rect(Rect2(circle-side,side*2.)),Color("f8dcb1"))
	img.fill_rect(_rect(Rect2(-84,-180,64,23)),Color("3e9259"))
	for i in 11:
		img.fill_rect(_rect(Rect2(-82+6*i,-178,.5,18)),Color("c2dcb7"))
	var plaza: Vector2 = state.piazza
	img.fill_rect(_rect(Rect2(plaza-Vector2.ONE*15.75,Vector2.ONE*31.5)),Color("f5c586"))
	_disc(img,plaza,13.,Color("d78259"))
	_disc(img,plaza,12.,Color("ffdda0"))
	for footprint: Rect2 in state.obstacles:
		if footprint.get_area()<1.5:
			# Compact square colliders are the palms and street trees.
			if footprint.size.x>=.45 and is_equal_approx(footprint.size.x,footprint.size.y):
				_disc(img,footprint.get_center(),2.1,Color("23704a"))
				_disc(img,footprint.get_center()-Vector2.ONE*.5,1.5,Color("54a44c"))
			continue
		var box := _rect(footprint)
		img.fill_rect(box,Color("883f4b"))
		if mini(box.size.x,box.size.y)>6:
			img.fill_rect(box.grow(-2),Color("df795e"))
	_disc(img,circle,3.7,Color("fffae9"))
	_disc(img,circle,2.6,Color("4bbadd"))
	_disc(img,plaza,5.6,Color("fffae9"))
	_disc(img,plaza,4.7,Color("4bbadd"))
	if _base == null:
		_base = ImageTexture.create_from_image(img)
		texture = _base
	else:
		_base.update(img)
