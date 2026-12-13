extends MeshInstance3D

# Glowing floor ring in a Pokémon's type colour. Dual types split the ring
# into a front and back half, like a two-tone toy base.
const COLORS = {
	"normal":"#c6c59a","fire":"#ff8a3a","water":"#5aa0ff","electric":"#ffd92e",
	"grass":"#6fd654","ice":"#8ff0ee","fighting":"#e0453c","poison":"#c45fd0",
	"ground":"#eac36a","flying":"#a9a0ff","psychic":"#ff6c9c","bug":"#b4d32a",
	"rock":"#c9b052","ghost":"#8f6fd0","dragon":"#7b5cff","dark":"#8c6f5e",
	"steel":"#b9c8dc","fairy":"#ff9ad5"
}
const STEPS = 56

static func colour(kind) -> Color:
	return Color(COLORS.get(str(kind).to_lower(),COLORS.normal))

static func attach(model: Node3D, types: Array) -> MeshInstance3D:
	var ring = new()
	ring.name = "TypeRing"
	ring.set_meta("type_ring",true)
	var tints = []
	for kind in types:
		tints.append(colour(kind))
	if tints.is_empty():
		tints.append(colour("normal"))
	ring.build(tints,footprint(model))
	model.add_child(ring)
	ring.position.y = 0.035
	return ring

# Half the widest horizontal extent of the toy, so big and small models both get a snug ring.
static func footprint(model: Node3D) -> float:
	var reach = 0.0
	var inverse = model.global_transform.affine_inverse()
	for part in model.find_children("*","MeshInstance3D",true,false):
		var box: AABB = part.get_aabb()
		var local = inverse*part.global_transform
		for i in range(8):
			var corner = local*box.get_endpoint(i)
			if corner.y < 2.5:
				reach = maxf(reach,Vector2(corner.x,corner.z).length())
	return clampf(reach*0.82+0.12,0.62,1.7)

func build(tints: Array, radius: float):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bands = [
		[0.0,radius*0.8,0.18,0.26],      # soft fill under the toy
		[radius*0.8,radius,1.0,1.0],      # bright band
		[radius,radius*1.18,0.55,0.0]     # glow fading outward
	]
	for i in range(STEPS):
		var a0 = TAU*i/STEPS
		var a1 = TAU*(i+1)/STEPS
		var tint: Color = tints[0] if tints.size() == 1 or cos((a0+a1)*0.5) >= 0.0 else tints[1]
		for band in bands:
			var inner = Color(tint.lightened(0.15),band[2])
			var outer = Color(tint.lightened(0.15),band[3])
			if band[2] == 1.0:
				inner = Color(tint.lightened(0.25),1.0)
				outer = Color(tint,1.0)
			var p = [Vector3(cos(a0)*band[0],0,sin(a0)*band[0]),Vector3(cos(a1)*band[0],0,sin(a1)*band[0]),
				Vector3(cos(a1)*band[1],0,sin(a1)*band[1]),Vector3(cos(a0)*band[1],0,sin(a0)*band[1])]
			for k in [0,2,1,0,3,2]:
				st.set_color(inner if k < 2 else outer)
				st.add_vertex(p[k])
	mesh = st.commit()
	var paint = StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.no_depth_test = false
	paint.render_priority = -1
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
