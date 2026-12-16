extends SceneTree
## SD-12 GM-17: the bottom ruler reads like DDTank41 `EnergyView`. Space alone charges, in whole percents;
## the previous shot stays on the ruler for the next turn; a click or drag anywhere on the ruler moves the
## player's mark without charging and a right click clears it. Also drives the angle dial, the guide opened
## mid-charge, Esc, and the +2 volley note (GM-14).
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_ruler_readout.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")

var failed := false
var arena: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Ruler/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	if arena.match_state == null or arena.hud == null:
		_check(false, "The arena opens with a HUD")
		_finish(1)
		return
	arena.match_state.wind = 0.0
	await _check_idle()
	await _check_dial()
	await _check_slope_readout()
	await _check_space_charge()
	await _check_mark()
	await _check_guide_cancels()
	_check_volley_note()
	_finish(1 if failed else 0)


func _check_idle() -> void:
	var hud = arena.hud
	_check(hud.power_value == 0.0 and hud.last_power < 0.0 and hud.power_mark < 0.0, "A new match starts with an empty ruler")
	_check("Space" in hud.power_strip.tooltip_text, "The ruler tooltip says Space charges")
	_check(hud.angle_label.visible and hud.angle_label.text == "%d°" % roundi(arena.angle),
		"The dial reads the current angle (got '%s')" % hud.angle_label.text)


func _check_dial() -> void:
	var hud = arena.hud
	var dial: Transform2D = hud.angle_dial.get_global_transform()
	var point: Vector2 = dial * (hud.ANGLE_CENTER + Vector2.from_angle(-deg_to_rad(60.0)) * Vector2(arena.match_state.facing[arena.match_state.active], 1) * 15.0)
	await _mouse_click(point)
	await _frames(2)
	_check(absf(arena.angle - 60.0) <= 1.0 and hud.angle_label.text == "%d°" % roundi(arena.angle),
		"Dragging the dial sets the angle and the dial reads it (angle %s, label '%s')" % [arena.angle, hud.angle_label.text])


## Playtest 2026-12-15: on a slope the dial read the gun angle, not the shot. Like DDTank41 `ArrowView`
## (`gunAngle − playerAngle × direction`), the dial and the field gauge read the shot elevation, before,
## during and after a crawl, both facings; a drag on the dial picks a shot elevation.
func _check_slope_readout() -> void:
	var hud = arena.hud
	var state = arena.match_state
	var seat: int = state.active
	var start: Vector2 = state.feet[seat]
	var start_facing: float = state.facing[seat]
	for side in 2:
		var x: float = 362.0 if side == 0 else Rules.WIDTH - 362.0
		state.feet[seat] = Vector2(x, state._ground_below(x, -INF))
		for facing in [1.0, -1.0]:
			state.facing[seat] = facing
			await _frames(2)
			var shot: float = state.shot_angle(seat, arena.angle, facing)
			_check(absf(shot - arena.angle) > 20.0, "Stairs at x=%d tilt the shot off the gun angle (gun %s, shot %s)" % [x, arena.angle, shot])
			_check(hud.angle_label.text == "%d°" % roundi(shot),
				"Stairs x=%d facing %d: the dial reads the shot %d° (got '%s', gun %s)" % [x, facing, roundi(shot), hud.angle_label.text, arena.angle])
	# Crawl down the stairs: every frame the readout follows the shot.
	state.feet[seat] = Vector2(362.0, state._ground_below(362.0, -INF))
	state.facing[seat] = 1.0
	await _frames(2)
	var seen := {}
	var mismatch := ""
	_key(KEY_D, true)
	for frame in 40:
		await _frames(1)
		var shot: float = state.shot_angle(seat, arena.angle, state.facing[seat])
		seen[roundi(shot)] = true
		if hud.angle_label.text != "%d°" % roundi(shot):
			mismatch = "frame %d: '%s' vs %d°" % [frame, hud.angle_label.text, roundi(shot)]
	_key(KEY_D, false)
	await _frames(20)
	var after: float = state.shot_angle(seat, arena.angle, state.facing[seat])
	_check(mismatch.is_empty(), "While crawling the dial follows the shot (%s)" % mismatch)
	_check(hud.angle_label.text == "%d°" % roundi(after), "After the crawl the dial reads the shot (%s, '%s')" % [after, hud.angle_label.text])
	# A drag on the dial picks the shot elevation under the needle, not the gun angle; the target sits mid
	# weapon range so the gun limits do not clamp it.
	state.feet[seat] = Vector2(362.0, state._ground_below(362.0, -INF))
	await _frames(2)
	var target := roundf((state.min_angle() + state.max_angle()) / 2.0 + hud.dial_tilt)
	var dial: Transform2D = hud.angle_dial.get_global_transform()
	var point: Vector2 = dial * (hud.ANGLE_CENTER + Vector2.from_angle(-deg_to_rad(target)) * Vector2(state.facing[seat], 1) * 15.0)
	await _mouse_click(point)
	await _frames(2)
	var dragged: float = state.shot_angle(seat, arena.angle, state.facing[seat])
	_check(absf(dragged - target) <= 1.0 and hud.angle_label.text == "%d°" % roundi(dragged),
		"A dial drag on the stairs picks the shot elevation (target %s, shot %s, gun %s, label '%s')" % [target, dragged, arena.angle, hud.angle_label.text])
	state.feet[seat] = start
	state.facing[seat] = start_facing
	arena.angle = 45.0
	await _frames(2)


func _check_space_charge() -> void:
	var hud = arena.hud
	_key(KEY_SPACE, true)
	await _frames(20)
	_check(arena.power > 0.0 and is_equal_approx(hud.power_value, arena.power), "Holding Space charges and the ruler reads it")
	_check(is_equal_approx(arena.power * 100.0, roundf(arena.power * 100.0)), "The charge is a whole percent (%s)" % arena.power)
	_key(KEY_SPACE, false)
	await _frames(1)
	var fired: float = hud.last_power
	_check(fired > 0.0 and arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing Space fires (power %s)" % fired)
	await _wait_aim()
	_check(is_equal_approx(hud.last_power, fired) and hud.power_value == 0.0,
		"The next turn keeps the previous shot on the ruler with an empty charge")


func _check_mark() -> void:
	var hud = arena.hud
	var strip: Transform2D = hud.power_strip.get_global_transform()
	var scale_rect: Rect2 = hud.POWER_SCALE
	for row in [6.0, hud.POWER_BAR.get_center().y]:
		await _mouse_click(strip * Vector2(lerpf(scale_rect.position.x, scale_rect.end.x, 0.3), row))
		_check(is_equal_approx(hud.power_mark, 0.3) and arena.power == 0.0 and arena.match_state.phase == Rules.Phase.AIM,
			"A click at y %s sets the mark at 30%% without charging (mark %s)" % [row, hud.power_mark])
		hud.power_mark = -1.0
	await _mouse_click(strip * Vector2(lerpf(scale_rect.position.x, scale_rect.end.x, 0.3), 6))
	_check(not is_equal_approx(hud.power_mark, hud.last_power), "The custom mark and the previous shot sit apart")
	_check("Phát trước %d" % roundi(hud.last_power * 100.0) in hud.power_strip.tooltip_text
		and "Mốc 30" in hud.power_strip.tooltip_text, "The ruler tooltip names both marks")
	await _mouse_click(strip * hud.POWER_BAR.get_center(), MOUSE_BUTTON_RIGHT)
	_check(hud.power_mark < 0.0, "A right click clears the mark")
	await _mouse_click(strip * Vector2(lerpf(scale_rect.position.x, scale_rect.end.x, 0.3), 6))
	_key(KEY_SPACE, true)
	await _frames(10)
	_key(KEY_SPACE, false)
	await _wait_aim()
	_check(is_equal_approx(hud.power_mark, 0.3), "The custom mark survives the turn change")


func _check_guide_cancels() -> void:
	var hud = arena.hud
	_key(KEY_SPACE, true)
	await _frames(10)
	_check(arena.power > 0.0, "Charging before opening the guide")
	_key(KEY_H, true)
	_key(KEY_H, false)
	await process_frame
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(hud.help_open() and arena.power == 0.0 and arena.match_state.phase == Rules.Phase.AIM,
		"Opening the guide mid-charge cancels the charge without firing")
	_check(hud.power_value == 0.0, "The charge clears from the ruler")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await process_frame
	_check(not hud.help_open() and arena.is_inside_tree() and not arena.is_queued_for_deletion(), "Esc closes the guide before leaving the match")


## GM-14: while a +2 volley waits for its next round the feedback line tells how to re-aim it.
func _check_volley_note() -> void:
	arena.set_physics_process(false)
	var state: Rules = arena.match_state
	arena._use_item(Rules.Item.PLUS_TWO)
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.55
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	_check(state.next_round_pending(), "A +2 volley leaves rounds waiting")
	_check("↑/↓" in arena.last_shot, "The note says how to re-aim the next round (got '%s')" % arena.last_shot)


func _wait_aim() -> void:
	await _frames(2)
	for frame in 600:
		if arena.match_state != null and arena.match_state.phase == Rules.Phase.AIM \
				and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _mouse_click(position: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	_mouse(position, true, button)
	await _frames(2)
	_mouse(position, false, button)
	await _frames(2)


func _mouse(position: Vector2, pressed: bool, button := MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.position = position
	event.global_position = position
	event.pressed = pressed
	root.push_input(event, true)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: the ruler charges by Space in whole percents, keeps the previous shot and moves the mark by click (SD-12 GM-17)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
