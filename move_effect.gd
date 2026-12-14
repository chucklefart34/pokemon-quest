extends Node3D

# One colored, instanced mesh per action. Coordinates are relative to the hit,
# so effects can finish even after a defeated creature has left the scene.
const MOVES = {
	"normal":["Echo burst","#e6dfca",4.5,4.0],
	"fire":["Flame burst","#ff7639",4.0,4.5],
	"water":["Water pulse","#4abaff",6.0,5.0],
	"grass":["Leaf storm","#87e452",5.0,4.0],
	"electric":["Thunder shock","#ffdc38",5.0,4.0],
	"ice":["Frost bloom","#8cfaff",5.0,4.0],
	"fighting":["Focus smash","#ff624c",4.5,4.0],
	"poison":["Venom mist","#dd73f3",4.5,4.0],
	"ground":["Earth break","#e7af55",4.5,4.0],
	"flying":["Wind shear","#bcceff",4.5,4.0],
	"psychic":["Mind wave","#ff77ad",6.0,3.5],
	"bug":["Swarm rush","#c6e84a",4.5,4.0],
	"rock":["Stone fall","#d1ae80",4.5,4.0],
	"ghost":["Wisp tide","#ac87ff",6.0,3.5],
	"dragon":["Drake spiral","#8d92ff",4.5,4.0],
	"dark":["Night cleave","#a391be",4.5,4.0],
	"steel":["Steel rend","#c1ddf2",4.5,4.0],
	"fairy":["Star shower","#ffb7e2",4.5,4.0]
}

static func profile(element):
	var spec = MOVES.get(element,MOVES.normal)
	return {"kind":element,"name":spec[0],"color":Color(spec[1]),"range":spec[2],"mult":spec[3]}

var batch = MultiMesh.new()
var kind = ""
var tint: Color
var hot: Color
var deep: Color
var count = 0
var age = 0.0
var duration = 0.42
var reach = 1.0
var source: Vector3
var accent = false
var hostile = false
var path = ""
var zone_radius = 0.0
var zone_inner = 0.0
var detail = true
var fade = 1.0
var point = Vector3.ZERO

func _init():
	var cube = BoxMesh.new()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cube.material = mat
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = cube
	batch.instance_count = 80
	batch.visible_instance_count = 0
	batch.custom_aabb = AABB(Vector3(-16,-3,-16),Vector3(32,11,32))
	var view = MultiMeshInstance3D.new()
	view.multimesh = batch
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(view)

func palette(element):
	kind = element
	tint = Color(MOVES[kind][1])
	hot = tint.lightened(0.66)
	deep = tint.darkened(0.38)

func launch(element,origin,target,strong,enemy,full,pattern="",radius=0.0,inner=0.0):
	palette(element)
	position = target
	source = origin-target
	accent = strong
	hostile = enemy
	detail = full
	path = pattern
	zone_radius = radius
	zone_inner = inner
	reach = 1.07 if strong else 0.63
	duration = 0.52 if strong else 0.31
	if pattern=="dash":
		duration = 0.24
	elif pattern in ["finish","cast","perfect"]:
		duration = 0.61
	draw_frame(0.0)

# A tapered crescent travels with the attacker, even on a miss.
var sweep_anchor: Node3D
var sweep_side = 1.0
var sweep_height = 0.7

func sweep(element, actor: Node3D, side, heavy):
	palette(element)
	path = "sweep"
	sweep_anchor = actor
	sweep_side = side
	accent = heavy
	duration = 0.34 if heavy else 0.29
	var height = actor.get_meta("field_top",1.4)
	sweep_height = clampf(height*0.6,0.45,1.35)
	reach = clampf(height*0.52+0.8,1.2,2.1)+(0.32 if heavy else 0.0)
	draw_frame(0.0)

func sweep_frame(t):
	if not is_instance_valid(sweep_anchor):
		queue_free()
		return
	global_transform = sweep_anchor.global_transform
	var head = smoothstep(0.07,0.67,t)
	var tail = smoothstep(0.23,0.94,t)
	var prior = Vector3.ZERO
	for j in range(15):
		var u = j/14.0
		var phase = lerpf(tail,head,u)
		var a = (phase-0.5)*2.64*sweep_side
		var lift = (0.53-phase)*0.66 if not accent else 0.52*sin(phase*PI)
		var tip = Vector3(sin(a)*reach,sweep_height+lift,-cos(a)*reach-0.14)
		if j>0:
			var width = (0.16 if accent else 0.105)*sin(PI*t)*sqrt(u)
			line(prior,tip,width,hot if u>0.72 else tint)
			line(prior*0.89,tip*0.89,width*0.43,Color("#ffcf58") if accent else hot)
		prior = tip

func prepare(element):
	palette(element)
	set_process(false)

# Driven by the enemy's remaining windup, including pauses from freeze.
func wind(fraction,origin,target,pattern):
	count = 0
	var t = clampf(fraction,0,1)
	var at = origin+Vector3.UP*1.1
	if pattern=="lob":
		at = at.lerp(target+Vector3.UP*0.45,t)+Vector3.UP*2.7*sin(PI*t)
	for i in range(5):
		var a = TAU*(i/5.0+t*0.75)
		var v = Vector3(cos(a),0.38*sin(a*2),sin(a))
		chip(at+v*(0.94-0.66*t),Vector3.ONE*(0.075+0.10*t),hot if i%2 else tint,a)
	if pattern=="lob":
		chip(at,Vector3.ONE*0.35,tint,t*PI)
	batch.visible_instance_count = count

func _process(delta):
	age += delta
	if age>=duration:
		set_process(false)
		queue_free()
		return
	draw_frame(age/duration)

func put_piece(p,basis,color):
	if count>=batch.instance_count:
		return
	batch.set_instance_transform(count,Transform3D(basis,p))
	batch.set_instance_color(count,color)
	count += 1

func chip(p,dims,color,spin=0.0):
	put_piece(p,Basis(Vector3.FORWARD,spin)*Basis(Vector3.UP,spin*0.6)*Basis.from_scale(dims),color)

func line(a,b,w,color):
	var v = b-a
	if v.length_squared()<0.00001 or w<=0.0001:
		return
	put_piece((a+b)*0.5,Basis(Quaternion(Vector3.UP,v.normalized()))*Basis.from_scale(Vector3(w,v.length()+w*0.4,w)),color)

func radial(a):
	return Vector3(cos(a),0,sin(a))

func arc(center,r,start,sweep,tilt,w,color,n):
	var prior = center+radial(start).rotated(Vector3.RIGHT,tilt)*r
	for i in range(1,n+1):
		var next = center+radial(start+sweep*i/n).rotated(Vector3.RIGHT,tilt)*r
		line(prior,next,w,color)
		prior = next

func footprint(t):
	var color = Color("#ff845e") if hostile else tint
	var w = 0.065*fade
	var center = Vector3.UP*0.13
	if path=="ring" or path=="slam" or path=="cross" or path=="lob":
		if path=="cross":
			for axis in [Vector3.RIGHT,Vector3.FORWARD]:
				line(center-axis*zone_radius,center+axis*zone_radius,w*1.8,color)
		else:
			arc(center,zone_radius,0,TAU,0,w,color,20)
			if path=="ring":
				arc(center,zone_inner,0,TAU,0,w,tint,15)
	elif path=="rush":
		line(center+source,center,w*2,tint)
	elif path=="cast":
		arc(center,zone_radius*(1.0-pow(1.0-t,4)),0,TAU,0,w,tint,24)

# A cast has a recognisable silhouette even when it catches no targets.
func cast_frame(t,r,w):
	var rise = sin(PI*t)
	var radius = r*(0.65+0.75*rise)
	match kind:
		"fire","dragon","ghost":
			for i in range(3):
				var start = i*TAU/3+t*5
				var prev = radial(start)*radius+Vector3.UP*0.12
				for j in range(1,11):
					var u = j/10.0
					var p = radial(start+u*2.3)*radius*(1.0-u*0.45)+Vector3.UP*(0.12+u*2.1*rise)
					line(prev,p,w*(1.2-u*0.7),hot if j>7 else tint)
					prev = p
		"rock","ground","steel","ice":
			for i in range(9):
				var v = radial(TAU*i/9)
				var foot = v*radius+Vector3.UP*0.12
				var peak = foot+v*rise*0.32+Vector3.UP*(0.2+rise*(0.75+i%3*0.27))
				line(foot,peak,w*2.2,tint)
				chip(peak,Vector3.ONE*w*1.65,hot,PI/4)
		"electric","fighting","dark":
			for i in range(7):
				var v = radial(i*TAU/7+t*0.6)
				var edge = v*(radius+0.35)+Vector3.UP*0.2
				var elbow = edge+v.rotated(Vector3.UP,1.25)*0.46+Vector3.UP*rise
				line(edge,elbow,w,tint)
				line(elbow,edge+Vector3.UP*(0.24+rise*1.9),w*0.64,hot)
		"water","flying","psychic":
			for i in range(3):
				arc(Vector3.UP*(0.22+i*0.52*rise),radius*(1.0-i*0.17),t*6+i*2,4.5,0.24*sin(i*2+t*4),w,hot if i==1 else tint,12)
		_:
			for i in range(9):
				var a = i*TAU/9+t*3
				var p = radial(a)*radius+Vector3.UP*(0.15+rise*(0.7+0.32*(i%3)))
				chip(p,Vector3(w*1.6,w*3,w),tint,a)
				line(p,p-radial(a-1.3)*0.34,w*0.52,hot)

func flourish(t,r,w):
	var lift = sin(t*PI)
	if path in ["dash","perfect"]:
		var side = Vector3.UP.cross(source).normalized()
		for i in [-1,0,1]:
			var trail = side*i*0.31+Vector3.UP*(0.24+0.19*abs(i))
			line(trail+source*pow(1.0-t,2),trail+source*0.04,w,hot if i==0 else tint)
		if path=="perfect":
			arc(point,0.45+r,PI*t,TAU,0.15,w,Color("#fff1aa"),18)
			arc(point,0.32+r,PI*t,TAU,1.2,w*0.55,hot,18)
	elif path=="knockout":
		for i in range(9):
			var p = radial(i*2.4)*r*1.45+Vector3.UP*(0.24+lift*(0.6+0.4*(i%3)))
			chip(p,Vector3.ONE*w*1.75,tint if i%2 else hot,t*6+i)
		arc(Vector3.UP*0.15,r,0,TAU,0,w,tint,14)
	elif path=="switch":
		for i in range(2):
			arc(Vector3.UP*(0.16+1.3*t),0.82-0.42*t,i*PI+5*t,2.5,0.2,w,hot if i else tint,12)

func draw_frame(t):
	count = 0
	if path=="sweep":
		sweep_frame(t)
		batch.visible_instance_count = count
		return
	fade = 1.0-smoothstep(0.35,1.0,t)
	var ease = 1.0-pow(1.0-t,3)
	var r = reach*(0.2+0.84*ease)
	var w = reach*0.105*fade
	point = Vector3.UP*(0.61+0.15*sin(t*PI))
	footprint(t)
	if path=="ring":
		point = radial(t*2.0)*(zone_inner+zone_radius)*0.5+Vector3.UP*0.49
	if path=="cast":
		cast_frame(t,r,w)
		batch.visible_instance_count = count
		return
	if path in ["dash","perfect","switch","knockout"]:
		flourish(t,r,w)
		batch.visible_instance_count = count
		return
	if detail and path in ["cut","return","finish"]:
		var sign_dir = -1 if path=="return" else 1
		var yaw = atan2(source.z,source.x)
		var sweep = sign_dir*2.35*(1.0-t)
		arc(point,r*1.35,yaw+sign_dir*t*3.4,sweep,sign_dir*0.62,w*1.35,hot,9)
		if path=="finish":
			arc(point,r*1.48,yaw-t*3.4,-sweep,-0.72,w,Color("#ffce53"),9)
			for i in range(5):
				var v = radial(i*TAU/5)
				line(point+v*r,point+v*r*(1.8-t*0.6),w*0.85,hot)
	if source.length_squared()>0.08 and path!="lob" and path!="cross":
		var start = source+Vector3.UP*0.85
		if kind=="electric":
			var prior = start
			for j in range(1,7):
				var next = start.lerp(point,j/6.0)
				if j<6:
					next += Vector3.UP*(0.27 if j%2 else -0.17)*fade
				line(prior,next,w,hot if j%2 else tint)
				prior = next
		elif detail and path=="surge":
			var axis = (point-start).normalized()
			var side = axis.cross(Vector3.UP).normalized()
			for i in range(2):
				var prior = start
				for j in range(1,9):
					var u = j/8.0
					var a = u*TAU+t*8+i*PI
					var next = start.lerp(point,u)+(side*cos(a)+Vector3.UP*sin(a))*sin(u*PI)*fade*0.35
					line(prior,next,w*0.58,hot if i else tint)
					prior = next
		elif detail:
			line(start.lerp(point,ease),point,w*0.7,tint)
	if not detail:
		chip(point,Vector3.ONE*0.32*fade,tint,t*PI)
		arc(point,r,0,TAU,0.49,w,tint,9)
		batch.visible_instance_count = count
		return
	match kind:
		"fire":
			for j in range(7):
				var base = point+radial(j*2.4)*r*0.62
				var tip = base+Vector3.UP*(0.33+1.13*t)*(1.0+j%3*0.28)*reach
				tip.x += sin(j+t*5)*0.21
				line(base.lerp(tip,t),tip,w*1.9,tint if j%2 else Color("#ffbd3d"))
				chip(tip+Vector3.UP*0.17,Vector3.ONE*w,hot,t*7)
		"water":
			arc(point,r,0,TAU,0.32,w,tint,16)
			arc(point,r*0.72,0,TAU,-0.32,w*0.7,hot,14)
			for j in range(7):
				chip(point+radial(j*2.4)*r+Vector3.UP*sin(t*PI)*0.67,Vector3(w,2*w,w),tint,j)
		"electric":
			for j in range(5):
				var mid = point+radial(j*1.257)*r*0.52+Vector3.UP*0.27
				line(point,mid,w,tint)
				line(mid,point+radial(j*1.257+0.42)*r,w*0.78,hot)
		"grass":
			for j in range(7):
				var a = j*TAU/7+t*4
				var p = point+radial(a)*r+Vector3.UP*(t*0.93+0.26*sin(a*2))
				chip(p,Vector3(w*1.5,w*3.4,w*0.55),tint if j%2 else deep,a)
				line(p,p-radial(a-1.57)*w*2,w*0.45,hot)
		"ice":
			for j in range(6):
				var a = TAU*j/6
				var base = radial(a)*r*0.8+Vector3.UP*0.11
				var tip = base+radial(a)*r*0.38+Vector3.UP*(0.28+ease*(0.6+j%2*0.49))*fade
				line(base,tip,w*2.1,tint)
				line(base.lerp(tip,0.67),tip+Vector3.UP*w,w,hot)
		"fighting":
			for j in range(7):
				var v = radial(j*TAU/7).rotated(Vector3.RIGHT,1.0)
				line(point+v*r*0.4,point+v*r*1.21,w*1.53,tint if j%2 else hot)
			chip(point,Vector3.ONE*0.36*fade,hot,t*3)
		"poison":
			for j in range(6):
				var p = point+radial(j*2.4)*r*0.81+Vector3.UP*(t*(0.61+j%3*0.4))
				arc(p,(0.11+j%3*0.04)*fade,0,TAU,1.19,w*0.57,tint,7)
				chip(p+Vector3.UP*w,Vector3.ONE*w*0.63,hot)
		"ground":
			for j in range(6):
				var dir = radial(j*TAU/6)
				line(Vector3.UP*0.11,dir*r+Vector3.UP*0.11,w,deep)
				chip(dir*r+Vector3.UP*(0.15+0.36*sin(PI*t)),Vector3(w*2,w*3,w*2),tint,j*2)
		"flying":
			for j in range(3):
				arc(point+Vector3.UP*(j*0.37-0.29),r*(0.63+j*0.25),t*7+j*2,4.6,0.25,w*0.68,hot if j==1 else tint,12)
		"psychic":
			for j in range(3):
				arc(point,r*(1-j*0.22),t*PI,TAU,j+0.45+t*2,w*0.59,hot if j==2 else tint,15)
		"bug":
			for j in range(5):
				var a = j*TAU/5+t*5
				var p = point+radial(a)*r+Vector3.UP*0.32*sin(a*2)
				chip(p,Vector3.ONE*w*1.43,deep)
				for side in [-1,1]:
					line(p,p+Vector3(side*w*1.9,w*sin(t*29),w),w,tint)
		"rock":
			for j in range(6):
				var p = radial(j*TAU/6)*r+Vector3.UP*(0.2+sin(t*PI)*(0.65+j%2*0.41))
				chip(p,Vector3.ONE*w*(2+j%3),tint if j%2 else deep,j+t*4)
		"ghost":
			for j in range(3):
				for k in range(5):
					var a = j*TAU/3+t*4-k*0.2
					var p = point+radial(a)*r*0.78+Vector3.UP*(t*1.19-k*0.07)
					chip(p,Vector3.ONE*w*(2.4-0.43*k),hot if k==0 else tint,a)
		"dragon":
			for j in range(2):
				var prior = point
				for k in range(10):
					var next = point+radial(j*PI+t*6+k*0.49)*r*(1-k*0.06)+Vector3.UP*(k*0.13-0.37)
					line(prior,next,w,tint if j==0 else Color("#74f5ff"))
					prior = next
		"dark":
			for j in range(2):
				arc(point,r,t*4+j*PI,2.34,0.85,w*2,Color("#432c60"),12)
				arc(point,r*1.11,t*4+j*PI,2.34,0.85,w*0.5,tint,12)
		"steel":
			for j in [-1,1]:
				var v = Vector3(1,j*0.68,0)*r
				line(point-v,point+v,w*1.21,deep)
				line(point-v+Vector3.UP*w,point+v+Vector3.UP*w,w*0.7,hot)
		"fairy":
			for j in range(5):
				var p = point+radial(j*2.4)*r+Vector3.UP*t*1.19
				for v in [Vector3.RIGHT,Vector3.UP]:
					line(p-v*w*2.1,p+v*w*2.1,w*0.73,hot if j%2 else tint)
				chip(p,Vector3.ONE*w*1.5,tint,PI*0.25)
		_:
			arc(point,r,0,TAU,0.84,w,hot,16)
			for j in range(4):
				var v = radial(j*PI/2+0.75).rotated(Vector3.RIGHT,1.2)
				line(point+v*r*0.5,point+v*r*1.29,w,tint)
	batch.visible_instance_count = count
