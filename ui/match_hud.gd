extends Control

signal angle_adjusted(amount: float)
signal charge_started
signal charge_released
signal restart_requested
signal hub_requested

const UI = preload("res://ui/duel_ui.gd")
const Rules = preload("res://battle/match_rules.gd")

var hp_labels: Array[Label] = []
var hp_bars: Array[ProgressBar] = []
var player_cards: Array[Panel] = []
var active_styles: Array[StyleBoxFlat] = []
var neutral_style := UI.panel_style(UI.PANEL, UI.EDGE)
var previous_active := -2
var status_label: Label
var wind_label: Label
var feedback_label: Label
var angle_label: Label
var power_bar: ProgressBar
var angle_down: Button
var angle_up: Button
var fire: Button


func _ready() -> void:
	_add_player_card(0, 24)
	_add_player_card(1, 714)
	var summary := UI.panel(self, Rect2(258, 16, 444, 113))
	status_label = _centered_label(summary, Rect2(8, 5, 428, 32), "", 23)
	wind_label = _centered_label(summary, Rect2(8, 42, 428, 25), "", 17, UI.MUTED)
	feedback_label = _centered_label(summary, Rect2(8, 72, 428, 24), "", 16, UI.MUTED)

	var controls := UI.panel(self, Rect2(24, 443, 912, 82))
	angle_label = UI.label(controls, Rect2(16, 7, 205, 23), "", 17)
	angle_down = UI.button(controls, Rect2(16, 34, 55, 36), "−")
	angle_up = UI.button(controls, Rect2(79, 34, 55, 36), "+")
	angle_down.focus_mode = Control.FOCUS_NONE
	angle_up.focus_mode = Control.FOCUS_NONE
	angle_down.tooltip_text = "Giảm góc (↓)"
	angle_up.tooltip_text = "Tăng góc (↑)"
	angle_down.pressed.connect(func() -> void: angle_adjusted.emit(-2.0))
	angle_up.pressed.connect(func() -> void: angle_adjusted.emit(2.0))

	fire = UI.button(controls, Rect2(237, 11, 324, 37), "", true)
	fire.focus_mode = Control.FOCUS_NONE
	fire.tooltip_text = "Giữ để tích lực, thả để bắn"
	fire.button_down.connect(func() -> void: charge_started.emit())
	fire.button_up.connect(func() -> void: charge_released.emit())
	power_bar = UI.meter(controls, Rect2(237, 58, 324, 12), UI.P1)
	UI.button(controls, Rect2(582, 23, 150, 40), "Chơi lại (R)").pressed.connect(
		func() -> void: restart_requested.emit()
	)
	UI.button(controls, Rect2(744, 23, 150, 40), "Về sảnh (Esc)").pressed.connect(
		func() -> void: hub_requested.emit()
	)


func refresh(state: Rules, angle: float, power: float, charging: bool, last_shot: String) -> void:
	var aiming := state.phase == Rules.Phase.AIM
	var finished := state.phase == Rules.Phase.FINISHED
	var highlighted := state.active if not finished else state.winner
	for index in range(2):
		hp_labels[index].text = "%d / %d HP" % [state.health[index], Rules.MAX_HP]
		hp_bars[index].value = state.health[index]
		if previous_active != highlighted:
			var style := active_styles[index] if highlighted == index else neutral_style
			player_cards[index].add_theme_stylebox_override("panel", style)
	previous_active = highlighted
	status_label.text = _status(state, charging)
	status_label.add_theme_color_override("font_color", UI.PLAYERS[highlighted] if highlighted >= 0 else UI.INK)
	wind_label.text = _wind_text(state.wind)
	feedback_label.text = last_shot
	angle_label.text = "Góc %d°   ↑ / ↓" % roundi(angle)
	power_bar.value = power * 100.0
	fire.disabled = not aiming
	angle_down.disabled = not aiming
	angle_up.disabled = not aiming
	if charging:
		fire.text = "Thả để bắn  ·  %d%%" % roundi(power * 100.0)
	elif not aiming:
		fire.text = "Lực bắn  %d%%" % roundi(power * 100.0) if not finished else "Trận đã kết thúc"
	else:
		fire.text = "Giữ để bắn  ·  Space"


func _add_player_card(index: int, x: int) -> void:
	var accent: Color = UI.PLAYERS[index]
	var card := UI.panel(self, Rect2(x, 16, 222, 113))
	UI.label(card, Rect2(15, 7, 192, 32), "P%d  ·  Người chơi %d" % [index + 1, index + 1], 19, accent)
	hp_labels.append(UI.label(card, Rect2(15, 44, 192, 24), "", 18))
	hp_bars.append(UI.meter(card, Rect2(15, 83, 192, 10), accent))
	player_cards.append(card)
	active_styles.append(UI.panel_style(UI.PANEL, accent))


func _centered_label(parent: Control, bounds: Rect2, value: String, font_size: int, color := UI.INK) -> Label:
	var label := UI.label(parent, bounds, value, font_size, color)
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
	return "Lượt %d  ·  P%d  ·  %s" % [state.turn, state.active + 1, action]


func _wind_text(wind: float) -> String:
	var strength := roundi(wind / 15.0)
	if strength == 0:
		return "Gió lặng"
	var direction := "→  sang phải" if strength > 0 else "←  sang trái"
	return "Gió %s  ·  Mức %d" % [direction, absi(strength)]
