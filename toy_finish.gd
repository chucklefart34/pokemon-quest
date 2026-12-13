extends RefCounted

# Preserve the exact box envelope so face planes and joint anchors stay put.
var cache = {}
var core = Vector3.ZERO

# Resolve square eyes against the finished face, after masks and brows are added.
# Models face -Z. Side eyes (notably Cramorant) already use their own plane.
func polish(game, root: Node3D):
	var parts = root.get_children()
	var solids = []
	var dots = []
	var floor_y = INF
	for part in parts:
		if not part is MeshInstance3D or not part.mesh is BoxMesh:
			continue
		if part.has_meta("dot_eye"):
			dots.append(part)
			continue
		var bounds = part.get_aabb()
		var envelope = part.transform * bounds
		floor_y = minf(floor_y,envelope.position.y)
		solids.append([part,part.transform.affine_inverse(),bounds,envelope])
		# A matte finish keeps the broad faces from washing out under the camp sun.
		if part.material_override is StandardMaterial3D:
			part.material_override.roughness = 0.79
			part.material_override.metallic_specular = 0.29
	for eye in dots:
		if absf(eye.basis.y.normalized().z)<0.98:
			continue
		var center: Vector3 = eye.position
		var face_z = INF
		var support = null
		for entry in solids:
			var span: AABB = entry[3]
			if center.x<span.position.x or center.x>span.end.x or center.y<span.position.y or center.y>span.end.y:
				continue
			var inv: Transform3D = entry[1]
			var hit = entry[2].intersects_segment(inv*(center+Vector3.FORWARD*5),inv*(center+Vector3.BACK*0.09))
			if hit == null:
				continue
			var front = (entry[0].transform*hit).z
			# Avoid projecting eyes onto a protruding bill, held item or another head.
			if front < center.z-0.135 or front>=face_z:
				continue
			face_z = front
			support = entry[0]
		if support == null:
			continue
		var size = eye.scale.x
		var mat = support.material_override
		var dark_face = mat is StandardMaterial3D and mat.albedo_color.get_luminance()<0.32
		var gap = 0.021 if dark_face else 0.013
		eye.position.z = minf(center.z,face_z-gap)
		if dark_face:
			var rim = game.cube(root,Vector3(center.x,center.y,eye.position.z+0.012),Vector3(size*1.35,size*1.35,0.013),Color("#f4e8ca"))
			rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Restore clearance on low spikes, wings and tails without grounding flyers.
	if floor_y < -0.025:
		for part in root.get_children():
			if part is MeshInstance3D:
				part.position.y -= floor_y

func apply(root: Node3D):
	for part in root.get_children():
		if part.has_meta("dot_eye") or not part is MeshInstance3D or not part.mesh is BoxMesh:
			continue
		var dims: Vector3 = part.mesh.size * part.scale.abs()
		var short = minf(dims.x,minf(dims.y,dims.z))
		if short < 0.12 or maxf(dims.x,maxf(dims.y,dims.z)) < 0.24:
			continue
		if not cache.has(dims):
			cache[dims] = bevel(dims,minf(short*0.19,0.095))
		part.mesh = cache[dims]
		part.scale = Vector3.ONE
		if part.material_override is StandardMaterial3D:
			part.material_override.roughness = 0.76

func triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3):
	var normal = (b-a).cross(c-a).normalized()
	var flip = normal.dot(a) > 0.0
	for point in [a,c if flip else b,b if flip else c]:
		# Smooth only the rim. Every vertex of a broad face has the same normal.
		var vertex: Vector3 = point
		st.set_normal((vertex-vertex.clamp(-core,core)).normalized())
		st.add_vertex(vertex)

func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3):
	triangle(st,a,b,c)
	triangle(st,a,c,d)

func bevel(dims: Vector3, cut: float) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var outer = dims*0.5
	var inner = outer-Vector3.ONE*cut
	core = inner
	var axes = [Vector3.RIGHT,Vector3.UP,Vector3.BACK]
	for i in range(3):
		var x: Vector3 = axes[i]
		var y: Vector3 = axes[(i+1)%3]
		var z: Vector3 = axes[(i+2)%3]
		var span = x*inner
		for sign_y in [-1,1]:
			var center = x*outer*sign_y
			var u = y*inner
			var v = z*inner
			quad(st,center-u-v,center+u-v,center+u+v,center-u+v)
			for sign_z in [-1,1]:
				var start = y*outer*sign_y+z*inner*sign_z
				var finish = y*inner*sign_y+z*outer*sign_z
				quad(st,start-span,start+span,finish+span,finish-span)
	for sx in [-1,1]:
		for sy in [-1,1]:
			for sz in [-1,1]:
				var point = inner*Vector3(sx,sy,sz)
				triangle(st,point+Vector3.RIGHT*sx*cut,point+Vector3.UP*sy*cut,point+Vector3.BACK*sz*cut)
	return st.commit()
