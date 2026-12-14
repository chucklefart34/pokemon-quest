extends Node3D

# Recruits that roam the base camp. The newest RECENT recruits always come out
# to play, plus up to PICKS favourites chosen on the Recruits page. Anything not
# yet seen on the Recruits screen wears a bobbing block "!" over its head.

const Coast = preload("res://coast.gd")
const RECENT = 20
const PICKS = 10
const NEAR = 2.6

var game
var walkers = {}   # uid -> entry
var list: Array = []   # entries in the shape animate_toys expects
var avoid: Array = []

static func roster(captures: Array, party: Dictionary) -> Array:
	var pool = []
	for record in captures:
		if not party.has(int(record.get("uid",0))):
			pool.append(record)
	pool.sort_custom(func(a,b): return int(a.uid) > int(b.uid))
	var chosen = pool.slice(0,RECENT)
	var picks = 0
	for record in pool.slice(RECENT):
		if picks >= PICKS:
			break
		if record.get("camp",false):
			chosen.append(record)
			picks += 1
	return chosen

static func pick_count(captures: Array) -> int:
	var total = 0
	for record in captures:
		if record.get("camp",false):
			total += 1
	return total

func setup(host):
	game = host
	for spot in [Coast.POT,Coast.STONE,Coast.GATE]:
		avoid.append([Vector2(spot.x,spot.z),2.8])
	for spot in game.plots.PLOTS:
		avoid.append([Vector2(spot.x,spot.z),1.9])
	for spot in [Vector3(-5.2,0,4.6),Vector3(5.2,0,4.6),Vector3(2.9,0,-1.2)]:
		avoid.append([Vector2(spot.x,spot.z),1.6])

func open_spot() -> Vector3:
	var area = Coast.BOUNDS.grow(-1.0)
	var spot = Vector3.ZERO
	for attempt in range(24):
		spot = Vector3(randf_range(area.position.x,area.end.x),0,randf_range(area.position.y,area.end.y))
		var clear = true
		for zone in avoid:
			if Vector2(spot.x,spot.z).distance_to(zone[0]) < zone[1]:
				clear = false
				break
		if clear:
			return spot
	return spot

func sync():
	if game == null:
		return
	var party = {}
	for member in game.team:
		party[int(member.get("uid",-1))] = true
	var wanted = {}
	for record in roster(game.captures,party):
		wanted[int(record.uid)] = record
	for uid in walkers.keys():
		var entry = walkers[uid]
		var record = wanted.get(uid)
		if record == null or int(record.id) != entry.id or bool(record.shiny) != entry.shiny:
			entry.node.queue_free()
			walkers.erase(uid)
	for uid in wanted:
		if not walkers.has(uid):
			spawn(wanted[uid])
	list = walkers.values()
	refresh_marks()

func spawn(record: Dictionary):
	var node = game.field_model(int(record.id),open_spot(),bool(record.shiny),self)
	node.rotation.y = randf()*TAU
	var ring = node.get_node_or_null("TypeRing")
	if ring:
		ring.scale = Vector3.ONE*0.8
	var entry = {"node":node,"id":int(record.id),"uid":int(record.uid),"shiny":bool(record.shiny),"record":record,
		"target":open_spot(),"rest":randf_range(0.0,3.0),"speed":randf_range(1.4,2.3)}
	var top = height(node)
	entry.alert = alert(node,top)
	var tag = Label3D.new()
	tag.font = game.ui.title_font
	tag.font_size = 44
	tag.outline_size = 12
	tag.outline_modulate = Color("#062a32")
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.position.y = top+0.4
	tag.visible = false
	node.add_child(tag)
	entry.tag = tag
	walkers[entry.uid] = entry

func height(node: Node3D) -> float:
	var top = 1.2
	var inverse = node.global_transform.affine_inverse()
	for part in node.find_children("*","MeshInstance3D",true,false):
		if part.has_meta("type_ring"):
			continue
		var box: AABB = part.get_aabb()
		for i in range(8):
			top = maxf(top,(inverse*part.global_transform*box.get_endpoint(i)).y)
	return top

# A chunky gold "!" in the block font, bobbing over the toy's head.
func alert(node: Node3D, top: float) -> Node3D:
	var mark = Label3D.new()
	mark.name = "CampAlert"
	mark.set_meta("camp_alert",true)
	mark.font = game.ui.title_font
	mark.text = "!"
	mark.font_size = 120
	mark.pixel_size = 0.0075
	mark.outline_size = 26
	mark.outline_modulate = Color("#062a32")
	mark.modulate = Color("#ffda70")
	mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mark.no_depth_test = true
	mark.render_priority = 2
	mark.outline_render_priority = 1
	node.add_child(mark)
	mark.position.y = top+0.7
	var bob = mark.create_tween().set_loops()
	bob.tween_property(mark,"position:y",top+0.95,0.5).set_trans(Tween.TRANS_SINE)
	bob.tween_property(mark,"position:y",top+0.7,0.5).set_trans(Tween.TRANS_SINE)
	return mark

func refresh_marks():
	for entry in walkers.values():
		var fresh = not entry.record.get("seen",true)
		entry.fresh = fresh
		entry.alert.visible = fresh
		var name = str(game.dex.get_species(entry.id).get("name","Visitor"))
		entry.tag.text = ("★ " if entry.shiny else "")+name+("  NEW!" if fresh else "")
		entry.tag.modulate = Color("#ffda70") if fresh else Color("#f2fff8")

func unseen() -> int:
	var total = 0
	for entry in walkers.values():
		if not entry.record.get("seen",true):
			total += 1
	return total

func tick(delta: float, leader: Node3D):
	var nodes = walkers.values()
	for i in range(nodes.size()):
		var entry = nodes[i]
		var n: Node3D = entry.node
		var to_leader = Vector2(n.position.x-leader.position.x,n.position.z-leader.position.z)
		entry.tag.visible = to_leader.length() < NEAR
		entry.alert.visible = entry.get("fresh",false) and not entry.tag.visible
		var push = Vector3.ZERO
		if to_leader.length() < 1.4 and to_leader.length() > 0.01:
			push += Vector3(to_leader.x,0,to_leader.y).normalized()*(1.4-to_leader.length())*3.0
		for k in range(i+1,nodes.size()):
			var other: Node3D = nodes[k].node
			var gap = Vector3(n.position.x-other.position.x,0,n.position.z-other.position.z)
			if gap.length() < 1.2 and gap.length() > 0.01:
				var shove = gap.normalized()*(1.2-gap.length())*0.5
				n.position += shove
				other.position -= shove
		if entry.rest > 0.0:
			entry.rest -= delta
			n.position += push*delta
		else:
			var way: Vector3 = entry.target-n.position
			way.y = 0
			if way.length() < 0.25:
				entry.rest = randf_range(1.2,4.5)
				entry.target = open_spot()
			else:
				var step = way.normalized()
				n.position += (step*entry.speed+push)*delta
				var facing = atan2(-step.x,-step.z)
				n.rotation.y = lerp_angle(n.rotation.y,facing,minf(1.0,delta*8.0))
		n.position.x = clampf(n.position.x,Coast.BOUNDS.position.x,Coast.BOUNDS.end.x)
		n.position.z = clampf(n.position.z,Coast.BOUNDS.position.y,Coast.BOUNDS.end.y)
