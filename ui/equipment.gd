extends Control

const UI = preload("res://ui/duel_ui.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const BACKDROP = preload("res://art/lobby_chibi.webp")
const SERIF = preload("res://art/fonts/NotoSerif-Bold.ttf")
const INK := Color("#173641")
const MUTED := Color("#496964")
const CREAM := Color("#faf2db")
const EDGE := Color("#b99c70")
const MINT := Color("#d5eadf")
const GOLD := Color("#ffd582")
const TAB_NAMES := ["Mũ giáp", "Áo giáp", "Kính", "Tóc", "Vũ khí"]
const STAT_NAMES := ["Công", "Thủ", "Nhanh", "HP"]

var profile: Dictionary
var committed: Dictionary
var draft: Dictionary
var selected_slot := 0
var preview: Panel
var slot_note: Label
var status: Label
var stat_values: Array[Label] = []
var tab_buttons: Array[Button] = []
var item_buttons: Array[Button] = []
var item_names: Array[Label] = []
var item_icons: Array[TextureRect] = []
var cancel_button: Button
var save_button: Button


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	draft = committed.duplicate()

	var frame := _panel(self, Rect2(36, 24, 888, 492), CREAM, 20)
	var back := _button(frame, Rect2(24, 19, 88, 36), "‹  Sảnh")
	back.pressed.connect(_back)
	var title := UI.label(frame, Rect2(130, 15, 230, 41), "Trang bị", 31, INK)
	title.add_theme_font_override("font", SERIF)
	_panel(frame, Rect2(24, 68, 840, 1), EDGE, 0)

	preview = _panel(frame, Rect2(24, 84, 274, 274), Color("#e0eee2"), 13)
	preview.clip_contents = true
	preview.draw.connect(_draw_preview)
	var p1_tag := UI.label(preview, Rect2(16, 11, 40, 22), "P1", 14, INK)
	p1_tag.add_theme_font_override("font", SERIF)

	UI.label(frame, Rect2(25, 368, 272, 20), "Chỉ số trang bị · Chỉ số thật", 14, INK)
	for index in range(STAT_NAMES.size()):
		var cell := _panel(frame, Rect2(24 + index * 70, 392, 64, 56), Color("#f0e5c8"), 7)
		_centered(cell, Rect2(0, 5, 64, 18), STAT_NAMES[index], 12, MUTED)
		stat_values.append(_centered(cell, Rect2(0, 24, 64, 22), "", 14, INK))

	var tab_group := ButtonGroup.new()
	for index in range(TAB_NAMES.size()):
		var tab := _button(frame, Rect2(319 + index * 109, 84, 103, 39), TAB_NAMES[index])
		tab.toggle_mode = true
		tab.button_group = tab_group
		tab.pressed.connect(_select_tab.bind(index))
		tab_buttons.append(tab)

	slot_note = UI.label(frame, Rect2(320, 129, 544, 23), "", 14, MUTED)
	var item_group := ButtonGroup.new()
	for index in range(6):
		var x := 319 + (index % 3) * 184
		var y := 156 + floori(index / 3.0) * 112
		var button := _button(frame, Rect2(x, y, 176, 104), "")
		button.toggle_mode = true
		button.button_group = item_group
		button.pressed.connect(_pick.bind(index))
		item_buttons.append(button)

		var icon := TextureRect.new()
		icon.position = Vector2(48, 10)
		icon.size = Vector2(80, 58)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)
		item_icons.append(icon)
		item_names.append(_centered(button, Rect2(4, 73, 168, 24), "", 14, INK))
		if index == 5:
			_centered(button, Rect2(48, 10, 80, 58), "−", 34, MUTED)

	status = UI.label(frame, Rect2(320, 388, 540, 23), "", 14, MUTED)
	cancel_button = _button(frame, Rect2(641, 421, 99, 40), "Hủy")
	save_button = _button(frame, Rect2(750, 421, 114, 40), "Lưu", GOLD)
	cancel_button.pressed.connect(_cancel)
	save_button.pressed.connect(_save)
	_select_tab(0)
	tab_buttons[0].grab_focus()


func _draw() -> void:
	draw_texture_rect(BACKDROP, Rect2(Vector2.ZERO, size), false)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#173641", 0.34))


func _draw_preview() -> void:
	preview.draw_circle(Vector2(131, 138), 105, Color("#c9e4d5"), true, -1.0, true)
	preview.draw_circle(Vector2(131, 138), 105, Color("#b4d6c5"), false, 1.0, true)
	preview.draw_line(Vector2(45, 237), Vector2(229, 237), Color("#abcabb"), 1.0, true)
	Rig.draw_avatar(preview, Vector2(124, 236), UI.P1, draft, 1.0, 43.0, 3.15)


func _select_tab(index: int) -> void:
	selected_slot = index
	for tab_index in range(tab_buttons.size()):
		tab_buttons[tab_index].set_pressed_no_signal(tab_index == index)
	var options := Catalog.options(Catalog.SLOTS[index])
	for option_index in range(options.size()):
		var definition: Dictionary = options[option_index]
		var icon := Catalog.texture(definition.appearance_id)
		var button := item_buttons[option_index]
		item_icons[option_index].texture = icon
		item_names[option_index].text = definition.name
		button.set("accessibility_name", definition.name)
		button.tooltip_text = _details(definition)
	var slot: String = Catalog.SLOTS[selected_slot]
	var remove_name := "Dùng mặc định" if slot in ["hair", "weapon"] else "Tháo"
	item_names[5].text = remove_name
	item_buttons[5].set("accessibility_name", remove_name)
	for button in tab_buttons:
		button.focus_neighbor_bottom = button.get_path_to(item_buttons[0])
	for option_index in range(3):
		var button := item_buttons[option_index]
		button.focus_neighbor_top = button.get_path_to(tab_buttons[index])
	slot_note.text = {
		"hat": "Giáp đầu · Có chỉ số trong Chỉ số thật",
		"shirt": "Giáp thân · Có chỉ số trong Chỉ số thật",
		"glasses": "Trang trí · Lớp kính có thể thay riêng",
		"hair": "Trang trí · Có thể trở về tóc mặc định",
		"weapon": "Ngoại hình vũ khí · Trận dùng thông số chuẩn",
	}[slot]
	_refresh()


func _pick(index: int) -> void:
	var slot: String = Catalog.SLOTS[selected_slot]
	if index == 5:
		draft.erase(slot)
	else:
		draft[slot] = Catalog.options(slot)[index].item_id
	_refresh()


func _refresh() -> void:
	var slot: String = Catalog.SLOTS[selected_slot]
	var picked: String = draft.get(slot, "")
	var options := Catalog.options(slot)
	for index in range(item_buttons.size()):
		var item_id: String = options[index].item_id if index < options.size() else ""
		item_buttons[index].set_pressed_no_signal(item_id == picked)
	var previous := Catalog.stats(committed)
	var proposed := Catalog.stats(draft)
	for index in range(Catalog.STAT_KEYS.size()):
		var key: String = Catalog.STAT_KEYS[index]
		var delta: int = proposed[key] - previous[key]
		var value := stat_values[index]
		value.text = "%d → %d" % [previous[key], proposed[key]] if delta != 0 else "%d" % proposed[key]
		var value_color := Color("#21604b") if delta > 0 else Color("#a04436") if delta < 0 else INK
		value.add_theme_color_override("font_color", value_color)
	var dirty := draft != committed
	cancel_button.disabled = not dirty
	save_button.disabled = not dirty
	status.text = "Thay đổi chưa lưu" if dirty else "Bộ đang mặc"
	preview.queue_redraw()


func _cancel() -> void:
	draft = committed.duplicate()
	_refresh()


func _save() -> void:
	var result := Profile.save_loadout(profile, draft)
	if result != OK:
		status.text = "Hồ sơ thuộc bản game mới hơn" if result == ERR_UNAVAILABLE else "Lưu chưa thành công. Hãy thử lại."
		return
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	_refresh()
	status.text = "Đã lưu bộ đồ"
	if OS.has_feature("web") and not OS.is_userfs_persistent():
		status.text = "Đã lưu trong phiên. Trình duyệt đang tắt lưu lâu dài."


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_ESCAPE:
		_back()


func _back() -> void:
	get_tree().change_scene_to_file("res://ui/lobby.tscn")


func _details(definition: Dictionary) -> String:
	var stats: Dictionary = definition.get("stats", {})
	var descriptions := PackedStringArray()
	for index in range(Catalog.STAT_KEYS.size()):
		var value := int(stats.get(Catalog.STAT_KEYS[index], 0))
		if value != 0:
			descriptions.append("%+d %s" % [value, STAT_NAMES[index]])
	return definition.name if descriptions.is_empty() else " · ".join(descriptions)


func _panel(parent: Control, bounds: Rect2, fill: Color, radius: int) -> Panel:
	var panel := UI.panel(parent, bounds, fill)
	panel.add_theme_stylebox_override("panel", UI.panel_style(fill, EDGE, radius))
	return panel


func _centered(parent: Control, rect: Rect2, value: String, font_size: int, color: Color) -> Label:
	var label := UI.label(parent, rect, value, font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _button(parent: Control, rect: Rect2, value: String, fill := Color("#f4ead2")) -> Button:
	var button := UI.button(parent, rect, value)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_stylebox_override("normal", UI.panel_style(fill, EDGE, 8))
	button.add_theme_stylebox_override("hover", UI.panel_style(fill.lightened(0.25), MUTED, 8))
	var selected := UI.panel_style(MINT, Color("#408477"), 8)
	selected.set_border_width_all(2)
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover_pressed", selected)
	button.add_theme_stylebox_override("disabled", UI.panel_style(Color("#ede4cf"), EDGE, 8))
	var focus := UI.panel_style(Color.TRANSPARENT, Color("#246457"), 8)
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, INK)
	button.add_theme_color_override("font_disabled_color", MUTED)
	return button
