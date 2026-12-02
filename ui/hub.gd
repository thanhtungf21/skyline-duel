extends Control

const UI = preload("res://ui/duel_ui.gd")
const Maps = preload("res://battle/duel_map.gd")
const BACKDROP = preload("res://art/skyport.webp")
const ARENAS := ["res://battle/arena.tscn", "res://battle/skyport.tscn"]
const PREVIEWS := [preload("res://battle/rooftop_art.gd"), preload("res://battle/skyport_art.gd")]
const NAMES := ["Mái nhà hoàng hôn", "Bến Mây"]
const SUBTITLES := ["Sân phẳng · Chướng ngại thấp", "Bệ nâng · Tháp chắn cao"]
const ADVICE := [
	"Hai vị trí ngang mặt mái. Canh lực để vượt qua cụm thông gió ở giữa sân.",
	"Hai bệ đối xứng nâng người chơi. Tăng góc để đưa đạn qua đỉnh tháp, rồi chỉnh lực theo gió."
]
const NAVY := Color("#142f44")
const CREAM := Color("#fff4da")
const GOLD := Color("#ffcc7b")
const PALE := Color("#bfd9dc")

var play_button: Button
var map_buttons := {}
var map_title: Label
var map_tip: Label
var selected_map := Maps.Id.SKYPORT
var _bold := FontVariation.new()


func _ready() -> void:
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.75

	_title(self, Rect2(77, 19, 340, 42), "Skyline Duel", 30)
	var room := _plate(Rect2(32, 97, 372, 375), Color("#112d41", 0.98), Color("#8db5b8"))
	_text(room, Rect2(20, 15, 312, 22), "HAI NGƯỜI  /  CÙNG THIẾT BỊ", 13, GOLD)
	_title(room, Rect2(19, 36, 337, 41), "Chọn bản đồ", 31)
	var group := ButtonGroup.new()
	_add_map(room, Maps.Id.SKYPORT, 92, group)
	_add_map(room, Maps.Id.ROOFTOP, 176, group)

	play_button = UI.button(room, Rect2(19, 274, 334, 53), "Vào trận  →", true)
	_style_play()
	play_button.pressed.connect(_start_match)
	_text(room, Rect2(19, 337, 334, 23), "↑ ↓ Chỉnh góc   ·   Giữ và thả Space để bắn", 14, PALE)

	var briefing := _plate(Rect2(440, 367, 488, 105), Color("#112d41", 0.96), Color("#8db5b8"))
	map_title = _title(briefing, Rect2(21, 10, 443, 32), "", 24)
	map_tip = _text(briefing, Rect2(22, 46, 442, 43), "", 16, PALE)
	map_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_select_map(selected_map)
	play_button.grab_focus()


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
	map_title.text = NAMES[map_id]
	map_tip.text = ADVICE[map_id]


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
	get_tree().change_scene_to_file(ARENAS[selected_map])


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
