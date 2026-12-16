extends RefCounted
const CHEESE_DURATION:=1.35
const RANK = ["RARE","EPIC","LEGENDARY"]
const INK = [Color("58cfff"),Color("cd8bff"),Color("ffcf39")]
const ACTIVE = ["sky","flag","drive"]
const PETS = ["kiara","leia","shark"]
const CAPES = ["sky","flag"]
const EQUIPMENT = ["stick","sky","flag","drive","pizza","kiara","leia","shark","jersey"]
const HEALS = ["shrooms","pupperonies","joint","protein"]
const LIMITS = {"pupperonies":4,"joint":2,"protein":1,"shrooms":1}
const IDS = EQUIPMENT + HEALS
const CHAPTER = ["bid","pin","key","gavel","book","banner","ring","charter","formal"]
const CHAPTER_NAMES = ["Rush Bid","Founder's Pin","House Key","Chapter Gavel","Pledge Book",
	"Rush Pennant","Alumni Ring","Chapter Charter","Formal Invitation"]
const TITLES = ["Fogel's Stick","Superman's Cape","Homelander Cape","Charles's Harddrive",
	"Slightly Less Cheesy Pizza","Kiara","Leia","PUAH Shark","Dolphins Jersey","Shrooms",
	"Pupperonies","Joint","Protein Powder"]
const TIER = [1,2,2,2,0,1,0,0,1,2,0,1,1]
const NOTES = [
	"Extends your attacks, pet zones and powers by 30%.",
	"Fly where you look. Touch down to slam. Gives Kiara frost breath.",
	"Rise automatically and aim your eye beams. Land after the volley.",
	"Mark a rival for two cops to chase. Recharges in 120 seconds.",
	"Each hit has a 10% chance to splash cheese around their screen.",
	"Leaps in on combos. Krypto Kiara freezes rivals with the slam cape.",
	"Swipes in a square beside your attack.",
	"Lunges in a circle alongside your combo.",
	"Gain up to 30% damage as your health drops.",
	"Full HP and 5s immunity. 10% good trip, 10% bad trip.",
	"15 HP per treat. Carry up to 4.",
	"+1 HP every 0.5s for 60s, up to 100 HP. Two stack.",
	"Restores all health instantly. Carry 1."
]
const ROLLS = [["pizza","leia","shark"],["stick","kiara","jersey"],["sky","flag","drive"]]

static func ground_count(id:String)->int:
	return 2 if id=="pupperonies" else 1

static func rank(id:String)->int:
	if id in CHAPTER:return 1
	return TIER[IDS.find(id)]

static func title(id:String)->String:
	if id in CHAPTER:return CHAPTER_NAMES[CHAPTER.find(id)].to_upper()
	return TITLES[IDS.find(id)].to_upper()

static func info(id:String)->String:
	if id in CHAPTER:return "Choose one power to upgrade for this match."
	return NOTES[IDS.find(id)]

static func category(id:String)->String:
	if id in ACTIVE:return "ACTIVE"
	if id in PETS:return "PET"
	if id in CHAPTER:return "UPGRADE"
	if id in HEALS:return "HEAL"
	return "PASSIVE"

static func roll(premium:bool=false)->String:
	if randf()<.38:return CHAPTER.pick_random()
	var r:=randf()
	var tier=2 if r<.1 else 1 if r<.40 else 0
	if premium:tier=2 if r<.30 else 1
	return ROLLS[tier].pick_random()

# Shuffle once for a whole map. Even the luckiest roll has just one
# Shrooms pad. Its location varies along with the other three pickups.
static func healing_deck(count:int)->Array[String]:
	var deck:Array[String]=[]
	if count>0:deck.append("shrooms")
	for i in range(1,count):
		deck.append(["pupperonies","joint","pupperonies","protein","pupperonies","joint","pupperonies"][i%7])
	deck.shuffle()
	return deck
