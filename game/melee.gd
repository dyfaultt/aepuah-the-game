extends RefCounted
# Each shape uses meters in the horizontal plane. "reach" is always the far edge,
# not the center of an offset burst. The HUD and effects consume the same numbers.
const STRINGS=[
	[
		["IRON JAB",.36,1.88,"arc",43.,11.,"hand_l"],
		["DB CROSS",.41,2.70,"line",.71,14.,"hand_r"],
		["POWER HOOK",.46,2.21,"arc",84.,16.,"hand_l"],
		["SQUAT TOSS",.84,8.2,"line",1.12,25.,"hand_r"]
	],[
		["HIGH NOTE",.35,3.90,"line",.63,10.,"hand_l"],
		["MIC SWEEP",.43,2.67,"arc",95.,12.,"hand_r"],
		["TWO STEP",.44,3.25,"line",.86,15.,"foot_l"],
		["CURTAIN CALL",.65,3.80,"circle",3.80,23.,"foot_r"]
	],[
		["FLY SWAT",.38,1.80,"arc",69.,12.,"hand_r"],
		["FUNK CLOUD",.41,2.53,"circle",2.53,12.,"hand_l"],
		["TILT KICK",.49,2.94,"line",.80,15.,"foot_r"],
		["RAGE QUIT",.68,4.75,"circle",2.20,25.,"hand_r"]
	],[
		["INPUT",.36,4.55,"line",.58,10.,"hand_l"],
		["OUTPUT",.4,4.96,"circle",2.03,11.,"hand_r"],
		["RECOMPILE",.46,6.20,"line",.81,15.,"hand_l"],
		["DEPLOY",.63,6.55,"circle",2.92,22.,"hand_r"]
	],[
		["JAB",.42,1.84,"arc",37.,10.,"hand_l"],
		["CROSS",.46,2.10,"line",.66,12.,"hand_r"],
		["HOOK",.51,2.09,"arc",54.,14.,"hand_l"],
		["BOOT",.68,2.56,"line",.83,18.,"foot_r"]
	]
]
# Lord of the Flies replaces the four-beat sequence for the active form.
# Its footprint still goes through the ordinary guard and hit-chain rules.
const BRAEDEN_SWARM=[
	["FLY CLAW",.32,2.40,"arc",70.,13.,"hand_r"],
	["WING SWEEP",.38,3.40,"arc",105.,16.,"hand_l"],
	["BROOD RUSH",.44,4.20,"line",.90,18.,"hand_r"],
	["DEVOUR",.64,5.10,"circle",2.50,29.,"hand_r"]
]
const COST=[8.,9.,11.,15.]
const RELEASE=.46
const FLIGHT=.43

static func contains(flat_delta:Vector3,forward:Vector3,shape:String,reach:float,width:float,half_angle:float)->bool:
	var ahead=flat_delta.dot(forward)
	match shape:
		"line":
			return ahead>=0. and ahead<=reach and absf(flat_delta.cross(forward).y)<=width
		"circle":
			return flat_delta.distance_squared_to(forward*(reach-width))<=width*width
		_:
			var distance=flat_delta.length()
			return distance<=reach and (distance<=.015 or ahead>=distance*cos(half_angle))

const BODY_RADIUS:=.34
const FLOOR_DOWN:=1.65
const AIR_DOWN:=2.85
const UP:=2.1

# A fighter occupies a disc on the floor. Test the shortest distance from
# its centre to the actual footprint, including corners and arc endpoints.
static func overlaps(delta:Vector3,forward:Vector3,shape:String,reach:float,width:float,half:float,radius:=BODY_RADIUS)->bool:
	if radius<=0.:return contains(delta,forward,shape,reach,width,half)
	var ahead:=delta.dot(forward)
	var side:=absf(delta.cross(forward).y)
	match shape:
		"line":
			var outside:=Vector2(ahead-clampf(ahead,0.,reach),maxf(0.,side-width))
			return outside.length_squared()<=radius*radius
		"circle":
			return delta.distance_squared_to(forward*(reach-width))<=pow(width+radius,2.)
		_:
			var dist:=delta.length()
			if dist>reach+radius:return false
			if ahead>=dist*cos(half):return true
			var edge:=Vector2(cos(half),sin(half))
			var point:=Vector2(ahead,side)
			return point.distance_squared_to(edge*clampf(point.dot(edge),0.,reach))<=radius*radius

const TOSS_ARC:=.38
const TOSS_CENTER:=1.1
static func toss_end(y:float)->float:return 1.04+minf(y,.28)

# One reusable definition per fighter, plus one for the player's next beat.
class Footprint:
	var reach:float
	var shape:String
	var width:float
	var half:float
	func configure(step:Array,boost:float):
		reach=step[2]*boost
		shape=step[3]
		half=deg_to_rad(step[4]) if shape=="arc" else PI if shape=="circle" else 0.
		width=step[4]*boost if shape!="arc" else 0.

# Sampling right below the footprint keeps the decal on a car or roof.
static func floor_at(actor,at:Vector3)->float:
	if at.y<=.18:return 0.
	var hit=actor.arena.ray(at+Vector3.UP*.21,Vector3(at.x,-.1,at.z))
	return maxf(0.,hit.position.y) if hit else 0.
