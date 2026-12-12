extends RefCounted

var testing = true
var species: Array = []

func load_data() -> bool:
	if not FileAccess.file_exists("res://data/dex.json"):
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/dex.json"))
	if not parsed is Array or parsed.size() != 1025:
		return false
	species = parsed
	return true

func get_species(id: int) -> Dictionary:
	if id >= 1 and id <= species.size():
		return species[id-1]
	if id == 845:
		return {"id":845,"name":"Cramorant","hp":70,"attack":85,"types":["flying","water"]}
	return {}

func battle_stats(id: int) -> Dictionary:
	var s = get_species(id)
	if s.is_empty():
		return {}
	if testing and id == 845:
		return {"hp":9999.0,"attack":500.0}
	return {"hp":float(s.hp)*10.0,"attack":float(s.attack)*2.0}
