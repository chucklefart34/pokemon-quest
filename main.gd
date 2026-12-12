extends Node3D

var team: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var rng = RandomNumberGenerator.new()
var status: Label
var wave = 0
var food = 0
var cooldown = 0.0
var active = false
var timer = 0.0
var shiny = false

func cube(parent: Node3D, pos: Vector3, size: Vector3, color: Color):
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	parent.add_child(mesh)
	mesh.position = pos
	return mesh

func bird(pos: Vector3, gold: bool):
	var n = Node3D.new()
	add_child(n)
	n.position = pos
	var c = Color.ORANGE if gold else Color.STEEL_BLUE
	cube(n, Vector3(0,0.65,0), Vector3(0.85,0.85,1.0), c)
	cube(n, Vector3(0,1.35,-0.25), Vector3(0.65,0.7,0.65), c)
	cube(n, Vector3(0,1.2,-0.85), Vector3(0.32,0.28,0.7), Color.GOLD)
	for side in [-1,1]:
		cube(n, Vector3(side*0.55,0.65,0), Vector3(0.3,0.65,0.8), c)
		cube(n, Vector3(side*0.23,0.15,0), Vector3(0.22,0.3,0.4), Color.ORANGE)
		cube(n, Vector3(side*0.33,1.48,-0.43), Vector3(0.08,0.12,0.12), Color.BLACK)
	return n

func _ready():
	rng.randomize()
	var camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,15,18)
	camera.look_at(Vector3.ZERO)
	camera.current = true
	var light = DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-55,-30,0)
	light.shadow_enabled = true
	cube(self,Vector3(0,-0.3,0),Vector3(22,0.6,18),Color.SEA_GREEN)
	for i in range(3):
		team.append({"node":bird(Vector3(i*2-2,0,5),i==1),"hp":9999.0,"attack":500.0})
	var layer = CanvasLayer.new()
	add_child(layer)
	var panel = VBoxContainer.new()
	layer.add_child(panel)
	panel.position = Vector2(20,20)
	status = Label.new()
	panel.add_child(status)
	for pair in [["Start expedition",start_wave],["Water blast",blast],["Cook / heal (3 food)",cook],["Toggle shiny lead",toggle_shiny]]:
		var button = Button.new()
		button.text = pair[0]
		button.pressed.connect(pair[1])
		panel.add_child(button)
	refresh()

func refresh():
	var hp = 0
	for p in team:
		hp += int(p.hp)
	status.text = "QUEST ULTIMATE | Wave %d | Food %d | Team HP %d | Enemies %d" % [wave,food,hp,enemies.size()]

func start_wave():
	if active:
		return
	wave += 1
	active = true
	for i in range(mini(3+wave,12)):
		var n = Node3D.new()
		add_child(n)
		n.position = Vector3(rng.randf_range(-8,8),0,rng.randf_range(-7,-2))
		cube(n,Vector3(0,0.55,0),Vector3(1,1.1,1),Color.CORAL)
		enemies.append({"node":n,"hp":float(250+wave*100)})
	refresh()

func blast():
	if cooldown > 0 or not active:
		return
	cooldown = 3.0
	for e in enemies:
		e.hp -= 2500
	cleanup()

func cleanup():
	for i in range(enemies.size()-1,-1,-1):
		if enemies[i].hp <= 0:
			enemies[i].node.queue_free()
			enemies.remove_at(i)
			food += 1
	if enemies.is_empty() and active:
		active = false
		save_game()
	refresh()

func cook():
	if food < 3:
		return
	food -= 3
	for p in team:
		p.hp = 9999.0
	refresh()

func toggle_shiny():
	shiny = not shiny
	var old = team[0].node
	team[0].node = bird(old.position,shiny)
	old.queue_free()

func save_game():
	var f = FileAccess.open("user://progress.json",FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"wave":wave,"food":food}))

func _process(delta):
	cooldown = maxf(0,cooldown-delta)
	if not active:
		return
	timer += delta
	for p in team:
		if enemies.is_empty():
			break
		var target = enemies[0]
		p.node.position = p.node.position.move_toward(target.node.position,delta*3.0)
		if timer >= 0.7 and p.node.position.distance_to(target.node.position)<1.5:
			target.hp -= p.attack
			p.hp = maxf(1,p.hp-10)
	if timer >= 0.7:
		timer = 0
		cleanup()
