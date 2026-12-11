extends "res://ui/forge_panel.gd"

## CONCEPT only (gate A): Hợp thành and Dung luyện on the Cường hóa bench layout, current Skyline rules.
const ROMAN := ["Công", "Thủ", "Nhanh", "May"]
const ATTRS := ["attack", "defence", "agility", "luck"]


func _build_stones() -> void:
	var merge := mode == Economy.StoneAction.MERGE
	var owned_ids := PackedStringArray()
	for family: String in Stones.FAMILIES:
		if not merge and family == "enhance":
			continue
		for tier in range(1, Stones.MAX_TIER + 1):
			var id := Stones.key(family, tier)
			if Stones.count(profile, id) > 0:
				owned_ids.append(id)
	if not owned_ids.has(stone_id) and not owned_ids.is_empty():
		stone_id = owned_ids[0]
	var left := S.panel(surface, Rect2(12, 52, 490, 262), S.SAND)
	var right := S.panel(surface, Rect2(514, 52, 370, 262), S.SAND)
	if merge:
		_bench_merge(left, owned_ids.is_empty())
		_stock(right, "Đá trong kho", "Chọn loại đá để dung luyện", owned_ids, 4, 4)
	else:
		_bench_compose(left, owned_ids.is_empty())
		S.label(right, Rect2(12, 3, 110, 22), "① Trang bị", 14)
		_hint(right, 4, "Chọn món cần hợp thành")
		var targets := _forgeable_ids()
		for index in 7:
			var bounds := Rect2(11 + index * 50, 26, 48, 48)
			if index >= targets.size():
				S.panel(right, bounds, S.PAPER, S.EDGE, 8)
				continue
			var cell := _slot(right, bounds, targets[index] == target_id, func() -> void: pass)
			S.show_item(S.item_image(cell, Rect2(4, 4, 40, 40)), Catalog.item(targets[index]))
		_stock(right, "② Đá thuộc tính", "Chọn một viên", owned_ids, 79, 3)
	banner = S.label(left, Rect2(30, 100, 300, 60), "", 34, S.INK)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_override("font", BANNER_FONT)
	banner.add_theme_constant_override("outline_size", 8)
	banner.visible = false


func _hint(parent: Control, top: float, text: String) -> void:
	var node := S.label(parent, Rect2(122, top, 236, 20), text, 13, S.MUTED)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _stock(parent: Control, title: String, hint: String, ids: PackedStringArray, top: float, rows: int) -> void:
	S.label(parent, Rect2(12, top, 130, 22), title, 14)
	_hint(parent, top + 1, hint)
	for index in rows * 7:
		var bounds := Rect2(11 + index % 7 * 50, top + 23 + index / 7 * 50, 48, 48)
		if index >= ids.size():
			S.panel(parent, bounds, S.PAPER, S.EDGE, 8)
			continue
		var id := ids[index]
		var cell := _slot(parent, bounds, id == stone_id, func() -> void: pass)
		var color: Color = Stones.item(id).color
		var stock := Stones.count(profile, id)
		cell.draw.connect(func() -> void:
			S.material(cell, cell.size * 0.5 + Vector2(0, -1), 15, id, color)
			cell.draw_string(cell.get_theme_default_font(), Vector2(3, 44), str(stock), HORIZONTAL_ALIGNMENT_RIGHT, 42, 12, S.INK))


func _stone_cell(parent: Control, bounds: Rect2, id: String, filled: bool) -> void:
	var cell := _slot(parent, bounds, filled, func() -> void: pass)
	var color: Color = Stones.item(id).color
	cell.draw.connect(func() -> void:
		if filled:
			S.material(cell, cell.size * 0.5, cell.size.x * 0.29, id, color)
		else:
			cell.draw_string(cell.get_theme_default_font(), Vector2(0, cell.size.y * 0.5 + 9), "+",
				HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 24, S.MUTED))


func _centered(parent: Control, bounds: Rect2, text: String, size := 13, color := S.MUTED) -> Label:
	var node := S.label(parent, bounds, text, size, color)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return node


func _row(parent: Control, top: float, name: String, value: String, strong := false) -> void:
	var row := S.panel(parent, Rect2(350, top, 128, 26), S.MINT if strong else S.PAPER, S.TEAL if strong else S.EDGE, 6)
	S.label(row, Rect2(8, 2, 64, 22), name, 13, S.INK if strong else S.MUTED)
	var node := S.label(row, Rect2(48, 1, 74, 24), value, 15, S.PINE if strong else S.INK)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _action(parent: Control, text: String, enabled: bool) -> void:
	action_button = S.button(parent, Rect2(350, 206, 128, 48), text, S.GOLD)
	action_button.add_theme_font_size_override("font_size", 18)
	action_button.disabled = not enabled


func _empty(parent: Control, text: String) -> void:
	_centered(parent, Rect2(12, 92, 466, 24), text, 16, S.INK)
	_centered(parent, Rect2(12, 118, 466, 22), "Nhận đá cấp 1 từ thưởng trận 1v1, hoặc mua ở Cửa hàng.")
	action_button = S.button(parent, Rect2(165, 156, 160, 42), "Mua đá", S.GOLD)


func _bench_compose(left: Control, empty: bool) -> void:
	if empty:
		_empty(left, "Chưa có đá thuộc tính")
		return
	var stone := Stones.item(stone_id)
	var record := Profile.item_record(profile, target_id)
	var ranks: Dictionary = record.get("composition", {})
	var attr := ATTRS.find(stone.family)
	var now := int(ranks.get(stone.family, 0))
	_centered(left, Rect2(30, 16, 300, 24), _target_name(target_id), 16, S.INK)
	var item_slot := _slot(left, Rect2(66, 58, 100, 100), true, func() -> void: pass)
	S.show_item(S.item_image(item_slot, Rect2(10, 10, 80, 80)), Catalog.item(target_id))
	_centered(left, Rect2(166, 92, 42, 30), "+", 26)
	_stone_cell(left, Rect2(208, 64, 88, 88), stone_id, true)
	_centered(left, Rect2(188, 160, 128, 20), "%s · cấp %d" % [ROMAN[attr], stone.tier])
	# Four attributes the item already has, the one being changed highlighted.
	_centered(left, Rect2(30, 190, 300, 20), "Hợp thành đang có")
	for index in 4:
		var on := index == attr
		var chip := S.panel(left, Rect2(30 + index * 76, 214, 72, 34), S.MINT if on else S.PAPER, S.TEAL if on else S.EDGE, 6)
		_centered(chip, Rect2(0, 6, 72, 22), "%s +%d" % [ROMAN[index], int(ranks.get(ATTRS[index], 0)) * 2],
			13, S.INK if on else S.MUTED)
	var badge := S.panel(left, Rect2(350, 8, 128, 52), S.PAPER)
	_centered(badge, Rect2(0, 3, 128, 18), ROMAN[attr])
	var low: bool = stone.tier <= now
	var step := S.heading(badge, Rect2(0, 20, 128, 28),
		"+%d đang có" % (now * 2) if low else "+%d  →  +%d" % [now * 2, stone.tier * 2], 19)
	step.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var issue := Economy.stone_problem(profile, mode, target_id, stone_id)
	_row(left, 68, "Phí", "—" if low else "%d Vàng" % Economy.stone_fee(mode, stone.tier))
	_row(left, 96, "Tỷ lệ", "—" if low else "%d%%" % Stones.CHANCES[stone.tier - 1], true)
	if not low and Stones.CHANCES[stone.tier - 1] < 100:
		S.label(left, Rect2(350, 128, 128, 20), "Trượt: giữ +%d" % (now * 2), 13)
		S.label(left, Rect2(350, 146, 128, 20), "Mất đá và phí", 13, Color("#a3473a"))
	var note := S.label(left, Rect2(350, 132 if low else 166, 128, 56 if low else 38), issue, 12, Color("#a3473a"))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_action(left, "Hợp thành", issue.is_empty())


func _bench_merge(left: Control, empty: bool) -> void:
	if empty:
		_empty(left, "Chưa có đá để dung luyện")
		return
	var stone := Stones.item(stone_id)
	var have := Stones.count(profile, stone_id)
	var top: bool = stone.tier >= Stones.MAX_TIER
	var next_id := Stones.key(stone.family, mini(stone.tier + 1, Stones.MAX_TIER))
	_centered(left, Rect2(30, 8, 300, 22), "%s  ·  có %d" % [stone.name, have], 15, S.INK)
	for index in 4:
		_stone_cell(left, Rect2(36 + index * 74, 36, 66, 66), stone_id, index < have and not top)
	_centered(left, Rect2(30, 108, 300, 30), "↓", 26, S.TEAL)
	_stone_cell(left, Rect2(131, 142, 98, 90), next_id, not top)
	_centered(left, Rect2(30, 234, 300, 20), "Đã ở cấp cao nhất" if top else Stones.item(next_id).name)
	var badge := S.panel(left, Rect2(350, 8, 128, 32), S.PAPER)
	var step := S.heading(badge, Rect2(0, 1, 128, 30), "Cấp 5 · tối đa" if top else "Cấp %d  →  %d" % [stone.tier, stone.tier + 1], 18)
	step.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var issue := Economy.stone_problem(profile, mode, target_id, stone_id)
	_row(left, 48, "Cần", "%d viên" % Stones.MERGE_COUNT)
	_row(left, 76, "Phí", "—" if top else "%d Vàng" % Economy.stone_fee(mode, stone.tier))
	_row(left, 104, "Tỷ lệ", "—" if top else "100%", true)
	var note := S.label(left, Rect2(350, 140, 128, 56), issue, 13, Color("#a3473a"))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_action(left, "Dung luyện", issue.is_empty())
