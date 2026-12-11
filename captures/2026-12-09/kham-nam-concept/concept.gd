extends "res://ui/forge_panel.gd"

## CONCEPT only (gate A): Xưởng with tabs Cường hóa · Hợp thành · Khảm nạm · Dát vàng · Di chuyển.
## Khảm nạm and Dát vàng open a dimmed layout marked "Sắp có". Dung luyện and Ghép Kính Lam tabs gone.
const TABS := ["Cường hóa", "Hợp thành", "Khảm nạm", "Dát vàng", "Di chuyển"]
const SOON := [2, 3]
const GEMS := [["Công", Color("#c8483a")], ["Thủ", Color("#3f78b8")], ["Nhanh", Color("#3f9a5a")], ["May", Color("#d9a42e")]]
## Hole thresholds and kinds for a weapon: +3 Công (locked "Sắp có"), +6 / +9 / +12 Thuộc tính.
const HOLES := [["+3", "Công", -1], ["+6", "Thuộc tính", 0], ["+9", "Thuộc tính", 2], ["+12", "Thuộc tính", -2]]
var weapon := ""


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
		if index in SOON:
			button.text = ""
			_centered(button, Rect2(0, 4, 112, 24), TABS[index], 15, S.INK).mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tag := S.panel(button, Rect2(112, 6, 52, 20), S.GOLD, S.EDGE, 6)
			_centered(tag, Rect2(0, 0, 52, 20), "Sắp có", 11, S.INK)
	if mode == 0:
		_build_enhance()
	elif mode == 2:
		_build_inlay()
	elif mode == 3:
		_build_gild()
	if mode not in SOON:
		status = S.label(surface, Rect2(17, 320, 860, 30), _result, 14, Bag.BAG_MUTED)


func _ribbon(parent: Control, text: String) -> void:
	var ribbon := S.panel(parent, Rect2(12, 320, 872, 30), Color("#f3e3a8"), S.EDGE, 8)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_centered(ribbon, Rect2(0, 3, 872, 24), "%s · Sắp có. Bố cục xem trước, chưa thao tác được." % text, 15, S.INK)


func _gem(cell: Control, color: Color, level: int) -> void:
	cell.draw.connect(func() -> void:
		var c := cell.size / 2.0
		cell.draw_circle(c, 15, color.darkened(0.35))
		cell.draw_circle(c, 12, color)
		cell.draw_circle(c + Vector2(-4, -4), 3.5, Color(1, 1, 1, 0.55))
		cell.draw_string(cell.get_theme_default_font(), Vector2(0, cell.size.y - 4), "Lv%d" % level, HORIZONTAL_ALIGNMENT_RIGHT, cell.size.x - 4, 11, S.INK))


func _build_inlay() -> void:
	var left := S.panel(surface, Rect2(12, 52, 490, 262), S.SAND)
	var right := S.panel(surface, Rect2(514, 52, 370, 262), S.SAND)
	var level := _lvl()
	_centered(left, Rect2(0, 4, 490, 22), "%s  +%d" % [_target_name(weapon), level], 15, S.INK)
	var mid := Vector2(245, 108)
	# Item slot in the centre, four holes around it.
	var slot := _slot(left, Rect2(mid.x - 38, mid.y - 38, 76, 76), true, func() -> void: pass)
	S.show_item(S.item_image(slot, Rect2(6, 6, 64, 64)), Catalog.item(weapon))
	var spots := [Vector2(-100, -42), Vector2(100, -42), Vector2(-100, 52), Vector2(100, 52)]
	var gems := [null, 0, 1, null]
	for index in HOLES.size():
		var hole: Array = HOLES[index]
		var open := level >= int(str(hole[0]).substr(1))
		var soon_hole: bool = hole[2] == -1
		var at: Vector2 = mid + spots[index]
		var cell := _slot(left, Rect2(at.x - 26, at.y - 26, 52, 52), false, func() -> void: pass)
		cell.disabled = true
		if soon_hole:
			_centered(cell, Rect2(0, 14, 52, 22), "🔒", 16, S.MUTED)
		elif not open:
			_centered(cell, Rect2(0, 14, 52, 22), "🔒", 16, S.MUTED)
		elif index == 1:
			_gem(cell, GEMS[0][1], 3)
		elif index == 2:
			_gem(cell, GEMS[3][1], 2)
		var caption := "%s · %s" % [hole[0], hole[1]]
		var sub := "Sắp có" if soon_hole else ("Mở ở %s" % hole[0] if not open else ("Có châu báu" if index in [1, 2] else "Trống"))
		var top := at.y + 28
		_centered(left, Rect2(at.x - 56, top, 112, 18), caption, 12, S.INK)
		_centered(left, Rect2(at.x - 56, top + 14, 112, 18), sub, 11, WARN if soon_hole or not open else S.MUTED)
	_row_free(left, Rect2(12, 236, 160, 22), "Phí khảm: level × 100 Vàng")
	var unsocket := S.button(left, Rect2(310, 218, 84, 36), "Gỡ", S.PAPER)
	unsocket.disabled = true
	var inlay := S.button(left, Rect2(400, 218, 82, 36), "Khảm", S.GOLD)
	inlay.disabled = true
	S.label(right, Rect2(12, 3, 200, 22), "Châu báu trong kho", 14)
	_hint(right, 4, "Chọn viên để khảm vào lỗ trống")
	for index in 14:
		var bounds := Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48)
		if index >= 8:
			S.panel(right, bounds, S.PAPER, S.EDGE, 8)
			continue
		var cell := _slot(right, bounds, false, func() -> void: pass)
		cell.disabled = true
		_gem(cell, GEMS[index % 4][1], 1 + index / 4 * 2)
	S.label(right, Rect2(12, 132, 346, 22), "Cách khảm", 14)
	var how := S.label(right, Rect2(12, 156, 346, 96),
		"· Lỗ mở theo cấp cường hóa của món: +3, +6, +9, +12.\n· Công, Thủ, Nhanh, May: mỗi viên cộng thẳng chỉ số.\n· Gỡ miễn phí, châu báu về kho. Ghép 4 viên lên cấp.", 13, S.MUTED)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.modulate = Color(1, 1, 1, 0.6)
	right.modulate = Color(1, 1, 1, 0.6)
	_ribbon(surface, "Khảm nạm")


func _build_gild() -> void:
	var left := S.panel(surface, Rect2(12, 52, 490, 262), S.SAND)
	var right := S.panel(surface, Rect2(514, 52, 370, 262), S.SAND)
	_centered(left, Rect2(0, 4, 490, 22), "%s  +%d" % [_target_name(weapon), _lvl()], 15, S.INK)
	var slot := _slot(left, Rect2(207, 60, 76, 76), true, func() -> void: pass)
	S.show_item(S.item_image(slot, Rect2(6, 6, 64, 64)), Catalog.item(weapon))
	var bar := S.panel(left, Rect2(60, 154, 370, 20), S.PAPER, S.EDGE, 10)
	var fill := S.panel(bar, Rect2(2, 2, 150, 16), S.GOLD, S.GOLD, 8)
	_centered(left, Rect2(60, 176, 370, 20), "Tiến độ dát vàng", 12, S.MUTED)
	var go := S.button(left, Rect2(350, 218, 132, 36), "Dát vàng", S.GOLD)
	go.disabled = true
	S.label(right, Rect2(12, 3, 200, 22), "Nguyên liệu", 14)
	for index in 14:
		S.panel(right, Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48), S.PAPER, S.EDGE, 8)
	S.label(right, Rect2(12, 132, 346, 22), "Cách dát vàng", 14)
	var how := S.label(right, Rect2(12, 156, 346, 96), "· Cơ chế đang nghiên cứu.\n· Tab giữ chỗ để người chơi biết sẽ có.", 13, S.MUTED)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.modulate = Color(1, 1, 1, 0.6)
	right.modulate = Color(1, 1, 1, 0.6)
	_ribbon(surface, "Dát vàng")


func _row_free(parent: Control, bounds: Rect2, text: String) -> void:
	S.label(parent, bounds, text, 12, S.MUTED)


func _lvl() -> int:
	return Stones.enhance_level(Profile.item_record(profile, weapon), 12)


func _weapons() -> PackedStringArray:
	var ids := PackedStringArray()
	for id in _forgeable_ids():
		if id.begins_with("weapon_"):
			ids.append(id)
	return ids
