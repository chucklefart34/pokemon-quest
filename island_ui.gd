extends Control

const INK = Color("#201e32")
const NAVY = Color("#302f49")
const SLATE = Color("#494665")
const CREAM = Color("#fff8e7")
const MUTED = Color("#b9d3d9")
const MINT = Color("#95ed97")
const GOLD = Color("#ffc542")
const CORAL = Color("#ff846e")
const SKY = Color("#85cefa")
var g
const Portrait = preload("res://toy_sprite.gd")
const Grid = preload("res://portrait_grid.gd")
var report = preload("res://run_report.gd").new()
var card_icons = []
var slots = []
var slot_icons = []
var species_icon
var species_caption
var charge: ProgressBar
var top = Control.new()
var dock = Control.new()
var home = Control.new()
var fight = Control.new()
var construction = Control.new()
var overlay = ColorRect.new()
var pages = []
var tabs = []
var card_names = []
var card_info = []
var bars = []
var resources = []
var step_marks = []
var menu_note: Label
var context: Label
var summary: Label
var detail: Label
var roster_note: Label
var room_info: Label
var build_buttons = []
var previous: Button
var following: Button
var dodge_button: Button
var choice = 0
var guide: Label
var portrait: TextureRect
var stew_target: Label

func box(color: Color, radius = 12, border = Color.TRANSPARENT, depth = 0) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.border_color = border
	style.set_border_width_all(2 if border.a > 0 else 0)
	style.shadow_size = depth
	style.shadow_offset = Vector2(0,3)
	style.shadow_color = Color(0.03,0.08,0.14,0.24)
	return style

func put(parent, item, x, y, w, h):
	parent.add_child(item)
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)
	if item is Label or item is Panel or item is ProgressBar or item.get_class() == "Control":
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return item

func plate(parent,x,y,w,h,color = INK):
	var node = put(parent,Panel.new(),x,y,w,h)
	node.add_theme_stylebox_override("panel",box(color,7,Color.TRANSPARENT,4))
	return node

func label(parent, value, x,y,w,h, font_size = 16, tint = CREAM, centered = false):
	var node = put(parent,Label.new(),x,y,w,h)
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",tint)
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	node.clip_text = true
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.text = value
	return node

func paint(button, tint):
	var fg = INK if tint.get_luminance() > 0.38 else CREAM
	for state in ["normal","pressed","hover","disabled","hover_pressed"]:
		var shade = tint
		if state == "hover":
			shade = tint.lightened(0.11)
		elif state in ["pressed","hover_pressed"]:
			shade = tint.darkened(0.12)
		elif state == "disabled":
			shade = NAVY
		button.add_theme_stylebox_override(state,box(shade,6,shade.lightened(0.18),3))
		button.add_theme_color_override("font_"+state+"_color",MUTED if state == "disabled" else fg)
	button.add_theme_color_override("font_color",fg)
	button.add_theme_color_override("font_focus_color",fg)

func action(parent,value,x,y,w,h,fn,tint = SLATE):
	var button = put(parent,Button.new(),x,y,w,h)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	button.text = value
	button.add_theme_font_size_override("font_size",16)
	paint(button,tint)
	if fn.is_valid():
		button.pressed.connect(fn)
	return button

func meter(parent,x,y,w,h,tint):
	var bar = ProgressBar.new()
	bar.show_percentage = false
	put(parent,bar,x,y,w,h)
	bar.add_theme_stylebox_override("background",box(Color("#0c1d30"),5))
	bar.add_theme_stylebox_override("fill",box(tint,5))
	return bar

func options(parent,x,y,w,items):
	var field = OptionButton.new()
	field.fit_to_longest_item = false
	put(parent,field,x,y,w,38)
	field.clip_text = true
	paint(field,SLATE)
	field.add_theme_constant_override("h_separation",9)
	for item in items:
		field.add_item(item)
	return field

func mount(game):
	g = game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Theme.new()
	theme.default_font_size = 16
	theme.set_color("font_color","Label",CREAM)
	theme.set_color("font_color","CheckButton",CREAM)
	theme.set_color("font_color","LineEdit",CREAM)
	theme.set_color("font_placeholder_color","LineEdit",MUTED)
	var input = box(SLATE,10)
	input.content_margin_left = 12
	theme.set_stylebox("normal","LineEdit",input)
	build_header()
	build_dock()
	build_editor()
	build_box()
	add_child(g.gallery)
	put(self,report,0,0,1152,720)
	report.mount(self)

func build_header():
	put(self,top,0,0,1152,720)
	plate(top,18,16,474,76)
	context = label(top,"",36,23,420,21,13,MINT)
	put(top,g.stage_label,36,44,450,36)
	g.stage_label.add_theme_font_size_override("font_size",21)
	g.stage_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	room_info = label(top,"",36,44,322,35,19)
	for i in range(3):
		var mark = put(top,ColorRect.new(),368+35*i,57,29,8)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		step_marks.append(mark)
	var colors = [CORAL,SKY,GOLD,MINT]
	for i in range(4):
		var x = 536+150*i
		plate(top,x,16,144,63)
		var icon = preload("res://resource_icon.gd").new()
		icon.kind = i
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		put(top,icon,x+9,34,28,28)
		label(top,["FOOD","POWER STONES","RAID FRUIT","COLLECTED"][i],x+42,20,102,21,11,colors[i])
		resources.append(label(top,"",x+42,39,100,33,18))
	put(top,g.dash_hint,27,96,350,30)
	g.dash_hint.add_theme_color_override("font_outline_color",INK)
	g.dash_hint.add_theme_constant_override("outline_size",5)
	g.dash_hint.hide()
	put(top,g.boss_meter,388,102,376,30)
	g.boss_meter.show_percentage = false
	g.boss_meter.add_theme_stylebox_override("background",box(INK,10))
	g.boss_meter.add_theme_stylebox_override("fill",box(Color("#c64a47"),10))
	put(g.boss_meter,g.boss_caption,0,0,376,30)
	g.boss_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.boss_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	g.boss_caption.add_theme_color_override("font_outline_color",INK)
	g.boss_caption.add_theme_constant_override("outline_size",4)
	g.boss_meter.hide()
	put(top,g.reward_feed,782,93,346,20)
	g.reward_feed.mouse_filter = Control.MOUSE_FILTER_IGNORE

func build_dock():
	put(self,dock,0,0,1152,720)
	plate(dock,18,562,1116,37,Color("#14283bf5"))
	g.status = label(dock,"",32,562,1088,37,16,CREAM,true)
	for i in range(3):
		var card = action(dock,"",18+i*197,609,189,95,g.select_fighter.bind(i),NAVY)
		g.team_cards.append(card)
		card_icons.append(put(card,Portrait.new(),4,4,54,54))
		card_names.append(label(card,"",59,6,126,25,15))
		card_info.append(label(card,"",57,34,128,23,12,MUTED))
		bars.append(meter(card,12,68,165,10,MINT))
	put(dock,camp_tools,18,110,148,172)
	action(camp_tools,"Mix fruit",0,0,146,48,g.open_station.bind(4),GOLD)
	action(camp_tools,"Recipes",0,57,146,48,g.open_station.bind(2),MINT)
	action(camp_tools,"Stones",0,114,146,48,g.open_station.bind(3),SKY)
	put(dock,home,612,609,522,95)
	previous = action(home,"‹",0,0,42,42,change_stage.bind(-1))
	following = action(home,"›",48,0,42,42,change_stage.bind(1))
	action(home,"Team",98,0,177,42,g.toggle_collection,MINT)
	action(home,"Build   B",0,51,131,44,g.build_key.bind(KEY_B))
	action(home,"Models   V",139,51,136,44,g.open_gallery)
	action(home,"Expedition   ›",284,0,238,57,g.start_wave,GOLD)
	summary = label(home,"",284,60,238,32,14,CREAM,true)
	summary.add_theme_color_override("font_outline_color",INK)
	summary.add_theme_constant_override("outline_size",5)
	put(dock,fight,612,609,522,95)
	g.attack_button = action(fight,"Attack   Space",0,0,151,63,Callable(),GOLD)
	g.attack_button.button_down.connect(g.strike)
	g.attack_button.tooltip_text = "Hold Space to chain attacks"
	g.move_button = action(fight,"Special",159,0,205,63,g.blast,MINT)
	g.auto_button = action(fight,"Auto",372,0,150,42,g.toggle_auto)
	dodge_button = action(fight,"Dodge",372,50,150,45,func(): g.dodge(g.movement()))
	g.special_bar = meter(fight,159,75,205,10,SKY)
	g.special_bar.max_value = 3
	charge = meter(fight,0,75,151,10,MINT)
	fight.hide()

func change_stage(step):
	g.book.select(step)
	g.notice = ""
	g.refresh()

func build_editor():
	put(self,construction,0,0,1152,720)
	guide = label(construction,"",18,521,1116,38,17,GOLD,true)
	guide.add_theme_color_override("font_outline_color",INK)
	guide.add_theme_constant_override("outline_size",5)
	plate(construction,18,565,1116,139)
	put(construction,g.build_help,30,574,1092,56)
	g.build_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.build_help.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	g.build_help.hide()
	var keys = [KEY_1,KEY_2,KEY_3,KEY_LEFT,KEY_RIGHT,KEY_R,KEY_U,KEY_ENTER,KEY_ESCAPE]
	var titles = ["Garden","Yard","Windmill","‹ Plot","Plot ›","Rotate","Upgrade","Place","Close"]
	for i in range(keys.size()):
		build_buttons.append(action(construction,titles[i],32+i*122,638,112,48,g.build_key.bind(keys[i]),GOLD if i == 7 else SLATE))
	construction.hide()

func build_box():
	put(self,overlay,0,0,1152,720)
	overlay.color = Color("#091724cf")
	g.collection_panel = put(overlay,PanelContainer.new(),76,54,1000,612)
	g.collection_panel.add_theme_stylebox_override("panel",box(INK,10,GOLD,8))
	var body = Control.new()
	g.collection_panel.add_child(body)
	label(body,"Base camp",28,15,248,46,28)
	action(body,"Close   Esc",840,20,130,39,g.toggle_collection)
	roster_note = label(body,"",286,25,542,30,16,MINT)
	plate(body,24,84,327,436,NAVY)
	label(body,"ACTIVE TEAM",46,103,281,21,14,MINT)
	g.slot_picker = options(body,46,135,281,[])
	g.slot_picker.hide()
	for i in range(3):
		g.slot_picker.add_item("Slot %d" % (i+1),i)
		var key = action(body,"",46+i*95,127,89,64,choose_slot.bind(i))
		slots.append(key)
		slot_icons.append(put(key,Portrait.new(),5,2,79,60))
	g.slot_picker.item_selected.connect(func(_i):
		g.socket = -1
		sync_slot()
	)
	detail = label(body,"",46,193,281,91,15)
	label(body,"MOVE STYLE",46,284,281,22,13,MUTED)
	g.move_picker = options(body,46,310,281,["Balanced move","Quick move","Heavy move"])
	g.move_picker.item_selected.connect(g.set_move_style)
	action(body,"Training stones",46,365,281,40,switch_page.bind(3),GOLD)
	action(body,"Heal team   •   3 food",46,417,281,40,g.cook)
	if g.sandbox_mode:
		action(body,"Toggle shiny lead",46,467,281,36,g.toggle_shiny)
	else:
		label(body,"Choose a slot before equipping.",46,467,281,34,14,MUTED)
	for i in range(6):
		tabs.append(action(body,["Recruits","Evolution","Kitchen","Stones","Mix fruit","Settings"][i],374+i*100,84,96,44,switch_page.bind(i)))
		pages.append(put(body,Control.new(),374,144,596,375))
	var recruits = pages[0]
	g.sort_picker = options(recruits,0,0,272,["Newest","hp","attack","defense","special_attack","special_defense","speed","Overall"])
	g.shiny_filter = put(recruits,CheckButton.new(),317,0,245,40)
	g.shiny_filter.text = "Shinies only"
	g.individual_picker = put(recruits,Grid.new(),0,48,298,327)
	g.individual_picker.setup(self,"recruits",298,327)
	g.individual_picker.item_selected.connect(func(_i): g.show_individual())
	g.sort_picker.item_selected.connect(func(_i): g.refresh_individuals())
	g.shiny_filter.toggled.connect(func(_v): g.refresh_individuals())
	plate(recruits,311,48,285,177,NAVY)
	portrait = put(recruits,Portrait.new(),405,50,98,74)
	g.stat_details = label(recruits,"",315,126,277,96,14,CREAM,true)
	action(recruits,"Lock / unlock",311,232,285,43,g.lock_recruit)
	action(recruits,"Train with duplicate",311,281,285,43,g.train_recruit,CORAL).tooltip_text = "Consumes one unlocked, non-shiny duplicate for 150 XP."
	action(recruits,"Equip in selected slot",311,330,285,45,g.equip_individual,MINT)
	var evolution = pages[1]
	g.search_box = put(evolution,LineEdit.new(),0,0,318,41)
	g.search_box.placeholder_text = "Search name or number"
	g.search_box.text_changed.connect(func(_v): g.populate_picker())
	var owned = put(evolution,CheckButton.new(),352,0,244,42)
	owned.text = "Owned only"
	owned.toggled.connect(filter_owned)
	g.picker = put(evolution,Grid.new(),0,48,298,327)
	g.picker.setup(self,"species",298,327)
	g.picker.item_selected.connect(func(_i): show_species())
	plate(evolution,311,48,285,219,NAVY)
	species_icon = put(evolution,Portrait.new(),386,49,135,117)
	species_caption = label(evolution,"",314,165,279,31,18,MINT,true)
	label(evolution,"Evolution needs Lv.16 and an unlocked\ngeneration. This selection also sets\nyour Species stew target.",315,198,277,65,14,MUTED,true)
	action(evolution,"Evolve selected teammate",311,277,285,46,g.evolve,GOLD)
	if g.sandbox_mode:
		action(evolution,"Equip species for testing",311,330,285,44,g.equip_selected)
	var settings = pages[5]
	plate(settings,0,0,596,190,NAVY)
	label(settings,"MODEL EDGES",22,14,540,28,15,MINT)
	label(settings,"Choose the finish for your team, encounters and previews.\nFaces stay flat and eyes stay square.",22,48,556,60,16)
	soft = action(settings,"Rounded",22,120,270,50,g.set_edges.bind(true))
	sharp = action(settings,"Sharp",304,120,270,50,g.set_edges.bind(false))
	var mixing = pages[4]
	label(mixing,"FRUIT BASKET    /    Tap a flavor to add one",0,0,594,28,15,MINT)
	for i in range(5):
		fruit_keys.append(action(mixing,"",i*120,36,114,56,add_fruit.bind(i),TINTS[i]))
		portions.append(action(mixing,"",i*120,145,114,50,take_out.bind(i)))
	label(mixing,"YOUR POT    /    Tap an ingredient to remove it",0,108,594,28,15,MINT)
	mix_result = label(mixing,"",0,202,594,40,18,GOLD,true)
	label(mixing,"The two strongest flavors decide the type. Find fruit in dungeons.",0,246,594,38,15,MUTED,true)
	action(mixing,"Generations",0,300,180,56,switch_page.bind(2))
	mix_button = action(mixing,"Cook five fruit",190,300,404,56,g.mix_fruit,GOLD)
	var kitchen = pages[2]
	label(kitchen,"CHOOSE A RECIPE",0,0,350,24,13,MUTED)
	g.recipe_picker = options(kitchen,0,31,596,["Species stew","Water soup","Fire curry","Grass salad","Electric broth","Normal porridge","Fighting hotpot","Flying soufflé","Poison gumbo","Ground roast","Rock crumble","Bug bisque","Ghost pudding","Steel fondue","Psychic parfait","Ice sorbet","Dragon noodles","Dark chili","Fairy shortcake","Legendary Fruit Feast"])
	g.recipe_picker.item_selected.connect(func(_i):
		g.update_recipe_cost()
		update_target()
	)
	stew_target = label(kitchen,"",0,327,595,38,15,MUTED,true)
	plate(kitchen,0,89,596,151,NAVY)
	label(kitchen,"GENERATIONS    /    Select any combination or leave all off for all unlocked",12,95,575,29,14,MINT)
	for i in range(9):
		gen_keys.append(action(kitchen,str(i+1),12+i*57,130,50,44,toggle_gen.bind(i+1)))
	action(kitchen,"All",527,130,55,44,toggle_gen.bind(0),GOLD)
	label(kitchen,"5 food for a random recruit of the selected type.\nLegendary Feast costs 5 fruits after clearing Gen 9.",12,178,572,58,16)
	var stones_page = pages[3]
	progress_text = label(stones_page,"",0,0,596,34,16,GOLD)
	for i in range(9):
		sockets.append(action(stones_page,"",i%3*200,42+int(i/3)*58,194,51,pick_socket.bind(i)))
	stone_bag = options(stones_page,0,228,596,[])
	stone_bag.item_selected.connect(func(i): g.selected_gem = i)
	action(stones_page,"Equip in free slot",0,284,290,52,g.equip_stone,MINT)
	action(stones_page,"Remove selected",300,284,296,52,g.remove_stone,CORAL)
	label(stones_page,"Every 10 defeated foes unlock a slot for each surviving teammate.",0,340,596,34,15,MUTED)
	g.cook_button = action(kitchen,"Cook & recruit",0,260,596,58,g.recruit,GOLD)
	menu_note = label(body,"",26,536,942,52,17,GOLD,true)
	switch_page(0)
	g.collection_panel.hide()
	overlay.hide()

var soft: Button
var sharp: Button
var camp_tools = Control.new()
var fruit_keys = []
var portions = []
var mix_result: Label
var mix_button: Button
const TINTS = [Color("#ff9ec8"),Color("#ff8863"),Color("#ffdf68"),Color("#83cafe"),Color("#95ed97")]

func add_fruit(i):
	if g.pot.size() < 5 and g.pot.count(i) < g.pantry[i]:
		g.pot.append(i)
		show_mix()

func take_out(i):
	if i < g.pot.size():
		g.pot.remove_at(i)
		show_mix()

func show_mix():
	for i in range(5):
		fruit_keys[i].text = "%s  ×%d" % [g.FLAVORS[i],g.pantry[i]-g.pot.count(i)]
		fruit_keys[i].disabled = g.pot.size() == 5 or g.pot.count(i) >= g.pantry[i]
		var filled = i < g.pot.size()
		portions[i].text = g.FLAVORS[g.pot[i]]+"  ×" if filled else "+ "
		paint(portions[i],TINTS[g.pot[i]] if filled else NAVY)
	var dish = g.blend()
	mix_button.disabled = not dish
	var region = "All unlocked" if g.generations.is_empty() else "Gen "+", ".join(g.generations.map(func(i): return str(i)))
	mix_result.text = (g.recipe_picker.get_item_text(dish) if dish else "%d / 5 fruit" % g.pot.size())+"   •   "+region

var gen_keys = []
var stone_bag: OptionButton
var sockets = []
var progress_text: Label

func toggle_gen(id):
	if id == 0:
		g.generations.clear()
	elif id in g.generations:
		g.generations.erase(id)
	elif id <= g.book.unlocked_generation():
		g.generations.append(id)
	g.save_game()
	update_target()

func pick_socket(index):
	g.socket = index
	sync_slot()

func filter_owned(enabled):
	g.owned_only = enabled
	g.populate_picker()

func switch_page(index):
	choice = index
	for i in range(pages.size()):
		pages[i].visible = i == index
		paint(tabs[i],MINT if i == index else NAVY)

	if g.collection_open:
		sync_slot()
		show_preview()
		update_target()

func update_target():
	for i in range(gen_keys.size()):
		gen_keys[i].disabled = i+1 > g.book.unlocked_generation()
		paint(gen_keys[i],MINT if i+1 in g.generations else SLATE)
	if g.recipe_picker.selected > 0:
		stew_target.text = "Random legendary from selected generations" if g.recipe_picker.selected == g.FRUIT_RECIPE else "Random "+g.TYPES[g.recipe_picker.selected].capitalize()+" recruit   •   Both type slots count"
		return
	var id = g.picker.get_selected_id()
	var species = g.dex.get_species(id)
	var eligible = not species.is_empty() and not g.restricted_species(species) and g.eligible_gen(int(species.get("generation",1)))
	stew_target.text = "Species stew target   •   "+str(species.name) if eligible else "Species stew   •   Random unlocked species"

func choose_slot(i):
	g.slot_picker.select(i)
	g.socket = -1
	sync_slot()

func show_species():
	if not g.picker or not species_icon:
		return
	var id = g.picker.get_selected_id()
	species_icon.visible = id>0
	species_caption.text = "No matches"
	if id>0 and choice==1 and g.collection_open:
		species_icon.show_toy(g,id,false)
		species_caption.text = str(g.dex.get_species(id).get("name","Visitor"))
	update_target()

func show_preview():
	portrait.visible = g.collection_open and choice==0 and g.individual_picker.selected>=0
	if portrait.visible:
		var entry = g.captures[g.individual_picker.get_selected_id()]
		portrait.show_toy(g,entry.id,entry.shiny)
	if choice==1 and g.collection_open:
		show_species()

func sync_slot():
	paint(soft,MINT if g.rounded_edges else SLATE)
	paint(sharp,SLATE if g.rounded_edges else MINT)
	if choice == 4:
		show_mix()
	if g.team.is_empty():
		return
	var member = g.team[maxi(0,g.slot_picker.selected)]
	g.move_picker.select(int(member.get("move_style",0)))
	for i in range(3):
		paint(slots[i],MINT if i==g.slot_picker.selected else SLATE)
		slot_icons[i].show_toy(g,g.team[i].id,g.team[i].shiny)
	detail.text = str(g.dex.get_species(member.id).name)+"\nLevel %d    •    %s\nHP %d / %d    ATK %d\n%d Power Stones equipped" % [member.level,g.Training.progress(member),member.hp,member.max_hp,member.attack,member.stone]

	if choice != 3:
		return
	g.normalize_gems(member)
	var capacity = g.stone_slots(member)
	progress_text.text = "%d / %d slots filled    •    %d foes defeated    •    %s" % [member.stone,capacity,member.wins,"Max slots" if capacity >= 9 else "%d to next slot" % (capacity*10-member.wins)]
	for i in range(9):
		var key = sockets[i]
		key.disabled = i >= member.stone
		key.text = ("+%d HP   +%d ATK" % member.gems[i]) if i < member.stone else ("Free slot" if i < capacity else "Locked   /   %d wins" % (i*10))
		paint(key,GOLD if i == g.socket else SLATE)
	stone_bag.clear()
	for gem in g.bag:
		stone_bag.add_item("Power stone     +%d HP     +%d ATK" % gem)
	if g.bag.is_empty():
		stone_bag.add_item("No spare stones   •   Clear a dungeon to earn one")
	else:
		stone_bag.select(clampi(g.selected_gem,0,g.bag.size()-1))

func redraw():
	var building = g.plots.editing
	overlay.visible = g.collection_open
	show_preview()
	g.collection_panel.visible = g.collection_open
	dock.visible = not building
	construction.visible = building
	if building:
		guide.text = g.notice
	camp_tools.visible = not g.active and not g.collection_open
	home.visible = not g.active
	fight.visible = g.active
	previous.disabled = g.book.selected <= 1
	following.disabled = g.book.selected >= g.book.limit()
	summary.text = g.book.summary()
	context.text = "CAMP   /   BUILD" if building else ("TEST CAMP" if g.sandbox_mode else "BASE CAMP")
	g.stage_label.visible = not g.active
	g.stage_label.text = g.book.stage_name(g.book.selected) if not building else "Choose a plot"
	room_info.visible = g.active
	if g.active:
		context.text = g.book.stage_name(g.wave).to_upper()
		room_info.text = "%s   •   %d foes" % [g.biome_names[g.biome],g.enemies.size()]
	for i in range(3):
		step_marks[i].visible = g.active
		step_marks[i].color = MINT if i < g.room-1 else (GOLD if i == g.room-1 else SLATE)
		if building:
			paint(build_buttons[i],MINT if i == g.plots.selected else SLATE)
	var counts = [str(g.food),str(g.stones),str(g.book.fruits),"%d / 1025" % g.roster.size()]
	for i in range(4):
		resources[i].text = counts[i]
	charge.max_value = 0.35
	for i in range(3):
		var member = g.team[i]
		var species = str(g.dex.get_species(member.id).get("name","Visitor"))
		var card = g.team_cards[i]
		card_names[i].text = ("★ " if member.shiny else "") + species
		card_names[i].add_theme_color_override("font_color",GOLD if member.shiny else CREAM)
		card_info[i].text = "Lv.%d   •   %s" % [member.level,("%d / %d HP" % [member.hp,member.max_hp]) if g.active else g.Training.progress(member)]
		bars[i].max_value = member.max_hp
		bars[i].value = member.hp
		card.add_theme_stylebox_override("normal",box(NAVY,12,MINT if i == g.controlled else SLATE,3))
		card.modulate = Color.WHITE if member.hp > 0 or not g.active else Color("#98a5ac")
		card.tooltip_text = "%s   •   %d HP   •   %d attack" % [species,member.hp,member.attack]
		card_icons[i].show_toy(g,member.id,member.shiny)
		slots[i].tooltip_text = species
	g.status.text = g.notice if not g.notice.is_empty() else "Tap ground to move    •    Tap a station to use it    •    WASD also works"
	g.status.tooltip_text = g.status.text
	g.auto_button.text = "Auto on" if g.auto_mode else "Auto off"
	g.move_button.text = str(g.elemental_profile(g.team[g.controlled].id).name)+"   Q"
	if g.collection_open:
		sync_slot()
		roster_note.text = "%d recruits    •    %d shiny    •    %d food    •    %d stones    •    %d fruit" % [g.captures.size(),g.shiny_count,g.food,g.stones,g.book.fruits]
		menu_note.text = g.notice if not g.notice.is_empty() else "Select a team slot on the left to manage your party."
		menu_note.tooltip_text = menu_note.text

func tick():
	if not g.active:
		return
	charge.value = maxf(0.0,0.35-g.attack_cd)
	dodge_button.text = "Dodge   Shift" if g.dash_cd <= 0 else "Dodge   %.1f" % g.dash_cd
	dodge_button.disabled = g.dash_cd > 0
	if g.cooldown > 0:
		g.move_button.text = "Charging   %.1fs" % g.cooldown
	elif g.move_button.text.begins_with("Charging"):
		g.move_button.text = str(g.elemental_profile(g.team[g.controlled].id).name)+"   Q"
