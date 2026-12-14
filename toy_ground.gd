extends Node3D

# Soft toy-diorama kit in the style of Pokémon Rumble: one smooth heightfield
# with hand-painted colour blending (no tiles), and rounded props (puffy
# spheres, capsules and cones) batched into MultiMeshes.

var groups = {}
var meshes = {}

# Lobed crowns, flared bark and worn stones share a small set of meshes.
# Each row is height, radius, offset along X, and the light reaching that tier.
func profile(rows: Array, sides: int, ripple: float) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(rows.size()):
		var row = rows[j]
		for i in range(sides):
			var a = TAU*i/sides
			var radius = row[1]*(1.0+ripple*(sin(3*a+row[0])+0.45*cos(5*a)))
			st.set_color(Color.WHITE.darkened(1.0-row[3]))
			st.add_vertex(Vector3(row[2]+radius*cos(a),row[0]+radius*ripple*0.36*sin(4*a),radius*sin(a)))
			if j>0:
				var k = (j-1)*sides+i
				var n = (j-1)*sides+(i+1)%sides
				if rows[j-1][1]>0:
					for idx in [k,n,k+sides]:
						st.add_index(idx)
				if row[1]>0:
					for idx in [n,n+sides,k+sides]:
						st.add_index(idx)
	st.generate_normals()
	return st.commit()

var pockets: Array[Vector4] = []

func nest(p: Vector3, radius: float, depth = 0.22):
	pockets.append(Vector4(p.x,p.z,radius,depth))

# Bake soft contact into the terrain itself so it follows hills, even on
# devices with directional shadows disabled. Only visit the local rectangle.
func contact_map(area: Rect2, step: float, cols: int, rows: int) -> PackedFloat32Array:
	var shade = PackedFloat32Array()
	shade.resize(cols*rows)
	for mark in pockets:
		var center = (Vector2(mark.x,mark.y)-area.position)/step
		var radius = mark.z/step
		for z in range(maxi(0,floori(center.y-radius)),mini(rows,ceili(center.y+radius)+1)):
			for x in range(maxi(0,floori(center.x-radius)),mini(cols,ceili(center.x+radius)+1)):
				var weight = maxf(0,1.0-center.distance_squared_to(Vector2(x,z))/(radius*radius))
				var idx = z*cols+x
				shade[idx] = maxf(shade[idx],weight*weight*mark.w)
	return shade

func _init():
	meshes.crown = profile([[-0.5,0,0,0.55],[-0.44,0.33,0,0.62],[-0.28,0.48,0,0.76],[-0.09,0.5,0,0.87],[0.18,0.41,0.025,0.96],[0.39,0.25,0.055,1.0],[0.5,0,0.07,1.0]],16,0.095)
	meshes.stone = profile([[-0.5,0,0,0.56],[-0.35,0.49,0,0.68],[0.09,0.46,-0.035,0.87],[0.39,0.32,0.04,0.98],[0.5,0,0.09,1.0]],9,0.12)
	meshes.bark = profile([[-0.5,0.52,0,0.65],[-0.27,0.31,0,0.92],[0.15,0.23,0.045,0.89],[0.5,0.21,0.11,0.63]],9,0.13)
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

# Scale in local axes so fronds and stones turn with their long axis.
func put(kind: String, pos: Vector3, size: Vector3, tint: Color, turn = 0.0, tilt = Vector3.ZERO, layer = "solid"):
	var key = kind+"/"+layer
	if not groups.has(key):
		groups[key] = {"kind":kind,"layer":layer,"t":[],"c":[]}
	groups[key].t.append(Transform3D(Basis.from_euler(Vector3(tilt.x,turn,tilt.z))*Basis.from_scale(size),pos))
	groups[key].c.append(tint)

# One smooth heightfield. height(x,z) -> float, paint(x,z,h,slope) -> Color.
func ground(area: Rect2, step: float, height: Callable, paint: Callable) -> MeshInstance3D:
	var cols = int(ceil(area.size.x/step))+1
	var rows = int(ceil(area.size.y/step))+1
	var shade = contact_map(area,step,cols,rows)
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
			var pigment: Color = paint.call(x,z,h,slope)
			st.set_color(pigment.darkened(shade[r*cols+c]))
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
	material.roughness = 0.96
	material.metallic_specular = 0.1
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
		material.roughness = 0.94
		material.metallic_specular = 0.12
		if data.layer=="solid":
			material.albedo_color = Color(0.82,0.82,0.82)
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

func tuft(p: Vector3, leaf: Color, turn: float, s: float):
	for i in range(3):
		var a = turn+i*2.1
		var v = Vector3(cos(a),0,sin(a))
		put("pebble",p+(v*0.12+Vector3.UP*0.11)*s,Vector3(0.42,0.13,0.17)*s,leaf.lightened(0.04*i),-a,Vector3(0,0,0.65+i*0.14),"flat")

func grove_tree(p: Vector3, leaf: Color, rng: RandomNumberGenerator, scale = 1.0):
	var h = rng.randf_range(1.45,1.93)*scale
	var a = rng.randf()*TAU
	var axis = Vector3(cos(a),0,sin(a))
	nest(p,1.85*scale,0.24)
	put("bark",p+Vector3.UP*(h*0.5-0.14),Vector3(0.95*scale,h+0.28,0.95*scale),Color("#81583e"),-a)
	var top = p+Vector3.UP*(h+0.23*scale)
	put("crown",top,Vector3(2.58,1.62,2.32)*scale,leaf.darkened(0.13),-a)
	put("crown",top+(axis*0.12+Vector3.UP*0.65)*scale,Vector3(1.98,1.42,1.85)*scale,leaf,1.7-a)
	put("crown",top+(axis*0.01+Vector3.UP*1.21)*scale,Vector3(1.23,0.82,1.17)*scale,leaf.lightened(0.055),a)
	for side in [-1,1]:
		tuft(p+axis*0.38*scale*side,leaf,a+side,scale)
	if rng.randf()<0.24:
		for i in range(2):
			var angle = rng.randf_range(0.58,2.55)
			put("ball",top+Vector3(cos(angle)*1.1,-0.25,sin(angle)*1.1)*scale,Vector3.ONE*0.23*scale,Color("#e78757"))

func bush(p: Vector3, leaf: Color, rng: RandomNumberGenerator):
	var s = rng.randf_range(0.72,1.16)
	var a = rng.randf()*TAU
	nest(p,1.42*s)
	put("crown",p+Vector3.UP*0.29*s,Vector3(1.44,1.06,1.25)*s,leaf,a)
	for side in [-1,1]:
		var offset = Vector3(cos(a)*side*0.53,0.14,sin(a)*side*0.53)
		put("crown",p+offset*s,Vector3(0.98,0.8,0.9)*s,leaf.darkened(0.07),a+side)

func flower(p: Vector3, petal: Color):
	tuft(p,Color("#538645"),p.x+p.z,0.68)
	for i in range(3):
		var a = i*TAU/3+p.z
		put("pebble",p+Vector3(cos(a)*0.075,0.21,sin(a)*0.075),Vector3(0.19,0.12,0.17),petal,a,Vector3.ZERO,"flat")
	put("pebble",p+Vector3.UP*0.26,Vector3(0.11,0.09,0.11),Color("#ffc557"),0,Vector3.ZERO,"flat")

func rock(p: Vector3, tint: Color, rng: RandomNumberGenerator, scale = 1.0, moss = false):
	var turn = rng.randf()*TAU
	var axis = Vector3(cos(turn),0,sin(turn))
	var s = scale*rng.randf_range(0.82,1.19)
	nest(p,1.37*s,0.29)
	put("stone",p+Vector3.UP*0.18*s,Vector3(1.46,1.04,1.11)*s,tint,-turn)
	for side in [-1,1]:
		var k = rng.randf_range(0.29,0.58)*s
		var base = p+axis*side*0.65*s
		put("stone",base+Vector3.UP*0.09*k,Vector3(1.38,1.02,1.24)*k,tint.darkened(0.09),turn+side)
		if moss:
			tuft(base+Vector3(0,0,0.25*s),Color("#58873d"),turn+side,s)
	if moss:
		put("crown",p+Vector3.UP*0.57*s,Vector3(0.79,0.32,0.65)*s,Color("#628b48"),-turn)

func palm(p: Vector3, height: float, rng: RandomNumberGenerator):
	nest(p,1.5)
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
