extends "res://ui/forge_panel.gd"

## CONCEPT only (gate A): tab Di chuyển. Two weapons swap enhancement level and Hợp thành; five tabs.
const TABS := ["Cường hóa", "Hợp thành", "Dung luyện", "Di chuyển", "Ghép Kính Lam"]
const TRANSFER := 3
const FEE_PER_LEVEL := 200
var slot_a := ""
var slot_b := ""


func _build() -> void:
	notice = null
	if is_instance_valid(surface):
		remove_child(surface)
		surface.queue_free()
	surface = S.panel(self, Rect2(0, 0, 896, 357), Color.TRANSPARENT, Color.TRANSPARENT)
	var group := ButtonGroup.new()
	for index in TABS.size():
		var button := Bag.bag_button(surface, Rect2(12 + index * 175, 4, 169, 32), TABS[index], 15)
		button.toggle_mode = true
		button.button_group = group
		button.set_pressed_no_signal(mode == index)
	if mode == TRANSFER:
		_build_transfer()
	status = S.label(surface, Rect2(17, 320, 860, 30), _result, 14, Bag.BAG_MUTED)


func _level(id: String) -> int:
	return Stones.enhance_level(Profile.item_record(profile, id), 12) if id != "" else 0


func _ranks(id: String) -> Dictionary:
	return Profile.item_record(profile, id).get("composition", {}) if id != "" else {}


func _fee() -> int:
	return maxi(_level(slot_a), _level(slot_b)) * FEE_PER_LEVEL


func _problem() -> String:
	if slot_a == "" or slot_b == "":
		return "Chọn đủ hai vũ khí"
	if slot_a == slot_b:
		return "Chọn hai vũ khí khác nhau"
	if _level(slot_a) == _level(slot_b) and _ranks(slot_a) == _ranks(slot_b):
		return "Hai món giống nhau, không cần đổi"
	if int(profile.gold) < _fee():
		return "Thiếu %d Vàng" % (_fee() - int(profile.gold))
	return ""


func _build_transfer() -> void:
	var targets := _weapons()
	var left := S.panel(surface, Rect2(12, 52, 490, 262), S.SAND)
	var right := S.panel(surface, Rect2(514, 52, 370, 262), S.SAND)
	# Two weapon slots with a swap mark between them.
	_side(left, 8, "A", slot_a, slot_b)
	_side(left, 212, "B", slot_b, slot_a)
	_centered(left, Rect2(126, 24, 84, 40), "⇄", 34, S.TEAL)
	var labels := ["Cấp", "Công", "Thủ", "Nhanh", "May"]
	for index in labels.size():
		_centered(left, Rect2(126, 116 + index * 26, 84, 22), labels[index], 14)
	# Readout column.
	var issue := _problem()
	var badge := S.panel(left, Rect2(350, 8, 128, 32), S.PAPER)
	S.heading(badge, Rect2(0, 1, 128, 30), "A  ⇄  B", 18).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_row(left, 48, "Phí", "—" if slot_a == "" or slot_b == "" else "%d Vàng" % _fee())
	_row(left, 76, "Có", "%d Vàng" % int(profile.gold))
	var rule := S.label(left, Rect2(350, 106, 128, 40), "Phí: cấp cao hơn × %d Vàng" % FEE_PER_LEVEL, 12, S.MUTED)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var note := S.label(left, Rect2(350, 150, 128, 50), issue, 12, WARN)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_action(left, "Di chuyển", issue.is_empty())
	# Weapon stock: pick two.
	S.label(right, Rect2(12, 3, 130, 22), "Vũ khí", 14)
	_hint(right, 4, "Chọn lần lượt ô A rồi ô B")
	for index in 14:
		var bounds := Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48)
		if index >= targets.size():
			S.panel(right, bounds, S.PAPER, S.EDGE, 8)
			continue
		var id := targets[index]
		var cell := _slot(right, bounds, id == slot_a or id == slot_b, func() -> void: pass)
		S.show_item(S.item_image(cell, Rect2(4, 4, 40, 40)), Catalog.item(id))
		var lv := _level(id)
		var tag := "A" if id == slot_a else ("B" if id == slot_b else "")
		cell.draw.connect(func() -> void:
			if lv > 0:
				cell.draw_string(cell.get_theme_default_font(), Vector2(3, 44), "+%d" % lv, HORIZONTAL_ALIGNMENT_RIGHT, 42, 13, S.TEAL)
			if tag != "":
				cell.draw_string(cell.get_theme_default_font(), Vector2(5, 14), tag, HORIZONTAL_ALIGNMENT_LEFT, 20, 13, S.PINE))
	S.label(right, Rect2(12, 132, 346, 22), "Giữ nguyên", 14)
	var keep := S.label(right, Rect2(12, 156, 346, 96),
		"· Hai món vẫn của bạn, chỉ đổi cấp và Hợp thành.\n· Mẫu ngoại hình đổi theo cấp mới (mốc +10, +12).\n· Chọn món cấp thấp ở một bên để dồn cấp sang món đang dùng.", 13, S.MUTED)
	keep.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner = S.label(left, Rect2(30, 100, 300, 60), "", 34, S.INK)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_override("font", BANNER_FONT)
	banner.add_theme_constant_override("outline_size", 8)
	banner.visible = false


func _side(parent: Control, left: float, tag: String, id: String, other: String) -> void:
	S.label(parent, Rect2(left + 4, 6, 20, 22), tag, 15, S.PINE)
	_centered(parent, Rect2(left, 6, 110, 22), _target_name(id) if id != "" else "Chưa chọn", 14, S.INK if id != "" else S.MUTED)
	var slot := _slot(parent, Rect2(left + 17, 30, 76, 76), id != "", func() -> void: pass)
	if id != "":
		S.show_item(S.item_image(slot, Rect2(6, 6, 64, 64)), Catalog.item(id))
	else:
		slot.draw.connect(func() -> void:
			slot.draw_string(slot.get_theme_default_font(), Vector2(0, 50), "+", HORIZONTAL_ALIGNMENT_CENTER, 76, 28, S.MUTED))
	var attrs := ["attack", "defence", "agility", "luck"]
	var now := [_level(id)] if id != "" else [0]
	var after := [_level(other)] if other != "" else [0]
	for index in 5:
		var before_value := 0
		var after_value := 0
		if index == 0:
			before_value = _level(id)
			after_value = _level(other)
		else:
			before_value = int(_ranks(id).get(attrs[index - 1], 0)) * 2
			after_value = int(_ranks(other).get(attrs[index - 1], 0)) * 2
		var changed := id != "" and other != "" and before_value != after_value
		var text := "—" if id == "" else ("+%d → +%d" % [before_value, after_value] if other != "" else "+%d" % before_value)
		var chip := S.panel(parent, Rect2(left, 112 + index * 26, 110, 24), S.MINT if changed else S.PAPER, S.TEAL if changed else S.EDGE, 6)
		_centered(chip, Rect2(0, 1, 110, 22), text, 13, S.INK if changed else S.MUTED)


func _hint(parent: Control, top: float, text: String) -> void:
	var node := S.label(parent, Rect2(122, top, 236, 20), text, 13, S.MUTED)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _centered(parent: Control, bounds: Rect2, text: String, size := 13, color := S.MUTED) -> Label:
	var node := S.label(parent, bounds, text, size, color)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return node


func _row(parent: Control, top: float, name: String, value: String, strong := false) -> void:
	var row := S.panel(parent, Rect2(350, top, 128, 26), S.MINT if strong else S.PAPER, S.TEAL if strong else S.EDGE, 6)
	S.label(row, Rect2(8, 2, 64, 22), name, 13, S.INK if strong else S.MUTED)
	var node := S.label(row, Rect2(40, 1, 82, 24), value, 14, S.PINE if strong else S.INK)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _action(parent: Control, text: String, enabled: bool) -> void:
	action_button = S.button(parent, Rect2(350, 206, 128, 48), text, S.GOLD)
	action_button.add_theme_font_size_override("font_size", 18)
	action_button.disabled = not enabled


func _weapons() -> PackedStringArray:
	var ids := PackedStringArray()
	for id in _forgeable_ids():
		if id.begins_with("weapon_"):
			ids.append(id)
	return ids
