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
	second.auto_mode = true
	second.start_wave()
	second.team[1].hp = 0
	check_result(second.enemies.size() == 4,"First encounter")
	var start_food = second.food
	var start_stones = second.stones
	for stage in range(1,4):
		check_result(second.room == stage,"Room progression")
		if stage == 2:
			check_result(is_equal_approx(second.team[1].hp,second.team[1].max_hp*0.3),"Auto route revives ally")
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
	second.build_key(KEY_B)
	second.build_key(KEY_R)
	second.build_key(KEY_ENTER)
	check_result(second.food == 7 and second.plots.level(0) == 1,"Build garden")
	second.build_key(KEY_B)
	second.build_key(KEY_U)
	check_result(second.food == 7 and second.plots.level(0) == 1,"Unaffordable upgrade blocked")
	second.build_key(KEY_RIGHT)
	second.build_key(KEY_ENTER)
	check_result(second.food == 7 and second.plots.records["0"].plot == 1,"Relocation is free")
	second.food = 48
	second.build_key(KEY_B)
	second.build_key(KEY_2)
	second.build_key(KEY_RIGHT)
	second.build_key(KEY_ENTER)
	check_result(second.food == 48 and second.plots.level(1) == 0,"Block overlap")
	second.build_key(KEY_LEFT)
	second.build_key(KEY_ENTER)
	second.build_key(KEY_B)
	second.build_key(KEY_U)
	second.build_key(KEY_B)
	second.build_key(KEY_3)
	second.build_key(KEY_ENTER)
	var restored = preload("res://main.gd").new()
	restored.save_path = second.save_path
	second.free()
	root.add_child(restored)
	check_result(restored.food == 0 and restored.plots.records.size() == 3,"Costs and saved structures")
	check_result(restored.plots.level(0) == 2 and restored.plots.records["0"].turns == 1,"Rank and rotation persist")
	check_result(restored.clear_xp() == 80 and restored.plots.level(2) == 1,"Camp bonuses restored")
	restored.start_wave()
	for enemy in restored.enemies:
		enemy.hp = 0
	restored.cleanup()
	restored.credit_loot(restored.loot.bank_all())
	restored.finish_room()
	check_result(restored.routes.visible and restored.room == 1,"Pause for trail")
	var offered = restored.scout_id
	restored.routes.choose(1)
	restored.routes.choose(2)
	check_result(restored.room == 2 and restored.enemies.size() == 7,"Scout adds one foe and ignores double input")
	var scout = restored.enemies.back()
	check_result(scout.scout and scout.id == offered,"Offer matches spawn")
	var before = restored.captures.size()
	scout.hp = 0
	restored.cleanup()
	check_result(restored.captures.size() == before+1 and restored.captures.back().id == offered,"Guaranteed recruit")
	for enemy in restored.enemies:
		enemy.hp = 0
	restored.cleanup()
	restored.credit_loot(restored.loot.bank_all())
	restored.finish_room()
	restored.routes.choose(2)
	check_result(restored.enemies[0].boss and restored.enemies[1].elite,"Elite leaves boss intact")
	check_result(restored.enemies[1].hp == 2*restored.enemies[2].hp,"Elite health")
	for enemy in restored.enemies:
		enemy.hp = 0
	restored.cleanup()
	check_result(restored.loot.bank_all() == Vector2i(17,2),"Six foes, boss, garden and two stones")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(restored.save_path))
	restored.free()
	quit(1 if failed else 0)
