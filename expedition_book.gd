extends RefCounted

const PER_GENERATION = 25
const GENERATIONS = 9
const FINAL_STAGE = PER_GENERATION*GENERATIONS
const RAID = FINAL_STAGE+1
const FRUIT_COST = 5
const RAID_CHANCE = 0.10
var fruits = 0
var cleared = 0
var selected = 1
var best = {}
var clears = {}
var elapsed = 0.0
var formation = -1
const NAMES = ["Vanguard","Pincer","Crescent","Columns"]

func generation(stage: int) -> int:
	return clampi(1+floori((stage-1)/float(PER_GENERATION)),1,GENERATIONS)

func unlocked_generation() -> int:
	return generation(cleared+1)

func limit() -> int:
	return mini(cleared+1,RAID)

func stage_name(stage: int) -> String:
	if stage == RAID:
		return "Legendary Raid"
	return "Gen %d   •   Dungeon %d/%d" % [generation(stage),1+(stage-1)%PER_GENERATION,PER_GENERATION]

func legendary_boss(stage: int, roll_value: float) -> bool:
	return cleared == FINAL_STAGE and stage == RAID and roll_value < RAID_CHANCE

# Keep completed regions and remap their finales, including the raid.
func legacy_stage(old: int) -> int:
	if old<=0:
		return 0
	if old>=46:
		return RAID
	var local = 1+(old-1)%5
	return floori((old-1)/5.0)*PER_GENERATION+(PER_GENERATION if local==5 else local)

func migrate_records(records):
	var result = {}
	for key in records:
		result[str(legacy_stage(int(key)))] = records[key]
	return result

func restore(data: Dictionary):
	if int(data.get("version",0))<8:
		data = data.duplicate()
		data.wave = legacy_stage(int(data.get("wave",0)))
		if data.has("selected_wave"):
			data.selected_wave = legacy_stage(int(data.selected_wave))
		for key in ["best_times","stage_clears"]:
			if data.get(key) is Dictionary:
				data[key] = migrate_records(data[key])
	cleared = clampi(int(data.get("wave",0)),0,FINAL_STAGE)
	fruits = maxi(0,int(data.get("legendary_fruits",0)))
	selected = clampi(int(data.get("selected_wave",cleared+1)),1,limit())
	best = data.get("best_times",{}) if data.get("best_times",{}) is Dictionary else {}
	clears = data.get("stage_clears",{}) if data.get("stage_clears",{}) is Dictionary else {}

func select(delta: int):
	selected = clampi(selected+delta,1,limit())

func finish(stage: int) -> bool:
	if stage < 1 or stage > limit():
		return false
	var key = str(stage)
	var record = not best.has(key) or elapsed < float(best[key])
	if record:
		best[key] = elapsed
	clears[key] = int(clears.get(key,0))+1
	if stage == RAID:
		fruits += 1
		selected = RAID
	elif stage > cleared:
		cleared = stage
		selected = cleared+1
	else:
		selected = stage
	return record

func summary() -> String:
	var key = str(selected)
	if not best.has(key):
		return "10% legendary boss" if selected == RAID else ("New" if selected > cleared else "Cleared")
	return "%d clears   Best %.2fs" % [int(clears.get(key,1)),float(best[key])]

func roll(rng: RandomNumberGenerator):
	formation = (formation+rng.randi_range(1,3))%4 if formation >= 0 else rng.randi_range(0,3)

func spawn_point(i: int, count: int, boss_room: bool) -> Vector3:
	if boss_room and i == 0:
		return Vector3(0,0,-5.8)
	var slot = i-1 if boss_room else i
	var side = -1.0 if slot%2 == 0 else 1.0
	var row = floori(slot/2.0)
	var pos = Vector3.ZERO
	match formation:
		0:
			pos = Vector3(side*(1.35+2.45*(row%3)),0,-1.6-(row%3)*0.65-3.2*floori(row/3.0))
		1:
			pos = Vector3(side*(7.3-2.4*(row%2)),0,1.0-3.1*floori(row/2.0))
		2:
			var total = count-1 if boss_room else count
			var angle = PI*(slot+0.5)/total
			pos = Vector3(8.2*cos(angle),0,1.0-7.3*sin(angle))
		_:
			pos = Vector3(side*(2.8+3.65*(row%2)),0,-1.0-2.75*floori(row/2.0))
	if boss_room and formation == 2 and absf(pos.x) < 2.6:
		pos.z = -3.0
	return pos


# The League log is reconstructed from the campaign frontier, so old saves
# can reread any unlocked entry without marking replays as new victories.
const REGIONS = preload("res://region_atlas.gd").REGIONS
const LETTERS = [
	["The empty chair",
	"The League sends you a brass key and a challenge. Win all nine regions and take the vacant World Champion seat.",
	"Your rival Ren has the same key. Both are stamped with the initials of the champion who vanished last winter.",
	"The Kanto chief presses a seal into your map. A tiny radio inside the key crackles. Someone is calling from Johto."],
	["A voice in the bells",
	"Between the bells in Ecruteak you hear a child asking for a battle. The voice gives the old champion's call sign.",
	"Ren finds a box of letters from trainers too far from a Gym to compete. Every envelope is still sealed.",
	"With Johto won, the radio clears. The child is on a boat to Hoenn. The champion bought her ticket."],
	["The floating arena",
	"A fishing boat has a battle court painted across its deck. Every island it visits adds a name to the rail.",
	"The captain hands you a notice. The League has struck every one of those battles from its records.",
	"You win Hoenn aboard the boat. Ren signs the result as witness and sends it to the archive in Sinnoh."],
	["The ninth rule",
	"The archivist pulls out the original League charter. A page has been sewn into the spine.",
	"Rule nine gives the World Champion one vote worth all nine regions. It can change who gets to challenge the title.",
	"Sinnoh stamps your fourth seal. Ren takes the night train to Unova to find out who hid the rule."],
	["A rival on the air",
	"Ren is on every screen in Castelia. The League offers a direct title match if Ren will disown the boat battles.",
	"Midway through the broadcast Ren reads the names on the rail instead. The cameras cut out.",
	"Unova accepts your fifth seal. A package from Ren holds a cracked key and a ticket to a workshop in Kalos."],
	["Two halves",
	"The locksmith fits both keys together. Inside is a recording of the missing champion losing a match to a child.",
	"The League erased her win because the deck of a fishing boat was not a sanctioned court.",
	"Your Kalos seal powers the last few seconds. The champion asks you to bring the recording to Alola."],
	["The rematch",
	"At sunrise the missing champion is painting lines on a pier. The child from the radio is already warming up.",
	"This time the whole island watches her win. The champion kneels to pin a paper crown to her cap.",
	"Alola awards your seventh seal. The old champion stays to teach. You carry the paper crown to Galar."],
	["The open stands",
	"Ren has filled the stadium with challengers from the islands. Each holds a copy of the ninth rule.",
	"The League agrees to a vote if you can claim the title. Ren volunteers to captain the last defense in Paldea.",
	"Galar falls. A familiar voice comes over the radio. Bring your best team. I want that crown too."],
	["The last defense",
	"Ren waits at the end of Paldea's route. Twenty-five victories stand between your team and the champion's vote.",
	"The stadium goes silent as Ren plays the recording. Then one child starts tapping the rhythm of a boat engine.",
	"You defeat Ren's last defense and become Pokémon World Champion. Your first vote opens the League to every shore. The first challenge arrives on a paper boat."]
]

func seals() -> int:
	return floori(cleared/float(PER_GENERATION))

func chapter_progress(region: int) -> int:
	return clampi(cleared-(region-1)*PER_GENERATION,0,PER_GENERATION)

func milestone(stage: int) -> String:
	if stage<1 or stage>FINAL_STAGE:
		return ""
	var region = generation(stage)
	var stop = 1+(stage-1)%PER_GENERATION
	if stop==12:
		return "New letter   •   "+LETTERS[region-1][0]+"   •   Read at the gate"
	if stage==FINAL_STAGE:
		return "World Champion   •   All 9 seals won   •   Legendary Raids unlocked!"
	if stop==PER_GENERATION:
		return "%s seal won   •   %s unlocked   •   New letter at the gate" % [REGIONS[region-1],REGIONS[region]]
	return ""
