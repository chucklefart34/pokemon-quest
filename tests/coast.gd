extends SceneTree

var failed = false

func _initialize():
	call_deferred("check_coast")

func check_result(ok: bool, detail: String):
	if not ok:
		failed = true
		push_error(detail)

func check_camp_walkers():
	var life = preload("res://camp_life.gd")
	var pool: Array = []
	for i in range(40):
		pool.append({"uid":i+1,"id":1+i,"shiny":false})
	for uid in [2,5,9,13,17,19,21,30]:
		pool[uid-1].camp = true
	var walkers = life.roster(pool,{40:true})
	var uids = walkers.map(func(r): return int(r.uid))
	check_result(uids.slice(0,20) == range(39,19,-1),"Twenty newest recruits roam camp, party excluded")
	check_result(uids.slice(20) == [19,17,13,9,5,2],"Favourites outside the newest twenty also roam")
	for i in range(12):
		pool[i].camp = true
	check_result(life.roster(pool,{}).size() == 30 and life.pick_count(pool) == 17,"At most ten favourites join the twenty newest")

func check_landscape():
	var kit = preload("res://toy_ground.gd").new()
	kit.nest(Vector3.ZERO,1.5,0.3)
	var shade = kit.contact_map(Rect2(-2,-2,4,4),1.0,5,5)
	check_result(shade[12]>shade[13] and shade[13]>shade[14] and shade[14]==0,"Contact shading falls off locally")
	kit.put("stone",Vector3.ZERO,Vector3(2,1,0.5),Color.WHITE,PI/2)
	var axes = kit.groups["stone/solid"].t[0].basis
	check_result(is_equal_approx(axes.x.length(),2.0) and is_equal_approx(axes.z.length(),0.5),"Local prop scale after rotation")
	kit.free()
	for kind in range(4):
		var zone = preload("res://rumble_stage.gd").new()
		zone.build(kind,26.0)
		check_result(zone.pockets.size()>0 and zone.groups.is_empty(),"Baked and batched biome %d" % kind)
		for z in range(-60,9):
			check_result(is_zero_approx(zone.height_at(0,z)),"Walkable route between rooms")
		zone.free()

func check_journeys():
	var title = preload("res://title.tscn").instantiate()
	root.add_child(title)
	title.slot = 3
	title.setup()
	title.set_tier(2)
	title.cycle(-1)
	check_result(title.config.mode==4 and title.config.tier==2,"Wrap challenge selection")
	title.choose_slot()
	title.free()
	var rules = preload("res://journey.gd")
	check_result(rules.path(1)=="user://coast_progress.json" and rules.path(2)!=rules.path(3) and rules.path(1)!=rules.path(2),"Independent slots and legacy save")
	var test_path = "user://journey-%d.json" % Time.get_ticks_usec()
	var run = preload("res://main.gd").new()
	run.save_path = test_path
	root.add_child(run)
	check_result(run.rules.tier==0 and run.rules.hp_scale()==1.0 and run.rules.damage_scale()==1.0,"Original Easy tuning")
	run.rules.mode = rules.SHINY
	check_result(not run.rules.eligible(4,false,run) and run.rules.eligible(4,true,run) and run.shiny_denominator(false)==1000 and run.shiny_denominator(true)==500,"Shiny only keeps rates")
	run.rules.mode = rules.SPECIES
	check_result(not run.rules.eligible(1,true,run) and run.rules.eligible(25,false,run),"Species Clause checks history")
	run.rules.mode = rules.LITTLE
	check_result(run.rules.eligible(1,false,run) and not run.rules.eligible(2,false,run),"Little Cup stages")
	run.rules.tier = 1
	run.rules.mode = rules.NUZLOCKE
	run.open_station(6)
	run.ui.choose_slot(0)
	var lead = run.team[0]
	lead.hp = 0.3*lead.max_hp
	run.heal_fruit(1)
	check_result(is_equal_approx(lead.hp,0.3*lead.max_hp) and run.pantry[1]==3,"Reject mismatched fruit")
	run.heal_fruit(4)
	check_result(is_equal_approx(lead.hp,0.5*lead.max_hp) and run.pantry[4]==2,"Consume one grass fruit")
	var kept = lead.hp
	run.award_xp()
	check_result(is_equal_approx(lead.hp,kept),"Level changes do not heal")
	run.toggle_collection()
	run.rules.tier = 2
	run.start_wave()
	check_result(is_equal_approx(lead.hp,kept),"Start preserves HP")
	for foe in run.enemies:
		foe.shiny = true
		foe.hp = 0.0
	run.cleanup()
	check_result(run.captures.size()==4 and not run.rules.available(9) and run.rules.available(10),"One recruit per ten stages")
	run.retire(lead)
	run.free()
	var again = preload("res://main.gd").new()
	again.save_path = test_path
	root.add_child(again)
	check_result(again.rules.tier==2 and again.rules.mode==rules.NUZLOCKE and not again.can_cook(),"Persist challenge and kitchen lock")
	again.start_wave()
	check_result(again.controlled==1 and again.team[0].hp==0 and again.team[0].retired and not again.team[0].node.visible,"Permadeath survives reload")
	again.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))

func check_coast():
	check_journeys()
	check_landscape()
	check_camp_walkers()
	var training = preload("res://training.gd")
	var reserve = {"level":4,"xp":25,"stone":2}
	check_result(training.minimum_level(0) == 1 and training.minimum_level(225) == 71,"Training endpoints")
	check_result(training.catch_up(reserve,30) and reserve.level == 30 and reserve.xp == 25 and reserve.stone == 2,"Bench catch-up preserves progress")
	check_result(not training.catch_up(reserve,12) and reserve.level == 30,"No level loss on replay")
	var veteran = {"level":99,"xp":2960}
	check_result(training.grant(veteran,150) == 1 and veteran.level == 100 and veteran.xp == 0,"Max level cap")
	var first_region = {"level":1,"xp":0}
	for stage_number in range(1,26):
		training.grant(first_region,40+25*stage_number)
	check_result(first_region.level==25,"First region reaches final evolution")
	var logbook = preload("res://expedition_book.gd").new()
	logbook.restore({"version":7,"wave":7,"selected_wave":6,"best_times":{"5":20}})
	check_result(logbook.cleared==27 and logbook.selected==26 and logbook.best.has("25"),"Preserve completed regions and records")
	logbook.restore({"version":8,"wave":7})
	check_result(logbook.selected == 8,"Legacy save unlocks next dungeon")
	logbook.select(-5)
	logbook.elapsed = 24.5
	check_result(logbook.finish(3) and logbook.cleared == 7 and logbook.selected == 3,"Replay retains progress")
	logbook.elapsed = 31.0
	check_result(not logbook.finish(3) and logbook.best["3"] == 24.5 and logbook.clears["3"] == 2,"Best time survives slower run")
	logbook.select(999)
	check_result(logbook.selected == 8,"Cannot skip forward")
	var progress = preload("res://expedition_book.gd").new()
	check_result(not progress.finish(progress.RAID) and progress.fruits == 0,"No early raid rewards")
	for stage_id in range(1,226):
		var expected_gen = 1+floori((stage_id-1)/25.0)
		check_result(progress.unlocked_generation() == expected_gen and progress.selected == stage_id,"Sequential generation access")
		check_result(not progress.legendary_boss(stage_id,0.0),"No campaign legendary bosses")
		progress.finish(stage_id)
		check_result(progress.seals()==floori(stage_id/25.0),"Regional seals follow campaign wins")
		check_result((progress.milestone(stage_id)!="")==((stage_id%25) in [0,12]),"Letter at midpoint and victory")
	check_result(progress.selected == 226 and progress.fruits == 0,"Raid unlock after all nine generations")
	check_result(progress.legendary_boss(226,0.09999) and not progress.legendary_boss(226,0.10),"Raid roll cutoff")
	progress.finish(226)
	progress.finish(226)
	check_result(progress.fruits == 2 and progress.selected == 226 and progress.cleared == 225,"Repeatable raid")
	for layout in range(4):
		logbook.formation = layout
		for boss_room in [false,true]:
			for count in range(4,13):
				var points = []
				for k in range(count):
					var spawn = logbook.spawn_point(k,count,boss_room)
					check_result(absf(spawn.x) <= 9 and absf(spawn.z) <= 7 and spawn.z <= 1.1,"Inside enemy zone")
					for prior in points:
						check_result(spawn.distance_to(prior) > 1.5,"Spawn spacing")
					points.append(spawn)
	var zone = preload("res://attack_zone.gd").new()
	root.add_child(zone)
	var end = zone.arm(Vector3.ZERO,Vector3(4,0,0),"rush")
	check_result(end.is_equal_approx(Vector3(6,0,0)), "Rush endpoint")
	check_result(zone.contains_point(Vector3(3,0,1)), "Inside rush")
	check_result(not zone.contains_point(Vector3(3,0,1.2)), "Outside rush")
	zone.free()
	zone = preload("res://attack_zone.gd").new()
	root.add_child(zone)
	zone.arm(Vector3.ZERO,Vector3(4,0,0),"lob")
	check_result(zone.contains_point(Vector3(4,0,0)), "Lob target")
	check_result(not zone.contains_point(Vector3.ZERO), "Lob origin")
	zone.free()
	zone = preload("res://attack_zone.gd").new()
	root.add_child(zone)
	zone.arm(Vector3.ZERO,Vector3.RIGHT,"ring")
	check_result(not zone.contains_point(Vector3(2,0,0)), "Safe inside ring")
	check_result(zone.contains_point(Vector3(0,0,4)), "Inside ring band")
	check_result(not zone.contains_point(Vector3(7,0,0)), "Outside ring")
	zone.free()
	zone = preload("res://attack_zone.gd").new()
	root.add_child(zone)
	zone.arm(Vector3.ZERO,Vector3(2,0,1),"cross")
	check_result(zone.contains_point(Vector3(2,0,5)), "Vertical cross arm")
	check_result(zone.contains_point(Vector3(-2,0,1)), "Horizontal cross arm")
	check_result(not zone.contains_point(Vector3(4,0,3)), "Safe diagonal")
	zone.free()
	var game = preload("res://main.gd").new()
	game.save_path = "user://coast-test-%d.json" % Time.get_ticks_usec()
	root.add_child(game)
	if game.sandbox_mode:
		push_error("Generate dex.json before testing")
		quit(1)
		return
	check_result(game.model_catalog.size() == 1025,"All custom models registered")
	check_result(game.sculpt_catalog.catalog.size()==252,"All requested revised models")
	for revised_id in range(494,650):
		check_result(game.sculpt_catalog.catalog.has(revised_id),"Unova sculpt %d" % revised_id)
	var party_node = game.team[0].node
	for johto_id in range(152,252):
		check_result(game.model_catalog.has(johto_id),"Johto model %d registered" % johto_id)
	game.gallery.open(game.model_catalog.keys(),1,false,game.make_model,game.dex)
	for i in range(game.gallery.catalog.size()):
		var number = game.gallery.catalog[i]
		for alternate in [false,true]:
			game.gallery.current = i
			game.gallery.rare = alternate
			game.gallery.rebuild()
			var preview = game.gallery.display
			var field = game.make_model(number,Vector3.ZERO,alternate)
			check_result(field.get_meta("model_source","")!="Placeholder","Dedicated regional geometry %d" % number)
			if field.get_meta("model_source","") == "Built-in":
				if game.sculpt_catalog.catalog.has(number):
					check_result(field.get_meta("revised_sculpt",false) and field.get_child_count()>4,"Revised model %d" % number)
				var dots = field.get_children().filter(func(node): return node.has_meta("dot_eye"))
				check_result(dots.size() == {41:0,51:6,80:4,81:1,82:3,84:4,85:6,102:12,103:6,110:4,115:4,120:0,121:0,201:1,203:4,337:1,344:4,355:1,356:1,374:1,377:0,378:0,379:0,415:6,462:1,477:1,486:0,524:0,561:1,584:4,634:4,635:6,679:1,681:1,688:4,781:1,793:0,796:0,798:0,805:1,806:0,808:1,809:1,837:1,856:0,867:1,870:12,886:4,887:6,894:0,895:0,924:4,925:8,952:4,961:6,965:1,966:1,989:3,993:6}.get(number,2),"Dot count %d" % number)
				for dot in dots:
					check_result(dot.mesh.material.albedo_color == Color.BLACK,"Black eyes %d" % number)
					check_result(dot.mesh is BoxMesh and is_equal_approx(dot.scale.x,dot.scale.z),"Square eyes %d" % number)
					# The shell on Slowbro faces backwards. Falinks marches in single file.
					var rear = (number==80 and dot.position.z>0) or (number==870 and dot.position.z > -1.5)
					if number!=845 and not rear:
						for shape in field.get_children():
							if not shape is MeshInstance3D or shape.has_meta("dot_eye"):
								continue
							var inv = shape.transform.affine_inverse()
							var hit = shape.get_aabb().intersects_segment(inv*(dot.position+Vector3.FORWARD*5),inv*dot.position)
							check_result(hit==null or (shape.transform*hit).z>=dot.position.z-0.004,"Unobstructed eye %d" % number)
					if number == 845:
						check_result(absf(dot.position.x) > 0.38 and dot.position.z > -0.645,"Cramorant eyes sit on sides")
						check_result(absf(dot.basis.y.normalized().x) > 0.99,"Side-facing eye plane")
				if number in [11,14]:
					for piece in field.get_children():
						check_result(not (piece is MeshInstance3D and piece.mesh is QuadMesh),"No old cocoon face overlay")
			check_result(preview.get_child_count() > 0 and preview.get_child_count() == field.get_child_count(),"Model parts %d" % number)
			check_result(is_finite(game.gallery.lens.size) and game.gallery.lens.size > 0,"Framing %d" % number)
			for j in range(field.get_child_count()):
				var part = field.get_child(j)
				var copy = preview.get_child(j)
				check_result(part.transform.is_equal_approx(copy.transform),"Gallery geometry %d" % number)
			field.free()
			preview.free()
	game.gallery.current = 0
	game.gallery.handle_key(KEY_G)
	check_result(game.gallery.samples.size() == 9,"Nine models on first sheet")
	game.gallery.handle_key(KEY_LEFT)
	check_result(game.gallery.samples.size() == 8,"Final sheet wraps correctly")
	game.gallery.handle_key(KEY_S)
	check_result(game.gallery.samples.size() == 8,"Color switch preserves page")
	game.gallery.handle_key(KEY_N)
	check_result(game.gallery.samples.size()==9 and game.gallery.catalog==range(1,152),"Kanto gallery includes every first-generation ID")
	for entry in game.gallery.catalog:
		check_result(game.model_catalog.has(entry),"Featured model registered")
	game.gallery.handle_key(KEY_N)
	check_result(game.gallery.samples.size()==8 and game.gallery.catalog.size()==1025,"Comparison sheet restores prior grid")
	game.gallery.handle_key(KEY_J)
	check_result(game.gallery.catalog==range(152,252),"Johto includes each ID from 152 through 251")
	for variant in [false,true]:
		game.gallery.rare = variant
		game.gallery.current = 0
		for page in range(12):
			game.gallery.rebuild()
			check_result(game.gallery.samples.size()==(1 if page==11 else 9),"Johto grid page size")
			game.gallery.handle_key(KEY_RIGHT)
		check_result(game.gallery.current==0,"Johto pages wrap")
	game.gallery.handle_key(KEY_N)
	check_result(game.gallery.catalog==range(1,152),"Direct switch back to Kanto")
	game.gallery.handle_key(KEY_N)
	check_result(game.gallery.catalog.size()==1025 and game.gallery.samples.size()==8,"Restore full selection")
	game.gallery.handle_key(KEY_P)
	check_result(game.gallery.catalog==range(906,1026),"Complete Gen 9 selection")
	for page in range(14):
		check_result(game.gallery.current==9*page and game.gallery.samples.size()==(3 if page==13 else 9),"Paldea grid page %d" % page)
		game.gallery.handle_key(KEY_RIGHT)
	check_result(game.gallery.current==0,"Gen 9 wraps after Pecharunt")
	game.gallery.handle_key(KEY_P)
	for spec in [[KEY_O,252,387],[KEY_I,387,494],[KEY_U,494,650],[KEY_K,650,722],[KEY_L,722,810],[KEY_E,810,906]]:
		game.gallery.handle_key(spec[0])
		check_result(game.gallery.catalog==range(spec[1],spec[2]),"Regional bounds")
		for num in game.gallery.catalog:
			check_result(game.model_catalog.has(num),"Registered %d" % num)
		if spec[0]==KEY_E:
			for page in range(11):
				check_result(game.gallery.current==9*page and game.gallery.samples.size()==(6 if page==10 else 9),"Galar grid page %d" % page)
				game.gallery.handle_key(KEY_RIGHT)
			check_result(game.gallery.current==0,"Gen 8 wraps after Enamorus")
		if spec[0]==KEY_L:
			for page in range(10):
				check_result(game.gallery.current==9*page and game.gallery.samples.size()==(7 if page==9 else 9),"Alola grid page %d" % page)
				game.gallery.handle_key(KEY_RIGHT)
			check_result(game.gallery.current==0,"Alola wraps after Melmetal")
		if spec[0]==KEY_K:
			for page in range(8):
				check_result(game.gallery.current==9*page and game.gallery.samples.size()==9,"Full Kalos page %d" % page)
				game.gallery.handle_key(KEY_RIGHT)
			check_result(game.gallery.current==0,"Kalos wraps after Volcanion")
		game.gallery.handle_key(KEY_LEFT)
		check_result(game.gallery.samples.size()==(1+(spec[2]-spec[1]-1)%9),"Regional last page")
		game.gallery.handle_key(spec[0])
	game.gallery.close()
	var pack = preload("res://model_pack.gd").new()
	pack.paths = {"0001":"a","1025_shiny":"b","1025":"c"}
	check_result(pack.ids({1:true,4:true}).size() == 3,"Pack variants merge by species")
	var test_root = Node3D.new()
	var sample = MeshInstance3D.new()
	sample.mesh = BoxMesh.new()
	test_root.add_child(sample)
	sample.position = Vector3(1,2,3)
	sample.scale = Vector3(2,3,4)
	check_result(pack.bounds(test_root).size.is_equal_approx(Vector3(2,3,4)),"Transformed import bounds")
	test_root.free()
	check_result(game.team[0].node == party_node,"Preview preserves the equipped model")
	var finish = preload("res://toy_finish.gd").new()
	var shape = finish.bevel(Vector3(1,0.8,1.4),0.06)
	check_result(shape.get_aabb().size.is_equal_approx(Vector3(1,0.8,1.4)),"Bevel keeps original bounds")
	check_result(shape.get_faces().size() == 132,"Six faces, twelve edge strips and eight corners")
	var fixture = Node3D.new()
	var body = game.cube(fixture,Vector3.ZERO,Vector3.ONE,Color.WHITE)
	var marking = game.cube(fixture,Vector3.ZERO,Vector3(0.6,0.5,0.01),Color.BLACK)
	finish.apply(fixture)
	check_result(body.mesh is ArrayMesh and marking.mesh is BoxMesh,"Only bevel solid parts")
	fixture.free()
	check_result(game.ui.home.visible and not game.ui.fight.visible,"Camp actions at startup")
	game.strike()
	check_result(game.team[game.controlled].get("stroke_left",0)>0 and game.enemies.is_empty(),"Practice attack without enemies")
	game.toggle_collection()
	check_result(game.ui.overlay.visible and game.ui.pages[0].visible,"Recruits open first")
	check_result(game.ui.portrait.visible and not game.gallery.visible,"Embedded recruit viewer")
	game.ui.switch_page(9)
	check_result(game.shiny_denominator(false)==1000 and game.shiny_denominator(true)==500,"Base shiny rates")
	var chime = game.soundtrack.players.shiny.stream
	check_result(chime is AudioStreamMP3 and chime.data.size()==141825 and not chime.loop,"Supplied shiny cue")
	game.ui.toggle_journal()
	check_result(game.ui.reading and game.ui.menu_note.text.contains("seal"),"Read League challenge")
	game.ui.back()
	check_result(not game.ui.reading and game.ui.choice==9,"Back to route map")
	check_result(game.ui.map_tiles.size()==25 and not game.ui.map_tiles[0].disabled and game.ui.map_tiles[1].disabled and not game.ui.party_panel.visible,"Map renders 25 dungeons and region navigation")
	var routes_seen = []
	var atlas = game.ui.pages[9].get_child(0)
	for route in atlas.ROUTES:
		check_result(route.size()==25 and not routes_seen.has(route),"Unique regional route")
		routes_seen.append(route)
		for i in range(route.size()):
			var stop = Vector2(route[i][0],route[i][1])
			check_result(Rect2(22,22,656,331).has_point(stop),"Stage inside atlas")
			for j in range(i):
				check_result(stop.distance_to(Vector2(route[j][0],route[j][1]))>44,"Separate tap targets")
	check_result(routes_seen.size()==9,"Nine regional maps")
	game.ui.pick_stage(2)
	check_result(game.ui.map_stage==1,"Cannot select locked dungeon")
	game.ui.map_region(1)
	check_result(game.ui.region_view==1,"No paging into locked regions")
	game.ui.back()
	check_result(game.ui.choice==7,"Map returns to directory")
	game.ui.switch_page(7)
	check_result(not game.ui.party_panel.visible and game.ui.pages[7].visible,"Directory is standalone")
	game.ui.switch_page(2)
	check_result(not game.ui.party_panel.visible and game.ui.pages[2].is_visible_in_tree(),"Kitchen hides party controls")
	game.ui.switch_page(8)
	check_result(game.ui.tools_page.get_child_count()>1,"Evolution targets")
	check_result(game.recruit_chance(1,false)>game.recruit_chance(2,false) and game.recruit_chance(2,false)>game.recruit_chance(3,false) and game.recruit_chance(132,false)<game.recruit_chance(1,false),"Recruitment by line")
	check_result(game.soundtrack.players.shiny!=game.soundtrack.players.hit and game.ui.ui_font.has_char(65),"Independent shiny player and Tidepool glyphs")
	game.ui.switch_page(1)
	check_result(game.search_box.is_visible_in_tree() and not game.ui.portrait.visible,"Evolution controls")
	check_result(game.picker.tiles.size()==9 and game.picker.ids.size()==1025,"Species grid has nine visible slots")
	game.picker.turn(1)
	check_result(game.picker.get_selected_id()==10,"Page forward nine")
	game.search_box.text = "Bulbasaur"
	game.populate_picker()
	check_result(game.picker.ids.size()==1 and not game.picker.tiles[1].visible,"Filtered page hides unused tiles")
	game.search_box.clear()
	game.populate_picker()
	game.ui.switch_page(2)
	check_result(game.cook_button.is_visible_in_tree() and not game.search_box.is_visible_in_tree(),"Kitchen controls")
	game.ui.switch_page(3)
	check_result(game.ui.sockets.size() == 9 and game.stone_slots(game.team[0]) == 1,"Initial socket")
	game.ui.switch_page(2)
	game.ui.toggle_gen(1)
	for dish in range(1,game.FRUIT_RECIPE):
		game.recipe_picker.select(dish)
		var cooked = game.recipe_target()
		if cooked != 0:
			var result_species = game.dex.get_species(cooked)
			check_result(int(result_species.generation) == 1 and game.TYPES[dish] in result_species.types,"Typed Gen 1 recipe")
	game.ui.toggle_gen(0)
	var dish_counts = [0,0,0]
	for roll in range(100):
		var group = game.cooking_pool([[1],[2],[3]],roll)
		dish_counts[game.cooking_tier(group[0])] += 1
	check_result(dish_counts==[90,9,1],"Exactly 90 base, 9 middle and 1 final cooking rolls")
	check_result(game.cooking_tier(845)==2 and game.cooking_tier(20)==2,"Single-stage and two-stage finals use rare rolls")
	check_result(game.cooking_pool([[1],[],[3]],94)==[1] and game.cooking_pool([[],[],[]],99).is_empty(),"No promotion on missing middle tier or empty recipe")
	game.recipe_picker.select(0)
	game.start_wave()
	check_result(not game.active,"No expedition behind menu")
	game.toggle_collection()
	check_result(not game.ui.overlay.visible and not game.gallery.visible,"Dismiss modal")
	var original = game.team[0].uid
	game.team[0].level = 9
	game.team[0].stone = 2
	game.team[0].xp = 14
	game.team[0].move_style = 1
	game.captures.append(game.roll_individual(25,false))
	game.refresh_individuals()
	game.slot_picker.select(0)
	game.individual_picker.select(game.individual_picker.get_item_index(3))
	game.equip_individual()
	check_result(game.team[0].id == 25,"Switch to new recruit")
	game.slot_picker.select(1)
	game.equip_individual()
	check_result(game.team[1].id == 4,"Block duplicate equip")
	var binding_file = game.save_path+".keys"
	game.bindings.path = binding_file
	game.bindings.load_keys()
	game.open_station(5)
	var editor = game.ui.bind_panel
	editor.open()
	editor.capture(4)
	var press = InputEventKey.new()
	press.pressed = true
	press.physical_keycode = KEY_F8
	game._input(press)
	check_result(game.bindings.resolve("play",KEY_F8)==KEY_SPACE and game.bindings.resolve("play",KEY_SPACE)==0,"Attack rebind releases old key")
	editor.capture(4)
	press.physical_keycode = KEY_Q
	game._input(press)
	check_result(editor.state=="swap" and game.bindings.resolve("play",KEY_Q)==KEY_Q,"Duplicate key waits for confirmation")
	editor.confirm()
	editor.capture(0)
	press.physical_keycode = KEY_ESCAPE
	game._input(press)
	var other_keys = preload("res://keybinds.gd").new()
	other_keys.path = binding_file
	other_keys.load_keys()
	check_result(other_keys.resolve("play",KEY_Q)==KEY_SPACE and other_keys.resolve("play",KEY_F8)==KEY_Q,"Swap survives reload")
	check_result(other_keys.resolve("play",KEY_ESCAPE)==KEY_W and other_keys.resolve("menu",KEY_ESCAPE)==KEY_ESCAPE,"Escape binding stays in context")
	editor.confirm_defaults()
	editor.confirm()
	check_result(game.bindings.mapping==game.bindings.defaults(),"Restore keyboard defaults")
	editor.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(binding_file))
	check_result(game.ui.soft.is_visible_in_tree() and game.rounded_edges,"Rounded setting defaults on")
	game.ui.sharp.pressed.emit()
	check_result(not game.rounded_edges and not game.gallery.beveled,"Sharp setting updates camp and previews")
	var raw_model = game.make_model(1009,Vector3.ZERO,false)
	check_result(raw_model.get_child(0).mesh is BoxMesh,"Sharp Walking Wake body")
	raw_model.free()
	var second = preload("res://main.gd").new()
	second.save_path = game.save_path
	game.free()
	root.add_child(second)
	check_result(not second.rounded_edges,"Sharp edges persist across reload")
	second.set_edges(true)
	var rounded_model = second.make_model(1009,Vector3.ZERO,false)
	check_result(rounded_model.get_child(0).mesh is ArrayMesh,"Walking Wake uses smooth edges")
	for piece in rounded_model.get_children():
		if piece.has_meta("dot_eye"):
			check_result(piece.mesh is BoxMesh,"Rounded models keep square eyes")
	rounded_model.free()
	second.slot_picker.select(0)
	second.individual_picker.select(second.individual_picker.get_item_index(0))
	second.equip_individual()
	var p = second.team[0]
	check_result(p.uid == original and p.level == 9 and p.stone == 2 and p.xp == 14 and p.move_style == 1,"Restore benched progress after reload")
	second.treasure_chance = 0.0
	var before_stones = second.stones
	var before_attack = p.attack
	second.remove_stone()
	check_result(second.stones == before_stones+1 and p.stone == 1 and is_equal_approx(p.attack,before_attack-25),"Remove one stone")
	second.equip_stone()
	check_result(second.stones == before_stones and p.stone == 2 and is_equal_approx(p.attack,before_attack),"Stone round trip")
	var old_bag = second.bag.duplicate(true)
	second.bag.clear()
	for j in range(10):
		second.bag.append([80+j,15+j])
	second.stones = 10
	second.selected_gem = 0
	second.open_station(3)
	check_result(second.ui.bag_keys.size()==9 and second.ui.sockets[2].disabled,"Charm shows nine spare tiles and locked sockets")
	second.ui.bag_next.pressed.emit()
	check_result(second.selected_gem==9 and second.ui.bag_keys[1].disabled and second.ui.bag_next.disabled,"Final partial stone page")
	second.ui.sockets[0].pressed.emit()
	var previous_gem = p.gems[0]
	check_result(not second.ui.stone_apply.disabled and second.ui.stone_apply.text=="Swap stones","Full charm allows direct swap")
	second.ui.stone_apply.pressed.emit()
	check_result(p.gems[0]==[89,24] and second.bag[9]==previous_gem and second.stones==10 and p.stone==2 and is_equal_approx(p.attack,before_attack-1),"Swap the selected stone without losing progress")
	second.ui.sockets[0].pressed.emit()
	second.ui.stone_apply.pressed.emit()
	check_result(p.gems[0]==previous_gem and is_equal_approx(p.attack,before_attack),"Reverse swap restores original stats")
	second.bag = old_bag
	second.stones = before_stones
	second.selected_gem = 0
	second.ui.choose_slot(1)
	check_result(second.socket==-1 and second.ui.stone_remove.disabled,"Teammate selection clears socket")
	second.ui.choose_slot(0)
	second.toggle_collection()
	second.save_game()
	second.stone_chance = 0.0
	second.boss_stone_chance = 0.0
	for cap in second.ui.keycaps:
		check_result(cap.z_index==0,"Key labels stay in dock draw order")
	check_result(second.field_extent(25)<second.field_extent(6) and second.field_extent(6)<second.field_extent(321),"Species height scaling")
	var gate_lead = second.team[second.controlled].node
	var before_gate = gate_lead.position
	gate_lead.position = second.Coast.GATE
	second.camp_walk(0.0)
	check_result(second.collection_open and second.ui.choice==9 and not second.active,"Walking through gate opens atlas")
	second.toggle_collection()
	second.camp_walk(0.0)
	check_result(not second.collection_open,"Closing map does not reopen while inside gate")
	gate_lead.position = before_gate
	second.open_expeditions()
	second.ui.map_tiles[0].pressed.emit()
	second.ui.launch_map()
	check_result(second.ui.fight.visible and not second.ui.home.visible,"Battle controls replace camp actions")
	check_result(second.ui.bars.size() == 3 and second.ui.bars[0].value == second.team[0].hp,"Team health readout")
	var shortcut = InputEventKey.new()
	shortcut.pressed = true
	second.bindings.path = binding_file
	second.bindings.load_keys()
	second.bindings.assign("play",KEY_2,KEY_F9)
	shortcut.physical_keycode = KEY_F9
	second._input(shortcut)
	check_result(second.controlled==1,"Custom shortcut switches leader during battle")
	second.bindings.save_keys(second.bindings.defaults())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(binding_file))
	for slot in [1,2,0]:
		shortcut.physical_keycode = [KEY_1,KEY_2,KEY_3][slot]
		second._input(shortcut)
		second.animate_toys(0.016)
		second.ui.tick()
		check_result(second.ui.leader_arrow.visible,"Leader arrow visible after switch")
		check_result(second.controlled==slot,"Party shortcut %d" % (slot+1))
		for i in range(3):
			var teammate = second.team[i].node
			var model_size = teammate.get_node("WobbleVisual").scale
			check_result(model_size.is_equal_approx(Vector3.ONE*teammate.get_meta("field_scale")*(1.2 if i==slot else 1.0)) and teammate.scale.is_equal_approx(Vector3.ONE),"Only the controlled toy grows")
	second.team[1].hp = 0
	shortcut.physical_keycode = KEY_2
	second._input(shortcut)
	check_result(second.controlled==0,"Number keys skip fainted allies")
	check_result(second.enemies.size() == 4,"First encounter")
	for foe in second.enemies:
		check_result(int(second.dex.get_species(foe.id).generation) == 1 and not second.restricted_species(second.dex.get_species(foe.id)),"Generation one encounters")
	check_result(second.type_multiplier("water",4)==2.0 and second.type_multiplier("fire",7)==0.5,"Weakness and resistance")
	check_result(second.type_multiplier("ice",149)==4.0 and second.type_multiplier("grass",6)==0.25,"Double weakness and double resistance")
	check_result(second.type_multiplier("electric",260)==0.0 and second.type_multiplier("fire",130)==0.5,"Dual-type immunity and resistance")
	check_result(second.type_multiplier("grass",130)==1.0 and second.type_multiplier("normal",92)==0.0,"Neutral dual type and Ghost immunity")
	check_result(second.elemental_profile(845).kind=="water","Water pulse resolves Water damage")
	check_result(second.MoveEffect.MOVES.size()==18,"Every battle type has an animation")
	for element in second.MoveEffect.MOVES:
		var fx = second.MoveEffect.new()
		second.add_child(fx)
		fx.launch(element,Vector3(1,0,1),Vector3.ZERO,true,false,true)
		for f in [0.0,0.3,0.66,0.97]:
			fx.draw_frame(f)
			check_result(fx.batch.visible_instance_count>0 and fx.batch.visible_instance_count<80,"Visible effect within budget for "+element)
		fx._process(0.65)
		check_result(fx.is_queued_for_deletion(),"Effect expires")
	for pattern in ["cut","return","finish","surge","cast","dash","perfect","knockout","switch"]:
		for kind in second.MoveEffect.MOVES:
			var variant = second.MoveEffect.new()
			variant.launch(kind,Vector3(2,0,1),Vector3.ZERO,true,false,true,pattern,4.5)
			for fraction in [0.0,0.28,0.6,0.94]:
				variant.draw_frame(fraction)
				check_result(variant.count>0 and variant.count<80,"Bounded "+kind+" "+pattern)
			variant.free()
	check_result(second.soundtrack.tracks.size()==3 and second.soundtrack.players.size()==second.soundtrack.CUES.size(),"All audio imported")
	for score in second.soundtrack.tracks.values():
		check_result(score.stream.loop_end>0 and score.stream.get_length()>24,"Loopable score")
	second.soundtrack.track(true,true)
	check_result(second.soundtrack.current=="boss_theme","Boss score")
	second.soundtrack.track(true)
	var dummy = second.enemies[0]
	var old_id = dummy.id
	var starting_id = p.id
	p.id = 765
	dummy.id = 302
	second.plan_coverage()
	check_result(second.coverage[0]=="rock","Normal and Psychic both blocked by Ghost and Dark")
	p.id = starting_id
	dummy.id = old_id
	second.plan_coverage()
	dummy.id = 7
	var initial_hp = dummy.hp
	var helper = second.team[2]
	var normal_attack = helper.attack
	var helper_pos = helper.node.position
	var foe_pos = dummy.node.position
	var saved_lead = p.node.position
	second.room = 3
	p.node.position = Vector3(0,0,second.trail_center())
	helper.node.position = p.node.position+Vector3(1,0,2)
	dummy.node.position = p.node.position+Vector3(0,0,-4)
	dummy.hp = 50000.0
	helper.assist_cd = 0.0
	for tick in range(36):
		second.follow_formation(1.0/60)
	var assist = 50000.0-dummy.hp
	check_result(assist>0 and helper.node.position.distance_to(dummy.node.position)<2.5 and not second.team[1].node.visible,"Support closes on a third-room enemy while a KO stays out")
	second.change_leader(2)
	dummy.hp = 50000.0
	second.basic_hit(2,dummy,false,true)
	check_result(is_equal_approx(assist,(50000.0-dummy.hp)*0.3) and helper.attack==normal_attack,"Support deals 30 percent while the auto lead retains full attack")
	second.change_leader(0)
	second.room = 1
	p.node.position = saved_lead
	helper.node.position = helper_pos
	dummy.node.position = foe_pos
	dummy.hp = initial_hp
	second.basic_hit(0,dummy,false,false)
	check_result(absf(initial_hp-dummy.hp-p.attack*second.defense_factor(7)*2.0)<0.01,"Grass strike receives 2x against Water")
	dummy.hp = initial_hp
	second.swap_attack()
	check_result(second.basic_type(0)=="poison" and second.elemental_profile(p.id).kind=="grass","Coverage toggle keeps special type")
	dummy.id = 81
	check_result(not second.basic_hit(0,dummy,true,false) and dummy.hp==initial_hp,"Steel immune to Poison finisher")
	second.basic_hit(0,dummy,false,true)
	check_result(dummy.hp<initial_hp,"Auto can select an unblocked move")
	dummy.hp = initial_hp
	second.swap_attack()
	dummy.id = old_id
	var old_hp = dummy.hp
	var old_pos = dummy.node.position
	second.update_attack(0.01,true)
	check_result(second.attack_cd==0 and second.chain_hits==0 and dummy.hp==old_hp,"An empty swing neither damages nor advances the combo")
	var whiff = second.lead_trail
	var starting_side = p.stroke_side
	var anchor_before = p.node.position
	second.animate_toys(0.12)
	whiff.draw_frame(0.42)
	var pivot = p.node.get_node("WobbleVisual")
	check_result(whiff.count>0 and pivot.position.z < -0.25 and p.node.position==anchor_before,"Sweep and body lunge leave combat root fixed")
	second.update_attack(0.01,true)
	check_result(second.lead_trail==whiff,"Held attack does not spam trails")
	second.animate_toys(0.20)
	check_result(p.stroke_left==0 and is_zero_approx(pivot.position.z),"Miss returns to rest")
	second.update_attack(0.01,true)
	check_result(p.stroke_side==-starting_side and second.chain_hits==0,"Held practice swings alternate")

	dummy.node.position = p.node.position+Vector3.FORWARD
	dummy.hp = 100000.0
	second.update_attack(0.01,true)
	var first_hit = 100000.0-dummy.hp
	second.update_attack(0.01,true)
	check_result(first_hit > 0 and second.chain_hits == 1 and is_equal_approx(dummy.hp,100000.0-first_hit),"Hold respects cooldown")
	second.attack_cd = 0
	second.update_attack(0.35,true)
	dummy.node.position = p.node.position+Vector3.FORWARD*2.8
	dummy.zone = preload("res://attack_zone.gd").new()
	second.add_child(dummy.zone)
	dummy.zone.arm(dummy.node.position,p.node.position,"rush")
	dummy.windup = 0.35
	second.attack_cd = 0
	second.update_attack(0.35,true)
	check_result(p.stroke_heavy and dummy.windup == 0 and dummy.zone == null and dummy.attack_wait > 1.0,"Finisher cancels windup")
	check_result(second.chain_hits == 0 and absf(dummy.hp-(100000.0-3.5*first_hit)) < 0.001,"Third hit reach and bonus damage")
	second.attack_cd = 0
	dummy.node.position = p.node.position+Vector3.FORWARD
	second.strike()
	second.update_attack(1.2,false)
	check_result(second.chain_hits == 0,"Expired combo")
	dummy.hp = old_hp
	dummy.node.position = old_pos
	second.attack_cd = 0
	var defender_id = p.id
	p.id = 25
	dummy.id = 27
	dummy.node.position = p.node.position+Vector3.FORWARD
	var before_immune = dummy.node.position
	second.blast()
	check_result(dummy.hp==old_hp and dummy.node.position==before_immune and dummy.ailment=="","No damage, status or push on an immune special")
	second.cooldown = 0.0
	dummy.node.position = old_pos
	dummy.id = old_id
	p.id = 27
	var immune_hp = p.hp
	var warning = preload("res://attack_zone.gd").new()
	second.add_child(warning)
	warning.arm(dummy.node.position,p.node.position,"lob")
	warning.telegraph("electric",dummy.node.position,second.ui.ui_font)
	warning.progress(0.24)
	check_result(warning.glow.batch.visible_instance_count>0 and warning.contains_point(p.node.position),"Charged zone and hit share locked target")
	second.enemy_impact({"zone":warning,"node":dummy.node,"role":"lob","boss":false,"id":25},p)
	check_result(p.hp==immune_hp and second.invulnerable==0,"Immune player loses no HP and gains no free invulnerability")
	p.id = defender_id
	var hp_prior = p.hp
	for foe in [second.enemies[0],second.enemies[1]]:
		foe.role = "lob"
		foe.zone = preload("res://attack_zone.gd").new()
		second.add_child(foe.zone)
		foe.zone.arm(foe.node.position,p.node.position,"lob")
		foe.windup = 0.01
	second._process(0.02)
	var expected_damage = 43.0*second.defense_factor(p.id)/second.individual_factor(p,"defense")*second.type_multiplier(second.enemy_type(second.enemies[0]),p.id)
	check_result(absf(hp_prior-p.hp-expected_damage) < 0.001,"Only one hit during overlapping attacks")
	second.invulnerable = 0
	var start_food = second.food
	var start_stones = second.stones
	for stage in range(1,4):
		check_result(second.room == stage and absf(p.node.position.z+26*(stage-1)) <= 7,"Connected clearing progression")
		check_result(second.team[1].hp == 0,"No free revival between fights")
		if stage == 3:
			var boss = second.enemies[0]
			boss.attack_wait = 0
			boss.hp = boss.max_hp*0.5
			second._process(0.02)
			check_result(boss.role == "cross" and boss.windup > 0,"Coast boss opens with cross")
			second.cooldown = 2.0
			var position_before = p.node.position
			second.dodge(Vector3.RIGHT)
			check_result(second.cooldown > 0,"Early dash preserves cooldown")
			p.node.position = position_before
			second.dash_cd = 0
			boss.windup = 0.15
			second.dodge(Vector3(1,0,1))
			check_result(second.cooldown == 0 and second.perfect_feedback > 0,"Perfect dodge refreshes special")
			var hp_before = p.hp
			second._process(0.16)
			check_result(p.hp == hp_before and boss.role == "rush" and boss.attack_wait < 1,"Fury recovery and dodge")
		for enemy in second.enemies:
			enemy.hp = 0
		second.cleanup()
		second.cleanup()
		check_result(second.room == stage and second.active,"Room waits for drops")
		for frame in range(480):
			second._process(1.0/60)
			if not second.active or second.room != stage:
				break
	check_result(not second.active and second.loot.pending.is_empty(),"All rewards collected")
	var summary = second.ui.report
	check_result(summary.choice==summary.REWARDS and summary.tabs[summary.REWARDS].position.x==498,"Stones and recruit previews open first")
	check_result(summary.visible and summary.splits.size()==3 and summary.foes==15,"Report after last room only")
	check_result(summary.flavors.reduce(func(a,b): return a+b,0)==19 and summary.gems.size()==1 and summary.gems[0]==second.bag.back(),"Report exact food and stone stats")
	check_result(summary.recruits.size()==second.run_recruits and summary.boss>0,"Recruits and boss recorded")
	for tab in range(4):
		summary.switch_tab(tab)
	check_result(summary.members[0].damage>0 and summary.members[0].perfect==1,"Battle counters survive returning to camp")
	summary.leave(0)
	check_result(not summary.visible and not second.active,"Dismiss report")
	# Four enemies, then five, then five plus a boss worth five.
	check_result(second.food == start_food+19,"Food total across three rooms")
	check_result(second.stones == start_stones+1,"Exactly one clear stone")
	check_result(second.loot.bank_all() == Vector2i.ZERO,"No duplicate payouts")
	second.loot.scatter(Vector3(8,0,6),1)
	check_result(second.loot.tick(0.4,Vector3.ZERO,false) == Vector2i.ZERO,"Distant loot waits")
	check_result(second.loot.bank_all() == Vector2i(1,0),"Defeat preserves outstanding food")
	check_result(not second.bindings.mapping.has("build") and second.bindings.resolve("play",KEY_B)==0,"Camp has no building shortcuts")
	second.save_game()
	var saved_food = second.food
	var restored = preload("res://main.gd").new()
	restored.save_path = second.save_path
	second.free()
	root.add_child(restored)
	check_result(restored.food==saved_food and restored.clear_xp()==65,"Default camp rewards survive reload")
	restored.treasure_chance = 1.0
	restored.stone_chance = 1.0
	check_result(restored.book.cleared == 1 and restored.book.best.has("1"),"Saved record and unlock")
	restored.start_wave()
	check_result(restored.enemies[1].role == "flank" and restored.enemies.back().role == "slam","Second dungeon adds both roles")
	var carriers = restored.enemies.filter(func(e): return e.has("chest"))
	check_result(carriers.size() == 1 and restored.enemies.size() == 5,"Exactly one carrier without an extra enemy")
	var carrier = carriers[0]
	carrier.shiny = true
	restored.animate_toys(0.016)
	check_result(carrier.chest.get_parent() == carrier.node,"Chest remains independent of wobble")
	var prior_count = restored.captures.size()
	restored.room = 3
	for enemy in restored.enemies:
		enemy.hp = 0
	restored.cleanup()
	restored.cleanup()
	check_result(restored.loot.bank_all() == Vector2i(9,7),"Five foes, four chest food, five stone rolls, chest and clear stones")
	check_result(restored.loot.bank_all() == Vector2i.ZERO,"Treasure cannot pay twice")
	check_result(restored.reward_feed.get_child_count() <= 4,"Reward feed stays bounded")
	check_result(restored.captures.size() > prior_count,"Loot and recruitment can coincide")
	var replay = preload("res://main.gd").new()
	replay.save_path = restored.save_path
	restored.free()
	root.add_child(replay)
	replay.book.select(-1)
	replay.start_wave()
	for member in replay.team:
		member.hp = 0
	replay._process(0.02)
	check_result(not replay.active and replay.book.cleared == 1,"Replay defeat protects unlock")
	var saved_run = JSON.parse_string(FileAccess.get_file_as_string(replay.save_path))
	check_result(saved_run.wave == 1 and saved_run.selected_wave == 1 and saved_run.best_times.has("1"),"Defeat saves replay and prior record")
	replay.recipe_picker.select(replay.FRUIT_RECIPE)
	replay.book.fruits = 5
	replay.recruit()
	check_result(replay.book.fruits == 5,"No early feast")
	replay.book.restore({"wave":45,"legendary_fruits":4})
	replay.recruit()
	check_result(replay.book.fruits == 4,"Insufficient fruit stays intact")
	replay.start_wave()
	for member in replay.team:
		member.hp = 0
	replay._process(0.02)
	check_result(replay.book.fruits == 4 and not replay.active,"Raid loss gives no fruit")
	replay.start_wave()
	for raid_room in range(1,4):
		check_result(replay.room == raid_room and replay.book.fruits == 4,"No partial fruit payout")
		for foe in replay.enemies:
			foe.shiny = true
			foe.hp = 0
		replay.cleanup()
		replay.credit_loot(replay.loot.bank_all())
		replay.finish_room()
		for step in range(400):
			if not replay.traveling:
				break
			replay._process(0.02)
	replay.finish_room()
	check_result(replay.book.fruits == 5 and replay.book.selected == 226,"Exactly one fruit for a complete raid")
	check_result(replay.ui.report.visible and replay.ui.report.stage==226,"Raid report")
	var report = replay.ui.report
	check_result(report.recruits.size()==36 and report.shiny_seen==36,"Guaranteed shiny encounters across three raid rooms")
	check_result(report.choice==report.REWARDS and report.prize_grid.ids.size()==36,"All recruited portraits accessible from first page")
	report.prize_grid.turn(1)
	report.prize_grid.choose(0)
	check_result(report.choice==3 and report.grid.get_selected_id()==report.recruits[9],"Reward portrait opens matching recruit")
	report.switch_tab(3)
	report.turn(1)
	check_result(report.grid.selected==9 and report.grid.get_selected_id()==report.recruits[9],"Second page selects the tenth recruit")
	report.manage()
	check_result(replay.collection_open and replay.individual_picker.get_selected_id()==report.recruits[9],"Manage selected reward in camp")
	replay.toggle_collection()
	replay.open_gallery()
	check_result(replay.gallery.grid and replay.gallery.samples.size()==9,"Default gallery shows nine toys")
	replay.gallery.close()
	var raid_save = JSON.parse_string(FileAccess.get_file_as_string(replay.save_path))
	check_result(raid_save.legendary_fruits == 5 and raid_save.wave == 225,"Raid saves fruit and campaign completion")
	var count_before = replay.captures.size()
	var food_before = replay.food
	replay.recruit()
	check_result(replay.captures.size() == count_before+1 and replay.captures.back().id in replay.legendary_pool,"Feast recruits a random legendary")
	check_result(replay.captures.back().level == 71,"Raid feast recruit catches up")
	check_result(replay.book.fruits == 0 and replay.food == food_before,"Feast consumes only five fruits")
	replay.recruit()
	check_result(replay.captures.size() == count_before+1,"No second free summon")
	var reveal = replay.ui.reveal
	check_result(reveal.visible and not reveal.sounded and reveal.species.text==str(replay.dex.get_species(replay.captures.back().id).name),"Feast opens on the saved recruit")
	reveal._process(0.62)
	check_result(reveal.sounded and reveal.model.modulate.a>0,"Lid opens with sound and toy")
	reveal.advance()
	check_result(reveal.visible and reveal.details.modulate.a==1.0,"Skip lands on the result")
	var confirm = InputEventKey.new()
	confirm.pressed = true
	confirm.keycode = KEY_ENTER
	replay._input(confirm)
	check_result(not reveal.visible,"Enter dismisses cooking reveal")
	var touch = InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Vector2(576,360)
	replay.camera_rig.position = Vector3(0,11,13)
	replay.camera_rig.look_at(Vector3.ZERO)
	replay._unhandled_input(touch)
	check_result(replay.walking and replay.walk_goal.length()<0.2,"Touch projects onto camp ground")
	for tick in range(150):
		replay.camp_walk(0.016)
	check_result(not replay.walking,"Tap destination reached")
	replay.open_station(4)
	replay._unhandled_input(touch)
	check_result(not replay.walking and replay.ui.pages[4].visible,"Mixing blocks movement")
	replay.pantry = [3,3,3,3,3]
	for flavor in [3,3,3,1,1]:
		replay.ui.add_fruit(flavor)
	check_result(replay.blend()==1 and not replay.ui.mix_button.disabled,"Dry and spicy preview water")
	check_result(replay.ui.pot_icons[0].flavor==3 and replay.ui.pot_icons[4].flavor==1,"Fruit sprites match the pot")
	replay.ui.take_out(4)
	check_result(replay.ui.pot_icons[4].flavor==-1,"Removing fruit clears sprite")
	check_result(replay.ui.mix_button.disabled,"Removing a fruit disables cooking")
	replay.ui.add_fruit(1)
	var before_mix = replay.captures.size()
	replay.mix_fruit()
	check_result(replay.ui.reveal.visible and not replay.can_cook(),"Custom pot locks while revealing")
	replay.ui.reveal._process(2.1)
	replay.ui.reveal.advance()
	check_result(replay.ui.pages[4].visible and not replay.ui.reveal.visible,"Return to fruit mixing")
	replay.ui.reveal.present(replay.roll_individual(4,true),true,false)
	replay.ui.reveal.advance()
	check_result(replay.ui.reveal.rare and replay.ui.reveal.sounded and replay.ui.reveal.headline.text.contains("Shiny"),"Shiny presentation")
	replay.ui.reveal.advance()
	check_result(replay.captures.size()==before_mix+1 and replay.pantry==[3,1,3,0,3] and replay.pot.is_empty(),"Custom pot charges exactly five fruit")
	for num in range(1,1026):
		check_result(replay.dex.get_species(num).get("height_dm",0)>0,"Imported species height %d" % num)
		check_result(replay.model_catalog.has(num),"Custom geometry registered after reload %d" % num)
	replay.open_station(5)
	replay.set_edges(false)
	replay.save_game()
	var slot = replay.save_path
	var before_reset = FileAccess.get_file_as_string(slot)
	check_result(not replay.reset_account(),"Reset must be opened first")
	replay.ui.reset_button.pressed.emit()
	check_result(replay.ui.reset_panel.is_visible_in_tree() and replay.ui.reset_confirm.disabled,"Ask before erasing")
	replay.ui.reset_code.text = "RESE"
	replay.ui.confirm_reset()
	replay.ui.back()
	check_result(not replay.ui.reset_panel.visible and FileAccess.get_file_as_string(slot)==before_reset,"Cancel and partial confirmation preserve progress")
	replay.ui.reset_button.pressed.emit()
	replay.ui.reset_code.text = "RESET"
	replay.ui.reset_code.text_changed.emit("RESET")
	check_result(not replay.ui.reset_confirm.disabled,"Explicit confirmation unlocks erase")
	replay.ui.reset_confirm.pressed.emit()
	check_result(not FileAccess.file_exists(slot),"Erase only the active test slot")
	replay.free()
	var fresh = preload("res://main.gd").new()
	fresh.save_path = slot
	root.add_child(fresh)
	check_result(fresh.book.cleared==0 and fresh.book.selected==1 and fresh.book.fruits==0 and fresh.captures.size()==3,"New campaign after reset")
	check_result(not fresh.rounded_edges and fresh.team[0].id==1 and fresh.team[1].id==4 and fresh.team[2].id==7,"Reset preserves display preferences and restores starters")
	check_result(FileAccess.file_exists(slot),"Fresh game saved")
	# Verify migration on a separate copy without touching the campaign file.
	var legacy_path = slot+".legacy"
	var prior_save = JSON.parse_string(FileAccess.get_file_as_string(slot))
	prior_save.erase("camp_bonuses")
	prior_save.buildings = {"0":{"level":2},"1":{"level":1},"2":{"level":1}}
	var legacy_file = FileAccess.open(legacy_path,FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify(prior_save))
	legacy_file.close()
	var legacy_game = preload("res://main.gd").new()
	legacy_game.save_path = legacy_path
	root.add_child(legacy_game)
	check_result(legacy_game.legacy_bonuses==[2,1,1],"Transfer existing passive perks")
	legacy_game.treasure_chance = 0
	legacy_game.start_wave()
	legacy_game.room = 3
	var expected_food = legacy_game.enemies.size()+6
	for enemy in legacy_game.enemies:
		enemy.hp = 0
	legacy_game.cleanup()
	check_result(legacy_game.loot.bank_all().x==expected_food and legacy_game.clear_xp()==80,"Carry over food and XP bonuses")
	legacy_game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy_path))
	var original_regular = FileAccess.get_file_as_string(slot)
	fresh.unlock_developer_save()
	check_result(fresh.captures.size()==3 and fresh.book.cleared==0,"Dev unlock gated")
	fresh.sandbox_mode = true
	fresh.save_path = slot+".sandbox"
	fresh.unlock_developer_save()
	check_result(fresh.book.limit()==226 and fresh.book.fruits>=5 and fresh.bag.size()>=27,"All stages, raids and dev resources")
	var form_ids = {}
	for entry in fresh.captures:
		form_ids[int(entry.id)*2+int(entry.shiny)] = true
	check_result(fresh.has_shiny_charm() and fresh.book.seals()==9,"Full save earns charm and championship")
	check_result(fresh.shiny_denominator(false)==500 and fresh.shiny_denominator(true)==250,"Shiny Charm doubles both rates")
	fresh.roster.erase(1025)
	check_result(not fresh.has_shiny_charm() and not fresh.register_species(1026),"No early completion")
	check_result(fresh.register_species(1025) and not fresh.register_species(1025),"Final registration awards charm once")
	check_result(form_ids.size()==2050 and fresh.roster.size()==1025 and fresh.stone_slots(fresh.team[0])==9,"Both forms and sockets available")
	fresh.save_game()
	fresh.unlock_developer_save()
	check_result(fresh.captures.size()==2050 and FileAccess.get_file_as_string(slot)==original_regular,"Repeat unlock preserves regular file and avoids duplicate recruits")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fresh.save_path))
	fresh.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
	await process_frame
	await process_frame
	quit(1 if failed else 0)
