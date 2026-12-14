extends "res://toy_ground.gd"

# Dungeon trail in the style of Pokémon Rumble: a smooth painted floor with soft
# dirt patches and a stage circle in each clearing, rounded grassy banks that
# roll up either side, and puffy biome props on top. No tiles anywhere.

const BIOMES = [
	{"floor":"#88a557","mottle":"#68914c","patch":"#c39460","ring":"#deb77d","bank":"#775339","top":"#397442","top2":"#548b45","sky":"#9fe6ff","fog":"#c9f3ff"},
	{"floor":"#dda75c","mottle":"#d09950","patch":"#b87c44","ring":"#fff0c8","bank":"#a2603a","top":"#c88d4b","top2":"#d69d5a","sky":"#ffd9a0","fog":"#ffe9c6"},
	{"floor":"#b0d0e4","mottle":"#9cc2da","patch":"#74a9d0","ring":"#ffffff","bank":"#6f8aa1","top":"#e3eff6","top2":"#d2e5ef","sky":"#b9dcf5","fog":"#e2f2ff"},
	{"floor":"#735c60","mottle":"#655054","patch":"#45353a","ring":"#d99a7c","bank":"#43303a","top":"#52404a","top2":"#5c4952","sky":"#4a3247","fog":"#6a3e46"}
]

var rng = RandomNumberGenerator.new()
var noise = FastNoiseLite.new()
var biome = 0
var pal = {}
var span = 26.0

func c(key) -> Color:
	return Color(pal[key])

func width_at(z: float) -> float:
	var d = absf(z-roundf(z/span)*span)
	return lerpf(10.5,3.6,smoothstep(6.0,12.0,d))

func bank(x: float, z: float) -> float:
	return absf(x)-(width_at(z)+0.9)+noise.get_noise_2d(x*2.0,z*2.0)*0.9

func height_at(x: float, z: float) -> float:
	var d = bank(x,z)
	var rise = smoothstep(0.0,2.2,d)*1.15+smoothstep(7.0,10.0,d)*0.9
	return rise+maxf(0.0,noise.get_noise_2d(x*1.3+40,z*1.3))*0.35*smoothstep(1.5,4.0,d)

func paint_at(x: float, z: float, h: float, slope: float) -> Color:
	var mottle = noise.get_noise_2d(x*0.9+100,z*0.9)
	var floor_tint = c("floor").lerp(c("mottle"),smoothstep(-0.15,0.25,mottle))
	# A single worn track widens into each arena. Shallow noise breaks up
	# the verge without isolating patches of dirt inside the meadow.
	var d = absf(z-roundf(z/span)*span)
	var center = 0.48*sin(z*0.46)+0.24*sin(z*0.77)
	var across = absf(x-center)
	var edge = minf(across-2.15,Vector2(across*0.87,d).length()-7.35)
	var grain = noise.get_noise_2d(4*x,4*z)
	edge += 0.62*grain+0.48*mottle
	var clay = c("patch").lerp(c("floor"),0.1+0.1*grain)
	var weight = 1.0-smoothstep(-0.95,0.95,edge)
	floor_tint = floor_tint.lerp(clay,weight*(0.95 if biome==0 else 0.73))
	floor_tint = floor_tint.darkened(0.045*(1.0-smoothstep(0.0,1.25,absf(edge))))
	floor_tint = floor_tint.darkened(smoothstep(-1.55,0.32,bank(x,z))*0.2)
	var top = c("top").lerp(c("top2"),smoothstep(-0.2,0.4,mottle))
	var tint = floor_tint.lerp(top,smoothstep(0.05,0.96,h))
	tint = tint.lerp(c("bank"),smoothstep(0.18,0.61,slope)*smoothstep(0.02,0.26,h))
	# Darker toward the very edges, like a vignette on a play set.
	return tint.darkened(smoothstep(10.0,22.0,absf(x))*0.18)

func build(kind: int, trail_span: float):
	biome = kind
	span = trail_span
	pal = BIOMES[kind]
	rng.seed = 845+kind*977
	noise.seed = 31+kind
	noise.frequency = 0.06
	for row in range(-70,14,2):
		for col in range(-28,29,2):
			var x = col+rng.randf_range(-0.9,0.9)
			var z = row+rng.randf_range(-0.9,0.9)
			var d = bank(x,z)
			var p = Vector3(x,height_at(x,z),z)
			if d > 2.1:
				decorate(p)
			elif biome==0 and d > -0.9 and d < -0.12 and rng.randf()<0.68:
				tuft(p,c("top2"),rng.randf()*TAU,1.15)
			elif d < -1.0 and absf(x)>2.5 and rng.randf() < 0.08:
				floor_bit(p,Vector2(x,z-roundf(z/span)*span).length())
	ground(Rect2(-30,-74,60,92),0.4,height_at,paint_at)
	for k in range(3):
		stage_ring(Vector3(0,0.02,-k*span))
	# Chevrons painted on the floor between clearings point the way on.
	for z in [-13,-39]:
		for side in [-1,1]:
			put("box",Vector3(side*0.42,0.02,z),Vector3(1.15,0.04,0.3),c("ring").darkened(0.13),-side*0.62,Vector3.ZERO,"flat")
	flush()

# Soft-edged painted circle marking each battle clearing.
func stage_ring(center: Vector3):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tint = c("ring")
	var bands = [[6.34,6.53,0.0,0.37],[6.53,6.67,0.37,0.37],[6.67,6.86,0.37,0.0]]
	for i in range(96):
		var a0 = TAU*i/96.0
		var a1 = TAU*(i+1)/96.0
		for band in bands:
			var p = [Vector3(cos(a0),0,sin(a0))*band[0],Vector3(cos(a1),0,sin(a1))*band[0],Vector3(cos(a1),0,sin(a1))*band[1],Vector3(cos(a0),0,sin(a0))*band[1]]
			for k in [0,2,1,0,3,2]:
				st.set_normal(Vector3.UP)
				st.set_color(Color(tint,band[2] if k < 2 else band[3]))
				st.add_vertex(center+p[k])
	var ring = MeshInstance3D.new()
	ring.mesh = st.commit()
	var paint = StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.roughness = 0.9
	ring.material_override = paint
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)

func floor_bit(p: Vector3, spot: float):
	if spot < 7.55:
		return
	match biome:
		0: flower(p,[Color("#ffffff"),Color("#ffe066"),Color("#ff8fb1")][rng.randi()%3])
		1: put("pebble",p+Vector3(0,0.08,0),Vector3(0.4,0.22,0.32),c("patch").darkened(0.15),rng.randf()*TAU)
		2: put("ball",p+Vector3(0,0.1,0),Vector3(0.45,0.3,0.45),Color("#ffffff"))
		3: put("disc",p+Vector3(0,0.01,0),Vector3(0.9,0.03,0.9),Color("#ff7a2a"),0.0,Vector3.ZERO,"glow")

func decorate(p: Vector3):
	var roll = rng.randf()
	if biome!=0 and roll<[0.0,0.2,0.33,0.16][biome]:
		nest(p,1.46,0.21)
	match biome:
		0:
			if roll < 0.31: grove_tree(p,c("top").lerp(c("top2"),rng.randf()),rng,rng.randf_range(0.78,1.15))
			elif roll < 0.49: bush(p,c("top2"),rng)
			elif roll < 0.55: flower(p,[Color("#ff6f8e"),Color("#ffe066"),Color("#ffffff"),Color("#9fd1ff")][rng.randi()%4])
			elif roll < 0.65: rock(p,Color("#897d69"),rng,1.0,true)
		1:
			if roll < 0.12: cactus(p)
			elif roll < 0.2: mesa(p)
			elif roll < 0.3: rock(p,Color("#d99a62"),rng,1.2)
			elif roll < 0.34: palm(p,rng.randf_range(2.2,3.0),rng)
		2:
			if roll < 0.24: pine(p)
			elif roll < 0.33: ice(p)
			elif roll < 0.45: put("ball",p+Vector3(0,0.3,0),Vector3(1.1,0.75,1.0)*rng.randf_range(0.8,1.3),Color("#ffffff"))
			elif roll < 0.5: rock(p,Color("#9fb3c2"),rng)
		3:
			if roll < 0.16: spire(p)
			elif roll < 0.26: lava(p)
			elif roll < 0.34: rock(p,Color("#3e3036"),rng,1.3)
			elif roll < 0.4: put("cone",p+Vector3(0,0.5,0),Vector3(0.5,1.2,0.5),Color("#ff8a3a"),0.0,Vector3(rng.randf_range(-0.3,0.3),0,rng.randf_range(-0.3,0.3)),"glow")

func cactus(p: Vector3):
	var h = rng.randf_range(1.2,2.0)
	var green = Color("#5aa75a")
	put("pill",p+Vector3(0,h*0.5,0),Vector3(0.6,h*0.5,0.6),green)
	put("ball",p+Vector3(0,h+0.02,0),Vector3(0.36,0.22,0.36),Color("#ff8fb1"))
	for side in [-1,1]:
		if rng.randf() < 0.7:
			var y = rng.randf_range(0.5,h*0.7)
			put("pill",p+Vector3(side*0.42,y+0.25,0),Vector3(0.34,0.32,0.34),green.lightened(0.05))

func mesa(p: Vector3):
	var colors = [Color("#d9844f"),Color("#eaa66a"),Color("#c9703f")]
	for i in range(3):
		put("disc",p+Vector3(0,0.24+i*0.53,0),Vector3(2.2-i*0.45,0.55,1.9-i*0.4),colors[i],rng.randf()*TAU)

func pine(p: Vector3):
	put("bark",p+Vector3(0,0.36,0),Vector3(0.77,1.05,0.77),Color("#7a5038"))
	for i in range(3):
		var s = 1.9-i*0.5
		put("cone",p+Vector3(0,0.95+i*0.7,0),Vector3(s,1.1,s),Color("#3f8f6a").darkened(i*0.04))
		put("cone",p+Vector3(0,1.18+i*0.7,0),Vector3(s*0.62,0.5,s*0.62),Color("#ffffff"))

func ice(p: Vector3):
	for i in range(rng.randi_range(2,3)):
		var h = rng.randf_range(0.8,1.6)
		put("cone",p+Vector3(rng.randf_range(-0.4,0.4),h*0.5,rng.randf_range(-0.4,0.4)),Vector3(0.45,h,0.45),Color("#bdf2ff"),rng.randf()*TAU,Vector3(rng.randf_range(-0.3,0.3),0,rng.randf_range(-0.3,0.3)),"clear")

func spire(p: Vector3):
	var h = rng.randf_range(2.0,3.4)
	put("cone",p+Vector3(0,h*0.5,0),Vector3(1.4,h,1.4),Color("#3b2d36"),rng.randf()*TAU)
	put("cone",p+Vector3(0.6,h*0.3,0.2),Vector3(0.8,h*0.6,0.8),Color("#46363f"),rng.randf()*TAU)

func lava(p: Vector3):
	put("disc",p+Vector3(0,0.03,0),Vector3(2.0,0.05,1.7),Color("#ff7a2a"),rng.randf()*TAU,Vector3.ZERO,"glow")
	put("disc",p+Vector3(0.2,0.06,0.1),Vector3(0.9,0.04,0.7),Color("#ffd04a"),0.0,Vector3.ZERO,"glow")
	put("disc",p,Vector3(2.4,0.1,2.1),Color("#2b1f26"))

func sky() -> Color:
	return c("sky")

func fog() -> Color:
	return c("fog")
