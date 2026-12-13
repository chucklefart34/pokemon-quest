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
	toy.rotation.y = PI-0.39
	var lens = viewport_3d.get_child(0)
	# Unlike a spinning gallery toy this portrait only needs to fit one angle.
	lens.position = Vector3(0,2.3,8)
	lens.look_at(Vector3.ZERO)
	var low = Vector2(INF,INF)
	var high = -low
	var view = lens.global_transform.affine_inverse()
	for part in toy.find_children("*","MeshInstance3D",true,false):
		var bounds: AABB = part.get_aabb()
		var camera_space = view*part.global_transform
		for i in range(8):
			var p: Vector3 = camera_space*bounds.get_endpoint(i)
			low = low.min(Vector2(p.x,p.y))
			high = high.max(Vector2(p.x,p.y))
	if low.is_finite() and high.is_finite():
		var center = (low+high)*0.5
		lens.translate_object_local(Vector3(center.x,center.y,0))
		lens.size = maxf(0.1,maxf(high.x-low.x,high.y-low.y)*1.13)
	viewport_3d.render_target_update_mode = SubViewport.UPDATE_ONCE
