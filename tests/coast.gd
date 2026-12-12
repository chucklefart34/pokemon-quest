extends SceneTree

var failed = false

func _initialize():
	call_deferred("check_coast")

func check_result(ok: bool, detail: String):
	if not ok:
		failed = true
		push_error(detail)

func check_coast():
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
	var game = preload("res://main.gd").new()
	game.save_path = "user://coast-test-%d.json" % Time.get_ticks_usec()
	root.add_child(game)
	if game.sandbox_mode:
		push_error("Generate dex.json before testing")
		quit(1)
		return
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
	var second = preload("res://main.gd").new()
	second.save_path = game.save_path
	game.free()
	root.add_child(second)
	second.slot_picker.select(0)
	second.individual_picker.select(second.individual_picker.get_item_index(0))
	second.equip_individual()
	var p = second.team[0]
	check_result(p.uid == original and p.level == 9 and p.stone == 2 and p.xp == 14 and p.move_style == 1,"Restore benched progress after reload")
	second.start_wave()
	check_result(second.enemies.size() == 4,"First encounter")
	var start_food = second.food
	var start_stones = second.stones
	for stage in range(1,4):
		check_result(second.room == stage,"Room progression")
		for enemy in second.enemies:
			enemy.hp = 0
		second.cleanup()
		second.cleanup()
		check_result(second.room == stage and second.active,"Room waits for drops")
		for frame in range(90):
			second._process(1.0/60)
			if not second.active or second.room != stage:
				break
	check_result(not second.active and second.loot.pending.is_empty(),"All rewards collected")
	# Four enemies, then five, then five plus a boss worth five.
	check_result(second.food == start_food+19,"Food total across three rooms")
	check_result(second.stones == start_stones+1,"Exactly one clear stone")
	check_result(second.loot.bank_all() == Vector2i.ZERO,"No duplicate payouts")
	second.loot.scatter(Vector3(8,0,6),1)
	check_result(second.loot.tick(0.4,Vector3.ZERO,false) == Vector2i.ZERO,"Distant loot waits")
	check_result(second.loot.bank_all() == Vector2i(1,0),"Defeat preserves outstanding food")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(second.save_path))
	second.free()
	quit(1 if failed else 0)
