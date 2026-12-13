extends TextureRect

# A one-shot, transparent sprite of the same toy used on the field.
var viewport_3d: SubViewport
var toy: Node3D
var stamp = ""

func _init():
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_toy(game,id,rare):
	var key = "%d/%s/%s" % [id,rare,game.rounded_edges]
	if stamp == key:
		return
	stamp = key
	if not viewport_3d:
		viewport_3d = SubViewport.new()
		viewport_3d.size = Vector2i(144,144)
		viewport_3d.transparent_bg = true
		viewport_3d.own_world_3d = true
		add_child(viewport_3d)
		var camera = Camera3D.new()
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		viewport_3d.add_child(camera)
		camera.current = true
		for back in [false,true]:
			var light = DirectionalLight3D.new()
			viewport_3d.add_child(light)
			light.rotation_degrees = Vector3(-38,140 if back else -28,0)
			light.light_energy = 0.72 if back else 1.12
		var world = WorldEnvironment.new()
		world.environment = Environment.new()
		world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		world.environment.ambient_light_energy = 0.52
		viewport_3d.add_child(world)
		texture = viewport_3d.get_texture()
	else:
		toy.free()
	toy = game.make_model(id,Vector3.ZERO,rare,viewport_3d)
	var frame = game.gallery.measure(toy)
	var lens = viewport_3d.get_child(0)
	lens.size = frame.y
	var center = Vector3.UP*frame.x
	lens.position = center+Vector3(0,2.3,8)
	lens.look_at(center)
	toy.rotation.y = PI-0.39
	viewport_3d.render_target_update_mode = SubViewport.UPDATE_ONCE
