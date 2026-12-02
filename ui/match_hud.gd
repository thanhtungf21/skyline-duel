extends Control

signal angle_adjusted(amount: float)
signal angle_selected(value: float)
signal charge_started
signal charge_released
signal skill_requested(skill: int)
signal restart_requested
signal hub_requested
signal skills_toggled
signal wind_requested

const UI = preload("res://ui/duel_ui.gd")
const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")
const AMBER := Color("#ffc87c")
const MAP_AREA := Rect2(10, 30, 146, 53)
const SKILL_TITLES := ["1  Tăng sát thương", "2  Khiên"]
const SKILL_ARMED := ["1  Đã tăng sát thương", "2  Khiên đang bật"]

var hp_labels: Array[Label] = []
var hp_bars: Array[ProgressBar] = []
var stamina_labels: Array[Label] = []
var stamina_bars: Array[ProgressBar] = []
var player_cards: Array[Panel] = []
var active_styles: Array[StyleBoxFlat] = []
var skill_buttons: Array[Button] = []
var neutral_style := UI.panel_style(UI.PANEL, UI.EDGE)
var previous_active := -2
var status_label: Label
var wind_label: Label
var feedback_label: Label
var angle_label: Label
var angle_slider: HSlider
var power_label: Label
var power_bar: ProgressBar
var angle_down: Button
var angle_up: Button
var fire: Button
var map_panel: Panel
var power_overlay: Control
var last_power := -1.0
var map_state: Rules
var practice := false
var player_titles: Array[Label] = []
var restart_button: Button
var hub_button: Button
var skills_title: Label
var skills_toggle: Button
var wind_button: Button


func _ready() -> void:
	_add_player_card(0, 20)
	_add_player_card(1, 563)
	var summary := UI.panel(self, Rect2(223, 14, 332, 94))
	status_label = _centered_label(summary, Rect2(5, 7, 322, 25), 19)
	wind_label = _centered_label(summary, Rect2(5, 35, 322, 22), 17, AMBER)
	feedback_label = _centered_label(summary, Rect2(5, 62, 322, 20), 14, UI.MUTED)

	map_panel = UI.panel(self, Rect2(766, 14, 174, 94))
	UI.label(map_panel, Rect2(10, 5, 154, 20), "Bản đồ sân", 14, UI.MUTED)
	map_panel.draw.connect(_draw_map)
	restart_button = UI.button(self, Rect2(766, 117, 82, 33), "Chơi lại")
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	hub_button = UI.button(self, Rect2(856, 117, 84, 33), "Về phòng")
	hub_button.tooltip_text = "Về phòng chọn sân  ·  Esc"
	hub_button.pressed.connect(func() -> void: hub_requested.emit())

	var aim_panel := UI.panel(self, Rect2(20, 445, 191, 81))
	angle_label = UI.label(aim_panel, Rect2(13, 4, 68, 24), "", 18)
	angle_slider = HSlider.new()
	angle_slider.position = Vector2(84, 7)
	angle_slider.size = Vector2(94, 20)
	angle_slider.min_value = Rules.MIN_ANGLE
	angle_slider.max_value = Rules.MAX_ANGLE
	angle_slider.step = 0.0
	angle_slider.focus_mode = Control.FOCUS_NONE
	angle_slider.tooltip_text = "Kéo để chỉnh góc từ 15° đến 80°"
	angle_slider.value_changed.connect(func(value: float) -> void: angle_selected.emit(value))
	aim_panel.add_child(angle_slider)
	angle_down = UI.button(aim_panel, Rect2(13, 34, 64, 37), "−  ↓")
	angle_up = UI.button(aim_panel, Rect2(84, 34, 94, 37), "+  ↑")
	angle_down.focus_mode = Control.FOCUS_NONE
	angle_up.focus_mode = Control.FOCUS_NONE
	angle_down.pressed.connect(func() -> void: angle_adjusted.emit(-2.0))
	angle_up.pressed.connect(func() -> void: angle_adjusted.emit(2.0))

	var shot := UI.panel(self, Rect2(219, 445, 346, 81))
	fire = UI.button(shot, Rect2(10, 8, 326, 40), "", true)
	fire.focus_mode = Control.FOCUS_NONE
	fire.tooltip_text = "Giữ để tích lực, thả để bắn"
	fire.button_down.connect(func() -> void: charge_started.emit())
	fire.button_up.connect(func() -> void: charge_released.emit())
	power_label = UI.label(shot, Rect2(10, 54, 74, 18), "", 13, UI.MUTED)
	power_bar = UI.meter(shot, Rect2(83, 56, 253, 14), AMBER)
	power_overlay = Control.new()
	power_overlay.position = power_bar.position
	power_overlay.size = power_bar.size
	power_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shot.add_child(power_overlay)
	power_overlay.draw.connect(_draw_power_scale)

	var skills := UI.panel(self, Rect2(573, 445, 367, 81))
	skills_title = UI.label(skills, Rect2(12, 4, 345, 24), "Kỹ năng  ·  +25 thể lực mỗi lượt của mình", 14, UI.MUTED)
	_add_skill(skills, 12, Rules.Skill.BOOST,
		"+30% sát thương lên đối thủ trong phát bắn này")
	_add_skill(skills, 189, Rules.Skill.GUARD,
		"Giảm 50% sát thương nhận cho đến đầu lượt sau")
	skills_toggle = UI.button(skills, Rect2(12, 34, 104, 37), "Kỹ năng: Tắt")
	skills_toggle.add_theme_font_size_override("font_size", 13)
	skills_toggle.focus_mode = Control.FOCUS_NONE
	skills_toggle.tooltip_text = "Bật hoặc tắt kỹ năng Tăng sát thương. Đổi sẽ hồi đầy thể lực."
	skills_toggle.pressed.connect(func() -> void: skills_toggled.emit())
	wind_button = UI.button(skills, Rect2(252, 34, 103, 37), "Đổi gió · W")
	wind_button.add_theme_font_size_override("font_size", 13)
	wind_button.focus_mode = Control.FOCUS_NONE
	wind_button.tooltip_text = "Lấy gió mới. Gió giữ nguyên nếu không đổi."
	wind_button.pressed.connect(func() -> void: wind_requested.emit())
	skills_toggle.visible = false
	wind_button.visible = false


## Switch the HUD between the 1v1 layout and the practice range layout.
func configure(practice_mode: bool) -> void:
	practice = practice_mode
	skills_toggle.visible = practice
	wind_button.visible = practice
	skill_buttons[Rules.Skill.GUARD].visible = not practice
	if practice:
		var boost := skill_buttons[Rules.Skill.BOOST]
		boost.position = Vector2(122, 34)
		boost.size = Vector2(124, 37)
		boost.add_theme_font_size_override("font_size", 12)
		player_titles[1].text = "Bia"
		stamina_bars[1].visible = false
		restart_button.text = "Đặt lại bia · R"
		restart_button.tooltip_text = "Hồi bia, xóa bộ đếm và đổi gió"
		restart_button.add_theme_font_size_override("font_size", 14)
		restart_button.size = Vector2(102, 33)
		hub_button.position = Vector2(874, 117)
		hub_button.size = Vector2(66, 33)
		hub_button.add_theme_font_size_override("font_size", 14)

func refresh(state: Rules, angle: float, power: float, charging: bool, last_shot: String) -> void:
	var aiming := state.phase == Rules.Phase.AIM
	var finished := state.phase == Rules.Phase.FINISHED
	var highlighted := state.active if not finished else state.winner
	for index in range(2):
		hp_labels[index].text = "%d / %d HP" % [state.health[index], Rules.MAX_HP]
		hp_bars[index].value = state.health[index]
		var shield := "  ·  Khiên" if state.guarding[index] else ""
		stamina_labels[index].text = "Thể lực  %d%s" % [state.stamina[index], shield]
		stamina_bars[index].value = state.stamina[index]
		if previous_active != highlighted:
			var style := active_styles[index] if highlighted == index else neutral_style
			player_cards[index].add_theme_stylebox_override("panel", style)
	if practice:
		if not state.skills_enabled:
			stamina_labels[0].text = "Thể lực  —  Kỹ năng tắt"
		stamina_bars[0].modulate = Color(1, 1, 1, 1.0 if state.skills_enabled else 0.35)
		var broken := "vỡ sau %d phát" % state.shots_to_break if state.shots_to_break > 0 else "chưa vỡ"
		stamina_labels[1].text = "Trúng %d / %d phát  ·  %s" % [state.hits, state.shots, broken]
		skills_title.text = "Công cụ tập  ·  Kỹ năng đang %s" % ("bật" if state.skills_enabled else "tắt")
		skills_toggle.text = "Kỹ năng: %s" % ("Bật" if state.skills_enabled else "Tắt")
		skills_toggle.disabled = not aiming
		wind_button.disabled = not aiming
	previous_active = highlighted
	status_label.text = _status(state, charging)
	status_label.add_theme_color_override("font_color", UI.PLAYERS[highlighted] if highlighted >= 0 else UI.INK)
	wind_label.text = _wind_text(state.wind) + ("  ·  giữ nguyên" if practice else "")
	feedback_label.text = last_shot
	angle_label.text = "Góc %d°" % roundi(angle)
	angle_slider.set_value_no_signal(angle)
	angle_slider.editable = aiming
	angle_down.disabled = not aiming
	angle_up.disabled = not aiming
	fire.disabled = not aiming
	if charging:
		fire.text = "Thả để bắn"
	elif finished:
		fire.text = "Trận đã kết thúc"
	elif aiming:
		fire.text = "Giữ để bắn  ·  Space"
	else:
		fire.text = "Đang bay"
	power_label.text = "Lực  %d%%" % roundi(power * 100.0)
	power_bar.value = power * 100.0
	for skill in range(skill_buttons.size()):
		var armed: bool = state.boosted if skill == Rules.Skill.BOOST else state.guarding[state.active]
		var button := skill_buttons[skill]
		button.disabled = not state.can_use_skill(skill)
		if practice:
			button.text = "1  Đã tăng 30%" if armed else "1  Tăng 30%  ·  40"
		else:
			button.text = SKILL_ARMED[skill] if armed else _skill_text(skill)
		button.add_theme_color_override("font_disabled_color", AMBER if armed else UI.MUTED)
	map_state = state
	map_panel.queue_redraw()
	power_overlay.queue_redraw()


func _add_player_card(index: int, x: int) -> void:
	var accent: Color = UI.PLAYERS[index]
	var card := UI.panel(self, Rect2(x, 14, 195, 94))
	player_titles.append(UI.label(card, Rect2(12, 4, 40, 24), "P%d" % (index + 1), 19, accent))
	var hp := UI.label(card, Rect2(52, 7, 131, 21), "", 15)
	hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hp_labels.append(hp)
	hp_bars.append(UI.meter(card, Rect2(12, 34, 171, 10), accent))
	stamina_labels.append(UI.label(card, Rect2(12, 49, 171, 21), "", 14, UI.MUTED))
	stamina_bars.append(UI.meter(card, Rect2(12, 74, 171, 7), AMBER))
	player_cards.append(card)
	active_styles.append(UI.panel_style(UI.PANEL, accent))


func _skill_text(skill: int) -> String:
	return "%s  ·  %d" % [SKILL_TITLES[skill], Rules.SKILL_COSTS[skill]]


func _add_skill(parent: Control, x: int, skill: int, effect: String) -> void:
	var cost: int = Rules.SKILL_COSTS[skill]
	var button := UI.button(parent, Rect2(x, 34, 165, 37), _skill_text(skill))
	button.add_theme_font_size_override("font_size", 14)
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = "%s. Tốn %d thể lực." % [effect, cost]
	button.pressed.connect(func() -> void: skill_requested.emit(skill))
	skill_buttons.append(button)


func _draw_map() -> void:
	if map_state == null:
		return
	map_panel.draw_rect(MAP_AREA, Color("#0c1829"))
	for x in range(0, 147, 24):
		var point := MAP_AREA.position + Vector2(x, 0)
		map_panel.draw_line(point, point + Vector2(0, MAP_AREA.size.y), Color("#223650"))
	for shape: Rect2 in map_state.terrain:
		var top_left := _map_point(shape.position)
		var bottom_right := _map_point(shape.end)
		map_panel.draw_rect(Rect2(top_left, bottom_right - top_left), UI.EDGE)
	for index in range(2):
		var color: Color = UI.PLAYERS[index]
		var marker := _map_point(map_state.fighter(index).get_center())
		if previous_active == index:
			map_panel.draw_arc(marker, 6, 0, TAU, 16, color, 1, true)
		map_panel.draw_circle(marker, 3.5, color if map_state.health[index] > 0 else UI.EDGE, true, -1, true)
	if map_state.phase == Rules.Phase.FLIGHT:
		map_panel.draw_circle(_map_point(map_state.projectile), 2.5, AMBER, true, -1, true)


func _map_point(point: Vector2) -> Vector2:
	var normalized := Vector2(point.x / Rules.WIDTH, (point.y + 150.0) / (Maps.HEIGHT + 150.0))
	return MAP_AREA.position + normalized.clamp(Vector2(0.02, 0.06), Vector2(0.98, 0.96)) * MAP_AREA.size


func _draw_power_scale() -> void:
	for tick in range(1, 10):
		var x := power_overlay.size.x * tick / 10.0
		power_overlay.draw_line(Vector2(x, 2), Vector2(x, 12 if tick == 5 else 7), Color("#8c91a4"))
	if last_power >= 0.0:
		var x := clampf(last_power * power_overlay.size.x, 1.0, power_overlay.size.x - 1.0)
		power_overlay.draw_line(Vector2(x, 0), Vector2(x, 14), UI.INK, 2)


func _centered_label(parent: Control, bounds: Rect2, font_size: int, color: Color = UI.INK) -> Label:
	var label := UI.label(parent, bounds, "", font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _status(state: Rules, charging: bool) -> String:
	if state.phase == Rules.Phase.FINISHED:
		return "Hòa trận" if state.winner == -1 else "P%d thắng trận" % (state.winner + 1)
	var action := "Ngắm bắn"
	if state.phase == Rules.Phase.FLIGHT:
		action = "Đạn đang bay"
	elif charging:
		action = "Đang tích lực"
	if state.practice:
		var shot := state.shots + (0 if state.phase == Rules.Phase.FLIGHT else 1)
		return "Phòng tập  ·  Phát %d  ·  %s" % [shot, action]
	return "Lượt %d  ·  P%d  ·  %s" % [state.turn, state.active + 1, action]


func _wind_text(wind: float) -> String:
	var strength := roundi(wind / 15.0)
	if strength == 0:
		return "Gió lặng  ·  0"
	var direction := "→  sang phải" if strength > 0 else "←  sang trái"
	return "Gió %s  ·  Mức %d" % [direction, absi(strength)]
