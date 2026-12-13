extends Node3D

# Toy-diorama dungeon in the spirit of Pokémon Rumble: a tiled play mat for the
# trail, raised grass ledges, fenced edges, chunky props and a sky tint per biome.
# Everything is drawn through a few MultiMeshes so long trails stay cheap.

const TILE = 2.0
const LEDGE = 0.5

# grass, grass alt, path, path alt, grout, ledge side, accent, sky
const BIOMES = [
	{"grass":"#5cb548","grass2":"#55aa42","path":"#5fa344","path2":"#5a9c40","patch":"#9c7444","grout":"#4f8f3c","side":"#7a4e30","arena":"#c8b27a","sky":"#9fe6ff","fog":"#c9f3ff","fence":"#c98a4c"},
	{"grass":"#d89150","grass2":"#cf884a","path":"#c99551","path2":"#c38f4c","patch":"#a8743f","grout":"#b98048","side":"#9c5634","arena":"#e9c88c","sky":"#ffd9a0","fog":"#ffe9c6","fence":"#8f5532"},
	{"grass":"#e4f1f8","grass2":"#dbebf4","path":"#8fb6c9","path2":"#89b0c3","patch":"#6aa2c7","grout":"#8db3c6","side":"#6c8fa6","arena":"#dff1f8","sky":"#b9dcf5","fog":"#e2f2ff","fence":"#8a6a52"},
	{"grass":"#4b3c48","grass2":"#463843","path":"#6e5a5c","path2":"#685557","patch":"#3f3137","grout":"#2c2026","side":"#2f2329","arena":"#b08470","sky":"#4a3247","fog":"#6a3e46","fence":"#4a3436"}
]

var groups = {}
var rng = RandomNumberGenerator.new()
var biome = 0
var pal = {}
var span = 26.0

func c(key) -> Color:
	return Color(pal[key])

func add(group: String, pos: Vector3, size: Vector3, tint: Color, turn = 0.0, tilt = Vector3.ZERO):
	if not groups.has(group):
		groups[group] = {"t":[],"c":[]}
	var basis = Basis.from_euler(Vector3(tilt.x,turn,tilt.z)).scaled(size)
	groups[group].t.append(Transform3D(basis,pos))
	groups[group].c.append(tint)

func block(pos,size,tint,turn = 0.0,tilt = Vector3.ZERO):
	add("solid",pos,size,tint,turn,tilt)

func width_at(z: float) -> float:
	var d = absf(z-roundf(z/span)*span)
	return lerpf(10.5,3.6,smoothstep(6.0,12.0,d))

func build(kind: int, trail_span: float):
	biome = kind
	span = trail_span
	pal = BIOMES[kind]
	rng.seed = 845+kind*977
	groups.clear()
	# Grout slab under everything; the gaps between tiles show it as grid lines.
	block(Vector3(0,-0.6,-26),Vector3(64,1.0,96),c("grout"))
	var noise = FastNoiseLite.new()
	noise.seed = 31+kind
	noise.frequency = 0.07
	for row in range(-35,8):
		var z = row*TILE
		var w = width_at(z)
		var clearing = Vector2(0,z-roundf(z/span)*span)
		for col in range(-15,16):
			var x = col*TILE
			var checker = (row+col)%2 == 0
			var spot = Vector2(x,clearing.y).length()
			if absf(x) <= w+0.6:
				var tint = c("path") if checker else c("path2")
				var patchy = noise.get_noise_2d(x,z) > 0.22
				if patchy:
					tint = c("patch").lightened(0.02 if checker else 0.0)
				tint = tint.lightened(rng.randf_range(-0.015,0.015))
				block(Vector3(x,-0.12,z),Vector3(TILE-0.07,0.24,TILE-0.07),tint)
				if kind == 3 and patchy and rng.randf() < 0.3:
					add("glow",Vector3(x+rng.randf_range(-0.5,0.5),0.005,z),Vector3(0.12,0.02,1.4),Color("#ff7a2a"),rng.randf()*PI)
				elif rng.randf() < 0.09 and spot > 3.0:
					pebble(Vector3(x+rng.randf_range(-0.6,0.6),0,z+rng.randf_range(-0.6,0.6)))
			else:
				var raise = LEDGE+(0.25 if absf(x) > w+7 else 0.0)+(0.25 if absf(x) > w+12 else 0.0)
				var tint = (c("grass") if checker else c("grass2")).lightened(rng.randf_range(-0.03,0.03))
				# Earth side under the turf so the ledge reads as a stacked toy block.
				block(Vector3(x,raise*0.5-0.2,z),Vector3(TILE,raise+0.4,TILE),c("side"))
				block(Vector3(x,raise-0.08,z),Vector3(TILE-0.06,0.18,TILE-0.06),tint)
				if absf(x) > w+1.8:
					decorate(Vector3(x,raise,z),row,col)
		# Fence posts along both path edges, with rails.
		for side in [-1,1]:
			var edge = side*(w+1.25)
			if row%2 == 0:
				fence_post(Vector3(edge,LEDGE,z))
			block(Vector3(edge,LEDGE+0.55,z),Vector3(0.18,0.16,TILE),c("fence").lightened(0.1))
			if rng.randf() < 0.35:
				tuft(Vector3(side*(w-0.3-rng.randf()*1.2),0,z+rng.randf_range(-0.8,0.8)))
	# Painted arena circle in each clearing, like a Rumble battle stage.
	for k in range(3):
		arena_ring(Vector3(0,0.012,-k*span))
	# Direction arrows painted on the mat between clearings.
	for z in [-13,-39]:
		for side in [-1,1]:
			block(Vector3(side*0.45,0.01,z),Vector3(1.2,0.03,0.26),Color("#ffe28a"),-side*0.62)
	flush()

func arena_ring(center: Vector3):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps = 64
	var tint = c("arena")
	for band in [[6.3,7.0,tint],[7.0,7.25,tint.darkened(0.25)]]:
		st.set_color(band[2])
		for i in range(steps):
			var a0 = TAU*i/steps
			var a1 = TAU*(i+1)/steps
			var p = [Vector3(cos(a0),0,sin(a0))*band[0],Vector3(cos(a1),0,sin(a1))*band[0],Vector3(cos(a1),0,sin(a1))*band[1],Vector3(cos(a0),0,sin(a0))*band[1]]
			for k in [0,2,1,0,3,2]:
				st.add_vertex(center+p[k])
	st.generate_normals()
	var ring = MeshInstance3D.new()
	ring.mesh = st.commit()
	var paint = StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.roughness = 0.9
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	ring.material_override = paint
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)

func pebble(p: Vector3):
	var tint = c("patch").darkened(0.18)
	if biome == 0 and rng.randf() < 0.6:
		var petal = [Color("#ffffff"),Color("#ffe066"),Color("#ff8fb1")][rng.randi()%3]
		block(p+Vector3(0,0.05,0),Vector3(0.2,0.08,0.2),petal,rng.randf()*TAU)
		return
	block(p+Vector3(0,0.06,0),Vector3(0.32,0.14,0.26),tint,rng.randf()*TAU)

func fence_post(p: Vector3):
	block(p+Vector3(0,0.45,0),Vector3(0.32,0.9,0.32),c("fence"))
	block(p+Vector3(0,0.95,0),Vector3(0.4,0.12,0.4),c("fence").lightened(0.18))

func tuft(p: Vector3):
	var g = c("grass").darkened(0.15) if biome != 3 else Color("#8a5a4a")
	if biome == 2:
		g = Color("#9fc7d8")
	for i in range(3):
		block(p+Vector3((i-1)*0.14,0.1+0.04*(i%2),0),Vector3(0.1,0.22+0.08*(i%2),0.1),g,rng.randf()*TAU)

func decorate(p: Vector3, row: int, col: int):
	var roll = rng.randf()
	match biome:
		0:
			if roll < 0.16: round_tree(p,c("grass").darkened(0.12))
			elif roll < 0.26: bush(p,c("grass").darkened(0.2))
			elif roll < 0.42: flowers(p)
			elif roll < 0.47: rock(p,Color("#b9b4a6"))
		1:
			if roll < 0.12: cactus(p)
			elif roll < 0.22: mesa(p)
			elif roll < 0.3: rock(p,Color("#d49a62"))
			elif roll < 0.34: bones(p)
		2:
			if roll < 0.18: pine(p)
			elif roll < 0.27: crystal(p,Color("#a8ecff"),false)
			elif roll < 0.37: snowball(p)
			elif roll < 0.41: rock(p,Color("#9fb3c2"))
		3:
			if roll < 0.13: spire(p)
			elif roll < 0.21: lava_pool(p)
			elif roll < 0.29: crystal(p,Color("#ff7b3a"),true)
			elif roll < 0.36: dead_tree(p)

# Rounded voxel canopy: stacked boxes that step in, like Rumble's ball trees.
func round_tree(p,leaf):
	var h = rng.randf_range(1.4,2.2)
	var turn = rng.randf()*TAU
	block(p+Vector3(0,h*0.5,0),Vector3(0.5,h,0.5),Color("#8a5a36"),turn)
	var top = p+Vector3(0,h+0.7,0)
	block(top,Vector3(2.0,1.2,2.0),leaf,turn)
	block(top+Vector3(0,0.15,0),Vector3(2.4,0.7,1.5),leaf.lightened(0.05),turn)
	block(top+Vector3(0,0.15,0),Vector3(1.5,0.7,2.4),leaf.lightened(0.05),turn)
	block(top+Vector3(0,0.85,0),Vector3(1.3,0.5,1.3),leaf.lightened(0.14),turn)
	if rng.randf() < 0.4:
		for i in range(3):
			var a = turn+i*2.1
			block(top+Vector3(cos(a)*0.95,0.1,sin(a)*0.95),Vector3.ONE*0.28,Color("#ff5d5d"),a)

func bush(p,leaf):
	var turn = rng.randf()*TAU
	block(p+Vector3(0,0.35,0),Vector3(1.3,0.7,1.1),leaf,turn)
	block(p+Vector3(0.1,0.78,0),Vector3(0.8,0.4,0.7),leaf.lightened(0.1),turn)

func flowers(p):
	var colors = [Color("#ff6f8e"),Color("#ffe066"),Color("#ffffff"),Color("#ff9d47"),Color("#9fd1ff")]
	for i in range(rng.randi_range(2,4)):
		var q = p+Vector3(rng.randf_range(-0.7,0.7),0,rng.randf_range(-0.7,0.7))
		block(q+Vector3(0,0.18,0),Vector3(0.08,0.36,0.08),Color("#4d9a3c"))
		block(q+Vector3(0,0.4,0),Vector3(0.26,0.14,0.26),colors[rng.randi()%colors.size()],rng.randf()*TAU)
		block(q+Vector3(0,0.48,0),Vector3(0.1,0.05,0.1),Color("#ffcf3a"))

func rock(p,tint):
	var turn = rng.randf()*TAU
	var s = rng.randf_range(0.6,1.2)
	block(p+Vector3(0,0.3*s,0),Vector3(1.1,0.6,0.9)*s,tint,turn)
	block(p+Vector3(0.15,0.7*s,0),Vector3(0.6,0.35,0.55)*s,tint.lightened(0.1),turn+0.4)

func cactus(p):
	var h = rng.randf_range(1.4,2.4)
	var green = Color("#5aa35a")
	block(p+Vector3(0,h*0.5,0),Vector3(0.55,h,0.55),green)
	block(p+Vector3(0,h+0.05,0),Vector3(0.4,0.12,0.4),Color("#ff8fb1"))
	for side in [-1,1]:
		if rng.randf() < 0.75:
			var y = rng.randf_range(0.5,h*0.7)
			block(p+Vector3(side*0.45,y,0),Vector3(0.45,0.3,0.3),green)
			block(p+Vector3(side*0.6,y+0.35,0),Vector3(0.3,0.75,0.3),green.lightened(0.06))

func mesa(p):
	var turn = rng.randf()*0.5
	var colors = [Color("#d9844f"),Color("#e8a167"),Color("#c9703f")]
	for i in range(3):
		block(p+Vector3(0,0.35+i*0.6,0),Vector3(2.0-i*0.35,0.6,1.7-i*0.3),colors[i],turn)

func bones(p):
	block(p+Vector3(0,0.1,0),Vector3(0.9,0.14,0.16),Color("#fff6e0"),rng.randf()*TAU)

func pine(p):
	var turn = rng.randf()*TAU
	block(p+Vector3(0,0.5,0),Vector3(0.4,1.0,0.4),Color("#7a5038"))
	for i in range(3):
		var s = 2.0-i*0.55
		block(p+Vector3(0,1.1+i*0.75,0),Vector3(s,0.7,s),Color("#3f8f6a").darkened(i*0.05),turn+i*0.4)
		block(p+Vector3(0,1.48+i*0.75,0),Vector3(s*0.8,0.14,s*0.8),Color("#ffffff"),turn+i*0.4)

func crystal(p,tint,hot):
	for i in range(rng.randi_range(2,3)):
		var h = rng.randf_range(0.7,1.6)
		var tilt = Vector3(rng.randf_range(-0.35,0.35),0,rng.randf_range(-0.35,0.35))
		add("glow" if hot else "ice",p+Vector3(rng.randf_range(-0.4,0.4),h*0.45,rng.randf_range(-0.4,0.4)),Vector3(0.38,h,0.38),tint.lightened(rng.randf()*0.15),rng.randf()*TAU,tilt)

func snowball(p):
	block(p+Vector3(0,0.35,0),Vector3(1.0,0.7,1.0),Color("#ffffff"),rng.randf()*TAU)
	block(p+Vector3(0,0.75,0),Vector3(0.6,0.3,0.6),Color("#f2fbff"),rng.randf()*TAU)

func spire(p):
	var turn = rng.randf()*TAU
	var dark = Color("#3b2d36")
	for i in range(4):
		block(p+Vector3(0,0.4+i*0.75,0),Vector3(1.3-i*0.28,0.8,1.2-i*0.26),dark.lightened(i*0.05),turn+i*0.3)

func lava_pool(p):
	add("glow",p+Vector3(0,0.02,0),Vector3(1.8,0.08,1.8),Color("#ff7a2a"))
	add("glow",p+Vector3(0.2,0.05,0.1),Vector3(0.7,0.06,0.7),Color("#ffd04a"))
	for side in [-1,1]:
		block(p+Vector3(side*1.0,0.12,0),Vector3(0.25,0.25,2.0),Color("#2b1f26"))

func dead_tree(p):
	var turn = rng.randf()*TAU
	block(p+Vector3(0,0.9,0),Vector3(0.35,1.8,0.35),Color("#4a3530"),turn)
	block(p+Vector3(0.35,1.5,0),Vector3(0.8,0.18,0.18),Color("#4a3530"),turn,Vector3(0,0,0.5))

func flush():
	var unit = BoxMesh.new()
	for key in groups:
		var data = groups[key]
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = unit
		mm.instance_count = data.t.size()
		for i in range(data.t.size()):
			mm.set_instance_transform(i,data.t[i])
			mm.set_instance_color(i,data.c[i])
		var paint = StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo = true
		paint.roughness = 0.82
		match key:
			"glow":
				paint.emission_enabled = true
				paint.emission = Color("#ff7a2a") if biome == 3 else Color("#8fe9ff")
				paint.emission_energy_multiplier = 0.9
			"ice":
				paint.roughness = 0.25
				paint.metallic_specular = 0.9
				paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				paint.albedo_color = Color(1,1,1,0.82)
		var node = MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = paint
		if key == "ice":
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)

func sky() -> Color:
	return c("sky")

func fog() -> Color:
	return c("fog")
