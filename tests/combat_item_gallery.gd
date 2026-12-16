extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var bag = load("res://ui/equipment.tscn").instantiate()
	root.add_child(bag)
	await process_frame
	bag._set_bag_tab("props")
	var gallery := Array(bag.visible_ids).filter(func(id: String) -> bool: return id.begins_with("preview_"))
	assert(gallery.size() == 25, "The props tab must end with all approved battle items")
	for item_id in ["preview_damage_10", "preview_damage_20", "preview_damage_40"]:
		assert(bag.visible_ids.has(item_id), "Each new damage item must appear in the gallery")
		bag._choose(bag.visible_ids.find(item_id))
		assert(bag.detail_type.text == "Có trong trận" and not bag.detail_action.visible,
			"Playable damage items keep their approved artwork and read-only gallery status")
	for item_id in ["preview_group_heal", "preview_group_stealth", "preview_lifesteal", "preview_seal", "preview_burn", "preview_angle_lock", "preview_weaken"]:
		assert(bag.visible_ids.has(item_id), "Approved item must appear in the gallery")
		bag._choose(bag.visible_ids.find(item_id))
		assert(bag.detail_type.text == "Đang thiết kế" and not bag.detail_action.visible,
			"New concepts must be illustrated, labeled and read-only")
	bag._choose(bag.visible_ids.find("preview_heal"))
	assert(bag.detail_type.text == "Đang thiết kế" and not bag.detail_action.visible,
		"Unimplemented item must be read-only and clearly labeled")
	assert(bag._definition("preview_heal").icon != null, "Selected item must have its approved image")
	bag._choose(bag.visible_ids.find("preview_freeze"))
	assert(bag.detail_type.text == "Có trong trận", "Implemented item must show its actual status")
	bag.queue_free()
	print("PASS: combat item gallery selection, status and artwork")
	quit()
