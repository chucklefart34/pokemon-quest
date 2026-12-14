extends Node3D

const Rules = preload("res://journey.gd")
var rules = Rules.new()
var journey_slot = 1

func return_title():
	if active:
		return
	save_game()
	get_tree().root.set_meta("dev_session",false)
	get_tree().change_scene_to_file("res://title.tscn")

func run_over():
	return rules.mode==Rules.NUZLOCKE and not captures.is_empty() and captures.all(func(entry): return entry.get("retired",false))

func limited():
	return rules.tier>0 or rules.mode==Rules.NUZLOCKE

func first_ready():
	for i in range(team.size()):
		if team[i].hp>0 and not team[i].get("retired",false):
			return i
	return -1

func rules_summary():
	var line = Rules.TIERS[rules.tier]+"   /   "+Rules.MODES[rules.mode]
	if rules.mode==Rules.NUZLOCKE:
		if run_over():
			return line+"   •   Run ended"
		if rules.available(book.cleared):
			return line+"   •   1 recruit available"
		if rules.last_block==22:
			return line+"   •   Final recruit taken"
		return line+"   •   Next recruit after stage %d" % ((rules.last_block+1)*10)
	return line

func matching_fruit(p):
	return rules.flavors(dex.get_species(p.id).get("types",["normal"]))

func heal_fruit(index):
	if active or rules.tier==0 or not collection_open or ui.choice!=6:
		return
	var p = team[slot_picker.get_selected_id()]
	if p.get("retired",false) or p.hp>=p.max_hp or index not in matching_fruit(p):
		return
	if pantry[index]<1:
		# A wiped team must still have a way back into a dungeon.
		if first_ready()<0 and not run_over():
			pantry[index] = 1
			notice = "Gathered one emergency fruit. Tap again to heal."
			save_game()
			refresh()
		return
	pantry[index] -= 1
	pot.clear()
	p.hp = minf(p.max_hp,p.hp+0.2*p.max_hp)
	play_sound("cook")
	notice = "%s fruit   •   %d / %d HP" % [FLAVORS[index],ceili(p.hp),ceili(p.max_hp)]
	save_game()
	refresh()

func restore_health(member,record):
	member.retired = bool(record.get("retired",false))
	if member.retired:
		member.hp = 0.0
	elif rules.tier>0:
		member.hp = clampf(float(record.get("hp",member.max_hp)),0.0,member.max_hp)

func retire(member):
	member.retired = true
	member.hp = 0.0
	member.node.visible = false
	reward_line(str(dex.get_species(member.id).name)+" retired",Color.CORAL)
	save_game()

func can_cook():
	if ui.reveal.visible:
		return false
	if run_over() or not rules.available(book.cleared):
		notice = rules_summary()
		refresh()
		return false
	return true

func _notification(what):
	if what in [NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_PAUSED] and active and limited():
		save_game()

const DEX_TOTAL = 1025
const EXPEDITION_DENOMINATOR = 1000
const COOKING_DENOMINATOR = 500

func has_shiny_charm() -> bool:
	# Registration survives evolution and duplicate training.
	return roster.size()==DEX_TOTAL

func shiny_denominator(kitchen: bool) -> int:
	var base = COOKING_DENOMINATOR if kitchen else EXPEDITION_DENOMINATOR
	return base >> 1 if has_shiny_charm() else base

func roll_shiny(kitchen: bool) -> bool:
	return rng.randi_range(1,shiny_denominator(kitchen))==1

func register_species(number: int) -> bool:
	if number<1 or number>DEX_TOTAL or roster.has(number):
		return false
	roster[number] = true
	return has_shiny_charm()

const CHARM_NOTICE = "Shiny Charm earned! Shiny odds doubled." 

const TYPE_CHART = {"normal":["", "rock steel", "ghost"], "fire":["grass ice bug steel", "fire water rock dragon", ""], "water":["fire ground rock", "water grass dragon", ""], "electric":["water flying", "electric grass dragon", "ground"], "grass":["water ground rock", "fire grass poison flying bug dragon steel", ""], "ice":["grass ground flying dragon", "fire water ice steel", ""], "fighting":["normal ice rock dark steel", "poison flying psychic bug fairy", "ghost"], "poison":["grass fairy", "poison ground rock ghost", "steel"], "ground":["fire electric poison rock steel", "grass bug", "flying"], "flying":["grass fighting bug", "electric rock steel", ""], "psychic":["fighting poison", "psychic steel", "dark"], "bug":["grass psychic dark", "fire fighting poison flying ghost steel fairy", ""], "rock":["fire ice flying bug", "fighting ground steel", ""], "ghost":["psychic ghost", "dark", "normal"], "dragon":["dragon", "steel", "fairy"], "dark":["psychic ghost", "fighting dark fairy", ""], "steel":["ice rock fairy", "fire water electric steel", ""], "fairy":["fighting dragon dark", "fire poison steel", ""]}

var team: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var rng = RandomNumberGenerator.new()
var boss_meter = ProgressBar.new()
var boss_caption = Label.new()
var dash_hint = Label.new()
var status: Label
var team_cards: Array[Button] = []
var bindings = preload("res://keybinds.gd").new()
var ui = preload("res://island_ui.gd").new()
var move_button: Button
var collection_panel: PanelContainer
var collection_open = false
var individual_picker
var shiny_count = 0
var sort_picker: OptionButton
var shiny_filter: CheckButton
var stat_details: Label
var soundtrack = preload("res://tide_audio.gd").new()
const Training = preload("res://training.gd")
var wave = 0
var book = preload("res://expedition_book.gd").new()
var stage_label = Label.new()
var food = 0
var pantry = [3,3,3,3,3]
var pot = []
const FLAVORS = ["Sweet","Spicy","Sour","Dry","Bitter"]
const BLENDS = [
	[18,6,15,8,13],
	[7,2,16,11,17],
	[9,12,4,14,10],
	[5,1,8,15,13],
	[18,7,9,16,3]
]

func blend():
	if pot.size() != 5:
		return 0
	var order = [0,1,2,3,4]
	order.sort_custom(func(a,b): return pot.count(a)>pot.count(b) if pot.count(a)!=pot.count(b) else a<b)
	return BLENDS[order[0]][order[1] if pot.count(order[1]) else order[0]]

func mix_fruit():
	var dish = blend()
	if not dish or active or not can_cook():
		return
	for i in range(5):
		if pot.count(i)>pantry[i]:
			return
	var prior = recipe_picker.selected
	recipe_picker.select(dish)
	var target = recipe_target()
	recipe_picker.select(prior)
	if not target:
		notice = "No matching recruit. Change generations in Kitchen. Fruit kept."
	else:
		var name_parts = []
		for i in range(5):
			if pot.count(i):
				pantry[i] -= pot.count(i)
				name_parts.append(str(pot.count(i))+" "+FLAVORS[i])
		pot.clear()
		welcome(target," + ".join(name_parts))
	refresh()

var walk_goal = Vector3.ZERO
var walking = false

var cooldown = 0.0
var gallery = preload("res://model_gallery.gd").new()
var sculpt_catalog = preload("res://sculpt_catalog.gd").new()
var model_catalog = {}
var rounded_edges = true
var toy_finish = preload("res://toy_finish.gd").new()
var model_pack = preload("res://model_pack.gd").new()
var face_cache = {}
var active = false
var timer = 0.0
var shiny = false
var dex = preload("res://dex.gd").new()
var picker
var slot_picker: OptionButton
var roster: Dictionary = {845:true}
var notice = ""
var stones = 0
var attack_cd = 0.0
var attack_button: Button
var chain_hits = 0
var chain_left = 0.0
var legacy_bonuses = [0,0,0]
var camp: Node3D
var camp_hint: Label3D
var camp_life
var camp_button: Button
var stations: Array[Dictionary] = []
var special_bar: ProgressBar
var perfect_feedback = 0.0
const BOSS_MOVES = [
	["cross","rush","ring","slam"],
	["rush","cross","slam","ring"],
	["ring","rush","slam","cross"],
	["cross","slam","ring","rush"]
]
var invulnerable = 0.0
var room = 1
var search_box: LineEdit
var owned_only = false
var camera_rig: Camera3D
var dash_cd = 0.0
var controlled = 0
var auto_button: Button
var auto_mode = false
var captures: Array[Dictionary] = []
var terrain: Node3D
var loot = preload("res://field_loot.gd").new()
var treasure_chance = 0.08
var reward_feed = VBoxContainer.new()
var stone_chance = 0.02
var boss_stone_chance = 0.10
var run_stones = 0
var run_food = 0
var run_recruits = 0
var shake = 0.0
var effects: Array[Dictionary] = []
var biome = 0
var world_env: Environment
var animation_clock = 0.0
const TYPES = ["","water","fire","grass","electric","normal","fighting","flying","poison","ground","rock","bug","ghost","steel","psychic","ice","dragon","dark","fairy"]
const FRUIT_RECIPE = 19
var generations = []
var bag = []
var selected_gem = 0
var socket = -1

# Only discard the active slot. Keep the per-slot edge preference through startup.
func reset_account() -> bool:
	if active or not collection_open or ui.choice != 5 or not ui.reset_panel.visible:
		return false
	if FileAccess.file_exists(save_path) and DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path)) != OK:
		return false
	get_tree().root.set_meta("reset_edges",rounded_edges)
	if get_tree().current_scene == self:
		var result = get_tree().reload_current_scene() if sandbox_mode else get_tree().change_scene_to_file("res://title.tscn")
		if result != OK:
			get_tree().root.remove_meta("reset_edges")
			save_game()
			return false
	return true

func change_mode():
	save_game()
	get_tree().root.set_meta("dev_session",not sandbox_mode)
	get_tree().call_deferred("reload_current_scene")

func eligible_gen(gen: int):
	return gen <= book.unlocked_generation() and (generations.is_empty() or gen in generations)

func stone_slots(p):
	if sandbox_mode and not dex.species.is_empty():
		return 9
	return mini(9,maxi(int(p.get("stone",0)),1+int(p.get("wins",0)/10)))

func normalize_gems(p):
	p.wins = maxi(int(p.get("wins",0)),(int(p.get("stone",0))-1)*10)
	if not p.has("gems"):
		p.gems = []
	while p.gems.size() < int(p.get("stone",0)):
		p.gems.append([100,25])

func bonus(p,index):
	var total = 0
	for gem in p.get("gems",[]):
		total += int(gem[index])
	return total

func restore_gear(p,record):
	p.wins = int(record.get("wins",0))
	p.gems = record.get("gems",[]).duplicate(true)
	normalize_gems(p)

func open_station(index):
	if not collection_open:
		toggle_collection()
	ui.switch_page(index)
	refresh()

const BOSS_RECRUIT_RATE = 0.20
const RECRUIT_RATE = 0.10
var legendary_pool: Array[int] = []
var cook_button: Button
var recipe_picker: OptionButton
var recipe_book: Dictionary = {}
var move_picker: OptionButton
var encounter_pool: Array[int] = []
const LEGENDS = [144,145,146,150,151,243,244,245,249,250,251,377,378,379,380,381,382,383,384,385,386,480,481,482,483,484,485,486,487,488,489,490,491,492,493,494,638,639,640,641,642,643,644,645,646,647,648,649,716,717,718,719,720,721,772,773,785,786,787,788,789,790,791,792,800,801,802,807,808,809,888,889,890,891,892,893,894,895,896,897,898,905,1001,1002,1003,1004,1007,1008,1014,1015,1016,1017,1024,1025]
var biome_names = ["Verdant Coast","Amber Desert","Frost Peak","Volcanic Basin"]

func cube(parent: Node3D, pos: Vector3, size: Vector3, color: Color):
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	parent.add_child(mesh)
	mesh.position = pos
	return mesh

func toy(parent: Node3D,pos: Vector3,size: Vector3,color: Color):
	var mesh = MeshInstance3D.new()
	var sphere = BoxMesh.new()
	mesh.mesh = sphere
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.55
	mesh.material_override = mat
	parent.add_child(mesh)
	mesh.position = pos
	mesh.scale = size
	return mesh

func play_sound(key: String):
	soundtrack.cue(key)

func bird(pos: Vector3, gold: bool):
	var n = Node3D.new()
	add_child(n)
	n.position = pos
	var c = Color.ORANGE if gold else Color.STEEL_BLUE
	toy(n,Vector3(0,0.75,0.65),Vector3(0.42,0.35,0.65),c.darkened(0.2))
	toy(n,Vector3(0,0.72,-0.42),Vector3(0.56,0.65,0.2),Color.FLORAL_WHITE)
	toy(n, Vector3(0,0.65,0), Vector3(0.85,0.85,1.0), c)
	toy(n, Vector3(0,1.35,-0.25), Vector3(0.65,0.7,0.65), c)
	toy(n, Vector3(0,1.2,-0.85), Vector3(0.32,0.28,0.7), Color.GOLD)
	for side in [-1,1]:
		toy(n, Vector3(side*0.55,0.65,0), Vector3(0.3,0.65,0.8), c)
		toy(n, Vector3(side*0.23,0.15,0), Vector3(0.22,0.3,0.4), Color.ORANGE)
		toy(n, Vector3(side*0.33,1.48,-0.43), Vector3(0.08,0.12,0.12), Color.BLACK)
	return n

func _ready():
	if get_tree().root.has_meta("reset_edges"):
		rounded_edges = get_tree().root.get_meta("reset_edges")
		get_tree().root.remove_meta("reset_edges")
	rng.randomize()
	register_models()
	var base_folder = ProjectSettings.globalize_path("res://") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir()
	model_pack.scan(base_folder.path_join("models"))
	add_child(loot)
	add_child(bursts)
	add_child(soundtrack)
	var has_data = dex.load_data()
	for entry in dex.species:
		if entry.get("legendary",int(entry.id) in LEGENDS):
			legendary_pool.append(int(entry.id))
	sandbox_mode = get_tree().root.get_meta("dev_session","--sandbox" in OS.get_cmdline_user_args()) or not has_data
	dex.testing = sandbox_mode
	journey_slot = clampi(int(get_tree().root.get_meta("journey_slot",1)),1,3)
	if not sandbox_mode and save_path==Rules.path(1):
		save_path = Rules.path(journey_slot)
		rules.restore(get_tree().root.get_meta("new_rules",{}))
	if sandbox_mode:
		save_path = "user://progress.json" if has_data else "user://offline_test.json"
	var camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,11,13)
	camera.fov = 48.0
	camera.look_at(Vector3.ZERO)
	camera.current = true
	camera_rig = camera
	var light = DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-55,-30,0)
	light.light_color = Color("#fff4db")
	light.shadow_enabled = true
	light.light_energy = 0.85
	var world = WorldEnvironment.new()
	var env = Environment.new()
	world_env = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#9ee7e0")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#e5efff")
	env.ambient_light_energy = 0.42
	world.environment = env
	add_child(world)
	terrain = Node3D.new()
	add_child(terrain)
	build_terrain()
	for i in range(3):
		team.append({"node":field_model(845,Vector3(i*2-2,0,5),i==1),"hp":9999.0,"attack":500.0,"max_hp":9999.0,"id":845,"shiny":i==1,"level":1,"xp":0,"stone":0})
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	gallery.bindings = bindings
	ui.mount(self)
	if not sandbox_mode:
		roster.clear()
		for i in range(3):
			var starter = [1,4,7][i]
			roster[starter] = true
			equip(starter,i,false)
	create_camp()
	load_game()
	if sandbox_mode and has_data:
		unlock_developer_save()
		save_game()
	apply_training_floor()
	if not sandbox_mode and not FileAccess.file_exists(save_path):
		for member in team:
			member.uid = allocate_uid()
			captures.append({"uid":member.uid,"id":member.id,"shiny":false,"locked":true})
		save_game()
	sync_party()
	refresh_individuals()
	populate_picker()
	refresh()

var next_uid = 1
var sandbox_mode = false
var save_path = "user://coast_progress.json"

func allocate_uid() -> int:
	var value = next_uid
	next_uid += 1
	return value

func in_party(uid: int) -> bool:
	for member in team:
		if int(member.get("uid",0)) == uid:
			return true
	return false

func sync_party():
	for member in team:
		if not member.has("uid"):
			continue
		for record in captures:
			if int(record.uid) == int(member.uid):
				for key in ["hp","retired","id","shiny","level","xp","stone","iv","potential","move_style","gems","wins"]:
					if member.has(key):
						record[key] = member[key]
				break

func apply_training_floor():
	var minimum = Training.minimum_level(book.cleared)
	for member in team:
		if not member.get("retired",false) and Training.catch_up(member,minimum):
			apply_stats(member)
	for record in captures:
		if not record.get("retired",false):
			Training.catch_up(record,minimum)

func roll_individual(id: int, rare: bool) -> Dictionary:
	var iv = {}
	for key in ["hp","attack","defense","special_attack","special_defense","speed"]:
		iv[key] = rng.randi_range(80,120)
	return {"uid":allocate_uid(),"level":Training.minimum_level(book.cleared),"xp":0,"id":id,"shiny":rare,"potential":rng.randi_range(80,120),"iv":iv,"seen":false}

func individual_factor(p: Dictionary,key: String) -> float:
	return float(p.get("iv",{}).get(key,p.get("potential",100)))/100.0

func rating(p: Dictionary,key: String) -> float:
	var base = dex.get_species(p.id)
	if key == "Overall":
		var total = 0.0
		for stat in ["hp","attack","defense","special_attack","special_defense","speed"]:
			total += float(base.get(stat,50))*individual_factor(p,stat)
		return total
	return float(base.get(key,50))*individual_factor(p,key)

func show_individual():
	if collection_open:
		ui.show_preview()
	if individual_picker.selected < 0:
		stat_details.text = "No matching recruits"
		return
	var p = captures[individual_picker.get_selected_id()]
	stat_details.text = "%s%s   •   Lv.%d%s\n%d%% potential   •   %s   •   %d stones\n" % ["★ " if p.shiny else "",dex.get_species(p.id).get("name","Visitor"),p.get("level",1),"  Locked" if p.get("locked",false) else "",p.get("potential",100),Training.progress(p),p.get("stone",0)]
	stat_details.text += "HP %d   ATK %d   DEF %d\nSpA %d   SpD %d   SPD %d" % [rating(p,"hp"),rating(p,"attack"),rating(p,"defense"),rating(p,"special_attack"),rating(p,"special_defense"),rating(p,"speed")]
	if camp_button:
		camp_button.text = "Camp ✓" if p.get("camp",false) else "Camp walk"
		ui.paint(camp_button,ui.MINT if p.get("camp",false) else ui.SLATE)

func refresh_individuals():
	var filtered = []
	shiny_count = 0
	var indices: Array[int] = []
	for i in range(captures.size()):
		indices.append(i)
		if captures[i].shiny:
			shiny_count += 1
	var key = sort_picker.get_item_text(sort_picker.selected)
	if key == "Newest":
		indices.reverse()
	else:
		indices.sort_custom(func(a,b): return rating(captures[a],key)>rating(captures[b],key))
	for i in indices:
		var p = captures[i]
		if p.get("retired",false):
			continue
		if shiny_filter.button_pressed and not p.shiny:
			continue
		filtered.append(i)
	individual_picker.replace_ids(filtered)
	show_individual()
	if camp_life:
		camp_life.sync()

func set_move_style(index: int):
	if active:
		return
	team[slot_picker.get_selected_id()].move_style = index
	save_game()
	refresh()

# Up to ten favourites can be picked to roam camp on top of the twenty newest.
func toggle_camp_walker():
	if active or individual_picker.selected < 0:
		return
	var p = captures[individual_picker.get_selected_id()]
	if p.get("camp",false):
		p.erase("camp")
	elif camp_life.pick_count(captures) >= camp_life.PICKS:
		notice = "Camp is full: unpick one of your %d favourites first." % camp_life.PICKS
		refresh()
		return
	else:
		p.camp = true
	save_game()
	show_individual()
	camp_life.sync()
	refresh()

# Called when recruit tiles are drawn on the Recruits screen.
func mark_seen(records: Array):
	var changed = false
	for p in records:
		if not p.get("seen",true):
			p.seen = true
			changed = true
	if changed and camp_life:
		camp_life.refresh_marks()
		save_game()

func lock_recruit():
	if active or individual_picker.selected < 0:
		return
	var p = captures[individual_picker.get_selected_id()]
	p.locked = not p.get("locked",false)
	save_game()
	individual_picker.redraw()
	show_individual()

func train_recruit():
	if active or individual_picker.selected < 0:
		return
	var index = individual_picker.get_selected_id()
	var material = captures[index]
	var p = team[slot_picker.get_selected_id()]
	if p.get("retired",false) or material.get("retired",false):
		notice = "Retired teammates cannot train."
		refresh()
		return
	if in_party(int(material.uid)):
		notice = "Switch this recruit out before training."
		refresh()
		return
	if material.shiny or material.get("locked",false) or int(material.id) != p.id:
		notice = "Training requires an unlocked, non-shiny duplicate."
		refresh()
		return
	if p.level >= Training.CAP:
		notice = "Already at max level. Duplicate kept."
		refresh()
		return
	normalize_gems(material)
	bag.append_array(material.gems)
	stones += int(material.get("stone",0))
	captures.remove_at(index)
	Training.grant(p,150)
	apply_stats(p)
	notice = "Duplicate training: +150 XP"
	save_game()
	refresh_individuals()
	refresh()

func equip_individual():
	if active or individual_picker.selected < 0:
		return
	var p = captures[individual_picker.get_selected_id()]
	var slot = slot_picker.get_selected_id()
	if p.get("retired",false):
		return
	if in_party(int(p.uid)):
		notice = "Already on your team."
		refresh()
		return
	if dex.battle_stats(int(p.id)).is_empty():
		return
	sync_party()
	play_sound("equip")
	equip(int(p.id),slot,bool(p.shiny),int(p.get("level",1)),int(p.get("xp",0)),int(p.get("stone",0)))
	team[slot].uid = int(p.uid)
	team[slot].move_style = int(p.get("move_style",0))
	team[slot].potential = int(p.get("potential",100))
	restore_gear(team[slot],p)
	team[slot].iv = p.get("iv",{}).duplicate()
	apply_stats(team[slot])
	restore_health(team[slot],p)
	save_game()
	refresh()

func toggle_collection():
	if active:
		return
	collection_open = not collection_open
	if collection_open:
		refresh_individuals()
		notice = ""
		ui.switch_page(0)
	else:
		search_box.release_focus()
	refresh()

func open_gallery():
	if not active and not collection_open:
		gallery.beveled = rounded_edges
		gallery.open(range(1,1026),team[controlled].id,team[controlled].shiny,make_model,dex)
		gallery.handle_key(KEY_G)

func select_fighter(i: int):
	if team[i].hp > 0:
		change_leader(i)
		refresh()

func create_camp():
	camp = Node3D.new()
	add_child(camp)
	camp_life = preload("res://camp_life.gd").new()
	camp.add_child(camp_life)
	camp_life.setup(self)
	for entry in [["Cooking pot",Coast.POT,Color.SADDLE_BROWN],["Training stone",Coast.STONE,Color.SLATE_GRAY],["Expedition gate",Coast.GATE,Color.GOLD]]:
		var station = Node3D.new()
		camp.add_child(station)
		station.position = entry[1]
		var wood = Color("#935537")
		match entry[0]:
			"Cooking pot":
				for side in [-1,1]:
					var log_piece = cube(station,Vector3(0,0.16,0),Vector3(1.85,0.27,0.32),wood)
					log_piece.rotation.y = side*0.72
					cube(station,Vector3(side*0.76,1.04,0),Vector3(0.37,0.14,0.27),Color("#34445c"))
				cube(station,Vector3(0,0.39,0),Vector3(1.03,0.32,1.03),Color("#ff9c32"))
				cube(station,Vector3(0,0.85,0),Vector3(1.28,0.68,1.28),Color("#35485d"))
				cube(station,Vector3(0,1.18,0),Vector3(1.43,0.16,1.43),Color("#61748a"))
				cube(station,Vector3(0,1.27,0),Vector3(1.15,0.04,1.15),Color("#ff7742"))
				for i in range(3):
					var steam = cube(station,Vector3(0.24*i-0.24,1.38,0),Vector3.ONE*0.13,Color("#fff7d5"))
					var drift = steam.create_tween().set_loops()
					drift.tween_interval(i*0.3+0.1)
					drift.tween_property(steam,"position:y",2.06,1.1).from(1.38)
					drift.parallel().tween_property(steam,"scale",Vector3.ONE*0.04,1.1).from(Vector3.ONE)
					cube(station,Vector3(0.3*i-0.3,1.31,0.18 if i%2 else -0.18),Vector3(0.2,0.09,0.22),Color("#afd844"))
			"Training stone":
				for i in range(3):
					var width = 1.8-0.35*i
					cube(station,Vector3(0,0.15+i*0.29,0),Vector3(width,0.3,width),Color("#63758a").lightened(i*0.12))
				var gem = cube(station,Vector3(0,1.49,0),Vector3.ONE*0.65,Color("#5de4e8"))
				gem.rotation_degrees = Vector3(45,0,45)
				var bob = gem.create_tween().set_loops()
				bob.tween_property(gem,"position:y",1.68,0.85).set_trans(Tween.TRANS_SINE)
				bob.tween_property(gem,"position:y",1.49,0.85).set_trans(Tween.TRANS_SINE)
			"Expedition gate":
				for side in [-1,1]:
					cube(station,Vector3(side*1.03,1.16,0),Vector3(0.34,2.32,0.42),wood)
					cube(station,Vector3(side*1.03,0.25,0),Vector3(0.57,0.5,0.64),Color("#65758a"))
					cube(station,Vector3(side*1.03,1.81,0.27),Vector3(0.38,0.32,0.2),Color("#ffd562"))
				cube(station,Vector3(0,2.35,0),Vector3(2.95,0.33,0.65),Color("#cb4d36"))
				cube(station,Vector3(0,2.56,0),Vector3(3.15,0.14,0.79),Color("#3c5462"))
				for i in range(3):
					cube(station,Vector3(0,0.04,i*0.53),Vector3(1.56,0.09,0.45),Color("#c68751"))
		var label = Label3D.new()
		label.font = ui.title_font
		label.outline_modulate = Color("#062a32")
		label.outline_size = 14
		label.text = entry[0]
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 64
		station.add_child(label)
		label.position.y = 3.12 if entry[0] == "Expedition gate" else 2.38
		stations.append({"node":station,"name":entry[0],"label":label})
	camp_hint = Label3D.new()
	camp_hint.font = ui.ui_font
	camp_hint.text = ""
	camp_hint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	camp_hint.font_size = 40
	camp.add_child(camp_hint)
	camp_hint.position = Vector3(0,2,Coast.PLAZA.z+2)

func interact_camp():
	if active:
		return
	for station in stations:
		if team[controlled].node.position.distance_to(station.node.position) < 2.8:
			match station.name:
				"Cooking pot": open_station(4)
				"Training stone": open_station(3)
				"Expedition gate": open_expeditions()
			return
	notice = "Move closer to a camp station."
	refresh()

func change_leader(index: int):
	if index == controlled:
		return
	var old: Node3D = team[controlled].node
	var next: Node3D = team[index].node
	var front = old.position
	team[controlled].assist_cd = ASSIST_INTERVAL
	next.visible = true
	old.visible = not active or team[controlled].hp > 0
	old.position = next.position
	next.position = front
	next.rotation.y = old.rotation.y
	controlled = index
	reset_chain()
	play_sound("switch")
	burst(primary_type(team[index].id),front,front,false,false,"switch")

const SUPPORT_POWER = 0.3
const ASSIST_RADIUS = 5.5
const SUPPORT_REACH = 2.5
const ASSIST_INTERVAL = 0.7

func closest_living(origin: Vector3, radius = INF):
	var nearest = null
	var best = radius*radius
	for foe in enemies:
		if foe.hp <= 0:
			continue
		var dist = origin.distance_squared_to(foe.node.position)
		if dist < best:
			best = dist
			nearest = foe
	return nearest

func follow_formation(delta: float):
	var leader: Node3D = team[controlled].node
	var rank = 0
	for i in range(team.size()):
		if i == controlled:
			continue
		var member = team[i]
		var follower: Node3D = member.node
		var side = -1.0 if rank == 0 else 1.0
		rank += 1
		var target: Vector3 = leader.position + leader.basis * Vector3(1.35*side,0,1.85)
		var facing = leader.rotation.y
		var foe = null
		if active:
			follower.visible = member.hp > 0
			if not follower.visible:
				continue
			member.assist_cd = maxf(0.0,member.get("assist_cd",0.0)-delta)
			# Pick again after each hit so the second helper never strikes a KO.
			foe = closest_living(leader.position,ASSIST_RADIUS)
			if foe != null:
				var toward: Vector3 = foe.node.position-leader.position
				var forward = toward.normalized() if toward.length_squared()>0.01 else -leader.basis.z
				var flank = Vector3(-forward.z,0,forward.x)*side
				target = foe.node.position-forward*1.45+flank*1.09
				target = leader.position+(target-leader.position).limit_length(4.25)
			target.x = clampf(target.x,-9,9)
			target.z = clampf(target.z,trail_center()-7,trail_center()+7)
		else:
			target.x = clampf(target.x,Coast.BOUNDS.position.x,Coast.BOUNDS.end.x)
			target.z = clampf(target.z,Coast.BOUNDS.position.y,Coast.BOUNDS.end.y)
		follower.position = follower.position.move_toward(target,delta*10.0)
		if foe != null:
			var aim: Vector3 = foe.node.position-follower.position
			if aim.length_squared()>0.001:
				facing = atan2(-aim.x,-aim.z)
			if member.assist_cd<=0.0 and aim.length()<=SUPPORT_REACH and follower.position.distance_to(leader.position)<=4.5:
				basic_hit(i,foe,false,true)
				begin_swing(member)
				member.assist_cd = ASSIST_INTERVAL
		follower.rotation.y = lerp_angle(follower.rotation.y,facing,minf(1.0,delta*15.0))

var gate_inside = false

func open_expeditions():
	if active or collection_open:
		return
	walking = false
	gate_inside = team[controlled].node.position.distance_to(Coast.GATE)<1.8
	open_station(9)

func camp_walk(delta: float):
	var p = team[controlled]
	var direction = movement()
	if direction != Vector3.ZERO and not search_box.has_focus():
		p.node.look_at(p.node.position+direction,Vector3.UP)
		p.node.position += direction*delta*5.0
		clamp_position(p.node)
	var distance_to_gate = p.node.position.distance_to(Coast.GATE)
	if distance_to_gate>1.8:
		gate_inside = false
	elif distance_to_gate<1.18 and not gate_inside:
		open_expeditions()
	follow_formation(delta)

const SPAN = 26.0
var traveling = false

func trail_center():
	return -(room-1)*SPAN

func return_home():
	for fx in bursts.get_children():
		fx.queue_free()
	soundtrack.track(false)
	walking = false
	active = false
	traveling = false
	for i in range(team.size()):
		team[i].node.visible = true
		team[i].node.position = Vector3(i*2-2,0,4)
	biome = 0
	build_terrain()

func trail():
	var stage = preload("res://rumble_stage.gd").new()
	terrain.add_child(stage)
	stage.build(biome,SPAN)
	world_env.background_color = stage.sky()
	world_env.fog_enabled = true
	world_env.fog_light_color = stage.fog()
	world_env.fog_density = 0.003
	world_env.fog_sky_affect = 0.0
	world_env.adjustment_enabled = false
	world_env.adjustment_saturation = 1.12
	world_env.adjustment_contrast = 1.06

func walk_trail(delta):
	var end = trail_center()-SPAN+5
	var arrived = true
	for i in range(team.size()):
		var n = team[i].node
		var side = 0.0 if i==controlled else (-1.0 if i==(1 if controlled==0 else 0) else 1.0)
		var arrival = end+absf(side)*1.5
		var goal = Vector3(side*1.35,0,arrival)
		if n.position.z > trail_center()-6:
			goal.z = trail_center()-6.1
		if n.position.distance_to(goal)>0.01:
			n.look_at(goal,Vector3.UP)
			n.position = n.position.move_toward(goal,delta*8.0)
		if n.position.z > arrival+0.01:
			arrived = false
	if arrived:
		traveling = false
		ui.report.start_time = book.elapsed
		room += 1
		timer = 0.0
		spawn_room()

func build_terrain():
	for child in terrain.get_children():
		child.queue_free()
	if active:
		trail()
	else:
		world_env.background_color = Color("#9ee7e0")
		world_env.fog_enabled = false
		world_env.adjustment_enabled = false
		terrain.add_child(preload("res://coast.gd").new())

func pulse(pos: Vector3, color: Color):
	# Small directional chips leave the ground warning visible.
	for i in range(6):
		var angle = TAU*i/6 + animation_clock
		var n = cube(self,pos+Vector3.UP*0.55,Vector3(0.13,0.18,0.13),color)
		n.rotation = Vector3(angle,angle,0.65)
		effects.append({"node":n,"life":0.28,"velocity":Vector3(4*cos(angle),2+i%3,4*sin(angle))})

func impact(actor: Dictionary, strength: float):
	actor.recoil = 0.18
	shake = maxf(shake,strength) if ui.motion else 0.0

func update_effects(delta: float):
	shake = maxf(0.0,shake-delta*0.75)
	camera_rig.h_offset = shake*sin(animation_clock*92)
	camera_rig.v_offset = shake*cos(animation_clock*74)*0.6
	for i in range(effects.size()-1,-1,-1):
		var e = effects[i]
		e.life -= delta
		e.velocity.y -= 17.0*delta
		e.node.position += e.velocity*delta
		e.node.rotate_x(delta*9)
		e.node.scale = Vector3.ONE*maxf(0.01,e.life/0.28)
		if e.life <= 0:
			e.node.queue_free()
			effects.remove_at(i)

func reward_line(message: String, tint: Color):
	while reward_feed.get_child_count() >= 4:
		var oldest = reward_feed.get_child(0)
		reward_feed.remove_child(oldest)
		oldest.queue_free()
	var line = Label.new()
	line.add_theme_font_override("font",ui.ui_font)
	line.text = message
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_font_size_override("font_size",18)
	line.add_theme_color_override("font_color",tint)
	line.add_theme_color_override("font_outline_color",Color("#062a32"))
	line.add_theme_constant_override("outline_size",6)
	reward_feed.add_child(line)
	var fade = line.create_tween()
	fade.tween_interval(2.5)
	fade.tween_property(line,"modulate:a",0.0,0.45)
	fade.tween_callback(line.queue_free)

func credit_loot(value: Vector2i):
	if value == Vector2i.ZERO:
		return
	for i in range(value.x):
		var flavor = rng.randi_range(0,4)
		pantry[flavor] += 1
		ui.report.flavors[flavor] += 1
	food += value.x
	run_food += value.x
	for i in range(value.y):
		var roll = rng.randi_range(0,2)
		var gem = [rng.randi_range(60,180) if roll != 1 else 0,rng.randi_range(15,45) if roll != 0 else 0]
		bag.append(gem)
		ui.report.gems.append(gem.duplicate())
		reward_line("Stone   +%d HP   +%d ATK" % gem,Color("#ffde70"))
	stones += value.y
	run_stones += value.y
	if value.y > 0:
		reward_line("+%d Power Stone%s" % [value.y,"s" if value.y > 1 else ""],Color("#89faff"))
	play_sound("stone" if value.y>0 else "pickup")
	refresh()

func populate_picker():
	var ids = []
	if dex.species.is_empty():
		ids.append(845)
	else:
		for species in dex.species:
			if owned_only and not roster.has(int(species.id)):
				continue
			var query = search_box.text.to_lower().strip_edges()
			if not query.is_empty() and not str(species.name).to_lower().contains(query) and not str(int(species.id)).contains(query):
				continue
			ids.append(int(species.id))
	picker.replace_ids(ids,true)
	ui.show_species()

const KantoToys = preload("res://kanto_toys.gd")

const JohtoToys = preload("res://johto_toys.gd")

const RegionalToys = preload("res://regional_toys.gd")

const KalosToys = preload("res://kalos_toys.gd")

const AlolaToys = preload("res://alola_toys.gd")

const GalarToys = preload("res://galar_toys.gd")

const PaldeaToys = preload("res://paldea_toys.gd")

func make_paldea(parent,id,shiny):
	PaldeaToys.new().build_paldea(self,parent,id,shiny)

func make_galar(parent,id,shiny):
	GalarToys.new().build_galar(self,parent,id,shiny)

func make_alola(parent,id,shiny):
	AlolaToys.new().build_alola(self,parent,id,shiny)

func make_kalos(parent,id,shiny):
	KalosToys.new().build_kalos(self,parent,id,shiny)

func make_regional(parent,id,shiny):
	RegionalToys.new().build_region(self,parent,id,shiny)

func make_johto(parent,id,shiny):
	JohtoToys.new().build_johto(self,parent,id,shiny)

func make_kanto(parent,id,shiny):
	KantoToys.new().build(self,parent,id,shiny)

func make_revised(parent,id,shiny):
	sculpt_catalog.build(self,parent,id,shiny)

func register_models():
	for group in [
		[quest_signature,[1,25,845]],
		[make_kanto,KantoToys.COLORS.keys()],
		[make_johto,JohtoToys.PALETTE.keys()],
		[make_regional,RegionalToys.DESIGNS.keys()],
		[make_kalos,KalosToys.KALOS.keys()],
		[make_alola,AlolaToys.ALOLA.keys()],
		[make_galar,GalarToys.GALAR.keys()],
		[make_paldea,PaldeaToys.PALDEA.keys()],
		[quest_batch,[4,7,133,10,11,13,14,39,54,129,132,81]],
		[quest_evolved,[2,3,5,6,8,9,12,15,94,143,130,150]],
		[quest_kanto_next,[16,17,18,19,20,21,22,23,24,26]],
		[rumble_fox,[135,197,700]],
		[classic_model,[52]],
		[box_roster,[50,51,69,74,75,76,82,100,134]]
	]:
		for key in group[1]:
			assert(not model_catalog.has(key))
			model_catalog[key] = group[0]
	for key in sculpt_catalog.catalog:
		assert(model_catalog.has(key))
		model_catalog[key] = make_revised

func set_edges(enabled: bool):
	if active or enabled == rounded_edges:
		return
	rounded_edges = enabled
	gallery.beveled = enabled
	for member in team:
		var old = member.node
		var fresh = field_model(member.id,old.position,member.shiny)
		fresh.transform = old.transform
		member.node = fresh
		old.queue_free()
	save_game()
	refresh()

const TypeRing = preload("res://type_ring.gd")
const Coast = preload("res://coast.gd")

# Models that stand in the world get a glowing ring in their type colours.
func field_model(id: int, pos: Vector3, is_shiny: bool, parent: Node = null):
	var n = make_model(id,pos,is_shiny,parent)
	TypeRing.attach(n,dex.get_species(id).get("types",["normal"]))
	return n

func make_model(id: int, pos: Vector3, is_shiny: bool, parent: Node = null):
	var n = Node3D.new()
	if parent == null:
		add_child(n)
	else:
		parent.add_child(n)
	n.position = pos
	if model_pack.attach(n,id,is_shiny):
		return n
	if model_catalog.has(id):
		n.set_meta("model_source","Built-in")
		model_catalog[id].call(n,id,is_shiny)
		toy_finish.polish(self,n)
	else:
		n.set_meta("model_source","Placeholder")
		quest_basic(n,id,is_shiny)
	var in_gallery = parent!=null and (parent==gallery.stage or gallery.stage.is_ancestor_of(parent))
	if (gallery.beveled if in_gallery else rounded_edges):
		toy_finish.apply(n)
	return n

# Data-driven fallback for every species without a handcrafted model.
func box_roster(n: Node3D,id: int,rare: bool):
	var cream = Color("#fff2cd")
	var ink = Color("#363443")
	match id:
		50,51:
			var earth = Color("#806048")
			var hide = Color("#ba8060") if not rare else Color("#a4776d")
			var nose = Color("#f08c99") if not rare else Color("#70b2f8")
			var trio = id == 51
			var width = 0.63 if trio else 0.87
			var centers = [Vector3(0,1.55,0.28),Vector3(-0.36,1.10,-0.28),Vector3(0.36,0.96,-0.29)] if trio else [Vector3(0,1.16,0)]
			for p in centers:
				cube(n,Vector3(p.x,p.y*0.5,p.z),Vector3(width,p.y,width),hide)
				var front = p.z-width*0.5
				for side in [-1,1]:
					dot_eye(n,Vector3(p.x+side*width*0.21,p.y-width*0.31,front-0.008),width*0.125)
				cube(n,Vector3(p.x,p.y-width*0.54,front-0.073),Vector3(width*0.44,width*0.24,0.19),nose)
			for j in range(12):
				var angle = TAU*j/12.0
				var r = 0.8 if trio else 0.52
				var rock = cube(n,Vector3(sin(angle)*r,0.115,cos(angle)*r*0.9),Vector3(0.37,0.22+0.065*(j%3),0.35),earth.lightened(0.09*(j%3)))
				rock.rotation.y = angle
		69:
			var green = Color("#629f44") if not rare else Color("#c99b43")
			var head = Color("#efd14f") if not rare else Color("#e2bc3c")
			var root = Color("#936344")
			for side in [-1,1]:
				cube(n,Vector3(side*0.17,0.15,0.06),Vector3(0.105,0.44,0.12),root).rotation.z = side*0.89
				cube(n,Vector3(side*0.33,0.065,-0.06),Vector3(0.14,0.13,0.35),root)
				cube(n,Vector3(side*0.38,0.63,0.04),Vector3(0.83,0.12,0.41),green).rotation.z = side*0.42
				cube(n,Vector3(side*0.78,0.81,0.04),Vector3(0.23,0.11,0.2),green.lightened(0.08)).rotation.z = side*0.42
			cube(n,Vector3(0,0.71,0.05),Vector3(0.14,0.97,0.15),root)
			cube(n,Vector3(0,1.38,-0.08),Vector3(0.82,0.71,0.76),head)
			cube(n,Vector3(0,1.27,-0.55),Vector3(0.43,0.34,0.35),head)
			cube(n,Vector3(0,1.27,-0.76),Vector3(0.56,0.42,0.16),Color("#ef8294"))
			cube(n,Vector3(0,1.27,-0.845),Vector3(0.32,0.21,0.018),Color("#622c46"))
			for side in [-1,1]:
				dot_eye(n,Vector3(side*0.245,1.54,-0.47),0.105)
		74,75,76:
			var rock = Color("#958e82") if not rare else Color("#c89847")
			var shell = rock.darkened(0.35)
			var small = id == 74
			var armored = id == 76
			var h = 0.84 if small else 0.91
			var w = 1.0 if small else 1.33
			cube(n,Vector3(0,h,0.08),Vector3(w,w*0.88,w),shell if armored else rock)
			for side in [-1,1]:
				if not small:
					cube(n,Vector3(side*0.4,0.22,-0.04),Vector3(0.44,0.44,0.63),rock)
				var raised = 0.42 if small else -0.42
				cube(n,Vector3(side*(w*0.5+0.17),h,0),Vector3(0.53,0.28,0.31),rock)
				cube(n,Vector3(side*(w*0.5+0.45),h+raised*0.46,-0.05),Vector3(0.32,0.54,0.32),rock).rotation.z = side*(-0.35 if small else 0.3)
				cube(n,Vector3(side*(w*0.5+0.51),h+raised,-0.14),Vector3(0.44,0.43,0.49),rock.lightened(0.07))
				for j in range(3):
					cube(n,Vector3(side*(w*0.5+0.36+j*0.15),h+raised,-0.39),Vector3(0.13,0.23,0.09),rock)
				if id == 75:
					cube(n,Vector3(side*0.54,0.63,-0.58),Vector3(0.31,0.34,0.57),rock.darkened(0.13))
					cube(n,Vector3(side*0.46,0.55,-0.86),Vector3(0.34,0.31,0.32),rock)
				if armored:
					for z in [-0.39,0.15,0.69]:
						cube(n,Vector3(side*0.32,1.48,z),Vector3(0.62,0.35,0.49),shell.lightened(0.09)).rotation.z = -side*0.27
					cube(n,Vector3(side*0.51,1.03,-0.53),Vector3(0.39,0.64,0.27),shell.lightened(0.14))
				else:
					cube(n,Vector3(side*0.28,h+w*0.44,0.08),Vector3(w*0.41,0.24,w*0.6),rock.lightened(0.12)).rotation.z = -side*0.18
			var front = 0.08-w*0.5
			if armored:
				cube(n,Vector3(0,1.02,-0.71),Vector3(0.78,0.66,0.65),Color("#ad8961"))
				front = -1.035
			for side in [-1,1]:
				dot_eye(n,Vector3(side*0.21,h+0.18,front-0.012),0.12)
				cube(n,Vector3(side*0.22,h+0.306,front-0.036),Vector3(0.34,0.095,0.1),rock.darkened(0.23)).rotation.z = side*0.26
			cube(n,Vector3(0,h-0.04,front-0.01),Vector3(0.36,0.055,0.025),ink)
		82:
			for j in range(3):
				var unit = Node3D.new()
				quest_batch(unit,81,rare)
				var center = [Vector3(0,1.39,0),Vector3(-0.43,0.61,0.08),Vector3(0.43,0.61,0.08)][j]
				var tilt = [0.0,2.1,-2.1][j]
				for part in unit.get_children():
					unit.remove_child(part)
					n.add_child(part)
					part.position = center+(part.position-Vector3.UP*0.83).rotated(Vector3.BACK,tilt)*0.72
					part.rotate_z(tilt)
					part.scale *= 0.72
				unit.free()
		100:
			var red = Color("#df403a") if not rare else Color("#4685c5")
			for sign_y in [-1,1]:
				var tint = red if sign_y == 1 else Color("#f5f2ea")
				cube(n,Vector3(0,0.61+sign_y*0.22,0),Vector3(1.16,0.44,1.16),tint)
				cube(n,Vector3(0,0.61+sign_y*0.52,0),Vector3(0.86,0.19,0.86),tint)
			for side in [-1,1]:
				dot_eye(n,Vector3(side*0.26,0.73,-0.592),0.128)
				cube(n,Vector3(side*0.27,0.85,-0.591),Vector3(0.41,0.067,0.04),ink).rotation.z = side*0.34
		134:
			var blue = Color("#68c8dc") if not rare else Color("#ca87cb")
			var navy = Color("#375381") if not rare else Color("#6a428e")
			cube(n,Vector3(0,0.52,0.22),Vector3(0.74,0.61,1.15),blue)
			cube(n,Vector3(0,1.07,-0.39),Vector3(1.05,0.82,0.88),blue)
			quest_face(n,Vector3(0,1.07,-0.832),Vector2(1.05,0.82),id)
			cube(n,Vector3(0,1.61,-0.24),Vector3(0.14,0.49,0.43),navy).rotation.x = 0.39
			for j in range(6):
				cube(n,Vector3(0,0.83-j*0.052,0.15+j*0.2),Vector3(0.125,0.28,0.19),navy).rotation.x = 0.38
			for side in [-1,1]:
				for z in [-0.18,0.59]:
					cube(n,Vector3(side*0.235,0.18,z),Vector3(0.27,0.36,0.37),blue)
				for j in range(3):
					cube(n,Vector3(side*(0.53+j*0.13),1.23+j*0.09,-0.29),Vector3(0.17,0.52-j*0.1,0.17),cream).rotation.z = -side*0.24
				cube(n,Vector3(side*0.71,1.56,-0.31),Vector3(0.65,0.12,0.22),navy).rotation.z = side*0.47
				for j in range(3):
					cube(n,Vector3(side*(0.11+j*0.2),0.57+j*0.085,-0.54+j*0.12),Vector3(0.25,0.29,0.34),cream).rotation.z = side*0.42
				cube(n,Vector3(side*0.225,0.72,1.65),Vector3(0.63,0.16,0.37),blue).rotation.y = -side*0.52
			cube(n,Vector3(0,0.46,1.04),Vector3(0.37,0.31,0.73),blue)
			cube(n,Vector3(0,0.59,1.41),Vector3(0.26,0.25,0.48),blue).rotation.x = -0.62

func quest_basic(n: Node3D,id: int,rare: bool):
	var species = dex.get_species(id)
	var types: Array = species.get("types",[])
	var primary = str(types[0]).to_lower() if not types.is_empty() else "normal"
	var palette = {"normal":"#b5a18d","fire":"#e47c42","water":"#649ed0","grass":"#79ae58","electric":"#e6c64b","ice":"#a4d9df","fighting":"#b86c54","poison":"#a17ab4","ground":"#c4a06b","flying":"#a7a8d1","psychic":"#d987ac","bug":"#9eae50","rock":"#a59a83","ghost":"#786c9e","dragon":"#7787bf","dark":"#635b68","steel":"#aebac5","fairy":"#e1a9c6"}
	var c = Color(palette.get(primary,"#b5a18d"))
	var h = fmod(c.h+float(id%11)*0.009,1.0)
	if rare:
		h = fmod(h+0.19+float(id%5)*0.06,1.0)
	c = Color.from_hsv(h,c.s,c.v)
	var accent = c.lerp(Color("#fff0c5"),0.64)
	var dark = c.darkened(0.32)
	var speed = float(species.get("speed",60))
	var w = 1.0
	# A permutation of the dex index gives each generated mesh a stable profile.
	var code = (id*727)%1025
	var crown = code%5
	var span = int(code/5)%5
	var lift = int(code/25)%5
	var reach = int(code/125)%9
	w = 0.74+span*0.095
	var shape = (id+reach)%6
	if primary in ["water","dragon"] and id%3 == 0:
		shape = 3
	elif primary in ["ghost","psychic","steel"] and id%3 == 0:
		shape = 4
	elif "flying" in types:
		shape = 5
	var hy = 1.04
	var hz = -0.24
	match shape:
		0,1:
			hy = 0.75
			hz = -0.55
			cube(n,Vector3(0,0.48,0.23),Vector3(w,0.69,1.05),c)
			for side in [-1,1]:
				for z in [-0.3,0.57]:
					cube(n,Vector3(side*w*0.33,0.14,z),Vector3(0.29,0.28,0.4),dark)
			cube(n,Vector3(0,0.46,0.91),Vector3(0.26,0.25,0.55),c)
		2:
			cube(n,Vector3(0,0.48,0.1),Vector3(w,0.76,0.76),c)
			cube(n,Vector3(0,0.4,-0.285),Vector3(w*0.65,0.48,0.012),accent)
			for side in [-1,1]:
				cube(n,Vector3(side*w*0.32,0.13,-0.12),Vector3(0.36,0.26,0.45),c)
				cube(n,Vector3(side*w*0.6,0.53,-0.1),Vector3(0.25,0.43,0.3),c)
		3:
			hy = 0.92
			hz = -0.52
			for j in range(4):
				cube(n,Vector3(0,0.42+sin(j*0.7)*0.16,j*0.37),Vector3(w*(1.0-j*0.12),0.58,0.45),c)
			cube(n,Vector3(0,0.5,1.48),Vector3(0.25,0.55,0.35),accent)
		4:
			hy = 0.95
			hz = 0.0
			cube(n,Vector3(0,0.39,0.12),Vector3(w*0.65,0.45,0.64),dark)
		5:
			hy = 1.1
			cube(n,Vector3(0,0.55,0.18),Vector3(w*0.8,0.75,0.85),c)
			for side in [-1,1]:
				var wing = cube(n,Vector3(side*w*0.76,0.75,0.28),Vector3(w*0.85,0.17,0.7),accent)
				wing.rotation.z = side*0.22
				cube(n,Vector3(side*0.24,0.13,0),Vector3(0.24,0.26,0.4),dark)
	var head_w = w*0.85+0.34
	var length_z = 0.32+reach*0.085
	var ridge = 0.23+lift*0.085
	var base_y = 0.49 if shape != 4 else 0.4
	for side in [-1,1]:
		var fin = cube(n,Vector3(side*w*0.36,base_y,0.36+length_z*0.43),Vector3(0.21,0.25+lift*0.055,length_z),dark)
		fin.rotation.y = side*(0.1+span*0.09)
	match crown:
		0:
			cube(n,Vector3(0,hy+0.32+ridge*0.5,hz+0.15),Vector3(0.16,ridge,0.47),accent)
		1:
			for side in [-1,1]:
				cube(n,Vector3(side*head_w*0.44,hy+0.3+ridge*0.4,hz),Vector3(0.15,ridge,0.16),dark).rotation.z = -side*0.54
		2:
			for j in range(3):
				cube(n,Vector3((j-1)*0.23,hy+0.35+ridge*0.28,hz+0.12),Vector3(0.15,ridge*(1.0 if j==1 else 0.72),0.24),accent)
		3:
			cube(n,Vector3(0,hy+0.32,hz+0.15),Vector3(head_w+ridge,0.17,0.59),dark)
		4:
			for side in [-1,1]:
				cube(n,Vector3(side*(head_w*0.5+ridge*0.28),hy+0.05,hz+0.1),Vector3(ridge,0.22,0.43),accent).rotation.z = side*0.38
	cube(n,Vector3(0,hy,hz),Vector3(head_w,0.84,0.88),c)
	quest_face(n,Vector3(0,hy,hz-0.442),Vector2(head_w,0.84),id)
	if shape in [0,1,2]:
		for side in [-1,1]:
			var ear = cube(n,Vector3(side*head_w*0.35,hy+0.47,hz+0.08),Vector3(0.22,0.23+float(id%4)*0.07,0.24),c)
			ear.rotation.z = -side*0.16
	if primary == "grass":
		cube(n,Vector3(0,hy+0.47,hz),Vector3(0.55,0.18,0.37),Color("#4f8d49"))
	elif primary == "fire":
		cube(n,Vector3(0,hy+0.48,hz+0.1),Vector3(0.25,0.29,0.25),Color("#ef9a36"))
	elif primary in ["rock","steel","ice"]:
		for side in [-1,1]:
			cube(n,Vector3(side*head_w*0.46,hy+0.38,hz+0.1),Vector3(0.2,0.25,0.25),accent)
	elif primary == "water" and shape == 3:
		for side in [-1,1]:
			cube(n,Vector3(side*w*0.62,0.48,0.24),Vector3(0.36,0.16,0.48),accent)
	if speed > 100.0 and shape == 2:
		cube(n,Vector3(0,0.42,0.68),Vector3(0.19,0.19,0.65),accent)

var dot_mesh: BoxMesh

func dot_eye(parent: Node3D, center: Vector3, diameter: float, sideways: bool = false):
	if dot_mesh == null:
		dot_mesh = BoxMesh.new()
		var black = StandardMaterial3D.new()
		black.albedo_color = Color.BLACK
		black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dot_mesh.material = black
	var dot = MeshInstance3D.new()
	dot.mesh = dot_mesh
	dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dot.set_meta("dot_eye",true)
	parent.add_child(dot)
	dot.position = center
	dot.rotation = Vector3(0,0,PI/2) if sideways else Vector3(PI/2,0,0)
	dot.scale = Vector3(diameter,0.008,diameter)

# Only the mouth, nose and cheek markings use the face texture.
func quest_face(n: Node3D, p: Vector3, size: Vector2, kind: int):
	var q = QuadMesh.new()
	q.size = size
	var m = MeshInstance3D.new()
	m.mesh = q
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
	m.position = p+Vector3.FORWARD*0.004
	m.rotation.y = PI
	var diameter = clampf(size.y*0.16,0.105,0.15)
	if kind == 132:
		diameter = 0.085
	var rise = size.y*(0.16 if kind == 54 else 0.1)
	for side in [-1,1]:
		dot_eye(n,p+Vector3(side*size.x*0.27,rise,-0.012),diameter)
	if kind in [11,14]:
		m.free()
		return
	if face_cache.has(kind):
		m.material_override = face_cache[kind]
		return
	var img = Image.create(32,32,false,Image.FORMAT_RGBA8)
	img.fill(Color(0,0,0,0))
	var ink = Color("#28252b")
	if kind == 25:
		for x in [2,24]:
			img.fill_rect(Rect2i(x,19,6,5),Color("#e84b39"))
	if kind == 132:
		img.fill_rect(Rect2i(7,18,18,1),ink)
		for x in [6,25]:
			img.fill_rect(Rect2i(x,17,1,1),ink)
	elif kind in [25,133]:
		img.fill_rect(Rect2i(15,16,2,1),ink)
		for x in [12,17]:
			img.fill_rect(Rect2i(x,20,3,1),ink)
		img.fill_rect(Rect2i(15,19,2,1),ink)
	else:
		img.fill_rect(Rect2i(14,21,4,1),ink)
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.5
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	face_cache[kind] = mat
	m.material_override = mat

func quest_signature(n: Node3D,id: int,rare: bool):
	match id:
		1:
			var c = Color("#79b9a3") if not rare else Color("#9cbd64")
			var leaf = Color("#4b9252") if not rare else Color("#a2b34a")
			cube(n,Vector3(0,0.43,0.29),Vector3(1.08,0.67,1.26),c)
			cube(n,Vector3(0,0.66,-0.53),Vector3(1.28,0.91,0.96),c)
			quest_face(n,Vector3(0,0.66,-1.012),Vector2(1.28,0.91),1)
			for side in [-1,1]:
				cube(n,Vector3(side*0.43,1.18,-0.43),Vector3(0.31,0.24,0.35),c)
				for z in [-0.42,0.66]:
					cube(n,Vector3(side*0.4,0.14,z),Vector3(0.38,0.28,0.42),c)
				cube(n,Vector3(side*0.543,0.49,0.32),Vector3(0.005,0.19,0.25),c.darkened(0.3))
			cube(n,Vector3(0,1.02,0.52),Vector3(1.04,0.58,1.04),leaf)
			for side in [-1,1]:
				cube(n,Vector3(side*0.47,1.02,-1.014),Vector3(0.17,0.1,0.012),c.darkened(0.29))
				cube(n,Vector3(side*0.644,0.67,-0.41),Vector3(0.012,0.17,0.25),c.darkened(0.29))
				var fold = cube(n,Vector3(side*0.34,1.31,0.52),Vector3(0.32,0.3,0.79),leaf.darkened(0.08))
				fold.rotation.z = side*0.29
			var top = cube(n,Vector3(0,1.43,0.52),Vector3(0.69,0.36,0.69),leaf.lightened(0.08))
			top.rotation.y = PI/4
		25:
			var c = Color("#f8d34b") if not rare else Color("#eeb13c")
			var brown = Color("#80512d")
			cube(n,Vector3(0,0.42,0.13),Vector3(0.89,0.65,0.76),c)
			cube(n,Vector3(0,1.04,-0.13),Vector3(1.16,0.86,0.88),c)
			quest_face(n,Vector3(0,1.04,-0.572),Vector2(1.16,0.86),25)
			for side in [-1,1]:
				cube(n,Vector3(side*0.31,0.12,-0.11),Vector3(0.36,0.24,0.49),c)
				cube(n,Vector3(side*0.49,0.47,-0.16),Vector3(0.23,0.36,0.33),c)
				var ear = cube(n,Vector3(side*0.44,1.72,-0.09),Vector3(0.25,0.58,0.25),c)
				ear.rotation.z = -side*0.24
				var tip = cube(n,Vector3(side*0.53,2.02,-0.09),Vector3(0.25,0.18,0.25),Color("#40312a"))
				tip.rotation.z = -side*0.24
			for y in [0.36,0.56]:
				cube(n,Vector3(0,y,0.513),Vector3(0.64,0.11,0.004),brown)
			cube(n,Vector3(0,0.35,0.68),Vector3(0.24,0.2,0.4),brown)
			cube(n,Vector3(0.14,0.62,0.86),Vector3(0.25,0.55,0.18),c)
			cube(n,Vector3(0.36,0.87,0.86),Vector3(0.65,0.28,0.18),c)
			cube(n,Vector3(0.6,1.18,0.86),Vector3(0.59,0.45,0.18),c)
		845:
			var c = Color("#4277b3") if not rare else Color("#e68a35")
			var beak = Color("#e8b34b")
			cube(n,Vector3(0,0.54,0.25),Vector3(0.77,0.78,1.0),c)
			cube(n,Vector3(0,0.52,-0.253),Vector3(0.56,0.58,0.005),Color("#f2e9d4"))
			cube(n,Vector3(0,1.04,-0.17),Vector3(0.45,0.62,0.46),c)
			cube(n,Vector3(0,1.48,-0.28),Vector3(0.76,0.62,0.73),c)
			cube(n,Vector3(0,1.42,-0.87),Vector3(0.43,0.24,0.55),beak)
			cube(n,Vector3(0,1.37,-0.87),Vector3(0.44,0.03,0.56),beak.darkened(0.38))
			cube(n,Vector3(0,1.365,-1.15),Vector3(0.36,0.2,0.115),beak)
			for side in [-1,1]:
				dot_eye(n,Vector3(side*0.387,1.535,-0.475),0.135,true)
			cube(n,Vector3(0,1.89,-0.12),Vector3(0.28,0.24,0.4),c)
			cube(n,Vector3(0,0.55,0.94),Vector3(0.4,0.25,0.62),c.darkened(0.15))
			for side in [-1,1]:
				cube(n,Vector3(side*0.46,0.58,0.32),Vector3(0.23,0.62,0.89),c.darkened(0.1))
				cube(n,Vector3(side*0.25,0.12,-0.06),Vector3(0.31,0.24,0.49),beak)

func quest_batch(n: Node3D,id: int,rare: bool):
	var palette = {4:["#ee8848","#f3ce55"],7:["#80c6df","#83c9ae"],133:["#b77b46","#c8c5be"],10:["#83bd4b","#e7c54a"],11:["#83ad45","#db9841"],13:["#c99b62","#e1c64c"],14:["#e6c34c","#91ba54"],39:["#edb5ce","#e9b9cf"],54:["#f0cf56","#83c4e8"],129:["#e8753f","#e8c34c"],132:["#b995cb","#80bce1"],81:["#b9c5ca","#d6c8a4"]}
	var c = Color(palette[id][1 if rare else 0])
	var cream = Color("#fff0c5")
	var ink = Color("#29262c")
	match id:
		4,7,54:
			cube(n,Vector3(0,0.43,0.13),Vector3(0.79,0.68,0.78),c)
			cube(n,Vector3(0,1.03,-0.19),Vector3(1.05,0.85,0.88),c)
			quest_face(n,Vector3(0,1.03,-0.632),Vector2(1.05,0.85),id)
			for side in [-1,1]:
				cube(n,Vector3(side*0.29,0.13,-0.12),Vector3(0.36,0.26,0.48),c)
				cube(n,Vector3(side*0.47,0.51,-0.1),Vector3(0.24,0.42,0.32),c)
			if id == 4:
				cube(n,Vector3(0,0.43,-0.263),Vector3(0.54,0.52,0.008),cream)
				cube(n,Vector3(0,0.35,0.69),Vector3(0.33,0.29,0.65),c)
				cube(n,Vector3(0,0.58,0.98),Vector3(0.28,0.48,0.28),c)
				cube(n,Vector3(0,0.91,0.98),Vector3(0.39,0.38,0.36),Color("#ef582c"))
				cube(n,Vector3(0,0.94,1.166),Vector3(0.2,0.24,0.024),Color("#ffce48"))
				cube(n,Vector3(0,1.2,1.03),Vector3(0.15,0.19,0.17),Color("#ff9539")).rotation.x = 0.35
				cube(n,Vector3(0,1.12,0.98),Vector3(0.21,0.22,0.22),Color("#ffd34d"))
			elif id == 7:
				cube(n,Vector3(0,0.49,0.51),Vector3(0.94,0.83,0.48),cream)
				cube(n,Vector3(0,0.49,0.77),Vector3(0.8,0.7,0.18),Color("#97663e") if not rare else Color("#72974c"))
				var plate = Color("#af7a4c") if not rare else Color("#8faf65")
				cube(n,Vector3(0,0.56,0.875),Vector3(0.37,0.34,0.045),plate)
				for side in [-1,1]:
					cube(n,Vector3(side*0.303,0.55,0.868),Vector3(0.17,0.45,0.029),plate)
				cube(n,Vector3(0,0.43,-0.263),Vector3(0.57,0.55,0.008),cream)
				cube(n,Vector3(0,0.23,0.99),Vector3(0.37,0.35,0.42),c)
				cube(n,Vector3(0,0.47,1.14),Vector3(0.4,0.45,0.34),c)
			else:
				cube(n,Vector3(0,0.84,-0.72),Vector3(0.66,0.25,0.33),cream)
				for x in [-0.19,0.0,0.19]:
					cube(n,Vector3(x,1.55,-0.12),Vector3(0.1,0.24,0.12),ink)
				cube(n,Vector3(0,0.44,0.68),Vector3(0.28,0.3,0.4),c)
		133:
			cube(n,Vector3(0,0.48,0.24),Vector3(0.83,0.72,1.03),c)
			cube(n,Vector3(0,0.86,-0.46),Vector3(1.12,0.87,0.87),c)
			quest_face(n,Vector3(0,0.86,-0.897),Vector2(1.12,0.87),id)
			for side in [-1,1]:
				for z in [-0.32,0.57]:
					cube(n,Vector3(side*0.3,0.14,z),Vector3(0.32,0.28,0.4),c)
				var ear = cube(n,Vector3(side*0.42,1.61,-0.38),Vector3(0.3,0.68,0.27),c)
				ear.rotation.z = -side*0.2
				var inner = cube(n,Vector3(side*0.42,1.61,-0.518),Vector3(0.16,0.46,0.006),Color("#674733"))
				inner.rotation.z = -side*0.2
			cube(n,Vector3(0,0.52,-0.19),Vector3(1.02,0.47,0.48),cream)
			for side in [-1,1]:
				cube(n,Vector3(side*0.46,0.52,-0.25),Vector3(0.32,0.31,0.55),cream).rotation.z = side*0.38
			cube(n,Vector3(0,0.36,-0.47),Vector3(0.39,0.32,0.28),cream).rotation.z = PI/4
			var tail = cube(n,Vector3(0,0.91,0.94),Vector3(0.49,0.8,0.49),c)
			tail.rotation.x = 0.42
			var tip = cube(n,Vector3(0,1.26,1.1),Vector3(0.49,0.27,0.49),cream)
			tip.rotation.x = 0.42
		10,13:
			for j in range(3):
				cube(n,Vector3(0,0.32,0.1+j*0.39),Vector3(0.58-j*0.07,0.56-j*0.07,0.44),c)
			cube(n,Vector3(0,0.65,-0.39),Vector3(0.84,0.8,0.74),c)
			quest_face(n,Vector3(0,0.65,-0.762),Vector2(0.84,0.8),id)
			for side in [-1,1]:
				for j in range(3):
					cube(n,Vector3(side*0.23,0.1,0.1+j*0.39),Vector3(0.22,0.2,0.22),cream)
			if id == 10:
				for side in [-1,1]:
					for j in range(2):
						cube(n,Vector3(side*(0.293-j*0.035),0.35,0.1+j*0.39),Vector3(0.018,0.16,0.17),Color("#f4cf56"))
					cube(n,Vector3(side*0.17,1.38,-0.53),Vector3(0.13,0.22,0.14),Color("#e65b48")).rotation.z = -side*0.32
				cube(n,Vector3(0,1.12,-0.39),Vector3(0.19,0.28,0.2),Color("#e65b48"))
				cube(n,Vector3(0,1.28,-0.5),Vector3(0.44,0.15,0.18),Color("#e65b48"))
			else:
				cube(n,Vector3(0,1.35,-0.39),Vector3(0.13,0.18,0.13),cream)
				cube(n,Vector3(0,1.14,-0.39),Vector3(0.23,0.35,0.23),cream)
				cube(n,Vector3(0,0.48,-0.77),Vector3(0.28,0.23,0.17),Color("#df8b9c"))
				cube(n,Vector3(0,0.35,1.24),Vector3(0.19,0.19,0.32),cream)
		11,14:
			cube(n,Vector3(0,0.54,0),Vector3(0.72,1.08,0.66),c)
			cube(n,Vector3(0,1.16,-0.08),Vector3(0.49,0.36,0.5),c)
			quest_face(n,Vector3(0,0.86,-0.333),Vector2(0.72,0.52),id)
			for side in [-1,1]:
				var fold = cube(n,Vector3(side*0.28,0.52,-0.24),Vector3(0.19,0.62,0.19),c.darkened(0.14))
				fold.rotation.z = side*0.3
			if id == 11:
				cube(n,Vector3(0,1.23,0.18),Vector3(0.46,0.26,0.55),c).rotation.x = -0.35
				for side in [-1,1]:
					cube(n,Vector3(side*0.39,0.62,0.08),Vector3(0.19,0.31,0.46),c.darkened(0.08)).rotation.x = 0.5
			else:
				for side in [-1,1]:
					cube(n,Vector3(side*0.21,1.33,0),Vector3(0.18,0.38,0.19),c).rotation.z = -side*0.24
				for j in range(3):
					cube(n,Vector3(0,0.22+j*0.17,0.33),Vector3(0.5,0.045,0.06),c.darkened(0.22))
		39,132:
			cube(n,Vector3(0,0.57,0),Vector3(1.12,0.95,0.94),c)
			quest_face(n,Vector3(0,0.57,-0.472),Vector2(1.12,0.95),id)
			for side in [-1,1]:
				cube(n,Vector3(side*0.36,0.12,-0.19),Vector3(0.35,0.24,0.46),c)
				cube(n,Vector3(side*0.59,0.45,0.02),Vector3(0.23,0.32,0.4),c)
				if id == 39:
					cube(n,Vector3(side*0.4,1.16,0),Vector3(0.29,0.3,0.3),c)
					cube(n,Vector3(side*0.4,1.16,-0.152),Vector3(0.16,0.16,0.004),ink)
			if id == 39:
				cube(n,Vector3(0,1.09,-0.33),Vector3(0.35,0.22,0.35),c)
		129:
			cube(n,Vector3(0,0.63,0),Vector3(0.62,0.85,1.12),c)
			cube(n,Vector3(0,0.61,-0.702),Vector3(0.22,0.15,0.02),Color("#733c4e"))
			for side in [-1,1]:
				cube(n,Vector3(side*0.28,0.53,-0.62),Vector3(0.42,0.055,0.07),Color("#e7c04a")).rotation.z = -side*0.4
				cube(n,Vector3(0,1.34,side*0.19),Vector3(0.19,0.3,0.14),Color("#e7c04a")).rotation.x = side*0.32
			cube(n,Vector3(0,0.61,-0.62),Vector3(0.36,0.29,0.15),Color("#e9b0a0"))
			for side in [-1,1]:
				dot_eye(n,Vector3(side*0.318,0.82,-0.34),0.145,true)
				cube(n,Vector3(side*0.48,0.55,0.1),Vector3(0.33,0.35,0.47),cream)
			cube(n,Vector3(0,1.19,0.03),Vector3(0.28,0.32,0.54),Color("#e7c04a"))
			cube(n,Vector3(0,0.64,0.79),Vector3(0.25,0.68,0.4),cream)
		81:
			cube(n,Vector3(0,0.83,0),Vector3(0.88,0.88,0.88),c)
			dot_eye(n,Vector3(0,0.83,-0.449),0.245)
			cube(n,Vector3(0,1.38,0),Vector3(0.23,0.24,0.23),c.darkened(0.2))
			cube(n,Vector3(0,1.53,0),Vector3(0.42,0.11,0.36),c.darkened(0.1))
			cube(n,Vector3(0,1.59,0),Vector3(0.4,0.012,0.06),ink)
			for side in [-1,1]:
				cube(n,Vector3(side*0.31,0.52,-0.45),Vector3(0.14,0.14,0.1),c.darkened(0.18))
				cube(n,Vector3(side*0.31,0.52,-0.506),Vector3(0.11,0.03,0.016),ink)
			for side in [-1,1]:
				cube(n,Vector3(side*0.65,0.83,0.05),Vector3(0.43,0.18,0.18),c.darkened(0.25))
				for z in [-0.19,0.29]:
					cube(n,Vector3(side*0.83,0.83,z),Vector3(0.2,0.28,0.34),Color("#d84a49") if z < 0 else Color("#487ac4"))

func quest_evolved(n: Node3D,id: int,rare: bool):
	var colors = {2:["#66b49e","#a6bd53"],3:["#529b91","#8da84b"],5:["#d95c42","#eac34e"],6:["#e88b40","#42434a"],8:["#859cdb","#a7a0d8"],9:["#578bc6","#8980bc"],12:["#a4a4cf","#e6a4bd"],15:["#e9bc43","#a7c64a"],94:["#78629d","#695e83"],143:["#365c67","#304d86"],130:["#4788c4","#d94b42"],150:["#d7d4df","#d7d4df"]}
	var c = Color(colors[id][1 if rare else 0])
	var cream = Color("#f4e5bb")
	var dark = Color("#302c39")
	match id:
		2,3:
			var large = id == 3
			var w = 1.5 if large else 1.12
			cube(n,Vector3(0,0.53,0.22),Vector3(w,0.86,1.43),c)
			cube(n,Vector3(0,0.72,-0.65),Vector3(w,0.84,0.93),c)
			quest_face(n,Vector3(0,0.72,-1.117),Vector2(w,0.84),1)
			for side in [-1,1]:
				cube(n,Vector3(side*w*0.34,1.21,-0.57),Vector3(0.29,0.26,0.32),c)
				for z in [-0.43,0.65]:
					cube(n,Vector3(side*w*0.36,0.19,z),Vector3(0.44,0.38,0.48),c)
			var leaf = Color("#398653") if not rare else Color("#8eab44")
			for j in range(4):
				var a = j*PI/2.0+PI/4
				var l = cube(n,Vector3(sin(a)*0.55,1.12,0.35+cos(a)*0.55),Vector3(0.49,0.16,0.93),leaf)
				l.rotation.y = a
			var flower = Color("#d95d82") if not rare else Color("#e6c451")
			if large:
				cube(n,Vector3(0,1.46,0.35),Vector3(0.31,0.64,0.31),Color("#85613e"))
				for j in range(5):
					var a = j*TAU/5.0
					var petal = cube(n,Vector3(sin(a)*0.54,1.83,0.35+cos(a)*0.54),Vector3(0.58,0.23,0.72),flower)
					petal.rotation.y = a
				cube(n,Vector3(0,1.99,0.35),Vector3(0.45,0.25,0.45),Color("#edcf63"))
			else:
				cube(n,Vector3(0,1.44,0.35),Vector3(0.72,0.63,0.72),flower)
				cube(n,Vector3(0,1.85,0.35),Vector3(0.39,0.25,0.39),flower)
		5,6,8,9,150:
			var tall = id in [6,150]
			var hy = 1.4 if tall else 1.15
			cube(n,Vector3(0,0.55,0.12),Vector3(0.92,0.88,0.85),c)
			cube(n,Vector3(0,hy,-0.15),Vector3(1.03,0.73,0.84),c)
			quest_face(n,Vector3(0,hy,-0.572),Vector2(1.03,0.73),id)
			for side in [-1,1]:
				cube(n,Vector3(side*0.34,0.16,-0.1),Vector3(0.42,0.32,0.58),c)
				cube(n,Vector3(side*0.56,0.68,-0.12),Vector3(0.29,0.55,0.35),c)
			if id in [5,6]:
				cube(n,Vector3(0,hy-0.18,-0.64),Vector3(0.7,0.3,0.28),c)
				cube(n,Vector3(0,0.53,-0.308),Vector3(0.59,0.68,0.005),cream)
				cube(n,Vector3(0,0.36,0.8),Vector3(0.35,0.32,0.76),c)
				cube(n,Vector3(0,0.62,1.13),Vector3(0.28,0.49,0.29),c)
				cube(n,Vector3(0,0.99,1.13),Vector3(0.38,0.39,0.35),Color("#ef572d"))
				cube(n,Vector3(0,1.22,1.13),Vector3(0.2,0.22,0.2),Color("#ffd34b"))
				for side in [-1,1]:
					cube(n,Vector3(side*0.32,hy+0.47,0.02),Vector3(0.2,0.31,0.25),c)
					if id == 6:
						var wing = cube(n,Vector3(side*0.94,1.23,0.48),Vector3(0.95,0.8,0.14),c)
						wing.rotation.z = side*0.32
						var membrane = cube(n,Vector3(side*0.94,1.23,0.395),Vector3(0.72,0.55,0.025),Color("#398b98") if not rare else Color("#b74543"))
						membrane.rotation.z = side*0.32
			elif id in [8,9]:
				cube(n,Vector3(0,0.57,0.55),Vector3(1.13,1.02,0.55),cream)
				cube(n,Vector3(0,0.57,0.86),Vector3(0.94,0.84,0.22),Color("#94603d") if not rare else Color("#71934e"))
				cube(n,Vector3(0,0.54,-0.308),Vector3(0.64,0.67,0.005),cream)
				for side in [-1,1]:
					if id == 9:
						cube(n,Vector3(side*0.4,1.08,0.55),Vector3(0.28,0.3,0.82),Color("#a7b5c1"))
						cube(n,Vector3(side*0.4,1.08,0.137),Vector3(0.16,0.16,0.005),dark)
					else:
						var ear = cube(n,Vector3(side*0.54,hy+0.33,0),Vector3(0.26,0.58,0.28),Color("#c5c7ed"))
						ear.rotation.z = -side*0.35
				if id == 8:
					cube(n,Vector3(0,0.66,1.15),Vector3(0.44,0.9,0.35),Color("#c5c7ed"))
			else:
				var purple = Color("#9569b3") if not rare else Color("#82b75d")
				cube(n,Vector3(0,0.48,-0.308),Vector3(0.62,0.6,0.005),purple)
				for side in [-1,1]:
					cube(n,Vector3(side*0.34,hy+0.44,0),Vector3(0.2,0.28,0.24),c)
				cube(n,Vector3(0,0.37,0.79),Vector3(0.36,0.34,0.65),purple)
				cube(n,Vector3(0.25,0.65,1.07),Vector3(0.7,0.31,0.31),purple)
				cube(n,Vector3(0.55,1.03,1.07),Vector3(0.31,0.67,0.31),purple)
		12,15:
			cube(n,Vector3(0,0.85,0.1),Vector3(0.49,0.88,0.56),c)
			cube(n,Vector3(0,1.38,-0.12),Vector3(0.73,0.58,0.62),c)
			quest_face(n,Vector3(0,1.38,-0.432),Vector2(0.73,0.58),id)
			for side in [-1,1]:
				var wing = cube(n,Vector3(side*0.75,1.12,0.31),Vector3(1.05,0.92,0.12),Color("#eee8dc") if id == 12 else Color("#d4e5ed"))
				wing.rotation.z = side*0.25
				cube(n,Vector3(side*0.51,0.61,0.33),Vector3(0.7,0.49,0.12),Color("#eee8dc"))
				cube(n,Vector3(side*0.23,1.78,0),Vector3(0.12,0.35,0.12),dark)
				if id == 15:
					cube(n,Vector3(side*0.59,0.79,-0.25),Vector3(0.24,0.24,0.91),cream)
			if id == 15:
				cube(n,Vector3(0,0.62,0.395),Vector3(0.49,0.22,0.005),dark)
				cube(n,Vector3(0,0.53,0.63),Vector3(0.28,0.28,0.55),cream)
			else:
				for side in [-1,1]:
					cube(n,Vector3(side*0.18,1.4,-0.435),Vector3(0.19,0.24,0.005),Color("#c74e72"))
		94,143:
			var w = 1.48 if id == 143 else 1.15
			cube(n,Vector3(0,0.65,0.05),Vector3(w,1.13,0.95),c)
			cube(n,Vector3(0,1.37,-0.09),Vector3(w,0.76,0.82),c)
			for side in [-1,1]:
				cube(n,Vector3(side*w*0.35,0.17,-0.19),Vector3(0.45,0.34,0.55),c)
				cube(n,Vector3(side*w*0.58,0.76,0),Vector3(0.35,0.53,0.44),c)
				cube(n,Vector3(side*w*0.35,1.88,0),Vector3(0.28,0.3,0.3),c)
			if id == 143:
				cube(n,Vector3(0,0.68,-0.427),Vector3(1.05,0.91,0.005),cream)
				cube(n,Vector3(0,1.36,-0.502),Vector3(1.07,0.57,0.005),cream)
				for side in [-1,1]:
					dot_eye(n,Vector3(side*0.28,1.45,-0.513),0.132)
				cube(n,Vector3(0,1.24,-0.506),Vector3(0.19,0.04,0.005),dark)
			else:
				for side in [-1,1]:
					dot_eye(n,Vector3(side*0.29,1.47,-0.51),0.16)
				cube(n,Vector3(0,1.18,-0.502),Vector3(0.78,0.2,0.005),cream)
				for x in [-0.23,0.0,0.23]:
					cube(n,Vector3(x,1.18,-0.506),Vector3(0.018,0.2,0.005),dark)
				for j in range(3):
					cube(n,Vector3(0,1.7-j*0.36,0.57),Vector3(0.28,0.28,0.38),c)
		130:
			for j in range(5):
				var y = 0.36+sin(j*0.72)*0.43
				cube(n,Vector3(0,y,0.1+j*0.43),Vector3(0.69,0.67,0.52),c)
				cube(n,Vector3(0,y-0.18,0.1+j*0.43),Vector3(0.53,0.34,0.53),cream)
			cube(n,Vector3(0,0.98,-0.13),Vector3(0.75,0.95,0.65),c)
			cube(n,Vector3(0,1.62,-0.37),Vector3(1.05,0.73,0.9),c)
			cube(n,Vector3(0,1.47,-0.87),Vector3(0.79,0.36,0.14),Color("#703744"))
			cube(n,Vector3(0,1.25,-0.77),Vector3(0.83,0.18,0.42),cream)
			for side in [-1,1]:
				dot_eye(n,Vector3(side*0.32,1.78,-0.83),0.135)
				cube(n,Vector3(side*0.63,1.62,-0.2),Vector3(0.37,0.54,0.17),cream)
				cube(n,Vector3(side*0.38,1.28,-0.75),Vector3(0.12,0.26,0.12),cream)
			cube(n,Vector3(0,2.1,-0.3),Vector3(0.24,0.36,0.35),c)
			for side in [-1,1]:
				cube(n,Vector3(side*0.22,2.09,-0.3),Vector3(0.18,0.53,0.25),c).rotation.z = -side*0.56
				cube(n,Vector3(side*0.27,1.57,-0.957),Vector3(0.09,0.19,0.09),cream)
			for j in range(1,5):
				var ridge = 0.75+sin(j*0.72)*0.43
				cube(n,Vector3(0,ridge,0.1+j*0.43),Vector3(0.15,0.3,0.24),cream).rotation.x = 0.42
			cube(n,Vector3(0,0.61,2.22),Vector3(0.3,0.76,0.39),cream)

func quest_kanto_next(n: Node3D,id: int,rare: bool):
	var palettes = {16:["#a98253","#b7a65b"],17:["#a98253","#b9a35c"],18:["#b58c51","#c5ac55"],19:["#9870b0","#a7a44b"],20:["#b28a51","#bd6650"],21:["#a67a51","#b5a34d"],22:["#a47742","#a49a4b"],23:["#a17bb6","#a7b84c"],24:["#9573ae","#d3b54e"],26:["#df9c43","#d6ad55"]}
	var c = Color(palettes[id][1 if rare else 0])
	var cream = Color("#ead6a5")
	var ink = Color("#302934")
	match id:
		16,17,18,21,22:
			var big = id in [18,22]
			var w = 0.92 if big else 0.7
			var h = 1.13 if big else 0.87
			var beak = Color("#d9a47b")
			cube(n,Vector3(0,0.49,0.18),Vector3(w,0.69,1.0 if big else 0.78),c)
			cube(n,Vector3(0,0.48,-0.225),Vector3(w*0.67,0.49,0.006),cream)
			cube(n,Vector3(0,h,-0.31),Vector3(w,0.68,0.7),c)
			cube(n,Vector3(0,h-0.15,-0.78),Vector3(0.29,0.21,0.47 if id == 22 else 0.25),beak)
			for side in [-1,1]:
				dot_eye(n,Vector3(side*w*0.28,h+0.06,-0.669),0.123)
				cube(n,Vector3(side*w*0.3,0.11,-0.04),Vector3(0.25,0.22,0.39),beak)
				var wing = cube(n,Vector3(side*w*0.52,0.55,0.23),Vector3(0.25,0.51,0.79),Color("#765037") if id < 21 else Color("#a74e42"))
				wing.rotation.x = -0.12
			cube(n,Vector3(0,0.53,0.87),Vector3(0.43,0.19,0.66 if big else 0.43),Color("#765037"))
			if id in [17,18]:
				cube(n,Vector3(0,h+0.42,-0.12),Vector3(0.37,0.24,0.48),Color("#c94c43"))
				if id == 18:
					cube(n,Vector3(0,h+0.36,0.35),Vector3(0.28,0.19,0.72),Color("#e5c04e"))
			elif id in [21,22]:
				for x in [-0.22,0.0,0.22]:
					cube(n,Vector3(x,h+0.4,-0.12),Vector3(0.16,0.25,0.25),c.darkened(0.2))
				if id == 22:
					cube(n,Vector3(0,0.81,-0.25),Vector3(0.43,0.56,0.42),cream)
					cube(n,Vector3(0,h+0.53,-0.2),Vector3(0.22,0.25,0.24),Color("#c84c42"))
		19,20:
			var w = 0.78 if id == 19 else 1.0
			cube(n,Vector3(0,0.43,0.26),Vector3(w,0.67,1.0),c)
			cube(n,Vector3(0,0.73,-0.39),Vector3(w+0.12,0.72,0.75),c)
			quest_face(n,Vector3(0,0.73,-0.767),Vector2(w+0.12,0.72),id)
			cube(n,Vector3(0,0.53,-0.82),Vector3(0.49,0.28,0.2),cream)
			cube(n,Vector3(0,0.37,-0.91),Vector3(0.22,0.19,0.09),Color.WHITE)
			cube(n,Vector3(0,0.63,-0.925),Vector3(0.15,0.12,0.06),ink)
			for side in [-1,1]:
				cube(n,Vector3(side*w*0.42,1.12,-0.28),Vector3(0.29,0.35,0.25),c)
				cube(n,Vector3(side*w*0.42,1.12,-0.407),Vector3(0.16,0.2,0.005),Color("#d69baf"))
				for z in [-0.25,0.57]:
					cube(n,Vector3(side*w*0.36,0.13,z),Vector3(0.29,0.26,0.39),c)
				if id == 20:
					cube(n,Vector3(side*0.42,0.55,-0.82),Vector3(0.39,0.06,0.06),cream)
			cube(n,Vector3(0,0.42,0.94),Vector3(0.16,0.16,0.62),c)
			cube(n,Vector3(0,0.73,1.2),Vector3(0.16,0.63,0.16),c)
			cube(n,Vector3(0.23,1.0,1.2),Vector3(0.46,0.16,0.16),c)
		23,24:
			for j in range(4):
				var a = j*PI/2.0
				cube(n,Vector3(sin(a)*0.43,0.25,0.4+cos(a)*0.43),Vector3(0.55,0.5,0.55),c)
			cube(n,Vector3(0,0.82,-0.16),Vector3(0.48,0.95,0.48),c)
			if id == 24:
				cube(n,Vector3(0,1.12,-0.13),Vector3(1.28,0.86,0.37),c)
				for side in [-1,1]:
					cube(n,Vector3(side*0.36,1.25,-0.32),Vector3(0.25,0.19,0.005),Color("#dcae4e"))
					cube(n,Vector3(side*0.36,1.25,-0.325),Vector3(0.12,0.13,0.005),ink)
				cube(n,Vector3(0,0.91,-0.32),Vector3(0.55,0.18,0.005),Color("#c65356"))
			cube(n,Vector3(0,1.48,-0.27),Vector3(0.79,0.57,0.66),c)
			quest_face(n,Vector3(0,1.48,-0.602),Vector2(0.79,0.57),id)
			cube(n,Vector3(0,0.63,-0.402),Vector3(0.43,0.18,0.005),cream)
			cube(n,Vector3(0.75,0.28,0.78),Vector3(0.48,0.27,0.27),cream if id == 23 else c)
		26:
			cube(n,Vector3(0,0.51,0.12),Vector3(1.0,0.83,0.86),c)
			cube(n,Vector3(0,1.2,-0.14),Vector3(1.16,0.83,0.86),c)
			quest_face(n,Vector3(0,1.2,-0.572),Vector2(1.16,0.83),id)
			cube(n,Vector3(0,0.5,-0.312),Vector3(0.65,0.64,0.005),cream)
			for side in [-1,1]:
				cube(n,Vector3(side*0.4,1.03,-0.574),Vector3(0.23,0.18,0.005),Color("#eac447"))
				cube(n,Vector3(side*0.32,0.13,-0.13),Vector3(0.43,0.26,0.55),Color("#815638"))
				cube(n,Vector3(side*0.58,0.62,-0.1),Vector3(0.26,0.39,0.35),c)
				var ear = cube(n,Vector3(side*0.59,1.76,0),Vector3(0.34,0.57,0.25),Color("#815638"))
				ear.rotation.z = -side*0.55
			cube(n,Vector3(0,0.38,0.86),Vector3(0.13,0.13,0.71),Color("#815638"))
			cube(n,Vector3(0.15,0.38,1.15),Vector3(0.39,0.13,0.13),Color("#815638"))
			cube(n,Vector3(0.3,0.71,1.15),Vector3(0.13,0.72,0.13),Color("#815638"))
			cube(n,Vector3(0.57,1.04,1.15),Vector3(0.67,0.13,0.13),Color("#815638"))
			cube(n,Vector3(0.83,1.32,1.15),Vector3(0.48,0.58,0.19),Color("#efc64a")).rotation.z = -0.34

func quest_voxel(n: Node3D,id: int,rare: bool):
	var colors = {1:["#64b5a2","#8fc15b"],4:["#ed8947","#f5ce56"],7:["#77c5df","#80c8ad"],25:["#f5d443","#e9a83b"],133:["#b87945","#c4c0b7"],845:["#477bb8","#e68b35"]}
	var c = Color(colors[id][1 if rare else 0])
	var cream = Color("#fff0c4")
	var four = id in [1,133]
	var head_y = 0.83 if four else 1.19
	var head_z = -0.48 if four else -0.18
	cube(n,Vector3(0,0.55,0.22),Vector3(0.95,0.85,1.15) if four else Vector3(0.78,0.72,0.75),c)
	cube(n,Vector3(0,head_y,head_z),Vector3(1.18,0.94,0.94),c)
	for side in [-1,1]:
		cube(n,Vector3(side*0.3,0.18,-0.32 if four else -0.13),Vector3(0.36,0.36,0.5),c)
		if four:
			cube(n,Vector3(side*0.3,0.18,0.65),Vector3(0.36,0.36,0.5),c)
		else:
			cube(n,Vector3(side*0.52,0.65,0.03),Vector3(0.25,0.5,0.35),c)
		var eye = Color("#a63242") if id == 1 else Color("#24212a")
		cube(n,Vector3(side*0.31,head_y+0.07,head_z-0.471),Vector3(0.18,0.24,0.002),eye)

		if id in [1,25,133]:
			var h = 0.18 if id == 1 else (0.65 if id == 25 else 0.48)
			cube(n,Vector3(side*0.39,head_y+0.47+h/2,head_z),Vector3(0.24,h,0.24),c)
			if id != 1:
				cube(n,Vector3(side*0.39,head_y+0.47+h*0.82,head_z-0.01),Vector3(0.242,h*0.36,0.242),Color("#392d2c") if id == 25 else c.darkened(0.4))
		if id == 25:
			cube(n,Vector3(side*0.43,head_y-0.17,head_z-0.472),Vector3(0.21,0.17,0.003),Color("#e94c38"))
		if id == 1:
			cube(n,Vector3(side*0.48,0.65,0.3),Vector3(0.02,0.2,0.24),c.darkened(0.25))
	cube(n,Vector3(0,head_y-0.23,head_z-0.472),Vector3(0.18,0.035,0.003),Color("#49332d"))
	match id:
		1:
			var green = Color("#438d49") if not rare else Color("#80a93a")
			cube(n,Vector3(0,1.12,0.46),Vector3(1.04,0.55,1.0),green)
			cube(n,Vector3(0,1.48,0.46),Vector3(0.76,0.3,0.74),green.lightened(0.1))
			cube(n,Vector3(0,1.71,0.46),Vector3(0.4,0.2,0.4),green)
		4:
			cube(n,Vector3(0,0.58,-0.17),Vector3(0.57,0.65,0.08),cream)
			cube(n,Vector3(0,0.45,0.72),Vector3(0.34,0.34,0.75),c)
			cube(n,Vector3(0,0.72,1.08),Vector3(0.28,0.6,0.3),c)
			cube(n,Vector3(0,1.08,1.08),Vector3(0.42,0.45,0.4),Color("#f45b25"))
			cube(n,Vector3(0,1.3,1.08),Vector3(0.23,0.27,0.23),Color("#ffcf42"))
		7:
			cube(n,Vector3(0,0.65,0.54),Vector3(1.0,1.0,0.55),cream)
			cube(n,Vector3(0,0.68,0.83),Vector3(0.83,0.84,0.22),Color("#95623d") if not rare else Color("#719348"))
			cube(n,Vector3(0,0.58,-0.17),Vector3(0.57,0.65,0.08),cream)
			cube(n,Vector3(0,0.26,1.02),Vector3(0.35,0.35,0.45),c)
			cube(n,Vector3(0,0.51,1.23),Vector3(0.35,0.5,0.35),c)
		25:
			cube(n,Vector3(0,0.48,0.65),Vector3(0.3,0.22,0.55),Color("#87532e"))
			cube(n,Vector3(0,0.79,0.89),Vector3(0.3,0.65,0.22),c)
			cube(n,Vector3(0.25,1.13,0.89),Vector3(0.78,0.3,0.23),c)
			cube(n,Vector3(0,0.7,0.6),Vector3(0.7,0.13,0.035),Color("#87532e"))
		133:
			cube(n,Vector3(0,0.64,-0.13),Vector3(1.1,0.45,0.55),cream)
			cube(n,Vector3(0,0.76,1.03),Vector3(0.52,0.62,0.65),c)
			cube(n,Vector3(0,1.06,1.23),Vector3(0.45,0.35,0.4),cream)
		845:
			cube(n,Vector3(0,0.61,-0.17),Vector3(0.62,0.65,0.09),Color("#f6f0dc"))
			cube(n,Vector3(0,1.10,-0.88),Vector3(0.43,0.24,0.48),Color("#e9b33f"))
			cube(n,Vector3(0,1.78,-0.02),Vector3(0.33,0.3,0.48),c)
			cube(n,Vector3(0,0.57,0.72),Vector3(0.42,0.27,0.7),c.darkened(0.18))
			for side in [-1,1]:
				cube(n,Vector3(side*0.62,0.68,0.18),Vector3(0.32,0.65,0.82),c.darkened(0.12))
				cube(n,Vector3(side*0.3,0.13,-0.13),Vector3(0.36,0.25,0.52),Color("#d9a33b"))

# Preview meshes use flattened, faceted surfaces and inset face patches.
func sculpt(n: Node3D,p: Vector3,d: Vector3,c: Color,rot: Vector3 = Vector3.ZERO):
	var m = MeshInstance3D.new()
	var shape = BoxMesh.new()
	m.mesh = shape
	var mat = StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = 0.32
	m.material_override = mat
	n.add_child(m)
	m.position = p
	m.scale = d
	m.rotation = rot
	return m

func wedge(n: Node3D,p: Vector3,d: Vector3,c: Color,rot: Vector3 = Vector3.ZERO):
	var m = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.radial_segments = 4
	mesh.top_radius = 0.04
	mesh.bottom_radius = 0.5
	mesh.height = 1.0
	m.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = 0.32
	m.material_override = mat
	n.add_child(m)
	m.position = p
	m.scale = d
	m.rotation = rot
	return m

func rumble_fox(n: Node3D,id: int,rare: bool):
	var palette = {133:["#a65b25","#b8b4ad"],135:["#f3d127","#a8cb38"],197:["#202126","#202126"],700:["#f3e8e1","#b5e3ed"]}
	var c = Color(palette[id][1 if rare else 0])
	var accent = Color("#f3e3b5") if id == 133 else Color("#f8f7ee")
	var marking = Color("#54bce8") if rare else Color("#e9d82e")
	var pink = Color("#77c5e9") if rare else Color("#e98fae")
	sculpt(n,Vector3(0,0.48,0.35),Vector3(0.95,0.85,1.25),c)
	sculpt(n,Vector3(0,1.16,-0.32),Vector3(1.5,1.28,1.32),c)
	for side in [-1,1]:
		for z in [-0.12,0.75]:
			wedge(n,Vector3(side*0.33,0.22,z),Vector3(0.45,0.5,0.52),c,Vector3(PI,0,0))
		var ear = wedge(n,Vector3(side*0.57,2.0,-0.24),Vector3(0.48,1.15,0.32),pink if id == 700 else c,Vector3(0,0,-side*0.48))
		wedge(n,Vector3(side*0.57,2.0,-0.41),Vector3(0.28,0.83,0.08),Color("#315d8b") if id == 700 else Color("#16151a"),ear.rotation)
		dot_eye(n,Vector3(side*0.39,1.16,-0.99),0.18)
		if id in [133,135]:
			wedge(n,Vector3(side*0.38,0.65,-0.24),Vector3(0.55,0.55,0.5),accent,Vector3(PI,0,side*0.5))
		if id == 197:
			sculpt(n,Vector3(side*0.47,0.43,0.35),Vector3(0.07,0.28,0.26),marking)
		if id == 700:
			sculpt(n,Vector3(side*0.35,1.49,-0.76),Vector3(0.62,0.42,0.15),pink)
			wedge(n,Vector3(side*0.23,0.7,-0.54),Vector3(0.48,0.35,0.2),pink,Vector3(0,0,side*PI/2))
			for i in range(3):
				sculpt(n,Vector3(side*(0.4+i*0.23),0.65+i*0.28,-0.4+i*0.17),Vector3(0.4,0.2,0.18),Color.WHITE if i < 2 else pink,Vector3(0,0,side*0.65))
	sculpt(n,Vector3(0,0.98,-0.98),Vector3(0.12,0.08,0.05),Color("#252126"))
	var tail = wedge(n,Vector3(0,0.95,1.15),Vector3(0.72,1.15,0.65),c,Vector3(0.65,0,0))
	if id == 133:
		wedge(n,Vector3(0,1.32,1.4),Vector3(0.45,0.55,0.45),accent,tail.rotation)
	elif id == 135:
		for i in range(5):
			wedge(n,Vector3(sin(i*TAU/5.0)*0.4,0.82,0.8+cos(i*TAU/5.0)*0.35),Vector3(0.4,0.85,0.35),c,Vector3(0.8,0,i*0.7))
	elif id == 197:
		sculpt(n,Vector3(0,1.55,-0.88),Vector3(0.29,0.38,0.08),marking)
		sculpt(n,Vector3(0,1.55,-0.93),Vector3(0.15,0.24,0.035),c)
		sculpt(n,Vector3(0,1.05,1.24),Vector3(0.57,0.2,0.53),marking,tail.rotation)
	elif id == 700:
		wedge(n,Vector3(0,1.23,1.3),Vector3(0.55,0.7,0.45),pink,tail.rotation)

func preview_model(n: Node3D,id: int,rare: bool):
	var colors = {1:["#69b6a1","#9ac76d"],4:["#ef9a49","#e9c94c"],7:["#83c4d7","#8dcac1"],25:["#f5d34e","#eab348"],845:["#397db3","#e58b36"]}
	var c = Color(colors[id][1 if rare else 0])
	var cream = Color("#f6e2a8")
	var head_y = 1.05
	var head_z = -0.48
	if id == 1:
		sculpt(n,Vector3(0,0.55,0.2),Vector3(1.25,0.95,1.5),c)
		sculpt(n,Vector3(0,0.87,-0.5),Vector3(1.35,1.05,1.05),c)
		head_y = 0.98
		head_z = -0.98
		for side in [-1,1]:
			for z in [-0.45,0.5]:
				sculpt(n,Vector3(side*0.46,0.23,z),Vector3(0.45,0.46,0.5),c)
			tapered(n,Vector3(side*0.48,1.43,-0.45),0.02,0.22,0.48,c,Vector3(0,0,-side*0.3))
			sculpt(n,Vector3(side*0.55,0.75,-0.72),Vector3(0.15,0.18,0.09),c.darkened(0.25))
		var bulb = Color("#438b46") if not rare else Color("#a4b849")
		for i in range(5):
			var a = TAU*i/5.0
			sculpt(n,Vector3(sin(a)*0.25,1.13,0.4+cos(a)*0.25),Vector3(0.65,1.05,0.65),bulb,Vector3(cos(a)*0.25,0,sin(a)*0.25))
		tapered(n,Vector3(0,1.65,0.4),0.02,0.25,0.5,bulb)
	else:
		sculpt(n,Vector3(0,0.57,0.12),Vector3(0.95,1.02,0.9),c)
		sculpt(n,Vector3(0,1.25,-0.2),Vector3(1.15,0.98,0.95),c)
		head_y = 1.32
		head_z = -0.64
		for side in [-1,1]:
			sculpt(n,Vector3(side*0.31,0.16,-0.12),Vector3(0.42,0.32,0.55),c)
			sculpt(n,Vector3(side*0.48,0.67,-0.06),Vector3(0.28,0.58,0.34),c,Vector3(0,0,side*0.45))
		if id in [4,7,845]:
			sculpt(n,Vector3(0,0.57,-0.3),Vector3(0.7,0.82,0.16),Color.WHITE if id == 845 else cream)
		match id:
			4:
				sculpt(n,Vector3(0,1.08,-0.57),Vector3(0.85,0.4,0.5),c)
				tapered(n,Vector3(0,0.47,0.78),0.12,0.24,0.85,c,Vector3(1.1,0,0))
				sculpt(n,Vector3(0,0.77,1.14),Vector3(0.35,0.65,0.35),Color.ORANGE_RED)
				sculpt(n,Vector3(0,0.7,1.02),Vector3(0.2,0.38,0.22),Color.GOLD)
			7:
				sculpt(n,Vector3(0,0.65,0.45),Vector3(1.04,1.1,0.75),Color("#95633e") if not rare else Color("#6e9450"))
				sculpt(n,Vector3(0,0.65,0.28),Vector3(1.08,1.12,0.42),cream)
				sculpt(n,Vector3(0,0.42,0.98),Vector3(0.45,0.52,0.65),c)
			25:
				for side in [-1,1]:
					tapered(n,Vector3(side*0.43,1.99,-0.12),0.06,0.17,0.85,c,Vector3(0,0,-side*0.5))
					tapered(n,Vector3(side*0.59,2.29,-0.12),0.02,0.1,0.28,Color("#302b29"),Vector3(0,0,-side*0.5))
					sculpt(n,Vector3(side*0.44,1.1,-0.59),Vector3(0.25,0.24,0.09),Color("#d84936"))
				cube(n,Vector3(0.28,0.85,0.66),Vector3(0.23,0.7,0.14),c)
				cube(n,Vector3(0.48,1.17,0.66),Vector3(0.65,0.32,0.14),c)
				cube(n,Vector3(0.68,1.48,0.66),Vector3(0.35,0.65,0.14),c)
			845:
				sculpt(n,Vector3(0,1.13,-0.77),Vector3(0.38,0.28,0.85),Color("#e9b64d"))
				for side in [-1,1]:
					sculpt(n,Vector3(side*0.51,0.62,0.22),Vector3(0.22,0.78,0.8),c.darkened(0.12))
				tapered(n,Vector3(0,0.52,0.76),0.06,0.25,0.75,c,Vector3(1.1,0,0))
	for side in [-1,1]:
		var eye = Color("#9b343a") if id == 1 else Color("#252b35")
		sculpt(n,Vector3(side*0.32,head_y,head_z),Vector3(0.2,0.27,0.055),eye)
		sculpt(n,Vector3(side*0.32-0.035,head_y+0.055,head_z-0.026),Vector3(0.065,0.08,0.025),Color.WHITE)

func tapered(n: Node3D,pos: Vector3,top: float,bottom: float,height: float,c: Color,tilt: Vector3 = Vector3.ZERO):
	var part = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 4
	part.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = 0.48
	part.material_override = mat
	n.add_child(part)
	part.position = pos
	part.rotation = tilt
	return part

func face_eye(n: Node3D,pos: Vector3,size: float,_c: Color):
	dot_eye(n,pos+Vector3.FORWARD*size*0.16,size*0.8)

func kanto_family(n: Node3D,id: int,rare: bool):
	var cream = Color("#fff0bd")
	var leaf = Color("#428c45") if not rare else Color("#a2a43b")
	match id:
		2,3:
			var c = Color("#459c9b") if not rare else Color("#86ad48")
			var scale_factor = 1.25 if id == 3 else 1.0
			toy(n,Vector3(0,0.65,0.2),Vector3(1.35,1.0,1.5)*scale_factor,c)
			toy(n,Vector3(0,0.85,-0.65),Vector3(1.2,0.95,0.9)*scale_factor,c)
			for side in [-1,1]:
				for z in [-0.45,0.55]:
					toy(n,Vector3(side*0.48,0.24,z),Vector3(0.46,0.48,0.55),c)
				tapered(n,Vector3(side*0.45,1.35,-0.55),0.0,0.19,0.45,c,Vector3(0,0,-side*0.3))
				face_eye(n,Vector3(side*0.34,0.96,-1.08),0.24,Color.DARK_RED)
				toy(n,Vector3(side*0.6,0.8,0.15),Vector3(0.08,0.22,0.3),c.darkened(0.3))
			for i in range(6):
				var angle = TAU*i/6.0
				var l = toy(n,Vector3(sin(angle)*0.58,1.28,0.35+cos(angle)*0.58),Vector3(0.5,0.22,1.0),leaf)
				l.rotation.y = angle
			var pink = Color("#e85b87") if not rare else Color("#e9c34d")
			if id == 2:
				toy(n,Vector3(0,1.75,0.35),Vector3(0.85,1.0,0.85),pink)
			else:
				tapered(n,Vector3(0,1.6,0.35),0.14,0.23,0.8,Color.SADDLE_BROWN)
				for i in range(6):
					var angle = TAU*i/6.0
					var petal = toy(n,Vector3(sin(angle)*0.57,2.0,0.35+cos(angle)*0.57),Vector3(0.65,0.28,1.0),pink)
					petal.rotation.y = angle
				toy(n,Vector3(0,2.12,0.35),Vector3(0.65,0.3,0.65),Color.GOLD)
		5,8:
			var c = (Color("#d64d35") if not rare else Color("#e6bc48")) if id == 5 else (Color("#779bd0") if not rare else Color("#9b8bc8"))
			toy(n,Vector3(0,0.68,0),Vector3(0.85,1.1,0.8),c)
			toy(n,Vector3(0,0.65,-0.34),Vector3(0.63,0.85,0.2),cream)
			toy(n,Vector3(0,1.42,-0.15),Vector3(1.0,0.83,0.88),c)
			for side in [-1,1]:
				var arm = toy(n,Vector3(side*0.48,0.83,-0.05),Vector3(0.3,0.6,0.35),c)
				arm.rotation.z = side*0.45
				toy(n,Vector3(side*0.29,0.19,-0.08),Vector3(0.4,0.35,0.55),c)
				face_eye(n,Vector3(side*0.28,1.48,-0.55),0.2,Color("#392c42"))
				if id == 8:
					var ear = toy(n,Vector3(side*0.42,1.93,0),Vector3(0.3,0.8,0.22),Color("#b8d6e9"))
					ear.rotation.z = -side*0.45
			if id == 5:
				tapered(n,Vector3(0,1.94,0.1),0.0,0.24,0.5,c,Vector3(0.4,0,0))
				toy(n,Vector3(0,0.55,0.7),Vector3(0.35,0.4,1.1),c)
				toy(n,Vector3(0,0.83,1.2),Vector3(0.4,0.7,0.35),Color.ORANGE_RED)
				toy(n,Vector3(0,0.78,1.03),Vector3(0.24,0.4,0.25),Color.GOLD)
			else:
				toy(n,Vector3(0,0.72,0.4),Vector3(1.0,1.1,0.65),Color("#78523a") if not rare else Color("#69854a"))
				toy(n,Vector3(0,0.72,0.83),Vector3(0.7,0.8,0.22),cream)
				toy(n,Vector3(0,0.65,1.0),Vector3(0.55,0.95,0.4),Color("#c5ddec"))
		10,13:
			var c = (Color("#78b844") if not rare else Color("#e8cb49")) if id == 10 else (Color("#b9894d") if not rare else Color("#e0b44e"))
			for i in range(4):
				var z = i*0.36-0.3
				toy(n,Vector3(0,0.43,z),Vector3(0.66,0.7,0.65),c)
				for side in [-1,1]:
					toy(n,Vector3(side*0.25,0.13,z),Vector3(0.25,0.25,0.25),cream if id == 10 else Color("#cf7890"))
			toy(n,Vector3(0,0.86,-0.55),Vector3(0.88,0.85,0.78),c)
			for side in [-1,1]:
				face_eye(n,Vector3(side*0.25,0.91,-0.9),0.25,Color.BLACK)
			if id == 10:
				for side in [-1,1]:
					tapered(n,Vector3(side*0.13,1.43,-0.55),0.04,0.09,0.5,Color("#d94247"),Vector3(0,0,-side*0.45))
			else:
				tapered(n,Vector3(0,1.45,-0.55),0.0,0.18,0.6,cream)
				toy(n,Vector3(0,0.72,-0.95),Vector3(0.35,0.24,0.15),Color("#d884a2"))
		11,14:
			var c = (Color("#79b748") if not rare else Color("#d77b39")) if id == 11 else (Color("#e6bf43") if not rare else Color("#89b65a"))
			var shell = toy(n,Vector3(0,0.85,0),Vector3(0.8,1.65,0.75),c)
			shell.rotation.x = -0.3
			for i in range(3):
				var ridge = toy(n,Vector3(0,0.5+i*0.38,-0.3),Vector3(0.76-i*0.08,0.28,0.25),c.darkened(0.12))
				ridge.rotation.x = -0.35
			tapered(n,Vector3(0,1.63,0.15),0.0,0.28,0.65,c,Vector3(0.4,0,0))
			for side in [-1,1]:
				face_eye(n,Vector3(side*0.22,1.18,-0.36),0.17,Color("#30322d"))
		12,15:
			var c = (Color("#7771a8") if not rare else Color("#c59bb5")) if id == 12 else (Color("#e6b43b") if not rare else Color("#92bb43"))
			toy(n,Vector3(0,0.85,0),Vector3(0.58,1.0,0.65),c)
			toy(n,Vector3(0,1.45,-0.15),Vector3(0.8,0.7,0.7),c)
			for side in [-1,1]:
				var wing = toy(n,Vector3(side*0.8,1.35,0.35),Vector3(1.25,1.35,0.14),Color("#e8e9f2"))
				wing.rotation.z = side*0.3
				toy(n,Vector3(side*0.67,0.75,0.37),Vector3(0.95,0.8,0.13),Color("#e8e9f2"))
				face_eye(n,Vector3(side*0.23,1.48,-0.47),0.26,Color.RED if not rare else Color("#558c65"))
				if id == 12:
					tapered(n,Vector3(side*0.25,1.98,-0.1),0.035,0.055,0.6,Color("#343047"),Vector3(0,0,-side*0.5))
				else:
					tapered(n,Vector3(side*0.55,0.82,-0.25),0.19,0.0,0.85,cream,Vector3(-0.8,0,side*0.5))
			if id == 15:
				toy(n,Vector3(0,0.55,0.55),Vector3(0.65,0.65,0.9),c)
				toy(n,Vector3(0,0.55,0.73),Vector3(0.67,0.66,0.22),Color("#34302c"))
				tapered(n,Vector3(0,0.55,1.13),0.0,0.2,0.6,cream,Vector3(PI/2,0,0))

func classic_model(n: Node3D,id: int,rare: bool):
	var palette = {6:["#e88b35","#292b32"],9:["#547eb5","#9475ae"],39:["#f5b5ce","#f5b5ce"],52:["#f5e2b0","#e8b2a5"],94:["#73539b","#63567c"],129:["#ec692f","#e9bf38"],130:["#3979ba","#c84939"],143:["#365e68","#354d87"],150:["#d7d5dc","#d7d5dc"],132:["#b28ac9","#75c9eb"],54:["#f2cf51","#75b8df"],81:["#aebbc4","#c7b58a"]}
	var c = Color(palette[id][1 if rare else 0])
	var cream = Color("#f5e5b8")
	match id:
		132:
			toy(n,Vector3(0,0.48,0),Vector3(1.35,0.95,0.9),c)
		39:
			toy(n,Vector3(0,0.8,0),Vector3(1.3,1.4,1.15),c)
			for side in [-1,1]:
				toy(n,Vector3(side*0.45,1.45,0),Vector3(0.35,0.6,0.3),c)
				toy(n,Vector3(side*0.48,0.15,-0.15),Vector3(0.5,0.3,0.55),c)
			toy(n,Vector3(0,1.42,-0.35),Vector3(0.5,0.45,0.45),c)
		81:
			toy(n,Vector3(0,0.95,0),Vector3.ONE,c)
			for side in [-1,1]:
				cube(n,Vector3(side*0.7,0.95,0),Vector3(0.5,0.65,0.25),Color.SLATE_GRAY)
				cube(n,Vector3(side*0.85,0.95,-0.2),Vector3(0.2,0.6,0.2),Color.RED if side == 1 else Color.BLUE)
			toy(n,Vector3(0,0.95,-0.49),Vector3(0.5,0.5,0.12),Color.WHITE)
			toy(n,Vector3(0,0.95,-0.56),Vector3(0.18,0.18,0.08),Color.BLACK)
			return
		129,130:
			var count = 5 if id == 130 else 2
			for i in range(count):
				toy(n,Vector3(0,0.5+sin(i*0.8)*0.45,i*0.48),Vector3(0.85,0.85,0.85),c)
			toy(n,Vector3(0,0.95,-0.35),Vector3(0.95,0.85,0.85),c)
			toy(n,Vector3(0,0.75,-0.77),Vector3(0.45,0.32,0.15),Color.DARK_RED)
			for side in [-1,1]:
				toy(n,Vector3(side*0.6,0.65,0.2),Vector3(0.65,0.15,0.6),cream)
			toy(n,Vector3(0,1.4,-0.1),Vector3(0.25,0.65,0.35),cream)
		_:
			var broad = 1.45 if id == 143 else 0.95
			toy(n,Vector3(0,0.65,0.1),Vector3(broad,1.15,0.95),c)
			toy(n,Vector3(0,1.35,-0.15),Vector3(0.85,0.8,0.8),c)
			for side in [-1,1]:
				toy(n,Vector3(side*0.55,0.65,0),Vector3(0.35,0.7,0.4),c)
				toy(n,Vector3(side*0.32,0.16,0),Vector3(0.4,0.32,0.55),c)
			match id:
				6:
					for side in [-1,1]:
						var wing = toy(n,Vector3(side*0.8,1.1,0.45),Vector3(0.9,1.1,0.15),Color.TEAL)
						wing.rotation.z = side*0.4
					toy(n,Vector3(0,0.55,0.95),Vector3(0.3,0.4,1.2),c)
					toy(n,Vector3(0,0.8,1.5),Vector3(0.35,0.6,0.35),Color.ORANGE_RED)
				9:
					toy(n,Vector3(0,0.8,0.55),Vector3(1.2,1.25,0.7),Color.SADDLE_BROWN)
					for side in [-1,1]:
						cube(n,Vector3(side*0.48,1.25,0.4),Vector3(0.25,0.25,0.95),Color.SILVER)
				52:
					for side in [-1,1]:
						toy(n,Vector3(side*0.3,1.85,-0.1),Vector3(0.3,0.55,0.3),Color.SADDLE_BROWN)
					toy(n,Vector3(0,1.62,-0.54),Vector3(0.22,0.35,0.08),Color.GOLD)
				94:
					for side in [-1,1]:
						toy(n,Vector3(side*0.35,1.85,0),Vector3(0.35,0.65,0.4),c)
					toy(n,Vector3(0,1.13,-0.56),Vector3(0.65,0.22,0.1),Color.WHITE)
				143:
					toy(n,Vector3(0,0.65,-0.43),Vector3(1.1,1.0,0.35),cream)
				150:
					toy(n,Vector3(0,0.55,0.95),Vector3(0.35,0.45,1.4),Color.GREEN if rare else Color.MEDIUM_PURPLE)
				54:
					toy(n,Vector3(0,1.15,-0.65),Vector3(0.7,0.35,0.55),cream)
	var eye_y = 0.65 if id == 132 else (1.0 if id in [129,130] else 1.42)
	var eye_z = -0.46 if id == 132 else -0.57
	for side in [-1,1]:
		dot_eye(n,Vector3(side*0.23,eye_y,eye_z),0.125)

func starter_model(n: Node3D,id: int,rare: bool):
	var colors = {1:Color.MEDIUM_AQUAMARINE,4:Color.CORAL,7:Color.SKY_BLUE,25:Color.GOLD,133:Color.SADDLE_BROWN}
	var c: Color = colors[id]
	if rare:
		c = c.lightened(0.25) if id != 133 else Color.SILVER
	toy(n,Vector3(0,0.55,0.1),Vector3(0.85,0.8,1.0),c)
	toy(n,Vector3(0,1.1,-0.4),Vector3(0.85,0.75,0.75),c)
	for side in [-1,1]:
		toy(n,Vector3(side*0.24,1.2,-0.79),Vector3(0.13,0.15,0.06),Color.BLACK)
		toy(n,Vector3(side*0.3,0.17,0),Vector3(0.3,0.34,0.5),c)
	match id:
		1:
			toy(n,Vector3(0,1.15,0.45),Vector3(0.85,0.9,0.85),Color.FOREST_GREEN)
			toy(n,Vector3(0,1.65,0.45),Vector3(0.4,0.35,0.4),Color.GREEN)
		4:
			toy(n,Vector3(0,0.65,0.9),Vector3(0.28,0.3,0.85),c)
			toy(n,Vector3(0,0.9,1.3),Vector3(0.3,0.55,0.3),Color.ORANGE_RED)
		7:
			toy(n,Vector3(0,0.8,0.55),Vector3(0.95,0.95,0.6),Color.SADDLE_BROWN)
		25,133:
			for side in [-1,1]:
				toy(n,Vector3(side*0.32,1.8,-0.4),Vector3(0.22,0.85,0.25),c)
				if id == 25:
					toy(n,Vector3(side*0.36,1.0,-0.79),Vector3(0.17,0.17,0.06),Color.RED)
			toy(n,Vector3(0,0.9,0.95),Vector3(0.35,0.75,0.55),c)
			if id == 133:
				toy(n,Vector3(0,0.8,-0.25),Vector3(1.0,0.35,0.8),Color.WHEAT)

func equip(id: int, slot: int, is_shiny: bool, level: int = 1, xp: int = 0, stone: int = 0):
	var stats = dex.battle_stats(id)
	if stats.is_empty():
		return
	var old = team[slot].node
	var pos = old.position
	old.queue_free()
	team[slot] = {"node":field_model(id,pos,is_shiny),"hp":stats.hp,"max_hp":stats.hp,"attack":stats.attack,"id":id,"shiny":is_shiny,"level":level,"xp":xp,"stone":stone}
	apply_stats(team[slot])
	team[slot].hp = team[slot].max_hp

func apply_stats(p: Dictionary):
	var base = dex.battle_stats(p.id)
	normalize_gems(p)
	p.max_hp = base.hp * individual_factor(p,"hp") + (p.level-1)*35 + bonus(p,0)
	p.attack = base.attack * individual_factor(p,"attack") + (p.level-1)*5 + bonus(p,1)
	if p.get("retired",false):
		p.hp = 0.0
	elif rules.tier>0:
		p.hp = minf(p.hp,p.max_hp)
	else:
		p.hp = p.max_hp

func remove_stone():
	if active:
		return
	var member = team[slot_picker.get_selected_id()]
	if member.stone <= 0:
		notice = "No stones equipped on this teammate."
		refresh()
		return
	normalize_gems(member)
	bag.append(member.gems.pop_at(socket if socket >= 0 and socket < member.stone else member.stone-1))
	selected_gem = bag.size()-1
	socket = -1
	member.stone -= 1
	stones = bag.size()
	play_sound("stone")
	apply_stats(member)
	notice = "Power Stone returned. %d still equipped." % member.stone
	save_game()
	show_individual()
	refresh()

func equip_stone():
	if team[slot_picker.get_selected_id()].get("retired",false):
		return
	if active or bag.is_empty() or selected_gem<0 or selected_gem>=bag.size():
		return
	var p = team[slot_picker.get_selected_id()]
	normalize_gems(p)
	var incoming = bag[selected_gem]
	if socket>=0 and socket<p.stone:
		bag[selected_gem] = p.gems[socket]
		p.gems[socket] = incoming
		notice = "Swapped   +%d HP   +%d ATK" % incoming
	elif p.stone<stone_slots(p):
		p.gems.append(bag.pop_at(selected_gem))
		p.stone += 1
		selected_gem = mini(selected_gem,maxi(0,bag.size()-1))
		notice = "Equipped   +%d HP   +%d ATK" % incoming
	else:
		notice = "Choose a stone on the charm to swap."
		refresh()
		return
	socket = -1
	stones = bag.size()
	apply_stats(p)
	play_sound("stone")
	save_game()
	show_individual()
	refresh()

func evolve(target=-1):
	if active or (target<0 and picker.selected<0):
		return
	var slot = slot_picker.get_selected_id()
	var p = team[slot]
	if p.get("retired",false) or rules.mode==Rules.LITTLE:
		notice = "Evolution unavailable for this teammate."
		refresh()
		return
	var required = 24 if dex.depth(p.id)>0 else 12
	if p.level < required:
		notice = "Evolution needs Lv.%d." % required
		refresh()
		return
	if target<0:
		target = picker.get_selected_id()
	if rules.mode==Rules.SPECIES and roster.has(target):
		notice = "Species Clause • Already registered."
		refresh()
		return
	var candidate = dex.get_species(target)
	if not sandbox_mode and not candidate.is_empty() and restricted_species(candidate):
		notice = "Special species cannot be acquired by ordinary evolution."
		refresh()
		return
	if not sandbox_mode and int(candidate.get("generation",1)) > book.unlocked_generation():
		notice = "Unlock that generation before evolving."
		refresh()
		return
	if int(candidate.get("evolves_from",0)) != p.id:
		notice = "Select a valid evolution in the species picker."
		refresh()
		return
	var earned_charm = register_species(target)
	equip(target,slot,p.shiny,p.level,p.xp,p.stone)
	if p.has("uid"):
		team[slot].uid = p.uid
	restore_gear(team[slot],p)
	team[slot].iv = p.get("iv",{}).duplicate()
	team[slot].potential = p.get("potential",100)
	team[slot].move_style = p.get("move_style",0)
	apply_stats(team[slot])
	restore_health(team[slot],p)
	play_sound("evolution")
	notice = CHARM_NOTICE if earned_charm else "Evolved into " + str(candidate.name)
	save_game()
	refresh()

func clear_xp() -> int:
	return 40 + mini(wave,25)*25 + 15*legacy_bonuses[1]

func award_xp():
	for p in team:
		if p.get("retired",false):
			continue
		var gained = Training.grant(p,clear_xp())
		if gained > 0:
			reward_line("%s  →  Lv.%d" % [dex.get_species(p.id).get("name","Ally"),p.level],Color("#b4ffc8"))
		apply_stats(p)
	apply_training_floor()

func equip_selected():
	if not sandbox_mode or active or picker.selected < 0:
		return
	var id = picker.get_selected_id()
	register_species(id)
	equip(id,slot_picker.get_selected_id(),false,Training.CAP if sandbox_mode else 1)
	save_game()
	refresh()

func restricted_species(species: Dictionary) -> bool:
	return species.get("legendary",false) or species.get("mythical",false) or int(species.id) in LEGENDS

func update_recipe_cost():
	if not cook_button:
		return
	if recipe_picker.selected == FRUIT_RECIPE:
		cook_button.text = "Summon legendary (%d/5 fruits)" % book.fruits
	else:
		cook_button.text = "Cook & recruit (5 food)"

# Roll a tier before picking a species. A targeted stew can only bias its own tier.
func cooking_tier(id: int) -> int:
	if not dex.children.has(id):
		return 2
	return 1 if dex.depth(id)>0 else 0

func cooking_pool(pools: Array, roll: int) -> Array:
	var tier = 2 if roll==99 else (1 if roll>=90 else 0)
	if not pools[tier].is_empty():
		return pools[tier]
	# Narrow regional/type filters can remove a tier. Prefer the least evolved match.
	for pool in pools:
		if not pool.is_empty():
			return pool
	return []

func recipe_target() -> int:
	var recipe = recipe_picker.selected
	if recipe == FRUIT_RECIPE:
		if legendary_pool.is_empty() or book.cleared < book.FINAL_STAGE:
			return 0
		var pool = legendary_pool.filter(func(key): return eligible_gen(int(dex.get_species(key).generation)) and rules.eligible(key,true,self))
		return 0 if pool.is_empty() else pool[rng.randi_range(0,pool.size()-1)]
	if dex.species.is_empty():
		return 845
	if recipe < 0 or recipe >= FRUIT_RECIPE:
		return 0
	var kind = TYPES[recipe]
	var pools = [[],[],[]]
	for species in dex.species:
		if restricted_species(species) or not eligible_gen(int(species.generation)):
			continue
		if not rules.eligible(int(species.id),true,self):
			continue
		if recipe == 0 or kind in species.get("types",[]):
			pools[cooking_tier(int(species.id))].append(int(species.id))
	var candidates = cooking_pool(pools,rng.randi_range(0,99))
	if candidates.is_empty():
		return 0
	if recipe == 0 and picker.get_selected_id() in candidates and rng.randf() < 0.5:
		return picker.get_selected_id()
	return candidates[rng.randi_range(0,candidates.size()-1)]

func recruit():
	if active or not can_cook():
		return
	var feast = recipe_picker.selected == FRUIT_RECIPE
	if feast and book.cleared < book.FINAL_STAGE:
		notice = "Clear Gen 9 to unlock Legendary Raids and the feast."
		refresh()
		return
	if (feast and book.fruits < book.FRUIT_COST) or (not feast and food < 5):
		notice = "Need 5 Legendary Fruits." if feast else "Need 5 food."
		refresh()
		return
	var id = recipe_target()
	if id == 0:
		notice = "No eligible species. Ingredients kept."
		refresh()
		return
	if feast:
		book.fruits -= book.FRUIT_COST
	else:
		food -= 5
	welcome(id,recipe_picker.get_item_text(recipe_picker.selected))

func welcome(id,recipe):
	if not can_cook():
		return
	recipe_book[recipe] = int(recipe_book.get(recipe,0))+1
	var individual = roll_individual(id,roll_shiny(true))
	if not rules.eligible(id,individual.shiny,self):
		notice = "No shiny this time. Ingredients used."
		play_sound("cook")
		save_game()
		refresh()
		return
	rules.claim(book.cleared)
	var first = not roster.has(id)
	var earned_charm = register_species(id)
	captures.append(individual)
	refresh_individuals()
	notice = recipe + " attracted " + ("★ " if individual.shiny else "") + str(dex.get_species(id).name)
	if earned_charm:
		notice = CHARM_NOTICE
	save_game()
	refresh()
	ui.reveal.present(individual,first,earned_charm)

# Idempotent on existing dev saves. Preserve individual IDs, gear and best times.
func unlock_developer_save():
	if not sandbox_mode or dex.species.size()!=1025:
		return
	book.cleared = book.FINAL_STAGE
	wave = book.cleared
	book.fruits = maxi(book.fruits,999)
	food = maxi(food,99999)
	for i in range(pantry.size()):
		pantry[i] = maxi(int(pantry[i]),999)
	while bag.size()<81:
		bag.append([[180,0],[0,45],[180,45]][bag.size()%3].duplicate())
	stones = bag.size()
	var owned = {}
	for entry in captures:
		next_uid = maxi(next_uid,int(entry.uid)+1)
		owned[int(entry.id)*2+int(entry.shiny)] = true
	for member in team:
		if not member.get("uid",0):
			member.uid = allocate_uid()
			captures.append({"uid":member.uid,"id":member.id,"shiny":member.shiny,"seen":true})
		member.level = Training.CAP
		member.xp = 0
		apply_stats(member)
		owned[int(member.id)*2+int(member.shiny)] = true
	var collection: Array[Dictionary] = []
	for id in range(1025,0,-1):
		roster[id] = true
		for shiny in [true,false]:
			if owned.has(id*2+int(shiny)):
				continue
			var entry = roll_individual(id,shiny)
			entry.level = Training.CAP
			entry.seen = true
			collection.append(entry)
	collection.append_array(captures)
	captures = collection
	sync_party()

func load_game():
	if not FileAccess.file_exists(save_path):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not d is Dictionary:
		return
	book.restore(d)
	if not sandbox_mode:
		rules.restore(d.get("rules",{}))
	rounded_edges = bool(d.get("rounded_edges",true))
	gallery.beveled = rounded_edges
	wave = book.cleared
	food = maxi(0,int(d.get("food",0)))
	stones = maxi(0,int(d.get("stones",0)))
	pantry = d.get("pantry",pantry)
	bag = d.get("bag",[])
	while bag.size() < stones:
		bag.append([100,25])
	for gen in d.get("generations",[]):
		if int(gen) in range(1,book.unlocked_generation()+1):
			generations.append(int(gen))
	recipe_book = d.get("recipes",{})
	# Carry purchased passive perks forward without keeping the placement system.
	var perks = d.get("camp_bonuses",[])
	for i in range(3):
		var rank = perks[i] if i<perks.size() else d.get("buildings",{}).get(str(i),{}).get("level",0)
		legacy_bonuses[i] = clampi(int(rank),0,2)
	next_uid = maxi(1,int(d.get("next_uid",1)))
	for entry in d.get("captures",[]):
		if not entry.has("uid"):
			entry.uid = allocate_uid()
		captures.append(entry)
	for id in d.get("roster",[]):
		register_species(int(id))
	var saved = d.get("team",[])
	for i in range(mini(saved.size(),3)):
		equip(int(saved[i].id),i,bool(saved[i].shiny),clampi(int(saved[i].get("level",1)),1,100),maxi(0,int(saved[i].get("xp",0))),maxi(0,int(saved[i].get("stone",0))))
		if dex.battle_stats(int(saved[i].id)).is_empty():
			continue
		# Legacy parties had no ID. Only reconnect exact individual matches.
		for record in captures:
			var uid = int(record.uid)
			if in_party(uid):
				continue
			var exact = int(saved[i].get("uid",0)) == uid
			if not saved[i].has("uid") and not record.get("iv",{}).is_empty():
				exact = record.iv == saved[i].get("iv",{}) and record.id == saved[i].id and record.shiny == saved[i].shiny
			if exact:
				team[i].uid = uid
				break
		team[i].potential = int(saved[i].get("potential",100))
		restore_gear(team[i],saved[i])
		team[i].iv = saved[i].get("iv",{})
		team[i].move_style = int(saved[i].get("move_style",0))
		apply_stats(team[i])
		restore_health(team[i],saved[i])

func refresh():
	if not active and rules.mode==Rules.NUZLOCKE and not team.is_empty():
		if team[controlled].get("retired",false) and first_ready()>=0:
			controlled = first_ready()
		for member in team:
			member.node.visible = not member.get("retired",false)
	update_recipe_cost()
	if camp:
		camp.visible = not active
	if active:
		collection_open = false
	ui.redraw()

func start_wave():
	walking = false
	if active or collection_open or ui.report.visible:
		return
	if rules.tier==0:
		for p in team:
			if not p.get("retired",false):
				p.hp = p.max_hp
	if first_ready()<0:
		notice = "Run ended. Reset this slot in Settings." if run_over() else "Heal in Team options or equip a living recruit."
		refresh()
		return
	if book.selected == book.RAID and legendary_pool.is_empty():
		notice = "Raid unavailable: species database missing."
		refresh()
		return
	wave = clampi(book.selected,1,book.limit())
	book.elapsed = 0.0
	run_food = 0
	run_stones = 0
	run_recruits = 0
	timer = 0.0
	cooldown = 0.0
	attack_cd = 0.0
	dash_cd = 0.0
	perfect_feedback = 0.0
	invulnerable = 0.0
	room = 1
	biome = rng.randi_range(0,biome_names.size()-1) if wave == book.RAID else (wave-1)%biome_names.size()
	active = true
	build_terrain()
	for i in range(team.size()):
		team[i].node.visible = team[i].hp>0
		team[i].assist_cd = 0.25+0.15*i
		team[i].node.position = Vector3(-1.5 if i==1 else 1.5,0,6.3) if i else Vector3(0,0,5)
	active = true
	controlled = first_ready()
	soundtrack.track(true)
	play_sound("start")
	type_changes.clear()
	ui.report.begin()
	spawn_room()
	refresh()

func difficulty():
	return 1.0+(wave-1)*0.20

func recruit_chance(id,boss):
	return (BOSS_RECRUIT_RATE if boss else RECRUIT_RATE)*dex.recruitment_factor(id)

func ordinary_species() -> int:
	if encounter_pool.is_empty():
		for entry in dex.species:
			if int(entry.generation)==book.generation(wave) and not restricted_species(entry) and dex.depth(int(entry.id))==0:
				encounter_pool.append(int(entry.id))
		if encounter_pool.is_empty():
			return 845
	return encounter_pool[rng.randi_range(0,encounter_pool.size()-1)]

func spawn_room():
	reset_chain()
	encounter_pool.clear()
	var habitats = [["grass","bug","water","normal","flying"],["ground","rock","fire","poison"],["ice","water","steel","flying"],["fire","rock","dragon","dark"]]
	for species in dex.species:
		if restricted_species(species):
			continue
		if wave != book.RAID and int(species.generation) != book.generation(wave):
			continue
		var local_stage = 1+(wave-1)%book.PER_GENERATION
		if wave!=book.RAID and local_stage<25 and dex.depth(int(species.id))>floori(local_stage/9.0):
			continue
		if wave == book.RAID or wave % book.PER_GENERATION == 0:
			encounter_pool.append(int(species.id))
			continue
		for kind in species.get("types",[]):
			if kind in habitats[biome]:
				encounter_pool.append(int(species.id))
				break
	book.roll(rng)
	var count = mini(2+mini(wave,4)+floori(wave/36.0)+room,12)
	for i in range(count):
		var boss = room == 3 and i == 0
		var id = ordinary_species()
		if boss and not legendary_pool.is_empty() and book.legendary_boss(wave,rng.randf()):
			id = legendary_pool[rng.randi_range(0,legendary_pool.size()-1)]
			reward_line("Legendary boss appeared!",Color.GOLD)
		var rare = roll_shiny(false)
		if rare:
			play_sound("shiny")
		var n = field_model(id,book.spawn_point(i,count,room == 3)+Vector3.BACK*trail_center(),rare)
		n.look_at(team[controlled].node.position,Vector3.UP)
		if n.get_meta("model_source","") == "Placeholder" and not boss:
			var tag = Label3D.new()
			tag.font = ui.title_font
			tag.text = str(dex.get_species(id).get("name","Visitor"))
			tag.font_size = 40
			tag.outline_size = 8
			tag.outline_modulate = Color("#062a32")
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.position.y = 1.85
			n.add_child(tag)
		if rare:
			var sparkle = Label3D.new()
			sparkle.font = ui.ui_font
			sparkle.text = "★"
			sparkle.modulate = Color.GOLD
			sparkle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			n.add_child(sparkle)
			sparkle.position.y = 2.5
		if boss:
			soundtrack.track(true,true)
			play_sound("boss")
			n.scale = Vector3.ONE * 2.3
		var role = BOSS_MOVES[biome][0] if boss else ["bite","rush","lob","bite"][i%4]
		var speed = 1.2 if boss else 2.0
		var toughness = 6.0 if boss else 1.0
		if not boss and wave >= 2 and i == count-1:
			role = "slam"
			speed = 1.45
			toughness = 1.65
			n.scale = Vector3.ONE*1.35
		elif not boss and wave >= 2 and i == 1:
			role = "flank"
			speed = 3.35
			toughness = 0.8
			n.scale = Vector3.ONE*0.82
		enemies.append({"speed":speed,"role":role,"zone":null,"endpoint":n.position,"node":n,"hp":float(250+difficulty()*100)*toughness*rules.hp_scale(),"boss":boss,"id":id,"shiny":rare,"ailment":"","ailment_time":0.0,"windup":0.0,"attack_wait":rng.randf_range(0.2,0.8)})
		if boss:
			enemies[0].step = 0
			enemies[0].max_hp = enemies[0].hp
			enemies[0].display_name = dex.get_species(id).get("name","Guardian")
	plan_coverage()
	notice = biome_names[biome] + " | Room %d/3" % room + (" | BOSS" if room == 3 else " | "+book.NAMES[book.formation])
	if rng.randf() < treasure_chance:
		# Promote an existing ordinary foe without changing the encounter count.
		var carrier = enemies[rng.randi_range(1 if room == 3 else 0,enemies.size()-1)]
		carrier.chest = preload("res://treasure_marker.gd").new()
		carrier.node.add_child(carrier.chest)
		carrier.chest.position.y = 2.85
		if carrier.shiny:
			for child in carrier.node.get_children():
				if child is Label3D and child.text == "★":
					child.position.y = 3.65
		reward_line("Treasure carrier spotted!",Color("#ffd672"))
	for enemy in enemies:
		if enemy.shiny:
			notice += "   ★   Shiny nearby!"
			break
	refresh()

func toggle_auto():
	reset_chain()
	auto_mode = not auto_mode
	refresh()

func switch_fighter():
	for i in range(1,4):
		var next = (controlled+i)%3
		if team[next].hp > 0:
			change_leader(next)
			break
	refresh()

func damage_popup(pos: Vector3, amount: float, factor=1.0, incoming=false):
	if not ui.numbers:
		return
	var label = Label3D.new()
	label.font = ui.title_font
	label.outline_modulate = Color("#062a32")
	label.text = ("−" if incoming else "")+str(maxi(1,roundi(amount))) if amount>0 else "Immune"
	if factor!=1.0 and amount>0:
		label.text += "  "+factor_text(factor)
	label.modulate = Color("#ff8d78") if incoming else (Color("#ffdf5c") if factor>1 else Color.WHITE)
	if factor<1 and not incoming:
		label.modulate = Color("#9ddefa")
	label.font_size = 48 if factor>1 else 39
	label.outline_size = 12
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
	label.position = pos + Vector3(0,2.0 if not incoming else 2.58,0)
	var tween = label.create_tween()
	tween.tween_property(label,"position",label.position+Vector3.UP,0.68).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label,"modulate:a",0.0,0.23).set_delay(0.45)
	tween.tween_callback(label.queue_free)

func primary_type(id: int) -> String:
	var types = dex.get_species(id).get("types",[])
	return str(types[0]).to_lower() if not types.is_empty() else "normal"

func type_multiplier(kind: String, defender: int) -> float:
	var rules = TYPE_CHART.get(kind,["","",""])
	var result = 1.0
	for entry in dex.get_species(defender).get("types",[]):
		var t = str(entry).to_lower()
		if t in rules[2].split(" ",false):
			return 0.0
		if t in rules[0].split(" ",false):
			result *= 2.0
		elif t in rules[1].split(" ",false):
			result *= 0.5
	return result

func defense_factor(id: int) -> float:
	return 100.0 / (50.0 + float(dex.get_species(id).get("defense",50)))

func special_power(p: Dictionary) -> float:
	if sandbox_mode and p.id == 845:
		return p.attack
	var base = dex.get_species(p.id)
	return float(base.get("special_attack",50))*2.0*individual_factor(p,"special_attack") + (p.level-1)*5 + bonus(p,1)

func reset_chain():
	chain_hits = 0
	chain_left = 0.0
	if active:
		ui.next_refresh = 0.0

func update_attack(delta: float, held: bool):
	if chain_left > 0:
		chain_left = maxf(0,chain_left-delta)
		if chain_left <= 0:
			reset_chain()
	if held and not auto_mode and attack_cd <= 0:
		strike()

var lead_trail: Node3D

func begin_swing(actor,heavy=false):
	actor.stroke_side = -actor.get("stroke_side",-1.0)
	actor.stroke_length = 0.34 if heavy else 0.29
	actor.stroke_left = actor.stroke_length
	actor.stroke_heavy = heavy
	actor.swing = 0.0
	if actor.node==team[controlled].node:
		if is_instance_valid(lead_trail):
			lead_trail.queue_free()
		var trail = MoveEffect.new()
		lead_trail = trail
		bursts.add_child(trail)
		trail.sweep(basic_type(controlled) if active else primary_type(actor.id),actor.node,actor.stroke_side,heavy)

func strike():
	if attack_cd > 0 or collection_open or gallery.visible or ui.report.visible:
		return
	var p = team[controlled]
	if p.hp <= 0:
		return
	var finisher = chain_hits == 2
	var reach = 3.0 if finisher else 2.5
	# A miss paces only the animation. Entering reach can still connect immediately.
	var nearest = closest_living(p.node.position,reach) if active else null
	if nearest==null:
		if p.get("stroke_left",0.0)<=0:
			begin_swing(p)
			play_sound("slice")
		return
	var aim = nearest.node.position-p.node.position
	aim.y = 0.0
	if aim.length_squared()>0.001:
		p.node.look_at(p.node.position+aim,Vector3.UP)
	begin_swing(p,finisher)
	for e in enemies:
		if e.hp <= 0 or p.node.position.distance_to(e.node.position) >= reach:
			continue
		if not basic_hit(controlled,e,finisher,false):
			continue
		if finisher and e.windup > 0 and not e.boss and e.hp > 0:
			e.zone.queue_free()
			e.zone = null
			e.windup = 0.0
			e.attack_wait = 1.35
			play_sound("break")
			pulse(e.node.position+Vector3.UP,Color.WHITE)
		if e.windup <= 0 and not e.boss:
			var knockback = 0.9 if finisher else 0.22
			e.node.position += p.node.position.direction_to(e.node.position)*knockback
			clamp_position(e.node)
	attack_cd = 0.35
	play_sound("finish" if finisher else ("combo" if chain_hits==1 else "hit"))
	if finisher:
		ui.report.members[controlled].finishers += 1
		reset_chain()
	else:
		chain_hits += 1
		chain_left = 1.1
		ui.next_refresh = 0.0
	cleanup()

const MoveEffect = preload("res://move_effect.gd")
var bursts = Node3D.new()
var type_changes = {}

func elemental_profile(id: int) -> Dictionary:
	return MoveEffect.profile("water" if id==845 else primary_type(id))

func other_type(id):
	var types = dex.get_species(id).get("types",[])
	if types.size()>1:
		return str(types[1]).to_lower()
	# Single-type fighters have a coverage strike to avoid immunity deadlocks.
	match primary_type(id):
		"normal","fighting","psychic","ghost": return "dark"
		"electric","ground": return "ice"
		"poison","dragon": return "fire"
		_: return "normal"

var coverage = {}

func plan_coverage():
	coverage.clear()
	for i in range(team.size()):
		var id = team[i].id
		var primary = primary_type(id)
		var alternate = other_type(id)
		# A Normal/Fighting attacker can otherwise never beat a Ghost alone.
		for foe in enemies:
			if type_multiplier(primary,foe.id)==0 and type_multiplier(alternate,foe.id)==0:
				alternate = "rock"
				break
		coverage[i] = alternate

func basic_type(slot):
	var id = team[slot].id
	return coverage[slot] if type_changes.get(slot,false) else primary_type(id)

func swap_attack():
	if not active or team[controlled].hp<=0:
		return
	type_changes[controlled] = not type_changes.get(controlled,false)
	play_sound("switch")
	reset_chain()
	ui.refresh_moves()

func enemy_type(e):
	# A boss can wind up its second type, but never changes type mid-cast.
	var types = dex.get_species(e.id).get("types",[])
	if e.boss and types.size()>1 and int(e.get("step",0))%2==1:
		return str(types[1]).to_lower()
	return primary_type(e.id)

func factor_text(mult):
	if mult==0:
		return "Immune"
	return str(float(mult)).trim_suffix(".0")+"×"

func burst(kind,origin,target,strong=false,enemy=false,path="",radius=0.0,inner=0.0):
	# Preserve the caster's silhouette when several attacks resolve together.
	var full = bursts.get_child_count()<10 or (enemy and strong)
	if not full and bursts.get_child_count()>=22 and not enemy:
		return
	var fx = MoveEffect.new()
	bursts.add_child(fx)
	fx.launch(kind,origin,target,strong,enemy,full,path,radius,inner)

func basic_hit(slot,e,finisher,automatic):
	var p = team[slot]
	var kind = basic_type(slot)
	var factor = type_multiplier(kind,e.id)
	if automatic and factor==0:
		kind = coverage[slot] if kind==primary_type(p.id) else primary_type(p.id)
		factor = type_multiplier(kind,e.id)
	var power = p.attack*(1.0 if slot==controlled else SUPPORT_POWER)
	var damage = power*defense_factor(e.id)*(1.5 if finisher else 1.0)*factor
	var pattern = "finish" if finisher else ("return" if chain_hits==1 else "cut")
	burst(kind,p.node.position,e.node.position,finisher,false,"" if slot!=controlled else pattern)
	if slot==controlled:
		if automatic:
			play_sound("hit")
		if factor>1.0:
			play_sound("advantage")
		elif factor<1.0:
			play_sound("guard")
	damage_popup(e.node.position,damage,factor)
	if factor==0:
		return false
	ui.report.hit(slot,e,damage)
	impact(e,0.0 if automatic else (0.085 if finisher else 0.045))
	return true

func enemy_impact(e,target):
	var zone = e.zone
	var kind = zone.element if zone.element!="" else enemy_type(e)
	var start = e.node.position
	var center = zone.position
	if e.role=="rush":
		e.node.position = e.endpoint
		center = e.endpoint
	e.swing = 0.2
	burst(kind,start,center,true,true,e.role,zone.radius,zone.inner)
	var hit = zone.contains_point(target.node.position)
	zone.queue_free()
	e.zone = null
	if not hit or invulnerable>0:
		return
	var factor = type_multiplier(kind,target.id)
	if factor==0:
		damage_popup(target.node.position,0,0,true)
		return
	var damage: float = (35+difficulty()*8)*(3 if e.boss else 1)*factor*rules.damage_scale()
	if e.boss:
		damage *= 100.0/(50.0+float(dex.get_species(target.id).get("special_defense",50)))/individual_factor(target,"special_defense")
	else:
		damage *= defense_factor(target.id)/individual_factor(target,"defense")
	ui.report.members[controlled].taken += minf(target.hp,damage)
	target.hp = maxf(0,target.hp-damage)
	if target.hp<=0 and rules.mode==Rules.NUZLOCKE:
		retire(target)
	elif target.hp<=0 and rules.tier>0:
		save_game()
	invulnerable = 0.38
	play_sound("hurt")
	impact(target,0.13 if e.boss else 0.075)
	damage_popup(target.node.position,damage,factor,true)
	if target.node.position.distance_to(center)>1.0:
		burst(kind,target.node.position,target.node.position,false,true)
	refresh()

func blast():
	if cooldown > 0 or not active or enemies.is_empty() or team[controlled].hp<=0:
		return
	var style = int(team[controlled].get("move_style",0))
	cooldown = [3.0,2.0,5.0][style]
	ui.report.members[controlled].specials += 1
	play_sound("special")
	var profile = elemental_profile(team[controlled].id)
	soundtrack.element(profile.kind)
	notice = profile.name
	team[controlled].stroke_left = 0.0
	team[controlled].swing = 0.2
	var origin = team[controlled].node.position
	burst(profile.kind,origin,origin,true,false,"cast",profile.range)
	for e in enemies:
		if e.hp<=0 or origin.distance_to(e.node.position)>profile.range:
			continue
		var resistance = 100.0 / (50.0 + float(dex.get_species(e.id).get("special_defense",50)))
		var effectiveness = type_multiplier(profile.kind,e.id)
		var damage = special_power(team[controlled]) * profile.mult * resistance * effectiveness * [1.0,0.65,1.65][style]
		burst(profile.kind,origin,e.node.position,true,false,"surge")
		damage_popup(e.node.position,damage,effectiveness)
		if effectiveness==0:
			continue
		ui.report.hit(controlled,e,damage)
		if profile.kind in ["fire","poison","electric","ice"] and rng.randf()<0.35:
			e.ailment = {"fire":"burn","poison":"poison","electric":"paralysis","ice":"freeze"}[profile.kind]
			e.ailment_slot = controlled
			e.ailment_time = 3.0
		impact(e,0.07)
		if e.windup<=0:
			e.node.position += origin.direction_to(e.node.position)*1.1
			clamp_position(e.node)
	cleanup()

func cleanup():
	if enemies.is_empty():
		return
	for i in range(enemies.size()-1,-1,-1):
		if enemies[i].hp <= 0:
			ui.report.foes += 1
			if enemies[i].boss:
				ui.report.boss = enemies[i].id
			if enemies[i].shiny:
				ui.report.shiny_seen += 1
			for ally in team:
				if ally.hp > 0:
					var prior = stone_slots(ally)
					ally.wins = int(ally.get("wins",0))+1
					if stone_slots(ally) > prior:
						reward_line("%s unlocked a stone slot!" % dex.get_species(ally.id).name,Color.GOLD)
			if (enemies[i].shiny or rng.randf() < recruit_chance(enemies[i].id,enemies[i].boss)) and rules.eligible(enemies[i].id,enemies[i].shiny,self):
				rules.claim(book.cleared)
				var id = enemies[i].id
				if register_species(id):
					reward_line(CHARM_NOTICE,Color.GOLD)
					ui.report.unlock = CHARM_NOTICE
				run_recruits += 1
				ui.report.recruits.append(captures.size())
				captures.append(roll_individual(id,enemies[i].shiny))
				if rules.mode==Rules.NUZLOCKE:
					save_game()
				play_sound("recruit")
				refresh_individuals()
				notice = "Recruited " + str(dex.get_species(id).get("name","Pokemon"))
				reward_line(("★ " if enemies[i].shiny else "")+notice,Color.GOLD if enemies[i].shiny else Color("#9fffc0"))
			if is_instance_valid(enemies[i].zone):
				enemies[i].zone.queue_free()
			var location = enemies[i].node.position
			burst(primary_type(enemies[i].id),location,location,enemies[i].boss,false,"knockout")
			if enemies[i].boss:
				play_sound("break")
			if enemies[i].has("chest"):
				play_sound("chest")
				ui.report.chests += 1
				enemies[i].chest.burst(self)
				pulse(location+Vector3.UP*2,Color.GOLD)
				loot.scatter(location,4)
				loot.scatter(location,1,true)
				reward_line("Treasure! +4 bonus food",Color("#ffd672"))
			loot.scatter(location,5 if enemies[i].boss else 1)
			# A recruit and a rare drop can both come from the same enemy.
			if rng.randf() < (boss_stone_chance if enemies[i].boss else stone_chance):
				loot.scatter(location,1,true)
				ui.report.drops += 1
				notice = "Rare drop! Power Stone"
			enemies[i].node.queue_free()
			enemies.remove_at(i)
	if enemies.is_empty() and active:
		reset_chain()
		if room == 3:
			loot.scatter(Vector3(0,0,trail_center()-1),1,true)
			if legacy_bonuses[0] > 0:
				loot.scatter(Vector3(1,0,trail_center()-1),3*legacy_bonuses[0])
		notice = "Gathering rewards…"
	refresh()

func finish_room():
	if active and not traveling and enemies.is_empty() and loot.pending.is_empty():
		ui.report.split()
		if room < 3:
			traveling = true
			walking = false
			play_sound("trail")
			notice = "Trail clear   •   Moving to the next clearing"
			refresh()
			return
		return_home()
		var newly_cleared = wave > book.cleared and wave != book.RAID
		ui.report.personal_best = book.finish(wave)
		if ui.report.personal_best:
			reward_line("Dungeon %d best • %.2fs" % [wave,book.elapsed],Color("#fff1ad"))
		award_xp()
		notice = "Clear! +%d food   +%d stones   +%d XP   %d recruits" % [run_food,run_stones,clear_xp(),run_recruits]
		if wave == book.RAID:
			notice = "Raid 100%% • +1 Legendary Fruit • +%d food • +%d stones • %d recruits" % [run_food,run_stones,run_recruits]
			reward_line("100% clear • +1 Legendary Fruit",Color.GOLD)
		elif newly_cleared:
			var dispatch = book.milestone(wave)
			if dispatch != "":
				ui.report.unlock = dispatch + ("   •   Shiny Charm earned!" if ui.report.unlock==CHARM_NOTICE else "")
		save_game()
		play_sound("clear")
		ui.report.present()
	refresh()

func cook():
	if active or rules.tier>0 or food < 3:
		return
	food -= 3
	for p in team:
		if not p.get("retired",false):
			p.hp = p.max_hp
	save_game()
	refresh()

func toggle_shiny():
	if not sandbox_mode or active:
		return
	var p = team[0]
	equip(p.id,0,not p.shiny,p.level,p.xp,p.stone)
	for key in ["uid","iv","potential","move_style","gems","wins"]:
		if p.has(key):
			team[0][key] = p[key]
	apply_stats(team[0])
	save_game()
	refresh()

func save_game():
	sync_party()
	var f = FileAccess.open(save_path,FileAccess.WRITE)
	if f:
		var saved: Array = []
		for p in team:
			saved.append({"hp":p.hp,"retired":p.get("retired",false),"uid":p.get("uid",0),"id":p.id,"shiny":p.shiny,"level":p.level,"xp":p.xp,"stone":p.stone,"gems":p.get("gems",[]),"wins":p.get("wins",0),"potential":p.get("potential",100),"iv":p.get("iv",{}),"move_style":p.get("move_style",0)})
		f.store_string(JSON.stringify({"version":8,"rules":rules.snapshot(),"rounded_edges":rounded_edges,"pantry":pantry,"bag":bag,"generations":generations,"legendary_fruits":book.fruits,"camp_bonuses":legacy_bonuses,"next_uid":next_uid,"wave":book.cleared,"selected_wave":book.selected,"best_times":book.best,"stage_clears":book.clears,"food":food,"team":saved,"roster":roster.keys(),"stones":stones,"captures":captures,"recipes":recipe_book}))

func dodge(direction: Vector3):
	var perfect = false
	if not active or enemies.is_empty() or dash_cd > 0:
		return
	var p = team[controlled]
	if p.hp <= 0:
		return
	for enemy in enemies:
		if enemy.hp <= 0 or enemy.ailment == "freeze" or enemy.windup <= 0 or enemy.windup > 0.18:
			continue
		if enemy.zone.contains_point(p.node.position):
			ui.report.members[controlled].perfect += 1
			perfect_feedback = 0.95
			perfect = true
			cooldown = 0.0
			attack_cd = 0.0
			pulse(p.node.position,Color.AQUAMARINE)
			play_sound("perfect")
			break
	if direction == Vector3.ZERO:
		direction = -p.node.transform.basis.z
	var from_pos = p.node.position
	p.node.position += direction.normalized()*3.0
	clamp_position(p.node)
	burst(basic_type(controlled),from_pos,p.node.position,perfect,false,"perfect" if perfect else "dash")
	if not perfect:
		play_sound("dodge")
	ui.report.members[controlled].dodges += 1
	dash_cd = 1.2-0.1*legacy_bonuses[2]
	invulnerable = maxf(invulnerable,0.35)
	pulse(p.node.position,Color.WHITE)

func _input(event):
	if ui.reveal.visible and event is InputEventKey:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_ESCAPE]:
			ui.reveal.advance()
		return
	if not event is InputEventKey or not event.pressed:
		return
	var code = event.physical_keycode if event.physical_keycode else event.keycode
	if collection_open and ui.bind_panel.visible:
		get_viewport().set_input_as_handled()
		if not event.echo:
			ui.bind_panel.handle(code)
		return
	if event.echo:
		return
	var nav = bindings.resolve("menu",code)
	if ui.report.visible:
		match nav:
			KEY_ESCAPE,KEY_C: ui.report.leave(0)
			KEY_LEFT: ui.report.turn(-1)
			KEY_RIGHT: ui.report.turn(1)
		get_viewport().set_input_as_handled()
		return
	if gallery.visible:
		gallery.handle_key(bindings.resolve("gallery",code))
		get_viewport().set_input_as_handled()
		return
	if collection_open:
		var focus = get_viewport().gui_get_focus_owner()
		if focus is LineEdit:
			if code==KEY_ESCAPE:
				focus.release_focus()
				if ui.reset_panel.visible:
					ui.back()
				elif focus==search_box:
					toggle_collection()
				get_viewport().set_input_as_handled()
			return
		if ui.choice==9 and nav in [KEY_LEFT,KEY_RIGHT]:
			ui.map_region(-1 if nav==KEY_LEFT else 1)
		elif ui.choice==9 and bindings.resolve("play",code)==KEY_ENTER and nav==0:
			ui.launch_map()
		elif nav==KEY_ESCAPE:
			ui.back()
		elif nav==KEY_C and not ui.reset_panel.visible:
			toggle_collection()
		elif ui.choice in [0,1] and nav in [KEY_LEFT,KEY_RIGHT]:
			var browser = individual_picker if ui.choice==0 else picker
			browser.turn(-1 if nav==KEY_LEFT else 1)
		else:
			return
		get_viewport().set_input_as_handled()
		return
	var key = bindings.resolve("play",code)
	if not key:
		return
	get_viewport().set_input_as_handled()
	if key in [KEY_1,KEY_2,KEY_3,KEY_KP_1,KEY_KP_2,KEY_KP_3]:
		if not traveling:
			select_fighter([KEY_1,KEY_2,KEY_3,KEY_KP_1,KEY_KP_2,KEY_KP_3].find(key)%3)
		return
	match key:
		KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
			if not active:
				book.select(1 if key==KEY_BRACKETRIGHT else -1)
				notice = ""
				refresh()
		KEY_V: open_gallery()
		KEY_E: interact_camp()
		KEY_ENTER: open_expeditions()
		KEY_C: toggle_collection()
		KEY_SPACE: strike()
		KEY_Q: blast()
		KEY_R: swap_attack()
		KEY_TAB: switch_fighter()
		KEY_SHIFT: dodge(movement())
		KEY_F:
			if active:
				toggle_auto()

func _unhandled_input(event):
	if ui.reveal.visible or ui.report.visible or collection_open or gallery.visible or traveling:
		return
	if event is InputEventScreenTouch:
		if not event.pressed or event.index != 0:
			return
	elif event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
			return
	else:
		return
	var point = event.position
	if point.y < ui.HUD_TOP or point.y >= ui.HUD_BOTTOM:
		return
	if not active:
		for station in stations:
			var anchor = camera_rig.unproject_position(station.node.position+Vector3.UP)
			if anchor.distance_to(point)<54:
				walking = false
				match station.name:
					"Cooking pot": open_station(4)
					"Training stone": open_station(3)
					"Expedition gate": open_expeditions()
				return
	var ground = Plane(Vector3.UP,0).intersects_ray(camera_rig.project_ray_origin(point),camera_rig.project_ray_normal(point))
	if ground == null:
		return
	if active:
		walk_goal = Vector3(clampf(ground.x,-9,9),0,clampf(ground.z,trail_center()-7,trail_center()+7))
	else:
		walk_goal = Vector3(clampf(ground.x,Coast.BOUNDS.position.x,Coast.BOUNDS.end.x),0,clampf(ground.z,Coast.BOUNDS.position.y,Coast.BOUNDS.end.y))
	walking = true
	if active and auto_mode:
		toggle_auto()
	get_viewport().set_input_as_handled()

func movement() -> Vector3:
	var keys = Vector3(float(bindings.held(KEY_D))-float(bindings.held(KEY_A)),0,float(bindings.held(KEY_S))-float(bindings.held(KEY_W))).normalized()
	if keys != Vector3.ZERO:
		walking = false
	if walking:
		var dist = walk_goal-team[controlled].node.position
		dist.y = 0
		if dist.length() > 0.16:
			return dist.normalized()*minf(1,dist.length()*2.5)
		walking = false
	return keys

func clamp_position(n: Node3D):
	if not active:
		n.position.x = clampf(n.position.x,Coast.BOUNDS.position.x,Coast.BOUNDS.end.x)
		n.position.z = clampf(n.position.z,Coast.BOUNDS.position.y,Coast.BOUNDS.end.y)
		return
	n.position.x = clampf(n.position.x,-9,9)
	n.position.z = clampf(n.position.z,trail_center()-7,trail_center()+7)

const LEAD_SCALE = 1.2

# Keep the smallest creatures readable and the biggest inside the combat camera.
func field_extent(id: int) -> float:
	var meters = float(dex.get_species(id).get("height_dm",10))*0.1
	return clampf(1.55*pow(meters,0.40),0.70,3.15)

func measure_parts(node: Node3D, parent_pose: Transform3D, bounds: AABB) -> AABB:
	for part in node.get_children():
		if not part is Node3D or not part.visible:
			continue
		var pose = parent_pose*part.transform
		if part is MeshInstance3D and part.mesh:
			bounds = bounds.merge(pose*part.get_aabb())
		if part.get_child_count():
			bounds = measure_parts(part,pose,bounds)
	return bounds

func fit_field_toy(n: Node3D, visual: Node3D, id: int):
	# Measure once, before wobble. Long or winged toys keep their proportions.
	var bounds = measure_parts(visual,Transform3D.IDENTITY,AABB())
	var span = maxf(bounds.size.y,maxf(bounds.size.x,bounds.size.z)*0.82)
	var factor = field_extent(id)/span if span>0.001 else 1.0
	n.set_meta("field_scale",factor)
	n.set_meta("field_top",bounds.end.y*factor)
	for child in n.get_children():
		if child is Label3D:
			child.position.y = maxf(child.position.y,bounds.end.y*factor+(0.65 if child.text=="★" else 0.25))

# Animate only the mesh pivot. The root, collision range and movement stay fixed.
func pose_strike(p,visual,delta):
	visual.position.x = 0.0
	visual.rotation.y = 0.0
	if p.get("stroke_left",0.0)<=0.0:
		return
	p.stroke_left = maxf(0.0,p.stroke_left-delta)
	var t = 1.0-p.stroke_left/p.stroke_length
	var gather = smoothstep(0.0,0.16,t)*(1.0-smoothstep(0.16,0.36,t))
	var drive = smoothstep(0.15,0.43,t)*(1.0-smoothstep(0.43,1.0,t))
	var follow = smoothstep(0.32,0.59,t)*(1.0-smoothstep(0.59,1.0,t))
	var side = p.stroke_side
	var heavy = p.stroke_heavy
	visual.rotation.y = side*(0.54*gather-0.78*follow)
	visual.rotation.x += 0.19*gather-drive*(0.54 if heavy else 0.32)
	visual.position.x = side*(0.11*follow-0.08*gather)
	visual.position.z += 0.12*gather-drive*(0.66 if heavy else 0.43)
	visual.position.y += drive*(0.39 if heavy else 0.15)
	visual.scale *= Vector3(1.0+0.09*gather,1.0-0.14*gather+0.06*drive,1.0+0.11*drive)

func animate_toys(delta: float):
	animation_clock += delta
	var roaming = camp_life.list if camp_life and not active else []
	for p in team + enemies + roaming:
		var n: Node3D = p.node
		var previous: Vector3 = n.get_meta("last_position",n.position)
		var moving = Vector2(n.position.x-previous.x,n.position.z-previous.z).length() > 0.001
		n.set_meta("last_position",n.position)
		var visual = n.get_node_or_null("WobbleVisual") as Node3D
		if visual == null:
			visual = Node3D.new()
			visual.name = "WobbleVisual"
			n.add_child(visual)
			for child in n.get_children():
				if child is Node3D and child != visual and child != p.get("chest") and not child is Label3D and not child.has_meta("type_ring") and not child.has_meta("camp_alert"):
					child.reparent(visual,false)
			fit_field_toy(n,visual,p.id)
		var phase = animation_clock*10.0+float(p.id)
		var target = sin(phase)*deg_to_rad(22.0) if moving else 0.0
		visual.rotation.z = lerpf(visual.rotation.z,target,minf(1.0,delta*18.0))
		p.recoil = maxf(0.0,p.get("recoil",0.0)-delta)
		p.swing = maxf(0.0,p.get("swing",0.0)-delta)
		var squash = sin(PI*p.recoil/0.18)
		var wind = 0.0
		if p.get("windup",0)>0 and is_instance_valid(p.get("zone")):
			wind = smoothstep(0.0,0.94,1.0-p.windup/p.zone.duration)
		# Ease into the windup and release through the strike without moving the hitbox.
		var swing = sin(PI*p.swing/0.2)
		var brace = wind*0.12+squash*0.21
		var size_factor = n.get_meta("field_scale",1.0)*(LEAD_SCALE if n==team[controlled].node else 1.0)
		visual.scale = Vector3(1+brace*0.53,1-brace,1+brace*0.53)*size_factor
		visual.rotation.x = -0.32*swing+0.16*squash+wind*0.2
		visual.position.z = wind*0.12-swing*0.19
		visual.position.y = absf(sin(visual.rotation.z))*0.32+swing*0.07
		pose_strike(p,visual,delta)
		if n==team[controlled].node and p.recoil>0:
			# A short backward flinch distinguishes taking a hit from striking.
			visual.position.z += squash*0.24
			visual.rotation.y += squash*0.22

func update_battle_hud():
	dash_hint.visible = active and not enemies.is_empty()
	if dash_hint.visible:
		dash_hint.text = bindings.title(KEY_SHIFT)+("   Dodge ready" if dash_cd <= 0 else "   %.1fs" % dash_cd)
		dash_hint.modulate = Color("#9bffdb") if dash_cd <= 0 else Color.WHITE
		if perfect_feedback > 0:
			dash_hint.text = "Perfect dodge!   "+bindings.title(KEY_Q)+" ready" if cooldown <= 0 else "Perfect dodge!"
			dash_hint.modulate = Color("#85ffdf")
		if invulnerable > 0 and perfect_feedback <= 0:
			dash_hint.text = "Protected   %.1fs" % invulnerable
		dash_hint.text += "   •   %.1fs" % book.elapsed
	# The boss spawns first and enemy removals preserve array order.
	boss_meter.visible = active and not enemies.is_empty() and enemies[0].boss
	if boss_meter.visible:
		var boss = enemies[0]
		boss_meter.max_value = boss.max_hp
		boss_meter.value = maxf(0,boss.hp)
		var action = str(boss.role).to_upper()
		var warning = "   •   %s  %.1fs" % [action,boss.windup] if boss.windup > 0 else ""
		var phase = "FURY" if boss.hp <= boss.max_hp*0.5 else "BOSS"
		boss_caption.text = phase + "   %s   %d%%" % [boss.display_name,ceili(boss_meter.ratio*100)] + warning

func _process(delta):
	if ui.reveal.visible or gallery.visible or ui.report.visible:
		return
	update_battle_hud()
	animate_toys(delta)
	update_effects(delta)
	cooldown = maxf(0,cooldown-delta)
	attack_cd = maxf(0,attack_cd-delta)
	dash_cd = maxf(0,dash_cd-delta)
	perfect_feedback = maxf(0,perfect_feedback-delta)
	invulnerable = maxf(0,invulnerable-delta)
	if special_bar:
		special_bar.max_value = [3.0,2.0,5.0][int(team[controlled].get("move_style",0))]
		special_bar.value = special_bar.max_value-cooldown
	ui.tick()
	if not active:
		var spot = team[controlled].node.position
		var look = Vector3(clampf(spot.x*0.75,-7.5,7.5),0,clampf(spot.z*0.75,-6.5,5.5))
		camera_rig.position = camera_rig.position.lerp(Vector3(0,11,13)+look,minf(1,delta*5))
		camera_rig.look_at(camera_rig.position-Vector3(0,11,13))
		if camp_life:
			camp_life.tick(delta,team[controlled].node)
		if not collection_open:
			camp_walk(delta)
			if bindings.held(KEY_SPACE):
				strike()
		return
	var lead = team[controlled]
	book.elapsed += delta
	var focus = Vector3(lead.node.position.x*0.32,0,lead.node.position.z-2 if traveling else trail_center()+lead.node.position.z*0.32-trail_center()*0.32)
	camera_rig.position = camera_rig.position.lerp(Vector3(0,14,11)+focus,minf(1.0,delta*6.0))
	camera_rig.look_at(focus)
	var holding = bindings.held(KEY_SPACE) or attack_button.button_pressed
	if traveling:
		update_attack(delta,holding)
		walk_trail(delta)
		return
	credit_loot(loot.tick(delta,lead.node.position,enemies.is_empty()))
	if enemies.is_empty():
		update_attack(delta,holding)
		follow_formation(delta)
		if loot.pending.is_empty():
			finish_room()
		return
	timer += delta
	var direction = movement()
	if not auto_mode and direction != Vector3.ZERO:
		lead.node.look_at(lead.node.position+direction,Vector3.UP)
		lead.node.position += direction*delta*clampf(3.5+float(dex.get_species(lead.id).get("speed",70))*individual_factor(lead,"speed")*0.035,4.0,9.0)
		clamp_position(lead.node)
	update_attack(delta,holding)
	if enemies.is_empty():
		return
	if auto_mode and lead.hp>0:
		var target = closest_living(lead.node.position)
		if target != null:
			var destination: Vector3 = target.node.position
			if lead.node.position.distance_to(destination)>1.3:
				lead.node.look_at(destination,Vector3.UP)
				lead.node.position = lead.node.position.move_toward(destination,delta*3.0)
			if timer>=0.7 and lead.node.position.distance_to(destination)<1.8:
				basic_hit(controlled,target,false,true)
				begin_swing(lead)
	follow_formation(delta)
	for e in enemies:
		var target = team[controlled]
		if target.hp <= 0:
			continue
		if e.hp <= 0:
			continue
		e.ailment_time = maxf(0,e.ailment_time-delta)
		if e.ailment_time <= 0:
			e.ailment = ""
		if e.ailment in ["burn","poison"]:
			ui.report.hit(e.get("ailment_slot",controlled),e,(18+difficulty()*3)*delta,true)
		if e.hp <= 0 or e.ailment == "freeze":
			continue
		var distance = e.node.position.distance_to(target.node.position)
		if distance > 0.05 and e.windup <= 0:
			var offset: Vector3 = target.node.position-e.node.position
			e.node.rotation.y = lerp_angle(e.node.rotation.y,atan2(-offset.x,-offset.z),minf(1.0,delta*12.0))
		e.attack_wait = maxf(0,e.attack_wait-delta)
		if e.windup > 0:
			e.windup -= delta
			e.zone.progress(e.windup)
			if e.windup <= 0:
				enemy_impact(e,target)
				e.attack_wait = 2.1 if e.role == "lob" else 1.2
				if e.boss:
					e.step = (e.step+1)%BOSS_MOVES[biome].size()
					e.role = BOSS_MOVES[biome][e.step]
					if e.hp <= e.max_hp*0.5:
						e.attack_wait = 0.65
		elif distance > float({"bite":1.4,"flank":1.4,"rush":5.5,"lob":8.0,"slam":2.6,"ring":5.7,"cross":24.0}[e.role]):
			var goal: Vector3 = target.node.position
			if e.role == "flank" and distance > 3.0:
				var approach: Vector3 = e.node.position.direction_to(goal)
				goal += Vector3(-approach.z,0,approach.x)*minf(3.5,distance*0.65)
			e.node.position = e.node.position.move_toward(goal,delta*e.speed*(0.45 if e.ailment == "paralysis" else 1.0))
			clamp_position(e.node)
		elif e.attack_wait <= 0:
			e.zone = preload("res://attack_zone.gd").new()
			add_child(e.zone)
			e.endpoint = e.zone.arm(e.node.position,target.node.position,e.role)
			e.zone.telegraph(enemy_type(e),e.node.position,ui.ui_font)
			e.windup = e.zone.duration
			if e.boss or e.zone.contains_point(target.node.position):
				play_sound("warning")
	if lead.hp <= 0:
		switch_fighter()
		if team[controlled].hp <= 0:
			for e in enemies:
				if is_instance_valid(e.zone):
					e.zone.queue_free()
				e.node.queue_free()
			enemies.clear()
			reset_chain()
			credit_loot(loot.bank_all())
			return_home()
			wave = book.cleared
			save_game()
			play_sound("defeat")
			notice = "Nuzlocke ended. Reset this slot in Settings." if run_over() else "Team defeated. Loot and recruits kept."
			refresh()
			return
	if timer >= 0.7 or enemies.any(func(enemy): return enemy.hp <= 0):
		if timer >= 0.7:
			timer = 0
		cleanup()
