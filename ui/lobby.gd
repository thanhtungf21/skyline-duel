extends Control

const UI = preload("res://ui/duel_ui.gd")
const ROOM = preload("res://ui/hub.tscn")
const PlayerMenu = preload("res://ui/player_menu.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Profile = preload("res://equipment/profile.gd")
const ART = preload("res://art/lobby_chibi.webp")

const CREAM := Color("#fff2d9")
const PINE := Color("#304d3e")
const CLAY := Color("#98472e")

var area_buttons := {}
var _bold := FontVariation.new()
var _loadout: Dictionary
var _rig: Rig
var player_menu: PlayerMenu


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_loadout = Profile.loadout(Profile.load_profile())
	_rig = Rig.new(_loadout, UI.P1)
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.65

	var duel := _add_entry("duel", "Sân đấu", "Hai người · 1v1", Vector2(513, 322), 0)
	var practice := _add_entry("practice", "Phòng tập", "Tập góc và lực", Vector2(738, 307), 1)
	duel.focus_neighbor_right = duel.get_path_to(practice)
	practice.focus_neighbor_left = practice.get_path_to(duel)
	duel.focus_neighbor_bottom = duel.focus_neighbor_right
	practice.focus_neighbor_top = practice.focus_neighbor_left
	duel.focus_next = duel.get_path_to(practice)
	practice.focus_previous = practice.get_path_to(duel)
	player_menu = PlayerMenu.new()
	player_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player_menu.profile_changed.connect(_refresh_loadout)
	player_menu.page_changed.connect(_menu_page_changed)
	player_menu.duel_requested.connect(_open_room.bind(0))
	add_child(player_menu)
	duel.focus_previous = duel.get_path_to(player_menu.toolbar.settings)
	practice.focus_next = practice.get_path_to(player_menu.identity)
	player_menu.identity.focus_previous = player_menu.identity.get_path_to(practice)
	duel.grab_focus()


func _process(delta: float) -> void:
	_rig.advance(delta)
	queue_redraw()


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


func _refresh_loadout(profile: Dictionary) -> void:
	_loadout = Profile.loadout(profile)
	_rig.loadout = _loadout


func _menu_page_changed(page: String) -> void:
	var on_island := page in ["home", "person"]
	for id in ["duel", "practice"]:
		area_buttons[id].visible = on_island
		area_buttons[id].disabled = not on_island
	if page == "home":
		area_buttons.duel.grab_focus()


func _open_room(mode: int) -> void:
	var room: Control = ROOM.instantiate()
	room.mode = mode
	get_tree().change_scene_to_node(room)


func _draw() -> void:
	draw_texture_rect(ART, Rect2(Vector2.ZERO, size), false)
	if player_menu.current_page == "home":
		draw_circle(Vector2(208, 323), 96, Color("#dceadd", 0.68), true, -1.0, true)
		_rig.draw(self, Vector2(210, 409), 1.0, 38.0, 2.9)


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
