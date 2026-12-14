extends "res://toy_ground.gd"

# Base camp island in the Pokémon Rumble toy style: one smooth painted meadow
# with soft dirt paths from a central plaza to each station, a sandy rim that
# slopes into the sea, rounded cliffs with a waterfall behind the gate and
# puffy trees, palms and flowers around the edge.

const GATE = Vector3(0,0,-10)
const POT = Vector3(-9,0,-2)
const STONE = Vector3(9,0,-2)
const PLAZA = Vector3(0,0,1.5)
const PLAZA_RADIUS = 3.4
const BOUNDS = Rect2(-15,-11,30,22)  # walkable x/z area
const ROUTES = [[PLAZA,GATE+Vector3(0,0,1)],[PLAZA,POT],[PLAZA,STONE],[PLAZA,Vector3(0,0,12)]]
const SEA = -0.95

var foam: Array[MeshInstance3D] = []
var clock = 0.0
var rng = RandomNumberGenerator.new()
var noise = FastNoiseLite.new()

static func route_distance(x: float, z: float) -> float:
	var p = Vector2(x,z)
	var best = Vector2(PLAZA.x,PLAZA.z).distance_to(p)-PLAZA_RADIUS
	for leg in ROUTES:
		var a = Vector2(leg[0].x,leg[0].z)
		var b = Vector2(leg[1].x,leg[1].z)
		var t = clampf((p-a).dot(b-a)/(b-a).length_squared(),0,1)
		best = minf(best,p.distance_to(a.lerp(b,t))-1.25)
	return best

# Signed distance to the rounded island outline (negative inside).
func shore(x: float, z: float) -> float:
	var q = Vector2(absf(x)-14.5,absf(z-1.0)-11.5)
	var outside = Vector2(maxf(q.x,0),maxf(q.y,0)).length()+minf(maxf(q.x,q.y),0.0)-3.5
	return outside+noise.get_noise_2d(x*1.5,z*1.5)*1.2

func height_at(x: float, z: float) -> float:
	var s = shore(x,z)
	var h = -smoothstep(-1.5,3.0,s)*1.25
	# Rounded cliffs behind camp, opening into a pass behind the gate.
	var pass_gap = smoothstep(1.6,3.6,absf(x))
	var cliff = smoothstep(-12.0,-14.2,z)*(2.4+noise.get_noise_2d(x*0.8,7)*0.8)+smoothstep(-15.5,-18,z)*1.8
	h = maxf(h,cliff*lerpf(0.25,1.0,pass_gap)*smoothstep(26,18,absf(x)))
	return h

func paint_at(x: float, z: float, h: float, slope: float) -> Color:
	var mottle = noise.get_noise_2d(x*0.9+100,z*0.9)
	var grass = Color("#83b560").lerp(Color("#6a9f55"),smoothstep(-0.1,0.35,mottle))
	var near = route_distance(x,z)+noise.get_noise_2d(x*2.2+70,z*2.2)*0.34
	var path = Color("#d9b17e").lerp(Color("#c99a68"),smoothstep(-0.2,0.3,mottle))
	var plaza = Vector2(x,z-PLAZA.z).length()
	path = path.lerp(Color("#e1be86"),1.0-smoothstep(2.8,4.1,plaza))
	var verge = grass.lerp(Color("#9fa557"),1.0-smoothstep(0.1,1.1,near))
	var tint = verge.lerp(path,1.0-smoothstep(-0.48,0.48,near))
	# Painted ring round the plaza.
	tint = tint.lerp(Color("#c99a62"),(1.0-smoothstep(0.0,0.48,absf(plaza-PLAZA_RADIUS)))*0.42)
	# Sand rim and wet sand down to the water.
	var s = shore(x,z)
	tint = tint.lerp(Color("#ffe1a0"),smoothstep(-2.2,-1.0,s))
	tint = tint.lerp(Color("#e8c486"),smoothstep(1.2,2.8,s))
	# Cliffs: rock faces on steep parts, grass on top.
	var rock_face = Color("#87715b").lerp(Color("#725e50"),smoothstep(-0.3,0.3,mottle))
	var cap = Color("#548749").lerp(Color("#659554"),smoothstep(-0.2,0.4,mottle))
	var bluff = cap.lerp(rock_face,smoothstep(0.34,0.86,slope))
	return tint.lerp(bluff,smoothstep(0.0,0.54,h))

func _ready():
	rng.seed = 2026
	noise.seed = 845
	noise.frequency = 0.07
	var sea = MeshInstance3D.new()
	var water = PlaneMesh.new()
	water.size = Vector2(140,140)
	sea.mesh = water
	var tide = StandardMaterial3D.new()
	tide.albedo_color = Color("#3fc0d6")
	tide.roughness = 0.25
	tide.metallic_specular = 0.7
	sea.material_override = tide
	sea.position.y = SEA
	add_child(sea)
	var shallows = MeshInstance3D.new()
	var reef = PlaneMesh.new()
	reef.size = Vector2(48,42)
	shallows.mesh = reef
	var shallow_paint = StandardMaterial3D.new()
	shallow_paint.albedo_color = Color("#6fe2dc")
	shallow_paint.roughness = 0.3
	shallows.material_override = shallow_paint
	shallows.position = Vector3(0,SEA+0.01,1)
	add_child(shallows)
	waterfall()
	scenery()
	ground(Rect2(-26,-24,52,48),0.32,height_at,paint_at)
	flush()
	for i in range(26):
		var x = (i-12.5)*1.5
		var piece = MeshInstance3D.new()
		var crest = CapsuleMesh.new()
		crest.radius = 0.12
		crest.height = 1.3
		piece.mesh = crest
		piece.rotation.z = PI/2
		var white = StandardMaterial3D.new()
		white.albedo_color = Color("#f2fffb")
		white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		piece.material_override = white
		add_child(piece)
		piece.position = Vector3(x,SEA+0.03,17.6)
		foam.append(piece)

func waterfall():
	var x = 7.0
	for i in range(4):
		put("pill",Vector3(x+(i-1.5)*0.45,1.6,-14.0),Vector3(0.5,1.9,0.3),Color("#8beaf7") if i%2 else Color("#5ccdf0"),0.0,Vector3.ZERO,"glow")
	put("disc",Vector3(x,height_at(x,-12.4)+0.03,-12.4),Vector3(3.2,0.05,1.8),Color("#bff4fb"),0.0,Vector3.ZERO,"glow")
	for i in range(5):
		put("ball",Vector3(x+rng.randf_range(-1.3,1.3),height_at(x,-12.3)+0.15,-12.3+rng.randf_range(-0.4,0.4)),Vector3.ONE*rng.randf_range(0.35,0.6),Color("#ffffff"),0.0,Vector3.ZERO,"glow")

func at(x: float, z: float) -> Vector3:
	return Vector3(x,height_at(x,z),z)

func scenery():
	for spot in [Vector2(-17,10.5),Vector2(17,10.5),Vector2(-18,3),Vector2(18,-1.5),Vector2(-17.6,-6),Vector2(17.5,6),Vector2(-13.5,14.2),Vector2(14,14.4)]:
		palm(at(spot.x,spot.y),rng.randf_range(2.4,3.2),rng)
	for spot in [Vector2(-17.5,-1),Vector2(17.6,2.5),Vector2(-16.8,-10.2),Vector2(16.8,-9.6),Vector2(-11,-13.8),Vector2(-8.2,-13.6),Vector2(-5.4,-13.3),Vector2(-3.3,-14.7),Vector2(3.3,-14.5),Vector2(10,-13.7),Vector2(12.4,-13.8),Vector2(15.5,-12.6)]:
		grove_tree(at(spot.x,spot.y),Color("#377f48").lightened(rng.randf()*0.1),rng,rng.randf_range(1.0,1.3))
	for spot in [Vector2(-16.5,6.5),Vector2(16.5,-5),Vector2(-16,-3),Vector2(16.4,8.8),Vector2(-6,-12.4),Vector2(4.5,-12.4),Vector2(-10.2,-12.4),Vector2(9,-12.2),Vector2(12,-12.3),Vector2(-3.4,-12.6)]:
		bush(at(spot.x,spot.y),Color("#559445"),rng)
	for spot in [Vector2(-15.5,-10.6),Vector2(15.5,10),Vector2(-15.8,9),Vector2(3.5,-12.6)]:
		rock(at(spot.x,spot.y),Color("#918675"),rng,1.0,true)
	# Lanterns along the paths.
	for spot in [Vector2(-1.9,-4),Vector2(1.9,-7),Vector2(-4.6,-1.3),Vector2(4.6,-1.3),Vector2(-1.9,6.5),Vector2(1.9,9.5)]:
		var p = Vector3(spot.x,0,spot.y)
		put("post",p+Vector3(0,0.55,0),Vector3(0.16,1.1,0.16),Color("#6b4a31"))
		put("pill",p+Vector3(0,1.22,0),Vector3(0.36,0.2,0.36),Color("#ffe28a"),0.0,Vector3.ZERO,"glow")
		put("cone",p+Vector3(0,1.5,0),Vector3(0.5,0.25,0.5),Color("#3d5462"))
	# Flower beds framing the plaza.
	for side in [-1,1]:
		var bed = Vector3(side*5.2,0,4.6)
		put("disc",bed+Vector3(0,0.12,0),Vector3(2.6,0.24,1.4),Color("#a06a3e"))
		put("disc",bed+Vector3(0,0.25,0),Vector3(2.3,0.05,1.15),Color("#5d3b24"))
		for i in range(6):
			flower(bed+Vector3(-0.9+i*0.36,0.22,(i%2)*0.3-0.15),[Color("#ff6f8e"),Color("#ffe066"),Color("#ffffff")][i%3])
	# Signpost at the plaza.
	put("post",Vector3(2.9,0.6,-1.2),Vector3(0.14,1.2,0.14),Color("#8a5a36"))
	put("box",Vector3(2.9,1.05,-1.2),Vector3(1.1,0.42,0.12),Color("#e2b878"),0.3)
	# Scattered meadow flowers away from the paths.
	for i in range(28):
		var x = rng.randf_range(-15,15)
		var z = rng.randf_range(-10.5,11)
		if route_distance(x,z) > 1.0 and Vector2(x,z).distance_to(Vector2(POT.x,POT.z)) > 2.5 and Vector2(x,z).distance_to(Vector2(STONE.x,STONE.z)) > 2.5:
			var petals = [Color("#fff8da"),Color("#ffd36e"),Color("#f49792"),Color("#a5cbe2")][rng.randi()%4]
			for j in range(rng.randi_range(2,3)):
				flower(at(x+j*0.35,z+rng.randf_range(-0.36,0.36)),petals)
	# Starfish and shells on the beach.
	for i in range(8):
		var x = rng.randf_range(-15,15)
		var z = rng.randf_range(13.4,14.6)
		put("pebble",at(x,z)+Vector3(0,0.05,0),Vector3(0.4,0.1,0.4),Color("#ff9b7c"),rng.randf()*TAU)

func _process(delta):
	clock += delta
	for i in range(foam.size()):
		foam[i].position.z = 17.4+sin(clock*1.7+i*0.6)*0.45
