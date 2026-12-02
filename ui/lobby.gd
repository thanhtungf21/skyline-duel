extends Control

const UI = preload("res://ui/duel_ui.gd")
const ROOM = preload("res://ui/hub.tscn")
const EQUIPMENT = preload("res://ui/equipment.tscn")
const Rig = preload("res://equipment/avatar_rig.gd")
const Profile = preload("res://equipment/profile.gd")
const ART = preload("res://art/lobby_chibi.webp")
const SERIF = preload("res://art/fonts/NotoSerif-Bold.ttf")

const CREAM := Color("#fff2d9")
const PINE := Color("#304d3e")
const CLAY := Color("#98472e")
const OCHRE := Color("#dd9c47")
const MUTED := Color("#535760")
const SAGE := Color("#7f9275")
const FOOTER := Rect2(29, 483, 902, 45)
const FOOTER_AREAS := [
	["ranking", "Xếp hạng", "Xếp hạng mở sau khi có đấu mạng ổn định"],
	["online", "Đấu mạng", "Đấu mạng bằng mã phòng ở mốc SD-06"],
	["quests", "Nhiệm vụ", "Nhiệm vụ và tiến trình mở sau PvP 1v1"],
	["forge", "Trang bị", "Thay đồ cho người chơi 1"],
	["team", "Đấu đội", "Đấu đội mở sau xếp hạng"],
]

var area_buttons := {}
var _bold := FontVariation.new()
var _loadout: Dictionary


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_loadout = Profile.loadout(Profile.load_profile())
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.65

	var wordmark := UI.label(self, Rect2(96, 20, 300, 60), "Skyline Duel", 41, CLAY)
	wordmark.add_theme_font_override("font", SERIF)
	var title := UI.label(self, Rect2(36, 79, 285, 40), "Đảo Bến Mây", 25, PINE)
	title.add_theme_font_override("font", SERIF)
	var guest := UI.label(self, Rect2(852, 24, 84, 25), "Khách", 19, MUTED)
	guest.add_theme_font_override("font", _bold)
	guest.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var duel := _add_entry("duel", "Sân đấu", "Hai người · 1v1", Vector2(513, 322), 0)
	var practice := _add_entry("practice", "Phòng tập", "Tập góc và lực", Vector2(738, 307), 1)
	duel.focus_neighbor_right = duel.get_path_to(practice)
	practice.focus_neighbor_left = practice.get_path_to(duel)
	duel.focus_neighbor_bottom = duel.focus_neighbor_right
	practice.focus_neighbor_top = practice.focus_neighbor_left
	duel.focus_next = duel.get_path_to(practice)
	practice.focus_previous = practice.get_path_to(duel)
	_add_footer()
	var equipment: Button = area_buttons["forge"]
	duel.focus_previous = duel.get_path_to(equipment)
	practice.focus_next = practice.get_path_to(equipment)
	equipment.focus_previous = equipment.get_path_to(practice)
	equipment.focus_next = equipment.get_path_to(duel)
	duel.grab_focus()


func _add_entry(id: String, title: String, subtitle: String, location: Vector2, mode: int) -> Button:
	var button := Button.new()
	button.name = title
	button.position = location
	button.size = Vector2(191, 54)
	button.set("accessibility_name", title)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", _bold)
	button.add_theme_font_size_override("font_size", 26)

	var primary := mode == 0
	var ink := PINE
	var fill := Color("#ffc86d") if primary else CREAM
	var hover_fill := fill.lightened(0.28)
	var pressed_fill := fill.darkened(0.10)
	button.add_theme_stylebox_override("normal", _entry_style(fill))
	button.add_theme_stylebox_override("hover", _entry_style(hover_fill))
	button.add_theme_stylebox_override("pressed", _entry_style(pressed_fill))
	var focus := UI.panel_style(Color.TRANSPARENT, CLAY, 7)
	focus.set_border_width_all(2)
	focus.set_expand_margin_all(4)
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, ink)

	var heading := UI.label(button, Rect2(40, 3, 130, 25), title, 18, ink)
	heading.add_theme_font_override("font", _bold)
	UI.label(button, Rect2(40, 28, 130, 19), subtitle, 12, ink)
	button.draw.connect(_draw_entry.bind(button, ink, primary))
	button.pressed.connect(_open_room.bind(mode))
	add_child(button)
	area_buttons[id] = button
	return button


func _entry_style(fill: Color) -> StyleBoxFlat:
	var style := UI.panel_style(fill, PINE, 6)
	style.set_border_width_all(2)
	style.content_margin_left = 26
	style.content_margin_right = 44
	return style


func _add_footer() -> void:
	var width := FOOTER.size.x / FOOTER_AREAS.size()
	for index in range(FOOTER_AREAS.size()):
		var area: Array = FOOTER_AREAS[index]
		var button := Button.new()
		button.position = FOOTER.position + Vector2(index * width, 1)
		button.size = Vector2(width, FOOTER.size.y - 1)
		button.text = area[1]
		button.tooltip_text = area[2]
		button.add_theme_font_override("font", _bold)
		button.add_theme_font_size_override("font_size", 15)
		add_child(button)
		area_buttons[area[0]] = button
		if area[0] == "forge":
			button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			button.add_theme_stylebox_override("normal", UI.panel_style(Color("#d1eadc"), SAGE, 8))
			button.add_theme_stylebox_override("hover", UI.panel_style(CREAM, SAGE, 8))
			button.add_theme_stylebox_override("pressed", UI.panel_style(SAGE, PINE, 8))
			var focus := UI.panel_style(Color.TRANSPARENT, PINE, 8)
			focus.set_border_width_all(2)
			button.add_theme_stylebox_override("focus", focus)
			for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
				button.add_theme_color_override(state, PINE)
			button.pressed.connect(func() -> void: get_tree().change_scene_to_packed(EQUIPMENT))
			continue
		button.set("accessibility_name", "%s. Đang khóa" % button.text)
		button.disabled = true
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_color_override("font_disabled_color", MUTED)
		var background := StyleBoxEmpty.new()
		background.content_margin_left = 22
		button.add_theme_stylebox_override("disabled", background)
		button.draw.connect(_draw_lock.bind(button))


func _open_room(mode: int) -> void:
	var room: Control = ROOM.instantiate()
	room.mode = mode
	get_tree().change_scene_to_node(room)


func _draw() -> void:
	draw_texture_rect(ART, Rect2(Vector2.ZERO, size), false)
	draw_circle(Vector2(208, 323), 96, Color("#dceadd", 0.68), true, -1.0, true)
	Rig.draw_avatar(self, Vector2(210, 409), UI.P1, _loadout, 1.0, 38.0, 2.9)
	var sun := Vector2(61, 49)
	draw_arc(sun, 22, PI, TAU, 32, OCHRE, 6, true)
	var cloud := PackedVector2Array([Vector2(24, 69), Vector2(33, 60), Vector2(47, 57),
		Vector2(53, 65), Vector2(76, 61), Vector2(88, 61), Vector2(84, 69)])
	draw_colored_polygon(cloud, SAGE)
	draw_circle(Vector2(62, 57), 14, SAGE, true, -1, true)
	draw_circle(Vector2(80, 60), 9, SAGE, true, -1, true)
	draw_line(Vector2(37, 123), Vector2(97, 123), OCHRE, 3, true)
	draw_line(FOOTER.position, Vector2(FOOTER.end.x, FOOTER.position.y), MUTED, 1, true)
	var column := FOOTER.size.x / FOOTER_AREAS.size()
	for index in range(1, FOOTER_AREAS.size()):
		var x := FOOTER.position.x + column * index
		draw_line(Vector2(x, 498), Vector2(x, 513), Color(MUTED, 0.7), 1, true)


func _draw_entry(button: Button, color: Color, duel: bool) -> void:
	var center := Vector2(22, 27)
	button.draw_circle(center, 13, PINE, true, -1, true)
	if duel:
		button.draw_arc(center + Vector2(0, 3), 7, PI, TAU, 18, CREAM, 2, true)
		button.draw_polyline(PackedVector2Array([center + Vector2(-7, 3), center + Vector2(-7, 7),
			center + Vector2(7, 7), center + Vector2(7, 3)]), CREAM, 2, true)
	else:
		for radius in [7, 4]:
			button.draw_arc(center, radius, 0, TAU, 18, CREAM, 1, true)
	var tip := Vector2(button.size.x - 13, button.size.y * 0.5)
	button.draw_polyline(PackedVector2Array([tip + Vector2(-5, -5), tip, tip + Vector2(-5, 5)]), color, 2, true)


func _draw_lock(button: Button) -> void:
	var text_width := _bold.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var center := Vector2((button.size.x - text_width - 13) * 0.5, button.size.y * 0.5)
	button.draw_arc(center - Vector2(0, 3), 4, PI, TAU, 12, MUTED, 1.8, true)
	button.draw_style_box(UI.panel_style(MUTED, MUTED, 2),
		Rect2(center - Vector2(6, 2), Vector2(12, 10)))
