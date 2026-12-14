extends RefCounted

enum { CLASSIC, SHINY, NUZLOCKE, SPECIES, LITTLE }
const TIERS = ["Easy","Normal","Hard"]
const MODES = ["Classic","Shiny Only","Nuzlocke","Species Clause","Little Cup"]
const DETAILS = [
	"Recruit freely through battle and cooking.",
	"Only shiny recruits join. Regular starters stay. Odds are unchanged and unsuccessful dishes still cost ingredients.",
	"One recruit per ten campaign stages across battles and cooking. Fainted partners retire forever. Lose everyone and the run ends.",
	"Register each species once. No repeat recruits or evolving into a species you already registered.",
	"Only first-stage Pokémon that can evolve may join. Evolution is disabled."
]
const FIGHT = [
	"Original battles. Free recovery between expeditions.",
	"Enemy HP +15%, damage +20%. Heal with matching fruit only.",
	"Enemy HP +40%, damage +55%. Heal with matching fruit only."
]
const FRUITS = [
	["normal","fairy","psychic","flying"],
	["fire","fighting","dragon","dark"],
	["electric","rock","ground","steel"],
	["water","ice","ghost"],
	["grass","bug","poison"]
]
var tier = 0
var mode = CLASSIC
var last_block = -1

static func path(slot: int) -> String:
	assert(slot in [1,2,3])
	return "user://coast_progress.json" if slot==1 else "user://coast_slot_%d.json" % slot

func restore(data):
	tier = clampi(int(data.get("tier",0)),0,TIERS.size()-1)
	mode = clampi(int(data.get("mode",0)),0,MODES.size()-1)
	last_block = int(data.get("last_block",-1))

func snapshot():
	return {"tier":tier,"mode":mode,"last_block":last_block}

func block(cleared: int) -> int:
	return floori(mini(cleared,224)/10.0)

func available(cleared: int) -> bool:
	return mode!=NUZLOCKE or last_block<block(cleared)

func claim(cleared: int):
	if mode==NUZLOCKE:
		last_block = block(cleared)

func hp_scale():
	return [1.0,1.15,1.4][tier]

func damage_scale():
	return [1.0,1.2,1.55][tier]

func eligible(id,rare,game):
	if not available(game.book.cleared):
		return false
	match mode:
		SHINY: return rare
		SPECIES: return not game.roster.has(id)
		LITTLE: return game.dex.depth(id)==0 and not game.dex.children.get(id,[]).is_empty()
	return true

func flavors(types):
	var result = []
	for kind in types:
		for i in range(FRUITS.size()):
			if str(kind).to_lower() in FRUITS[i] and not result.has(i):
				result.append(i)
	return result
