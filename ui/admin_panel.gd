extends Control

## Debug-only admin panel (SD-14): edit the local profile's balances, level, stat bonus, stones, charms,
## boxes and enhancement. Ctrl+Shift+D or the Admin pill in the lobby opens it; Esc or × closes it.
## Release builds never create it.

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
var enhance_item: OptionButton
var enhance_level: SpinBox
var close_button: Button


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

	_section(panel, 74, "Tiền tệ")
	balance_picker = _picker(panel, Rect2(ROW_X, 72, 120, 30), BALANCE_NAMES)
	balance_amount = _spin(panel, Rect2(258, 72, 150, 30), 0, Profile.MAX_BALANCE, 10000)
	_action(panel, Rect2(416, 72, 80, 30), "Cộng", func() -> void: _apply_balance(1))
	_action(panel, Rect2(504, 72, 80, 30), "Trừ", func() -> void: _apply_balance(-1))
	_action(panel, Rect2(592, 72, 88, 30), "Đặt", _set_balance)
	for index in range(QUICK_AMOUNTS.size()):
		var quick: Array = QUICK_AMOUNTS[index]
		_action(panel, Rect2(ROW_X + index * 88, 108, 80, 28), quick[1], func() -> void: _add_quick(quick[0]))
	_action(panel, Rect2(ROW_X + 3 * 88, 108, 160, 28), "Tối đa mọi tiền", func() -> void:
		_report(Admin.max_balances(), "Đã đặt mọi loại tiền lên %d." % Profile.MAX_BALANCE))

	_section(panel, 150, "Cấp")
	level_input = _spin(panel, Rect2(ROW_X, 148, 90, 30), 1, Level.MAX_LEVEL, 1)
	_action(panel, Rect2(230, 148, 110, 30), "Đặt cấp", func() -> void:
		_report(Admin.set_level(int(level_input.value)), "Đã đặt cấp %d." % int(level_input.value)))
	xp_amount = _spin(panel, Rect2(370, 148, 160, 30), -Profile.MAX_BALANCE, Profile.MAX_BALANCE, 100)
	_action(panel, Rect2(540, 148, 120, 30), "Cộng KN", func() -> void:
		_report(Admin.add_xp(int(xp_amount.value)), "Đã cộng %d KN." % int(xp_amount.value)))

	_section(panel, 196, "Chỉ số thêm")
	for index in range(STAT_NAMES.size()):
		var x := ROW_X + index * 106
		UI.label(panel, Rect2(x, 186, 100, 16), STAT_NAMES[index], 11, UI.MUTED)
		stat_inputs.append(_spin(panel, Rect2(x, 202, 100, 30), 0, Economy.ADMIN_STAT_LIMIT, 0))
	_action(panel, Rect2(ROW_X, 238, 150, 28), "Lưu chỉ số", _apply_stats)
	_action(panel, Rect2(290, 238, 150, 28), "Đưa về 0", func() -> void:
		for input in stat_inputs:
			input.value = 0
		_apply_stats())
	UI.label(panel, Rect2(450, 238, 230, 28), "Cộng trên chỉ số từ đồ, áp vào trận.", 11, UI.MUTED)

	_section(panel, 282, "Đá")
	stone_family = _picker(panel, Rect2(ROW_X, 280, 160, 30), Stones.NAMES)
	UI.label(panel, Rect2(300, 286, 36, 20), "Cấp", 12, UI.MUTED)
	stone_tier = _spin(panel, Rect2(336, 280, 80, 30), 1, Stones.MAX_TIER, 1)
	stone_amount = _spin(panel, Rect2(426, 280, 110, 30), 1, 999, 10)
	_action(panel, Rect2(546, 280, 114, 30), "Thêm đá", _apply_stones)

	_section(panel, 324, "Vật phẩm")
	var supply_names: Array = []
	for id: String in Admin.supplies():
		supply_names.append(Stones.item(id).name)
	supply_picker = _picker(panel, Rect2(ROW_X, 322, 286, 30), supply_names)
	supply_amount = _spin(panel, Rect2(426, 322, 110, 30), 1, 999, 10)
	_action(panel, Rect2(546, 322, 114, 30), "Thêm", _apply_supply)

	_section(panel, 366, "Cường hóa")
	enhance_item = OptionButton.new()
	enhance_item.position = Vector2(ROW_X, 364)
	enhance_item.size = Vector2(250, 30)
	enhance_item.fit_to_longest_item = false
	enhance_item.item_selected.connect(func(_index: int) -> void: _limit_enhance())
	panel.add_child(enhance_item)
	UI.label(panel, Rect2(390, 370, 20, 20), "+", 14, UI.MUTED)
	enhance_level = _spin(panel, Rect2(406, 364, 90, 30), 0, Stones.WEAPON_MAX_LEVEL, 0)
	_action(panel, Rect2(506, 364, 154, 30), "Đặt cấp đồ", _apply_enhance)

	status = UI.label(panel, Rect2(LABEL_X, 404, 660, 26), "", 13, UI.INK)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.label(panel, Rect2(LABEL_X, 432, 660, 34),
		"Sửa hồ sơ trên máy này, mỗi lần ghi sổ cái admin_adjust. Trong trận, Ctrl+Shift+D tính góc và lực. Esc để đóng.",
		11, UI.MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	var selected: Variant = enhance_item.get_selected_metadata() if enhance_item.item_count > 0 else null
	enhance_item.clear()
	for id: String in Admin.forgeable_items(profile):
		var record := Profile.item_record(profile, id)
		enhance_item.add_item("%s · +%d" % [Catalog.item(id).get("name", id), int(record.get("enhance_level", 0))])
		enhance_item.set_item_metadata(enhance_item.item_count - 1, id)
		if id == selected:
			enhance_item.select(enhance_item.item_count - 1)
	_limit_enhance()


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


func _apply_enhance() -> void:
	if enhance_item.item_count == 0:
		_report(ERR_DOES_NOT_EXIST, "")
		return
	var id: String = enhance_item.get_selected_metadata()
	_report(Admin.set_enhance_level(id, int(enhance_level.value)),
		"Đã đặt %s lên +%d." % [Catalog.item(id).get("name", id), int(enhance_level.value)])


func _limit_enhance() -> void:
	if enhance_item.item_count == 0:
		return
	enhance_level.max_value = Admin.max_enhance_level(enhance_item.get_selected_metadata())


func _report(result: Error, done: String) -> void:
	if result == OK:
		status.text = done
		status.add_theme_color_override("font_color", UI.P1)
	else:
		status.text = "Không sửa được (%s)." % error_string(result)
		status.add_theme_color_override("font_color", UI.P2)
	refresh()
	if result == OK:
		profile_edited.emit()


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
