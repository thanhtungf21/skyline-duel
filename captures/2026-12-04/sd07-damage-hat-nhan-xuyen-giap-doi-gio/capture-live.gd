extends "res://captures/2026-12-04/sd07-damage-hat-nhan-xuyen-giap-doi-gio/render-preview.gd"

const Arena = preload("res://battle/rainbow.tscn")
const Rules = preload("res://battle/match_rules.gd")
const Bag = preload("res://ui/equipment.tscn")


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	var arena = Arena.instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.match_state.aim_ticks = 16 * roundi(1.0 / Rules.STEP)
	arena._toggle_item(Rules.Item.DAMAGE_50)
	arena._toggle_item(Rules.Item.DAMAGE_30)
	arena._refresh_hud()
	await _capture_sizes("hud")
	arena.queue_free()
	await process_frame

	var bag = Bag.instantiate()
	root.add_child(bag)
	bag._set_bag_tab("props")
	bag._set_filter("battle")
	for id: String in ["nuclear", "armor_pierce", "wind"]:
		bag._choose(bag.visible_ids.find("preview_" + id))
		await _capture_sizes("tui-" + id)
	bag.queue_free()
	quit(1 if failed else 0)


func _capture_sizes(name: String) -> void:
	for dimensions in SIZES:
		await _capture("game-%s-%d" % [name, dimensions.x], dimensions)
