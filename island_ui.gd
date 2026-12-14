extends Control

# Seafoam palette: deep teal panels, foam-white text and bright mint/gold buttons.
const INK = Color("#0b3a44")     # panel
const NAVY = Color("#125260")    # inset card
const SLATE = Color("#1c7482")   # plain button
const CREAM = Color("#f2fff8")   # main text
const MUTED = Color("#a9e2d6")   # secondary text
const MINT = Color("#70efd0")
const GOLD = Color("#ffda70")
const CORAL = Color("#ff9b7c")
const SKY = Color("#8de8fb")
const ORANGE = Color("#ffb45e")
const EDGE = Color("#2a8e9a")    # panel trim
const LIP = Color("#072c34")     # button underside
const DEEP = Color("#062a32")    # text outline / shadows

static func tone(tint: Color) -> Color:
	return tint

static func light(tint: Color) -> bool:
	return tint.get_luminance() > 0.5
var g
const Portrait = preload("res://toy_sprite.gd")
const Grid = preload("res://portrait_grid.gd")
var leader_arrow = preload("res://leader_arrow.gd").new()
var reveal = preload("res://cook_reveal.gd").new()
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
var overlay = ColorRect.new()
var pages = []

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
var previous: Button
var following: Button
var dodge_button: Button
var switch_type: Button
var last_type = ""
var next_refresh = 0.0
var choice = 0
var portrait: TextureRect
var stew_target: Label

func box(color: Color, radius = 14, border = Color.TRANSPARENT, depth = 0) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.corner_detail = 10
	style.anti_aliasing_size = 0.8
	style.border_color = border
	style.set_border_width_all(3 if border.a > 0 else 0)
	style.shadow_size = depth
	style.shadow_offset = Vector2(0,depth*0.6)
	style.shadow_color = Color(0.29,0.17,0.07,0.22)
	return style

# A card with a thicker bottom edge, like a pressed paper cut-out.
func card(color: Color, radius = 18, edge = EDGE, lip = 6) -> StyleBoxFlat:
	var style = box(color,radius,edge,0)
	style.border_width_bottom = lip
	style.shadow_size = 6
	style.shadow_offset = Vector2(0,4)
	style.shadow_color = Color(0.29,0.17,0.07,0.16)
	return style

func put(parent, item, x, y, w, h):
	parent.add_child(item)
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)
	if item is Label or item is Panel or item is ProgressBar or item.get_class() == "Control":
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return item

func sew(parent,x,y,w,h,radius = 14):
	var line = put(parent,preload("res://stitch.gd").new(),x,y,w,h)
	line.radius = radius
	return line

# Full-width HUD strip with a bright trim on the side facing the play field.
func bar(parent,y,h,trim_bottom: bool):
	var strip = put(parent,Panel.new(),0,y,1152,h)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(INK,0.86)
	style.border_color = EDGE
	style.shadow_color = Color(DEEP,0.35)
	style.shadow_size = 8
	if trim_bottom:
		style.border_width_bottom = 5
	else:
		style.border_width_top = 5
	strip.add_theme_stylebox_override("panel",style)
	var groove = put(parent,ColorRect.new(),0,y+h-10 if trim_bottom else y+5,1152,2)
	groove.color = Color(MINT,0.25)
	return strip

func plate(parent,x,y,w,h,color = INK):
	var node = put(parent,Panel.new(),x,y,w,h)
	if color == INK:
		node.add_theme_stylebox_override("panel",card(INK,20,EDGE,6))
	else:
		node.add_theme_stylebox_override("panel",card(color,14,color.darkened(0.09),3))
	return node

func label(parent, value, x,y,w,h, font_size = 16, tint = CREAM, centered = false):
	var node = put(parent,Label.new(),x,y,w,h)
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",tone(tint))
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	node.clip_text = true
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.text = value
	return node

# White text with a thick coloured outline, used for titles and over the 3D world.
func shout(node: Control, outline: Color, size = 7, fill = Color.WHITE):
	node.add_theme_color_override("font_color",fill)
	node.add_theme_color_override("font_outline_color",outline)
	node.add_theme_constant_override("outline_size",size)
	# A solid drop under the outline makes the block letters read as little voxels.
	node.add_theme_color_override("font_shadow_color",outline)
	node.add_theme_constant_override("shadow_offset_x",0)
	node.add_theme_constant_override("shadow_offset_y",4)
	node.add_theme_constant_override("shadow_outline_size",size)

func pill(tint: Color, lip: Color, drop: int, radius = 14) -> StyleBoxFlat:
	var style = box(tint,radius,lip,0)
	style.set_border_width_all(2)
	style.border_width_bottom = drop
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 2+(6-drop)
	style.content_margin_bottom = 2
	return style

func paint(button, tint):
	var soft = light(tint)
	var lip = tint.darkened(0.5) if soft else LIP
	var fg = INK if soft else CREAM
	var line = Color.TRANSPARENT
	var looks = {
		"normal":pill(tint,lip,6),
		"hover":pill(tint.lightened(0.1),lip,6),
		"pressed":pill(tint.darkened(0.06),lip,2),
		"hover_pressed":pill(tint.darkened(0.06),lip,2),
		"disabled":pill(Color("#15505b"),Color("#0b3a44"),4),
		"focus":StyleBoxEmpty.new()
	}
	for state in looks:
		button.add_theme_stylebox_override(state,looks[state])
	for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]:
		button.add_theme_color_override(state,fg)
	button.add_theme_color_override("font_disabled_color",Color("#5d98a0"))
	button.add_theme_color_override("font_outline_color",line)
	button.add_theme_constant_override("outline_size",0)

func action(parent,value,x,y,w,h,fn,tint = SLATE):
	var button = put(parent,Button.new(),x,y,w,h)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	button.text = value
	button.add_theme_font_size_override("font_size",15)
	paint(button,tint)
	if fn.is_valid():
		button.pressed.connect(g.play_sound.bind("tap"))
		button.pressed.connect(fn)
	return button

func meter(parent,x,y,w,h,tint):
	var bar = ProgressBar.new()
	bar.show_percentage = false
	put(parent,bar,x,y,w,h)
	var back = box(DEEP,h)
	back.set_border_width_all(2)
	back.border_color = DEEP
	bar.add_theme_stylebox_override("background",back)
	var fill = box(tint,h)
	fill.border_width_top = 0
	bar.add_theme_stylebox_override("fill",fill)
	return bar

func options(parent,x,y,w,items):
	var field = OptionButton.new()
	field.fit_to_longest_item = false
	put(parent,field,x,y,w,42)
	field.clip_text = true
	paint(field,SLATE)
	field.add_theme_constant_override("h_separation",9)
	field.add_theme_icon_override("arrow",glyph("arrow"))
	for item in items:
		field.add_item(item)
	return field

# Small hand-drawn controls, rendered once at 3x and scaled down for smooth edges.
var glyph_cache = {}
func glyph(kind: String) -> Texture2D:
	if glyph_cache.has(kind):
		return glyph_cache[kind]
	var dims = {"arrow":Vector2i(18,12),"box_on":Vector2i(26,26),"box_off":Vector2i(26,26),"switch_on":Vector2i(46,26),"switch_off":Vector2i(46,26),"knob":Vector2i(24,24)}[kind]
	var k = 3
	var img = Image.create(dims.x*k,dims.y*k,false,Image.FORMAT_RGBA8)
	img.fill(Color(0,0,0,0))
	var w = dims.x*k
	var h = dims.y*k
	var blob = func(cx,cy,r,c):
		for py in range(maxi(0,cy-r),mini(h,cy+r+1)):
			for px in range(maxi(0,cx-r),mini(w,cx+r+1)):
				if (px-cx)*(px-cx)+(py-cy)*(py-cy) <= r*r:
					img.set_pixel(px,py,c)
	var rounded = func(x0,y0,x1,y1,r,c):
		for py in range(y0,y1):
			for px in range(x0,x1):
				var dx = maxi(0,maxi(x0+r-px,px-(x1-1-r)))
				var dy = maxi(0,maxi(y0+r-py,py-(y1-1-r)))
				if dx*dx+dy*dy <= r*r:
					img.set_pixel(px,py,c)
	match kind:
		"arrow":
			for py in range(h):
				var half = int((h-py)*0.75)
				for px in range(w/2-half,w/2+half):
					if px >= 0 and px < w and py < h-6:
						img.set_pixel(px,py+6,CREAM)
		"box_on","box_off":
			var on = kind == "box_on"
			rounded.call(0,0,w,h,21,EDGE if not on else MINT.darkened(0.45))
			rounded.call(6,6,w-6,h-6,16,Color("#0f4450") if not on else MINT)
			if on:
				for t in range(40):
					var f = t/40.0
					var px = int(lerpf(18,32,f)) if t < 15 else int(lerpf(32,60,(t-15)/25.0))
					var py = int(lerpf(40,54,f*40.0/15.0)) if t < 15 else int(lerpf(54,22,(t-15)/25.0))
					blob.call(px,py,5,Color.WHITE)
		"switch_on","switch_off":
			var on = kind == "switch_on"
			rounded.call(0,0,w,h,h/2,EDGE if not on else MINT.darkened(0.45))
			rounded.call(5,5,w-5,h-5,h/2-5,Color("#0f4450") if not on else MINT)
			blob.call(w-h/2 if on else h/2,h/2,h/2-10,Color.WHITE)
		"knob":
			blob.call(w/2,h/2,w/2-1,MINT.darkened(0.45))
			blob.call(w/2,h/2-2,w/2-6,Color.WHITE)
	img.resize(dims.x,dims.y,Image.INTERPOLATE_LANCZOS)
	glyph_cache[kind] = ImageTexture.create_from_image(img)
	return glyph_cache[kind]

func mount(game):
	g = game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Theme.new()
	ui_font = load("res://fonts/Cubeworks.ttf")
	var spare: Array[Font] = [load("res://fonts/Fredoka-SemiBold.ttf")]
	ui_font.fallbacks = spare
	title_font = ui_font
	theme.default_font = ui_font
	theme.default_font_size = 15
	for kind in ["Label","CheckBox","CheckButton","PopupMenu","TooltipLabel","LineEdit","Button","OptionButton"]:
		theme.set_color("font_color",kind,CREAM)
	for kind in ["CheckBox","CheckButton"]:
		for state in ["font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]:
			theme.set_color(state,kind,CREAM)
		theme.set_stylebox("focus",kind,StyleBoxEmpty.new())
		for state in ["normal","hover","pressed","hover_pressed"]:
			theme.set_stylebox(state,kind,box(Color(1,1,1,0),12))
	theme.set_icon("checked","CheckBox",glyph("box_on"))
	theme.set_icon("unchecked","CheckBox",glyph("box_off"))
	theme.set_icon("checked","CheckButton",glyph("switch_on"))
	theme.set_icon("unchecked","CheckButton",glyph("switch_off"))
	theme.set_stylebox("panel","PopupMenu",card(INK,14,EDGE,4))
	theme.set_stylebox("hover","PopupMenu",box(GOLD,10))
	theme.set_color("font_hover_color","PopupMenu",CREAM)
	theme.set_constant("v_separation","PopupMenu",10)
	theme.set_stylebox("panel","TooltipPanel",card(INK,10,EDGE,3))
	theme.set_color("font_placeholder_color","LineEdit",MUTED)
	theme.set_color("caret_color","LineEdit",MINT)
	theme.set_color("selection_color","LineEdit",Color("#1f8a8a"))
	var input = box(Color("#0f4450"),12,EDGE)
	input.content_margin_left = 14
	input.border_width_bottom = 4
	theme.set_stylebox("normal","LineEdit",input)
	var typing = input.duplicate()
	typing.border_color = MINT
	theme.set_stylebox("focus","LineEdit",typing)
	var track = box(DEEP,6)
	track.content_margin_top = 5
	track.content_margin_bottom = 5
	theme.set_stylebox("slider","HSlider",track)
	theme.set_stylebox("grabber_area","HSlider",box(MINT,6))
	theme.set_stylebox("grabber_area_highlight","HSlider",box(MINT.lightened(0.1),6))
	theme.set_icon("grabber","HSlider",glyph("knob"))
	theme.set_icon("grabber_highlight","HSlider",glyph("knob"))
	put(self,leader_arrow,0,0,1,1)
	leader_arrow.hide()
	build_header()
	build_dock()
	build_box()
	refresh_shortcuts()
	add_child(g.gallery)
	style_gallery()
	put(self,report,0,0,1152,720)
	report.mount(self)
	put(self,reveal,0,0,1152,720)
	reveal.mount(self)

func style_gallery():
	var gallery = g.gallery
	gallery.color = Color("#073945")
	gallery.title.add_theme_font_override("font",title_font)
	shout(gallery.title,DEEP,8)
	gallery.title.add_theme_font_size_override("font_size",32)
	gallery.help.add_theme_color_override("font_color",MUTED)
	for item in gallery.find_children("*","Button",true,false):
		item.add_theme_font_size_override("font_size",15)
		item.custom_minimum_size.y = 46
		paint(item,MINT if item.text == "Close" else (NAVY if gallery.region_buttons.values().has(item) else SLATE))

const HUD_TOP = 78
const HUD_BOTTOM = 584
const FruitSprite = preload("res://fruit_sprite.gd")

func fruit_sprite(parent,index,x,y,side):
	var icon = put(parent,FruitSprite.new(),x,y,side,side)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_flavor(index)
	return icon

func build_header():
	put(self,top,0,0,1152,720)
	top_bar = bar(top,0,HUD_TOP,true)
	plate(top,18,6,474,60)
	sew(top,25,11,460,45,13)
	context = label(top,"",36,10,420,18,12,MINT)
	put(top,g.stage_label,36,26,450,30)
	g.stage_label.add_theme_font_size_override("font_size",20)
	g.stage_label.add_theme_font_override("font",title_font)
	g.stage_label.add_theme_color_override("font_color",CREAM)
	g.stage_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	room_info = label(top,"",36,26,322,29,17)
	for i in range(3):
		var mark = put(top,ColorRect.new(),368+35*i,37,29,6)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		step_marks.append(mark)
	var colors = [CORAL,SKY,GOLD,MINT]
	for i in range(4):
		var x = 536+150*i
		plate(top,x,6,144,58).set_meta("resource",true)
		var icon = FruitSprite.new() if i==2 else preload("res://resource_icon.gd").new()
		if i==2:
			icon.set_flavor(5)
		else:
			icon.kind = i
		icon.set_meta("resource",true)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		put(top,icon,x+9,18,28,28)
		label(top,["FOOD","POWER STONES","RAID FRUIT","COLLECTED"][i],x+42,10,102,18,11,colors[i]).set_meta("resource",true)
		resources.append(label(top,"",x+42,27,100,28,17))
		resources.back().set_meta("resource",true)
	put(top,g.dash_hint,27,78,350,27)
	g.dash_hint.add_theme_color_override("font_outline_color",INK)
	g.dash_hint.add_theme_constant_override("outline_size",5)
	g.dash_hint.hide()
	put(top,g.boss_meter,388,80,376,24)
	g.boss_meter.show_percentage = false
	g.boss_meter.add_theme_stylebox_override("background",box(DEEP,15,MINT))
	g.boss_meter.add_theme_stylebox_override("fill",box(Color("#ff6f5e"),15,MINT))
	put(g.boss_meter,g.boss_caption,0,0,376,24)
	g.boss_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.boss_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shout(g.boss_caption,DEEP,3)
	g.boss_meter.hide()
	put(top,g.reward_feed,782,78,346,20)
	g.reward_feed.mouse_filter = Control.MOUSE_FILTER_IGNORE

func build_dock():
	put(self,dock,0,0,1152,720)
	bar(dock,HUD_BOTTOM,720-HUD_BOTTOM,false)
	var banner = plate(dock,18,594,1116,31)
	banner.name = "Banner"
	g.status = label(dock,"",32,594,1088,26,14,CREAM,true)
	for i in range(3):
		var card = action(dock,"",18+i*197,630,189,80,g.select_fighter.bind(i),NAVY)
		g.team_cards.append(card)
		card_icons.append(put(card,Portrait.new(),4,2,52,52))
		var keycap = label(card,str(i+1),3,1,19,21,13,GOLD,true)
		keycaps.append(keycap)
		shout(keycap,DEEP,2,GOLD)
		card_names.append(label(card,"",57,5,128,22,14))
		card_info.append(label(card,"",57,28,128,22,12,MUTED))
		bars.append(meter(card,12,56,165,8,MINT))
	put(dock,camp_tools,18,85,148,172)
	action(camp_tools,"Menu",0,0,146,52,g.open_station.bind(7),MINT)
	action(camp_tools,"Dungeons",0,62,146,48,g.open_station.bind(9))
	action(camp_tools,"Settings",0,120,146,48,g.open_station.bind(5))
	put(dock,home,612,630,522,80)
	previous = action(home,"‹",0,0,42,38,change_stage.bind(-1))
	following = action(home,"›",48,0,42,38,change_stage.bind(1))
	action(home,"My team",98,0,177,38,g.open_station.bind(6),MINT)
	action(home,"Gallery",0,42,275,38,g.open_gallery)
	var go = action(home,"Expedition ›",284,0,238,50,g.open_expeditions,GOLD)
	go.add_theme_font_override("font",title_font)
	go.add_theme_font_size_override("font_size",22)
	summary = label(home,"",284,51,238,27,13,CREAM,true)
	summary.add_theme_color_override("font_outline_color",INK)
	summary.add_theme_constant_override("outline_size",7)
	put(dock,fight,612,630,522,80)
	switch_type = action(fight,"",210,-619,310,50,g.swap_attack,MINT)
	g.attack_button = action(fight,"Attack  "+g.bindings.title(KEY_SPACE),0,0,151,53,Callable(),GOLD)
	g.attack_button.button_down.connect(g.strike)
	g.move_button = action(fight,"Special",159,0,205,53,g.blast,MINT)
	g.auto_button = action(fight,"Auto",372,0,150,38,g.toggle_auto)
	dodge_button = action(fight,"Dodge",372,42,150,38,func(): g.dodge(g.movement()))
	g.special_bar = meter(fight,159,63,205,8,SKY)
	g.special_bar.max_value = 3
	charge = meter(fight,0,63,151,8,MINT)
	fight.hide()

func change_stage(step):
	g.book.select(step)
	g.notice = ""
	g.refresh()

var heading: Label
var party_panel
var team_options
var back_key
var code_box: LineEdit
var compact = false
var motion = true
var numbers = true
var ui_font
var top_bar
var title_font
var directory = 7
var tools_page
var help_text = [
	"Choose a teammate on the left, then tap a recruit.",
	"Search by name or number to set a stew target.",
	"Choose a dish and the regions it can attract.",
	"Select a stone in your bag. Tap an equipped stone to swap or remove it.",
	"Tap five fruits, then cook. Tap a fruit in the pot to remove it.",
	"Choose your sound, display and save options.",
	"Select a teammate to change their move style.",
	"Choose a destination.",
	"Choose an evolution to see its level requirement.",
	"Clear each route to unlock the next region."
]
const TITLES = ["Recruits","Species","Kitchen","Power Stones","Mix fruit","Settings","My team","Camp menu","Evolution","Dungeons"]

var region_view = 1

func map_region(step):
	region_view = clampi(region_view+step,1,g.book.unlocked_generation())
	draw_map()

const Atlas = preload("res://region_atlas.gd")
var map_stage = 1
var map_tiles = []

var reading = false

func toggle_journal():
	reading = not reading
	draw_map()

func journal(page):
	var entry = g.book.LETTERS[region_view-1]
	var progress = g.book.chapter_progress(region_view)
	plate(page,0,0,700,375,NAVY)
	label(page,"%02d   /   %s" % [region_view,entry[0]],22,8,655,42,23,GOLD)
	for row in range(3):
		var at = [0,12,25][row]
		var unlocked = progress>=at
		var y = 55+row*83
		label(page,["Arrival","Halfway","Victory"][row],20,y,104,74,14,MINT if unlocked else MUTED)
		var line = label(page,entry[row+1] if unlocked else "Clear dungeon %d to read this letter." % at,125,y,552,74,15,CREAM if unlocked else MUTED)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var charm = "Shiny Charm active" if g.has_shiny_charm() else "Shiny Charm   %d / 1025" % g.roster.size()
	label(page,charm+"    •    Route 1/%d    •    Pot 1/%d" % [g.shiny_denominator(false),g.shiny_denominator(true)],10,312,680,52,15,GOLD,true)

func gate_notes():
	var seals = g.book.seals()
	roster_note.text = ("World Champion" if seals==9 else "Road to World Champion")+"    •    %d / 9 seals" % seals
	var progress = g.book.chapter_progress(region_view)
	var entry = g.book.LETTERS[region_view-1]
	menu_note.text = entry[3 if progress>=25 else (2 if progress>=12 else 1)]
	if reading:
		menu_note.text = "Defeat each region's 25th dungeon to win its seal. Collect all nine to become World Champion."

func draw_map():
	var page = pages[9]
	page.position = Vector2(24,126)
	page.size = Vector2(944,375)
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()
	map_tiles.clear()
	var base = (region_view-1)*25
	if g.book.generation(map_stage)!=region_view:
		map_stage = g.book.selected if g.book.generation(g.book.selected)==region_view else mini(base+25,g.book.limit())
	var atlas = put(page,Atlas.new(),0,0,700,375)
	atlas.clip_contents = true
	atlas.region = region_view
	atlas.cleared = clampi(g.book.cleared-base,0,25)
	atlas.queue_redraw()
	for i in range(25):
		var stage = base+i+1
		var spot = atlas.point(i)
		var chosen = stage==map_stage
		var tint = GOLD if chosen else (MINT if stage<=g.book.cleared else CREAM)
		var tile = action(atlas,str(i+1),spot.x-22,spot.y-22,44,44,pick_stage.bind(stage),tint)
		map_tiles.append(tile)
		tile.disabled = stage>g.book.limit()
		for state in ["normal","hover","pressed","disabled"]:
			var face = tile.get_theme_stylebox(state).duplicate()
			face.set_corner_radius_all(22)
			face.content_margin_left = 1
			face.content_margin_right = 1
			face.set_border_width_all(4 if chosen else 2)
			face.border_color = CREAM if chosen else DEEP
			tile.add_theme_stylebox_override(state,face)
		tile.add_theme_color_override("font_disabled_color",MUTED)
		if tile.disabled:
			tile.tooltip_text = "Clear dungeon %d to unlock" % i
		elif g.book.best.has(str(stage)):
			tile.tooltip_text = "Best  %.2fs" % g.book.best[str(stage)]
	atlas.visible = not reading
	if reading:
		journal(page)
	gate_notes()
	var info = put(page,Control.new(),712,0,232,375)
	plate(info,0,0,232,375,NAVY)
	action(info,"‹",7,8,45,46,map_region.bind(-1)).disabled = region_view==1
	action(info,"›",180,8,45,46,map_region.bind(1)).disabled = region_view>=g.book.unlocked_generation()
	label(info,Atlas.REGIONS[region_view-1],53,8,126,44,19,MINT,true)
	label(info,"%d / 25 cleared" % atlas.cleared,4,61,224,29,15,MUTED,true)
	var raid = map_stage==g.book.RAID
	label(info,"Legendary Raid" if raid else "Dungeon %d" % (map_stage-base),4,89,224,35,20,GOLD,true)
	label(info,"Random terrain" if raid else g.biome_names[(map_stage-1)%g.biome_names.size()],4,122,224,29,16,CREAM,true)
	var record = g.book.best.get(str(map_stage),0.0)
	label(info,"Best  %.2fs" % record if record>0 else "First attempt",4,151,224,29,14,MUTED,true)
	action(info,"‹ Route map" if reading else "League journal",10,185,212,45,toggle_journal,MINT)
	if g.book.limit()==g.book.RAID:
		action(info,"Legendary Raid",10,236,212,45,pick_stage.bind(g.book.RAID),MINT)
	else:
		label(info,"Gold  /  Selected\nMint  /  Cleared",4,235,224,59,14,CREAM,true)
	action(info,"Start expedition",9,305,214,58,launch_map,GOLD)

func pick_stage(stage):
	if stage>=1 and stage<=g.book.limit():
		map_stage = stage
		draw_map()

func launch_map():
	if not g.collection_open or choice!=9 or map_stage<1 or map_stage>g.book.limit():
		return
	g.book.selected = map_stage
	g.toggle_collection()
	g.save_game()
	g.start_wave()

func back():
	if choice==9 and reading:
		toggle_journal()
		return
	if bind_panel.visible:
		bind_panel.close()
		return
	if reset_panel.visible:
		prompt_reset(false)
		return
	if choice==directory:
		g.toggle_collection()
	else:
		switch_page(directory)

func save_options():
	var config = ConfigFile.new()
	config.set_value("sound","effects",g.soundtrack.effects_volume)
	config.set_value("sound","music",g.soundtrack.music_volume)
	config.set_value("display","compact",compact)
	config.set_value("display","motion",motion)
	config.set_value("display","numbers",numbers)
	config.save("user://tide.cfg")

func set_volume(value,kind):
	if kind=="Music":
		g.soundtrack.levels(g.soundtrack.effects_volume,value)
	else:
		g.soundtrack.levels(value,g.soundtrack.music_volume)
	save_options()

func set_option(enabled,kind):
	match kind:
		"Compact HUD": compact = enabled
		"Camera shake": motion = enabled
		"Damage numbers": numbers = enabled
	save_options()
	redraw()

func mode_request():
	if g.sandbox_mode or code_box.text.strip_edges().to_upper()=="SEAFOAM845":
		g.change_mode()
	else:
		g.notice = "Check the code and try again."
		g.refresh()

var bind_panel = preload("res://keybind_menu.gd").new()
var keycaps = []
var preferences: Control
var reset_panel: Control
var reset_code: LineEdit
var reset_button: Button
var reset_confirm: Button
var reset_message: Label

func prompt_reset(enabled: bool):
	code_box.release_focus()
	reset_code.release_focus()
	reset_code.clear()
	reset_confirm.disabled = true
	reset_message.text = "Type RESET to confirm. This cannot be undone."
	preferences.visible = not enabled
	reset_panel.visible = enabled

func confirm_reset():
	if not reset_panel.is_visible_in_tree() or reset_code.text != "RESET":
		return
	reset_confirm.disabled = true
	reset_code.release_focus()
	reset_code.clear()
	if not g.reset_account():
		reset_message.text = "Could not reset this save. Your progress is unchanged."

func build_settings(page):
	var settings = put(page,Control.new(),0,0,596,375)
	preferences = settings
	var config = ConfigFile.new()
	config.load("user://tide.cfg")
	compact = config.get_value("display","compact",false)
	motion = config.get_value("display","motion",true)
	numbers = config.get_value("display","numbers",true)
	g.soundtrack.levels(config.get_value("sound","effects",70),config.get_value("sound","music",35))
	for i in range(2):
		var kind = ["Music","Effects"][i]
		var y = 50*i
		label(settings,kind,0,y,120,40,18,MINT)
		var slider = put(settings,HSlider.new(),124,y,393,40)
		slider.value = g.soundtrack.music_volume if i==0 else g.soundtrack.effects_volume
		var value = label(settings,"%d" % slider.value,524,y,70,40,18,CREAM,true)
		slider.value_changed.connect(func(amount):
			value.text = str(int(amount))
			set_volume(amount,kind)
		)
	for i in range(3):
		var title = ["Compact HUD","Camera shake","Damage numbers"][i]
		var toggle = put(settings,CheckBox.new(),i*200,104,198,48)
		toggle.text = title
		toggle.button_pressed = [compact,motion,numbers][i]
		toggle.toggled.connect(set_option.bind(title))
	label(settings,"Model edges",0,170,170,50,17,MINT)
	soft = action(settings,"Rounded",183,170,198,50,g.set_edges.bind(true))
	sharp = action(settings,"Sharp",395,170,199,50,g.set_edges.bind(false))
	plate(settings,0,228,596,88,NAVY)
	label(settings,"Developer mode  /  Separate save",18,229,563,30,16,MUTED)
	code_box = put(settings,LineEdit.new(),17,260,310,48)
	code_box.placeholder_text = "Enter code"
	code_box.secret = true
	code_box.visible = not g.sandbox_mode
	code_box.text_submitted.connect(func(_text): mode_request())
	action(settings,"Return to regular play" if g.sandbox_mode else "Enter dev mode",340,260,238,48,mode_request,MINT)
	action(settings,"Keybinds",0,325,165,48,bind_panel.open,MINT)
	action(settings,"Title screen",174,325,181,48,g.return_title,GOLD)
	reset_button = action(settings,"Reset this save",364,325,232,48,prompt_reset.bind(true),CORAL)
	put(page,bind_panel,0,0,596,375)
	bind_panel.setup(self,g.bindings)
	reset_panel = put(page,Control.new(),0,0,596,375)
	plate(reset_panel,0,0,596,375,NAVY)
	var slot = "developer" if g.sandbox_mode else "slot %d" % g.journey_slot
	label(reset_panel,"Reset your %s save?" % slot,16,13,564,46,24,CORAL,true)
	label(reset_panel,"Removes your team, collection, inventory and recipes.",12,67,572,35,16,CREAM,true)
	label(reset_panel,"Clears camp upgrades, stages and records.",12,102,572,35,16,CREAM,true)
	label(reset_panel,"Other slots and sound settings stay.",12,137,572,35,16,MUTED,true)
	reset_message = label(reset_panel,"",10,181,576,36,16,GOLD,true)
	reset_code = put(reset_panel,LineEdit.new(),101,222,394,52)
	reset_code.placeholder_text = "RESET"
	reset_code.alignment = HORIZONTAL_ALIGNMENT_CENTER
	action(reset_panel,"Cancel",19,298,269,54,prompt_reset.bind(false),MINT)
	reset_confirm = action(reset_panel,"Erase this save",308,298,269,54,confirm_reset,CORAL)
	reset_code.text_changed.connect(func(value): reset_confirm.disabled = value != "RESET")
	prompt_reset(false)

func refresh_shortcuts():
	last_type = ""
	for i in range(3):
		var cap = keycaps[i]
		cap.text = g.bindings.title([KEY_1,KEY_2,KEY_3][i])
		cap.size.x = clampf(cap.text.length()*9+10,19,112)
		cap.add_theme_font_size_override("font_size",11 if cap.text.length()>4 else 13)
	g.attack_button.tooltip_text = "Hold "+g.bindings.title(KEY_SPACE)+" to chain attacks"
	switch_type.tooltip_text = "Tap or press "+g.bindings.title(KEY_R)+" to change basic attack type. Specials stay the same."
	g.auto_button.tooltip_text = "Auto battle   "+g.bindings.title(KEY_F)

func build_box():
	put(self,overlay,0,0,1152,720)
	overlay.color = Color("#032f39b8")
	g.collection_panel = put(overlay,PanelContainer.new(),76,54,1000,612)
	g.collection_panel.add_theme_stylebox_override("panel",card(INK,28,EDGE,9))
	var body = Control.new()
	g.collection_panel.add_child(body)
	sew(body,8,8,978,584,22)
	back_key = action(body,"‹ Menu",29,23,136,48,back,MINT)
	var ribbon = put(body,Panel.new(),300,4,394,70)
	ribbon.add_theme_stylebox_override("panel",pill(MINT,MINT.darkened(0.5),7,20))
	ribbon.pivot_offset = Vector2(197,35)
	ribbon.rotation_degrees = -1.6
	heading = label(ribbon,"",0,0,394,62,34,CREAM,true)
	heading.add_theme_font_override("font",title_font)
	shout(heading,DEEP,7)
	action(body,"Close  ×",835,23,133,48,g.toggle_collection)
	roster_note = label(body,"",35,84,925,32,17,MINT,true)
	party_panel = put(body,Control.new(),23,126,320,369)
	plate(party_panel,0,0,320,366,NAVY)
	label(party_panel,"ACTIVE TEAM",15,17,290,30,16,MINT,true)
	g.slot_picker = options(party_panel,18,57,281,[])
	g.slot_picker.hide()
	for i in range(3):
		g.slot_picker.add_item("Slot %d" % (i+1),i)
		var key = action(party_panel,"",16+i*98,63,91,85,choose_slot.bind(i))
		slots.append(key)
		slot_icons.append(put(key,Portrait.new(),4,2,83,81))
	detail = label(party_panel,"",14,158,292,118,16,CREAM,true)
	team_options = action(party_panel,"Team options",20,293,280,49,switch_page.bind(6),MINT)
	for i in range(TITLES.size()):
		pages.append(put(body,Control.new(),365 if i in [0,1,3,6,8] else 200,126,596,375))
	var team_page = pages[6]
	label(team_page,"MOVE STYLE",0,8,563,28,16,MINT)
	g.move_picker = options(team_page,0,43,596,["Balanced move","Quick move","Heavy move"])
	g.move_picker.item_selected.connect(g.set_move_style)
	action(team_page,"Recruits",0,110,288,57,switch_page.bind(0))
	action(team_page,"Evolution",306,110,290,57,switch_page.bind(8))
	action(team_page,"Power Stones",0,186,288,57,switch_page.bind(3))
	meal = action(team_page,"Heal team  •  3 food",306,186,290,57,g.cook,GOLD)
	fruit_title = label(team_page,"",306,186,290,57,16,GOLD,true)
	for i in range(2):
		fruit_heals.append(action(team_page,"",i*306,256,290,57,feed.bind(i),GOLD))
	fruit_help = label(team_page,"",0,319,596,49,15,MINT,true)
	if g.sandbox_mode:
		action(team_page,"Toggle shiny lead",0,267,596,54,g.toggle_shiny)
	var hub = pages[directory]
	hub.position.x = 60
	hub.size.x = 880
	for i in range(8):
		var dest = [6,0,8,3,2,4,1,5][i]
		var tile = action(hub,"",i%2*448,floori(i/2.0)*92,430,79,switch_page.bind(dest),NAVY)
		var badge = put(tile,preload("res://camp_badge.gd").new(),18,18,45,45)
		badge.kind = i
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label(tile,TITLES[dest],82,8,284,33,21,MINT)
		label(tile,["Moves and healing","Browse your collection","Grow a teammate","Customize stats","Cook a recipe","Make your own dish","Browse and target stew","Audio and display"][i],82,44,299,24,15,MUTED)
		label(tile,"›",375,8,44,59,33,GOLD,true)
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
	g.stat_details = label(recruits,"",315,126,277,96,12,CREAM,true)
	action(recruits,"Lock",311,232,140,43,g.lock_recruit)
	g.camp_button = action(recruits,"Camp walk",456,232,140,43,g.toggle_camp_walker)
	g.camp_button.tooltip_text = "Pick up to 10 favourites to roam camp. Your 20 newest recruits always do."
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
	label(evolution,"Pick a portrait to set the target\nfor Species stew.",315,198,277,65,14,MUTED,true)
	action(evolution,"Open kitchen",311,277,285,46,switch_page.bind(2),GOLD)
	if g.sandbox_mode:
		action(evolution,"Equip species for testing",311,330,285,44,g.equip_selected)
	build_settings(pages[5])
	var mixing = pages[4]
	label(mixing,"FRUIT BASKET   /   Tap a flavor to add one",0,0,594,28,15,MINT)
	for i in range(5):
		var basket = action(mixing,"",i*120,32,114,70,add_fruit.bind(i),TINTS[i])
		fruit_keys.append(basket)
		fruit_sprite(basket,i,5,11,40)
		label(basket,g.FLAVORS[i],45,9,66,21,13,INK,true)
		fruit_counts.append(label(basket,"",45,30,66,26,15,INK,true))
		var portion = action(mixing,"",i*120,141,114,58,take_out.bind(i))
		portions.append(portion)
		pot_icons.append(fruit_sprite(portion,-1,37,6,40))
	label(mixing,"YOUR POT   /   Tap an ingredient to remove it",0,108,594,28,15,MINT)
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
	label(kitchen,"GENERATIONS  /  None picked means all unlocked",12,95,575,29,14,MINT)
	for i in range(9):
		gen_keys.append(action(kitchen,str(i+1),12+i*57,130,50,44,toggle_gen.bind(i+1)))
	action(kitchen,"All",527,130,55,44,toggle_gen.bind(0),GOLD)
	label(kitchen,"5 food   •   90% base   /   9% middle   /   1% final or solo\nLegendary Feast costs 5 fruits after clearing Gen 9.",12,178,572,58,16)
	build_stones(pages[3])
	g.cook_button = action(kitchen,"Cook & recruit",0,260,596,58,g.recruit,GOLD)
	menu_note = label(body,"",26,525,942,54,17,GOLD,true)
	menu_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tools_page = pages[8]
	switch_page(0)
	g.collection_panel.hide()
	overlay.hide()

var soft: Button
var sharp: Button
var camp_tools = Control.new()
var fruit_keys = []
var fruit_counts = []
var pot_icons = []
var portions = []
var mix_result: Label
var mix_button: Button
const TINTS = [Color("#ff9ec8"),Color("#ff8863"),Color("#ffdf68"),Color("#83cafe"),Color("#70efd0")]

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
		fruit_counts[i].text = "×%d" % (g.pantry[i]-g.pot.count(i))
		fruit_keys[i].disabled = g.pot.size() == 5 or g.pot.count(i) >= g.pantry[i]
		var filled = i < g.pot.size()
		pot_icons[i].set_flavor(g.pot[i] if filled else -1)
		portions[i].text = "" if filled else "+"
		portions[i].tooltip_text = "Remove "+g.FLAVORS[g.pot[i]] if filled else ""
		portions[i].disabled = not filled
		for item in fruit_keys[i].get_children():
			if item is Label:
				item.add_theme_color_override("font_color",MUTED if fruit_keys[i].disabled else INK)
		paint(portions[i],TINTS[g.pot[i]] if filled else NAVY)
	var dish = g.blend()
	mix_button.disabled = not dish
	var region = "All unlocked" if g.generations.is_empty() else "Gen "+", ".join(g.generations.map(func(i): return str(i)))
	mix_result.text = (g.recipe_picker.get_item_text(dish) if dish else "%d / 5 fruit" % g.pot.size())+"  •  "+region

var gen_keys = []
var bag_keys = []
var bag_page: Label
var bag_prev: Button
var bag_next: Button
var stone_apply: Button
var stone_remove: Button
var stone_delta: Label
var slot_meter: ProgressBar
const GemArt = preload("res://stone_tile.gd")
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

func build_stones(page):
	for side in range(2):
		var x = side*304
		plate(page,x,0,292,248,NAVY)
		if side==0:
			progress_text = label(page,"",7,4,278,35,16,GOLD,true)
		else:
			bag_prev = action(page,"‹",x+5,2,47,41,turn_bag.bind(-1))
			bag_page = label(page,"",x+53,4,186,35,16,MINT,true)
			bag_next = action(page,"›",x+240,2,47,41,turn_bag.bind(1))
		for i in range(9):
			var click = pick_socket.bind(i) if side==0 else pick_gem.bind(i)
			var key = action(page,"",x+8+i%3*94,46+int(i/3)*66,88,61,click)
			var art = put(key,GemArt.new(),0,0,88,61)
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if side==0:
				sockets.append(key)
			else:
				bag_keys.append(key)
	slot_meter = put(page,ProgressBar.new(),6,256,280,9)
	label(page,"Blue HP    Red ATK    Purple both",304,247,292,25,12,MUTED,true)
	slot_meter.show_percentage = false
	slot_meter.max_value = 10
	slot_meter.add_theme_stylebox_override("background",box(NAVY,4))
	slot_meter.add_theme_stylebox_override("fill",box(GOLD,4))
	stone_delta = label(page,"",0,267,596,44,16,CREAM,true)
	stone_remove = action(page,"Remove",0,316,292,54,g.remove_stone,CORAL)
	stone_apply = action(page,"Equip",304,316,292,54,g.equip_stone,MINT)

func turn_bag(direction):
	g.selected_gem = clampi((int(g.selected_gem/9)+direction)*9,0,maxi(0,g.bag.size()-1))
	g.notice = ""
	sync_slot()

func pick_gem(index):
	var target = int(g.selected_gem/9)*9+index
	if target < g.bag.size():
		g.selected_gem = target
		g.notice = ""
		sync_slot()

func pick_socket(index):
	var member = g.team[g.slot_picker.selected]
	if index>=g.stone_slots(member):
		return
	g.socket = index if index<member.stone and index!=g.socket else -1
	g.notice = ""
	sync_slot()

func stone_tile(key,gem,mode,selected,goal=0):
	key.disabled = mode in ["locked","empty"]
	paint(key,GOLD if selected else (SLATE if mode=="gem" else INK))
	key.get_child(0).display(gem,mode,selected,goal,ui_font)
	if mode=="gem":
		key.tooltip_text = "+%d HP   +%d ATK" % gem
	elif mode=="locked":
		key.tooltip_text = "Unlock at %d victories" % goal
	else:
		key.tooltip_text = "Use next free slot" if mode=="open" else ""

func refresh_board(member):
	g.normalize_gems(member)
	var capacity = g.stone_slots(member)
	var count = g.bag.size()
	g.selected_gem = clampi(g.selected_gem,0,maxi(0,count-1))
	if g.socket>=member.stone:
		g.socket = -1
	var filled = g.socket>=0
	var free = member.stone<capacity
	var page = int(g.selected_gem/9)
	var pages_total = maxi(1,ceili(count/9.0))
	bag_page.text = "Bag   %d / %d" % [page+1,pages_total]
	bag_prev.disabled = page==0
	bag_next.disabled = page+1>=pages_total
	progress_text.text = "Power Charm    %d / %d" % [member.stone,capacity]
	slot_meter.value = 10 if capacity==9 else member.wins%10
	detail.text = "%s   Lv.%d\nHP %d      ATK %d\n%d wins   •   %s" % [g.dex.get_species(member.id).name,member.level,member.max_hp,member.attack,member.wins,"All slots open" if capacity==9 else "%d to unlock" % (capacity*10-member.wins)]
	for i in range(9):
		var mode = "gem" if i<member.stone else ("open" if i<capacity else "locked")
		var selected = i==g.socket or (not filled and free and i==member.stone)
		stone_tile(sockets[i],member.gems[i] if i<member.stone else [],mode,selected,i*10)
		var j = page*9+i
		stone_tile(bag_keys[i],g.bag[j] if j<count else [],"gem" if j<count else "empty",j==g.selected_gem and j<count)
	stone_remove.disabled = not filled
	stone_apply.disabled = count==0 or (not filled and not free)
	stone_apply.text = "Swap stones" if filled else "Equip stone"
	var current = member.gems[g.socket] if filled else [0,0]
	if count==0:
		stone_delta.text = "Remove    −%d HP    −%d ATK" % current if filled else "Empty bag   •   Find Power Stones in dungeons"
	elif not filled and not free:
		stone_delta.text = "Charm full   •   Choose an equipped stone to swap"
	else:
		var gem = g.bag[g.selected_gem]
		stone_delta.text = "HP  %d  →  %d       ATK  %d  →  %d" % [member.max_hp,member.max_hp+gem[0]-current[0],member.attack,member.attack+gem[1]-current[1]]

func filter_owned(enabled):
	g.owned_only = enabled
	g.populate_picker()

func switch_page(index):
	bind_panel.hide()
	bind_panel.state = ""
	back_key.text = "‹ Menu"
	if reset_panel:
		prompt_reset(false)
	g.search_box.release_focus()
	code_box.release_focus()
	choice = index
	g.socket = -1
	g.notice = ""
	heading.text = TITLES[index]
	back_key.visible = index!=directory
	party_panel.visible = index in [0,1,3,6,8] and (index!=1 or g.sandbox_mode)
	pages[1].position.x = 365 if g.sandbox_mode else 200
	team_options.visible = index!=6
	for i in range(pages.size()):
		pages[i].visible = i==index
	if index==9:
		reading = false
		map_stage = g.book.selected
		region_view = g.book.generation(map_stage)
		draw_map()
	if g.collection_open:
		g.refresh()
		update_target()

func evolution_choices(member):
	for node in tools_page.get_children():
		tools_page.remove_child(node)
		node.queue_free()
	if g.rules.mode==g.Rules.LITTLE or member.get("retired",false):
		label(tools_page,"Evolution unavailable",0,150,596,45,22,MINT,true)
		return
	var targets = g.dex.children.get(int(member.id),[])
	if targets.is_empty():
		put(tools_page,Portrait.new(),168,20,260,228).show_toy(g,member.id,member.shiny)
		label(tools_page,"No further evolution",0,266,596,45,23,MINT,true)
		return
	var level = 24 if g.dex.depth(member.id)>0 else 12
	label(tools_page,"Choose an evolution  •  Lv.%d required" % level,0,2,596,42,19,MINT,true)
	for j in range(targets.size()):
		var id = targets[j]
		var species = g.dex.get_species(id)
		var ready_now = int(species.generation)<=g.book.unlocked_generation() and member.level>=level
		var tile = action(tools_page,"",j%3*200,53+floori(j/3.0)*105,191,96,g.evolve.bind(id),NAVY)
		put(tile,Portrait.new(),0,5,87,83).show_toy(g,id,member.shiny)
		label(tile,str(species.name),86,19,101,29,15,CREAM)
		label(tile,"Evolve" if ready_now else ("Gen %d" % species.generation if int(species.generation)>g.book.unlocked_generation() else "Lv.%d" % level),86,51,101,25,15,MINT if ready_now else GOLD)

func update_target():
	for i in range(gen_keys.size()):
		gen_keys[i].disabled = i+1 > g.book.unlocked_generation()
		paint(gen_keys[i],MINT if i+1 in g.generations else SLATE)
	if g.recipe_picker.selected > 0:
		stew_target.text = "Random legendary from selected generations" if g.recipe_picker.selected == g.FRUIT_RECIPE else "Random "+g.TYPES[g.recipe_picker.selected].capitalize()+" recruit  •  Both type slots count"
		return
	var id = g.picker.get_selected_id()
	var species = g.dex.get_species(id)
	var eligible = not species.is_empty() and not g.restricted_species(species) and g.eligible_gen(int(species.get("generation",1)))
	stew_target.text = "Species stew target  •  "+str(species.name) if eligible else "Species stew  •  Random unlocked species"

func choose_slot(i):
	g.slot_picker.select(i)
	g.notice = ""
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

var meal: Button
var fruit_title: Label
var fruit_help: Label
var fruit_heals = []

func feed(choice_index):
	var choices = g.matching_fruit(g.team[g.slot_picker.get_selected_id()])
	if choice_index<choices.size():
		g.heal_fruit(choices[choice_index])

func sync_healing(member):
	var needs_fruit = g.rules.tier>0
	meal.visible = not needs_fruit
	fruit_title.visible = needs_fruit
	fruit_help.visible = needs_fruit
	fruit_title.text = "Fruit care   +20% HP"
	var types = g.dex.get_species(member.id).get("types",["normal"])
	var choices = g.matching_fruit(member)
	var retired = member.get("retired",false)
	var empty = g.first_ready()<0
	for i in range(2):
		var key = fruit_heals[i]
		key.visible = needs_fruit and i<choices.size() and not retired
		if key.visible:
			var flavor = choices[i]
			var count = int(g.pantry[flavor])
			key.text = ("Gather " if empty and count==0 else "")+g.FLAVORS[flavor]+" fruit  ×"+str(count)
			key.disabled = member.hp>=member.max_hp or (count==0 and not empty)
	fruit_help.text = "Retired permanently" if retired else " / ".join(types).capitalize()+"   •   Select a matching fruit"

func sync_slot():
	paint(soft,MINT if g.rounded_edges else SLATE)
	paint(sharp,SLATE if g.rounded_edges else MINT)
	if choice == 4:
		show_mix()
	if g.team.is_empty():
		return
	var member = g.team[maxi(0,g.slot_picker.selected)]
	if choice==8:
		evolution_choices(member)
	if choice==6:
		sync_healing(member)
	g.move_picker.select(int(member.get("move_style",0)))
	for i in range(3):
		paint(slots[i],MINT if i==g.slot_picker.selected else SLATE)
		slots[i].modulate = Color("#908890") if g.team[i].get("retired",false) else Color.WHITE
		slot_icons[i].show_toy(g,g.team[i].id,g.team[i].shiny)
	detail.text = str(g.dex.get_species(member.id).name)+"\nLevel %d   •   %s\nHP %d / %d   ATK %d\n%d Power Stones equipped" % [member.level,g.Training.progress(member),member.hp,member.max_hp,member.attack,member.stone]

	if member.get("retired",false):
		detail.text = str(g.dex.get_species(member.id).name)+"   •   Retired\nChoose a living recruit to\nreplace this teammate."
	if choice != 3:
		return
	refresh_board(member)

func redraw():
	top.visible = not g.collection_open
	for item in top.get_children():
		if item.has_meta("resource"):
			item.visible = not compact and not g.active
	overlay.visible = g.collection_open
	show_preview()
	g.collection_panel.visible = g.collection_open
	dock.visible = not g.collection_open
	camp_tools.visible = not g.active and not g.collection_open
	home.visible = not g.active
	fight.visible = g.active
	previous.disabled = g.book.selected <= 1
	following.disabled = g.book.selected >= g.book.limit()
	summary.text = "World Champion" if g.book.seals()==9 and not g.active else g.book.summary()
	context.text = ("TEST CAMP" if g.sandbox_mode else "BASE CAMP")
	g.stage_label.visible = not g.active
	g.stage_label.text = g.book.stage_name(g.book.selected)
	room_info.visible = g.active
	if g.active:
		context.text = g.book.stage_name(g.wave).to_upper()
		room_info.text = "%s  •  %d foes" % [g.biome_names[g.biome],g.enemies.size()]
	for i in range(3):
		step_marks[i].visible = g.active
		step_marks[i].color = MINT if i < g.room-1 else (GOLD if i == g.room-1 else EDGE)
	var counts = [str(g.food),str(g.stones),str(g.book.fruits),"%d / 1025" % g.roster.size()]
	for i in range(4):
		resources[i].text = counts[i]
	charge.max_value = 0.35
	for i in range(3):
		var member = g.team[i]
		var species = str(g.dex.get_species(member.id).get("name","Visitor"))
		var card = g.team_cards[i]
		card_names[i].text = ("★ " if member.shiny else "") + species
		card_names[i].add_theme_color_override("font_color",tone(GOLD) if member.shiny else CREAM)
		card_info[i].text = "Lv.%d  %s" % [member.level,("%d/%d HP" % [member.hp,member.max_hp]) if g.active else g.Training.progress(member)]
		bars[i].max_value = member.max_hp
		bars[i].value = member.hp
		var lead = i == g.controlled and g.active
		if g.active and not lead:
			card_info[i].text = "Support  30%" if member.hp>0 else "Fainted"
		card.add_theme_stylebox_override("normal",card(Color("#155f6c") if lead else INK,16,MINT if lead else EDGE,6))
		card.add_theme_stylebox_override("hover",card(Color("#13505c"),16,MINT if lead else SKY,6))
		card.modulate = Color.WHITE if member.hp > 0 or not g.active else Color("#98a5ac")
		card.tooltip_text = "%s  •  %d HP  •  %d attack" % [species,member.hp,member.attack]
		card_icons[i].show_toy(g,member.id,member.shiny)
		slots[i].tooltip_text = species
	var fresh = g.camp_life.unseen() if g.camp_life else 0
	var idle = "%d new recruit%s in camp  •  Open Recruits to meet them" % [fresh,"" if fresh == 1 else "s"] if fresh > 0 else "Tap to walk  •  Open Menu to explore camp"
	g.status.text = g.notice if not g.notice.is_empty() else idle
	g.status.tooltip_text = g.status.text
	g.status.add_theme_color_override("font_color",CREAM)
	g.status.visible = not compact or not g.notice.is_empty()
	dock.get_node("Banner").visible = g.status.visible
	g.auto_button.text = "Auto on" if g.auto_mode else "Auto off"
	if g.active:
		refresh_moves()
	if g.collection_open:
		sync_slot()
		roster_note.text = ["%d recruits  •  %d shiny" % [g.captures.size(),g.shiny_count],"Select a target for Species stew","%d food  •  %d Legendary Fruit" % [g.food,g.book.fruits],"%d spare stones" % g.bag.size(),"Fruit basket","Sound and display","Party of three","Base camp","Evolution paths","Choose a stop on the route"][choice]
		menu_note.text = g.notice if not g.notice.is_empty() else help_text[choice]
		if choice in [5,6,7]:
			roster_note.text = ("Developer" if g.sandbox_mode else "Save %d" % g.journey_slot)+"   •   "+g.rules_summary()
		if choice in [2,4] and g.rules.mode!=g.Rules.CLASSIC and g.notice.is_empty():
			menu_note.text = g.rules_summary()
		if bind_panel.visible:
			roster_note.text = "Keyboard controls"
			menu_note.text = "Changes save automatically on this device."
		if choice==9:
			gate_notes()
		elif choice==0:
			roster_note.text += "    •    "+("Shiny Charm active" if g.has_shiny_charm() else "Shiny Charm   %d / 1025" % g.roster.size())
		menu_note.tooltip_text = menu_note.text

func tick():
	leader_arrow.visible = not g.collection_open and not g.team.is_empty() and not g.team[g.controlled].get("retired",false)
	if leader_arrow.visible:
		var lead = g.team[g.controlled].node
		var top_point = lead.global_position+Vector3.UP*(lead.get_meta("field_top",1.5)*g.LEAD_SCALE+0.14)
		var projected = g.camera_rig.unproject_position(top_point)
		leader_arrow.position = Vector2(projected.x,maxf(HUD_TOP+33,projected.y-5+sin(g.animation_clock*4)*3)).round()
	if not g.active:
		return
	charge.value = maxf(0.0,0.35-g.attack_cd)
	dodge_button.text = "Dodge  "+g.bindings.title(KEY_SHIFT) if g.dash_cd <= 0 else "Dodge  %.1f" % g.dash_cd
	dodge_button.disabled = g.dash_cd > 0
	if g.animation_clock>=next_refresh:
		refresh_moves()

func refresh_moves():
	if not g.active:
		return
	next_refresh = g.animation_clock+0.08
	var p = g.team[g.controlled]
	var strike = g.basic_type(g.controlled)
	var alt = g.primary_type(p.id) if g.type_changes.get(g.controlled,false) else g.coverage[g.controlled]
	var profile = g.elemental_profile(p.id)
	var signature = strike+profile.kind+alt
	if signature!=last_type:
		last_type = signature
		switch_type.text = "Switch to "+alt.capitalize()+"  "+g.bindings.title(KEY_R)
		paint(switch_type,MINT)
		charge.add_theme_stylebox_override("fill",box(g.MoveEffect.profile(strike).color,6))
		g.special_bar.add_theme_stylebox_override("fill",box(profile.color,6))
	var nearest = null
	var danger = null
	var priority = INF
	var dist = INF
	for foe in g.enemies:
		if foe.hp<=0:
			continue
		var d = p.node.position.distance_squared_to(foe.node.position)
		if d<dist:
			dist = d
			nearest = foe
		if foe.windup>0 and is_instance_valid(foe.zone) and foe.zone.contains_point(p.node.position):
			var move = foe.zone.element if foe.zone.element!="" else g.enemy_type(foe)
			var eta = foe.windup+(10.0 if g.type_multiplier(move,p.id)==0 else 0.0)
			if eta<priority:
				priority = eta
				danger = foe
	var hit_text = strike.capitalize()
	var cast_text = profile.kind.capitalize()
	if nearest!=null:
		hit_text += " "+g.factor_text(g.type_multiplier(strike,nearest.id))
		cast_text += " "+g.factor_text(g.type_multiplier(profile.kind,nearest.id))
	if nearest!=null:
		switch_type.text = "Switch to "+alt.capitalize()+"  "+g.factor_text(g.type_multiplier(alt,nearest.id))+"  "+g.bindings.title(KEY_R)
	g.attack_button.text = ("Finisher!" if g.chain_hits==2 else "Attack  "+g.bindings.title(KEY_SPACE))+"\n"+hit_text
	g.move_button.text = ("%.1fs" % g.cooldown if g.cooldown>0 else profile.name+"  "+g.bindings.title(KEY_Q))+"\n"+cast_text
	if danger!=null:
		var incoming = danger.zone.element if danger.zone.element!="" else g.enemy_type(danger)
		var multiplier = g.type_multiplier(incoming,p.id)
		g.status.text = "%s  •  %s %s  •  %.1fs" % ["Dodge" if multiplier>0 else "Safe", incoming.capitalize(),g.factor_text(multiplier),danger.windup]
		g.status.add_theme_color_override("font_color",tone(CORAL) if multiplier>0 else tone(MINT))
	elif nearest!=null:
		var species = g.dex.get_species(nearest.id)
		g.status.text = "Nearest  •  %s" % species.get("name","Visitor")
		g.status.add_theme_color_override("font_color",CREAM)
	else:
		g.status.text = g.notice
	g.status.visible = not compact or danger!=null or nearest!=null or g.notice!=""
	dock.get_node("Banner").visible = g.status.visible
	g.status.tooltip_text = g.status.text
