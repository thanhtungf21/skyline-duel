extends Control

signal angle_adjusted(amount: float)
signal angle_selected(value: float)
signal charge_started
signal charge_released
signal skill_requested(skill: int)
signal item_requested(item: int)
signal restart_requested
signal hub_requested
signal skills_toggled
signal wind_requested
signal rage_requested
signal pass_requested
signal movement_started(direction: int)
signal movement_stopped(direction: int)
signal help_opened
signal reward_requested(card: int)
## Pointer on the minimap: look at this field point (SD-12 GM-11).
signal camera_requested(point: Vector2)

const UI = preload("res://ui/duel_ui.gd")
const Style = preload("res://ui/player_ui.gd")
const Catalog = preload("res://equipment/catalog.gd")
const PortraitRig = preload("res://equipment/avatar_rig.gd")
const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")
const Level = preload("res://equipment/character_level.gd")
const ItemIcon = preload("res://ui/item_icon.gd")
const AMBER := Color("#ffc87c")
## Panels floating over the field let the sky and map show through; buttons keep solid fills for legible labels.
const FIELD_PANEL := Color(UI.PANEL, 0.74)
## Neutral grey metal for the aim dock (angle and power), as in Gunny's tool strip, so the gauges read without a tint.
const DOCK_FILL := Color("#25282c", 0.92)
const DOCK_EDGE := Color("#6b7178")
const DOCK_TRACK := Color("#14161a")
const DOCK_INK := Color("#e4e7ea")
const DOCK_BUTTON := Color("#3a3f45")
const ANGLE_FILL := Color("#103542", 0.9)
const ANGLE_EDGE := Color("#749a87")
const ANGLE_RING := Color("#679186")
const RAGE_COLOR := Color("#ff9bac")
## Minimap (SD-12 GM-11): the whole 1440 × 810 field at one tenth, so one grid column (a tenth of the view,
## 96 field units, as Gunny's screen frame splits into ten) is 9.6 px. The frame shows what the camera sees.
const MAP_AREA := Rect2(8, 21, 144, 81)
const MAP_SCALE := 0.1
const MAP_COLUMNS := 10
const MAP_FRAME := Color("#fff4da")
const POWER_STRIP_AT := Vector2(194, 14)
const POWER_STRIP_SIZE := Vector2(486, 82)
const POWER_BAR := Rect2(0, 28, 486, 25)
## The 498 × 20 fill at 1000 × 600 scales to 478 × 18 at 960 × 540.
const POWER_SCALE := Rect2(4, 31, 478, 18)
const POWER_RULER_H := 38.0
const POWER_LIGHT := Color("#ffc36c")
const POWER_GREY := Color("#637686")
const POWER_MARK := Color("#8eeaff")
const GAUGE_BACK := Color("#12202c")
const GAUGE_EDGE := Color("#5f8290")
const GAUGE_INK := Color("#e3eff4")
const GAUGE_MUTED := Color("#abcedc")
const SKILL_TITLES := ["Khiên"]
const SKILL_ARMED := ["Đã bật khiên"]
const DAMAGE_ITEMS := [Rules.Item.DAMAGE_30, Rules.Item.DAMAGE_50]
const DAMAGE_TITLES := ["+30%", "+50%"]
const DAMAGE_KEYS := [1, 8]
const ITEM_TITLES := ["+1", "+2", "x3", "Băng", "Bay"]
const ITEM_EFFECTS := [
	"Bắn thêm 1 lượt cùng góc và lực. Mỗi viên 90% sát thương",
	"Bắn thêm 2 lượt cùng góc và lực. Mỗi viên 60% sát thương",
	"Mỗi lượt bắn tỏa 3 tia. Mỗi tia 50% sát thương. Dùng kèm +1 hoặc +2",
	"Không gây sát thương. Đối thủ trong vùng nổ bỏ 2 lượt, tan băng khi bị bắn trúng. 1 lần mỗi trận",
	"Không gây sát thương. Bay tới chỗ đạn đáp, góc mở rộng 0–90°. 1 lần mỗi trận",
]

var hp_labels: Array[Label] = []
var hp_bars: Array[ProgressBar] = []
var stamina_labels: Array[Label] = []
var stamina_bars: Array[ProgressBar] = []
var rage_labels: Array[Label] = []
var rage_bars: Array[ProgressBar] = []
var player_cards: Array[Panel] = []
var active_styles: Array[StyleBoxFlat] = []
var skill_buttons: Array[Button] = []
## +30% and +50% damage items, shown in the skill row next to Guard and Rage (SD-12 GM-3).
var damage_buttons: Array[Button] = []
var item_panel: Panel
var items_off_label: Label
var item_buttons: Array[Button] = []
var item_icons: Array[Control] = []
var damage_icons: Array[Control] = []
var damage_styles: Array[StyleBoxFlat] = []
var item_styles: Array[StyleBoxFlat] = []
var icon_styles: Array[StyleBoxFlat] = []
var neutral_style := UI.panel_style(FIELD_PANEL, UI.EDGE)
var previous_active := -2
var active_plate: Panel
var active_name: Label
var active_portrait: Control
var active_seat := 0
var countdown: Label
var countdown_caption: Label
var dock_stats: Array[Label] = []
var dock_bars: Array[ProgressBar] = []
var portraits: Array[PortraitRig] = []
var seat_loadouts: Array[Dictionary] = []
var dial_facing := 1.0
var status_label: Label
var wind_label: Label
var feedback_label: Label
var angle_label: Label
var angle_dial: Control
var dial_angle := 45.0
var dial_min := 15.0
var dial_max := 80.0
var wind_vane: Control
var vane_wind := 0.0
var vane_previous := 0.0
var vane_has_previous := false
var angle_slider: HSlider
var power_label: Label
var angle_down: Button
var angle_up: Button
var map_panel: Panel
## Field rectangle the arena camera shows; the minimap frame and the practice card follow it.
var view_rect := Rect2(Vector2.ZERO, Maps.VIEW_SIZE)
## Click the tick row to set the mark. Hold the lower part of the strip to charge.
var power_strip: Control
var power_enabled := false
var power_value := 0.0
## Player-set force mark (0–1), or -1 when unset. Kept between turns like Gunny's ruling slider.
var power_mark := -1.0
var ruler_dragging := false
var strip_held := false
var last_power := -1.0
var map_state: Rules
var practice := false
var player_titles: Array[Label] = []
var restart_button: Button
var hub_button: Button
var skills_title: Label
var skills_toggle: Button
var wind_button: Button
var rage_button: Button
var pass_button: Button
var forecast_panel: Panel
var forecast_chips: Array[Panel] = []
var forecast_seats: Array[Label] = []
var forecast_note: Label
var forecast_styles: Array[StyleBoxFlat] = [UI.panel_style(FIELD_PANEL, UI.EDGE, 6),
	UI.panel_style(FIELD_PANEL, AMBER, 6)]
var target_break_label: Label
var movement_panel: Panel
var movement_label: Label
var movement_buttons: Array[Button] = []
var help_button: Button
var help_panel: Panel
var help_overlay: ColorRect
var help_close: Button
var reward_overlay: ColorRect
var reward_title: Label
var reward_message: Label
var reward_cards: Array[Button] = []
var reward_replay: Button
var reward_room: Button
## Experience strip under the reward cards (SD-13 LV-3): level and gain, progress bar, count.
var reward_xp_label: Label
var reward_xp_bar: ProgressBar
var reward_xp_count: Label


func _ready() -> void:
	_add_player_card(0, 20)
	_add_player_card(1, 563)
	var summary := UI.panel(self, Rect2(307, 10, 346, 86), FIELD_PANEL)
	status_label = _centered_label(summary, Rect2(50, 2, 246, 19), 12)
	feedback_label = _centered_label(summary, Rect2(50, 69, 246, 15), 11, UI.MUTED)
	feedback_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# Hovering a trimmed line shows it in full.
	feedback_label.mouse_filter = Control.MOUSE_FILTER_PASS

	# The label keeps the wind in words for tooltips and tests; the vane control draws it.
	wind_label = _centered_label(summary, Rect2(50, 22, 200, 22), 12, AMBER)
	wind_label.visible = false
	wind_vane = Control.new()
	wind_vane.position = Vector2(50, 20)
	wind_vane.size = Vector2(246, 48)
	wind_vane.mouse_filter = Control.MOUSE_FILTER_PASS
	summary.add_child(wind_vane)
	wind_vane.draw.connect(_draw_wind_vane)
	countdown = _centered_label(self, Rect2(404, 112, 152, 77), 55, AMBER)
	countdown.add_theme_font_override("font", Style.SERIF)
	countdown.add_theme_color_override("font_shadow_color", Color("#132536"))
	countdown.add_theme_constant_override("shadow_offset_y", 3)
	countdown_caption = _centered_label(self, Rect2(407, 181, 146, 23), 13)
	countdown_caption.text = "Giây còn lại"
	countdown_caption.add_theme_color_override("font_outline_color", Color("#132536"))
	countdown_caption.add_theme_constant_override("outline_size", 3)
	_build_forecast()
	active_plate = UI.panel(self, Rect2(12, 10, 176, 54), FIELD_PANEL)
	active_portrait = UI.panel(active_plate, Rect2(6, 5, 38, 43), UI.EDGE)
	active_portrait.clip_contents = true
	active_portrait.draw.connect(func() -> void: _draw_portrait(active_portrait, active_seat))
	UI.label(active_plate, Rect2(52, 5, 118, 16), "Đến lượt", 12)
	active_name = Style.label(active_plate, Rect2(52, 23, 120, 26), "", 13)
	for seat in range(2):
		var token := UI.panel(summary, Rect2(6 + 290 * seat, 6, 44, 50), UI.EDGE)
		token.clip_contents = true
		token.draw.connect(_draw_portrait.bind(token, seat))
		var seat_tag := UI.panel(token, Rect2(0, 35, 44, 15), Color("#142c42dc"))
		_centered_label(seat_tag, Rect2(0, 0, 44, 15), 10, UI.PLAYERS[seat]).text = "P%d" % (seat + 1)
	map_panel = UI.panel(self, Rect2(788, 10, 160, 110), FIELD_PANEL)
	UI.label(map_panel, Rect2(8, 2, 144, 18), "Bản đồ  ·  1 ô = 1/10 màn", 11, UI.MUTED)
	map_panel.draw.connect(_draw_map)
	map_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	map_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	map_panel.tooltip_text = "Bấm hoặc kéo để xem chỗ khác trên sân. V: xem đối thủ hoặc quay về."
	map_panel.gui_input.connect(_on_map_input)
	restart_button = UI.button(self, Rect2(752, 384, 62, 32), "Chơi lại")
	restart_button.add_theme_font_size_override("font_size", 14)
	restart_button.tooltip_text = "Chơi lại  ·  R"
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	hub_button = UI.button(self, Rect2(820, 384, 126, 32), "Về phòng")
	hub_button.add_theme_font_size_override("font_size", 14)
	hub_button.tooltip_text = "Về phòng chọn sân  ·  Esc"
	hub_button.pressed.connect(func() -> void: hub_requested.emit())
	help_button = UI.button(self, Rect2(716, 384, 30, 32), "?")
	help_button.focus_mode = Control.FOCUS_NONE
	help_button.tooltip_text = "Hướng dẫn  ·  H"
	help_button.pressed.connect(func() -> void: set_help_open(not help_open()))
	pass_button = UI.button(self, Rect2(657, 384, 55, 32), "Bỏ lượt")
	pass_button.add_theme_font_size_override("font_size", 12)
	pass_button.focus_mode = Control.FOCUS_NONE
	pass_button.tooltip_text = "Bỏ lượt ngay, nhận %d Nộ. Hoàn thể lực hỗ trợ đã chọn  ·  P" % Rules.PASS_RAGE
	pass_button.pressed.connect(func() -> void: pass_requested.emit())
	movement_panel = UI.panel(self, Rect2(128, 384, 195, 32), FIELD_PANEL)
	movement_label = _centered_label(movement_panel, Rect2(38, 4, 119, 24), 12)
	for direction in [-1, 1]:
		var x := 4 if direction == -1 else 161
		var button := UI.button(movement_panel, Rect2(x, 2, 30, 28), "←" if direction == -1 else "→")
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 14)
		button.button_down.connect(func() -> void: movement_started.emit(direction))
		button.button_up.connect(func() -> void: movement_stopped.emit(direction))
		movement_buttons.append(button)

	item_panel = UI.panel(self, Rect2(847, 126, 101, 254), FIELD_PANEL)
	items_off_label = _centered_label(item_panel, Rect2(4, 32, 93, 51), 13, UI.MUTED)
	items_off_label.text = "Hỗ trợ trận\nđã tắt"
	_centered_label(item_panel, Rect2(0, 3, 101, 23), 13).text = "Hỗ trợ trận"
	for item in range(ITEM_TITLES.size()):
		var button := UI.button(item_panel, Rect2(7, 29 + item * 43, 87, 38), "")
		button.focus_mode = Control.FOCUS_NONE
		button.clip_text = true
		button.add_theme_font_size_override("font_size", 12)
		button.tooltip_text = "%s. Tốn %d thể lực. Phím %d." % [ITEM_EFFECTS[item], Rules.ITEM_COSTS[item], item + 3]
		button.pressed.connect(func() -> void: item_requested.emit(item))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var icon := ItemIcon.new(item)
		icon.position = Vector2(4, 4)
		button.add_child(icon)
		item_icons.append(icon)
		item_buttons.append(button)
	var selected := UI.panel_style(Color("#4a3b22"), AMBER, 8)
	selected.set_border_width_all(2)
	var base: Button = item_buttons[0]
	item_styles = [selected, UI.panel_style(Color("#5a4829"), AMBER, 8),
		base.get_theme_stylebox("normal"), base.get_theme_stylebox("hover")]
	# Item-column buttons carry an icon at the left, so their label needs room; damage buttons keep the plain styles.
	for style in item_styles:
		var padded: StyleBoxFlat = style.duplicate()
		padded.content_margin_left = 38.0
		icon_styles.append(padded)
		var compact: StyleBoxFlat = style.duplicate()
		compact.content_margin_left = 28.0
		compact.content_margin_right = 2.0
		damage_styles.append(compact)

	var dock := UI.panel(self, Rect2(11, 424, 938, 106), DOCK_FILL)
	dock.add_theme_stylebox_override("panel", UI.panel_style(DOCK_FILL, DOCK_EDGE, 13))
	var aim_panel := UI.panel(dock, Rect2(8, 8, 151, 86), Color.TRANSPARENT)
	# The angle section keeps the deep green of the original dock; only the power side is neutral grey.
	aim_panel.add_theme_stylebox_override("panel", UI.panel_style(ANGLE_FILL, ANGLE_EDGE, 10))
	angle_dial = Control.new()
	angle_dial.size = Vector2(63, 54)
	angle_dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aim_panel.add_child(angle_dial)
	angle_dial.draw.connect(_draw_angle_dial)
	angle_label = _centered_label(aim_panel, Rect2(6, 27, 52, 21), 14)
	angle_slider = HSlider.new()
	angle_slider.position = Vector2(7, 58)
	angle_slider.size = Vector2(94, 20)
	angle_slider.min_value = Rules.MIN_ANGLE
	angle_slider.max_value = Rules.MAX_ANGLE
	angle_slider.step = 1.0
	angle_slider.focus_mode = Control.FOCUS_NONE
	angle_slider.tooltip_text = "Kéo để chỉnh góc từ 15° đến 80° (Bay: 0° đến 90°)"
	angle_slider.value_changed.connect(func(value: float) -> void: angle_selected.emit(value))
	aim_panel.add_child(angle_slider)
	angle_down = UI.button(aim_panel, Rect2(64, 4, 33, 23), "↓")
	angle_up = UI.button(aim_panel, Rect2(64, 31, 33, 23), "↑")
	angle_down.focus_mode = Control.FOCUS_NONE
	angle_up.focus_mode = Control.FOCUS_NONE
	angle_down.pressed.connect(func() -> void: angle_adjusted.emit(-1.0))
	angle_up.pressed.connect(func() -> void: angle_adjusted.emit(1.0))

	# Gunny 4.1 power strip: no fire button. Hold on the strip (or Space) to charge, release to fire.
	# The ruler takes a click to set a force mark. The grey fill is the previous shot.
	power_label = UI.label(dock, Rect2(194, 15, 150, 22), "", 17, GAUGE_INK)
	power_strip = Control.new()
	power_strip.position = POWER_STRIP_AT
	power_strip.size = POWER_STRIP_SIZE
	power_strip.mouse_filter = Control.MOUSE_FILTER_STOP
	power_strip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	power_strip.tooltip_text = "Bấm hoặc kéo trên hàng vạch để đặt mốc từng 1%. Chuột phải để xóa. Giữ phần dưới thanh hoặc Space để tích lực, thả để bắn."
	power_strip.set("accessibility_name", "Thanh lực")
	dock.add_child(power_strip)
	power_strip.draw.connect(_draw_power_strip)
	power_strip.gui_input.connect(_power_strip_input)

	var numbers := UI.panel(dock, Rect2(717, 8, 212, 90), Color("#1b1e22", 0.9))
	numbers.add_theme_stylebox_override("panel", UI.panel_style(Color("#1b1e22", 0.9), DOCK_EDGE, 8))
	for i in range(3):
		dock_stats.append(UI.label(numbers, Rect2(9, 2 + i * 28, 193, 19), "", 12))
		dock_bars.append(UI.meter(numbers, Rect2(9, 21 + i * 28, 193, 6), [UI.P1, AMBER, RAGE_COLOR][i]))
		dock_bars[i].add_theme_stylebox_override("background", UI.panel_style(DOCK_TRACK, Color.TRANSPARENT, 4))
	var skills := UI.panel(self, Rect2(328, 384, 325, 32), FIELD_PANEL)
	skills_title = UI.label(self, Rect2(133, 384, 193, 28), "", 12, UI.INK)
	skills_title.visible = false
	for slot in range(DAMAGE_ITEMS.size()):
		var item: int = DAMAGE_ITEMS[slot]
		var damage := UI.button(skills, Rect2(4 + slot * 80, 2, 78, 28), "")
		damage.clip_text = true
		damage.add_theme_font_size_override("font_size", 12)
		damage.focus_mode = Control.FOCUS_NONE
		damage.pressed.connect(func() -> void: item_requested.emit(item))
		damage.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var damage_icon := ItemIcon.new(item, 24.0)
		damage_icon.position = Vector2(2, 2)
		damage.add_child(damage_icon)
		damage_icons.append(damage_icon)
		damage_buttons.append(damage)
	_add_skill(skills, 164, Rules.Skill.GUARD,
		"Giảm 50% sát thương nhận cho đến đầu lượt sau")
	rage_button = UI.button(skills, Rect2(244, 2, 77, 28), "Nộ")
	rage_button.add_theme_font_size_override("font_size", 12)
	rage_button.add_theme_color_override("font_color", RAGE_COLOR)
	rage_button.add_theme_color_override("font_hover_color", RAGE_COLOR)
	rage_button.focus_mode = Control.FOCUS_NONE
	rage_button.tooltip_text = "Đầy Nộ để tăng sát thương phát kế theo Pow của vũ khí, cộng dồn với +30% và +50%, không dùng cùng x3. Bấm lại để hủy. Phím Q."
	rage_button.pressed.connect(func() -> void: rage_requested.emit())
	skills_toggle = UI.button(skills, Rect2(4, 2, 103, 28), "Kỹ năng: Tắt")
	skills_toggle.add_theme_font_size_override("font_size", 13)
	skills_toggle.focus_mode = Control.FOCUS_NONE
	skills_toggle.tooltip_text = "Bật hoặc tắt +30% và hỗ trợ trận. Đổi sẽ hồi đầy thể lực."
	skills_toggle.pressed.connect(func() -> void: skills_toggled.emit())
	wind_button = UI.button(skills, Rect2(227, 2, 94, 28), "Đổi gió")
	wind_button.add_theme_font_size_override("font_size", 13)
	wind_button.focus_mode = Control.FOCUS_NONE
	wind_button.tooltip_text = "Lấy gió mới. Gió giữ nguyên nếu không đổi. Phím W."
	wind_button.pressed.connect(func() -> void: wind_requested.emit())
	skills_toggle.visible = false
	wind_button.visible = false


## Switch the HUD between the 1v1 layout and the practice range layout.
func configure(practice_mode: bool, items_enabled: bool, loadouts: Array[Dictionary]) -> void:
	seat_loadouts = loadouts
	for seat in range(loadouts.size()):
		portraits.append(PortraitRig.new(Catalog.fitting_look(loadouts[seat]), UI.PLAYERS[seat]))
	active_plate.visible = not practice_mode
	for card in player_cards:
		card.visible = practice_mode
	practice = practice_mode
	movement_panel.visible = not practice
	pass_button.visible = not practice
	forecast_panel.visible = not practice
	items_off_label.visible = not items_enabled
	for item in range(item_buttons.size()):
		item_buttons[item].visible = items_enabled and (not practice or item < Rules.Item.FREEZE)
	if practice:
		item_panel.size.y = 171
		skills_title.visible = true
	skills_toggle.visible = practice
	wind_button.visible = practice
	rage_button.visible = not practice
	skill_buttons[Rules.Skill.GUARD].visible = not practice
	for index in range(2):
		rage_labels[index].visible = not practice
		rage_bars[index].visible = not practice
	if practice:
		var boost := damage_buttons[0]
		boost.position = Vector2(112, 2)
		boost.size = Vector2(109, 28)
		damage_buttons[1].visible = false
		player_titles[1].text = "Bia"
		target_break_label = UI.label(player_cards[1], Rect2(8, 43, 147, 16), "", 13, UI.MUTED)
		stamina_bars[1].visible = false
		restart_button.text = "Đặt lại"
		restart_button.tooltip_text = "Hồi bia, xóa bộ đếm và đổi gió  ·  R"
	_build_help(items_enabled)
	if not practice:
		_build_rewards()


func refresh(state: Rules, angle: float, power: float, charging: bool, last_shot: String) -> void:
	var aiming := state.phase == Rules.Phase.AIM
	var finished := state.phase == Rules.Phase.FINISHED
	var highlighted := state.active if not finished else state.winner
	for index in range(2):
		var feet := state.feet[index]
		var screen_feet := feet - view_rect.position
		player_cards[index].position = Vector2(clampf(screen_feet.x - 81, 8, Maps.VIEW_SIZE.x - 170), screen_feet.y - 153)
		hp_labels[index].text = "%d / %d HP" % [state.health[index], state.max_hp[index]]
		hp_bars[index].max_value = state.max_hp[index]
		hp_bars[index].value = state.health[index]
		var shield := "  ·  Khiên" if state.guarding[index] else ""
		if state.frozen[index] > 0:
			shield += "  ·  Băng %d" % state.frozen[index]
		stamina_labels[index].text = "Thể lực  %d%s" % [state.stamina[index], shield]
		stamina_bars[index].max_value = state.stamina_cap(index)
		stamina_bars[index].value = state.stamina[index]
		rage_labels[index].text = "Nộ %d%%" % state.rage[index]
		rage_bars[index].value = state.rage[index]
		if previous_active != highlighted:
			var style := active_styles[index] if highlighted == index else neutral_style
			player_cards[index].add_theme_stylebox_override("panel", style)
	if player_cards[0].get_rect().intersects(player_cards[1].get_rect()):
		player_cards[1].position.y = player_cards[0].position.y - player_cards[1].size.y - 5.0
	if practice:
		if not state.skills_enabled:
			stamina_labels[0].text = "Thể lực  —  Kỹ năng tắt"
		stamina_bars[0].modulate = Color(1, 1, 1, 1.0 if state.skills_enabled else 0.35)
		stamina_labels[1].text = "Trúng %d / %d phát" % [state.hits, state.shots]
		target_break_label.text = "Vỡ sau %d phát" % state.shots_to_break if state.shots_to_break > 0 else "Chưa vỡ"
		skills_title.text = "Công cụ tập  ·  Kỹ năng đang %s" % ("bật" if state.skills_enabled else "tắt")
		skills_toggle.text = "Kỹ năng: %s" % ("Bật" if state.skills_enabled else "Tắt")
		skills_toggle.disabled = not aiming
		wind_button.disabled = not aiming
	else:
		movement_label.text = "Đi còn %d" % floori(state.walk_left())
		for button in movement_buttons:
			button.disabled = not aiming or charging or not state.can_move()
		rage_button.disabled = not state.can_toggle_rage()
		rage_button.text = "Đã bật Nộ" if state.rage_armed else "Nộ"
		pass_button.disabled = not state.can_pass_turn() or charging
		_refresh_forecast(state)
	if active_seat != state.active:
		active_seat = state.active
		active_portrait.queue_redraw()
	if not practice and seat_loadouts.size() > active_seat:
		var weapon := Catalog.weapon(seat_loadouts[active_seat])
		var title: String = "Súng chuẩn" if weapon.get("weapon_id") == "standard" else weapon.get("name", "Súng chuẩn")
		active_name.text = "P%d · %s" % [active_seat + 1, title]
		active_name.add_theme_color_override("font_color", UI.PLAYERS[active_seat])
	countdown.visible = aiming and not practice
	countdown_caption.visible = countdown.visible
	countdown_caption.text = "Tạm dừng" if charging else "Giây còn lại"
	countdown.text = "%02d" % ceili(state.aim_ticks / 60.0)
	dock_stats[0].text = "HP   %d / %d" % [state.health[state.active], state.max_hp[state.active]]
	dock_stats[1].text = "Thể lực   %d / %d" % [state.stamina[state.active], state.stamina_cap(state.active)]
	dock_stats[2].text = "Nộ   %d%%" % state.rage[state.active]
	dock_bars[0].max_value = state.max_hp[state.active]
	dock_bars[0].value = state.health[state.active]
	dock_bars[1].max_value = state.stamina_cap(state.active)
	dock_bars[1].value = state.stamina[state.active]
	dock_bars[2].value = state.rage[state.active]
	previous_active = highlighted
	status_label.text = _status(state, charging)
	status_label.add_theme_color_override("font_color", UI.PLAYERS[highlighted] if highlighted >= 0 else UI.INK)
	wind_label.text = _wind_text(state.wind)
	vane_wind = state.wind
	var previous_wind := state.last_aim_wind[state.active]
	vane_has_previous = not state.practice and not is_nan(previous_wind)
	wind_vane.tooltip_text = wind_label.text
	if vane_has_previous:
		vane_previous = previous_wind
		wind_vane.tooltip_text += "\nHiệp trước của P%d: %s" % [state.active + 1, _wind_text(previous_wind)]
	wind_vane.queue_redraw()
	wind_label.tooltip_text = "Giữ nguyên gió giữa các phát" if practice else ""
	feedback_label.text = last_shot
	feedback_label.tooltip_text = last_shot
	angle_label.text = "%d°" % roundi(angle)
	if not is_equal_approx(dial_min, state.min_angle()) or not is_equal_approx(dial_max, state.max_angle()):
		dial_min = state.min_angle()
		dial_max = state.max_angle()
		angle_dial.queue_redraw()
	if not is_equal_approx(dial_angle, angle) or dial_facing != state.facing[state.active]:
		dial_facing = state.facing[state.active]
		dial_angle = angle
		angle_dial.queue_redraw()
	angle_slider.tooltip_text = "Góc ngắm: %d–%d°. ↑/↓ chỉnh từng 1°." % [state.min_angle(), state.max_angle()]
	angle_slider.min_value = state.min_angle()
	angle_slider.max_value = state.max_angle()
	angle_slider.set_value_no_signal(angle)
	angle_slider.editable = aiming
	angle_down.disabled = not aiming
	angle_up.disabled = not aiming
	power_enabled = aiming
	if not charging:
		strip_held = false
	power_label.text = "Lực  %d%%" % roundi(power * 100.0)
	power_value = power
	power_strip.modulate.a = 1.0 if aiming else 0.6
	power_strip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if aiming else Control.CURSOR_ARROW
	for skill in range(skill_buttons.size()):
		var armed: bool = state.guarding[state.active]
		var button := skill_buttons[skill]
		button.disabled = not state.can_use_skill(skill)
		button.text = SKILL_ARMED[skill] if armed else _skill_text(skill)
		button.add_theme_color_override("font_disabled_color", AMBER if armed else UI.MUTED)
	_refresh_damage_items(state)
	for item in range(item_buttons.size()):
		var button := item_buttons[item]
		var chosen := state.item_selected(item)
		button.disabled = not state.can_toggle_item(item)
		var charges := state.charges_left(item)
		var cost := "hết" if charges == 0 else str(Rules.ITEM_COSTS[item])
		var charge_text := " ×%d" % charges if charges >= 0 else ""
		button.text = "%s%s%s\n%s TL" % ["✓ " if chosen else "", ITEM_TITLES[item], charge_text, cost]
		item_icons[item].set_dimmed(button.disabled and not chosen)
		var blocked := ""
		if button.disabled:
			if charges == 0:
				blocked = "Hết lượt dùng."
			elif not aiming:
				blocked = "Chỉ chọn khi đang ngắm."
			elif state.stamina[state.active] < Rules.ITEM_COSTS[item]:
				blocked = _stamina_shortfall(state, item)
			else:
				blocked = "Đang có hỗ trợ xung đột."
		button.tooltip_text = "%s · Phím %d. %s" % [ITEM_EFFECTS[item], item + 3, blocked]
		if chosen:
			button.add_theme_stylebox_override("normal", icon_styles[0])
			button.add_theme_stylebox_override("hover", icon_styles[1])
			button.add_theme_color_override("font_color", AMBER)
			button.add_theme_color_override("font_hover_color", AMBER)
		else:
			button.add_theme_stylebox_override("normal", icon_styles[2])
			button.add_theme_stylebox_override("hover", icon_styles[3])
			button.remove_theme_color_override("font_color")
			button.remove_theme_color_override("font_hover_color")
	map_state = state
	map_panel.queue_redraw()
	power_strip.queue_redraw()


func help_open() -> bool:
	return help_overlay != null and help_overlay.visible


func set_help_open(open: bool) -> void:
	if help_overlay == null or help_open() == open:
		return
	help_overlay.visible = open
	if open:
		help_close.grab_focus()
		help_opened.emit()


func reward_open() -> bool:
	return reward_overlay != null and reward_overlay.visible


func show_rewards(state: Rules, xp_before := 0, xp_gain := 0) -> void:
	_show_experience(xp_before, xp_gain)
	set_help_open(false)
	restart_button.hide()
	hub_button.hide()
	help_button.hide()
	reward_title.text = _status(state, false)
	reward_title.add_theme_color_override("font_color", UI.PLAYERS[state.winner] if state.winner >= 0 else UI.INK)
	reward_message.text = "Chọn một thẻ để nhận thưởng."
	for card in reward_cards:
		card.text = "✦\nLật thẻ"
		card.disabled = false
	reward_replay.disabled = true
	reward_room.disabled = true
	reward_overlay.show()
	reward_cards[0].grab_focus()


func show_reward_result(card_index: int, gold: int, shards: int, stones: int) -> void:
	for card in reward_cards:
		card.disabled = true
	var selected := reward_cards[card_index]
	reward_room.disabled = false
	if gold > 0:
		selected.text = "+%d Vàng\n+%d mảnh kính" % [gold, shards]
		selected.add_theme_color_override("font_disabled_color", AMBER)
		reward_message.text = "Đã lưu thưởng · Thêm %d đá vào Túi." % stones if stones > 0 else "Đã lưu phần thưởng vào hồ sơ."
		reward_replay.disabled = false
		reward_replay.grab_focus()
	else:
		reward_message.text = "Chưa lưu được thưởng. Hãy thử lại hoặc về phòng."
		selected.text = "Thử lưu lại"
		selected.disabled = false
		selected.grab_focus()


## P1's level, the experience just earned and the progress bar. A level-up turns the strip amber and names
## the new base HP so the next duel's HP change is not a surprise.
func _show_experience(xp_before: int, xp_gain: int) -> void:
	var after := xp_before + xp_gain
	var old_level := Level.level_for_xp(xp_before)
	var level := Level.level_for_xp(after)
	var progress := Level.progress(after)
	reward_xp_bar.max_value = maxi(1, progress.y)
	reward_xp_bar.value = progress.y if progress.y == 0 else progress.x
	reward_xp_count.text = "Tối đa" if progress.y == 0 else "%d / %d" % [progress.x, progress.y]
	var color := AMBER if level > old_level else UI.INK
	if xp_gain <= 0:
		reward_xp_label.text = "Cấp %d  ·  Chưa lưu được KN" % level
		color = UI.MUTED
	elif level > old_level:
		reward_xp_label.text = "Lên cấp %d!  +%d KN  ·  HP %d → %d" % [level, xp_gain, Level.base_hp(old_level), Level.base_hp(level)]
	else:
		reward_xp_label.text = "Cấp %d   +%d KN" % [level, xp_gain]
	# The level-up line needs the bar's room; the count still shows progress into the new level.
	var levelled := xp_gain > 0 and level > old_level
	reward_xp_bar.visible = not levelled
	reward_xp_label.size.x = 354.0 if levelled else 250.0
	reward_xp_label.add_theme_color_override("font_color", color)
	reward_xp_count.add_theme_color_override("font_color", color)


func close_rewards() -> void:
	reward_overlay.hide()
	for card in reward_cards:
		card.remove_theme_color_override("font_disabled_color")
	restart_button.show()
	hub_button.show()
	help_button.show()


func _build_rewards() -> void:
	reward_overlay = ColorRect.new()
	reward_overlay.color = Color("#081622", 0.78)
	reward_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(reward_overlay)
	var panel := UI.panel(reward_overlay, Rect2(220, 85, 520, 370))
	panel.add_theme_stylebox_override("panel", UI.panel_style(UI.PANEL, AMBER, 16))
	reward_title = _centered_label(panel, Rect2(20, 21, 480, 45), 32)
	reward_message = _centered_label(panel, Rect2(20, 69, 480, 28), 17, UI.MUTED)
	for index in range(3):
		var card := UI.button(panel, Rect2(46 + index * 148, 114, 132, 124), "")
		card.add_theme_stylebox_override("normal", UI.panel_style(Color("#243953"), AMBER, 12))
		card.add_theme_stylebox_override("disabled", UI.panel_style(Color("#17283c"), UI.EDGE, 12))
		card.pressed.connect(func() -> void: reward_requested.emit(index))
		reward_cards.append(card)
	reward_xp_label = UI.label(panel, Rect2(46, 254, 250, 24), "", 15)
	reward_xp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reward_xp_label.clip_text = true
	reward_xp_bar = UI.meter(panel, Rect2(300, 262, 100, 8), AMBER)
	reward_xp_count = UI.label(panel, Rect2(406, 254, 70, 24), "", 13, UI.MUTED)
	reward_xp_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	reward_xp_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reward_room = UI.button(panel, Rect2(110, 303, 140, 43), "Về phòng")
	reward_room.pressed.connect(func() -> void: hub_requested.emit())
	reward_replay = UI.button(panel, Rect2(270, 303, 140, 43), "Chơi lại", true)
	reward_replay.pressed.connect(func() -> void: restart_requested.emit())
	reward_overlay.hide()


## All key bindings and rule reminders live in one panel so the match HUD only shows state.
func _build_help(items_enabled: bool) -> void:
	help_overlay = ColorRect.new()
	help_overlay.color = Color("#081622", 0.72)
	help_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(help_overlay)
	help_panel = UI.panel(help_overlay, Rect2(90, 62, 780, 416))
	var style := UI.panel_style(Color(UI.PANEL, 0.97), AMBER)
	style.set_border_width_all(2)
	help_panel.add_theme_stylebox_override("panel", style)
	UI.label(help_panel, Rect2(22, 12, 400, 30), "Hướng dẫn" + ("  ·  Phòng tập" if practice else ""), 21, AMBER)
	help_close = UI.button(help_panel, Rect2(650, 12, 110, 34), "Đóng · H")
	help_close.add_theme_font_size_override("font_size", 15)
	help_close.pressed.connect(func() -> void: set_help_open(false))
	var costs := Rules.ITEM_COSTS
	var controls := [
		"↑ ↓    Chạm để chỉnh 1° · Giữ để lặp",
		"Space / Thanh lực    Giữ rồi thả",
		"1 / 8    Đạo cụ +30% / +50% sát thương",
	]
	var rules: Array[String] = []
	if practice:
		controls[2] = "1    Đạo cụ +30% sát thương"
		controls.append_array(["3 – 5    Chọn +1, +2, x3", "W    Đổi gió", "V    Xem bia / về chỗ mình", "R    Đặt lại bia", "Esc    Về phòng", "H    Mở hoặc đóng hướng dẫn"])
		rules.append_array([
			"Gió giữ nguyên giữa các phát. Bắn thử rồi chỉnh.",
			"Bật Kỹ năng để dùng +30%, +1, +2, x3. Thể lực hồi đầy sau mỗi phát.",
		])
	else:
		controls.insert(2, "← →    Di chuyển, 1 thể lực mỗi bước")
		controls.append("2    Khiên")
		if items_enabled:
			controls.append("3 – 7    Chọn hỗ trợ trận")
		controls.append_array(["Q    Bật hoặc hủy Nộ", "P    Bỏ lượt, +%d Nộ" % Rules.PASS_RAGE,
			"V    Xem đối thủ / về chỗ mình", "R    Chơi lại", "Esc    Về phòng", "H    Mở hoặc đóng hướng dẫn"])
		rules.append("Mỗi lượt có %d thể lực, thêm 1 cho mỗi 30 Nhanh. Thể lực đã tiêu làm lượt sau đến chậm hơn." % Rules.MAX_STAMINA)
		if items_enabled:
			rules.append("Kỹ năng và hỗ trợ trận dùng chung thể lực. Bỏ chọn trước khi bắn để hoàn lại.")
	rules.append("+30%% · %d, +50%% · %d: tăng sát thương phát này, cộng dồn với nhau và với Nộ." % [
		Rules.ITEM_COSTS[Rules.Item.DAMAGE_30], Rules.ITEM_COSTS[Rules.Item.DAMAGE_50]])
	if not practice:
		rules.append("Khiên · %d: giảm 50%% sát thương nhận tới lượt sau." % Rules.SKILL_COSTS[Rules.Skill.GUARD])
	if items_enabled:
		rules.append_array([
			"+1 · %d: thêm 1 lượt, mỗi viên 90%%." % costs[Rules.Item.PLUS_ONE],
			"+2 · %d: thêm 2 lượt, mỗi viên 60%%." % costs[Rules.Item.PLUS_TWO],
			"x3 · %d: tỏa 3 tia, mỗi tia 50%%. Đi kèm +1 hoặc +2." % costs[Rules.Item.TRIPLE],
		])
		if not practice:
			rules.append_array([
				"Băng · %d: đối thủ trong vùng nổ bỏ 2 lượt. 1 lần mỗi trận." % costs[Rules.Item.FREEZE],
				"Bay · %d: bay tới chỗ đạn đáp, góc 0–90°. 1 lần mỗi trận." % costs[Rules.Item.TELEPORT],
			])
	if not practice:
		rules.append("Nộ: +%d mỗi phát, +%d bỏ lượt, +1 mỗi %d HP mất. Cấm x3." % [Rules.SHOT_RAGE, Rules.PASS_RAGE, Rules.RAGE_HP_PER_POINT])
	_help_column(Rect2(22, 56, 290, 348), "Điều khiển", "\n".join(controls))
	var rules_title := "Mẹo và hỗ trợ" if practice else "Thể lực"
	if not practice and items_enabled:
		rules_title += " và hỗ trợ"
	_help_column(Rect2(330, 56, 430, 348), rules_title, "\n".join(rules))
	help_overlay.hide()


func _help_column(bounds: Rect2, title: String, body: String) -> void:
	UI.label(help_panel, Rect2(bounds.position, Vector2(bounds.size.x, 24)), title, 16, UI.MUTED)
	var text := UI.label(help_panel, Rect2(bounds.position + Vector2(0, 28), bounds.size - Vector2(0, 28)), body, 15)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_constant_override("line_spacing", 3)


func _add_player_card(index: int, x: int) -> void:
	var accent: Color = UI.PLAYERS[index]
	var card := UI.panel(self, Rect2(x, 14, 161, 60), FIELD_PANEL)
	player_titles.append(UI.label(card, Rect2(8, 1, 40, 20), "P%d" % (index + 1), 15, accent))
	var hp := UI.label(card, Rect2(48, 1, 105, 20), "", 13)
	hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hp_labels.append(hp)
	hp_bars.append(UI.meter(card, Rect2(8, 22, 145, 5), accent))
	stamina_labels.append(UI.label(card, Rect2(8, 26, 145, 18), "", 12, UI.MUTED))
	stamina_bars.append(UI.meter(card, Rect2(8, 44, 145, 4), AMBER))
	rage_labels.append(UI.label(card, Rect2(8, 46, 76, 14), "", 10, RAGE_COLOR))
	rage_bars.append(UI.meter(card, Rect2(75, 51, 78, 4), RAGE_COLOR))
	player_cards.append(card)
	active_styles.append(UI.panel_style(FIELD_PANEL, accent))


func _skill_text(skill: int) -> String:
	return "%s · %d" % [SKILL_TITLES[skill], Rules.SKILL_COSTS[skill]]


## Tooltip reason for an item the seat cannot afford, e.g. "Thiếu 23 thể lực (còn 87, cần 110)."
func _stamina_shortfall(state: Rules, item: int) -> String:
	var left: int = state.stamina[state.active]
	var cost: int = Rules.ITEM_COSTS[item]
	return "Thiếu %d thể lực (còn %d, cần %d)." % [cost - left, left, cost]


func _refresh_damage_items(state: Rules) -> void:
	var total := state.damage_multiplier(state.weapons[state.active])
	for slot in range(damage_buttons.size()):
		var item: int = DAMAGE_ITEMS[slot]
		var button := damage_buttons[slot]
		var chosen := state.item_selected(item)
		button.disabled = not state.can_toggle_item(item)
		button.text = "%s%s·%d" % ["✓" if chosen else "", DAMAGE_TITLES[slot].trim_prefix("+"), Rules.ITEM_COSTS[item]]
		damage_icons[slot].set_dimmed(button.disabled and not chosen)
		var reason := ""
		if button.disabled and not chosen:
			if state.ammo != Rules.Ammo.NORMAL:
				reason = " Không dùng cùng Băng hoặc Bay."
			elif state.stamina[state.active] < Rules.ITEM_COSTS[item]:
				reason = " " + _stamina_shortfall(state, item)
			else:
				reason = " Chỉ chọn khi đang ngắm."
		button.tooltip_text = "%s sát thương lên đối thủ cho mọi viên của phát này. Cộng dồn với món còn lại và Nộ. Tốn %d thể lực. Phím %d. Hệ số hiện tại ×%s.%s" % [
			DAMAGE_TITLES[slot], Rules.ITEM_COSTS[item], DAMAGE_KEYS[slot], String.num(total, 2), reason]
		button.add_theme_stylebox_override("normal", damage_styles[0] if chosen else damage_styles[2])
		button.add_theme_stylebox_override("hover", damage_styles[1] if chosen else damage_styles[3])
		if chosen:
			button.add_theme_color_override("font_color", AMBER)
			button.add_theme_color_override("font_hover_color", AMBER)
		else:
			button.remove_theme_color_override("font_color")
			button.remove_theme_color_override("font_hover_color")


func _add_skill(parent: Control, x: int, skill: int, effect: String) -> void:
	var cost: int = Rules.SKILL_COSTS[skill]
	var button := UI.button(parent, Rect2(x, 2, 78, 28), "")
	button.clip_text = true
	button.add_theme_font_size_override("font_size", 12)
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = "%s. Tốn %d thể lực." % [effect, cost]
	button.pressed.connect(func() -> void: skill_requested.emit(skill))
	skill_buttons.append(button)


func _process(_delta: float) -> void:
	# The turn marker pulses, so the minimap redraws each frame while a seat is on turn.
	if not PortraitRig.reduced_motion and map_state != null and previous_active >= 0 and is_visible_in_tree():
		map_panel.queue_redraw()


func _draw_map() -> void:
	if map_state == null:
		return
	map_panel.draw_rect(MAP_AREA, Color("#0c1829"))
	# Columns of a tenth of the view, counted from the frame's left edge so distances read the same in and out of it.
	var frame := Rect2(_map_point(view_rect.position, false), view_rect.size * MAP_SCALE)
	var column := frame.size.x / MAP_COLUMNS
	var first := frame.position.x - ceilf((frame.position.x - MAP_AREA.position.x) / column) * column
	var x := first
	while x <= MAP_AREA.end.x + 0.01:
		var inside := x >= frame.position.x - 0.01 and x <= frame.end.x + 0.01
		map_panel.draw_line(Vector2(x, MAP_AREA.position.y), Vector2(x, MAP_AREA.end.y),
			Color("#3a5878") if inside else Color("#1d3048"))
		x += column
	for shape: Rect2 in map_state.terrain:
		var top_left := _map_point(shape.position)
		var bottom_right := _map_point(shape.end)
		map_panel.draw_rect(Rect2(top_left, bottom_right - top_left), Color("#617a94"))
	if map_state.has_impact:
		var marker := _map_point(map_state.impact)
		map_panel.draw_arc(marker, 6.0, 0.0, TAU, 16, AMBER, 1.0, true)
	for index in range(2):
		var color: Color = UI.PLAYERS[index]
		var marker := _map_point(map_state.fighter(index).get_center())
		if previous_active == index:
			# Pulsing ring around the seat on turn, as Gunny's own marker does; still when motion is reduced.
			var beat := 0.0 if PortraitRig.reduced_motion else 0.5 + 0.5 * sin(Time.get_ticks_msec() / 220.0)
			map_panel.draw_arc(marker, 5.0 + 2.5 * beat, 0, TAU, 20, Color(color, 1.0 - 0.5 * beat), 1.5, true)
			if map_state.phase == Rules.Phase.AIM and not (practice and index == 1):
				map_panel.draw_colored_polygon(PackedVector2Array([marker + Vector2(0, -7), marker + Vector2(3.5, -11),
					marker + Vector2(-3.5, -11)]), color)
		color = color if map_state.health[index] > 0 else UI.EDGE
		if practice and index == 1:
			map_panel.draw_colored_polygon(PackedVector2Array([marker + Vector2(0, -5), marker + Vector2(5, 0),
				marker + Vector2(0, 5), marker + Vector2(-5, 0)]), color)
		else:
			map_panel.draw_circle(marker, 3.5, color, true, -1, true)
	if map_state.phase == Rules.Phase.FLIGHT:
		for flight in map_state.flights:
			map_panel.draw_circle(_map_point(flight.position), 2.5, AMBER, true, -1, true)
	map_panel.draw_rect(frame, Color(MAP_FRAME, 0.85), false, 1.0)
	# Half-view tick on the frame's top and bottom, as the Gunny frame marks its centre.
	for edge_y in [frame.position.y, frame.end.y]:
		var mid := Vector2(frame.get_center().x, edge_y)
		map_panel.draw_line(mid + Vector2(0, -2), mid + Vector2(0, 2), MAP_FRAME, 1.0)


func _map_point(point: Vector2, clamped := true) -> Vector2:
	var mapped := MAP_AREA.position + point * MAP_SCALE
	return mapped.clamp(MAP_AREA.position + Vector2(2, 2), MAP_AREA.end - Vector2(2, 2)) if clamped else mapped


func _on_map_input(event: InputEvent) -> void:
	var pressed: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	var dragged: bool = event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0
	if (pressed or dragged) and MAP_AREA.grow(6.0).has_point(event.position):
		camera_requested.emit((event.position - MAP_AREA.position) / MAP_SCALE)
		map_panel.accept_event()


func _draw_angle_dial() -> void:
	var center := Vector2(32, 27)
	var facing := Vector2(dial_facing, 1.0)
	angle_dial.draw_circle(center, 24, Color("#193f4a"), true, -1, true)
	# Wedge of the angles this weapon may use, so the limits are visible before the player tries them.
	var wedge := PackedVector2Array([center])
	var steps := 12
	for step in steps + 1:
		var degree := lerpf(dial_min, dial_max, float(step) / steps)
		wedge.append(center + Vector2.from_angle(-deg_to_rad(degree)) * facing * 22.0)
	angle_dial.draw_colored_polygon(wedge, Color("#3f8f7a", 0.7))
	angle_dial.draw_arc(center, 24, 0, TAU, 32, ANGLE_RING, 1.0, true)
	for degree in [dial_min, dial_max]:
		angle_dial.draw_line(center, center + Vector2.from_angle(-deg_to_rad(degree)) * facing * 24.0, Color("#8fd6bf"), 1.0, true)
	var needle := Vector2.from_angle(-deg_to_rad(dial_angle)) * facing * 20.0
	angle_dial.draw_line(center, center + needle, Color("#0c1d22"), 4.0, true)
	angle_dial.draw_line(center, center + needle, AMBER, 2.0, true)


func _draw_wind_vane() -> void:
	var font := ThemeDB.fallback_font
	var center := Vector2(126, 13)
	wind_vane.draw_string(font, Vector2(17, 18), "Lực gió", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GAUGE_INK)
	var direction := signf(vane_wind)
	var outline: PackedVector2Array
	if direction == 0.0:
		outline = PackedVector2Array([Vector2(-35, -12), Vector2(35, -12), Vector2(44, 0),
			Vector2(35, 12), Vector2(-35, 12), Vector2(-44, 0)])
	else:
		outline = PackedVector2Array([Vector2(-35, -10), Vector2(12, -10), Vector2(12, -14), Vector2(46, 0),
			Vector2(12, 14), Vector2(12, 10), Vector2(-35, 10), Vector2(-43, 0)])
	var mirror := Vector2(-1.0 if direction < 0.0 else 1.0, 1.0)
	for index in outline.size():
		outline[index] = center + outline[index] * mirror
	var tint := GAUGE_EDGE if direction == 0.0 else Color("#8bc7d5")
	wind_vane.draw_colored_polygon(outline, GAUGE_BACK if direction == 0.0 else Color("#193b4d"))
	outline.append(outline[0])
	wind_vane.draw_polyline(outline, tint, 1.5, true)
	if direction != 0.0:
		wind_vane.draw_line(center + Vector2(23 * direction, 0), center + Vector2(39 * direction, 0), tint, 1.0, true)
	var value := _wind_value(vane_wind)
	var value_width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	wind_vane.draw_string(font, center + Vector2(-value_width * 0.5 - 5 * direction, 7), value,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 21, GAUGE_INK if direction == 0.0 else Color("#f8e0a8"))
	if vane_has_previous:
		wind_vane.draw_rect(Rect2(59, 29, 128, 18), GAUGE_BACK)
		wind_vane.draw_string(font, Vector2(67, 42), "Hiệp trước", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GAUGE_MUTED)
		var previous_arrow := "← " if vane_previous < 0 else ("→ " if vane_previous > 0 else "")
		wind_vane.draw_string(font, Vector2(137, 42), previous_arrow + _wind_value(vane_previous), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GAUGE_INK)


func _wind_value(level: float) -> String:
	return "0" if is_zero_approx(level) else "%.1f" % absf(level)


func _neutral_button(button: Button) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var fill := DOCK_BUTTON
		if state == "hover":
			fill = fill.lightened(0.12)
		elif state == "pressed":
			fill = fill.darkened(0.2)
		elif state == "disabled":
			fill = Color("#2a2d31")
		button.add_theme_stylebox_override(state, UI.panel_style(fill, DOCK_EDGE, 8))
	button.add_theme_color_override("font_color", DOCK_INK)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		ruler_dragging = false
		strip_held = false


func _power_strip_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and ruler_dragging:
		_set_power_mark(event.position.x)
		power_strip.accept_event()
		return
	if not event is InputEventMouseButton:
		return
	var button := event as InputEventMouseButton
	if button.button_index == MOUSE_BUTTON_RIGHT and button.pressed and button.position.y < POWER_RULER_H:
		power_mark = -1.0
		power_strip.queue_redraw()
		power_strip.accept_event()
		return
	if button.button_index != MOUSE_BUTTON_LEFT:
		return
	power_strip.accept_event()
	if button.pressed:
		if button.position.y < POWER_RULER_H:
			ruler_dragging = true
			_set_power_mark(button.position.x)
		elif power_enabled:
			strip_held = true
			charge_started.emit()
	elif ruler_dragging:
		ruler_dragging = false
		_set_power_mark(button.position.x)
	elif strip_held:
		strip_held = false
		charge_released.emit()


func _set_power_mark(x: float) -> void:
	power_mark = snappedf(clampf(inverse_lerp(POWER_SCALE.position.x, POWER_SCALE.end.x, x), 0.0, 1.0), 0.01)
	power_strip.queue_redraw()


func _draw_power_strip() -> void:
	var font := ThemeDB.fallback_font
	var bar := POWER_BAR
	var inner := POWER_SCALE
	_draw_power_fill(bar, inner)
	# The short tick row and the numbers share the same horizontal scale as the fills.
	for tick in range(101):
		var x := roundf(lerpf(inner.position.x, inner.end.x, tick / 100.0))
		var height := 6.0 if tick % 10 == 0 else (4.0 if tick % 5 == 0 else 2.5)
		var on_fill := power_value > 0.0 and tick <= roundi(power_value * 100.0)
		var tint := Color("#70451e") if on_fill else Color("#c4d3df")
		power_strip.draw_line(Vector2(x, inner.position.y), Vector2(x, inner.position.y + height),
			Color(tint, 0.95 if tick % 5 == 0 else 0.72), 1.0)
	for value in range(0, 101, 10):
		var caption := str(value)
		var caption_width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var x := clampf(lerpf(inner.position.x, inner.end.x, value / 100.0),
			inner.position.x + 5.0, inner.end.x - 13.0)
		# At a moving fill boundary, use outlined ink so the number stays readable on both colors.
		var at := Vector2(x - caption_width * 0.5, 48)
		var fill_x := inner.position.x + inner.size.x * power_value
		if power_value > 0.0 and fill_x >= x - caption_width * 0.5 and fill_x <= x + caption_width * 0.5:
			power_strip.draw_string_outline(font, at, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, GAUGE_BACK)
		var tint := Color("#4e341a") if power_value > 0.0 and fill_x > x + caption_width * 0.5 else GAUGE_INK
		power_strip.draw_string(font, at, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, tint)
	if last_power >= 0.0:
		var x := lerpf(inner.position.x, inner.end.x, last_power)
		power_strip.draw_dashed_line(Vector2(x, inner.position.y), Vector2(x, inner.position.y + 7), GAUGE_INK, 1.5, 2.0)
		power_strip.draw_string(font, Vector2(316, 17), "Trước %d%%" % roundi(last_power * 100.0),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GAUGE_MUTED)
	if power_mark >= 0.0:
		var x := lerpf(inner.position.x, inner.end.x, power_mark)
		power_strip.draw_line(Vector2(x, bar.position.y), Vector2(x, inner.position.y + 7), Color("#204253"), 4.0)
		power_strip.draw_line(Vector2(x, bar.position.y), Vector2(x, inner.position.y + 7), POWER_MARK, 2.0)
		power_strip.draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 22), Vector2(x + 6, 22), Vector2(x, 30)]), POWER_MARK)
		power_strip.draw_string(font, Vector2(411, 17), "Vạch %d%%" % roundi(power_mark * 100.0),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, POWER_MARK)
	power_strip.draw_rect(bar, GAUGE_EDGE, false, 1.5)


func _draw_power_fill(bar: Rect2, inner: Rect2) -> void:
	power_strip.draw_rect(bar, GAUGE_BACK)
	if last_power > 0.0:
		power_strip.draw_rect(Rect2(inner.position, Vector2(inner.size.x * last_power, inner.size.y)), POWER_GREY)
	if power_value > 0.0:
		var fill := Rect2(inner.position, Vector2(inner.size.x * power_value, inner.size.y))
		power_strip.draw_rect(fill, POWER_LIGHT)
		power_strip.draw_line(Vector2(fill.end.x, inner.position.y), Vector2(fill.end.x, inner.end.y), Color("#fff1c8"), 2.0)


func _build_forecast() -> void:
	forecast_panel = UI.panel(self, Rect2(330, 100, 300, 24), FIELD_PANEL)
	forecast_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	UI.label(forecast_panel, Rect2(8, 3, 40, 18), "Tiếp", 12, UI.MUTED)
	for slot in range(2):
		var chip := UI.panel(forecast_panel, Rect2(46 + slot * 38, 3, 34, 18), UI.EDGE)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		forecast_chips.append(chip)
		forecast_seats.append(_centered_label(chip, Rect2(0, 0, 34, 18), 11))
	forecast_note = UI.label(forecast_panel, Rect2(126, 3, 168, 18), "", 12, AMBER)
	forecast_note.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Next two aiming seats; amber note when the selected loadout hands the opponent extra turns.
func _refresh_forecast(state: Rules) -> void:
	var upcoming := state.forecast(2)
	forecast_panel.visible = not upcoming.is_empty()
	if upcoming.is_empty():
		return
	for slot in range(forecast_seats.size()):
		var seat: int = upcoming[slot]
		forecast_seats[slot].text = "P%d" % (seat + 1)
		forecast_seats[slot].add_theme_color_override("font_color", UI.PLAYERS[seat])
	var opponent := 1 - state.active
	var gained := upcoming.count(opponent) - state.forecast(2, 0).count(opponent)
	var aiming := state.phase == Rules.Phase.AIM
	if aiming and gained > 0:
		forecast_note.text = "+%d lượt cho P%d" % [gained, opponent + 1]
	elif upcoming[0] == state.active:
		forecast_note.text = "P%d đi liền lượt nữa" % (state.active + 1)
	else:
		forecast_note.text = ""
	forecast_panel.add_theme_stylebox_override("panel", forecast_styles[1 if aiming and gained > 0 else 0])
	forecast_panel.tooltip_text = "Delay hiện tại: P1 %d · P2 %d. Phát này cộng %d.\nDelay thấp hơn đi trước. Thể lực đã tiêu làm Delay tăng." % [
		state.delay[0], state.delay[1], state.pending_delay()]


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
	if is_zero_approx(wind):
		return "Gió lặng  ·  0"
	var direction := "→  sang phải" if wind > 0.0 else "←  sang trái"
	return "Gió %s  ·  Mức %s" % [direction, _wind_value(wind)]

func _draw_portrait(panel: Control, seat: int) -> void:
	if seat >= portraits.size():
		return
	# Authored for a 62 px tall portrait box; scale to the box actually given.
	var fit := panel.size.y / 62.0
	portraits[seat].draw(panel, Vector2(panel.size.x * 0.5, 94.0 * fit), 1.0, 25.0, 1.65 * fit, {"hide_shadow": true})
