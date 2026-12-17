extends Control
## Floating-island map lobby (SD-02, gate B round 2 approved 2026-12-07). Nine buildings sit on
## one painted island; ui/feature_gate.gd decides which are open, the rest show a lock and a "Sắp có"
## card. Shapes live in ui/lobby_map.json (960×540 frame), building cut-outs in art/lobby_map/.

const ROOM = preload("res://ui/hub.tscn")
const PlayerMenu = preload("res://ui/player_menu.gd")
const Admin = preload("res://equipment/admin_tools.gd")
const Profile = preload("res://equipment/profile.gd")
const AdminPanel = preload("res://ui/admin_panel.gd")
const Hud = preload("res://ui/lobby_hud.gd")
const Gate = preload("res://ui/feature_gate.gd")
const MAP = preload("res://art/lobby_map.webp")
const EFFECT = preload("res://ui/lobby_building.gdshader")
const Motion = preload("res://ui/lobby_motion.gd")
const DATA_PATH := "res://ui/lobby_map.json"
const FRAME := Rect2(0, 0, 960, 540)
const LABEL_SIZE := 20
## Brief §2 reserved zones plus the fountain; hover cards never cover them.
const RESERVED := [Rect2(0, 0, 960, 49), Rect2(0, 49, 288, 43), Rect2(864, 81, 96, 351),
	Rect2(0, 474, 960, 66), Rect2(394, 250, 158, 80)]
## Map building id → area_buttons key. The arena keeps the old "duel" key.
const KEYS := {"arena": "duel"}


class Building extends Button:
	var shape := PackedVector2Array()  # local to the button
	var tag := Rect2()                 # label rect, local to the button

	func _has_point(point: Vector2) -> bool:
		return tag.has_point(point) or Geometry2D.is_point_in_polygon(point, shape)


var area_buttons := {}
var quick_duel: Button
var player_menu: PlayerMenu
var hint: Panel
## Debug-only admin panel (SD-14), created on the first Ctrl+Shift+D.
var admin_panel: AdminPanel
## Debug-only pill in the top bar that opens the admin panel; null in release builds.
var admin_button: Button
var _info := {}   # key → {data, layer, label, bounds, shape, tag}
var _layers: Control  # building cut-outs, all below every label


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	add_child(Motion.new())
	_layers = Control.new()
	_layers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layers)
	for entry: Dictionary in data.buildings:
		entry.open = Gate.building_open(entry.id)
		_add_building(entry, data)
	_link_focus()
	quick_duel = _add_quick_duel()
	_breathe(quick_duel)
	hint = Hud.hint_card(self)
	player_menu = PlayerMenu.new()
	player_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player_menu.page_changed.connect(_menu_page_changed)
	add_child(player_menu)
	if Admin.enabled():
		admin_button = _add_admin_button()
	var duel: Button = area_buttons.duel
	duel.focus_previous = duel.get_path_to(player_menu.toolbar.settings)
	var last: Button = area_buttons.hall_of_fame
	last.focus_next = last.get_path_to(quick_duel)
	quick_duel.focus_previous = quick_duel.get_path_to(last)
	quick_duel.focus_next = quick_duel.get_path_to(player_menu.identity)
	player_menu.identity.focus_previous = player_menu.identity.get_path_to(quick_duel)
	duel.grab_focus()
	_intro()


## Labels rise 8 px and fade in one after another, then the HUD and the main button follow.
func _intro() -> void:
	var index := 0
	for key in area_buttons:
		var label: Control = _info[key].label
		var rest := label.position.y
		label.position.y = rest + 8.0
		label.modulate.a = 0.0
		var delay := 0.12 + 0.05 * index
		var tween := label.create_tween().set_parallel()
		tween.tween_property(label, "position:y", rest, 0.28).set_delay(delay) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(label, "modulate:a", 1.0, 0.2).set_delay(delay)
		index += 1
	for node: Control in [player_menu, quick_duel]:
		node.modulate.a = 0.0
		node.create_tween().tween_property(node, "modulate:a", 1.0, 0.3).set_delay(0.05)


## Slow 1.8 s pulse so the main action reads as live; the hover state still wins visually.
func _breathe(button: Control) -> void:
	button.pivot_offset = button.size * 0.5
	var tween := button.create_tween().set_loops()
	tween.tween_property(button, "scale", Vector2.ONE * 1.035, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(button, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _add_building(entry: Dictionary, data: Dictionary) -> void:
	var id: String = entry.id
	var key: String = KEYS.get(id, id)
	var open: bool = entry.open
	var points := PackedVector2Array()
	for point in entry.polygon:
		points.append(Vector2(point[0], point[1]))
	var anchor := Vector2(entry.label_anchor[0], entry.label_anchor[1])
	var width := Hud.text_width(entry.label, LABEL_SIZE) + (12 if open else 34)
	var tag := Rect2((anchor - Vector2(width * 0.5, 12)).round(), Vector2(width, 24))
	var bounds := Rect2(points[0], Vector2.ZERO)
	for point in points:
		bounds = bounds.expand(point)

	var layer := TextureRect.new()
	var rect: Array = entry.layer_rect
	layer.position = Vector2(rect[0], rect[1])
	layer.size = Vector2(rect[2], rect[3])
	layer.texture = load("res://art/lobby_map/%s.png" % id)
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var effect := ShaderMaterial.new()
	effect.shader = EFFECT
	if not open:
		effect.set_shader_parameter("saturation", data.locked_saturation)
		effect.set_shader_parameter("darken", data.locked_darken)
	_idle_motion(id, effect, layer)
	layer.material = effect
	layer.visible = not open
	_layers.add_child(layer)

	var area := bounds.merge(tag)
	var button := Building.new()
	button.position = area.position
	button.size = area.size
	button.flat = true
	button.name = entry.label
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.set("accessibility_name", "%s · %s" % [entry.label, ("%s · Vào" % entry.subtitle) if open else ("Sắp có · %s" % entry.subtitle)])
	button.tag = Rect2(tag.position - area.position, tag.size)
	var local := PackedVector2Array()
	for point in points:
		local.append(point - area.position)
	button.shape = local
	add_child(button)
	var text_rect := Rect2(button.tag.position + Vector2(0 if open else 22, -2), button.tag.size - Vector2(0 if open else 22, -4))
	var label := Hud.outlined(button, text_rect, entry.label, LABEL_SIZE, Hud.CREAM if open else Hud.MUTED)
	if not open:
		button.draw.connect(func() -> void: Hud.lock_badge(button, Vector2(button.tag.position.x + 11, button.tag.get_center().y), 9.5))
	for signal_name in ["mouse_entered", "mouse_exited", "focus_entered", "focus_exited"]:
		button.connect(signal_name, _refresh.bind(key))
	button.pressed.connect(_activate.bind(key))
	area_buttons[key] = button
	_info[key] = {"data": entry, "layer": layer, "label": label, "bounds": bounds, "shape": points, "tag": tag}


## Arrow keys move to the nearest building in that direction; Tab walks the ring below.
func _link_focus() -> void:
	var ring := ["duel", "practice", "forge", "market", "team_arena", "wind_cave", "airship_dock", "wind_academy", "hall_of_fame"]
	for index in ring.size():
		var button: Button = area_buttons[ring[index]]
		var next: Button = area_buttons[ring[(index + 1) % ring.size()]]
		button.focus_next = button.get_path_to(next)
		next.focus_previous = next.get_path_to(button)
	var sides := {"focus_neighbor_left": Vector2.LEFT, "focus_neighbor_right": Vector2.RIGHT,
		"focus_neighbor_top": Vector2.UP, "focus_neighbor_bottom": Vector2.DOWN}
	for key in area_buttons:
		var from: Vector2 = _info[key].bounds.get_center()
		for property in sides:
			var best := ""
			var best_score := INF
			for other in area_buttons:
				if other == key:
					continue
				var offset: Vector2 = _info[other].bounds.get_center() - from
				var along: float = offset.dot(sides[property])
				if along <= 0.0 or absf(offset.angle_to(sides[property])) > deg_to_rad(65):
					continue
				var score := offset.length() * (1.0 + 2.0 * absf(sin(offset.angle_to(sides[property]))))
				if score < best_score:
					best = other
					best_score = score
			if best != "":
				area_buttons[key].set(property, area_buttons[key].get_path_to(area_buttons[best]))


func _add_quick_duel() -> Button:
	var button := Hud.bare_button(self, Rect2(14, 472, 172, 50), "Đấu ngay · Đấu 1v1")
	var label := Hud.outlined(button, Rect2(56, 2, 104, 46), "Đấu ngay", 22, Color.WHITE)
	button.draw.connect(func() -> void:
		var hot := Hud.is_hot(button)
		var pill := Rect2(Vector2(0, 0 if hot else 2), Vector2(172, 46))
		button.draw_style_box(Hud.style(Color("#ffd04d") if hot else Color("#ffc23a"), Hud.INK, 23, 3, true), pill)
		button.draw_style_box(Hud.style(Color(1, 1, 1, 0.35), Color(1, 1, 1, 0), 6, 0),
			Rect2(pill.position + Vector2(12, 5), Vector2(148, 12)))
		Hud.glyph(button, "swords", pill.position + Vector2(30, 23), 1.1)
		if button.has_focus():
			var ring := Hud.style(Color.TRANSPARENT, Color.WHITE, 26, 2)
			ring.draw_center = false
			button.draw_style_box(ring, pill.grow(3))
		label.position.y = pill.position.y)
	for signal_name in ["mouse_entered", "mouse_exited", "focus_entered", "focus_exited"]:
		button.connect(signal_name, button.queue_redraw)
	button.pressed.connect(_open_room.bind(0))
	return button


## Sits in the empty stretch of the top bar between the name card and the wallet.
func _add_admin_button() -> Button:
	var button := Hud.bare_button(self, Rect2(372, 12, 76, 28), "Mở bảng quản trị (Ctrl+Shift+D)")
	button.tooltip_text = "Bảng quản trị bản debug · Ctrl+Shift+D"
	Hud.outlined(button, Rect2(0, 0, 76, 28), "Admin", 15, Color.WHITE, 5)
	button.draw.connect(func() -> void:
		var hot := Hud.is_hot(button)
		var pill := Rect2(Vector2.ZERO, Vector2(76, 28))
		button.draw_style_box(Hud.style(Color("#e0533d") if hot else Color("#c43f2c"), Hud.INK, 14, 2, true), pill)
		if button.has_focus():
			var ring := Hud.style(Color.TRANSPARENT, Color.WHITE, 16, 2)
			ring.draw_center = false
			button.draw_style_box(ring, pill.grow(3)))
	for signal_name in ["mouse_entered", "mouse_exited", "focus_entered", "focus_exited"]:
		button.connect(signal_name, button.queue_redraw)
	button.pressed.connect(toggle_admin)
	return button


## Airship floats and the wind-cave portal twists (shader); both keep their pixels inside the cut-out.
func _idle_motion(id: String, effect: ShaderMaterial, layer: TextureRect) -> void:
	effect.set_shader_parameter("layer_px", layer.size)
	if id == "airship_dock":
		effect.set_shader_parameter("bob_px", 2.5)
	elif id == "wind_cave":
		effect.set_shader_parameter("swirl_center", Vector2(0.52, 0.53))
		effect.set_shader_parameter("swirl_radius", 38.0)
		effect.set_shader_parameter("swirl_amount", 0.35)


## Cut-out swells 3% and settles back when an open building becomes hot.
func _pop(layer: Control) -> void:
	layer.pivot_offset = layer.size * 0.5
	var old: Tween = layer.get_meta("pop") if layer.has_meta("pop") else null
	if old != null:
		old.kill()
	layer.scale = Vector2.ONE * 0.985
	var tween := layer.create_tween()
	tween.tween_property(layer, "scale", Vector2.ONE * 1.03, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(layer, "scale", Vector2.ONE * 1.015, 0.14).set_trans(Tween.TRANS_SINE)
	layer.set_meta("pop", tween)


func _is_hot(key: String) -> bool:
	return Hud.is_hot(area_buttons[key])


func _refresh(key: String) -> void:
	var info: Dictionary = _info[key]
	var open: bool = info.data.open
	var hot := _is_hot(key)
	var was_shown: bool = info.layer.visible
	info.layer.visible = hot or not open
	if open and hot and not was_shown:
		_pop(info.layer)
	info.layer.material.set_shader_parameter("outline", hot and open)
	info.label.add_theme_color_override("font_color", Hud.GOLD if hot else (Hud.CREAM if open else Hud.MUTED))
	var shown := ""
	for other in area_buttons:
		if _is_hot(other):
			shown = other
	if shown == "":
		hint.hide()
		return
	var data: Dictionary = _info[shown].data
	var text: String = ("%s · Vào" % data.subtitle) if data.open else ("Sắp có · %s" % data.subtitle)
	var card := _place_hint(_info[shown].bounds, Hud.hint_width(text))
	hint.get_node("Text").text = text
	hint.position = card.position
	hint.size = card.size
	hint.visible = card.has_area()


func _activate(key: String) -> void:
	match key:
		"duel":
			_open_room(0)
		"practice":
			_open_room(1)
		"forge":
			player_menu.open("forge")
		"market":
			player_menu.open("shop")
		_:
			_refresh(key)  # Locked: keep the "Sắp có" card up, do nothing else.


## Beside the building, on the side with the most room, inside the frame and clear of the HUD,
## the fountain, every label and every building outline.
func _place_hint(bounds: Rect2, width: float) -> Rect2:
	var reserved: Array[Rect2] = []
	reserved.assign(RESERVED)
	for key in _info:
		reserved.append(_info[key].tag.grow(3))
	var best := Rect2()
	var best_score := -INF
	for gap: int in [3, 5, 7, 9, 12, 16, 20, 22, 26, 32, 38, 44, 50, -6, -16, -26]:
		for step in range(-30, 31):
			var slide := step * 0.02
			var x: float = bounds.get_center().x + slide * bounds.size.x - width / 2.0
			var y: float = bounds.get_center().y + slide * bounds.size.y - 12
			for origin in [Vector2(x, bounds.position.y - 24 - gap), Vector2(x, bounds.end.y + gap),
					Vector2(bounds.position.x - width - gap, y), Vector2(bounds.end.x + gap, y)]:
				var card := Rect2(origin.round(), Vector2(width, 24))
				if not FRAME.grow(-4).encloses(card):
					continue
				var clearance := 24.0
				for obstacle in reserved:
					if card.grow(2).intersects(obstacle):
						clearance = -INF
						break
					clearance = minf(clearance, _rect_distance(card, obstacle))
				if clearance == -INF:
					continue
				var border := PackedVector2Array([card.grow(2).position, Vector2(card.grow(2).end.x, card.grow(2).position.y),
					card.grow(2).end, Vector2(card.grow(2).position.x, card.grow(2).end.y)])
				for key in _info:
					if card.grow(2).intersects(_info[key].bounds) \
							and not Geometry2D.intersect_polygons(border, _info[key].shape).is_empty():
						clearance = -INF
						break
				var score: float = clearance - absf(gap) * 0.25 - absf(slide) * 5.0
				if score > best_score:
					best = card
					best_score = score
	return best


static func _rect_distance(a: Rect2, b: Rect2) -> float:
	return Vector2(maxf(b.position.x - a.end.x, a.position.x - b.end.x),
		maxf(b.position.y - a.end.y, a.position.y - b.end.y)).max(Vector2.ZERO).length()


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


func _menu_page_changed(page: String) -> void:
	var on_island := page in ["home", "person"]
	for key in area_buttons:
		area_buttons[key].visible = on_island
		area_buttons[key].disabled = not on_island
	quick_duel.visible = on_island
	quick_duel.disabled = not on_island
	if admin_button != null:
		admin_button.visible = on_island
	hint.hide()
	if page == "home":
		area_buttons.duel.grab_focus()


func _open_room(mode: int) -> void:
	var room: Control = ROOM.instantiate()
	room.mode = mode
	get_tree().change_scene_to_node(room)


func _draw() -> void:
	draw_texture_rect(MAP, Rect2(Vector2.ZERO, size), false)
