extends "res://captures/2026-12-04/sd07-bay-bang-an-than/render-preview.gd"

const ASSET_IDS := ["damage_50", "damage_30", "nuclear", "armor_pierce", "wind"]
const TITLES := ["+50%", "+30%", "Hạt nhân", "Xuyên giáp", "Đổi gió"]
const SHEET_SIZE := Vector2i(960, 414)


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	var current: Array[Texture2D] = []
	var previews: Array[Texture2D] = []
	for id: String in ASSET_IDS:
		var path := "res://art/items/illustrated/%s.png" % id
		current.append(load(path))
		var preview := _load_preview(id)
		if preview == null:
			quit(1)
			return
		preview.take_over_path(path)
		previews.append(preview)

	var rules = load("res://battle/match_rules.gd")
	var icon = load("res://ui/item_icon.gd")
	var gallery = load("res://ui/combat_item_gallery.gd")
	var hud_items: Array[int] = [rules.Item.DAMAGE_50, rules.Item.DAMAGE_30]
	for index in ASSET_IDS.size():
		var id := "preview_" + str(ASSET_IDS[index])
		if gallery.ITEMS[id].icon != previews[index] \
				or (index < hud_items.size() and icon.ICONS[hud_items[index]] != previews[index]):
			push_error("Missing preview texture for " + id)
			quit(1)
			return

	var arena = load("res://battle/rainbow.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.match_state.aim_ticks = 16 * roundi(1.0 / rules.STEP)
	arena._toggle_item(rules.Item.DAMAGE_50)
	arena._toggle_item(rules.Item.DAMAGE_30)
	arena._refresh_hud()
	for dimensions in SIZES:
		await _capture("hud-%d" % dimensions.x, dimensions)
	arena.queue_free()
	await process_frame

	var bag = load("res://ui/equipment.tscn").instantiate()
	root.add_child(bag)
	bag._set_bag_tab("props")
	bag._set_filter("battle")
	for id: String in ["nuclear", "armor_pierce", "wind"]:
		bag._choose(bag.visible_ids.find("preview_" + id))
		for dimensions in SIZES:
			await _capture("tui-%s-%d" % [id, dimensions.x], dimensions)
	bag.queue_free()
	await process_frame

	root.content_scale_size = SHEET_SIZE
	_build_comparison(current, previews)
	await _capture("so-sanh", SHEET_SIZE)
	quit(1 if failed else 0)


func _build_comparison(current: Array[Texture2D], previews: Array[Texture2D]) -> void:
	var sheet := Control.new()
	root.add_child(sheet)
	_panel(sheet, Rect2(Vector2.ZERO, Vector2(SHEET_SIZE)), Color("#1c2b40"), 0)
	_label(sheet, "Năm icon đạo cụ", Rect2(30, 22, 590, 42), 31)
	_label(sheet, "Hình chi tiết và cỡ 19 px", Rect2(31, 69, 650, 26), 17)
	_label(sheet, "Hiện tại", Rect2(30, 149, 120, 98), 19)
	_label(sheet, "Bản mới", Rect2(30, 267, 120, 98), 19)
	for index in ASSET_IDS.size():
		var x := 147 + 158 * index
		_label(sheet, TITLES[index], Rect2(x, 112, 145, 28), 19, true)
		_draw_tile(sheet, Vector2(x, 145), current[index])
		_draw_tile(sheet, Vector2(x, 263), previews[index])


func _draw_tile(sheet: Control, at: Vector2, icon: Texture2D) -> void:
	_panel(sheet, Rect2(at, Vector2(145, 108)), Color("#334a65"), 10)
	_texture(sheet, Rect2(at + Vector2(8, 8), Vector2(92, 92)), icon)
	_panel(sheet, Rect2(at + Vector2(107, 41), Vector2(25, 25)), Color("#223449"), 5)
	_texture(sheet, Rect2(at + Vector2(110, 44), Vector2(19, 19)), icon)
