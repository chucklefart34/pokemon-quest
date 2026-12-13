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
