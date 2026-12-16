extends RefCounted
## The cards and combat read the same numbers. Each row is a familiar unit
## followed by its level 1, 2 and 3 values. These are base stats before gear.
const NAMES=[
	["WEB SWING","LEG DAY","BEAST MODE"],
	["SOUND CHECK","THROW YOUR VOICE","TRIPLE TWISTER"],
	["PERSONAL SPACE","FUNK DOUBLE","LORD OF THE FLIES"],
	["CLAUDE, COVER ME","CHATGPT, HANDLE THIS","RUN IN PARALLEL"]]
const STATS=[
	[
		{"Charges":["",1,2,3],"Recharge":["s",7,6,5]},
		{"Slam radius":[" m",6.3,7.4,8.6],"Damage":["",30,36,44]},
		{"Duration":["s",8,10,12],"Speed bonus":["%",35,45,55]}
	],[
		{"Wave radius":[" m",9,10.5,12],"Damage":["",21,26,32]},
		{"Decoy life":["s",7,9,11],"Lure radius":[" m",15,20,25]},
		{"Target range":[" m",18,22,26],"Landing damage":["",38,48,58]}
	],[
		{"Cloud radius":[" m",5.2,6.5,8],"Duration":["s",5,6,7]},
		{"Cloud life":["s",8,9,10],"Target range":[" m",18,21,24]},
		{"Duration":["s",20,20,20],"Lifesteal":["%",18,22,26]}
	],[
		{"Duration":["s",3,4,5],"Damage blocked":["%",82,88,94]},
		{"Target range":[" m",16,20,24],"Damage":["",28,34,40]},
		{"Time per cast":["s",1.1,.94,.78],"Damage per cast":["",16,19,22]}
	]
]
const BRAEDEN_SWARM_NAMES=["HIVE SPEAR","CYCLONE SHIFT","LORD OF THE FLIES"]
const BRAEDEN_SWARM_STATS=[
	{"Target range":[" m",14,16,18],"Damage":["",26,32,38]},
	{"Blink range":[" m",12,15,18],"Damage":["",28,34,40]}
]

static func names_for(kind:int,swarm:=false)->Array:
	return BRAEDEN_SWARM_NAMES if kind==2 and swarm else NAMES[kind]

static func stats_for(kind:int,slot:int,swarm:=false)->Dictionary:
	return BRAEDEN_SWARM_STATS[slot] if kind==2 and swarm and slot<2 else STATS[kind][slot]

static func format_stat(row:Array,level:int)->String:
	return str(row[level])+row[0]
