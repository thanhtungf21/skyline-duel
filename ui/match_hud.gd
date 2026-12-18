extends Control

signal angle_selected(value: float)
signal skill_requested(skill: int)
signal item_requested(item: int)
signal bag_requested(slot: int)
signal restart_requested
signal hub_requested
signal skills_toggled
signal wind_requested
signal admin_aim_requested
signal rage_requested
signal pass_requested
signal surrender_requested(player: int)
signal help_opened
signal reward_requested(card: int)
## Pointer on the minimap: look at this field point (SD-12 GM-11).
signal camera_requested(point: Vector2)

const UI = preload("res://ui/duel_ui.gd")
const Style = preload("res://ui/player_ui.gd")
const Catalog = preload("res://equipment/catalog.gd")
const PortraitRig = preload("res://equipment/avatar_rig.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")
const Level = preload("res://equipment/character_level.gd")
const Admin = preload("res://equipment/admin_tools.gd")
const ItemIcon = preload("res://ui/item_icon.gd")
const RageIcon = preload("res://ui/rage_icon.gd")
const PowAura = preload("res://equipment/pow_aura.gd")
const DockArt = preload("res://ui/match_dock_art.gd")
## Seat portrait crop on the SK1 canvas (1200×1600, head 225..728): hair top room to just under the
## chin, so the face fills the box and the collar peeks in (SD-11 MB-22 A7).
const PORTRAIT_TOP := 170.0
const PORTRAIT_BOTTOM := 780.0
## Figure size in the seat tokens beside the wind, shrunk about the crop centre (user 2026-12-18: 75%).
## The shooter plate keeps the full crop.
const SEAT_PORTRAIT_SCALE := 0.75
const AMBER := Color("#ffc87c")
## Panels floating over the field let the sky and map show through; buttons keep solid fills for legible labels.
const FIELD_PANEL := Color(UI.PANEL, 0.74)
const DOCK_FILL := Color("#283b53f5")
const DOCK_EDGE := Color("#aebecf")
const DOCK_TRACK := Color("#152233")
const HP_COLOR := Color("#f18492")
const STAMINA_COLOR := Color("#aade81")
const RAGE_COLOR := Color("#ffcb70")
const ANGLE_CENTER := Vector2(27, 27)
## Minimap (SD-12 GM-11): the whole 1440 × 810 field at one tenth, so one grid column (a tenth of the view,
## 96 field units, as Gunny's screen frame splits into ten) is 9.6 px. The frame shows what the camera sees.
const MAP_AREA := Rect2(8, 21, 144, 81)
const MAP_SCALE := 0.1
const MAP_COLUMNS := 10
const MAP_FRAME := Color("#fff4da")
## SD-02 4.1: dark edge under every minimap mark so shape, not colour, tells them apart.
const MAP_MARK_EDGE := Color("#07111f")
const MAP_SHOT := Color("#ffffff")
const MAP_TITLE_FONT := 13
## Minimap pixels two seat marks keep apart sideways when the fighters stand together.
const MAP_SEAT_GAP := 12.0
const MAP_HINT := "V · đối thủ"
## While the player looks away from the seat on turn (SD-02 4.2): title hint, frame and badge turn gold.
const MAP_HINT_BACK := "V · quay về"
const MAP_LOOK := Color("#ffd475")
const LOOK_BADGE_FONT := 15
## What the arena camera shows during aim, set by the arena before refresh.
enum CameraLook { SEAT, OPPONENT, FIELD }
## SD-02 4.3: starts 30 px later so Bay (F) and Khiên fit between the dial and the ruler label.
const POWER_STRIP_AT := Vector2(185, 7)
const POWER_STRIP_SIZE := Vector2(493, 45)
const POWER_BAR := Rect2(0, 19, POWER_STRIP_SIZE.x, 18)
const POWER_SCALE := Rect2(1, 20, POWER_STRIP_SIZE.x - 2.0, 16)
const MOVEMENT_SHORTFALL := "Thể lực không đủ để di chuyển."
const GAUGE_BACK := Color("#12202c")
const GAUGE_EDGE := Color("#5f8290")
const GAUGE_INK := Color("#e3eff4")
const GAUGE_MUTED := Color("#abcedc")
const DAMAGE_ITEMS := [Rules.Item.DAMAGE_30, Rules.Item.DAMAGE_50,
	Rules.Item.DAMAGE_10, Rules.Item.DAMAGE_20, Rules.Item.DAMAGE_40]
const ITEM_TITLES := ["+1", "+2", "x3", "Băng", "Bay", "+30%", "+50%", "Hạt nhân", "+10%", "+20%", "+40%", "Đổi gió", "Kích nộ"]
## The same order drives the right-hand column and digits 1 through 8.
const COMBAT_ORDER := [Rules.Item.PLUS_TWO, Rules.Item.TRIPLE, Rules.Item.PLUS_ONE,
	Rules.Item.DAMAGE_50, Rules.Item.DAMAGE_40, Rules.Item.DAMAGE_30, Rules.Item.DAMAGE_20, Rules.Item.DAMAGE_10]
const COMBAT_ROW_STEP := 34.0
## SD-07 reward balloon (gate B approved 2026-12-14): the free slot glows gold until used, the icon flies there
## after the 120 ms burst and a reward line shows above the pickup point.
const BALLOON_GOLD := Color("#ffcf65")
const BALLOON_INK := Color("#161b36")
const BALLOON_MARK := Color("#b988fd")
const BALLOON_MARK_EDGE := Color("#3b2a74")
const BALLOON_MARK_CORE := Color("#fcf4fe")
const BALLOON_POP_MS := 120.0
const BALLOON_FLIGHT_MS := 300.0
const BALLOON_LINE_MS := 1600.0
const BALLOON_REWARD_NAMES := {
	Rules.Item.PLUS_ONE: "Bắn thêm 1 phát",
	Rules.Item.PLUS_TWO: "Bắn thêm 2 phát",
	Rules.Item.TRIPLE: "Tỏa 3 tia",
	Rules.Item.DAMAGE_20: "Tăng sát thương 20%",
	Rules.Item.DAMAGE_30: "Tăng sát thương 30%",
}
## Buff strip (SD-11 HK-2): icons only, no caption; the "Đến lượt" plate already names the shooter.
const BUFF_FIRST_ICON_X := 6.0
## After a shot the strip keeps that shot's buffs for both seats: lock-in pop and ring, Pow halo, and a
## short fade and drop when the turn passes.
const BUFF_LOCK_SECONDS := 0.24
const BUFF_LOCK_POP := 1.1
const BUFF_LEAVE_SECONDS := 0.18
const BUFF_LEAVE_DROP := 6.0
## Turn clock under the wind panel (SD-11 HK-2 follow-up): 62 px digits (75% of the old 83 px) and the
## pass pill right below, both centred on x = 480.
const COUNTDOWN_RECT := Rect2(420, 68, 120, 66)
const COUNTDOWN_FONT := 62
const COUNTDOWN_URGENT := 5
const COUNTDOWN_CALM := Color("#ffd475")
const COUNTDOWN_ALARM := Color("#ff4117")
const PASS_RECT := Rect2(436, 146, 88, 26)
## SD-02 2.1: the same seat's previous wind sits right of the wind arrow, between it and the P2 token,
## so it never overlaps the clock digits below the arrow (at least 6 px apart at 960×540).
const PREVIOUS_WIND_RECT := Rect2(66, 32, 120, 20)
const PREVIOUS_WIND_TITLE_FONT := 11
const PREVIOUS_WIND_VALUE_FONT := 15
## SD-02 gate A (2026-12-15, Gunny PC): seat tokens sit this far either side of the wind arrow's centre (x 480).
const SEAT_TOKEN_OFFSET := 100.0
## Token left edges inside `summary` (x 307): centres at 480 -/+ the offset, 44 px wide.
const SEAT_TOKEN_OFFSET_LOCAL := [480.0 - SEAT_TOKEN_OFFSET - 22.0 - 307.0, 480.0 + SEAT_TOKEN_OFFSET - 22.0 - 307.0]
const WIND_VALUE_FONT := 21
## SD-02 2.2: each seat token in the top cluster carries a compact HP bar and the current HP, so the
## opponent's HP stays readable while the camera only shows one fighter. The seat on turn gets a gold frame.
const SEAT_HP_BAR := Rect2(-8, 54, 60, 6)
const SEAT_HP_TEXT := Rect2(-8, 60, 60, 18)
const SEAT_HP_FONT := 15
const SEAT_ACTIVE_EDGE := Color("#ffd475")
## Turn count from MatchRules.turn (SD-02 3.1), right under the "Đến lượt" plate. Shown while aiming only.
## Turn order stays hidden like DDTank41 and Gunny: no forecast of who goes next (SD-02 3.3).
const TURN_RECT := Rect2(12, 67, 96, 28)
const TURN_FONT := 15
## HUD motion (ui-flow 2026-12-07). Bars set their value at once; a pale trail holds the lost part, then catches up.
const TRAIL_HOLD := 0.35
const TRAIL_RATE := 8.0
const TRAIL_COLOR := Color("#fff1d6", 0.8)
## Seat-colour stripe on the left of the shooter plate.
const SHOOTER_STRIPE_WIDTH := 5.0
const PLATE_X := 12.0
const PLATE_SLIDE := 14.0
const PLATE_SECONDS := 0.18
const BUFF_POP_SECONDS := 0.22
## Rage dial motion like DDTank41 DanderBar.setDander: the arc runs to the new value in 0.3 s (TweenLite's
## default quad ease-out) when Rage rises or falls. A fall leaves the lost part as a pale arc that fades.
## Filling up flashes a ring once; while full the dial glows in a slow beat, like DanderBar's looping
## "dander.animate" clip.
const RAGE_TWEEN := 0.3
const RAGE_TRAIL_SECONDS := 0.45
const RAGE_FLASH_SECONDS := 0.45
const RAGE_BEAT_SECONDS := 1.2
const BUFF_POP_FROM := 0.7
## Ring that spreads from a buff that just turned on, in the item's colour.
const BUFF_RING_SECONDS := 0.45
const BUFF_RING_RADIUS := Vector2(13.0, 26.0)
const REWARD_FADE_SECONDS := 0.2
const REWARD_CARD_SECONDS := 0.16
const REWARD_CARD_STAGGER := 0.06
const ITEM_EFFECTS := [
	"Bắn thêm 1 lượt cùng góc và lực. Mỗi viên 90% sát thương",
	"Bắn thêm 2 lượt cùng góc và lực. Mỗi viên 60% sát thương",
	"Mỗi lượt bắn tỏa 3 tia. Mỗi tia 50% sát thương. Dùng kèm +1 hoặc +2",
	"Không gây sát thương. Đối thủ trong vùng nổ bỏ 2 lượt, tan băng khi bị bắn trúng",
	"Không gây sát thương. Bay tới chỗ đạn đáp, góc mở rộng 0–90°",
	"",
	"",
	"Nổ lớn: vùng sát thương rộng gấp 1,75, khoét hố 90 px, có thể làm rơi khỏi sân. Tự trúng nếu đứng gần",
	"",
	"",
	"",
	"Đảo hướng gió ngay, giữ nguyên sức gió. Mỗi lượt đổi 1 lần, không dùng khi lặng gió",
	"+50 Nộ ngay, tối đa 100. Không dùng khi Nộ đã đầy",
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
## Damage items use the same numbered toolbar and keep their own tooltip state.
var damage_buttons: Array[Button] = []
var items_off_label: Label
var item_buttons: Array[Button] = []
var item_icons: Array[ItemIcon] = []
var combat_panel: Panel
var support_panel: Panel
## SD-02 4.3: the three carry slots of the active seat's room bag, in order; the icon follows the slot's item.
var bag_buttons: Array[Button] = []
var bag_icons: Array[ItemIcon] = []
var bag_empty_labels: Array[Label] = []
var selected_tool := _rounded_style(Color("#694a39"), RAGE_COLOR, 10)
var disabled_tool := _rounded_style(DOCK_TRACK, Color(DOCK_EDGE, 0.35), 10)
var selected_combat_tool := _rounded_style(Color("#694a39"), Color("#f5c17c"), 3)
var disabled_combat_tool := _rounded_style(DOCK_TRACK, Color(DOCK_EDGE, 0.35), 3)
var buff_panel: Panel
var buff_items: Array[Control] = []
var buff_guard: ItemIcon
var buff_rage: Control
## Gold halo behind the strip while a locked shot carries Nộ.
var buff_pow_halo: Panel
var buff_lock_ring: Control
var _buff_locked := false
var _buff_leaving := false
var _buff_lock_k := 1.0
var neutral_style := UI.panel_style(FIELD_PANEL, UI.EDGE)
var previous_active := -2
var active_plate: Panel
var active_name: Label
var active_portrait: Control
var shooter_stripe: ColorRect
var shooter_frame: Panel
var active_seat := 0
var seat_tokens: Array[Panel] = []
var seat_frames: Array[Control] = []
var seat_hp_bars: Array[ProgressBar] = []
var seat_hp_labels: Array[Label] = []
var seat_highlight := -1
var turn_panel: Panel
var turn_count_label: Label
var turn_intro: ColorRect
var turn_intro_label: Label
## Second line of the turn banner when the same seat aims again right after its own turn.
var turn_intro_extra: Label
var countdown: Label
var countdown_caption: Label
var dock_bars: Array[ProgressBar] = []
## Seat portraits: the chibi v2 front look each seat wears (SD-11 MB-22 A7), hidden slots removed.
var portraits: Array[Dictionary] = []
var seat_loadouts: Array[Dictionary] = []
var dial_facing := 1.0
## Elevation the body tilt adds to the gun angle (shot angle − gun angle), in degrees.
var dial_tilt := 0.0
var status_label: Label
var wind_label: Label
var feedback_label: Label
var movement_warning: Label
var angle_label: Label
var angle_dial: Control
var dial_angle := 45.0
var dial_min := 15.0
var dial_max := 80.0
var wind_vane: Control
var vane_wind := 0.0
var vane_previous := 0.0
var vane_has_previous := false
var angle_dragging := false
var map_panel: Panel
var map_name_label: Label
var map_hint_label: Label
var camera_look := CameraLook.SEAT
## "Đang xem đối thủ · V quay về" under the turn clock while the camera is away from the shooter.
var look_badge: PanelContainer
var look_label: Label
## Field rectangle the arena camera shows; the minimap frame and the practice card follow it.
var view_rect := Rect2(Vector2.ZERO, Maps.VIEW_SIZE)
## SD-12 GM-17: a click or drag anywhere on the ruler moves the mark, as on DDTank41's ruling slider.
## Only Space charges.
var power_strip: Control
## Whether aiming controls are live (the seat on turn may charge).
var power_enabled := false
## Whether the angle dial takes drags: while aiming, and while +1/+2 rounds wait (GM-14).
var dial_enabled := false
var power_value := 0.0
## Player-set force mark (0–1), or -1 when unset. Kept between turns like Gunny's ruling slider.
var power_mark := -1.0
var ruler_dragging := false
var last_power := -1.0
var map_state: Rules
var balloon_layer: Control
## Rewards on their way to the toolbar: {"from", "item", "ms"} in HUD coordinates.
var balloon_rewards: Array[Dictionary] = []
var free_slot: Button
var practice := false
var player_titles: Array[Label] = []
var restart_button: Button
var hub_button: Button
var skills_toggle: Button
var wind_button: Button
var admin_aim_button: Button
var rage_button: Button
var rage_face: Control
## Rage the dial shows while it runs to the rules' value (RAGE_TWEEN).
var rage_shown := 0.0
var _rage_from := 0.0
var _rage_to := 0.0
var _rage_clock := -1.0
var _rage_trail := 0.0
var _rage_trail_clock := -1.0
var _rage_flash := -1.0
var _rage_beat := 0.0
var pass_button: Button
var target_break_label: Label
var help_button: Button
var help_panel: Panel
var help_overlay: ColorRect
var help_close: Button
var help_bodies: Array[Label] = []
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
## Bar → [trail ratio, hold seconds left, last ratio].
var _trails := {}
var _trail_rects := {}
var _buff_shown := {}
var _plate_tween: Tween
var _reward_tween: Tween


func _ready() -> void:
	_add_player_card(0, 20)
	_add_player_card(1, 563)
	var summary := Control.new()
	summary.position = Vector2(307, 10)
	summary.size = Vector2(346, 86)
	summary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(summary)
	status_label = _centered_label(summary, Rect2(50, 2, 246, 19), 12)
	status_label.visible = false
	feedback_label = _centered_label(summary, Rect2(50, 167, 246, 15), 11, UI.MUTED)
	_text_depth(feedback_label, Color("#f6e7cc"), 2)
	feedback_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# A dark pill sized to the words, so the line reads on bright sky as well as on dark ground
	# (SD-02 phase 5). `_fit_feedback` sizes it each time the text changes.
	var feedback_pill := StyleBoxFlat.new()
	feedback_pill.bg_color = Color("#101a2b", 0.78)
	feedback_pill.border_color = Color("#f6e7cc", 0.35)
	feedback_pill.set_border_width_all(1)
	feedback_pill.set_corner_radius_all(8)
	feedback_pill.anti_aliasing = true
	feedback_label.add_theme_stylebox_override("normal", feedback_pill)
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
	var wind_title := _centered_label(self, Rect2(441, 5, 78, 19), 13)
	wind_title.text = "Lực gió"
	_text_depth(wind_title, Color("#fff3d9"), 4)
	# Turn clock: the seconds, then Bỏ lượt right under them, centred on the wind panel (Marvel Snap keeps
	# the timer and End Turn together too). Gold while there is time, red for the last COUNTDOWN_URGENT s.
	countdown = _centered_label(self, COUNTDOWN_RECT, COUNTDOWN_FONT)
	countdown.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text_depth(countdown, COUNTDOWN_CALM, 7)
	countdown_caption = _centered_label(self, Rect2(407, 176, 146, 17), 11)
	countdown_caption.text = "Giây còn lại"
	countdown_caption.add_theme_color_override("font_outline_color", Color("#132536"))
	countdown_caption.add_theme_constant_override("outline_size", 3)
	movement_warning = _centered_label(self, Rect2(275, 186, 410, 32), 21)
	_text_depth(movement_warning, Color("#fff1bc"), 5)
	movement_warning.text = "Không đủ thể lực để di chuyển"
	movement_warning.hide()
	look_badge = PanelContainer.new()
	look_badge.position = Vector2(330, 198)
	look_badge.size = Vector2(300, 28)
	look_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look_box := StyleBoxFlat.new()
	look_box.bg_color = Color("#132536", 0.86)
	look_box.border_color = MAP_LOOK
	look_box.set_border_width_all(2)
	look_box.set_corner_radius_all(14)
	look_badge.add_theme_stylebox_override("panel", look_box)
	look_label = Label.new()
	look_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	look_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	look_label.add_theme_font_size_override("font_size", LOOK_BADGE_FONT)
	look_label.add_theme_color_override("font_color", UI.INK)
	look_badge.add_child(look_label)
	look_badge.hide()
	add_child(look_badge)
	active_plate = UI.panel(self, Rect2(12, 10, 176, 54), FIELD_PANEL)
	# SD-02 gate A (2026-12-15): the plate says who is shooting. A stripe and the portrait edge take the seat's
	# colour (`_refresh_shooter_plate`), so it reads as the shooter, not a plain player card.
	shooter_stripe = ColorRect.new()
	shooter_stripe.position = Vector2(0, 8)
	shooter_stripe.size = Vector2(SHOOTER_STRIPE_WIDTH, 38)
	shooter_stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	active_plate.add_child(shooter_stripe)
	shooter_frame = UI.panel(active_plate, Rect2(8, 5, 38, 43), UI.EDGE)
	active_portrait = _portrait_frame(shooter_frame)
	active_portrait.draw.connect(func() -> void: _draw_portrait(active_portrait, active_seat))
	UI.label(active_plate, Rect2(54, 5, 118, 16), "Đang bắn", 12)
	active_name = Style.label(active_plate, Rect2(54, 23, 120, 26), "", 13)
	_build_turn_count()
	if Admin.enabled():
		admin_aim_button = UI.button(self, Rect2(12, TURN_RECT.end.y + 4, 128, 30), "Admin · Tính bắn")
		admin_aim_button.add_theme_font_size_override("font_size", 13)
		admin_aim_button.focus_mode = Control.FOCUS_NONE
		admin_aim_button.tooltip_text = "Tính góc và lực cho đạn thường · Ctrl+Shift+D"
		admin_aim_button.pressed.connect(func() -> void: admin_aim_requested.emit())
	for seat in range(2):
		var token := UI.panel(summary, Rect2(SEAT_TOKEN_OFFSET_LOCAL[seat], 6, 44, 50), UI.EDGE)
		var face := _portrait_frame(token)
		# The centre cluster shows only face and HP; the seat name and weapon live on the shooter plate.
		face.draw.connect(_draw_portrait.bind(face, seat, 0.0, SEAT_PORTRAIT_SCALE))
		token.mouse_filter = Control.MOUSE_FILTER_PASS
		seat_tokens.append(token)
		var seat_frame := Control.new()
		seat_frame.position = token.position - Vector2(3, 3)
		seat_frame.size = token.size + Vector2(6, 6)
		seat_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		summary.add_child(seat_frame)
		seat_frame.draw.connect(_draw_seat_frame.bind(seat_frame, seat))
		seat_frames.append(seat_frame)
		var bar := UI.meter(summary, Rect2(token.position + SEAT_HP_BAR.position, SEAT_HP_BAR.size), UI.PLAYERS[seat])
		seat_hp_bars.append(bar)
		var hp_text := _centered_label(summary, Rect2(token.position + SEAT_HP_TEXT.position, SEAT_HP_TEXT.size), SEAT_HP_FONT)
		_text_depth(hp_text, Color("#fff3d9"), 4)
		seat_hp_labels.append(hp_text)
	map_panel = UI.panel(self, Rect2(790, 33, 160, 110), FIELD_PANEL)
	map_name_label = UI.label(map_panel, Rect2(8, 3, 80, 18), "", MAP_TITLE_FONT)
	map_hint_label = UI.label(map_panel, Rect2(78, 3, 74, 18), MAP_HINT, MAP_TITLE_FONT - 1, UI.MUTED)
	map_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	map_panel.draw.connect(_draw_map)
	map_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	map_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	map_panel.tooltip_text = _map_tooltip("")
	map_panel.gui_input.connect(_on_map_input)
	restart_button = _small_button(Rect2(881, 9, 31, 22), "↻", "Chơi lại  ·  R")
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	hub_button = _small_button(Rect2(916, 9, 31, 22), "⇥", "Về phòng chọn sân  ·  Esc")
	hub_button.pressed.connect(func() -> void: hub_requested.emit())
	help_button = _small_button(Rect2(835, 439, 31, 33), "?", "Hướng dẫn  ·  H")
	help_button.focus_mode = Control.FOCUS_NONE
	help_button.pressed.connect(func() -> void: set_help_open(not help_open()))
	pass_button = _small_button(PASS_RECT, "Bỏ lượt",
		"Bỏ lượt ngay, nhận %d Nộ. Hoàn thể lực hỗ trợ đã chọn  ·  P" % Rules.PASS_RAGE)
	# A pill in the dock's colours, so it reads as part of the HUD rather than a loose sign.
	var pill := int(PASS_RECT.size.y / 2)
	pass_button.add_theme_font_size_override("font_size", 14)
	pass_button.add_theme_stylebox_override("normal", _rounded_style(DOCK_FILL, RAGE_COLOR, pill))
	pass_button.add_theme_stylebox_override("hover", _rounded_style(Color("#3c5472"), Color("#fff3d9"), pill))
	pass_button.add_theme_stylebox_override("pressed", _rounded_style(DOCK_TRACK, RAGE_COLOR, pill))
	pass_button.add_theme_stylebox_override("disabled", _rounded_style(Color(DOCK_TRACK, 0.85), Color(RAGE_COLOR, 0.35), pill))
	pass_button.add_theme_color_override("font_color", Color("#fff3d9"))
	pass_button.add_theme_color_override("font_hover_color", Color.WHITE)
	pass_button.add_theme_color_override("font_outline_color", Color("#111824"))
	pass_button.add_theme_constant_override("outline_size", 3)
	pass_button.focus_mode = Control.FOCUS_NONE
	pass_button.pressed.connect(func() -> void: pass_requested.emit())

	var frame := Control.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	move_child(frame, 0)
	frame.draw.connect(DockArt.draw_frame.bind(frame))
	var dock := _dock_panel(self, Rect2(11, 480, 938, 51), 9, DockArt.DOCK_GLASS, DockArt.DOCK_GLASS_EDGE)
	dock.draw.connect(DockArt.draw_dock_rim.bind(dock))
	angle_dial = Control.new()
	angle_dial.position = Vector2(-4, -29)
	angle_dial.size = Vector2(54, 54)
	angle_dial.scale = Vector2(1.4, 1.4)
	angle_dial.mouse_filter = Control.MOUSE_FILTER_STOP
	angle_dial.set("accessibility_name", "Góc ngắm")
	dock.add_child(angle_dial)
	angle_dial.draw.connect(_draw_angle_dial)
	angle_dial.gui_input.connect(_angle_dial_input)
	angle_label = _centered_label(angle_dial, Rect2(8, 32, 38, 13), 11)
	_text_depth(angle_label, Color("#f8e5bd"), 2)
	angle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	power_strip = Control.new()
	power_strip.position = POWER_STRIP_AT
	power_strip.size = POWER_STRIP_SIZE
	power_strip.scale = Vector2(0.85, 0.88)
	power_strip.mouse_filter = Control.MOUSE_FILTER_STOP
	power_strip.set("accessibility_name", "Thanh lực")
	dock.add_child(power_strip)
	power_strip.draw.connect(_draw_power_strip)
	power_strip.gui_input.connect(_power_strip_input)

	_build_combat_toolbar(dock)
	_build_dock_stats(dock)
	_build_buff_panel(dock)
	balloon_layer = Control.new()
	balloon_layer.size = Maps.VIEW_SIZE
	balloon_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balloon_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	balloon_layer.draw.connect(_draw_balloon_layer)
	add_child(balloon_layer)
	skills_toggle = UI.button(self, Rect2(12, 384, 103, 32), "Kỹ năng: Tắt")
	skills_toggle.add_theme_font_size_override("font_size", 13)
	skills_toggle.focus_mode = Control.FOCUS_NONE
	skills_toggle.tooltip_text = "Bật hoặc tắt đạo cụ ở các ô 1–8. Đổi sẽ hồi đầy thể lực."
	skills_toggle.pressed.connect(func() -> void: skills_toggled.emit())
	wind_button = UI.button(self, Rect2(119, 384, 91, 32), "Đổi gió")
	wind_button.add_theme_font_size_override("font_size", 13)
	wind_button.focus_mode = Control.FOCUS_NONE
	wind_button.tooltip_text = "Lấy gió mới. Gió giữ nguyên nếu không đổi. Phím G."
	wind_button.pressed.connect(func() -> void: wind_requested.emit())
	skills_toggle.visible = false
	wind_button.visible = false


func _rounded_style(fill: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var style := UI.panel_style(fill, edge, radius)
	style.corner_detail = 12
	style.shadow_color = Color("#0c1a2a80")
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 1)
	return style


func _text_depth(label: Label, ink: Color, width: int) -> void:
	label.add_theme_color_override("font_color", ink)
	label.add_theme_color_override("font_outline_color", Color("#111824"))
	label.add_theme_color_override("font_shadow_color", Color("#0b101b"))
	label.add_theme_constant_override("outline_size", width)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 3 if width > 2 else 1)


func _dock_panel(parent: Control, bounds: Rect2, radius: int,
		fill := DOCK_FILL, edge := DOCK_EDGE) -> Panel:
	var panel := UI.panel(parent, bounds, fill)
	panel.add_theme_stylebox_override("panel", _rounded_style(fill, edge, radius))
	return panel


func _small_button(bounds: Rect2, glyph: String, description: String) -> Button:
	var button := UI.button(self, bounds, glyph)
	button.add_theme_font_size_override("font_size", 19)
	button.tooltip_text = description
	button.set("accessibility_name", description)
	button.add_theme_stylebox_override("normal", _rounded_style(DOCK_FILL, DOCK_EDGE, 10))
	button.add_theme_stylebox_override("hover", _rounded_style(Color("#3c5472"), UI.INK, 10))
	button.add_theme_stylebox_override("disabled", _rounded_style(DOCK_TRACK, Color(DOCK_EDGE, 0.45), 10))
	return button


func _build_combat_toolbar(dock: Panel) -> void:
	combat_panel = _dock_panel(self, Rect2(910, 145, 38, 0), 6)
	selected_combat_tool.set_border_width_all(2)
	support_panel = _dock_panel(self, Rect2(620, 490, 118, 37), 14)
	items_off_label = _centered_label(self, Rect2(701, 127, 177, 29), 12, UI.MUTED)
	items_off_label.text = "Hỗ trợ trận đã tắt"
	items_off_label.add_theme_color_override("font_outline_color", DOCK_TRACK)
	items_off_label.add_theme_constant_override("outline_size", 3)
	item_buttons.resize(ITEM_TITLES.size())
	item_icons.resize(ITEM_TITLES.size())
	item_buttons.fill(null)
	item_icons.fill(null)
	damage_buttons.resize(DAMAGE_ITEMS.size())
	for item: int in COMBAT_ORDER:
		_add_combat_button(combat_panel, item, 30.0)
	for slot in Rules.BAG_SLOTS:
		var bounds := Rect2(4 + slot * 38, 4, 34, 30)
		var placeholder := _dock_panel(support_panel, bounds, 10, DOCK_TRACK, Color(DOCK_EDGE, 0.35))
		placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_add_bag_button(slot, bounds)
	# Built-in skills that are never bought sit together on the left of the dock: Bay (F) and Khiên.
	_add_combat_button(dock, Rules.Item.TELEPORT, 34.0)
	item_buttons[Rules.Item.TELEPORT].position = Vector2(73, 9)
	_add_combat_button(dock, ItemIcon.GUARD, 34.0)
	skill_buttons[Rules.Skill.GUARD].position = Vector2(111, 9)


func _add_bag_button(slot: int, bounds: Rect2) -> void:
	var button := UI.button(support_panel, bounds, "")
	button.focus_mode = Control.FOCUS_NONE
	button.toggle_mode = true
	var icon := ItemIcon.new(Rules.Item.FREEZE, 26.0)
	icon.position = Vector2(bounds.size.x - icon.edge - 3.0, (30.0 - icon.edge) * 0.5)
	button.add_child(icon)
	var empty := _centered_label(button, Rect2(Vector2.ZERO, bounds.size), 9, UI.MUTED)
	empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	empty.text = "Trống"
	empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.pressed.connect(func() -> void: bag_requested.emit(slot))
	_report_disabled_clicks(button, func() -> void: bag_requested.emit(slot))
	button.add_theme_stylebox_override("pressed", selected_tool)
	button.add_theme_stylebox_override("hover_pressed", selected_tool)
	button.add_theme_stylebox_override("disabled", disabled_tool)
	bag_buttons.append(button)
	bag_icons.append(icon)
	bag_empty_labels.append(empty)


## A disabled button still takes the click so the arena can say why on the feedback line (SD-02 4.3).
func _report_disabled_clicks(button: BaseButton, request: Callable) -> void:
	button.gui_input.connect(func(event: InputEvent) -> void:
		if button.disabled and event is InputEventMouseButton and event.pressed \
				and event.button_index == MOUSE_BUTTON_LEFT:
			request.call())


func _add_combat_button(parent: Panel, item: int, width: float) -> void:
	var button := UI.button(parent, Rect2(4, 4, width, 30), "")
	button.focus_mode = Control.FOCUS_NONE
	button.toggle_mode = true
	var shortcut := _combat_shortcut(item)
	var numbered := parent == combat_panel
	var icon := ItemIcon.new(item, 23.0 if item == Rules.Item.TELEPORT else 26.0)
	icon.position = Vector2((width - icon.edge) * 0.5 if numbered else width - icon.edge - 3.0, (30.0 - icon.edge) * 0.5)
	button.add_child(icon)
	if not shortcut.is_empty():
		var key := _centered_label(button, Rect2(0, 0, 9, 14) if numbered else Rect2(2, 0, 9, 30), 10 if numbered else 13, Color("#fff2ce"))
		key.text = shortcut
		key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if numbered:
			key.add_theme_color_override("font_outline_color", Color("#132536"))
			key.add_theme_constant_override("outline_size", 2)
	button.pressed.connect(_request_combat_tool.bind(item))
	_report_disabled_clicks(button, _request_combat_tool.bind(item))
	var tint: Color = ItemIcon.COLORS[item]
	button.add_theme_stylebox_override("normal", _rounded_style(Color("#334a65"), Color("#bd8b59") if numbered else Color(tint, 0.55), 3 if numbered else 10))
	button.add_theme_stylebox_override("hover", _rounded_style(Color("#455e7d"), tint, 3 if numbered else 10))
	button.add_theme_stylebox_override("pressed", selected_combat_tool if numbered else selected_tool)
	button.add_theme_stylebox_override("hover_pressed", selected_combat_tool if numbered else selected_tool)
	button.add_theme_stylebox_override("disabled", disabled_combat_tool if numbered else disabled_tool)
	if item == ItemIcon.GUARD:
		button.set("accessibility_name", "Khiên")
		skill_buttons.append(button)
		return
	var damage := DAMAGE_ITEMS.find(item)
	if damage >= 0:
		button.set("accessibility_name", ITEM_TITLES[item] + " sát thương · " + shortcut)
		damage_buttons[damage] = button
	else:
		button.set("accessibility_name", ITEM_TITLES[item] if shortcut.is_empty() else ITEM_TITLES[item] + " · " + shortcut)
		item_buttons[item] = button
		item_icons[item] = icon


func _combat_shortcut(item: int) -> String:
	if item == Rules.Item.TELEPORT:
		return "F"
	var slot := COMBAT_ORDER.find(item)
	return str(slot + 1) if slot >= 0 else ""


func request_combat_slot(slot: int) -> void:
	_request_combat_tool(COMBAT_ORDER[slot])


func _request_combat_tool(item: int) -> void:
	if item == ItemIcon.GUARD:
		skill_requested.emit(Rules.Skill.GUARD)
	else:
		item_requested.emit(item)



func _build_dock_stats(dock: Panel) -> void:
	for index in range(2):
		var meter := UI.meter(dock, Rect2(737, 25, 123, 20) if index == 0 else Rect2(737, 5, 123, 18), [HP_COLOR, STAMINA_COLOR][index])
		meter.mouse_filter = Control.MOUSE_FILTER_PASS
		meter.add_theme_stylebox_override("background", StyleBoxEmpty.new())
		meter.add_theme_stylebox_override("fill", StyleBoxEmpty.new())
		meter.draw.connect(DockArt.draw_meter.bind(meter, index))
		meter.value_changed.connect(func(_value: float) -> void: meter.queue_redraw())
		dock_bars.append(meter)

	rage_face = Control.new()
	rage_face.position = Vector2(862, -29)
	rage_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock.add_child(rage_face)
	rage_face.draw.connect(_draw_rage_face)
	rage_button = UI.button(dock, Rect2(862, -29, 76, 76), "Nộ")
	rage_button.add_theme_font_size_override("font_size", 12)
	rage_button.add_theme_color_override("font_color", Color("#fff2cf"))
	rage_button.add_theme_color_override("font_hover_color", Color("#fff2cf"))
	rage_button.add_theme_color_override("font_disabled_color", Color("#e3c399"))
	rage_button.add_theme_color_override("font_outline_color", Color("#171411"))
	rage_button.add_theme_constant_override("outline_size", 2)
	for key in ["normal", "hover", "disabled", "pressed", "hover_pressed"]:
		rage_button.add_theme_stylebox_override(key, StyleBoxEmpty.new())
	rage_button.focus_mode = Control.FOCUS_NONE
	rage_button.toggle_mode = true
	rage_button.tooltip_text = "Đầy Nộ để tăng sát thương phát kế theo Pow của vũ khí. Bật là tiêu hết thanh, không hủy được. Phím Q."
	rage_button.pressed.connect(func() -> void: rage_requested.emit())
	_report_disabled_clicks(rage_button, func() -> void: rage_requested.emit())
	rage_button.mouse_entered.connect(rage_face.queue_redraw)
	rage_button.mouse_exited.connect(rage_face.queue_redraw)


func _draw_rage_face() -> void:
	var percent := float(map_state.rage[map_state.active]) if map_state != null else 0.0
	DockArt.draw_rage(rage_face, rage_shown if map_state != null else percent, rage_button.button_pressed,
		rage_button.is_hovered() and not rage_button.disabled, _rage_motion())


func _layout_combat_toolbar() -> void:
	var y := 5.0
	for button: Button in combat_panel.get_children():
		if button.visible:
			button.position.y = y
			y += COMBAT_ROW_STEP
	combat_panel.size.y = y + 1.0


func _build_turn_count() -> void:
	turn_panel = UI.panel(self, TURN_RECT, FIELD_PANEL)
	turn_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	turn_count_label = _centered_label(turn_panel, Rect2(Vector2.ZERO, TURN_RECT.size), TURN_FONT)
	turn_panel.tooltip_text = "Tối đa %d lượt, sau lượt cuối so tỷ lệ máu còn lại" % Rules.MAX_TURNS
	turn_panel.hide()


## Hidden in flight, in practice and once the match ends.
func _refresh_turn_count(state: Rules, aiming: bool) -> void:
	turn_panel.visible = aiming and not practice
	if turn_panel.visible:
		turn_count_label.text = "Lượt %d/%d" % [state.turn, Rules.MAX_TURNS]


## HP bars take the team colour (SD-12 GM-18), as DDTank41 colours its HP strip by team.
func _apply_teams(teams: PackedInt32Array) -> void:
	for seat in range(mini(teams.size(), 2)):
		var color: Color = UI.TEAMS[teams[seat]]
		for bars: Array[ProgressBar] in [hp_bars, seat_hp_bars]:
			if seat < bars.size():
				bars[seat].add_theme_stylebox_override("fill", UI.panel_style(color, Color.TRANSPARENT, 4))


## Switch the HUD between the 1v1 layout and the practice range layout.
func configure(practice_mode: bool, items_enabled: bool, loadouts: Array[Dictionary],
		hidden: Array[PackedStringArray] = [], teams := PackedInt32Array([0, 1])) -> void:
	seat_loadouts = loadouts
	_apply_teams(teams)
	for seat in range(loadouts.size()):
		portraits.append(portrait_look(loadouts[seat], hidden[seat] if seat < hidden.size() else PackedStringArray()))
	active_plate.visible = not practice_mode
	for card in player_cards:
		card.visible = practice_mode
	# Practice keeps its HP on the cards above the fighter and the target.
	for seat in range(seat_hp_bars.size()):
		seat_hp_bars[seat].visible = not practice_mode
		seat_hp_labels[seat].visible = not practice_mode
	practice = practice_mode
	pass_button.visible = not practice
	items_off_label.visible = not items_enabled and not practice
	for item in range(item_buttons.size()):
		if item_buttons[item] != null:
			item_buttons[item].visible = items_enabled and (not practice or not Rules.AMMO_ITEMS.has(item))
	support_panel.visible = not practice
	skills_toggle.visible = practice
	wind_button.visible = practice
	rage_button.visible = not practice
	rage_face.visible = not practice
	skill_buttons[Rules.Skill.GUARD].visible = not practice
	_layout_combat_toolbar()
	for index in range(2):
		rage_labels[index].visible = not practice
		rage_bars[index].visible = not practice
	if practice:
		player_titles[1].text = "Bia"
		target_break_label = UI.label(player_cards[1], Rect2(8, 43, 147, 16), "", 13, UI.MUTED)
		stamina_bars[1].visible = false
		restart_button.tooltip_text = "Hồi bia, xóa bộ đếm và đổi gió  ·  R"
	_build_help(items_enabled)
	if not practice:
		_build_rewards()
	turn_intro = ColorRect.new()
	turn_intro.color = Color.TRANSPARENT
	turn_intro.size = Maps.VIEW_SIZE
	turn_intro.mouse_filter = Control.MOUSE_FILTER_STOP
	turn_intro.visible = false
	add_child(turn_intro)
	turn_intro_label = _centered_label(turn_intro, Rect2(230, 210, 500, 65), 34, AMBER)
	turn_intro_label.add_theme_color_override("font_outline_color", Color("#132536"))
	turn_intro_label.add_theme_constant_override("outline_size", 5)
	# Child of the main line so it fades and slides with it.
	turn_intro_extra = _centered_label(turn_intro_label, Rect2(0, 58, 500, 30), 20, UI.INK)
	turn_intro_extra.text = "Được thêm một lượt"
	turn_intro_extra.add_theme_color_override("font_outline_color", Color("#132536"))
	turn_intro_extra.add_theme_constant_override("outline_size", 4)
	turn_intro_extra.visible = false


## extra: the same seat aims again right after its own turn. Said only once it happens, like DDTank41's
## "nhận được thêm 1 lần tấn công"; the order itself is never forecast (SD-02 3.3).
func show_turn_intro(remaining: float, duration: float, seat: int, reduced_motion: bool, extra := false) -> void:
	turn_intro.visible = remaining > 0.0
	if not turn_intro.visible:
		return
	turn_intro_label.text = "Đến lượt P%d!" % (seat + 1)
	turn_intro_extra.visible = extra
	turn_intro_label.add_theme_color_override("font_color", UI.PLAYERS[seat])
	var elapsed := duration - remaining
	turn_intro_label.modulate.a = minf(clampf(elapsed / 0.2, 0.0, 1.0), clampf(remaining / 0.25, 0.0, 1.0))
	turn_intro_label.position.y = 210.0 if reduced_motion else 210.0 + 14.0 * (1.0 - clampf(elapsed / 0.25, 0.0, 1.0))


func refresh(state: Rules, angle: float, power: float, charging: bool, last_shot: String) -> void:
	var aiming := state.phase == Rules.Phase.AIM
	if admin_aim_button != null:
		admin_aim_button.disabled = not aiming or charging
	var finished := state.phase == Rules.Phase.FINISHED
	var highlighted := state.active if not finished else state.winner
	var seat_switched := active_seat != state.active
	for index in range(2):
		var feet := state.feet[index]
		var screen_feet := feet - view_rect.position
		var card := player_cards[index]
		var y := screen_feet.y - 153
		var right := Maps.VIEW_SIZE.x - 8.0
		if practice and y < combat_panel.get_rect().end.y and y + card.size.y > combat_panel.position.y:
			right = combat_panel.position.x - 8.0
		card.position = Vector2(clampf(screen_feet.x - 81, 8, right - card.size.x), y)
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
		_track_trail(hp_bars[index])
		_track_trail(stamina_bars[index])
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
		skills_toggle.text = "Kỹ năng: %s" % ("Bật" if state.skills_enabled else "Tắt")
		skills_toggle.disabled = not aiming
		wind_button.disabled = not aiming
	else:
		rage_button.disabled = not state.can_use_rage()
		rage_button.tooltip_text = _rage_tooltip(state)
		_set_rage_target(float(state.rage[state.active]), seat_switched)
		rage_button.set_pressed_no_signal(state.rage_armed)
		pass_button.disabled = not state.can_pass_turn() or charging
	_refresh_seat_cluster(state, highlighted, seat_switched)
	_refresh_turn_count(state, aiming)
	if active_seat != state.active:
		active_seat = state.active
		active_portrait.queue_redraw()
		_slide_in_plate()
	if not practice and seat_loadouts.size() > active_seat:
		var weapon := Catalog.weapon(seat_loadouts[active_seat])
		var title: String = weapon.get("name", "Sấm Sét")
		active_name.text = "P%d · %s" % [active_seat + 1, title]
		active_name.add_theme_color_override("font_color", UI.PLAYERS[active_seat])
		_refresh_shooter_plate()
	countdown.visible = aiming and not practice
	pass_button.visible = countdown.visible
	countdown_caption.visible = countdown.visible and charging
	countdown_caption.text = "Tạm dừng" if charging else "Giây còn lại"
	var seconds := ceili(state.aim_ticks / 60.0)
	countdown.text = str(seconds)
	var urgent := seconds <= COUNTDOWN_URGENT
	countdown.add_theme_color_override("font_color", COUNTDOWN_ALARM if urgent else COUNTDOWN_CALM)
	countdown.add_theme_color_override("font_outline_color", Color("#ffd475") if urgent else Color("#111824"))
	dock_bars[0].tooltip_text = "Máu %d / %d" % [state.health[state.active], state.max_hp[state.active]]
	dock_bars[1].tooltip_text = "Thể lực %d / %d" % [state.stamina[state.active], state.stamina_cap(state.active)]
	if not practice:
		dock_bars[1].tooltip_text += " · Đi còn %d" % floori(state.walk_left())
	dock_bars[0].max_value = state.max_hp[state.active]
	dock_bars[0].value = state.health[state.active]
	dock_bars[1].max_value = state.stamina_cap(state.active)
	dock_bars[1].value = state.stamina[state.active]
	# The dock follows the seat on turn, so a new seat starts without the previous seat's trail.
	_track_trail(dock_bars[0], seat_switched)
	_track_trail(dock_bars[1], seat_switched)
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
	movement_warning.visible = last_shot == MOVEMENT_SHORTFALL
	feedback_label.visible = not movement_warning.visible and not last_shot.is_empty()
	_fit_feedback()
	feedback_label.position.y = 186 if countdown_caption.visible else 164
	# SD-12: like DDTank41 `ArrowView.__weapAngle`/`__changeAngle` (`gunAngle − playerAngle × direction`), the
	# readout is the shot elevation, gun angle plus body tilt, so it changes while crawling on a slope and
	# matches the real shot. The weapon limits stay on the gun angle; the dial's limit arc turns with the body.
	var facing: float = state.facing[state.active]
	var shown := state.shot_angle(state.active, angle, facing)
	angle_label.text = "%d°" % roundi(shown)
	if not is_equal_approx(dial_min, state.min_angle()) or not is_equal_approx(dial_max, state.max_angle()):
		dial_min = state.min_angle()
		dial_max = state.max_angle()
		angle_dial.queue_redraw()
	if (not is_equal_approx(dial_angle, angle) or dial_facing != facing
			or not is_equal_approx(dial_tilt, shown - angle)):
		dial_facing = facing
		dial_angle = angle
		dial_tilt = shown - angle
		angle_dial.queue_redraw()
	var lean := ""
	if roundi(dial_tilt) != 0:
		lean = " Súng %d°, thân %+d°." % [roundi(angle), roundi(dial_tilt)]
	angle_dial.tooltip_text = "Góc %d°.%s Kéo kim hoặc dùng ↑/↓. Súng giới hạn %d–%d°." % [
		roundi(shown), lean, dial_min, dial_max]
	# SD-12 GM-14: the dial stays live while +1/+2 rounds wait to be re-aimed.
	var dial_live := aiming or state.next_round_pending()
	angle_dial.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if dial_live else Control.CURSOR_ARROW
	if not dial_live:
		angle_dragging = false
	dial_enabled = dial_live
	power_enabled = aiming
	power_value = power
	power_strip.tooltip_text = "Lực %d" % roundi(power_value * 100.0)
	if last_power >= 0.0:
		power_strip.tooltip_text += " · Phát trước %d" % roundi(last_power * 100.0)
	if power_mark >= 0.0:
		power_strip.tooltip_text += " · Mốc %d" % roundi(power_mark * 100.0)
	power_strip.tooltip_text += "\nBấm lên thước để đặt mốc, chuột phải để xóa. Giữ Space để tích lực, thả để bắn."
	power_strip.modulate.a = 1.0 if aiming else 0.6
	power_strip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if aiming else Control.CURSOR_ARROW
	for skill in range(skill_buttons.size()):
		var armed: bool = state.guarding[state.active]
		var button := skill_buttons[skill]
		button.disabled = not state.can_use_skill(skill)
		_set_tool_active(button, armed)
		button.tooltip_text = "Khiên · kỹ năng sẵn có · %d thể lực. Giảm 50%% sát thương nhận đến lượt sau. %s" % [
			Rules.SKILL_COSTS[skill], "Đang bật." if armed else skill_block_text(state, skill)]
		button.tooltip_text = button.tooltip_text.strip_edges()
	_refresh_damage_items(state)
	for item in range(item_buttons.size()):
		var button := item_buttons[item]
		if button == null:
			continue
		var chosen := state.item_used(item) and not state.bag_used_item(item)
		var block := state.item_block(item)
		button.disabled = block != Rules.Block.NONE
		var charges := state.charges_left(item)
		_set_tool_active(button, chosen, block)
		var blocked := _item_reason(state, item, block)
		var shortcut := _combat_shortcut(item)
		var key_hint := " · Phím %s" % shortcut if not shortcut.is_empty() else ""
		if item == Rules.Item.TELEPORT:
			# The built-in Bay shows its recharge, not a count: bought Bay lives in a bag slot (SD-02 4.3).
			var wait := state.teleport_turns_left(state.active)
			button.tooltip_text = "Bay sẵn có · %s%s · %s. Tự hồi sau %d lượt trận, không tính Bay mua trong túi. %s" % [
				ITEM_EFFECTS[item], key_hint, _cost_text(state, item), Rules.TELEPORT_RECHARGE_TURNS,
				"Sẵn sàng." if blocked.is_empty() and not chosen else blocked]
			item_icons[item].set_charge_count(wait if wait > 0 and not chosen else -1)
			continue
		button.tooltip_text = "%s%s · %s. %s" % [ITEM_EFFECTS[item], key_hint, _cost_text(state, item), blocked]
		if charges > 0:
			button.tooltip_text += " Còn %d lần." % charges
		item_icons[item].set_charge_count(charges)
	_refresh_bag(state)
	_refresh_free_slot(state)
	_refresh_buffs(state)
	map_state = state
	var map_name: String = Maps.SHORT_NAMES[state.map_id]
	if map_name_label.text != map_name:
		map_name_label.text = map_name
		map_panel.tooltip_text = _map_tooltip(Maps.NAMES[state.map_id])
	_refresh_camera_look(state)
	map_panel.queue_redraw()
	power_strip.queue_redraw()
	rage_face.queue_redraw()


## Away from the shooter: the minimap hint says how to come back, the frame turns gold and a badge names the view.
func _refresh_camera_look(state: Rules) -> void:
	var looking := looking_away(state)
	map_hint_label.text = MAP_HINT_BACK if looking else MAP_HINT
	map_hint_label.add_theme_color_override("font_color", MAP_LOOK if looking else UI.MUTED)
	var target := ("bia" if practice else "đối thủ") if camera_look == CameraLook.OPPONENT else "chỗ khác"
	var look_text := "Đang xem %s  ·  V quay về" % target
	if look_label.text != look_text:
		look_label.text = look_text
		var width := look_label.get_theme_font("font").get_string_size(look_text, HORIZONTAL_ALIGNMENT_LEFT, -1,
				LOOK_BADGE_FONT).x + 36.0
		look_badge.size = Vector2(width, 28)
		look_badge.position.x = Maps.VIEW_SIZE.x / 2.0 - width / 2.0
	look_badge.visible = looking and not movement_warning.visible and not (turn_intro != null and turn_intro.visible)


func looking_away(state: Rules) -> bool:
	return camera_look != CameraLook.SEAT and state != null and state.phase == Rules.Phase.AIM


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
	var forfeited := state.finish_reason == "surrender" and state.winner != 0
	if forfeited:
		reward_xp_label.text = "Đầu hàng · Không nhận KN"
	set_help_open(false)
	restart_button.hide()
	hub_button.hide()
	help_button.hide()
	reward_title.text = _status(state, false)
	reward_title.add_theme_color_override("font_color", UI.PLAYERS[state.winner] if state.winner >= 0 else UI.INK)
	reward_message.text = "Chọn một thẻ để nhận thưởng."
	if state.finish_reason == "turn_limit":
		reward_message.text = "Hết 30 lượt · Chọn một thẻ để nhận thưởng."
	elif state.finish_reason == "surrender":
		reward_message.text = "Đầu hàng · Chọn một thẻ để nhận thưởng."
	elif state.finish_reason == "fall":
		reward_message.text = "Rơi khỏi sân · Chọn một thẻ để nhận thưởng."
	for card in reward_cards:
		card.text = "✦\nLật thẻ"
		card.disabled = forfeited
		card.visible = not forfeited
	if forfeited:
		reward_message.text = "Đầu hàng · Không nhận thưởng."
	reward_replay.disabled = not forfeited
	reward_room.disabled = not forfeited
	reward_overlay.show()
	_animate_rewards()
	if forfeited:
		reward_room.grab_focus()
	else:
		reward_cards[0].grab_focus()


## Dim the field, bring in the title, then the cards one after another.
func _animate_rewards() -> void:
	_reset_reward_motion()
	if not is_inside_tree():
		return
	reward_overlay.modulate.a = 0.0
	reward_title.modulate.a = 0.0
	_reward_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_reward_tween.tween_property(reward_overlay, "modulate:a", 1.0, REWARD_FADE_SECONDS)
	_reward_tween.tween_property(reward_title, "modulate:a", 1.0, REWARD_CARD_SECONDS).set_delay(REWARD_FADE_SECONDS * 0.6)
	for index in reward_cards.size():
		var card := reward_cards[index]
		card.pivot_offset = card.size * 0.5
		card.scale = Vector2(0.9, 0.9)
		card.modulate.a = 0.0
		var delay := REWARD_FADE_SECONDS + index * REWARD_CARD_STAGGER
		_reward_tween.tween_property(card, "scale", Vector2.ONE, REWARD_CARD_SECONDS).set_delay(delay)
		_reward_tween.tween_property(card, "modulate:a", 1.0, REWARD_CARD_SECONDS).set_delay(delay)


func _reset_reward_motion() -> void:
	if _reward_tween != null:
		_reward_tween.kill()
		_reward_tween = null
	reward_overlay.modulate.a = 1.0
	reward_title.modulate.a = 1.0
	for card in reward_cards:
		card.scale = Vector2.ONE
		card.modulate.a = 1.0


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
	_reset_reward_motion()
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
	# SD-02 2.4: wide and tall enough that the duel-with-items rules fit at 15 px (10 px at 640×360).
	help_panel = UI.panel(help_overlay, Rect2(40, 24, 880, 492))
	var style := UI.panel_style(Color(UI.PANEL, 0.97), AMBER)
	style.set_border_width_all(2)
	help_panel.add_theme_stylebox_override("panel", style)
	UI.label(help_panel, Rect2(22, 12, 400, 30), "Hướng dẫn" + ("  ·  Phòng tập" if practice else ""), 21, AMBER)
	help_close = UI.button(help_panel, Rect2(750, 12, 110, 34), "Đóng · H")
	help_close.add_theme_font_size_override("font_size", 15)
	help_close.pressed.connect(func() -> void: set_help_open(false))
	if not practice:
		for seat in 2:
			var surrender := UI.button(help_panel, Rect2(510 + seat * 116, 12, 110, 34), "P%d đầu hàng" % (seat + 1))
			surrender.add_theme_font_size_override("font_size", 15)
			surrender.pressed.connect(func() -> void: surrender_requested.emit(seat))
	var costs := Rules.ITEM_COSTS
	var controls := [
		"↑ ↓ / W S / Mặt số    Chỉnh góc, 1° mỗi nấc",
		"Space    Giữ để tích lực, thả để bắn",
		"Bấm thước    Mốc đỏ · chuột phải xóa",
		"Dải đỏ    Lực phát trước",
		"4–8    Tăng sát thương từ +50% tới +10%",
	]
	var rules: Array[String] = []
	if practice:
		controls.append_array(["1–3    Chọn +2, x3, +1", "G    Đổi gió", "V    Xem bia / về chỗ mình", "R    Đặt lại bia", "Esc    Về phòng", "H    Mở hoặc đóng hướng dẫn"])
		rules.append_array([
			"Gió giữ nguyên giữa các phát. Bắn thử rồi chỉnh.",
			"Bật Kỹ năng để dùng các ô 1–8. Thể lực hồi đầy sau mỗi phát.",
		])
	else:
		controls.insert(4, "← → / A D    Di chuyển, 1 thể lực mỗi bước")
		if items_enabled:
			controls.append("1–3    Dùng +2, x3, +1")
			controls.append("Ô túi / F    Dùng đạo cụ mang theo / Bay sẵn có")
		controls.append_array(["Q    Bật Nộ", "P    Bỏ lượt, +%d Nộ" % Rules.PASS_RAGE,
			"V    Xem đối thủ / về chỗ mình", "R    Chơi lại", "Esc    Về phòng", "H    Mở hoặc đóng hướng dẫn"])
		rules.append("Mỗi lượt có %d thể lực, thêm 1 cho mỗi 30 Nhanh. Thể lực đã tiêu làm lượt sau đến chậm hơn." % Rules.MAX_STAMINA)
		if items_enabled:
			rules.append("Kỹ năng và hỗ trợ trận dùng chung thể lực. Bấm là dùng, không hoàn.")
	rules.append("Các mức tăng sát thương cộng dồn với nhau và với Nộ. Rê ô để xem phí thể lực.")
	if not practice:
		rules.append("Khiên · %d: giảm 50%% sát thương nhận tới lượt sau." % Rules.SKILL_COSTS[Rules.Skill.GUARD])
	if items_enabled:
		rules.append_array([
			"+1 · %d: thêm 1 lượt, mỗi viên 90%%." % costs[Rules.Item.PLUS_ONE],
			"+2 · %d: thêm 2 lượt, mỗi viên 60%%." % costs[Rules.Item.PLUS_TWO],
			"x3 · %d: tỏa 3 tia, mỗi tia 50%%. Tối đa 2 món nhóm +1/+2/x3." % costs[Rules.Item.TRIPLE],
		])
		if not practice:
			rules.append_array([
				"Băng · %d: đối thủ trong vùng nổ bỏ 2 lượt." % costs[Rules.Item.FREEZE],
				"Bay · %d: tới chỗ đạn đáp, góc 0–90°." % costs[Rules.Item.TELEPORT],
				"Hạt nhân · %d: nổ rộng, khoét hố sâu." % costs[Rules.Item.NUCLEAR],
				"Mua Băng, Bay, Hạt nhân tại phòng; mỗi ô dùng một lần.",
			])
	if not practice:
		rules.append("Nộ: +%d mỗi phát, +%d bỏ lượt, +1 mỗi %d HP mất. Cấm x3." % [Rules.SHOT_RAGE, Rules.PASS_RAGE, Rules.RAGE_HP_PER_POINT])
	_help_column(Rect2(22, 56, 310, 420), "Điều khiển", "\n".join(controls))
	var rules_title := "Mẹo và hỗ trợ" if practice else "Thể lực"
	if not practice and items_enabled:
		rules_title += " và hỗ trợ"
	_help_column(Rect2(350, 56, 510, 420), rules_title, "\n".join(rules))
	help_overlay.hide()


func _help_column(bounds: Rect2, title: String, body: String) -> void:
	UI.label(help_panel, Rect2(bounds.position, Vector2(bounds.size.x, 24)), title, 16, UI.MUTED)
	var text := UI.label(help_panel, Rect2(bounds.position + Vector2(0, 28), bounds.size - Vector2(0, 28)), body, 15)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_constant_override("line_spacing", 3)
	help_bodies.append(text)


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


## Tooltip reason for an item the seat cannot afford, e.g. "Thiếu 23 thể lực (còn 87, cần 110)."
func _stamina_shortfall(state: Rules, item: int) -> String:
	var left: int = state.stamina[state.active]
	var cost: int = state.item_cost(item)
	return "Thiếu %d thể lực (còn %d, cần %d)." % [cost - left, left, cost]


func _build_buff_panel(dock: Panel) -> void:
	buff_pow_halo = _dock_panel(dock, Rect2(POWER_STRIP_AT.x - 3, -43, 108, 38), 15,
		Color(PowAura.GOLD, 0.28), Color(PowAura.GOLD, 0.9))
	buff_pow_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buff_pow_halo.hide()
	buff_panel = _dock_panel(dock, Rect2(POWER_STRIP_AT.x, -40, 102, 32), 12, DOCK_FILL, RAGE_COLOR)
	buff_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	for item in range(ITEM_TITLES.size()):
		var tile := Control.new()
		tile.size = Vector2(28, 28)
		tile.tooltip_text = ITEM_TITLES[item]
		tile.mouse_filter = Control.MOUSE_FILTER_PASS
		buff_panel.add_child(tile)
		tile.add_child(ItemIcon.new(item, 28.0))
		buff_items.append(tile)
	buff_guard = ItemIcon.new(ItemIcon.GUARD, 28.0)
	buff_guard.mouse_filter = Control.MOUSE_FILTER_PASS
	buff_guard.tooltip_text = "Khiên"
	buff_panel.add_child(buff_guard)
	buff_rage = RageIcon.new(28.0)
	buff_panel.add_child(buff_rage)
	buff_panel.hide()
	# White ring that leaves the strip's edge when a shot locks its buffs; drawn over the strip.
	buff_lock_ring = Control.new()
	buff_lock_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buff_lock_ring.draw.connect(_draw_lock_ring)
	dock.add_child(buff_lock_ring)


## Buffs of the shot being aimed, or once fired the buffs it locked (`Rules.shot_buffs`), which both
## seats see until the turn passes. Same order either way so nothing jumps at the lock.
func _refresh_buffs(state: Rules) -> void:
	var locked := state.phase == Rules.Phase.FLIGHT and not state.shot_buffs.is_empty()
	var shown := {}
	for item: int in COMBAT_ORDER + [Rules.Item.FREEZE, Rules.Item.TELEPORT, Rules.Item.NUCLEAR]:
		shown[buff_items[item]] = item in state.shot_buffs if locked else state.item_used(item)
	shown[buff_guard] = Rules.BUFF_GUARD in state.shot_buffs if locked else state.guarding[state.active]
	shown[buff_rage] = Rules.BUFF_RAGE in state.shot_buffs if locked else state.rage_armed
	var want: bool = shown.values().has(true) and state.phase != Rules.Phase.FINISHED
	if not want:
		# Keep the last icons while the strip fades out.
		_leave_buffs()
		return
	if _buff_leaving:
		_stop_buff_tween()
	var x := BUFF_FIRST_ICON_X
	for control: Control in shown:
		control.visible = shown[control]
		if control.visible:
			control.position = Vector2(x, 2)
			x += 32.0
	var panel_was_visible := buff_panel.visible
	buff_panel.visible = true
	buff_panel.size.x = x + 4.0
	buff_pow_halo.size.x = buff_panel.size.x + 6.0
	buff_pow_halo.visible = locked and buff_rage.visible
	if locked and not _buff_locked:
		_lock_buffs()
	_buff_locked = locked
	if not panel_was_visible:
		_pop_in(buff_panel, false)
	for control: Control in shown:
		var on := control.visible and buff_panel.visible
		if on and not _buff_shown.get(control, false) and not locked:
			_pop_in(control, true)
			_ring_out(control, _buff_color(control))
		_buff_shown[control] = on


func _stop_buff_tween() -> void:
	if buff_panel.has_meta("strip_tween"):
		(buff_panel.get_meta("strip_tween") as Tween).kill()
		buff_panel.remove_meta("strip_tween")
	_buff_leaving = false
	for control: Control in [buff_panel, buff_pow_halo]:
		control.modulate.a = 1.0
		control.scale = Vector2.ONE
	buff_panel.position.y = -40.0
	buff_pow_halo.position.y = -43.0


## Lock-in: the strip pops to BUFF_LOCK_POP and settles while a white ring spreads from its edge.
func _lock_buffs() -> void:
	_stop_buff_tween()
	if not buff_panel.is_inside_tree():
		return
	buff_panel.pivot_offset = buff_panel.size * 0.5
	buff_lock_ring.position = buff_panel.position
	buff_lock_ring.size = buff_panel.size
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	buff_panel.scale = Vector2(BUFF_LOCK_POP, BUFF_LOCK_POP)
	tween.tween_property(buff_panel, "scale", Vector2.ONE, BUFF_LOCK_SECONDS)
	tween.tween_method(func(k: float) -> void:
		_buff_lock_k = k
		buff_lock_ring.queue_redraw(), 0.0, 1.0, BUFF_LOCK_SECONDS)
	buff_panel.set_meta("strip_tween", tween)


func _draw_lock_ring() -> void:
	if _buff_lock_k >= 1.0 or not buff_panel.visible:
		return
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.set_corner_radius_all(12 + roundi(8.0 * _buff_lock_k))
	ring.set_border_width_all(maxi(1, roundi(3.0 * (1.0 - _buff_lock_k))))
	ring.border_color = Color(1, 1, 1, 0.95 * (1.0 - _buff_lock_k))
	ring.set_expand_margin_all(1.0 + 9.0 * _buff_lock_k)
	ring.anti_aliasing = true
	buff_lock_ring.draw_style_box(ring, Rect2(Vector2.ZERO, buff_lock_ring.size))


## The turn passed (or the last buff was cleared): a locked strip fades and drops, an aiming one just hides.
func _leave_buffs() -> void:
	_buff_shown.clear()
	if not buff_panel.visible or _buff_leaving:
		return
	if not _buff_locked or not buff_panel.is_inside_tree():
		_stop_buff_tween()
		buff_panel.hide()
		buff_pow_halo.hide()
		_buff_locked = false
		return
	_stop_buff_tween()
	_buff_leaving = true
	_buff_locked = false
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for control: Control in [buff_panel, buff_pow_halo]:
		tween.tween_property(control, "modulate:a", 0.0, BUFF_LEAVE_SECONDS)
		tween.tween_property(control, "position:y", control.position.y + BUFF_LEAVE_DROP, BUFF_LEAVE_SECONDS)
	tween.chain().tween_callback(func() -> void:
		_stop_buff_tween()
		buff_panel.hide()
		buff_pow_halo.hide())
	buff_panel.set_meta("strip_tween", tween)


func _buff_color(control: Control) -> Color:
	if control == buff_rage:
		return RAGE_COLOR
	if control == buff_guard:
		return ItemIcon.COLORS[ItemIcon.GUARD]
	return ItemIcon.COLORS.get(buff_items.find(control), RAGE_COLOR)


## A soft disc and a thin ring spread out from the buff's centre and fade, drawn over the strip.
func _ring_out(control: Control, color: Color) -> void:
	if not control.is_inside_tree():
		return
	var ring := Control.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var half := control.size * 0.5 if control.size != Vector2.ZERO else Vector2(14, 14)
	ring.position = control.position + half
	ring.set_meta("t", 0.0)
	buff_panel.add_child(ring)
	ring.draw.connect(func() -> void:
		var t: float = ring.get_meta("t")
		var radius := lerpf(BUFF_RING_RADIUS.x, BUFF_RING_RADIUS.y, t)
		var fade := 1.0 - t
		ring.draw_circle(Vector2.ZERO, radius * 0.8, Color(color, 0.28 * fade * fade))
		ring.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(color, 0.95 * fade), lerpf(3.0, 1.0, t), true))
	var tween := ring.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(func(t: float) -> void:
		ring.set_meta("t", t)
		ring.queue_redraw(), 0.0, 1.0, BUFF_RING_SECONDS)
	tween.tween_callback(ring.queue_free)


## A buff that just turned on grows from 70% with a slight overshoot and fades in, without moving the strip.
func _pop_in(control: Control, grow: bool) -> void:
	if control.has_meta("pop_tween"):
		(control.get_meta("pop_tween") as Tween).kill()
	control.scale = Vector2.ONE
	control.modulate.a = 1.0
	if not control.is_inside_tree():
		return
	var tween := control.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	control.modulate.a = 0.0
	tween.tween_property(control, "modulate:a", 1.0, BUFF_POP_SECONDS * 0.6)
	if grow:
		control.pivot_offset = control.size * 0.5 if control.size != Vector2.ZERO else Vector2(14, 14)
		control.scale = Vector2(BUFF_POP_FROM, BUFF_POP_FROM)
		tween.tween_property(control, "scale", Vector2.ONE, BUFF_POP_SECONDS).set_trans(Tween.TRANS_BACK)
	control.set_meta("pop_tween", tween)


## Seat colour on the shooter plate: stripe on its left edge and a coloured ring round the portrait.
func _refresh_shooter_plate() -> void:
	var tint: Color = UI.PLAYERS[active_seat]
	shooter_stripe.color = tint
	var ring := StyleBoxFlat.new()
	ring.bg_color = UI.EDGE
	ring.border_color = tint
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(4)
	shooter_frame.add_theme_stylebox_override("panel", ring)


## The "Đến lượt" plate slides in from the left when the seat on turn changes.
func _slide_in_plate() -> void:
	if _plate_tween != null:
		_plate_tween.kill()
		_plate_tween = null
	active_plate.position.x = PLATE_X
	active_plate.modulate.a = 1.0
	if practice or not is_inside_tree():
		return
	active_plate.position.x = PLATE_X - PLATE_SLIDE
	active_plate.modulate.a = 0.0
	_plate_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_plate_tween.tween_property(active_plate, "position:x", PLATE_X, PLATE_SECONDS)
	_plate_tween.tween_property(active_plate, "modulate:a", 1.0, PLATE_SECONDS * 0.8)


## Keep the bar's value exact and remember where it was, so the lost part trails behind.
func _track_trail(bar: ProgressBar, snap := false) -> void:
	var ratio := bar.ratio
	var entry: Array = _trails.get(bar, [ratio, 0.0, ratio])
	if snap or ratio >= entry[0]:
		entry = [ratio, 0.0, ratio]
	elif ratio < entry[2] - 0.0001:
		# New loss restarts the hold so several hits in a row read as one larger drop.
		entry[1] = TRAIL_HOLD
	entry[2] = ratio
	_trails[bar] = entry
	_show_trail(bar, entry[0])


func _advance_trails(delta: float) -> void:
	for bar: ProgressBar in _trails:
		var entry: Array = _trails[bar]
		if entry[0] <= entry[2]:
			continue
		if entry[1] > 0.0:
			entry[1] = maxf(0.0, entry[1] - delta)
			continue
		entry[0] = lerpf(entry[0], entry[2], 1.0 - exp(-delta * TRAIL_RATE))
		if entry[0] - entry[2] < 0.002:
			entry[0] = entry[2]
		_show_trail(bar, entry[0])


func _show_trail(bar: ProgressBar, trail: float) -> void:
	if bar in dock_bars:
		bar.set_meta("trail", trail)
		bar.queue_redraw()
		return
	var rect: ColorRect = _trail_rects.get(bar)
	if rect == null:
		rect = ColorRect.new()
		rect.color = TRAIL_COLOR
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(rect)
		_trail_rects[bar] = rect
	var width := bar.size.x * maxf(0.0, trail - bar.ratio)
	rect.position = Vector2(bar.size.x * bar.ratio, 0)
	rect.size = Vector2(width, bar.size.y)
	rect.visible = width >= 0.5


func _refresh_damage_items(state: Rules) -> void:
	var total := state.damage_multiplier(state.weapons[state.active])
	for slot in range(damage_buttons.size()):
		var item: int = DAMAGE_ITEMS[slot]
		var button := damage_buttons[slot]
		var block := state.item_block(item)
		button.disabled = block != Rules.Block.NONE
		_set_tool_active(button, state.item_used(item), block)
		var reason := _block_text(state, item, block)
		if not reason.is_empty():
			reason = " " + reason
		button.tooltip_text = "%s sát thương lên đối thủ cho mọi viên của phát này. Cộng dồn với món còn lại và Nộ. %s. Phím %s. Hệ số hiện tại ×%s.%s" % [
			ITEM_TITLES[item], _cost_text(state, item), _combat_shortcut(item), String.num(total, 2), reason]


## A used slot keeps the selected style (and, once it cannot be used again, stays pressed and disabled).
## A slot that another used item locks out turns black and white with a padlock; other blocks only fade.
func _set_tool_active(button: Button, active: bool, block := Rules.Block.NONE) -> void:
	button.set_pressed_no_signal(active)
	var numbered := button.get_parent() == combat_panel
	button.add_theme_stylebox_override("disabled", (selected_combat_tool if active else disabled_combat_tool) if numbered else (selected_tool if active else disabled_tool))
	var icon := button.get_child(0) as ItemIcon
	var locked := block == Rules.Block.CONFLICT and not active
	icon.set_locked(locked)
	icon.set_dimmed(button.disabled and not active and not locked)


## Why the item cannot be used now, for the feedback line when its key or slot is pressed.
func item_block_text(state: Rules, item: int) -> String:
	return _item_reason(state, item, state.item_block(item))


func _item_reason(state: Rules, item: int, block: Rules.Block) -> String:
	if block == Rules.Block.USED and state.bag_used_item(item):
		return "Đã dùng %s mua trong lượt này." % ITEM_TITLES[item]
	if block == Rules.Block.CHARGES and item == Rules.Item.TELEPORT:
		return "Hồi sau %d lượt nữa." % state.teleport_turns_left(state.active)
	if block == Rules.Block.CHARGES and Rules.AMMO_ITEMS.has(item):
		return "Không còn trong túi." if state.purchased_items else "Hết lượt dùng."
	return _block_text(state, item, block)


func bag_block_text(state: Rules, slot: int) -> String:
	match state.bag_block(slot):
		Rules.Block.EMPTY:
			return "Trống. Mua ở Phòng chờ trước trận."
		Rules.Block.CHARGES:
			return "Đã dùng ô này ở lượt trước."
		Rules.Block.USED:
			var item := state.bag_item(slot)
			if slot in state.bag_turn:
				return "Đã dùng ô này trong lượt này."
			if item == Rules.Item.TELEPORT and not state.bag_used_item(item):
				return "Đã dùng Bay sẵn có trong lượt này."
			return "Đã dùng %s trong lượt này." % ITEM_TITLES[item]
	return _block_text(state, state.bag_item(slot), state.bag_block(slot))


func rage_block_text(state: Rules) -> String:
	match state.rage_block():
		Rules.Block.USED:
			return "Đã bật trong lượt này."
		Rules.Block.CONFLICT:
			return "Không dùng cùng %s." % _conflict_names(state.rage_conflicts())
		Rules.Block.STAMINA:
			return "Chưa đầy (%d%%)." % state.rage[state.active]
	return ""


func skill_block_text(state: Rules, skill: int) -> String:
	if not state.skills_enabled or state.practice or state.phase != Rules.Phase.AIM:
		return ""
	if state.guarding[state.active]:
		return "Đã bật trong lượt này."
	var left: int = state.stamina[state.active]
	var cost: int = Rules.SKILL_COSTS[skill]
	return "Thiếu %d thể lực (còn %d, cần %d)." % [cost - left, left, cost] if left < cost else ""


## The active seat's room bag: an item per slot, an empty slot says so, a spent slot fades with 0.
func _refresh_bag(state: Rules) -> void:
	for slot in Rules.BAG_SLOTS:
		var button := bag_buttons[slot]
		var item := state.bag_item(slot) if state.purchased_items else -1
		var block := state.bag_block(slot)
		var icon := bag_icons[slot]
		icon.visible = item >= 0
		bag_empty_labels[slot].visible = item < 0
		button.disabled = block != Rules.Block.NONE
		var used_now := slot in state.bag_turn
		_set_tool_active(button, used_now, block)
		if item < 0:
			button.tooltip_text = "Ô túi %d · %s" % [slot + 1, bag_block_text(state, slot)]
			button.set("accessibility_name", "Ô túi %d trống" % (slot + 1))
			continue
		if icon.item != item:
			icon.item = item
			icon.queue_redraw()
		var tint: Color = ItemIcon.COLORS[item]
		button.add_theme_stylebox_override("normal", _rounded_style(Color("#334a65"), Color(tint, 0.55), 10))
		button.add_theme_stylebox_override("hover", _rounded_style(Color("#455e7d"), tint, 10))
		icon.set_charge_count(0 if block == Rules.Block.CHARGES else -1)
		var note := "Bay mua, không làm Bay sẵn có hồi lại. " if item == Rules.Item.TELEPORT else ""
		var reason := "" if block == Rules.Block.NONE else bag_block_text(state, slot)
		button.tooltip_text = ("Ô túi %d · %s · %s. %s. %sMỗi ô dùng 1 lần. %s" % [slot + 1, ITEM_TITLES[item],
			ITEM_EFFECTS[item], _cost_text(state, item), note, reason]).strip_edges()
		button.set("accessibility_name", "Ô túi %d · %s" % [slot + 1, ITEM_TITLES[item]])


## Why a slot cannot be used, for its tooltip; empty when it can.
func _block_text(state: Rules, item: int, block: Rules.Block) -> String:
	match block:
		Rules.Block.USED:
			var uses := state.item_uses(item)
			return "Đã dùng %d lần trong lượt này." % uses if uses > 1 else "Đã dùng trong lượt này."
		Rules.Block.CHARGES:
			return "Hết lượt dùng."
		Rules.Block.CONFLICT:
			return "Không dùng cùng %s." % _conflict_names(state.item_conflicts(item))
		Rules.Block.STAMINA:
			return _stamina_shortfall(state, item)
		Rules.Block.OFF:
			return "Đang tắt trong phòng này."
		Rules.Block.PHASE:
			return "Chỉ dùng khi đang ngắm."
		Rules.Block.CALM:
			return "Đang lặng gió, không có gió để đổi."
		Rules.Block.FULL:
			return "Nộ đã đầy."
	if state.item_uses(item) == 1:
		return "Đã dùng 1 lần, dùng thêm được 1 lần."
	return ""


func _conflict_names(items: Array[int]) -> String:
	var names: Array[String] = []
	for used in items:
		names.append("Pow" if used == Rules.BUFF_RAGE else ITEM_TITLES[used])
	return ", ".join(names)


## A new Rage value for the dial. A seat change snaps, so the dial never runs from the other seat's Rage.
func _set_rage_target(value: float, snap: bool) -> void:
	if snap:
		rage_shown = value
		_rage_to = value
		_rage_clock = -1.0
		_rage_trail_clock = -1.0
		_rage_flash = -1.0
		_show_rage_text()
		return
	_show_rage_text()
	if is_equal_approx(value, _rage_to):
		return
	_rage_from = rage_shown
	_rage_to = value
	_rage_clock = 0.0
	if value < rage_shown:
		_rage_trail = maxf(rage_shown, _rage_trail if _rage_trail_clock >= 0.0 else 0.0)
		_rage_trail_clock = 0.0


func _advance_rage(delta: float) -> void:
	var moving := false
	if _rage_clock >= 0.0:
		_rage_clock += delta
		var t := minf(1.0, _rage_clock / RAGE_TWEEN)
		var before := rage_shown
		rage_shown = lerpf(_rage_from, _rage_to, 1.0 - (1.0 - t) * (1.0 - t))
		if t >= 1.0:
			_rage_clock = -1.0
		if before < Rules.MAX_RAGE and rage_shown >= Rules.MAX_RAGE:
			_rage_flash = 0.0
			_rage_beat = 0.0
		_show_rage_text()
		moving = true
	if _rage_trail_clock >= 0.0:
		_rage_trail_clock += delta
		if _rage_trail_clock > RAGE_TRAIL_SECONDS:
			_rage_trail_clock = -1.0
		moving = true
	if _rage_flash >= 0.0:
		_rage_flash += delta
		if _rage_flash > RAGE_FLASH_SECONDS:
			_rage_flash = -1.0
		moving = true
	if rage_shown >= Rules.MAX_RAGE:
		_rage_beat = fmod(_rage_beat + delta, RAGE_BEAT_SECONDS)
		moving = true
	if moving and rage_face != null and rage_face.is_visible_in_tree():
		rage_face.queue_redraw()


func _show_rage_text() -> void:
	if rage_button != null:
		rage_button.text = "Nộ\n%d%%" % roundi(rage_shown)


## What the dial draws on top of its arc: the pale lost part, the fill flash and the full beat (0–1 each).
func _rage_motion() -> Dictionary:
	var motion := {}
	if _rage_trail_clock >= 0.0:
		motion["trail"] = _rage_trail
		motion["trail_alpha"] = 1.0 - _rage_trail_clock / RAGE_TRAIL_SECONDS
	if _rage_flash >= 0.0:
		motion["flash"] = _rage_flash / RAGE_FLASH_SECONDS
	if rage_shown >= Rules.MAX_RAGE:
		motion["beat"] = 0.5 - 0.5 * cos(TAU * _rage_beat / RAGE_BEAT_SECONDS)
	return motion


func _rage_tooltip(state: Rules) -> String:
	var text := "Đầy Nộ để tăng sát thương phát kế theo Pow của vũ khí. Bật là tiêu hết thanh, không hủy được. Phím Q."
	var reason := rage_block_text(state)
	return text + " " + reason if not reason.is_empty() else text


func _process(delta: float) -> void:
	_advance_trails(delta)
	_advance_rage(delta)
	_advance_balloon_rewards(delta)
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
	_draw_map_frame(frame, MAP_LOOK if looking_away(map_state) else MAP_FRAME)
	if map_state.has_balloon():
		_draw_balloon_mark(_map_point(map_state.balloon))
	var markers := _seat_markers()
	# The seat on turn is drawn last so a close opponent never hides it, its ring or its arrow.
	var order := [1, 0] if previous_active == 0 else [0, 1]
	_draw_seat_mark(order[0], markers[order[0]])
	if map_state.has_impact:
		_draw_impact_mark(_map_point(map_state.impact))
	_draw_seat_mark(order[1], markers[order[1]])
	if map_state.phase == Rules.Phase.FLIGHT:
		for flight in map_state.flights:
			var at := _map_point(flight.position)
			map_panel.draw_circle(at, 3.2, MAP_MARK_EDGE, true, -1, true)
			map_panel.draw_circle(at, 2.2, MAP_SHOT, true, -1, true)


## Camera frame: a dark band under a 2 px cream line with corner brackets, so its sides survive the 640 × 360 window.
func _draw_map_frame(frame: Rect2, ink: Color) -> void:
	map_panel.draw_rect(frame, Color(MAP_MARK_EDGE, 0.7), false, 3.5)
	map_panel.draw_rect(frame, Color(ink, 0.9), false, 2.0)
	var arm := 5.0
	for corner: Vector2 in [frame.position, Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]:
		var out := Vector2(signf(corner.x - frame.get_center().x), signf(corner.y - frame.get_center().y))
		map_panel.draw_line(corner, corner - Vector2(out.x * arm, 0), ink, 3.0)
		map_panel.draw_line(corner, corner - Vector2(0, out.y * arm), ink, 3.0)
	# Half-view tick on the frame's top and bottom, as the Gunny frame marks its centre.
	for edge_y in [frame.position.y, frame.end.y]:
		var mid := Vector2(frame.get_center().x, edge_y)
		map_panel.draw_line(mid + Vector2(0, -3), mid + Vector2(0, 3), ink, 1.5)


## Impact point: a white X on a dark edge, unlike the round seat on turn's ring.
func _draw_impact_mark(at: Vector2) -> void:
	for width_color: Array in [[3.5, MAP_MARK_EDGE], [1.5, MAP_SHOT]]:
		map_panel.draw_line(at + Vector2(-4, -4), at + Vector2(4, 4), width_color[1], width_color[0], true)
		map_panel.draw_line(at + Vector2(-4, 4), at + Vector2(4, -4), width_color[1], width_color[0], true)


## P1 is a circle and P2 a square (the practice target a diamond), each on a dark edge; colour only repeats it.
func _draw_seat_mark(index: int, marker: Vector2) -> void:
	var color: Color = UI.PLAYERS[index]
	if previous_active == index:
		# Pulsing ring around the seat on turn, as Gunny's own marker does; still when motion is reduced.
		var beat := 0.0 if PortraitRig.reduced_motion else 0.5 + 0.5 * sin(Time.get_ticks_msec() / 220.0)
		map_panel.draw_arc(marker, 6.5 + 2.5 * beat, 0, TAU, 24, MAP_MARK_EDGE, 3.0, true)
		map_panel.draw_arc(marker, 6.5 + 2.5 * beat, 0, TAU, 24, Color(color, 1.0 - 0.4 * beat), 1.5, true)
		if map_state.phase == Rules.Phase.AIM and not (practice and index == 1):
			var arrow := PackedVector2Array([marker + Vector2(0, -8), marker + Vector2(4, -13), marker + Vector2(-4, -13)])
			map_panel.draw_polyline(arrow + PackedVector2Array([arrow[0]]), MAP_MARK_EDGE, 2.0, true)
			map_panel.draw_colored_polygon(arrow, color)
	color = color if map_state.health[index] > 0 else UI.EDGE
	if practice and index == 1:
		var diamond := func(radius: float) -> PackedVector2Array:
			return PackedVector2Array([marker + Vector2(0, -radius), marker + Vector2(radius, 0),
				marker + Vector2(0, radius), marker + Vector2(-radius, 0)])
		map_panel.draw_colored_polygon(diamond.call(6.0), MAP_MARK_EDGE)
		map_panel.draw_colored_polygon(diamond.call(4.8), color)
	elif index == 1:
		map_panel.draw_rect(Rect2(marker - Vector2(4.5, 4.5), Vector2(9, 9)), MAP_MARK_EDGE)
		map_panel.draw_rect(Rect2(marker - Vector2(3.5, 3.5), Vector2(7, 7)), color)
	else:
		map_panel.draw_circle(marker, 5.0, MAP_MARK_EDGE, true, -1, true)
		map_panel.draw_circle(marker, 4.0, color, true, -1, true)


## Seat marks on the minimap. Seats closer than MAP_SEAT_GAP are spread sideways, left to right as on the field,
## so the one off turn still shows beside the one on turn.
func _seat_markers() -> Array:
	var markers := [_map_point(map_state.fighter(0).get_center()), _map_point(map_state.fighter(1).get_center())]
	var apart: Vector2 = markers[1] - markers[0]
	if absf(apart.x) < MAP_SEAT_GAP and absf(apart.y) < MAP_SEAT_GAP:
		var side := 1.0 if map_state.fighter(1).get_center().x >= map_state.fighter(0).get_center().x else -1.0
		var push := (MAP_SEAT_GAP - absf(apart.x)) / 2.0 * side
		markers[0] = _clamp_map(markers[0] - Vector2(push, 0))
		markers[1] = _clamp_map(markers[1] + Vector2(push, 0))
	return markers


func _clamp_map(point: Vector2) -> Vector2:
	return point.clamp(MAP_AREA.position + Vector2(2, 2), MAP_AREA.end - Vector2(2, 2))


func _map_tooltip(full_name: String) -> String:
	var lead := "%s  ·  " % full_name if not full_name.is_empty() else ""
	return lead + "1 ô = 1/10 màn. Bấm hoặc kéo để xem chỗ khác trên sân. V: xem đối thủ hoặc quay về."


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
	DockArt.draw_dial(angle_dial, ANGLE_CENTER, dial_angle, dial_facing, dial_min, dial_max, dial_tilt)


func _angle_dial_input(event: InputEvent) -> void:
	if not dial_enabled or help_open():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			angle_dragging = event.position.x < 54.0
			if angle_dragging:
				_set_angle_from_dial(event.position)
		else:
			angle_dragging = false
		angle_dial.accept_event()
	elif event is InputEventMouseMotion and angle_dragging:
		_set_angle_from_dial(event.position)
		angle_dial.accept_event()


func _set_angle_from_dial(local: Vector2) -> void:
	var offset := local - ANGLE_CENTER
	if offset.length_squared() > 1.0:
		var degrees := rad_to_deg(atan2(-offset.y, offset.x * dial_facing)) - dial_tilt
		angle_selected.emit(clampf(roundf(degrees), dial_min, dial_max))


## Top seat cluster: HP from the rules for both seats, and the gold frame on the seat on turn (the winner
## once the match ends).
func _refresh_seat_cluster(state: Rules, highlighted: int, seat_switched: bool) -> void:
	for seat in range(seat_hp_bars.size()):
		var bar := seat_hp_bars[seat]
		bar.max_value = state.max_hp[seat]
		bar.value = state.health[seat]
		_track_trail(bar)
		seat_hp_labels[seat].text = str(state.health[seat])
		var turn := "Đang đi\n" if seat == state.active and state.phase != Rules.Phase.FINISHED else ""
		seat_tokens[seat].tooltip_text = "%sMáu %d / %d" % [turn, state.health[seat], state.max_hp[seat]]
	if seat_highlight != highlighted or seat_switched:
		seat_highlight = highlighted
		for frame in seat_frames:
			frame.queue_redraw()


func _draw_seat_frame(frame: Control, seat: int) -> void:
	if practice or seat != seat_highlight:
		return
	var bounds := Rect2(Vector2.ZERO, frame.size)
	frame.draw_rect(bounds.grow(-1.0), Color("#111824"), false, 2.0)
	frame.draw_rect(bounds.grow(-2.0), SEAT_ACTIVE_EDGE, false, 2.0)


## Global rect of a seat's top HP text, for layout checks.
func seat_hp_rect(seat: int) -> Rect2:
	return seat_hp_labels[seat].get_global_rect()


func _draw_wind_vane() -> void:
	var font := ThemeDB.fallback_font
	var center := Vector2(126, 13)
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
	var value_width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, WIND_VALUE_FONT).x
	wind_vane.draw_string(font, center + Vector2(-value_width * 0.5 - 5 * direction, 7), value,
		HORIZONTAL_ALIGNMENT_LEFT, -1, WIND_VALUE_FONT, GAUGE_INK if direction == 0.0 else Color("#f8e0a8"))
	if vane_has_previous:
		# One strip under the arrow like Gunny's "Hiệp trước": the words on the left, arrow and value right.
		var chip := PREVIOUS_WIND_RECT
		wind_vane.draw_rect(chip, GAUGE_BACK)
		wind_vane.draw_rect(chip, GAUGE_EDGE, false, 1.0)
		wind_vane.draw_string(font, chip.position + Vector2(6, 14), "Hiệp trước", HORIZONTAL_ALIGNMENT_LEFT,
			-1, PREVIOUS_WIND_TITLE_FONT, GAUGE_MUTED)
		var previous_arrow := "← " if vane_previous < 0 else ("→ " if vane_previous > 0 else "")
		wind_vane.draw_string(font, chip.position + Vector2(-6, 16), previous_arrow + _wind_value(vane_previous),
			HORIZONTAL_ALIGNMENT_RIGHT, chip.size.x, PREVIOUS_WIND_VALUE_FONT, GAUGE_INK)


## The same seat's previous wind, in HUD coordinates. Empty while that seat has no earlier turn.
func previous_wind_rect() -> Rect2:
	if not vane_has_previous:
		return Rect2()
	return Rect2(wind_vane.get_global_transform() * PREVIOUS_WIND_RECT.position, PREVIOUS_WIND_RECT.size)


## The drawn digits of the turn clock, in HUD coordinates.
func countdown_digits_rect() -> Rect2:
	var font := countdown.get_theme_font("font")
	var font_size := countdown.get_theme_font_size("font_size")
	var text_size := font.get_string_size(countdown.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var box := countdown.get_global_rect()
	return Rect2(box.get_center() - text_size * 0.5, text_size)


func _wind_value(level: float) -> String:
	return "0" if is_zero_approx(level) else "%.1f" % absf(level)




func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		angle_dragging = false
		ruler_dragging = false


func _power_strip_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and ruler_dragging:
		_set_power_mark(event.position.x)
		power_strip.accept_event()
		return
	if not event is InputEventMouseButton:
		return
	var button := event as InputEventMouseButton
	if button.button_index == MOUSE_BUTTON_RIGHT and button.pressed:
		power_mark = -1.0
		power_strip.queue_redraw()
		power_strip.accept_event()
		return
	if button.button_index != MOUSE_BUTTON_LEFT:
		return
	power_strip.accept_event()
	if button.pressed:
		ruler_dragging = true
		_set_power_mark(button.position.x)
	elif ruler_dragging:
		ruler_dragging = false
		_set_power_mark(button.position.x)


func _set_power_mark(x: float) -> void:
	power_mark = snappedf(clampf(inverse_lerp(POWER_SCALE.position.x, POWER_SCALE.end.x, x), 0.0, 1.0), 0.01)
	power_strip.queue_redraw()


func _draw_power_strip() -> void:
	DockArt.draw_ruler(power_strip, POWER_SCALE, last_power, power_value, power_mark)


## The feedback pill hugs its words and stays centred in the 246 px line under the clock.
func _fit_feedback() -> void:
	var font := feedback_label.get_theme_font("font")
	var points := feedback_label.get_theme_font_size("font_size")
	var width := minf(246.0, font.get_string_size(feedback_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x + 18.0)
	feedback_label.size = Vector2(width, 17)
	feedback_label.position.x = 50.0 + (246.0 - width) * 0.5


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
	return "Lượt %d/%d  ·  P%d  ·  %s" % [state.turn, Rules.MAX_TURNS, state.active + 1, action]


func _wind_text(wind: float) -> String:
	if is_zero_approx(wind):
		return "Gió lặng  ·  0"
	var direction := "→  sang phải" if wind > 0.0 else "←  sang trái"
	return "Gió %s  ·  Mức %s" % [direction, _wind_value(wind)]

## Tall headgear such as the Chieftain headdress would cover the rounded corners if the portrait were
## only cut to the frame's rectangle, so the frame masks its children by its own rounded shape.
## Returns the child the portrait draws on; later children (the seat tag) are masked the same way.
func _portrait_frame(frame: Control) -> Control:
	frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var face := Control.new()
	face.size = frame.size
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(face)
	return face


## The look a seat portrait shows: the same front figure as the waiting room (`Catalog.fitting_look`),
## so NV1 pieces show, without the slots the player hid in the bag.
static func portrait_look(loadout: Dictionary, hidden := PackedStringArray()) -> Dictionary:
	var look := Catalog.fitting_look(loadout)
	for slot: String in hidden:
		look.erase(slot)
	return look


## Draws the seat's chibi v2 front figure cropped to head and collar on the SK1 canvas (SD-11 MB-22 A7).
## `visible_height` is the part of the box to fill; 0 uses the whole box. The canvas band
## PORTRAIT_TOP..PORTRAIT_BOTTOM fills that height, centred. `zoom` below 1 shrinks the figure about
## the band's centre, so the head stays in the middle of the box.
func _draw_portrait(panel: Control, seat: int, visible_height := 0.0, zoom := 1.0) -> void:
	if seat >= portraits.size():
		return
	var height := visible_height if visible_height > 0.0 else panel.size.y
	var canvas_px := height / (PORTRAIT_BOTTOM - PORTRAIT_TOP)
	var centre := (PORTRAIT_TOP + PORTRAIT_BOTTOM) * 0.5
	var feet_y := (centre - PORTRAIT_TOP) * canvas_px + (Nv1.SOLE.y - centre) * canvas_px * zoom
	var look := portraits[seat]
	Nv1.draw(panel, Vector2(panel.size.x * 0.5, feet_y), canvas_px * zoom / Nv1.PIXEL, look, Catalog.avatar_items(look))


## "110 thể lực", or the free use a reward balloon gave.
func _cost_text(state: Rules, item: int) -> String:
	if state.item_cost(item) == 0:
		return "Miễn thể lực 1 lần nhờ bóng thưởng"
	return "Tốn %d thể lực" % Rules.ITEM_COSTS[item]


func _combat_slot(item: int) -> Button:
	var damage := DAMAGE_ITEMS.find(item)
	return damage_buttons[damage] if damage >= 0 else item_buttons[item]


## The active seat's free item keeps its icon lit and its slot framed in gold until fired.
func _refresh_free_slot(state: Rules) -> void:
	var item: int = state.free_item[state.active] if not practice else -1
	free_slot = _combat_slot(item) if item >= 0 else null
	if free_slot != null:
		(free_slot.get_child(0) as ItemIcon).set_dimmed(false)
	balloon_layer.queue_redraw()


## The gold frame marks a free slot the seat can press now; a slot locked by another item keeps
## its reward but shows only the padlock until the lock lifts (SD-02 4.4).
func _free_frame_shown() -> bool:
	return free_slot != null and free_slot.is_visible_in_tree() and not free_slot.disabled


## Play again: drop reward lines still in the air from the last match.
func clear_balloon_rewards() -> void:
	balloon_rewards.clear()
	balloon_layer.queue_redraw()


## A bullet picked the balloon at `canvas_point` (arena canvas coordinates): fly its item to the toolbar.
func play_balloon_reward(canvas_point: Vector2, item: int, _seat: int) -> void:
	var local := get_global_transform_with_canvas().affine_inverse() * canvas_point
	balloon_rewards.append({"from": local, "item": item, "ms": 0.0})
	balloon_layer.queue_redraw()


func _advance_balloon_rewards(delta: float) -> void:
	if balloon_rewards.is_empty():
		return
	for reward in balloon_rewards:
		reward.ms += delta * 1000.0
	balloon_rewards = balloon_rewards.filter(func(reward: Dictionary) -> bool: return reward.ms < BALLOON_LINE_MS)
	balloon_layer.queue_redraw()


func _draw_balloon_layer() -> void:
	var landing := false
	for reward in balloon_rewards:
		landing = landing or reward.ms < BALLOON_POP_MS + BALLOON_FLIGHT_MS
		_draw_balloon_reward(reward)
	if _free_frame_shown() and not landing:
		var frame := Rect2(free_slot.global_position - balloon_layer.global_position, free_slot.size)
		balloon_layer.draw_rect(frame.grow(2.5), Color(BALLOON_GOLD, 0.18), false, 1.5, true)
		balloon_layer.draw_rect(frame.grow(1.25), Color(BALLOON_GOLD, 0.42), false, 1.0, true)
		balloon_layer.draw_rect(frame, BALLOON_GOLD, false, 2.0, true)


## After the burst, the icon arcs from the pickup point into its slot (300 ms) while the reward line holds.
func _draw_balloon_reward(reward: Dictionary) -> void:
	var item: int = reward.item
	var from: Vector2 = reward.from
	var ms: float = reward.ms
	var slot := _combat_slot(item)
	if ms >= BALLOON_POP_MS and slot != null:
		var t := clampf((ms - BALLOON_POP_MS) / BALLOON_FLIGHT_MS, 0.0, 1.0)
		if t < 1.0:
			var target := slot.global_position - balloon_layer.global_position + slot.size / 2.0
			var bend := Vector2(lerpf(from.x, target.x, 0.6), minf(from.y, target.y) - 60.0)
			var at := from.lerp(bend, t).lerp(bend.lerp(target, t), t)
			var side := lerpf(27.0, 19.0, t)
			balloon_layer.draw_texture_rect(ItemIcon.ICONS[item], Rect2(at - Vector2.ONE * side / 2.0, Vector2.ONE * side), false)
	var fade := clampf((BALLOON_LINE_MS - ms) / 300.0, 0.0, 1.0)
	var label := "+ %s" % BALLOON_REWARD_NAMES.get(item, ITEM_TITLES[item])
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var line := Vector2(clampf(from.x - width / 2.0, 8.0, Maps.VIEW_SIZE.x - 60.0 - width), maxf(from.y - 30.0, 120.0))
	balloon_layer.draw_string_outline(font, line, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(BALLOON_INK, fade))
	balloon_layer.draw_string(font, line, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(BALLOON_GOLD, fade))


## Minimap balloon: purple diamond with an indigo edge and a white core, unlike the round seat dots.
func _draw_balloon_mark(at: Vector2) -> void:
	var diamond := func(radius: float) -> PackedVector2Array:
		return PackedVector2Array([at + Vector2(0, -radius), at + Vector2(radius, 0), at + Vector2(0, radius), at + Vector2(-radius, 0)])
	map_panel.draw_colored_polygon(diamond.call(5.0), BALLOON_MARK_EDGE)
	map_panel.draw_colored_polygon(diamond.call(3.8), BALLOON_MARK)
	map_panel.draw_colored_polygon(diamond.call(1.5), BALLOON_MARK_CORE)
