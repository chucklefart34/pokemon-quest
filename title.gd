extends Control

const Rules = preload("res://journey.gd")
const INK = Color("#073a45")
const FOAM = Color("#78efd3")
const SUN = Color("#ffda75")
const SNOW = Color("#effffa")
var config = Rules.new()
var slot = 0
var page = Control.new()
var launching = false

func _ready():
	theme = Theme.new()
	theme.default_font = load("res://fonts/Cubeworks.ttf")
	var fallback: Array[Font] = [load("res://fonts/Fredoka-SemiBold.ttf")]
	theme.default_font.fallbacks = fallback
	add_child(page)
	page.size = Vector2(1152,720)
	choose_slot()
	if "--sandbox" in OS.get_cmdline_user_args():
		call_deferred("launch",true)

func _draw():
	draw_rect(Rect2(0,0,1152,720),Color("#72d6d6"))
	draw_circle(Vector2(865,134),88,Color("#fff1ad"))
	for cloud in [Vector2(132,92),Vector2(1010,160),Vector2(753,74)]:
		for j in range(-2,3):
			draw_circle(cloud+Vector2(j*24,abs(j)*5),31-abs(j)*6,Color("#c4f6e7"))
	for i in range(10):
		draw_circle(Vector2(124*i,355),120+45*sin(i*2.3),Color("#339a96"))
	draw_rect(Rect2(0,276,1152,444),Color("#187d87"))
	for j in range(16):
		for i in range(10):
			var x = 122*i+37*sin(j*2+i)
			draw_line(Vector2(x,290+j*28),Vector2(x+46,290+j*28),Color("#32939a"),4,true)
	for i in range(14):
		draw_circle(Vector2(i*96,799),154+43*cos(i*0.49),Color("#095260"))

func clear():
	for node in page.get_children():
		page.remove_child(node)
		node.queue_free()

func box(tint):
	var style = StyleBoxFlat.new()
	style.bg_color = tint
	style.set_corner_radius_all(18)
	style.set_border_width_all(3)
	style.border_width_bottom = 7
	style.border_color = tint.darkened(0.24)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0,4)
	style.shadow_color = Color(0,0.1,0.14,0.22)
	return style

func place(item,x,y,w,h):
	page.add_child(item)
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)
	return item

func words(value,x,y,w,h,px,tint):
	var line = place(Label.new(),x,y,w,h)
	line.text = value
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_theme_font_size_override("font_size",px)
	line.add_theme_color_override("font_color",tint)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line

func button(value,x,y,w,h,tint,fn):
	var b = place(Button.new(),x,y,w,h)
	b.text = value
	b.add_theme_font_size_override("font_size",19)
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,box(tint if state=="normal" else tint.lightened(0.15)))
		b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",INK)
	b.pressed.connect(fn)
	return b

func banner(value,y,px):
	var line = words(value,26,y,1100,98,px,SUN)
	line.add_theme_color_override("font_outline_color",INK)
	line.add_theme_constant_override("outline_size",14)
	line.add_theme_color_override("font_shadow_color",INK)
	line.add_theme_constant_override("shadow_offset_y",6)
	line.add_theme_constant_override("shadow_outline_size",13)

func choose_slot():
	slot = 0
	clear()
	banner("Quest Ultimate",45,66)
	words("R O A D   T O   W O R L D   C H A M P I O N",75,152,1002,44,19,INK)
	for i in range(3):
		var x = 63+347*i
		var path = Rules.path(i+1)
		var exists = FileAccess.file_exists(path)
		var data = JSON.parse_string(FileAccess.get_file_as_string(path)) if exists else {}
		var ok = data is Dictionary and (not exists or data.get("team") is Array)
		var saved = Rules.new()
		if ok:
			saved.restore(data.get("rules",{}))
		var panel = place(Panel.new(),x,236,332,322)
		panel.add_theme_stylebox_override("panel",box(INK))
		words("SAVE  0%d" % (i+1),x,259,332,41,22,FOAM)
		if exists and ok:
			var count = int(data.get("wave",0))
			words("World Champion" if count>=225 else "Stage %d / 225" % mini(count+1,225),x,317,332,41,22,SNOW)
			words(Rules.TIERS[saved.tier]+"  /  "+Rules.MODES[saved.mode],x,365,332,47,15,SUN)
			words("%d registered" % data.get("roster",[]).size(),x,412,332,32,15,SNOW)
		else:
			words("Empty slot" if ok else "Cannot read save",x,318,332,92,21,SNOW)
		button("Continue" if exists else "New journey",x+22,467,288,64,FOAM if exists else SUN,select_slot.bind(i+1)).disabled = not ok
	words("Choose a save   •   Progress saves automatically",34,589,1084,45,17,SNOW)

func select_slot(number):
	slot = number
	if FileAccess.file_exists(Rules.path(slot)):
		launch()
		return
	config = Rules.new()
	setup()

func setup():
	clear()
	banner("New journey   /   0%d" % slot,10,43)
	var panel = place(Panel.new(),106,130,940,547)
	panel.add_theme_stylebox_override("panel",box(INK))
	words("Difficulty",140,152,872,36,20,FOAM)
	for i in range(3):
		button(Rules.TIERS[i],160+281*i,198,270,58,SUN if i==config.tier else SNOW,set_tier.bind(i))
	words(Rules.FIGHT[config.tier],137,265,878,53,17,SNOW)
	words("Challenge",140,329,872,36,20,FOAM)
	button("‹",162,376,89,60,FOAM,cycle.bind(-1))
	button("›",901,376,89,60,FOAM,cycle.bind(1))
	words(Rules.MODES[config.mode],259,375,634,60,28,SUN)
	words(Rules.DETAILS[config.mode],170,441,812,99,18,SNOW)
	button("Back",162,568,240,67,SNOW,choose_slot)
	button("Start journey",420,568,570,67,SUN,launch)

func set_tier(value):
	config.tier = value
	setup()

func cycle(direction):
	config.mode = posmod(config.mode+direction,Rules.MODES.size())
	setup()

func launch(dev=false):
	if launching:
		return
	launching = true
	var root = get_tree().root
	root.set_meta("dev_session",dev)
	root.set_meta("journey_slot",maxi(1,slot))
	root.set_meta("new_rules",config.snapshot())
	get_tree().change_scene_to_file("res://main.tscn")

func _unhandled_key_input(event):
	if event.pressed and not event.echo and slot!=0 and event.keycode==KEY_ESCAPE:
		choose_slot()
