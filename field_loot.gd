extends Node3D

# Rewards move only when ticked by the expedition. Each entry is removed
# before its value is returned, including on a defeat or a room change.
var pending: Array[Dictionary] = []

func piece(parent: Node3D, offset: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var paint = StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.emission_enabled = true
	paint.emission = tint * 0.22
	mesh.material_override = paint
	parent.add_child(mesh)
	mesh.position = offset
	return mesh

func scatter(origin: Vector3, amount: int, stone: bool = false):
	var item = Node3D.new()
	add_child(item)
	var angle = pending.size()*2.4 + (PI if stone else 0.0)
	var landing = origin + Vector3(cos(angle),0,sin(angle))*0.9
	landing.x = clampf(landing.x,-9,9)
	var center = roundf(origin.z/26.0)*26.0
	landing.z = clampf(landing.z,center-7,center+7)
	item.position = origin
	if stone:
		var gem = piece(item,Vector3.ZERO,Vector3.ONE*0.52,Color("#71faff"))
		gem.rotation_degrees = Vector3(45,0,45)
		piece(item,Vector3.ZERO,Vector3(0.85,0.09,0.85),Color("#ffce52"))
	else:
		piece(item,Vector3.ZERO,Vector3.ONE*0.39,Color("#ff5748"))
		piece(item,Vector3(0.1,0.24,0),Vector3(0.28,0.1,0.16),Color("#b4ef57")).rotation.z = 0.34
		if amount > 1:
			item.scale = Vector3.ONE*1.45
	pending.append({"node":item,"from_pos":origin,"to_pos":landing,"age":0.0,"value":Vector2i(0,amount) if stone else Vector2i(amount,0),"pull":false})

func collect(index: int) -> Vector2i:
	var entry = pending[index]
	pending.remove_at(index)
	entry.node.queue_free()
	return entry.value

func bank_all() -> Vector2i:
	var total = Vector2i.ZERO
	while not pending.is_empty():
		total += collect(pending.size()-1)
	return total

func tick(delta: float, leader: Vector3, sweep: bool) -> Vector2i:
	var total = Vector2i.ZERO
	var destination = leader + Vector3.UP*0.7
	for i in range(pending.size()-1,-1,-1):
		var entry = pending[i]
		var item: Node3D = entry.node
		entry.age += delta
		item.rotate_y(3.5*delta)
		var t = minf(entry.age/0.32,1.0)
		if t < 1.0:
			item.position = entry.from_pos.lerp(entry.to_pos,t) + Vector3.UP*(0.43+4.8*t*(1.0-t))
			continue
		if sweep or entry.age > 4.0 or leader.distance_to(entry.to_pos) < 2.6:
			entry.pull = true
		if entry.pull:
			item.position = item.position.move_toward(destination,delta*(42.0 if sweep else 16.0))
			if item.position.distance_to(destination) < 0.35:
				total += collect(i)
		else:
			item.position = entry.to_pos + Vector3.UP*(0.43+0.09*sin(entry.age*5.0))
	return total
