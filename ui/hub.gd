extends Control

const UI = preload("res://ui/duel_ui.gd")
const Maps = preload("res://battle/duel_map.gd")
const BACKDROP = preload("res://art/skyport.webp")
const ARENAS := [preload("res://battle/arena.tscn"), preload("res://battle/skyport.tscn")]
const LOBBY := "res://ui/lobby.tscn"
const PREVIEWS := [preload("res://battle/rooftop_art.gd"), preload("res://battle/skyport_art.gd")]
const NAMES := ["Mái nhà hoàng hôn", "Bến Mây"]
const SUBTITLES := ["Sân phẳng · Chướng ngại thấp", "Bệ nâng · Tháp chắn cao"]
const ADVICE := [
	"Hai vị trí ngang mặt mái. Canh lực để vượt qua cụm thông gió ở giữa sân.",
	"Hai bệ đối xứng, hai bục hàng thấp và tháp giữa sân. Nâng góc để vượt tháp, rồi chỉnh lực theo gió."
]
const PRACTICE_ADVICE := [
	"Bia đứng ở vị trí P2 trên mặt mái. Gió giữ nguyên giữa các phát để bạn so quỹ đạo và tự chỉnh góc, lực.",
	"Bia đứng ở bệ phải. Gió giữ nguyên giữa các phát để bạn so quỹ đạo và tự chỉnh góc, lực."
]
const MODE_NAMES := ["Đấu 1v1  ·  2 người", "Phòng tập"]
const PLAY_LABELS := ["Vào trận  →", "Vào phòng tập  →"]
const HINTS := [
	"↑ ↓ Chỉnh góc   ·   Giữ–thả Space để bắn",
	"Bắn liên tiếp vào bia   ·   R đặt lại bia"
]
const NAVY := Color("#142f44")

enum Mode { DUEL, PRACTICE }
const CREAM := Color("#fff4da")
const GOLD := Color("#ffcc7b")
const PALE := Color("#bfd9dc")

var mode := Mode.DUEL
var duel_items_enabled := true
var play_button: Button
var items_toggle: Button
var hint_label: Label
var mode_buttons: Array[Button] = []
var back_button: Button
var map_buttons := {}
var map_title: Label
var map_tip: Label
var selected_map := Maps.Id.SKYPORT
var _bold := FontVariation.new()


func _ready() -> void:
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.75

	_title(self, Rect2(77, 19, 340, 42), "Skyline Duel", 30)
	back_button = UI.button(self, Rect2(290, 25, 138, 36), "      Sảnh chính")
	back_button.add_theme_font_override("font", _bold)
	back_button.add_theme_font_size_override("font_size", 15)
	for style_name in ["normal", "hover", "pressed", "focus"]:
		var style := UI.panel_style(Color("#112d41", 0.94) if style_name != "hover" else Color("#1d4257"),
			CREAM if style_name == "focus" else Color("#8db5b8"), 18)
		if style_name == "focus":
			style.bg_color = Color.TRANSPARENT
			style.set_border_width_all(2)
		back_button.add_theme_stylebox_override(style_name, style)
	back_button.tooltip_text = "Về sảnh chính  ·  Esc"
	back_button.draw.connect(_draw_home_icon)
	back_button.pressed.connect(_return_to_lobby)
	var room := _plate(Rect2(32, 97, 372, 375), Color("#112d41", 0.98), Color("#8db5b8"))
	_add_mode_tabs(room)
	_title(room, Rect2(20, 47, 337, 36), "Chọn bản đồ", 26)
	var group := ButtonGroup.new()
	_add_map(room, Maps.Id.SKYPORT, 92, group)
	_add_map(room, Maps.Id.ROOFTOP, 176, group)

	play_button = UI.button(room, Rect2(19, 274, 334, 53), PLAY_LABELS[Mode.DUEL], true)
	_style_play()
	play_button.pressed.connect(_start_match)
	hint_label = _text(room, Rect2(19, 337, 334, 23), HINTS[Mode.DUEL], 13, PALE)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var briefing := _plate(Rect2(440, 367, 488, 105), Color("#112d41", 0.96), Color("#8db5b8"))
	map_title = _title(briefing, Rect2(21, 10, 443, 32), "", 24)
	map_tip = _text(briefing, Rect2(22, 46, 442, 43), "", 16, PALE)
	map_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	items_toggle = UI.button(self, Rect2(440, 307, 218, 48), "")
	items_toggle.toggle_mode = true
	items_toggle.set_pressed_no_signal(duel_items_enabled)
	items_toggle.toggled.connect(_set_duel_items)
	items_toggle.tooltip_text = "Bật hoặc tắt +1, +2, x3, Băng và Bay cho cả hai người."
	_set_duel_items(duel_items_enabled)
	_select_mode(mode)
	play_button.grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_ESCAPE:
		_return_to_lobby()


func _add_mode_tabs(parent: Control) -> void:
	var track := UI.panel(parent, Rect2(19, 11, 334, 34), Color("#0c2233"))
	track.add_theme_stylebox_override("panel", UI.panel_style(Color("#0c2233"), Color("#517788"), 9))
	var group := ButtonGroup.new()
	for index in range(MODE_NAMES.size()):
		var tab := UI.button(parent, Rect2(22 + index * 165, 14, 163, 28), MODE_NAMES[index])
		tab.toggle_mode = true
		tab.button_group = group
		tab.add_theme_font_size_override("font_size", 14)
		tab.add_theme_font_override("font", _bold)
		var idle := UI.panel_style(Color.TRANSPARENT, Color.TRANSPARENT, 7)
		tab.add_theme_stylebox_override("normal", idle)
		tab.add_theme_stylebox_override("hover", UI.panel_style(Color("#1d4257"), Color.TRANSPARENT, 7))
		var selected := UI.panel_style(Color("#2c5361"), GOLD, 7)
		selected.set_border_width_all(2)
		tab.add_theme_stylebox_override("pressed", selected)
		tab.add_theme_stylebox_override("hover_pressed", selected)
		var focus := UI.panel_style(Color.TRANSPARENT, CREAM, 7)
		focus.set_border_width_all(2)
		tab.add_theme_stylebox_override("focus", focus)
		tab.add_theme_color_override("font_color", PALE)
		tab.add_theme_color_override("font_pressed_color", CREAM)
		tab.add_theme_color_override("font_hover_pressed_color", CREAM)
		tab.pressed.connect(_select_mode.bind(index))
		mode_buttons.append(tab)


func _select_mode(value: int) -> void:
	mode = value as Mode
	for index in range(mode_buttons.size()):
		mode_buttons[index].set_pressed_no_signal(index == mode)
	play_button.text = PLAY_LABELS[mode]
	hint_label.text = HINTS[mode]
	items_toggle.visible = mode == Mode.DUEL
	_select_map(selected_map)


func _set_duel_items(enabled: bool) -> void:
	duel_items_enabled = enabled
	items_toggle.text = "Đạo cụ trận · %s" % ("Bật" if enabled else "Tắt")


func _add_map(parent: Control, map_id: Maps.Id, y: int, group: ButtonGroup) -> void:
	var card := UI.button(parent, Rect2(19, y, 334, 75), "")
	card.toggle_mode = true
	card.button_group = group
	card.set("accessibility_name", NAMES[map_id])
	card.tooltip_text = ADVICE[map_id]
	card.add_theme_stylebox_override("normal", UI.panel_style(Color("#1d4257"), Color("#517788"), 9))
	card.add_theme_stylebox_override("hover", UI.panel_style(Color("#295469"), PALE, 9))
	var selected := UI.panel_style(Color("#2c5361"), GOLD, 9)
	selected.set_border_width_all(2)
	card.add_theme_stylebox_override("pressed", selected)
	card.add_theme_stylebox_override("hover_pressed", selected)
	var focus := UI.panel_style(Color.TRANSPARENT, CREAM, 9)
	focus.set_border_width_all(3)
	card.add_theme_stylebox_override("focus", focus)
	card.pressed.connect(_select_map.bind(map_id))
	map_buttons[map_id] = card

	var preview := Control.new()
	preview.position = Vector2(8, 8)
	preview.size = Vector2(105, 59)
	preview.clip_contents = true
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(preview)
	var art: Node2D = PREVIEWS[map_id].new()
	art.scale = Vector2.ONE * (105.0 / Maps.WIDTH)
	preview.add_child(art)
	_title(card, Rect2(124, 11, 188, 28), NAMES[map_id], 18)
	_text(card, Rect2(124, 39, 199, 21), SUBTITLES[map_id], 13, PALE)
	card.draw.connect(_draw_map_marker.bind(card))


func _draw_map_marker(card: Button) -> void:
	var center := Vector2(313, 26)
	card.draw_arc(center, 8, 0, TAU, 24, GOLD if card.button_pressed else PALE, 1.4, true)
	if card.button_pressed:
		card.draw_circle(center, 4, GOLD, true, -1, true)


func _select_map(map_id: Maps.Id) -> void:
	selected_map = map_id
	for id: Maps.Id in map_buttons:
		var card: Button = map_buttons[id]
		card.set_pressed_no_signal(id == map_id)
		card.queue_redraw()
	map_title.text = NAMES[map_id] if mode == Mode.DUEL else "Phòng tập  ·  %s" % NAMES[map_id]
	map_tip.text = ADVICE[map_id] if mode == Mode.DUEL else PRACTICE_ADVICE[map_id]


func _style_play() -> void:
	play_button.add_theme_font_override("font", _bold)
	play_button.add_theme_font_size_override("font_size", 22)
	for theme_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		play_button.add_theme_color_override(theme_name, Color("#233546"))
	var normal := UI.panel_style(GOLD, Color("#fff1b9"), 10)
	normal.shadow_color = Color("#101e2e")
	normal.shadow_size = 4
	normal.shadow_offset = Vector2(0, 3)
	play_button.add_theme_stylebox_override("normal", normal)
	play_button.add_theme_stylebox_override("hover", UI.panel_style(Color("#ffe0a0"), CREAM, 10))
	play_button.add_theme_stylebox_override("pressed", UI.panel_style(Color("#e6a952"), GOLD, 10))
	var focus := UI.panel_style(Color.TRANSPARENT, CREAM, 10)
	focus.set_border_width_all(2)
	focus.set_expand_margin_all(3)
	play_button.add_theme_stylebox_override("focus", focus)


func _start_match() -> void:
	var arena: Node = ARENAS[selected_map].instantiate()
	arena.practice = mode == Mode.PRACTICE
	arena.duel_items_enabled = duel_items_enabled
	get_tree().change_scene_to_node(arena)


func _return_to_lobby() -> void:
	get_tree().change_scene_to_file(LOBBY)


func _draw_home_icon() -> void:
	var c := Vector2(22, 18)
	back_button.draw_polyline(PackedVector2Array([c + Vector2(-8, 0), c + Vector2(0, -7), c + Vector2(8, 0)]), GOLD, 2, true)
	back_button.draw_polyline(PackedVector2Array([c + Vector2(-5, -1), c + Vector2(-5, 7), c + Vector2(5, 7),
		c + Vector2(5, -1)]), GOLD, 2, true)


func _plate(bounds: Rect2, fill: Color, border: Color) -> Panel:
	var panel := UI.panel(self, bounds, fill)
	var style := UI.panel_style(fill, border, 18)
	style.shadow_color = Color("#122535", 0.45)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 5)
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _title(parent: Control, bounds: Rect2, value: String, font_size: int) -> Label:
	var label := _text(parent, bounds, value, font_size, CREAM)
	label.add_theme_font_override("font", _bold)
	return label


func _text(parent: Control, bounds: Rect2, value: String, font_size: int, color: Color) -> Label:
	return UI.label(parent, bounds, value, font_size, color)


func _draw() -> void:
	draw_texture_rect(BACKDROP, Rect2(0, 0, Maps.WIDTH, Maps.HEIGHT), false)
	draw_polygon(
		PackedVector2Array([Vector2.ZERO, Vector2(638, 0), Vector2(638, 94), Vector2(0, 94)]),
		PackedColorArray([Color("#102e45"), Color("#102e45", 0.0),
			Color("#102e45", 0.0), Color("#102e45", 0.0)])
	)
	draw_circle(Vector2(49, 41), 17, NAVY, true, -1, true)
	draw_arc(Vector2(49, 41), 17, 0, TAU, 40, GOLD, 1.5, true)
	draw_polyline(PackedVector2Array([Vector2(40, 46), Vector2(45, 37), Vector2(50, 34),
		Vector2(55, 36), Vector2(59, 42)]), GOLD, 2, true)
	draw_circle(Vector2(59, 42), 2.5, CREAM, true, -1, true)
