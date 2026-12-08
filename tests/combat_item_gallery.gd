extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var bag = load("res://ui/equipment.tscn").instantiate()
	root.add_child(bag)
	await process_frame
	bag._set_bag_tab("props")
	bag._set_filter("battle")
	assert(bag.visible_ids.size() == 25, "Gallery must show all approved items")
	for item_id in ["preview_damage_10", "preview_damage_20", "preview_damage_40"]:
		assert(bag.visible_ids.has(item_id), "Each new damage item must appear in the gallery")
		bag._choose(bag.visible_ids.find(item_id))
		assert(bag.detail_type.text == "Có trong trận" and not bag.detail_action.visible and bag.detail_icon.texture != null,
			"Playable damage items keep their approved artwork and read-only gallery status")
	for item_id in ["preview_group_heal", "preview_group_stealth", "preview_lifesteal", "preview_seal", "preview_burn", "preview_angle_lock", "preview_weaken"]:
		assert(bag.visible_ids.has(item_id), "Approved item must appear in the gallery")
		bag._choose(bag.visible_ids.find(item_id))
		assert(bag.detail_type.text == "Đang thiết kế" and not bag.detail_action.visible and bag.detail_icon.texture != null,
			"New concepts must be illustrated, labeled and read-only")
	bag._choose(bag.visible_ids.find("preview_heal"))
	assert(bag.detail_type.text == "Đang thiết kế" and not bag.detail_action.visible,
		"Unimplemented item must be read-only and clearly labeled")
	assert(bag.detail_icon.texture != null, "Selected item must have its approved image")
	bag._set_query("Băng")
	assert(bag.visible_ids.size() == 1 and bag.visible_ids[0] == "preview_freeze", "Search filters the gallery")
	bag._choose(0)
	assert(bag.detail_type.text == "Có trong trận", "Implemented item must show its actual status")
	bag.queue_free()
	print("PASS: combat item gallery selection, status, artwork and search")
	quit()
