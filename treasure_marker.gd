extends Node3D

var lid = Node3D.new()
var age = 0.0
var opened = false

func _ready():
	var brass = Color("#ffc349")
	var oak = Color("#9c482a")
	var coal = Color("#402639")
	part(self,Vector3.ZERO,Vector3(0.94,0.42,0.58),oak)
	part(self,Vector3(0,-0.18,0),Vector3(1,0.09,0.63),brass)
	part(self,Vector3(0,0.21,0),Vector3(0.99,0.06,0.63),coal)
	add_child(lid)
	lid.position = Vector3(0,0.24,-0.3)
	part(lid,Vector3(0,0.09,0.3),Vector3(0.96,0.18,0.62),oak)
	part(lid,Vector3(0,0.21,0.3),Vector3(0.93,0.09,0.42),oak.lightened(0.15))
	for side in [-1,1]:
		part(self,Vector3(side*0.34,0,0),Vector3(0.1,0.4,0.63),brass)
		part(lid,Vector3(side*0.34,0.13,0.3),Vector3(0.1,0.27,0.65),brass)
	part(lid,Vector3(0,-0.02,0.65),Vector3(0.24,0.25,0.08),brass)
	part(lid,Vector3(0,-0.01,0.7),Vector3(0.07,0.12,0.03),coal)

func part(parent: Node3D, pos: Vector3, size: Vector3, tint: Color):
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var paint = StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.emission_enabled = true
	paint.emission = tint*0.25
	mesh.material_override = paint
	parent.add_child(mesh)
	mesh.position = pos

func _process(delta):
	if opened:
		return
	age += delta
	global_rotation = Vector3(0,sin(age*2.3)*0.35,0)
	global_position = get_parent().global_position + Vector3.UP*(2.85+sin(age*4.8)*0.12)

func burst(world: Node3D):
	if opened:
		return
	opened = true
	reparent(world,true)
	var tween = create_tween()
	tween.tween_property(lid,"rotation:x",-1.95,0.17)
	tween.parallel().tween_property(self,"position:y",position.y+0.45,0.2)
	tween.tween_property(self,"scale",Vector3.ONE*0.01,0.22)
	tween.tween_callback(queue_free)
