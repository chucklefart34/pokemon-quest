extends Node3D

# The same locked coordinates drive both the warning and the hit test.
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
	var endpoint = origin
	position = origin
	radius = 2.2
	duration = 0.55
	match kind:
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
			endpoint.z = clampf(endpoint.z,-7,7)
			length_z = origin.distance_to(endpoint)
			if length_z > 0.01:
				position = origin.lerp(endpoint,0.5)
				look_at(endpoint,Vector3.UP)
			else:
				length_z = 0.0
			radius = 1.1
			duration = 0.8
	layer(Color(0.95,0.1,0.12,0.34),0.04)
	fill = layer(Color(1,0.52,0.07,0.72),0.07)
	progress(duration)
	return endpoint

func progress(remaining: float):
	var fraction = clampf(1.0-remaining/duration,0.01,1.0)
	fill.scale = Vector3(fraction,1,fraction)

func contains_point(world: Vector3) -> bool:
	var point = to_local(world)
	if length_z > 0:
		return absf(point.x) <= radius and absf(point.z) <= length_z/2
	return Vector2(point.x,point.z).length() <= radius
