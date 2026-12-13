extends Node3D

# The same locked coordinates drive both the warning and the hit test.
var pattern = ""
var inner = 2.5
var half_width = 0.95
var radius: float
var length_z: float
var duration: float
var fill: MeshInstance3D

func layer(tint: Color, y: float) -> MeshInstance3D:
	var piece = MeshInstance3D.new()
	if length_z > 0:
		var box = BoxMesh.new()
		box.size = Vector3(radius*2,0.02,length_z)
		piece.mesh = box
	else:
		var disk = CylinderMesh.new()
		disk.top_radius = radius
		disk.bottom_radius = radius
		disk.height = 0.02
		disk.radial_segments = 32
		piece.mesh = disk
	var paint = StandardMaterial3D.new()
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = tint
	piece.material_override = paint
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piece)
	piece.position.y = y
	return piece

func arm(origin: Vector3, target: Vector3, kind: String) -> Vector3:
	pattern = kind
	var endpoint = origin
	position = origin
	radius = 2.2
	duration = 0.55
	match kind:
		"ring":
			radius = 6.2
			duration = 1.25
		"cross":
			position = target
			radius = 5.0
			duration = 1.15
		"slam":
			radius = 3.8
			duration = 1.1
		"lob":
			position = target
			radius = 1.7
			duration = 0.95
		"rush":
			var aim = (target-origin).normalized()
			endpoint = origin+aim*6.0
			endpoint.x = clampf(endpoint.x,-9,9)
			var center = roundf(origin.z/26.0)*26.0
			endpoint.z = clampf(endpoint.z,center-7,center+7)
			length_z = origin.distance_to(endpoint)
			if length_z > 0.01:
				position = origin.lerp(endpoint,0.5)
				look_at(endpoint,Vector3.UP)
			else:
				length_z = 0.0
			radius = 1.1
			duration = 0.8
	if kind in ["ring","cross"]:
		pattern_layer()
		progress(duration)
		return endpoint
	layer(Color(0.95,0.1,0.12,0.34),0.04)
	fill = layer(Color(1,0.52,0.07,0.72),0.07)
	progress(duration)
	return endpoint

func pattern_layer():
	fill = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2.ONE*radius*2
	fill.mesh = plane
	fill.position.y = 0.065
	fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint = ShaderMaterial.new()
	paint.shader = preload("res://danger.gdshader")
	paint.set_shader_parameter("ring",pattern == "ring")
	paint.set_shader_parameter("inner_ratio",inner/radius)
	paint.set_shader_parameter("arm_ratio",half_width/radius)
	fill.material_override = paint
	add_child(fill)

func progress(remaining: float):
	var fraction = clampf(1.0-remaining/duration,0.01,1.0)
	if glow:
		glow.wind(fraction,cast_from,Vector3.ZERO,pattern)
		badge.position.y = cast_from.y+2.58+0.18*fraction
	if pattern in ["ring","cross"]:
		(fill.material_override as ShaderMaterial).set_shader_parameter("elapsed",fraction)
	else:
		fill.scale = Vector3(fraction,1,fraction)

func contains_point(world: Vector3) -> bool:
	var point = to_local(world)
	if pattern == "ring":
		var distance = Vector2(point.x,point.z).length()
		return distance >= inner and distance <= radius
	if pattern == "cross":
		return maxf(absf(point.x),absf(point.z)) <= radius and minf(absf(point.x),absf(point.z)) <= half_width
	if length_z > 0:
		return absf(point.x) <= radius and absf(point.z) <= length_z/2
	return Vector2(point.x,point.z).length() <= radius

var element = ""
var glow
var cast_from: Vector3
var badge: Label3D

func telegraph(kind,origin,font):
	element = kind
	cast_from = to_local(origin)
	glow = preload("res://move_effect.gd").new()
	add_child(glow)
	glow.prepare(kind)
	badge = Label3D.new()
	badge.font = font
	badge.font_size = 36
	badge.outline_size = 8
	badge.modulate = glow.tint.lightened(0.21)
	badge.text = kind.capitalize()
	badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	badge.position = cast_from+Vector3.UP*2.58
	add_child(badge)
	progress(duration)
