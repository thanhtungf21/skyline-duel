extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var bag = load("res://ui/equipment.tscn").instantiate()
	root.add_child(bag)
	await process_frame
	bag._set_bag_tab("props")
	var gallery := Array(bag.visible_ids).filter(func(id: String) -> bool: return id.begins_with("preview_"))
	var playable: Array = bag.CombatGallery.ITEMS.keys().filter(func(id: String) -> bool: return bag.CombatGallery.in_match(id))
	assert(gallery.size() == playable.size() and gallery.size() == 14,
		"The props tab ends with the battle items that exist in a match, and only those")
	for item_id in ["preview_damage_10", "preview_damage_20", "preview_damage_40", "preview_freeze"]:
		assert(bag.visible_ids.has(item_id), "Each playable item must appear in the gallery")
		bag._choose(bag.visible_ids.find(item_id))
		assert(bag.detail_type.text == "Có trong trận" and not bag.detail_action.visible,
			"Playable items keep their approved artwork and read-only gallery status")
	# Feature gate (SD-02, 2026-12-17): design-only cards stay out of the bag until they exist in a match.
	for item_id in ["preview_heal", "preview_stealth", "preview_group_heal", "preview_lifesteal", "preview_seal",
			"preview_burn", "preview_angle_lock", "preview_weaken", "preview_armor_pierce"]:
		assert(not bag.visible_ids.has(item_id), "%s is still being designed and stays hidden" % item_id)
		assert(bag._definition(item_id).icon != null, "%s keeps its approved image for later" % item_id)
	bag.queue_free()
	print("PASS: combat item gallery shows playable items only, with status and artwork")
	quit()
