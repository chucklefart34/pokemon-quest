extends Control

# Dashed "sewn" line drawn just inside a panel's edge.
var tint = Color("#70efd059")
var radius = 18.0
var dash = 9.0
var gap = 7.0

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw():
	var r = minf(radius,minf(size.x,size.y)*0.5)
	var path = PackedVector2Array()
	var corners = [Vector2(size.x-r,r),Vector2(size.x-r,size.y-r),Vector2(r,size.y-r),Vector2(r,r)]
	for i in range(4):
		for step in range(9):
			var a = -PI/2+i*PI/2+step*PI/16
			path.append(corners[i]+Vector2(cos(a),sin(a))*r)
	path.append(path[0])
	var carry = 0.0
	var drawing = true
	for i in range(path.size()-1):
		var a = path[i]
		var b = path[i+1]
		var length = a.distance_to(b)
		var t = 0.0
		while t < length:
			var span = (dash if drawing else gap)-carry
			var end = minf(length,t+span)
			if drawing:
				draw_line(a.lerp(b,t/length),a.lerp(b,end/length),tint,3.0,true)
			carry = 0.0 if end-t >= span else carry+(end-t)
			if end-t >= span:
				drawing = not drawing
			t = end
