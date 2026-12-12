extends ColorRect

signal chosen(index: int)

const REST = 0
const SCOUT = 1
const ELITE = 2
const TITLES = ["Spring trail","Scout trail","Elite crossing"]
const COLORS = [Color("#a0ebcc"),Color("#9ddfff"),Color("#ffca83")]

var heading = Label.new()
var summary = Label.new()
var cards: Array[Button] = []

func caption(holder: Control, label: Label, size: int, tint: Color):
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",tint)
	holder.add_child(label)

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0.03,0.09,0.15,0.84)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var center = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var content = VBoxContainer.new()
	center.add_child(content)
	content.add_theme_constant_override("separation",16)
	caption(content,heading,29,Color.WHITE)
	caption(content,summary,17,Color("#bfe2e3"))
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	content.add_child(row)
	for i in range(3):
		var card = Button.new()
		card.custom_minimum_size = Vector2(286,178)
		card.add_theme_font_size_override("font_size",17)
		for state in ["normal","hover","pressed","focus"]:
			var style = StyleBoxFlat.new()
			style.set_corner_radius_all(15)
			style.bg_color = COLORS[i] if state == "normal" else COLORS[i].lightened(0.28)
			style.border_color = Color.WHITE if state == "focus" else COLORS[i].darkened(0.22)
			style.border_width_bottom = 5
			if state == "focus":
				style.bg_color = Color.TRANSPARENT
			card.add_theme_stylebox_override(state,style)
			card.add_theme_color_override("font_"+state+"_color",Color("#12293b"))
		card.add_theme_color_override("font_color",Color("#12293b"))
		card.pressed.connect(choose.bind(i))
		row.add_child(card)
		cards.append(card)
	var tip = Label.new()
	caption(content,tip,15,Color("#d6e9ed"))
	tip.text = "Choose with 1, 2 or 3, or click a trail. The choice lasts one room."
	hide()

func present(area: String, next_room: int, food: int, recruits: int, scout_name: String):
	heading.text = area + ("   /   Boss approach" if next_room == 3 else "   /   Choose your trail")
	summary.text = "Room %d cleared     •     %d food gathered     •     %d recruited" % [next_room-1,food,recruits]
	var details = ["Restore 30% max HP\nto every teammate.\nRevives fallen allies.",scout_name+" joins on defeat.\nLook for the teal marker.\nOne extra foe.","Fight an armored guard.\nDouble HP, stronger hits.\nClear for +1 Power Stone."]
	for i in range(cards.size()):
		cards[i].text = "%d    %s\n\n%s" % [i+1,TITLES[i],details[i]]
	show()

func choose(index: int):
	if visible and index >= 0 and index < cards.size():
		hide()
		chosen.emit(index)
