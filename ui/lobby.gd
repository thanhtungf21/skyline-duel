extends Control

const UI = preload("res://ui/duel_ui.gd")
const S = preload("res://ui/player_ui.gd")
const ROOM = preload("res://ui/hub.tscn")
const PlayerMenu = preload("res://ui/player_menu.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const DECK = preload("res://art/lobby_deck.webp")
const ENTRY_ART := [preload("res://art/lobby_duel.webp"), preload("res://art/lobby_practice.webp")]
const GOLD := Color("#d69743")
const PARCHMENT := Color("#fff1d9")

var area_buttons := {}
var _rig: Rig
var player_menu: PlayerMenu


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_rig = Rig.new(Catalog.fitting_look(Profile.loadout(Profile.load_profile())), UI.P1)
	var duel := _add_entry("duel", "Đấu 1v1", "Hai người trên cùng máy", "Vào phòng", 0)
	var practice := _add_entry("practice", "Phòng tập", "Tập góc và lực", "Vào tập", 1)
	for property in ["focus_neighbor_right", "focus_neighbor_bottom", "focus_next"]:
		duel.set(property, duel.get_path_to(practice))
	for property in ["focus_neighbor_left", "focus_neighbor_top", "focus_previous"]:
		practice.set(property, practice.get_path_to(duel))
	player_menu = PlayerMenu.new()
	player_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player_menu.profile_changed.connect(_refresh_loadout)
	player_menu.page_changed.connect(_menu_page_changed)
	add_child(player_menu)
	duel.focus_previous = duel.get_path_to(player_menu.toolbar.settings)
	practice.focus_next = practice.get_path_to(player_menu.identity)
	player_menu.identity.focus_previous = player_menu.identity.get_path_to(practice)
	duel.grab_focus()


func _process(delta: float) -> void:
	if player_menu.current_page == "home":
		_rig.advance(delta)
		queue_redraw()


func _add_entry(id: String, title: String, subtitle: String, action: String, mode: int) -> Button:
	var card := S.button(self, Rect2(454, 91 + mode * 171, 479, 159), "", PARCHMENT, S.INK, GOLD)
	card.name = title
	card.set("accessibility_name", title + " · " + action)
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed"]:
		var fill := PARCHMENT if state == "normal" else PARCHMENT.lightened(0.13)
		var edge := GOLD if mode == 0 else Color("#d6bf99")
		var style := UI.panel_style(fill, edge, 18)
		style.set_border_width_all(4)
		style.shadow_color = Color("#192b4255")
		style.shadow_size = 4
		style.shadow_offset = Vector2(0, 3)
		card.add_theme_stylebox_override(state, style)
	var focus := UI.panel_style(Color.TRANSPARENT, S.WHITE, 18)
	focus.set_border_width_all(2)
	focus.set_expand_margin_all(3)
	card.add_theme_stylebox_override("focus", focus)
	var image := S.item_image(card, Rect2(12, 11, 218, 137))
	image.texture = ENTRY_ART[mode]
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	S.heading(card, Rect2(247, 13, 218, 47), title, 29)
	S.label(card, Rect2(249, 58, 217, 28), subtitle, 15, S.MUTED)
	var call_to_action := S.panel(card, Rect2(248, 96, 214, 43),
		Color("#ffc55e") if mode == 0 else Color("#17575a"), GOLD if mode == 0 else S.TEAL, 11)
	call_to_action.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := S.heading(call_to_action, Rect2(0, 0, 214, 43), action + "  ›", 21)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", S.INK if mode == 0 else S.WHITE)
	card.pressed.connect(_open_room.bind(mode))
	area_buttons[id] = card
	return card


func _refresh_loadout(profile: Dictionary) -> void:
	_rig.loadout = Catalog.fitting_look(Profile.loadout(profile))


func _menu_page_changed(page: String) -> void:
	var on_island := page in ["home", "person"]
	for id in area_buttons:
		area_buttons[id].visible = on_island
		area_buttons[id].disabled = not on_island
	if page == "home":
		area_buttons.duel.grab_focus()
	queue_redraw()


func _open_room(mode: int) -> void:
	var room: Control = ROOM.instantiate()
	room.mode = mode
	get_tree().change_scene_to_node(room)


func _draw() -> void:
	draw_texture_rect(DECK, Rect2(Vector2.ZERO, size), false)
	if player_menu.current_page == "home":
		var feet := Vector2(224, 346)
		draw_set_transform(feet, 0.0, Vector2(1.0, 0.25))
		draw_circle(Vector2.ZERO, 50, Color("#3e281d58"), true, -1, true)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_rig.draw(self, feet, 1.0, 26.0, 4.40, {"front": true, "hide_shadow": true})
