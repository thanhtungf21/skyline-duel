extends "res://captures/2026-12-04/sd07-bay-bang-an-than/render-preview.gd"

const Rules = preload("res://battle/match_rules.gd")
const Arena = preload("res://battle/rainbow.tscn")
const Room = preload("res://ui/hub.tscn")
const Bag = preload("res://ui/equipment.tscn")


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	var duel = Arena.instantiate()
	root.add_child(duel)
	duel.set_physics_process(false)
	duel.match_state.aim_ticks = 16 * roundi(1.0 / Rules.STEP)
	for item: int in [Rules.Item.TELEPORT, Rules.Item.FREEZE]:
		duel._toggle_item(item)
		duel._refresh_hud()
		var name := "hud-bay" if item == Rules.Item.TELEPORT else "hud-bang"
		await _capture_sizes(name)
		duel._toggle_item(item)
	duel.queue_free()
	await process_frame

	var room = Room.instantiate()
	root.add_child(room)
	await _capture_sizes("phong")
	room.queue_free()
	await process_frame

	var bag = Bag.instantiate()
	root.add_child(bag)
	bag._set_bag_tab("props")
	bag._set_filter("battle")
	bag._choose(bag.visible_ids.find("preview_stealth"))
	await _capture_sizes("tui")
	bag.queue_free()
	quit(1 if failed else 0)


func _capture_sizes(name: String) -> void:
	for dimensions in SIZES:
		await _capture("game-%s-%d" % [name, dimensions.x], dimensions)
