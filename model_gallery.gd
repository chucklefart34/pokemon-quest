extends ColorRect

var bindings = preload("res://keybinds.gd").new()

var catalog: Array = []
var region_buttons = {}
const REGIONS = {KEY_N:["Kanto",1,152], KEY_J:["Johto",152,252], KEY_O:["Hoenn",252,387], KEY_I:["Sinnoh",387,494], KEY_U:["Unova",494,650], KEY_K:["Kalos",650,722], KEY_L:["Alola",722,810], KEY_E:["Galar",810,906], KEY_P:["Paldea",906,1026]}
var region_key = 0
var prior_ids = []
var prior_index = 0
var prior_grid = false
var current = 0
var beveled = true
var grid = false
var samples: Array[Node3D] = []
var rare = false
var spin = true
var display: Node3D
var stage = SubViewport.new()
var lens = Camera3D.new()
var title = Label.new()
var help = Label.new()
var builder: Callable
var dex
var yaw = PI-0.45
var height = 1.0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color("#073945")
	mouse_filter = Control.MOUSE_FILTER_STOP
	stage.size = Vector2i(500,500)
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.msaa_3d = Viewport.MSAA_4X
	stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(stage)
	stage.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.current = true
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#ecf6ff")
	env.environment.ambient_light_energy = 0.58
	stage.add_child(env)
	for back in [false,true]:
		var light = DirectionalLight3D.new()
		stage.add_child(light)
		light.rotation_degrees = Vector3(-42,145 if back else -32,0)
		light.light_energy = 0.62 if back else 0.86
		light.light_color = Color("#94e8ff") if back else Color("#fff0d5")
	var center = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var stack = VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	center.add_child(stack)
	for caption in [title,help]:
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_color_override("font_color",Color("#ebf9ff") if caption == title else Color("#a3e9da"))
		caption.add_theme_font_size_override("font_size",29 if caption == title else 17)
	stack.add_child(title)
	var image = TextureRect.new()
	image.texture = stage.get_texture()
	image.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	stack.add_child(image)
	stack.add_child(help)
	var regions = HBoxContainer.new()
	regions.alignment = BoxContainer.ALIGNMENT_CENTER
	regions.add_theme_constant_override("separation",8)
	stack.add_child(regions)
	var tools = HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation",8)
	stack.add_child(tools)
	for pair in [["‹ Prev",KEY_LEFT],["Next ›",KEY_RIGHT],["Kanto",KEY_N],["Johto",KEY_J],["Hoenn",KEY_O],["Sinnoh",KEY_I],["Unova",KEY_U],["Kalos",KEY_K],["Alola",KEY_L],["Galar",KEY_E],["Paldea",KEY_P],["Grid",KEY_G],["Color",KEY_S],["Edges",KEY_H],["Spin",KEY_SPACE],["Close",KEY_ESCAPE]]:
		var item = Button.new()
		item.text = pair[0]
		if REGIONS.has(pair[1]):
			region_buttons[pair[1]] = item
		item.focus_mode = Control.FOCUS_NONE
		item.custom_minimum_size = Vector2(108 if REGIONS.has(pair[1]) else 123,44)
		item.pressed.connect(handle_key.bind(pair[1]))
		var style = StyleBoxFlat.new()
		style.set_corner_radius_all(10)
		style.bg_color = Color("#70efd0") if pair[1] == KEY_ESCAPE else Color("#187482")
		item.add_theme_stylebox_override("normal",style)
		var hover = style.duplicate()
		hover.bg_color = style.bg_color.lightened(0.12)
		item.add_theme_stylebox_override("hover",hover)
		item.add_theme_stylebox_override("pressed",style)
		for state in ["font_color","font_hover_color","font_pressed_color"]:
			item.add_theme_color_override(state,Color("#073945") if pair[1] == KEY_ESCAPE else Color("#fff8e7"))
		if REGIONS.has(pair[1]):
			regions.add_child(item)
		else:
			tools.add_child(item)
	hide()

func open(ids: Array, start_id: int, shiny: bool, factory: Callable, database):
	grid = false
	prior_ids = []
	region_key = 0
	for k in REGIONS:
		region_buttons[k].text = REGIONS[k][0]
	catalog = ids.duplicate()
	catalog.sort()
	current = maxi(0,catalog.find(start_id))
	rare = shiny and catalog[current] == start_id
	builder = factory
	dex = database
	spin = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	show()
	rebuild()

func close():
	hide()
	stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(display):
		display.queue_free()
	display = null
	samples.clear()

func rebuild():
	if is_instance_valid(display):
		display.queue_free()
	samples.clear()
	if grid:
		build_grid()
		return
	var id = int(catalog[current])
	display = builder.call(id,Vector3.ZERO,rare,stage)
	yaw = PI-0.45
	display.rotation.y = yaw
	var framing = measure(display)
	height = framing.x
	lens.size = framing.y
	lens.position = Vector3(0,height+3,10)
	lens.look_at(Vector3.UP*height)
	title.text = "#%04d    %s    /    %s" % [id,dex.get_species(id).get("name","Model"),"Shiny" if rare else "Standard"]
	refresh_help()

func measure(subject: Node3D) -> Vector2:
	# Frame the full swept silhouette, including large ears, tails and wings.
	var extent = 0.0
	var low = INF
	var high = -INF
	for part in subject.find_children("*","MeshInstance3D",true,false):
		var bounds: AABB = part.get_aabb()
		for i in range(8):
			var point: Vector3 = part.to_global(bounds.get_endpoint(i))
			extent = maxf(extent,Vector2(point.x,point.z).length())
			low = minf(low,point.y)
			high = maxf(high,point.y)
	var mid = (low+high)*0.5
	var width = maxf(extent*2.0,high-low+0.62*extent)*1.14
	return Vector2(mid,maxf(0.1,width))

func build_grid():
	display = Node3D.new()
	stage.add_child(display)
	lens.size = 9.6
	lens.position = Vector3(0,0,15)
	lens.rotation = Vector3.ZERO
	yaw = PI-0.45
	var first = current-current%9
	var last = mini(first+9,catalog.size())
	for i in range(first,last):
		var id = int(catalog[i])
		var item = builder.call(id,Vector3.ZERO,rare,display)
		var framing = measure(item)
		var cell = Node3D.new()
		display.add_child(cell)
		item.reparent(cell,false)
		item.position.y = -framing.x
		cell.scale = Vector3.ONE*(2.55/framing.y)
		cell.position = Vector3(((i-first)%3-1)*3.15,3.15-floori(float(i-first)/3.0)*3.15+0.25,0)
		cell.rotation = Vector3(-0.24,yaw,0)
		samples.append(cell)
		var label = Label3D.new()
		display.add_child(label)
		label.position = cell.position+Vector3(0,-1.51,3)
		label.text = "%04d %s" % [id,dex.get_species(id).get("name","")]
		label.font = get_theme_default_font()
		label.font_size = 25
		label.pixel_size = 0.011
		label.modulate = Color("#ffbc80") if item.get_meta("model_source","") == "Placeholder" else Color("#dbfff7")
		label.outline_modulate = Color("#062a32")
		label.outline_size = 10
	title.text = "Models %d–%d of %d    /    %s" % [first+1,last,catalog.size(),"Shiny" if rare else "Standard"]
	refresh_help()

func refresh_help():
	help.text = "%s / %s  Browse   •   %s  Grid   •   %s  Shiny colors" % [bindings.title(KEY_LEFT,"gallery"),bindings.title(KEY_RIGHT,"gallery"),bindings.title(KEY_G,"gallery"),bindings.title(KEY_S,"gallery")]

func handle_key(key: int):
	match key:
		KEY_ESCAPE,KEY_V:
			close()
		KEY_N,KEY_J,KEY_O,KEY_I,KEY_U,KEY_K,KEY_L,KEY_E,KEY_P:
			if region_key == key:
				catalog = prior_ids
				prior_ids = []
				current = prior_index
				grid = prior_grid
				region_key = 0
			else:
				if region_key == 0:
					prior_ids = catalog
					prior_index = current
					prior_grid = grid
				region_key = key
				catalog = range(REGIONS[key][1],REGIONS[key][2])
				current = 0
				grid = true
			for k in REGIONS:
				region_buttons[k].text = "Back" if region_key == k else REGIONS[k][0]
			rebuild()
		KEY_H:
			beveled = not beveled
			rebuild()
		KEY_G:
			grid = not grid
			rebuild()
		KEY_LEFT,KEY_RIGHT:
			var step = 1 if key == KEY_RIGHT else -1
			if grid:
				current = 9*posmod(floori(float(current)/9.0)+step,ceili(float(catalog.size())/9.0))
			else:
				current = posmod(current+step,catalog.size())
			rebuild()
		KEY_S:
			rare = not rare
			rebuild()
		KEY_SPACE:
			spin = not spin
			refresh_help()

func _process(delta):
	if not visible or not is_instance_valid(display):
		return
	var turn = int(bindings.held(KEY_D,"gallery"))-int(bindings.held(KEY_A,"gallery"))
	if turn != 0 and spin:
		spin = false
		refresh_help()
	yaw += delta*(0.46 if spin else turn*2.45)
	if grid:
		for cell in samples:
			cell.rotation.y = yaw
	else:
		display.rotation.y = yaw
