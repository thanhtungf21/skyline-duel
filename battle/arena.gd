extends Node2D

const Maps = preload("res://battle/duel_map.gd")
const MatchRules = preload("res://battle/match_rules.gd")
const Chibi = preload("res://battle/chibi_art.gd")
const UI = preload("res://ui/duel_ui.gd")
const HUB := "res://ui/hub.tscn"
const IMPACT_DURATION := 0.35
const FIELD := Rect2(0, 110, MatchRules.WIDTH, Maps.ROOFTOP_Y - 110.0)

enum ChargeSource { NONE, KEYBOARD, BUTTON }

@export var map_id := Maps.Id.ROOFTOP
@export var practice := false

@onready var hud = $HUD

@onready var match_state := MatchRules.new(randi(), map_id, practice)
var angle := 45.0
var power := 0.0
var charge_source := ChargeSource.NONE
var pointer_movement := 0
var impact_time := 0.0
var last_shot := "Xem gió trước khi bắn."
var pose_time := 0.0
var recoil_time := 0.0
var trail := PackedVector2Array()
## Practice: full path of the shot in flight, and of the previous resolved shot.
var shot_path := PackedVector2Array()
var ghost_path := PackedVector2Array()
var ghost_label := ""
var shot_label := ""


func _ready() -> void:
	$Rooftop.visible = map_id == Maps.Id.ROOFTOP
	$Skyport.visible = map_id == Maps.Id.SKYPORT
	hud.angle_adjusted.connect(_adjust_angle)
	hud.angle_selected.connect(_set_angle)
	hud.skill_requested.connect(_use_skill)
	hud.charge_started.connect(_start_charge.bind(ChargeSource.BUTTON))
	hud.charge_released.connect(_release_charge.bind(ChargeSource.BUTTON))
	hud.restart_requested.connect(_restart)
	hud.hub_requested.connect(_return_to_hub)
	hud.skills_toggled.connect(_toggle_skills)
	hud.wind_requested.connect(_reroll_wind)
	hud.rage_requested.connect(_toggle_rage)
	hud.movement_started.connect(func(direction: int) -> void: pointer_movement = direction)
	hud.movement_stopped.connect(_stop_pointer_movement)
	hud.configure(practice)
	if practice:
		last_shot = "Gió giữ nguyên giữa các phát. Bắn thử rồi chỉnh."
	_refresh_hud()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	match event.keycode:
		KEY_ESCAPE:
			if event.is_pressed():
				_return_to_hub()
		KEY_R:
			if event.is_pressed():
				_restart()
		KEY_1, KEY_2:
			if event.is_pressed():
				_use_skill(event.keycode - KEY_1)
		KEY_W:
			if event.is_pressed():
				_reroll_wind()
		KEY_Q:
			if event.is_pressed():
				_toggle_rage()
		KEY_SPACE:
			if event.is_pressed():
				_start_charge(ChargeSource.KEYBOARD)
			else:
				_release_charge(ChargeSource.KEYBOARD)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		pointer_movement = 0
		if charge_source != ChargeSource.NONE:
			charge_source = ChargeSource.NONE
			power = 0.0


func _physics_process(_delta: float) -> void:
	pose_time += MatchRules.STEP
	recoil_time = maxf(0.0, recoil_time - MatchRules.STEP)
	impact_time = maxf(0.0, impact_time - MatchRules.STEP)
	match match_state.phase:
		MatchRules.Phase.AIM:
			var adjustment := Input.get_axis("ui_down", "ui_up")
			angle = clampf(angle + adjustment * 55.0 * MatchRules.STEP, MatchRules.MIN_ANGLE, MatchRules.MAX_ANGLE)
			if charge_source != ChargeSource.NONE:
				power = minf(1.0, power + MatchRules.STEP / 1.4)
			else:
				var keyboard_movement := int(Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_LEFT))
				match_state.move_active(pointer_movement if pointer_movement != 0 else keyboard_movement)
		MatchRules.Phase.FLIGHT:
			_advance_shot()
	_refresh_hud()
	queue_redraw()


func _adjust_angle(amount: float) -> void:
	_set_angle(angle + amount)


func _set_angle(value: float) -> void:
	if match_state.phase == MatchRules.Phase.AIM:
		angle = clampf(value, MatchRules.MIN_ANGLE, MatchRules.MAX_ANGLE)
		_refresh_hud()
		queue_redraw()


func _use_skill(skill: int) -> void:
	if match_state.use_skill(skill):
		last_shot = "Phát kế tiếp tăng 30% sát thương." if skill == MatchRules.Skill.BOOST else "Đã bật khiên giảm 50% sát thương."
		_refresh_hud()
		queue_redraw()


func _toggle_rage() -> void:
	if match_state.toggle_rage():
		last_shot = "Phát kế tiếp tăng 20% sát thương." if match_state.rage_armed else "Đã hủy Nộ."
		_refresh_hud()


func _stop_pointer_movement(direction: int) -> void:
	if direction == pointer_movement:
		pointer_movement = 0


func _start_charge(source: ChargeSource) -> void:
	if match_state.phase == MatchRules.Phase.AIM and charge_source == ChargeSource.NONE:
		pointer_movement = 0
		charge_source = source
		power = 0.0
		_refresh_hud()


func _release_charge(source: ChargeSource) -> void:
	if charge_source != source:
		return
	charge_source = ChargeSource.NONE
	match_state.fire(angle, power)
	hud.last_power = power
	recoil_time = 0.18
	last_shot = "Đang chờ điểm rơi…"
	trail.clear()
	trail.append(match_state.projectile)
	shot_path.clear()
	shot_path.append(match_state.projectile)
	shot_label = "%d° · %d%%" % [roundi(angle), roundi(power * 100.0)]
	_refresh_hud()
	queue_redraw()


func _advance_shot() -> void:
	var previous_health := Vector2i(match_state.health[0], match_state.health[1])
	match_state.advance_shot()
	if match_state.phase == MatchRules.Phase.FLIGHT:
		trail.append(match_state.projectile)
		shot_path.append(match_state.projectile)
		if trail.size() > 15:
			trail.remove_at(0)
		return

	power = 0.0
	if match_state.has_impact:
		shot_path.append(match_state.impact)
	if practice:
		ghost_path = shot_path.duplicate()
		ghost_label = shot_label
	if not match_state.has_impact:
		last_shot = "Phát trước: %s  ·  Ra ngoài sân" % shot_label if practice else "Phát bắn ra ngoài sân."
		return
	impact_time = IMPACT_DURATION
	var damage := previous_health - Vector2i(match_state.health[0], match_state.health[1])
	_report_damage(damage)


func _report_damage(damage: Vector2i) -> void:
	if practice:
		var result := "Bia mất %d HP" % damage[1] if damage[1] > 0 else _miss_reason()
		if match_state.health[1] == 0 and match_state.shots_to_break == match_state.shots:
			result = "Phá bia sau %d phát!" % match_state.shots
		last_shot = "Phát trước: %s  ·  %s" % [shot_label, result]
		return
	var hits := PackedStringArray()
	for index in range(2):
		if damage[index] > 0:
			hits.append("P%d mất %d HP" % [index + 1, damage[index]])
	last_shot = _miss_reason() if hits.is_empty() else "  ·  ".join(hits)


func _miss_reason() -> String:
	var point := match_state.impact
	if map_id == Maps.Id.SKYPORT:
		if Maps.SKYPORT_TOWER.grow(0.1).has_point(point):
			return "Chạm tháp"
		if Maps.SKYPORT_LEFT_LOADING.grow(0.1).has_point(point) or Maps.SKYPORT_RIGHT_LOADING.grow(0.1).has_point(point):
			return "Chạm bục hàng"
		if absf(point.y - Maps.SKYPORT_Y) < 0.1:
			return "Chạm sàn"
		if Maps.SKYPORT_LEFT.grow(0.1).has_point(point) or Maps.SKYPORT_RIGHT.grow(0.1).has_point(point):
			return "Chạm bệ"
	else:
		if Maps.ROOFTOP_COVER.grow(0.1).has_point(point):
			return "Chạm cụm thông gió"
		if absf(point.y - Maps.ROOFTOP_Y) < 0.1:
			return "Chạm mặt mái"
	return "Trượt bia" if practice else "Ngoài tầm sát thương"


func _toggle_skills() -> void:
	if not practice or match_state.phase != MatchRules.Phase.AIM:
		return
	match_state.set_skills_enabled(not match_state.skills_enabled)
	last_shot = "Đã bật kỹ năng Tăng sát thương." if match_state.skills_enabled else "Đã tắt kỹ năng."
	_refresh_hud()


func _reroll_wind() -> void:
	if not practice or match_state.phase != MatchRules.Phase.AIM:
		return
	match_state.reroll_wind()
	last_shot = "Đã đổi gió. Chỉnh lại góc và lực."
	_refresh_hud()


func _restart() -> void:
	pointer_movement = 0
	if practice:
		match_state.reset_target()
		ghost_path.clear()
		ghost_label = ""
		shot_path.clear()
		trail.clear()
		power = 0.0
		charge_source = ChargeSource.NONE
		impact_time = 0.0
		hud.last_power = -1.0
		last_shot = "Đã đặt lại bia và đổi gió."
		_refresh_hud()
		queue_redraw()
		return
	match_state = MatchRules.new(randi(), map_id)
	angle = 45.0
	power = 0.0
	charge_source = ChargeSource.NONE
	impact_time = 0.0
	last_shot = "Xem gió trước khi bắn."
	hud.last_power = -1.0
	recoil_time = 0.0
	trail.clear()
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner:
		focus_owner.release_focus()
	_refresh_hud()
	queue_redraw()


func _return_to_hub() -> void:
	var room: Control = load(HUB).instantiate()
	room.mode = 1 if practice else 0
	room.selected_map = map_id
	get_tree().change_scene_to_node(room)


func _refresh_hud() -> void:
	hud.refresh(match_state, angle, power, charge_source != ChargeSource.NONE, last_shot)


func _draw() -> void:
	if practice:
		_draw_ghost()
	for index in range(2):
		if practice and index == 1:
			_draw_target(match_state.fighter(1))
			continue
		var body := match_state.fighter(index)
		var feet := Vector2(body.get_center().x, body.end.y)
		var color: Color = UI.PLAYERS[index]
		var alive := match_state.health[index] > 0
		var current := match_state.active == index
		var facing := 1.0 if index == 0 else -1.0
		var bob := sin(pose_time * 4.0 + index) if alive else 0.0
		if match_state.guarding[index] and alive:
			draw_circle(feet + Vector2(0, -25), 35, Color(color, 0.16), true, -1, true)
			draw_arc(feet + Vector2(0, -25), 35, 0, TAU, 48, color, 2, true)
		Chibi.draw_fighter(self, feet, facing, color, angle if current else 27.0,
			Vector2(bob, recoil_time * 24.0 if current else 0.0), alive)
		var badge := feet + Vector2(0, -73)
		draw_circle(badge, 13, Color("#17263c"), true, -1, true)
		if current and match_state.phase != MatchRules.Phase.FINISHED:
			draw_arc(badge, 13, 0, TAU, 24, color, 1.5, true)
		draw_string(ThemeDB.fallback_font, badge + Vector2(-8, 4), "P%d" % (index + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)

	if match_state.phase == MatchRules.Phase.AIM:
		var origin := match_state.muzzle()
		var facing := 1.0 if match_state.active == 0 else -1.0
		var radians := deg_to_rad(angle)
		var direction := Vector2(cos(radians) * facing, -sin(radians))
		var active_color: Color = UI.PLAYERS[match_state.active]
		draw_dashed_line(origin + direction * 5.0, origin + direction * 54.0, active_color, 2.0, 5.0, true, true)
		draw_circle(origin + direction * 54.0, 3.0, active_color)
	elif match_state.phase == MatchRules.Phase.FLIGHT:
		_draw_projectile()
	if impact_time > 0.0:
		var progress := 1.0 - impact_time / IMPACT_DURATION
		draw_arc(match_state.impact, maxf(4.0, progress * MatchRules.BLAST_RADIUS), 0.0, TAU, 40, Color(1.0, 0.78, 0.45, 1.0 - progress), 3.0, true)


func _draw_ghost() -> void:
	if ghost_path.size() < 2:
		return
	var color := Color("#fff4da", 0.6)
	for index in range(0, ghost_path.size() - 1, 4):
		var a := ghost_path[index]
		var b := ghost_path[mini(index + 2, ghost_path.size() - 1)]
		if FIELD.has_point(a) and FIELD.has_point(b):
			draw_line(a, b, color, 2.0, true)
	var end := ghost_path[ghost_path.size() - 1]
	if not FIELD.has_point(end):
		return
	var mark := Color("#fff4da", 0.9)
	draw_line(end + Vector2(-6, -6), end + Vector2(6, 6), mark, 2.0, true)
	draw_line(end + Vector2(-6, 6), end + Vector2(6, -6), mark, 2.0, true)
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(ghost_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 16
	var box := Rect2(end + Vector2(-width / 2.0, -38), Vector2(width, 22))
	box.position.x = clampf(box.position.x, 4.0, MatchRules.WIDTH - width - 4.0)
	draw_style_box(UI.panel_style(Color("#15243a", 0.88), Color("#fff4da", 0.45), 7), box)
	draw_string(font, box.position + Vector2(8, 16), ghost_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fff4da"))


func _draw_target(body: Rect2) -> void:
	var feet := Vector2(body.get_center().x, body.end.y)
	var center := feet + Vector2(0, -42)
	draw_line(feet + Vector2(0, -24), feet, Color("#203d50"), 4.0)
	draw_rect(Rect2(feet + Vector2(-12, -5), Vector2(24, 5)), Color("#416975"))
	draw_circle(center, 21, Color("#203d50"), true, -1, true)
	var rings := [[19.0, Color("#fff4da")], [15.0, Color("#e2685a")], [11.0, Color("#fff4da")],
		[7.0, Color("#e2685a")], [3.0, Color("#fff4da")]]
	for ring: Array in rings:
		draw_circle(center, ring[0], ring[1], true, -1, true)
	if match_state.health[1] < MatchRules.MAX_HP:
		draw_polyline(PackedVector2Array([center + Vector2(4, -14), center + Vector2(9, -6),
			center + Vector2(6, 1)]), Color("#17263c"), 1.5, true)
	if match_state.health[1] == 0:
		draw_line(center + Vector2(-14, -14), center + Vector2(14, 14), Color("#17263c"), 3.0, true)
		draw_line(center + Vector2(-14, 14), center + Vector2(14, -14), Color("#17263c"), 3.0, true)


func _draw_projectile() -> void:
	var color := Color("#ffedba")
	for index in range(1, trail.size()):
		if FIELD.has_point(trail[index - 1]) and FIELD.has_point(trail[index]):
			draw_line(trail[index - 1], trail[index], Color("#b59969"), 2.0, true)

	var point := match_state.projectile
	if FIELD.has_point(point):
		draw_circle(point, 5.0, color)
		return

	var marker := point.clamp(FIELD.position + Vector2(16, 18), FIELD.end - Vector2(16, 18))
	draw_circle(marker, 11.0, Color("#172938"))
	draw_string(ThemeDB.fallback_font, marker + Vector2(-6, 5), "↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
