extends Node3D

# Soft toy-diorama kit in the style of Pokémon Rumble: one smooth heightfield
# with hand-painted colour blending (no tiles), and rounded props (puffy
# spheres, capsules and cones) batched into MultiMeshes.

var groups = {}
var meshes = {}

func _init():
	var ball = SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 14
	ball.rings = 7
	meshes.ball = ball
	var pebble = SphereMesh.new()
	pebble.radius = 0.5
	pebble.height = 1.0
	pebble.radial_segments = 7
	pebble.rings = 4
	meshes.pebble = pebble
	var post = CylinderMesh.new()
	post.top_radius = 0.5
	post.bottom_radius = 0.5
	post.height = 1.0
	post.radial_segments = 10
	post.rings = 1
	meshes.post = post
	var cone = CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.5
	cone.height = 1.0
	cone.radial_segments = 10
	cone.rings = 1
	meshes.cone = cone
	var pill = CapsuleMesh.new()
	pill.radius = 0.5
	pill.height = 2.0
	pill.radial_segments = 12
	pill.rings = 4
	meshes.pill = pill
	var plate = CylinderMesh.new()
	plate.top_radius = 0.5
	plate.bottom_radius = 0.5
	plate.height = 1.0
	plate.radial_segments = 20
	plate.rings = 1
	meshes.disc = plate
	meshes.box = BoxMesh.new()

# kind: ball, pebble, post, cone, pill, disc, box. layer: solid, glow, clear
func put(kind: String, pos: Vector3, size: Vector3, tint: Color, turn = 0.0, tilt = Vector3.ZERO, layer = "solid"):
	var key = kind+"/"+layer
	if not groups.has(key):
		groups[key] = {"kind":kind,"layer":layer,"t":[],"c":[]}
	groups[key].t.append(Transform3D(Basis.from_euler(Vector3(tilt.x,turn,tilt.z)).scaled(size),pos))
	groups[key].c.append(tint)

# One smooth heightfield. height(x,z) -> float, paint(x,z,h,slope) -> Color.
func ground(area: Rect2, step: float, height: Callable, paint: Callable) -> MeshInstance3D:
	var cols = int(ceil(area.size.x/step))+1
	var rows = int(ceil(area.size.y/step))+1
	var heights = PackedFloat32Array()
	heights.resize(cols*rows)
	for r in range(rows):
		for c in range(cols):
			heights[r*cols+c] = height.call(area.position.x+c*step,area.position.y+r*step)
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in range(rows):
		for c in range(cols):
			var x = area.position.x+c*step
			var z = area.position.y+r*step
			var h = heights[r*cols+c]
			var dx = heights[r*cols+mini(c+1,cols-1)]-heights[r*cols+maxi(c-1,0)]
			var dz = heights[mini(r+1,rows-1)*cols+c]-heights[maxi(r-1,0)*cols+c]
			var slope = Vector2(dx,dz).length()/(2.0*step)
			st.set_color(paint.call(x,z,h,slope))
			st.set_uv(Vector2(x,z))
			st.add_vertex(Vector3(x,h,z))
	for r in range(rows-1):
		for c in range(cols-1):
			var i = r*cols+c
			st.add_index(i)
			st.add_index(i+1)
			st.add_index(i+cols)
			st.add_index(i+1)
			st.add_index(i+cols+1)
			st.add_index(i+cols)
	st.generate_normals()
	var node = MeshInstance3D.new()
	node.mesh = st.commit()
	var material = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.9
	material.albedo_color = Color(0.8,0.8,0.8)  # flat ground catches full sun, so tone it down
	node.material_override = material
	add_child(node)
	return node

func flush():
	for key in groups:
		var data = groups[key]
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = meshes[data.kind]
		mm.instance_count = data.t.size()
		for i in range(data.t.size()):
			mm.set_instance_transform(i,data.t[i])
			mm.set_instance_color(i,data.c[i])
		var material = StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.roughness = 0.62
		material.rim_enabled = true
		material.rim = 0.25
		material.rim_tint = 0.6
		var node = MultiMeshInstance3D.new()
		match data.layer:
			"glow":
				material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"clear":
				material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				material.albedo_color = Color(1,1,1,0.78)
				material.roughness = 0.2
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"flat":
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.multimesh = mm
		node.material_override = material
		add_child(node)
	groups.clear()

# ---- Rounded props shared by camp and dungeons ----

func lollipop_tree(p: Vector3, leaf: Color, rng: RandomNumberGenerator, scale = 1.0):
	var h = rng.randf_range(1.3,1.9)*scale
	put("post",p+Vector3(0,h*0.5,0),Vector3(0.36,h,0.36)*Vector3(scale,1,scale),Color("#9a6238"))
	var top = p+Vector3(0,h+0.75*scale,0)
	put("ball",top,Vector3(2.1,1.9,2.1)*scale,leaf)
	put("ball",top+Vector3(0.55,0.35,0.3)*scale,Vector3(1.2,1.1,1.2)*scale,leaf.lightened(0.1))
	put("ball",top+Vector3(-0.5,0.25,-0.35)*scale,Vector3(1.1,1.0,1.1)*scale,leaf.lightened(0.05))
	if rng.randf() < 0.35:
		for i in range(3):
			var a = rng.randf()*TAU
			put("ball",top+Vector3(cos(a)*0.95,rng.randf_range(-0.3,0.4),sin(a)*0.95)*scale,Vector3.ONE*0.28*scale,Color("#ff5a5a"))

func bush(p: Vector3, leaf: Color, rng: RandomNumberGenerator):
	var s = rng.randf_range(0.8,1.25)
	put("ball",p+Vector3(0,0.35,0)*s,Vector3(1.3,0.95,1.2)*s,leaf)
	put("ball",p+Vector3(0.55,0.3,0.15)*s,Vector3(0.9,0.75,0.85)*s,leaf.lightened(0.06))
	put("ball",p+Vector3(-0.5,0.28,-0.1)*s,Vector3(0.85,0.7,0.8)*s,leaf.darkened(0.04))
	if rng.randf() < 0.3:
		put("ball",p+Vector3(0.1,0.85,0.2)*s,Vector3.ONE*0.22,Color("#ffe066"))

func flower(p: Vector3, petal: Color):
	put("post",p+Vector3(0,0.16,0),Vector3(0.06,0.32,0.06),Color("#4d9a3c"))
	put("ball",p+Vector3(0,0.36,0),Vector3(0.3,0.16,0.3),petal)
	put("ball",p+Vector3(0,0.42,0),Vector3(0.12,0.08,0.12),Color("#ffcf3a"))

func rock(p: Vector3, tint: Color, rng: RandomNumberGenerator, scale = 1.0):
	var turn = rng.randf()*TAU
	put("pebble",p+Vector3(0,0.25,0)*scale,Vector3(1.3,0.8,1.0)*scale,tint,turn)
	put("pebble",p+Vector3(0.35,0.55,0.1)*scale,Vector3(0.7,0.55,0.6)*scale,tint.lightened(0.08),turn+0.7)

func palm(p: Vector3, height: float, rng: RandomNumberGenerator):
	var lean = rng.randf_range(-0.25,0.25)
	for i in range(5):
		var y = height*(i+0.5)/5.0
		put("pill",p+Vector3(lean*y*0.4,y,0),Vector3(0.36,height/10.0,0.36),Color("#b9773f") if i%2 else Color("#cf8d4e"))
	var crown = p+Vector3(lean*height*0.4,height,0)
	for i in range(6):
		var a = i*TAU/6+rng.randf()*0.3
		put("ball",crown+Vector3(cos(a)*0.85,-0.15,sin(a)*0.85),Vector3(1.9,0.28,0.7),Color("#2f9a5e") if i%2 else Color("#5ec95a"),-a,Vector3(0,0,-0.35))
	for i in [-1,1]:
		put("ball",crown+Vector3(i*0.2,-0.28,0.2),Vector3.ONE*0.34,Color("#ffb833"))
