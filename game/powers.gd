extends RefCounted
## The cards and combat read the same numbers. Each row is a familiar unit
## followed by its level 1, 2 and 3 values. These are base stats before gear.
const NAMES=[
	["WEB SWING","LEG DAY","BEAST MODE"],
	["SOUND CHECK","THROW YOUR VOICE","TRIPLE TWISTER"],
	["PERSONAL SPACE","REVIEW BOMB","LORD OF THE FLIES"],
	["CUT & PASTE","QUICK HACKS","NIGHT SHIFT"]]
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
		{"Damage":["",18,24,30],"Stun":["s",.34,.55,.8]},
		{"Duration":["s",8,10,12],"Damage per tick":["",6,8,10]}
	],[
		{"Distance":[" m",14,17,20],"Burst damage":["",8,10,12]},
		{"Siphon":[" HP",12,15,18],"Corrupt":["/s",6,7,8],"Crash":[" HP",24,28,32]},
		{"Turret interval":["s",1,.9,.8],"Turret damage":["",4,5,6]}
	]
]

static func format_stat(row:Array,level:int)->String:
	return str(row[level])+row[0]
