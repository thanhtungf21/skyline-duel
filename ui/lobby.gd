extends Control

## Main lobby: an illustrated sky-island town. Each building is an entry point.
## Areas that are not built yet stay visible but disabled.

const UI = preload("res://ui/duel_ui.gd")
const ROOM = preload("res://ui/hub.tscn")
const ART = preload("res://art/lobby_island.webp")

enum State { PRIMARY, OPEN, LOCKED }

const INK := Color("#3a2747")
const CREAM := Color("#fff4da")
const GOLD := Color("#ffcc5c")
const PALE := Color("#c8d2da")
const LOCKED_FILL := Color("#2c3346", 0.86)
const LOCKED_EDGE := Color("#8fa1ad")

## id, title, subtitle, hotspot rect, sign centre, state, room mode (-1 when locked), tooltip
const AREAS := [
	["duel", "Sân đấu", "1v1 cùng máy  ·  Vào ngay", Rect2(380, 140, 260, 200), Vector2(510, 122),
		State.PRIMARY, 0, "Mở phòng chọn sân để đấu 1v1 trên cùng thiết bị"],
	["practice", "Phòng tập", "Bắn bia  ·  Vào ngay", Rect2(50, 150, 190, 140), Vector2(140, 136),
		State.OPEN, 1, "Bắn bia liên tục, xem lại quỹ đạo phát trước"],
	["ranking", "Tháp xếp hạng", "Sắp có", Rect2(250, 0, 110, 145), Vector2(305, 160),
		State.LOCKED, -1, "Xếp hạng mở sau khi có đấu mạng ổn định"],
	["online", "Bến khinh khí cầu", "Đấu mạng  ·  Sắp có", Rect2(675, 60, 263, 150), Vector2(712, 64),
		State.LOCKED, -1, "Đấu mạng bằng mã phòng ở mốc SD-06"],
	["quests", "Bảng nhiệm vụ", "Sắp có", Rect2(292, 228, 86, 95), Vector2(340, 222),
		State.LOCKED, -1, "Nhiệm vụ và tiến trình mở sau PvP 1v1"],
	["forge", "Xưởng trang bị", "Sắp có", Rect2(762, 215, 170, 125), Vector2(850, 210),
		State.LOCKED, -1, "Trang bị mở sau khi có dữ liệu cân bằng"],
	["team", "Đấu đội 2v2", "Sắp có", Rect2(552, 360, 135, 95), Vector2(620, 356),
		State.LOCKED, -1, "Đấu đội mở sau xếp hạng"],
]
const TOOLBAR := ["Hướng dẫn", "Lịch sử", "Túi đồ", "Bạn bè", "Cài đặt"]

var area_buttons := {}
var signs := {}
var highlighted := ""
var _bold := FontVariation.new()


func _ready() -> void:
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.9
	for area: Array in AREAS:
		_add_area(area)
	_add_logo()
	_add_guest()
	_add_chat()
	_add_toolbar()
	area_buttons["duel"].grab_focus()


func _add_area(area: Array) -> void:
	var id: String = area[0]
	var state: State = area[5]
	var button := Button.new()
	button.flat = true
	button.position = area[3].position
	button.size = area[3].size
	button.tooltip_text = area[7]
	button.set("accessibility_name", "%s. %s" % [area[1], area[2]])
	var empty := StyleBoxEmpty.new()
	for style in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		button.add_theme_stylebox_override(style, empty)
	button.disabled = state == State.LOCKED
	if state == State.LOCKED:
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
	else:
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_open_room.bind(area[6]))
		button.mouse_entered.connect(_set_highlight.bind(id))
		button.focus_entered.connect(_set_highlight.bind(id))
		button.mouse_exited.connect(_clear_highlight.bind(id))
		button.focus_exited.connect(_clear_highlight.bind(id))
	add_child(button)
	area_buttons[id] = button
	signs[id] = _add_sign(area)


func _add_sign(area: Array) -> Control:
	var state: State = area[5]
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = area[4]
	add_child(holder)
	var title := Label.new()
	title.text = area[1]
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_override("font", _bold)
	match state:
		State.PRIMARY:
			_style_title(title, 30, Color("#ffd65c"), Color("#5a2a12"), 10)
		State.OPEN:
			_style_title(title, 21, Color.WHITE, Color("#17544c"), 8)
		State.LOCKED:
			_style_title(title, 14, Color("#e6ecf0"), Color.TRANSPARENT, 0)
	holder.add_child(title)
	var width := title.get_minimum_size().x
	if state == State.LOCKED:
		var pill := Panel.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := UI.panel_style(LOCKED_FILL, LOCKED_EDGE, 13)
		pill.add_theme_stylebox_override("panel", style)
		pill.size = Vector2(width + 40, 26)
		pill.position = Vector2(-pill.size.x / 2.0, -13)
		holder.add_child(pill)
		holder.move_child(pill, 0)
		pill.draw.connect(_draw_lock.bind(pill, Vector2(15, 14), PALE, 0.8))
		title.position = Vector2(-pill.size.x / 2.0 + 27, -11)
	else:
		title.position = Vector2(-width / 2.0, -title.get_minimum_size().y / 2.0)
	var sub := Label.new()
	sub.text = area[2]
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub.add_theme_font_override("font", _bold)
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", CREAM if state != State.LOCKED else PALE)
	var tag := Panel.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag_color := Color("#5a2a12", 0.9) if state == State.PRIMARY else (
		Color("#17544c", 0.9) if state == State.OPEN else Color("#2c3346", 0.82))
	tag.add_theme_stylebox_override("panel", UI.panel_style(tag_color, Color.TRANSPARENT, 8))
	var sub_size := sub.get_minimum_size()
	tag.size = Vector2(sub_size.x + 16, 17)
	var below := 26.0 if state == State.PRIMARY else (24.0 if state == State.OPEN else 16.0)
	tag.position = Vector2(-tag.size.x / 2.0, below)
	sub.position = Vector2(8, (17 - sub_size.y) / 2.0)
	tag.add_child(sub)
	holder.add_child(tag)
	holder.pivot_offset = Vector2.ZERO
	return holder


func _style_title(label: Label, font_size: int, color: Color, outline: Color, outline_size: int) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if outline_size > 0:
		label.add_theme_color_override("font_outline_color", outline)
		label.add_theme_constant_override("outline_size", outline_size)
		label.add_theme_color_override("font_shadow_color", Color(outline, 0.6))
		label.add_theme_constant_override("shadow_offset_y", 2)


func _set_highlight(id: String) -> void:
	highlighted = id
	var sign: Control = signs[id]
	create_tween().tween_property(sign, "scale", Vector2.ONE * 1.08, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	queue_redraw()


func _clear_highlight(id: String) -> void:
	var button: Button = area_buttons[id]
	if button.has_focus() or button.is_hovered():
		return
	create_tween().tween_property(signs[id], "scale", Vector2.ONE, 0.1)
	if highlighted == id:
		highlighted = ""
	queue_redraw()


func _open_room(mode: int) -> void:
	var room: Control = ROOM.instantiate()
	room.mode = mode
	get_tree().change_scene_to_node(room)


func _add_logo() -> void:
	var plate := _frame(Rect2(10, 8, 214, 52), 16)
	plate.draw.connect(func() -> void:
		plate.draw_circle(Vector2(26, 26), 15, Color("#142f44"), true, -1, true)
		plate.draw_arc(Vector2(26, 26), 15, 0, TAU, 32, INK, 2, true)
		plate.draw_polyline(PackedVector2Array([Vector2(18, 31), Vector2(23, 22), Vector2(28, 19),
			Vector2(33, 21), Vector2(37, 27)]), GOLD, 2.2, true)
	)
	var title := UI.label(plate, Rect2(50, 9, 160, 34), "Skyline Duel", 21, Color.WHITE)
	_style_title(title, 21, Color.WHITE, INK, 6)
	title.add_theme_font_override("font", _bold)
	var channel := UI.panel(self, Rect2(14, 64, 162, 22), Color("#3a2747", 0.8))
	channel.add_theme_stylebox_override("panel", UI.panel_style(Color("#3a2747", 0.8), Color.TRANSPARENT, 11))
	UI.label(channel, Rect2(12, 2, 150, 18), "Đảo Bến Mây  ·  Kênh 1", 12, CREAM)


func _add_guest() -> void:
	var chip := _frame(Rect2(770, 8, 180, 48), 24)
	chip.draw.connect(func() -> void:
		chip.draw_circle(Vector2(26, 24), 16, Color("#bdeefc"), true, -1, true)
		chip.draw_arc(Vector2(26, 24), 16, 0, TAU, 32, INK, 2, true)
		chip.draw_circle(Vector2(26, 20), 6, Color("#ffe0c4"), true, -1, true)
		chip.draw_circle(Vector2(26, 34), 8, UI.P1, true, -1, true)
	)
	var name_label := UI.label(chip, Rect2(50, 6, 120, 20), "Khách", 15, INK)
	name_label.add_theme_font_override("font", _bold)
	UI.label(chip, Rect2(50, 25, 125, 16), "Chưa có tài khoản", 11, Color("#7a5a3a"))


func _add_chat() -> void:
	var panel := _frame(Rect2(8, 384, 286, 148), 14)
	var tabs := ["Kênh chung", "Đội", "Riêng"]
	for index in range(tabs.size()):
		var tab := UI.button(panel, Rect2(10 + index * 88, 9, 82, 22), tabs[index])
		tab.disabled = true
		tab.focus_mode = Control.FOCUS_NONE
		tab.add_theme_font_size_override("font_size", 12)
		tab.tooltip_text = "Trò chuyện mở cùng Đấu mạng"
	var body := UI.panel(panel, Rect2(10, 36, 266, 74), Color("#fff8ea"))
	body.add_theme_stylebox_override("panel", UI.panel_style(Color("#fff8ea"), Color("#d39a55"), 8))
	body.draw.connect(_draw_lock.bind(body, Vector2(133, 22), Color("#8a7a9a"), 1.0))
	var note := UI.label(body, Rect2(0, 36, 266, 18), "Trò chuyện mở cùng Đấu mạng", 13, INK)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_override("font", _bold)
	var hint := UI.label(body, Rect2(0, 54, 266, 16), "Bản hiện tại chơi chung một máy", 11, Color("#8a6a46"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var input := LineEdit.new()
	input.position = Vector2(10, 116)
	input.size = Vector2(266, 24)
	input.placeholder_text = "Nhập tin nhắn…"
	input.editable = false
	input.focus_mode = Control.FOCUS_NONE
	input.add_theme_font_size_override("font_size", 11)
	panel.add_child(input)


func _add_toolbar() -> void:
	var bar := _frame(Rect2(446, 484, 506, 50), 16)
	for index in range(TOOLBAR.size()):
		var item := UI.button(bar, Rect2(10 + index * 98, 7, 92, 36), "     " + TOOLBAR[index])
		item.disabled = true
		item.focus_mode = Control.FOCUS_NONE
		item.add_theme_font_size_override("font_size", 12)
		item.tooltip_text = "%s · Sắp có" % TOOLBAR[index]
		item.draw.connect(_draw_lock.bind(item, Vector2(16, 18), PALE, 0.7))


func _frame(bounds: Rect2, radius: int) -> Panel:
	var panel := Panel.new()
	panel.position = bounds.position
	panel.size = bounds.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := UI.panel_style(Color("#fff1d6"), INK, radius)
	style.set_border_width_all(2)
	style.shadow_color = Color("#1a1030", 0.35)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 3)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	return panel


func _draw_lock(target: CanvasItem, center: Vector2, color: Color, scale_factor: float) -> void:
	var s := scale_factor
	target.draw_arc(center + Vector2(0, -3) * s, 4.5 * s, PI, TAU, 12, color, 1.8 * s, true)
	target.draw_rect(Rect2(center + Vector2(-5.5, -2) * s, Vector2(11, 8.5) * s), color)


func _draw() -> void:
	draw_texture_rect(ART, Rect2(Vector2.ZERO, size if size != Vector2.ZERO else Vector2(960, 540)), false)
	if highlighted == "":
		return
	for area: Array in AREAS:
		if area[0] != highlighted:
			continue
		var bounds: Rect2 = area[3]
		var center := bounds.get_center()
		var radius := bounds.size * 0.55
		draw_set_transform(center, 0.0, Vector2(1.0, radius.y / radius.x))
		draw_circle(Vector2.ZERO, radius.x, Color(1.0, 0.86, 0.45, 0.16), true, -1, true)
		draw_arc(Vector2.ZERO, radius.x, 0, TAU, 64, Color(1.0, 0.9, 0.55, 0.85), 3.0, true)
		draw_set_transform(Vector2.ZERO)
