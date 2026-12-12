extends RefCounted

# Preserve the exact box envelope so face planes and joint anchors stay put.
var cache = {}
var core = Vector3.ZERO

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
			part.material_override.roughness = 0.68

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
