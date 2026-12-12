extends Node3D

var foam: Array[MeshInstance3D] = []
var clock = 0.0

func block(pos: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var piece = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	piece.mesh = box
	var paint = StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.roughness = 0.86
	piece.material_override = paint
	add_child(piece)
	piece.position = pos
	return piece

func palm(base: Vector3, height: float):
	for i in range(4):
		block(base + Vector3(0.09*i,height*(i+0.5)/4,0),Vector3(0.38,height/4,0.38),Color("#ac6639") if i%2 else Color("#c98549"))
	var crown = base + Vector3(0.3,height,0)
	for i in range(6):
		var angle = i*TAU/6
		var direction = Vector3(cos(angle),0,sin(angle))
		var leaf = block(crown+direction*0.65,Vector3(1.65,0.27,0.55),Color("#178961") if i%2 else Color("#62c953"))
		leaf.rotation = Vector3(0,-angle,0.18 if i%2 else -0.22)
	for i in [-1,1]:
		block(crown+Vector3(i*0.23,-0.23,0.25),Vector3.ONE*0.36,Color("#ffb833"))

func _ready():
	block(Vector3(0,-1.45,0),Vector3(85,0.5,85),Color("#239fc1"))
	block(Vector3(0,-1.16,0),Vector3(28,0.16,23),Color("#43d6ce"))
	block(Vector3(0,-0.78,0),Vector3(23,0.8,19),Color("#d89c5c"))
	block(Vector3(0,-0.31,0),Vector3(22,0.6,18),Color("#ffda8d"))
	block(Vector3(0,-0.11,-0.6),Vector3(19.8,0.22,15.6),Color("#8ed361"))
	for side in [-1,1]:
		for i in range(5):
			var h = 0.4 + (i%3)*0.22
			var base = Vector3(side*10.4,0,-7+i*3)
			block(base,Vector3(1.95,h,2.8),Color("#bc8050"))
			block(base+Vector3.UP*h/2,Vector3(2,0.26,2.85),Color("#59b95c"))
			if i in [0,2]:
				palm(base+Vector3.UP*(h/2+0.13),2.35+i*0.25)
			else:
				for k in range(3):
					var stem = base+Vector3(0,h/2+0.34,k*0.5-0.5)
					block(stem,Vector3(0.12,0.48,0.12),Color("#33894e"))
					block(stem+Vector3.UP*0.3,Vector3(0.32,0.28,0.32),Color("#fff6cc") if k%2 else Color("#fa7861"))
		for i in range(12):
			var x = side*(i+0.35)
			foam.append(block(Vector3(x,-1.04,9.9),Vector3(0.86,0.06,0.22),Color("#defff6")))
			block(Vector3(x,-1.12,-12-i%4),Vector3(0.7,0.18,0.18),Color("#92f5ef"))
	for i in range(7):
		var x = (i-3)*3
		var h = 1.4 + (3-abs(i-3))*0.68
		block(Vector3(x,h/2-1,-11),Vector3(3,h,3),Color("#877d77"))
		block(Vector3(x,h-1,-11),Vector3(3.1,0.42,3.1),Color("#47aa66"))
	for i in range(5):
		block(Vector3((i-2)*0.53,0.85,-9.35),Vector3(0.54,4.1,0.45),Color("#8beaf7") if i%2 else Color("#40bcea"))
		block(Vector3((i-2)*0.53,0.09,-8.85),Vector3(0.65,0.35,0.7),Color("#dffff9"))

func _process(delta):
	clock += delta
	for i in range(foam.size()):
		foam[i].position.z = 9.95+sin(clock*1.7+i*0.6)*0.33
