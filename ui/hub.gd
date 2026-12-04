extends Control

const UI = preload("res://ui/duel_ui.gd")
const Maps = preload("res://battle/duel_map.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rules = preload("res://battle/match_rules.gd")
const ItemIcon = preload("res://ui/item_icon.gd")
const BACKDROP = preload("res://art/lobby_deck.webp")
const SERIF = preload("res://art/fonts/NotoSerif-Bold.ttf")
const ARENAS := [preload("res://battle/arena.tscn"), preload("res://battle/skyport.tscn"),
	preload("res://battle/rainbow.tscn")]
const PREVIEWS := [preload("res://battle/rooftop_art.gd"), preload("res://battle/skyport_art.gd"),
	preload("res://battle/rainbow_art.gd")]
const NAMES := ["Mái nhà hoàng hôn", "Bến Mây", "Cầu Vồng"]
const SUBTITLES := ["Sân phẳng · Chướng ngại thấp", "Hai bệ · Tháp chắn cao", "Vòm cong · Sân thử chính"]
const MAP_TIPS := [
	"Canh lực để vượt qua cụm thông gió giữa sân.",
	"Nâng góc để vượt tháp, rồi chỉnh lực theo gió.",
	"Đỉnh vòm che giữa sân. Đi lên dốc để đổi góc, bắn khoét vòm để mở đường."
]
const MODE_NAMES := ["Đấu 1v1", "Phòng tập"]
const HINTS := ["↑ ↓ Chỉnh góc  ·  Giữ–thả Space để bắn", "Bắn liên tiếp vào bia  ·  R đặt lại bia"]
const CREAM := Color("#224356")
const INK := Color("#eff8ed")
const MUTED := Color("#c8dce4")
const EDGE := Color("#637c86")
const GOLD := Color("#ffc86d")
const CHECKED := Color("#28766a")

enum Mode { DUEL, PRACTICE }

var mode := Mode.DUEL
var duel_items_enabled := true
var fair_mode := true
## Two-step stat rule beside the seats: [Công bằng, Chỉ số thật].
var fair_buttons: Array[Button] = []
var fair_row: Control
var selected_map := Maps.Id.RAINBOW
var fighter_loadouts: Array[Dictionary] = []
## Level and max HP plate on each seat card (SD-13 LV-4).
var seat_level_labels: Array[Label] = []
## Pose rigs and their card images, one per seat.
var rigs: Array[Rig] = []
var weapon_selectors: Array[OptionButton] = []
var rig_images: Array[Panel] = []
var play_button: Button
var items_toggle: Button
var mode_buttons: Array[Button] = []
var map_buttons := {}
var map_art: Array[Node2D] = []
var map_title: Label
var map_tip: Label
var room_title: Label
var hint_label: Label
var setup: Control
var second_player: Panel
var range_card: Panel
var range_tip: Label
## Item preview strip; dimmed when items are off. Not interactive.
var item_strip: Control
## Read-only strip of the room's battle items (switched by items_toggle), in HUD order of the item ids.
const STRIP_ITEMS := [Rules.Item.PLUS_ONE, Rules.Item.PLUS_TWO, Rules.Item.TRIPLE, Rules.Item.FREEZE,
	Rules.Item.TELEPORT, Rules.Item.NUCLEAR]
const STRIP_TITLES := ["+1", "+2", "×3", "Băng", "Bay", "Hạt nhân"]
const STRIP_WIDTHS := [56.0, 56.0, 56.0, 64.0, 60.0, 86.0]
const STRIP_GAP := 9.0
## Versus card shown for about a second before a duel (option A, 2026-12-04).
var intro: Control
var _intro_tween: Tween
var _launching := false
const INTRO_SECONDS := 1.1


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if fighter_loadouts.is_empty():
		fighter_loadouts = [Profile.loadout(Profile.load_profile()), Catalog.starter(1)]
	for index in range(fighter_loadouts.size()):
		fighter_loadouts[index] = Catalog.demo_loadout(Catalog.playable_loadout(fighter_loadouts[index]))
	var room := _plate(self, Rect2(24, 15, 912, 510), Color("#142c42"), 14)
	_plate(room, Rect2(0, 56, 448, 331), Color("#102a3d"), 12)
	_plate(room, Rect2(460, 56, 452, 331), Color("#102a3d"), 12)
	_text(room, Rect2(15, 61, 200, 33), "Người chơi", 21)
	var back := _button(room, Rect2(13, 10, 95, 34), "‹  Sảnh")
	back.pressed.connect(_return_to_lobby)
	room_title = _text(room, Rect2(120, 6, 365, 43), "", 28)
	room_title.add_theme_font_override("font", SERIF)
	fair_row = Control.new()
	room.add_child(fair_row)
	var rules := ButtonGroup.new()
	var rule_tips := ["Công bằng: hai bên dùng Pháo với chỉ số chuẩn.", "Chỉ số thật: dùng vũ khí và chỉ số đã chọn."]
	for index in 2:
		var rule := _button(fair_row, Rect2([224, 330][index], 63, [104, 106][index], 30),
			["Công bằng", "Chỉ số thật"][index])
		rule.add_theme_font_size_override("font_size", 14)
		rule.toggle_mode = true
		rule.button_group = rules
		rule.tooltip_text = rule_tips[index]
		rule.set("accessibility_name", "Luật chỉ số · " + rule.text)
		rule.toggled.connect(func(on: bool) -> void:
			if on:
				_set_fair_mode(index == 0)
		)
		fair_buttons.append(rule)
	var modes := ButtonGroup.new()
	for index in range(MODE_NAMES.size()):
		var button := _button(room, Rect2(655 + 124 * index, 10, 117, 34), MODE_NAMES[index], CREAM)
		button.toggle_mode = true
		button.button_group = modes
		button.pressed.connect(_select_mode.bind(index))
		mode_buttons.append(button)

	_add_player(room, 14, 0)
	second_player = _add_player(room, 229, 1)
	_set_fair_mode(fair_mode)
	range_card = _plate(room, Rect2(229, 101, 207, 231), CREAM, 14)
	var range_title := _text(range_card, Rect2(13, 13, 159, 27), "Tập với bia", 18)
	range_title.add_theme_font_override("font", SERIF)
	range_tip = _text(range_card, Rect2(13, 51, 156, 145), "", 15, MUTED)
	range_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text(room, Rect2(476, 62, 422, 28), "Chọn sân", 15)
	var preview := _plate(room, Rect2(475, 96, 423, 174), Color("#285459"), 12)
	preview.clip_contents = true
	for source in PREVIEWS:
		var art: Node2D = source.new()
		art.position = Vector2(0, -25)
		art.scale = Vector2.ONE * (423.0 / Maps.WIDTH)
		preview.add_child(art)
		map_art.append(art)
	var caption := UI.panel(preview, Rect2(8, 132, 407, 33), Color("#143442", 0.98))
	map_title = UI.label(caption, Rect2(9, 3, 213, 27), "", 16, INK)
	map_tip = UI.label(caption, Rect2(201, 4, 196, 24), "", 12, MUTED)
	map_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var group := ButtonGroup.new()
	for slot in range(3):
		var id: Maps.Id = [Maps.Id.RAINBOW, Maps.Id.SKYPORT, Maps.Id.ROOFTOP][slot]
		var map_button := _button(room, Rect2([475, 604, 723][slot], 282, [120, 110, 175][slot], 35), NAMES[id])
		map_button.toggle_mode = true
		map_button.button_group = group
		map_button.tooltip_text = MAP_TIPS[id]
		map_button.pressed.connect(_select_map.bind(id))
		map_buttons[id] = map_button

	_plate(room, Rect2(0, 403, 912, 94), Color("#0e2335"), 12)
	setup = Control.new()
	room.add_child(setup)
	_text(setup, Rect2(17, 412, 153, 25), "Hỗ trợ trận", 18)
	_text(setup, Rect2(17, 469, 169, 20), "Áp dụng cho cả hai người", 13, MUTED)
	items_toggle = _button(setup, Rect2(17, 440, 123, 28), "")
	items_toggle.toggle_mode = true
	items_toggle.set_pressed_no_signal(duel_items_enabled)
	items_toggle.toggled.connect(_set_duel_items)
	items_toggle.tooltip_text = "Bật hoặc tắt +1, +2, x3, Băng, Bay và Hạt nhân cho cả hai người."
	item_strip = Control.new()
	item_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	setup.add_child(item_strip)
	# Six read-only chips must end before the Start button (x 609): each chip is as wide as its name needs.
	var chip_x := 161.0
	for slot in range(STRIP_ITEMS.size()):
		var item: int = STRIP_ITEMS[slot]
		var width: float = STRIP_WIDTHS[slot]
		if slot > 0:
			var divider := ColorRect.new()
			divider.color = Color(EDGE, 0.55)
			divider.position = Vector2(chip_x - STRIP_GAP / 2.0 - 0.5, 428)
			divider.size = Vector2(1, 38)
			divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
			item_strip.add_child(divider)
		var chip := Control.new()
		chip.position = Vector2(chip_x, 422)
		chip.size = Vector2(width, 50)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.tooltip_text = "%s · %d thể lực" % [STRIP_TITLES[slot], Rules.ITEM_COSTS[item]]
		item_strip.add_child(chip)
		var icon := ItemIcon.new(item, 27.0)
		icon.position = Vector2(2, 2)
		chip.add_child(icon)
		var label := _text(chip, Rect2(29, 5, width - 29, 22), STRIP_TITLES[slot], 12)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cost := _text(chip, Rect2(0, 29, width, 17), "%d TL" % Rules.ITEM_COSTS[item], 12, MUTED)
		cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip_x += width + STRIP_GAP
	_set_duel_items(duel_items_enabled)

	play_button = _button(room, Rect2(609, 422, 284, 48), "", GOLD)
	play_button.add_theme_font_size_override("font_size", 20)
	play_button.pressed.connect(_start_match)
	hint_label = _text(room, Rect2(487, 336, 401, 22), "", 13, MUTED)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_select_mode(mode)
	play_button.grab_focus()


func _process(delta: float) -> void:
	for index in range(rigs.size()):
		rigs[index].advance(delta)
		rig_images[index].queue_redraw()
	if intro != null and intro.visible:
		for stage in intro.get_meta("stages", []):
			stage.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if intro_open():
		return
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_ESCAPE:
		_return_to_lobby()


## While the versus card is open: Esc goes back to the room, any other key or click
## enters at once. Keys act on release so a held Space does not start a charge in the arena.
func _input(event: InputEvent) -> void:
	if not intro_open():
		return
	var launch := false
	if event is InputEventKey and not event.is_echo():
		get_viewport().set_input_as_handled()
		if event.keycode == KEY_ESCAPE:
			if event.is_pressed():
				_close_intro()
		else:
			launch = not event.is_pressed()
	elif event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		launch = not event.is_pressed()
	if launch:
		_launch.call_deferred()


func _select_mode(value: int) -> void:
	mode = value as Mode
	var duel := mode == Mode.DUEL
	for index in range(mode_buttons.size()):
		mode_buttons[index].set_pressed_no_signal(index == mode)
	room_title.text = "Phòng đấu 1v1" if duel else "Phòng tập"
	fair_row.visible = duel
	play_button.text = "Bắt đầu" if duel else "Vào phòng tập  ›"
	hint_label.text = HINTS[mode]
	setup.visible = duel
	second_player.visible = duel
	range_card.visible = not duel
	for seat in weapon_selectors.size():
		_refresh_weapon_display(seat)
	_select_map(selected_map)


func _set_duel_items(enabled: bool) -> void:
	duel_items_enabled = enabled
	items_toggle.text = "Bật" if enabled else "Tắt"
	items_toggle.set("accessibility_name", "Hỗ trợ trận · %s" % items_toggle.text)
	if item_strip != null:
		item_strip.modulate = Color.WHITE if enabled else Color(1, 1, 1, 0.38)


func _set_fair_mode(enabled: bool) -> void:
	fair_mode = enabled
	for index in fair_buttons.size():
		fair_buttons[index].set_pressed_no_signal(index == (0 if enabled else 1))
	for seat in seat_level_labels.size():
		_refresh_seat_level(seat)
	for seat in weapon_selectors.size():
		_refresh_weapon_display(seat)


func _refresh_weapon_display(seat: int) -> void:
	var picker := weapon_selectors[seat]
	picker.disabled = fair_mode and mode == Mode.DUEL
	var chosen: String = Catalog.DEMO_DEFAULT_WEAPON if picker.disabled else fighter_loadouts[seat].weapon
	for option in picker.item_count:
		if picker.get_item_metadata(option) == chosen:
			picker.select(option)
			break
	picker.text = "%s · Công bằng" % Catalog.item(chosen).name if picker.disabled else picker.get_item_text(picker.selected)
	picker.tooltip_text = "Công bằng dùng Pháo với chỉ số chuẩn." if picker.disabled else "Chọn vũ khí cho trận này"
	var look := fighter_loadouts[seat].duplicate(true)
	look.weapon = chosen
	rigs[seat].loadout = Catalog.fitting_look(look)


func _select_map(map_id: Maps.Id) -> void:
	selected_map = map_id
	for id: Maps.Id in map_buttons:
		map_buttons[id].set_pressed_no_signal(id == map_id)
		map_art[id].visible = id == map_id
	map_title.text = NAMES[map_id] if mode == Mode.DUEL else "Phòng tập  ·  %s" % NAMES[map_id]
	map_tip.text = SUBTITLES[map_id]
	range_tip.text = "Gió giữ nguyên giữa các phát.\n\n" + MAP_TIPS[map_id]


func _add_player(parent: Control, x: int, index: int) -> Panel:
	var card := _plate(parent, Rect2(x, 101, 207, 270), CREAM, 14)
	var accent: Color = UI.PLAYERS[index]
	var image := _plate(card, Rect2(11, 11, 185, 179), accent.lerp(CREAM, 0.78), 10)
	var rig := Rig.new(Catalog.fitting_look(fighter_loadouts[index]), accent, index * 1.3)
	rigs.append(rig)
	rig_images.append(image)
	image.draw.connect(func() -> void:
		rig.draw(image, Vector2(93, 156), 1.0 if index == 0 else -1.0, 37.0, 2.65)
	)
	var tag := _plate(image, Rect2(9, 9, 38, 23), accent, 6)
	var tag_text := _text(tag, Rect2(0, 1, 38, 20), "P%d" % (index + 1), 13)
	tag_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var name_label := _text(card, Rect2(13, 198, 100, 25), "Người chơi %d" % (index + 1), 15)
	name_label.add_theme_font_override("font", SERIF)
	var level_text := _text(card, Rect2(104, 201, 90, 20), "", 12, MUTED)
	level_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	seat_level_labels.append(level_text)
	var picker := OptionButton.new()
	picker.position = Vector2(11, 231)
	picker.size = Vector2(185, 30)
	picker.fit_to_longest_item = false
	_style_button(picker, CREAM)
	picker.add_theme_font_size_override("font_size", 13)
	picker.add_theme_color_override("icon_normal_color", INK)
	picker.set("accessibility_name", "Vũ khí P%d" % (index + 1))
	picker.tooltip_text = "Chọn vũ khí cho trận này"
	var profile := Profile.load_profile() if index == 0 else {}
	for id in Catalog.DEMO_WEAPONS:
		if index == 0 and id != Catalog.DEMO_DEFAULT_WEAPON and not Profile.is_active(Profile.item_record(profile, id)):
			continue
		picker.add_item(Catalog.item(id).name)
		picker.set_item_metadata(picker.item_count - 1, id)
	picker.item_selected.connect(_choose_weapon.bind(picker, index))
	card.add_child(picker)
	weapon_selectors.append(picker)
	_refresh_weapon_display(index)
	_refresh_seat_level(index)
	return card


## SD-13 L3: both seats play at the profile's level; each seat's HP still follows its own weapon and gear.
func _refresh_seat_level(seat: int) -> void:
	if seat >= seat_level_labels.size():
		return
	var profile := Profile.load_profile()
	var level := Profile.character_level(profile)
	var owner := profile if seat == 0 else {"items": []}
	var hp := Rules.MAX_HP if fair_mode else int(Economy.weapon_combat(owner, fighter_loadouts[seat], level).get("max_hp", Rules.MAX_HP))
	seat_level_labels[seat].text = "Lv%d · %d HP" % [level, hp]


func _choose_weapon(option: int, picker: OptionButton, seat: int) -> void:
	fighter_loadouts[seat]["weapon"] = picker.get_item_metadata(option)
	_refresh_weapon_display(seat)
	_refresh_seat_level(seat)


func _start_match() -> void:
	if _launching or intro_open():
		return
	if mode == Mode.PRACTICE:
		_launch()
	else:
		_open_intro()


func intro_open() -> bool:
	return intro != null and intro.visible


func _launch() -> void:
	if _launching:
		return
	_launching = true
	if _intro_tween != null:
		_intro_tween.kill()
	var arena: Node = ARENAS[selected_map].instantiate()
	arena.practice = mode == Mode.PRACTICE
	arena.duel_items_enabled = duel_items_enabled
	arena.fair_mode = fair_mode
	arena.fighter_loadouts = fighter_loadouts.duplicate(true)
	get_tree().change_scene_to_node(arena)


func _open_intro() -> void:
	if intro == null:
		_build_intro()
	var names: Array = intro.get_meta("names")
	for seat in 2:
		names[seat].text = "Người chơi %d  ·  %s" % [seat + 1, seat_level_labels[seat].text]
	intro.get_meta("map").text = NAMES[selected_map]
	intro.get_meta("tip").text = MAP_TIPS[selected_map]
	intro.get_meta("rule").text = "Công bằng · Pháo chuẩn" if fair_mode else "Chỉ số thật"
	play_button.release_focus()
	intro.show()
	intro.modulate.a = 0.0
	var stages: Array = intro.get_meta("stages")
	_intro_tween = create_tween()
	_intro_tween.tween_property(intro, "modulate:a", 1.0, 0.16).set_ease(Tween.EASE_OUT)
	if not Rig.reduced_motion:
		for seat in 2:
			var home: Vector2 = stages[seat].get_meta("home")
			stages[seat].position = home + Vector2(-28.0 if seat == 0 else 28.0, 0.0)
			_intro_tween.parallel().tween_property(stages[seat], "position", home, 0.22) \
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_interval(INTRO_SECONDS - 0.16)
	_intro_tween.tween_callback(_launch)


func _close_intro() -> void:
	if _intro_tween != null:
		_intro_tween.kill()
	intro.hide()
	play_button.grab_focus()


func _build_intro() -> void:
	intro = Control.new()
	intro.name = "VersusIntro"
	intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(intro)
	var shade := ColorRect.new()
	shade.color = Color("#0b1a28", 0.985)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro.add_child(shade)
	var stages: Array[Panel] = []
	var names: Array[Label] = []
	for seat in 2:
		var accent: Color = UI.PLAYERS[seat]
		var home := Vector2([110, 590][seat], 92)
		var stage := _plate(intro, Rect2(home, Vector2(260, 260)), accent.lerp(Color("#102a3d"), 0.72), 18)
		stage.set_meta("home", home)
		var rig := rigs[seat]
		stage.draw.connect(func() -> void:
			rig.draw(stage, Vector2(130, 226), 1.0 if seat == 0 else -1.0, 52.0, 3.7)
		)
		var tag := _plate(stage, Rect2(12, 12, 44, 26), accent, 7)
		var tag_text := _text(tag, Rect2(0, 2, 44, 22), "P%d" % (seat + 1), 15, Color("#173641"))
		tag_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var name_label := _text(intro, Rect2(home.x - 20, 360, 300, 28), "", 17)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_override("font", SERIF)
		stages.append(stage)
		names.append(name_label)
	var versus := _text(intro, Rect2(380, 170, 200, 90), "VS", 64, GOLD)
	versus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	versus.add_theme_font_override("font", SERIF)
	var rule := _text(intro, Rect2(380, 258, 200, 22), "", 13, MUTED)
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var caption := _plate(intro, Rect2(110, 404, 740, 74), Color("#143442"), 12)
	var map_label := _text(caption, Rect2(16, 8, 708, 28), "", 19)
	map_label.add_theme_font_override("font", SERIF)
	var tip := _text(caption, Rect2(16, 38, 708, 26), "", 15, MUTED)
	tip.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var skip := _text(intro, Rect2(110, 490, 740, 22), "Bấm phím bất kỳ hoặc nhấp để vào ngay  ·  Esc ở lại phòng", 13, MUTED)
	skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.set_meta("stages", stages)
	intro.set_meta("names", names)
	intro.set_meta("map", map_label)
	intro.set_meta("tip", tip)
	intro.set_meta("rule", rule)
	intro.hide()


func _return_to_lobby() -> void:
	get_tree().change_scene_to_file("res://ui/lobby.tscn")


func _plate(parent: Control, bounds: Rect2, fill: Color, radius: int) -> Panel:
	var panel := UI.panel(parent, bounds, fill)
	panel.add_theme_stylebox_override("panel", UI.panel_style(fill, EDGE, radius))
	return panel


func _text(parent: Control, bounds: Rect2, value: String, font_size: int, color := INK) -> Label:
	return UI.label(parent, bounds, value, font_size, color)


func _button(parent: Control, bounds: Rect2, value: String, color := CREAM) -> Button:
	var button := UI.button(parent, bounds, value)
	_style_button(button, color)
	return button


func _style_button(button: Button, color: Color) -> void:
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_stylebox_override("normal", UI.panel_style(color, EDGE, 8))
	button.add_theme_stylebox_override("hover", UI.panel_style(color.lightened(0.20), EDGE, 8))
	button.add_theme_stylebox_override("pressed", UI.panel_style(CHECKED, MUTED, 8))
	button.add_theme_stylebox_override("hover_pressed", UI.panel_style(CHECKED.lightened(0.20), MUTED, 8))
	button.add_theme_stylebox_override("disabled", UI.panel_style(Color("#1b3647"), EDGE, 8))
	button.add_theme_color_override("font_disabled_color", MUTED)
	var focus := UI.panel_style(Color.TRANSPARENT, MUTED, 8)
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("#173641") if color == GOLD else INK)


func _draw() -> void:
	draw_texture_rect(BACKDROP, Rect2(Vector2.ZERO, size), false)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#173641", 0.35))
