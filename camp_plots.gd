extends Node3D

const NAMES = ["Berry garden","Training yard","Windmill"]
const PLOTS = [Vector3(-13,0,-8),Vector3(-10,0,-8),Vector3(10,0,-8),Vector3(13,0,-8),Vector3(-12.5,0,7.5),Vector3(12.5,0,7.5)]
var records: Dictionary = {}
var selected = 0
var plot = 0
var turns = 0
var editing = false
var host_game
var preview: Node3D

func level(kind: int) -> int:
	return int(records.get(str(kind),{}).get("level",0))

func occupied(slot: int) -> bool:
	for key in records:
		if int(key) != selected and int(records[key].plot) == slot:
			return true
	return false

func restore(data):
	records.clear()
	if data is Dictionary:
		for i in range(NAMES.size()):
			var saved = data.get(str(i),{})
			if not saved is Dictionary:
				continue
			var slot = int(saved.get("plot",-1))
			selected = i
			if slot >= 0 and slot < PLOTS.size() and not occupied(slot):
				records[str(i)] = {"plot":slot,"turns":posmod(int(saved.get("turns",0)),4),"level":clampi(int(saved.get("level",1)),1,2)}
	editing = false
	redraw()

func choose(kind: int):
	selected = kind
	var current = records.get(str(kind),{})
	plot = int(current.get("plot",0))
	turns = int(current.get("turns",0))
	while occupied(plot):
		plot = (plot+1)%PLOTS.size()
	redraw()

func price(upgrade: bool) -> int:
	if level(selected) == 0:
		return 12
	return 24 if upgrade else 0

func commit(upgrade: bool) -> String:
	if not editing or host_game.active:
		return "Build at camp."
	if occupied(plot):
		return "Plot occupied."
	var rank = level(selected)
	if upgrade and rank != 1:
		return "Build first." if rank == 0 else "Already at max level."
	var cost = price(upgrade)
	if host_game.food < cost:
		return "Need %d more food." % (cost-host_game.food)
	host_game.food -= cost
	records[str(selected)] = {"plot":plot,"turns":turns,"level":2 if upgrade else maxi(rank,1)}
	editing = false
	redraw()
	host_game.save_game()
	return "%s • Lv.%d   %s" % [NAMES[selected],level(selected),benefit(level(selected))]

func benefit(rank: int) -> String:
	return ["+%d food per clear" % (3*rank),"+%d XP per clear" % (15*rank),"Dodge cooldown −%.1fs" % (0.1*rank)][selected]

func prompt(place_key="Enter",upgrade_key="U") -> String:
	var rank = level(selected)
	var action = place_key+" build • 12 food" if rank == 0 else place_key+" move • free"
	if rank == 1:
		action += "   "+upgrade_key+" upgrade • 24 food"
	if occupied(plot):
		action = "Plot occupied"
	return "%s  Lv.%d   %s   |   %s" % [NAMES[selected],rank,benefit(mini(2,rank+1)),action]

func redraw():
	for child in get_children():
		child.hide()
		child.queue_free()
	for key in records:
		var entry = records[key]
		if not editing or int(key) != selected:
			model(int(key),entry.plot,entry.turns,entry.level)
	if editing:
		for i in range(PLOTS.size()):
			var tint = Color("#faf1cf") if i != plot else (Color("#ff5448") if occupied(i) else Color("#38fff0"))
			var pad = host_game.cube(self,PLOTS[i]+Vector3.UP*0.05,Vector3(2.26,0.08,2.26),tint)
			if i == plot:
				pad.position.y += 0.03
		if not occupied(plot):
			preview = model(selected,plot,turns,maxi(level(selected),1))
			preview.position.y += 0.17

func model(kind: int, slot: int, rotation_steps: int, rank: int) -> Node3D:
	var base = Node3D.new()
	add_child(base)
	base.position = PLOTS[slot]
	base.rotation.y = rotation_steps*PI/2
	var timber = Color("#995638")
	var cream = Color("#ffe6ac")
	var red = Color("#e94942")
	host_game.cube(base,Vector3(0,0.14,0),Vector3(1.95,0.28,1.95),timber)
	host_game.cube(base,Vector3(0,0.28,0),Vector3(1.85,0.09,1.85),Color("#70b94d") if kind == 0 else cream)
	if rank == 2:
		host_game.cube(base,Vector3(0,0.18,0),Vector3(2,0.11,2),Color("#ffc341"))
	match kind:
		0:
			for x in [-0.48,0.48]:
				for z in [-0.45,0.36]:
					host_game.cube(base,Vector3(x,0.59,z),Vector3(0.75,0.57,0.67),Color("#238453"))
					host_game.cube(base,Vector3(x,0.92,z),Vector3.ONE*0.28,red)
					if rank == 2:
						host_game.cube(base,Vector3(x+0.18,0.69,z+0.34),Vector3.ONE*0.24,Color("#ffb631"))
			host_game.cube(base,Vector3(0,0.47,0.89),Vector3(0.78,0.3,0.12),cream)
		1:
			for x in [-0.68,0.68]:
				host_game.cube(base,Vector3(x,1,0),Vector3(0.19,1.55,0.19),timber)
			host_game.cube(base,Vector3(0,1.75,0),Vector3(1.94,0.2,0.34),red)
			for i in range(3):
				var w = 1.05-0.34*i
				host_game.cube(base,Vector3(0,1.12,0.1*i),Vector3(w,w,0.13),cream if i == 1 else red)
		2:
			host_game.cube(base,Vector3(0,0.99,0),Vector3(1.05,1.45,1.05),cream)
			host_game.cube(base,Vector3(0,1.81,0),Vector3(1.37,0.34,1.36),red)
			host_game.cube(base,Vector3(0,2.08,0),Vector3(0.91,0.22,0.91),red)
			var rotor = Node3D.new()
			base.add_child(rotor)
			rotor.position = Vector3(0,1.46,0.81)
			for i in range(4):
				var arm = Node3D.new()
				rotor.add_child(arm)
				arm.rotation.z = i*PI/2
				host_game.cube(arm,Vector3(0.1,0.57,0),Vector3(0.26,0.84,0.1),Color("#48bcca"))
			host_game.cube(rotor,Vector3(0,0,0.09),Vector3.ONE*0.29,timber)
			var spin = rotor.create_tween().set_loops()
			spin.tween_property(rotor,"rotation:z",TAU,5.0).from(0.0)
	return base
