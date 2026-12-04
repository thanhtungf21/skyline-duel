extends Control

const UI = preload("res://ui/duel_ui.gd")
const S = preload("res://ui/player_ui.gd")
const ROOM = preload("res://ui/hub.tscn")
const PlayerMenu = preload("res://ui/player_menu.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Admin = preload("res://equipment/admin_tools.gd")
const AdminPanel = preload("res://ui/admin_panel.gd")
const DECK = preload("res://art/lobby_deck.webp")
const ENTRY_ART := [preload("res://art/lobby_duel.webp"), preload("res://art/lobby_practice.webp")]
const GOLD := Color("#d69743")
const NAVY := Color("#142c42")

var area_buttons := {}
var _rig: Rig
var player_menu: PlayerMenu
var character_panel: Panel
var portrait: Panel
## Debug-only admin panel (SD-14), created on the first Ctrl+Shift+D.
var admin_panel: AdminPanel


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_rig = Rig.new(Catalog.fitting_look(Catalog.demo_loadout(Profile.loadout(Profile.load_profile()))), UI.P1)
	character_panel = S.panel(self, Rect2(26, 80, 254, 368), NAVY, GOLD, 17)
	portrait = S.panel(character_panel, Rect2(14, 58, 226, 237), Color("#23465a"), Color("#537082"), 12)
	portrait.clip_contents = true
	portrait.draw.connect(_draw_avatar)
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
		portrait.queue_redraw()


func _add_entry(id: String, title: String, subtitle: String, action: String, mode: int) -> Button:
	var bounds := Rect2(299, 80, 370, 368) if mode == 0 else Rect2(685, 80, 249, 368)
	var card := S.button(self, bounds, "", NAVY, S.WHITE, GOLD)
	card.name = title
	card.set("accessibility_name", title + " · " + action)
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed"]:
		var fill := NAVY if state == "normal" else NAVY.lightened(0.13)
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
	var width := bounds.size.x
	var image := S.item_image(card, Rect2(9, 9, width - 18, 211))
	image.texture = ENTRY_ART[mode]
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var heading := S.heading(card, Rect2(12, 228, width - 24, 41), title, 27)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", S.WHITE)
	var description := S.label(card, Rect2(9, 271, width - 18, 31), subtitle, 15, S.WHITE)
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var call_to_action := S.panel(card, Rect2(16, 315, width - 32, 37),
		Color("#ffc55e") if mode == 0 else Color("#23465a"), GOLD if mode == 0 else Color("#537082"), 8)
	var label := S.heading(call_to_action, Rect2(0, 0, call_to_action.size.x, 37), action, 17)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", S.INK if mode == 0 else S.WHITE)
	card.pressed.connect(_open_room.bind(mode))
	area_buttons[id] = card
	return card


func _unhandled_key_input(event: InputEvent) -> void:
	if not Admin.enabled() or not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_D and event.ctrl_pressed and event.shift_pressed:
		toggle_admin()
		get_viewport().set_input_as_handled()


func toggle_admin() -> void:
	if not Admin.enabled():
		return
	if admin_panel == null:
		admin_panel = AdminPanel.new()
		admin_panel.profile_edited.connect(func() -> void: player_menu._accept_profile(Profile.load_profile()))
		add_child(admin_panel)
		admin_panel.hide()
	if admin_panel.visible:
		admin_panel.close()
	else:
		admin_panel.open()


func _refresh_loadout(profile: Dictionary) -> void:
	_rig.loadout = Catalog.fitting_look(Catalog.demo_loadout(Profile.loadout(profile)))


func _menu_page_changed(page: String) -> void:
	var on_island := page in ["home", "person"]
	character_panel.visible = page == "home"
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


func _draw_avatar() -> void:
	S.stage(portrait, Vector2(113, 157), 78)
	_rig.draw(portrait, Vector2(113, 200), 1.0, 26.0, 3.65, {"front": true, "hide_shadow": true})


func _draw() -> void:
	draw_texture_rect(DECK, Rect2(Vector2.ZERO, size), false)
