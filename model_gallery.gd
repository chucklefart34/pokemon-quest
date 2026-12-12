extends ColorRect

var catalog: Array = []
var current = 0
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
	color = Color("#12283b")
	mouse_filter = Control.MOUSE_FILTER_STOP
	stage.size = Vector2i(520,520)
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
	hide()

func open(ids: Array, start_id: int, shiny: bool, factory: Callable, database):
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

func rebuild():
	if is_instance_valid(display):
		display.queue_free()
	var id = int(catalog[current])
	display = builder.call(id,Vector3.ZERO,rare,stage)
	yaw = PI-0.45
	display.rotation.y = yaw
	# Frame the full swept silhouette, including large ears, tails and wings.
	var extent = 0.0
	var low = INF
	var high = -INF
	for part in display.find_children("*","MeshInstance3D",true,false):
		var bounds: AABB = part.get_aabb()
		for i in range(8):
			var point: Vector3 = part.to_global(bounds.get_endpoint(i))
			extent = maxf(extent,Vector2(point.x,point.z).length())
			low = minf(low,point.y)
			high = maxf(high,point.y)
	height = (low+high)*0.5
	lens.size = maxf(extent*2.0,high-low+0.62*extent)*1.14
	lens.position = Vector3(0,height+3,10)
	lens.look_at(Vector3.UP*height)
	title.text = "%04d    %s    /    %s" % [id,dex.get_species(id).get("name","Model"),"Shiny" if rare else "Standard"]
	refresh_help()

func refresh_help():
	help.text = "%d / %d     ← → Browse     A D Turn     Space %s     S Color     Esc Close" % [current+1,catalog.size(),"Pause" if spin else "Spin"]

func handle_key(key: int):
	match key:
		KEY_ESCAPE,KEY_V:
			close()
		KEY_LEFT,KEY_RIGHT:
			current = posmod(current+(1 if key == KEY_RIGHT else -1),catalog.size())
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
	var turn = int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	if turn != 0 and spin:
		spin = false
		refresh_help()
	yaw += delta*(0.46 if spin else turn*2.45)
	display.rotation.y = yaw
