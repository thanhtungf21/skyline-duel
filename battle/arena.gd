extends Node2D

const MatchRules = preload("res://battle/match_rules.gd")
const UI = preload("res://ui/duel_ui.gd")
const HUB := "res://ui/hub.tscn"
const IMPACT_DURATION := 0.35
const FIELD := Rect2(0, 142, MatchRules.WIDTH, MatchRules.FLOOR_Y - 142.0)

enum ChargeSource { NONE, KEYBOARD, BUTTON }

@onready var hud = $HUD

var match_state := MatchRules.new(randi())
var angle := 45.0
var power := 0.0
var charge_source := ChargeSource.NONE
var impact_time := 0.0
var last_shot := "Xem gió, rồi chọn góc và lực."
var trail := PackedVector2Array()


func _ready() -> void:
	hud.angle_adjusted.connect(_adjust_angle)
	hud.charge_started.connect(_start_charge.bind(ChargeSource.BUTTON))
	hud.charge_released.connect(_release_charge.bind(ChargeSource.BUTTON))
	hud.restart_requested.connect(_restart)
	hud.hub_requested.connect(_return_to_hub)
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
		KEY_SPACE:
			if event.is_pressed():
				_start_charge(ChargeSource.KEYBOARD)
			else:
				_release_charge(ChargeSource.KEYBOARD)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if charge_source != ChargeSource.NONE:
			charge_source = ChargeSource.NONE
			power = 0.0


func _physics_process(_delta: float) -> void:
	impact_time = maxf(0.0, impact_time - MatchRules.STEP)
	match match_state.phase:
		MatchRules.Phase.AIM:
			var adjustment := Input.get_axis("ui_down", "ui_up")
			angle = clampf(angle + adjustment * 55.0 * MatchRules.STEP, 15.0, 80.0)
			if charge_source != ChargeSource.NONE:
				power = minf(1.0, power + MatchRules.STEP / 1.4)
		MatchRules.Phase.FLIGHT:
			_advance_shot()
	_refresh_hud()
	queue_redraw()


func _adjust_angle(amount: float) -> void:
	if match_state.phase == MatchRules.Phase.AIM:
		angle = clampf(angle + amount, 15.0, 80.0)
		_refresh_hud()
		queue_redraw()


func _start_charge(source: ChargeSource) -> void:
	if match_state.phase == MatchRules.Phase.AIM and charge_source == ChargeSource.NONE:
		charge_source = source
		power = 0.0
		_refresh_hud()


func _release_charge(source: ChargeSource) -> void:
	if charge_source != source:
		return
	charge_source = ChargeSource.NONE
	match_state.fire(angle, power)
	last_shot = "Đang chờ điểm rơi…"
	trail.clear()
	trail.append(match_state.projectile)
	_refresh_hud()
	queue_redraw()


func _advance_shot() -> void:
	var previous_health := Vector2i(match_state.health[0], match_state.health[1])
	match_state.advance_shot()
	if match_state.phase == MatchRules.Phase.FLIGHT:
		trail.append(match_state.projectile)
		if trail.size() > 15:
			trail.remove_at(0)
		return

	power = 0.0
	if not match_state.has_impact:
		last_shot = "Phát bắn ra ngoài sân."
		return
	impact_time = IMPACT_DURATION
	var damage := previous_health - Vector2i(match_state.health[0], match_state.health[1])
	_report_damage(damage)


func _report_damage(damage: Vector2i) -> void:
	var hits := PackedStringArray()
	for index in range(2):
		if damage[index] > 0:
			hits.append("P%d mất %d HP" % [index + 1, damage[index]])
	last_shot = "Phát nổ ngoài tầm sát thương." if hits.is_empty() else "  ·  ".join(hits)


func _restart() -> void:
	match_state = MatchRules.new(randi())
	angle = 45.0
	power = 0.0
	charge_source = ChargeSource.NONE
	impact_time = 0.0
	last_shot = "Xem gió, rồi chọn góc và lực."
	trail.clear()
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner:
		focus_owner.release_focus()
	_refresh_hud()
	queue_redraw()


func _return_to_hub() -> void:
	get_tree().change_scene_to_file(HUB)


func _refresh_hud() -> void:
	hud.refresh(match_state, angle, power, charge_source != ChargeSource.NONE, last_shot)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#111f2a"))
	draw_rect(FIELD, Color("#18313f"))
	for x in range(54, 936, 36):
		draw_line(Vector2(x, 142), Vector2(x, 428), Color("#203b49"))
	for y in range(168, 428, 36):
		draw_line(Vector2(24, y), Vector2(936, y), Color("#203b49"))
	draw_line(Vector2(0, MatchRules.FLOOR_Y), Vector2(MatchRules.WIDTH, MatchRules.FLOOR_Y), UI.EDGE, 2.0)
	draw_rect(MatchRules.COVER, UI.EDGE)
	for index in range(2):
		var body := match_state.fighter(index)
		var color: Color = UI.PLAYERS[index]
		draw_rect(body, color if match_state.health[index] > 0 else color.darkened(0.72))

	if match_state.phase == MatchRules.Phase.AIM:
		var origin := match_state.muzzle()
		var facing := 1.0 if match_state.active == 0 else -1.0
		var radians := deg_to_rad(angle)
		var direction := Vector2(cos(radians) * facing, -sin(radians))
		var active_color: Color = UI.PLAYERS[match_state.active]
		draw_line(origin, origin + direction * 54.0, active_color, 2.0, true)
		draw_circle(origin + direction * 54.0, 3.0, active_color)
	elif match_state.phase == MatchRules.Phase.FLIGHT:
		_draw_projectile()
	if impact_time > 0.0:
		var progress := 1.0 - impact_time / IMPACT_DURATION
		draw_arc(match_state.impact, maxf(4.0, progress * MatchRules.BLAST_RADIUS), 0.0, TAU, 40, Color(1.0, 0.78, 0.45, 1.0 - progress), 3.0, true)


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
