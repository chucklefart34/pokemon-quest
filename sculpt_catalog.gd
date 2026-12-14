extends RefCounted

# Each record contains [regular, shiny, accent, shiny accent] and an ordered
# list of box, strut (@) and eye (*) commands. Coordinates are tenths of a unit.
const SETS = ["johto_revised","hoenn_revised","sinnoh_revised","unova_a","unova_b","unova_c","unova_final","later_revised"]
var catalog = {}

func _init():
	for batch in SETS:
		var path = "res://data/"+batch+".json"
		var entries = JSON.parse_string(FileAccess.get_file_as_string(path))
		if entries is Dictionary:
			for key in entries:
				catalog[int(key)] = entries[key]

func build(game,root,id,shiny):
	var entry = catalog[id]
	var colors = {"A":Color(entry[0][1 if shiny else 0]),"B":Color(entry[0][3 if shiny else 2])}
	var dots = []
	var solids = []
	for row in entry[1]:
		if row[0]=="*":
			dots.append(row)
			continue
		var rod = row[0]=="@"
		var key = row[1] if rod else row[0]
		var tint = colors[key] if colors.has(key) else Color(key)
		var part
		if rod:
			var start = Vector3(row[2],row[3],row[4])*0.1
			var end = Vector3(row[5],row[6],row[7])*0.1
			var size = row[8]*0.1
			part = game.cube(root,(start+end)*0.5,Vector3(size,start.distance_to(end)+size*0.35,size),tint)
			part.quaternion = Quaternion(Vector3.UP,start.direction_to(end))
		else:
			part = game.cube(root,Vector3(row[1],row[2],row[3])*0.1,Vector3(row[4],row[5],row[6])*0.1,tint)
			part.rotation_degrees = Vector3(row[8] if row.size()>8 else 0,row[9] if row.size()>9 else 0,row[7] if row.size()>7 else 0)
		solids.append(part)
	# Set the dot just outside its face, including overlaid masks and brows.
	for dot in dots:
		var at = Vector3(dot[1],dot[2],dot[3])*0.1
		for part in solids:
			var inv = part.transform.affine_inverse()
			var hit = part.get_aabb().intersects_segment(inv*(at+Vector3.FORWARD*5),inv*at)
			if hit!=null:
				at.z = minf(at.z,(part.transform*hit).z-0.013)
		game.dot_eye(root,at,dot[4]*0.1)
	root.set_meta("revised_sculpt",true)
