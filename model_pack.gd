extends RefCounted

# Keep an index of paths, never a thousand resident meshes.
var paths = {}
var cached = {}
var recent: Array[String] = []
const LIMIT = 24

func scan(folder: String):
	paths.clear()
	cached.clear()
	recent.clear()
	if not DirAccess.dir_exists_absolute(folder):
		return
	for file in DirAccess.get_files_at(folder):
		var stem = file.get_basename()
		var id = int(stem.trim_suffix("_shiny")) if stem.trim_suffix("_shiny").is_valid_int() else 0
		if id < 1 or id > 1025:
			continue
		if file == "%04d.glb" % id or file == "%04d_shiny.glb" % id:
			paths[stem] = folder.path_join(file)

func ids(builtins: Dictionary) -> Array:
	var found = builtins.duplicate()
	for stem in paths:
		found[int(stem.trim_suffix("_shiny"))] = true
	return found.keys()

func bounds(scene: Node3D) -> AABB:
	var box = AABB()
	var first = true
	for part in scene.find_children("*","MeshInstance3D",true,false):
		if part.mesh == null:
			continue
		var local: Transform3D = part.transform
		var ancestor = part.get_parent()
		while ancestor is Node3D:
			local = ancestor.transform * local
			if ancestor == scene:
				break
			ancestor = ancestor.get_parent()
		var transformed: AABB = local * part.get_aabb()
		box = transformed if first else box.merge(transformed)
		first = false
	return box

func prepare(path: String) -> PackedScene:
	var state = GLTFState.new()
	var loader = GLTFDocument.new()
	if loader.append_from_file(path,state) != OK:
		return null
	var source = loader.generate_scene(state)
	if not source is Node3D:
		if source != null:
			source.free()
		return null
	for item in source.find_children("*","Camera3D",true,false)+source.find_children("*","Light3D",true,false):
		item.free()
	var box = bounds(source)
	if not box.is_finite() or box.size.y < 0.001:
		source.free()
		return null
	var factor = minf(2.0/box.size.y,3.4/maxf(box.size.x,maxf(box.size.y,box.size.z)))
	var centered = Node3D.new()
	centered.add_child(source)
	source.owner = centered
	for child in source.find_children("*","",true,false):
		child.owner = centered
	source.position -= Vector3(box.get_center().x,box.position.y,box.get_center().z)
	centered.scale = Vector3.ONE*factor
	var result = PackedScene.new()
	var status = result.pack(centered)
	centered.free()
	return result if status == OK else null

func attach(parent: Node3D, id: int, shiny: bool) -> bool:
	var key = "%04d%s" % [id,"_shiny" if shiny else ""]
	if not paths.has(key):
		return false
	if not cached.has(key):
		var packed = prepare(paths[key])
		if packed == null:
			push_warning("Skipping unreadable model "+str(paths[key]))
			paths.erase(key)
			return false
		if recent.size() >= LIMIT:
			cached.erase(recent.pop_front())
		cached[key] = packed
	recent.erase(key)
	recent.append(key)
	parent.add_child(cached[key].instantiate())
	parent.set_meta("model_source","Local GLB")
	return true
