extends Control

## Debug-only admin panel (SD-14): edit the local profile's balances, level, stat bonus, stones, charms and
## boxes on the Hồ sơ tab; send items, delete items and raise or lower enhancement on the Túi tab.
## Ctrl+Shift+D or the Admin pill in the lobby opens it; Esc or × closes it. Release builds never create it.

signal profile_edited

const UI = preload("res://ui/duel_ui.gd")
const Admin = preload("res://equipment/admin_tools.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Level = preload("res://equipment/character_level.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Catalog = preload("res://equipment/catalog.gd")
const AMBER := Color("#ffc87c")
const BALANCE_NAMES := ["Vàng", "Xu", "Xu khóa", "Mảnh kính"]
const STAT_NAMES := ["Công", "Thủ", "Nhanh", "May", "HP"]
const LABEL_X := 20
const ROW_X := 130
## Quick top-ups for the selected balance.
const QUICK_AMOUNTS := [[1000, "+1K"], [100000, "+100K"], [10000000, "+10M"]]
## Túi tab modes.
enum {MODE_GIVE, MODE_REMOVE, MODE_ENHANCE}
const MODE_NAMES := ["Gửi", "Xóa", "Cường hóa"]
const TAB_NAMES := ["Hồ sơ", "Túi"]
const TAB_TOP := 100
const DANGER := Color("#b94a3d")
const LIST_RECT := Rect2(20, 140, 400, 256)
const SIDE_X := 436
const SIDE_W := 244

var summary: Label
var status: Label
var balance_picker: OptionButton
var balance_amount: SpinBox
var level_input: SpinBox
var xp_amount: SpinBox
var stat_inputs: Array[SpinBox] = []
var stone_family: OptionButton
var stone_tier: SpinBox
var stone_amount: SpinBox
var supply_picker: OptionButton
var supply_amount: SpinBox
var close_button: Button
var profile_tab: Control
var bag_tab: Control
var tab_buttons: Array[Button] = []
var mode_buttons: Array[Button] = []
var bag_mode := MODE_GIVE
var bag_search: LineEdit
var bag_group: OptionButton
var bag_list: ItemList
var bag_empty: Label
var bag_name: Label
var bag_detail: Label
var bag_info: Label
var bag_qty_label: Label
var bag_qty: SpinBox
var bag_action: Button
var enhance_minus: Button
var enhance_plus: Button
var enhance_level: SpinBox
var selected_id := ""
## The item whose delete awaits a second press.
var armed_id := ""
var _entries: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color("#081622", 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := UI.panel(self, Rect2(130, 34, 700, 472))
	panel.add_theme_stylebox_override("panel", UI.panel_style(UI.PANEL, AMBER, 14))
	UI.label(panel, Rect2(LABEL_X, 10, 420, 30), "Quản trị · bản debug", 20, AMBER)
	close_button = UI.button(panel, Rect2(640, 10, 40, 32), "×")
	close_button.set("accessibility_name", "Đóng bảng quản trị")
	close_button.pressed.connect(close)
	summary = UI.label(panel, Rect2(LABEL_X, 44, 660, 20), "", 13, UI.MUTED)
	summary.clip_text = true

	for index in range(TAB_NAMES.size()):
		var tab := _action(panel, Rect2(LABEL_X + index * 118, 68, 110, 28), TAB_NAMES[index], func() -> void: _set_tab(index))
		_toggle_style(tab)
		tab_buttons.append(tab)
	profile_tab = Control.new()
	profile_tab.position = Vector2(0, 30)
	panel.add_child(profile_tab)
	_section(profile_tab, 74, "Tiền tệ")
	balance_picker = _picker(profile_tab, Rect2(ROW_X, 72, 120, 30), BALANCE_NAMES)
	balance_amount = _spin(profile_tab, Rect2(258, 72, 150, 30), 0, Profile.MAX_BALANCE, 10000)
	_action(profile_tab, Rect2(416, 72, 80, 30), "Cộng", func() -> void: _apply_balance(1))
	_action(profile_tab, Rect2(504, 72, 80, 30), "Trừ", func() -> void: _apply_balance(-1))
	_action(profile_tab, Rect2(592, 72, 88, 30), "Đặt", _set_balance)
	for index in range(QUICK_AMOUNTS.size()):
		var quick: Array = QUICK_AMOUNTS[index]
		_action(profile_tab, Rect2(ROW_X + index * 88, 108, 80, 28), quick[1], func() -> void: _add_quick(quick[0]))
	_action(profile_tab, Rect2(ROW_X + 3 * 88, 108, 160, 28), "Tối đa mọi tiền", func() -> void:
		_report(Admin.max_balances(), "Đã đặt mọi loại tiền lên %d." % Profile.MAX_BALANCE))

	_section(profile_tab, 150, "Cấp")
	level_input = _spin(profile_tab, Rect2(ROW_X, 148, 90, 30), 1, Level.MAX_LEVEL, 1)
	_action(profile_tab, Rect2(230, 148, 110, 30), "Đặt cấp", func() -> void:
		_report(Admin.set_level(int(level_input.value)), "Đã đặt cấp %d." % int(level_input.value)))
	xp_amount = _spin(profile_tab, Rect2(370, 148, 160, 30), -Profile.MAX_BALANCE, Profile.MAX_BALANCE, 100)
	_action(profile_tab, Rect2(540, 148, 120, 30), "Cộng KN", func() -> void:
		_report(Admin.add_xp(int(xp_amount.value)), "Đã cộng %d KN." % int(xp_amount.value)))

	_section(profile_tab, 196, "Chỉ số thêm")
	for index in range(STAT_NAMES.size()):
		var x := ROW_X + index * 106
		UI.label(profile_tab, Rect2(x, 186, 100, 16), STAT_NAMES[index], 11, UI.MUTED)
		stat_inputs.append(_spin(profile_tab, Rect2(x, 202, 100, 30), 0, Economy.ADMIN_STAT_LIMIT, 0))
	_action(profile_tab, Rect2(ROW_X, 238, 150, 28), "Lưu chỉ số", _apply_stats)
	_action(profile_tab, Rect2(290, 238, 150, 28), "Đưa về 0", func() -> void:
		for input in stat_inputs:
			input.value = 0
		_apply_stats())
	UI.label(profile_tab, Rect2(450, 238, 230, 28), "Cộng trên chỉ số từ đồ, áp vào trận.", 11, UI.MUTED)

	_section(profile_tab, 282, "Đá")
	stone_family = _picker(profile_tab, Rect2(ROW_X, 280, 160, 30), Stones.NAMES)
	UI.label(profile_tab, Rect2(300, 286, 36, 20), "Cấp", 12, UI.MUTED)
	stone_tier = _spin(profile_tab, Rect2(336, 280, 80, 30), 1, Stones.MAX_TIER, 1)
	stone_amount = _spin(profile_tab, Rect2(426, 280, 110, 30), 1, 999, 10)
	_action(profile_tab, Rect2(546, 280, 114, 30), "Thêm đá", _apply_stones)

	_section(profile_tab, 324, "Vật phẩm")
	var supply_names: Array = []
	for id: String in Admin.supplies():
		supply_names.append(Stones.item(id).name)
	supply_picker = _picker(profile_tab, Rect2(ROW_X, 322, 286, 30), supply_names)
	supply_amount = _spin(profile_tab, Rect2(426, 322, 110, 30), 1, 999, 10)
	_action(profile_tab, Rect2(546, 322, 114, 30), "Thêm", _apply_supply)

	_build_bag_tab(panel)

	status = UI.label(panel, Rect2(LABEL_X, 404, 660, 26), "", 13, UI.INK)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.label(panel, Rect2(LABEL_X, 432, 660, 34),
		"Sửa hồ sơ trên máy này, mỗi lần ghi sổ cái admin_adjust. Trong trận, Ctrl+Shift+D tính góc và lực. Esc để đóng.",
		11, UI.MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_set_tab(0)
	refresh()


func open() -> void:
	refresh()
	show()
	balance_picker.grab_focus()


func close() -> void:
	hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_pressed() and event is InputEventKey and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


## Re-reads the profile into the summary line and the inputs that mirror saved values.
func refresh() -> void:
	var profile := Profile.load_profile()
	var xp := int(profile.get("xp", 0))
	var progress := Level.progress(xp)
	summary.text = "%d Vàng · %d Xu · %d Xu khóa · %d mảnh kính · Cấp %d (KN %d, %s)" % [
		Economy.balance(profile, "gold"), Economy.balance(profile, "premium"), Economy.balance(profile, "bound"),
		int(profile.glass_shards), Level.level_for_xp(xp), xp,
		"tối đa" if progress.y == 0 else "%d / %d" % [progress.x, progress.y]]
	level_input.value = Level.level_for_xp(xp)
	var bonus := Economy.admin_stat_bonus(profile)
	for index in range(stat_inputs.size()):
		stat_inputs[index].value = bonus[Economy.ADMIN_STAT_KEYS[index]]
	_rebuild_list()


func _apply_balance(sign: int) -> void:
	var key: String = Admin.BALANCES[balance_picker.selected]
	var amount := int(balance_amount.value) * sign
	_report(Admin.adjust_balance(key, amount), "Đã %s %d %s." % ["cộng" if sign > 0 else "trừ",
		absi(amount), BALANCE_NAMES[balance_picker.selected]])


func _set_balance() -> void:
	var key: String = Admin.BALANCES[balance_picker.selected]
	var amount := int(balance_amount.value)
	_report(Admin.set_balance(key, amount), "Đã đặt %s = %d." % [BALANCE_NAMES[balance_picker.selected], amount])


func _add_quick(amount: int) -> void:
	var key: String = Admin.BALANCES[balance_picker.selected]
	_report(Admin.adjust_balance(key, amount), "Đã cộng %d %s." % [amount, BALANCE_NAMES[balance_picker.selected]])


func _apply_supply() -> void:
	var id: String = Admin.supplies()[supply_picker.selected]
	_report(Admin.add_stones(id, int(supply_amount.value)),
		"Đã thêm %d %s." % [int(supply_amount.value), Stones.item(id).name])


func _apply_stats() -> void:
	var stats := {}
	for index in range(stat_inputs.size()):
		stats[Economy.ADMIN_STAT_KEYS[index]] = int(stat_inputs[index].value)
	_report(Admin.set_bonus_stats(stats), "Đã lưu chỉ số thêm.")


func _apply_stones() -> void:
	var id := Stones.key(Stones.FAMILIES[stone_family.selected], int(stone_tier.value))
	_report(Admin.add_stones(id, int(stone_amount.value)),
		"Đã thêm %d %s cấp %d." % [int(stone_amount.value), Stones.NAMES[stone_family.selected], int(stone_tier.value)])


func _report(result: Error, done: String) -> void:
	if result == OK:
		status.text = done
		status.add_theme_color_override("font_color", UI.P1)
	else:
		status.text = _failure(result)
		status.add_theme_color_override("font_color", UI.P2)
	armed_id = ""
	refresh()
	if result == OK:
		profile_edited.emit()


func _failure(result: Error) -> String:
	match result:
		ERR_ALREADY_EXISTS:
			return "Túi đã có món này."
		ERR_LOCKED:
			return "Món này tự cấp lại khi mở game. Xóa món chủ (áo hoặc Set) trước."
		ERR_DOES_NOT_EXIST:
			return "Món không còn trong túi."
		ERR_PARAMETER_RANGE_ERROR:
			return "Cấp đã ở giới hạn."
	return "Không sửa được (%s)." % error_string(result)


# ---- Túi tab -------------------------------------------------------------------------------

func _toggle_style(button: Button) -> void:
	button.toggle_mode = true
	var on := UI.panel_style(Color("#256759"), UI.P1, 8)
	button.add_theme_stylebox_override("pressed", on)
	button.add_theme_stylebox_override("hover_pressed", on)


func _set_tab(index: int) -> void:
	profile_tab.visible = index == 0
	bag_tab.visible = index == 1
	for slot in range(tab_buttons.size()):
		tab_buttons[slot].set_pressed_no_signal(slot == index)
	armed_id = ""
	if index == 1:
		_rebuild_list()


func _build_bag_tab(panel: Control) -> void:
	bag_tab = Control.new()
	panel.add_child(bag_tab)
	for index in range(MODE_NAMES.size()):
		var mode := _action(bag_tab, Rect2(LABEL_X + [0, 94, 188][index], TAB_TOP + 4, [88, 88, 118][index], 28),
			MODE_NAMES[index], func() -> void: _set_mode(index))
		_toggle_style(mode)
		mode_buttons.append(mode)
	bag_search = LineEdit.new()
	bag_search.position = Vector2(336, TAB_TOP + 4)
	bag_search.size = Vector2(220, 28)
	bag_search.placeholder_text = "Tìm tên hoặc mã"
	bag_search.clear_button_enabled = true
	bag_search.text_changed.connect(func(_text: String) -> void: _rebuild_list())
	bag_tab.add_child(bag_search)
	bag_group = _picker(bag_tab, Rect2(564, TAB_TOP + 4, 116, 28), Admin.GROUPS)
	bag_group.item_selected.connect(func(_index: int) -> void: _rebuild_list())

	bag_list = ItemList.new()
	bag_list.position = LIST_RECT.position
	bag_list.size = LIST_RECT.size
	bag_list.add_theme_stylebox_override("panel", UI.panel_style(Color("#0c1829"), UI.EDGE, 6))
	var focus := UI.panel_style(Color.TRANSPARENT, UI.P1, 6)
	focus.set_border_width_all(2)
	bag_list.add_theme_stylebox_override("focus", focus)
	for key in ["selected", "selected_focus"]:
		bag_list.add_theme_stylebox_override(key, UI.panel_style(Color("#256759"), UI.P1, 4))
	bag_list.add_theme_color_override("font_color", UI.INK)
	bag_list.add_theme_color_override("font_selected_color", Color.WHITE)
	bag_list.add_theme_font_size_override("font_size", 14)
	bag_list.add_theme_constant_override("v_separation", 5)
	bag_list.item_selected.connect(func(index: int) -> void: _select(str(bag_list.get_item_metadata(index))))
	bag_list.item_activated.connect(func(_index: int) -> void:
		if bag_mode == MODE_GIVE:
			_do_action())
	bag_tab.add_child(bag_list)
	bag_empty = UI.label(bag_tab, Rect2(LIST_RECT.position + Vector2(0, 100), Vector2(LIST_RECT.size.x, 40)), "", 14, UI.MUTED)
	bag_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	bag_name = UI.label(bag_tab, Rect2(SIDE_X, 140, SIDE_W, 26), "", 16, AMBER)
	bag_name.clip_text = true
	bag_detail = UI.label(bag_tab, Rect2(SIDE_X, 168, SIDE_W, 64), "", 12, UI.MUTED)
	bag_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_info = UI.label(bag_tab, Rect2(SIDE_X, 236, SIDE_W, 40), "", 12, UI.INK)
	bag_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_qty_label = UI.label(bag_tab, Rect2(SIDE_X, 284, 80, 20), "Số lượng", 12, UI.MUTED)
	bag_qty = _spin(bag_tab, Rect2(SIDE_X, 304, 120, 30), 1, 999, 1)
	bag_qty.value_changed.connect(func(_value: float) -> void: _disarm())
	enhance_minus = _action(bag_tab, Rect2(SIDE_X, 304, 52, 30), "−", func() -> void: _step(-1))
	enhance_minus.set("accessibility_name", "Hạ một cấp")
	enhance_level = _spin(bag_tab, Rect2(SIDE_X + 60, 304, 100, 30), 0, 12, 0)
	enhance_plus = _action(bag_tab, Rect2(SIDE_X + 168, 304, 52, 30), "+", func() -> void: _step(1))
	enhance_plus.set("accessibility_name", "Nâng một cấp")
	bag_action = _action(bag_tab, Rect2(SIDE_X, 350, SIDE_W, 38), "", _do_action)
	_set_mode(MODE_GIVE)


func _set_mode(mode: int) -> void:
	bag_mode = mode
	for index in range(mode_buttons.size()):
		mode_buttons[index].set_pressed_no_signal(index == mode)
	armed_id = ""
	bag_group.select(0)
	_rebuild_list()


## Fills the list from the catalog (send) or the profile's bag (delete, enhance), applying the search
## and the group filter, and keeps the selection when the item is still listed.
func _rebuild_list() -> void:
	if bag_list == null:
		return
	var profile := Profile.load_profile()
	var source: Array[Dictionary] = Admin.catalog_entries() if bag_mode == MODE_GIVE else Admin.bag_entries(profile)
	var owned := {}
	if bag_mode == MODE_GIVE:
		for entry in Admin.bag_entries(profile):
			owned[entry.id] = entry.count
	var group: String = Admin.GROUPS[bag_group.selected]
	var needle := _fold(bag_search.text.strip_edges())
	_entries = []
	bag_list.clear()
	for entry in source:
		if group != Admin.GROUPS[0] and entry.group != group:
			continue
		if bag_mode == MODE_ENHANCE and int(entry.level) < 0:
			continue
		if not needle.is_empty() and not _fold(entry.name).contains(needle) and not entry.id.contains(needle):
			continue
		var line: String = entry.name
		match bag_mode:
			MODE_GIVE:
				if owned.has(entry.id):
					line += " · đã có" if entry.kind == "gear" else " · có %d" % owned[entry.id]
			MODE_REMOVE:
				if entry.kind == "stack":
					line += " · ×%d" % entry.count
				if entry.equipped:
					line += " · đang mặc"
				if entry.locked:
					line += " · tự cấp lại"
			MODE_ENHANCE:
				line += " · +%d" % entry.level
		bag_list.add_item(line)
		bag_list.set_item_metadata(bag_list.item_count - 1, entry.id)
		if entry.id == selected_id:
			bag_list.select(bag_list.item_count - 1)
			bag_list.ensure_current_is_visible()
		_entries.append(entry)
	var found := _entries.any(func(entry: Dictionary) -> bool: return entry.id == selected_id)
	if not found:
		selected_id = ""
		armed_id = ""
	if bag_list.item_count == 0:
		bag_empty.text = "Không có món khớp." if (needle != "" or group != Admin.GROUPS[0]) \
			else ("Túi trống." if bag_mode != MODE_GIVE else "Danh mục trống.")
	else:
		bag_empty.text = ""
	_refresh_side(owned)


func _select(id: String) -> void:
	if id != selected_id and armed_id != "":
		armed_id = ""
		status.text = ""
	selected_id = id
	_refresh_side({})


func _selected_entry() -> Dictionary:
	for entry in _entries:
		if entry.id == selected_id:
			return entry
	return {}


## Detail and controls on the right of the list for the chosen mode and item.
func _refresh_side(_owned: Dictionary) -> void:
	var entry := _selected_entry()
	var owned := Admin.bag_entries(Profile.load_profile()).filter(func(held: Dictionary) -> bool: return held.id == selected_id)
	var held: Dictionary = owned[0] if not owned.is_empty() else {}
	var stack: bool = entry.get("kind", "") == "stack"
	var give := bag_mode == MODE_GIVE
	var remove := bag_mode == MODE_REMOVE
	var enhance := bag_mode == MODE_ENHANCE
	bag_name.text = entry.get("name", "Chọn một món")
	bag_detail.text = str(entry.get("detail", ""))
	bag_qty_label.visible = not enhance
	bag_qty.visible = not enhance
	enhance_minus.visible = enhance
	enhance_level.visible = enhance
	enhance_plus.visible = enhance
	bag_action.disabled = entry.is_empty()
	bag_qty.editable = stack
	if not stack:
		bag_qty.value = 1
	bag_qty.max_value = maxi(int(held.get("count", 1)), 1) if remove and stack else 999
	var info := ""
	if entry.is_empty():
		info = ""
	elif give:
		info = "Gửi thẳng vào túi." if stack else "Trang bị chỉ có một bản."
		if not held.is_empty():
			info = "Đã có %d trong túi." % held.count if stack else "Túi đã có món này."
		bag_action.disabled = not stack and not held.is_empty()
	elif remove:
		info = "Có %d trong túi." % held.get("count", 0) if stack else "Xóa hẳn khỏi túi."
		if held.get("equipped", false):
			info += " Đang mặc: xóa sẽ tháo khỏi bộ đồ."
		if held.get("locked", false):
			info = "Tự cấp lại khi mở game. Xóa món chủ (áo hoặc Set) trước."
			bag_action.disabled = true
	elif enhance:
		info = "Cấp hiện tại +%d, tối đa +%d." % [held.get("level", 0), held.get("max_level", 0)]
		enhance_level.max_value = int(held.get("max_level", 12))
		enhance_level.value = int(held.get("level", 0))
		enhance_minus.disabled = int(held.get("level", 0)) <= 0
		enhance_plus.disabled = int(held.get("level", 0)) >= int(held.get("max_level", 0))
	bag_info.text = info
	bag_info.add_theme_color_override("font_color", UI.P2 if remove and held.get("locked", false) else UI.INK)
	bag_action.text = ["Gửi vào túi", "Bấm lại để xóa" if armed_id != "" and armed_id == selected_id else "Xóa",
		"Đặt cấp"][bag_mode]
	var danger := remove and not bag_action.disabled
	for key in ["normal", "hover", "pressed"]:
		bag_action.add_theme_stylebox_override(key, UI.panel_style(
			(DANGER if armed_id != "" and armed_id == selected_id else Color("#4a2a2f") if danger else Color("#256759"))
				.lightened(0.15 if key == "hover" else 0.0), UI.P1 if key != "normal" else UI.EDGE, 8))


func _disarm() -> void:
	if armed_id != "":
		armed_id = ""
		_refresh_side({})


func _do_action() -> void:
	var entry := _selected_entry()
	if entry.is_empty():
		return
	var id: String = entry.id
	var amount := int(bag_qty.value) if entry.kind == "stack" else 1
	match bag_mode:
		MODE_GIVE:
			_report(Admin.give_item(id, amount), "Đã gửi %s%s vào túi." % ["%d " % amount if entry.kind == "stack" else "", entry.name])
		MODE_REMOVE:
			if armed_id != id:
				armed_id = id
				status.text = "Sắp xóa %s. Bấm Xóa lần nữa để xác nhận, chọn món khác để hủy." % entry.name
				status.add_theme_color_override("font_color", UI.P2)
				_refresh_side({})
				return
			_report(Admin.remove_item(id, amount), "Đã xóa %s%s khỏi túi." % ["%d " % amount if entry.kind == "stack" else "", entry.name])
		MODE_ENHANCE:
			_report(Admin.set_enhance_level(id, int(enhance_level.value)), "Đã đặt %s lên +%d." % [entry.name, int(enhance_level.value)])


func _step(delta: int) -> void:
	var entry := _selected_entry()
	if entry.is_empty():
		return
	_report(Admin.step_enhance_level(entry.id, delta), "%s: +%d." % [entry.name,
		clampi(int(entry.level) + delta, 0, int(entry.max_level))])


## Lower case without Vietnamese marks, so "ong gio" finds "Ống gió".
func _fold(text: String) -> String:
	var plain := text.to_lower().replace("đ", "d")
	if plain.is_empty():
		return plain
	var server := TextServerManager.get_primary_interface()
	return server.strip_diacritics(plain) if server != null else plain


func _section(parent: Control, y: int, title: String) -> void:
	UI.label(parent, Rect2(LABEL_X, y, 105, 24), title, 15, AMBER)


func _picker(parent: Control, bounds: Rect2, names: Array) -> OptionButton:
	var picker := OptionButton.new()
	picker.position = bounds.position
	picker.size = bounds.size
	for title: String in names:
		picker.add_item(title)
	parent.add_child(picker)
	return picker


func _spin(parent: Control, bounds: Rect2, low: float, high: float, value: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.position = bounds.position
	spin.size = bounds.size
	spin.min_value = low
	spin.max_value = high
	spin.step = 1
	spin.value = value
	spin.allow_greater = false
	parent.add_child(spin)
	return spin


func _action(parent: Control, bounds: Rect2, title: String, callback: Callable) -> Button:
	var button := UI.button(parent, bounds, title)
	button.pressed.connect(callback)
	return button
