extends SceneTree
## SD-02 2.3: the bottom ruler reads the angle and the exact % while charging, keeps the previous shot and the
## player's own mark apart, and holds the hold/release hint inside the track. Drives Space, the mouse on the
## strip, the number row, the angle dial, the guide opened mid-charge, Esc, and a +2 volley (GM-14).
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_ruler_readout.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")
const DockArt = preload("res://ui/match_dock_art.gd")

const HOLD_HINT := "Giữ Space hoặc giữ thanh để tích lực"
const RELEASE_HINT := "Thả để bắn"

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
	await _check_space_charge()
	await _check_number_row()
	await _check_mouse_charge()
	await _check_guide_cancels()
	_check_volley_hint()
	_finish(1 if failed else 0)


func _check_idle() -> void:
	var hud = arena.hud
	_check(hud.ruler_hint == HOLD_HINT, "Aiming shows the hold hint in the ruler (got '%s')" % hud.ruler_hint)
	_check(not hud.power_chip_rect().has_area(), "No % chip while nothing is charged")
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


func _check_space_charge() -> void:
	var hud = arena.hud
	_key(KEY_SPACE, true)
	await _frames(20)
	_check(arena.power > 0.0 and hud.ruler_hint == RELEASE_HINT, "Holding Space charges and the hint turns to release")
	_check_chip("Space")
	_key(KEY_SPACE, false)
	await _frames(1)
	var fired: float = hud.last_power
	_check(fired > 0.0 and arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing Space fires (power %s)" % fired)
	await _wait_aim()
	_check(is_equal_approx(hud.last_power, fired) and hud.ruler_hint == HOLD_HINT,
		"The next turn keeps the previous shot on the ruler and shows the hold hint again")


func _check_number_row() -> void:
	var hud = arena.hud
	var strip: Transform2D = hud.power_strip.get_global_transform()
	var scale_rect: Rect2 = hud.POWER_SCALE
	await _mouse_click(strip * Vector2(lerpf(scale_rect.position.x, scale_rect.end.x, 0.3), 6))
	_check(is_equal_approx(hud.power_mark, 0.3) and arena.power == 0.0 and arena.match_state.phase == Rules.Phase.AIM,
		"The number row sets the mark at 30%% without charging (mark %s)" % hud.power_mark)
	_check(not is_equal_approx(hud.power_mark, hud.last_power), "The custom mark and the previous shot sit apart")
	_check("Phát trước %d%%" % roundi(hud.last_power * 100.0) in hud.power_strip.tooltip_text
		and "Mốc 30%" in hud.power_strip.tooltip_text, "The ruler tooltip names both marks")


func _check_mouse_charge() -> void:
	var hud = arena.hud
	var center: Vector2 = hud.power_strip.get_global_transform() * hud.POWER_BAR.get_center()
	_mouse(center, true)
	await _frames(30)
	_check(arena.power > 0.0 and hud.ruler_hint == RELEASE_HINT, "Holding the track with the mouse charges")
	_check_chip("Mouse")
	_mouse(center, false)
	await _frames(1)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing the mouse fires")
	_check(not hud.power_chip_rect().has_area() or arena.power > 0.0, "The chip follows the fired power only")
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
	_check(not hud.power_chip_rect().has_area() and hud.ruler_hint == HOLD_HINT, "The chip clears and the hold hint returns")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await process_frame
	_check(not hud.help_open() and arena.is_inside_tree() and not arena.is_queued_for_deletion(), "Esc closes the guide before leaving the match")


## GM-14: while a +2 volley waits for its next round the ruler tells how to re-aim it.
func _check_volley_hint() -> void:
	arena.set_physics_process(false)
	var state: Rules = arena.match_state
	arena._toggle_item(Rules.Item.PLUS_TWO)
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.55
	arena._release_charge(arena.ChargeSource.BUTTON)
	_check(state.next_round_pending(), "A +2 volley leaves rounds waiting")
	_check("↑ ↓" in arena.hud.ruler_hint and "mặt số" in arena.hud.ruler_hint,
		"The ruler says how to re-aim the next round (got '%s')" % arena.hud.ruler_hint)


func _check_chip(source: String) -> void:
	var hud = arena.hud
	var chip: Rect2 = hud.power_chip_rect()
	var strip: Rect2 = hud.power_strip.get_global_rect()
	var screen := Rect2(Vector2.ZERO, Vector2(960, 540))
	_check(chip.has_area() and screen.encloses(chip), "%s: the %% chip is on screen (%s)" % [source, chip])
	var head: float = (hud.power_strip.get_global_transform() * Vector2(lerpf(hud.POWER_SCALE.position.x,
		hud.POWER_SCALE.end.x, hud.power_value), 0)).x
	_check(chip.position.x - 1.0 <= head and head <= chip.end.x + 1.0, "%s: the chip rides the charge head" % source)
	_check(chip.end.y <= (hud.power_strip.get_global_transform() * hud.POWER_SCALE.position).y + 1.0
		and chip.position.y >= strip.position.y - 8.0, "%s: the chip sits on the number row above the track" % source)
	_check(is_equal_approx(hud.power_value, snappedf(arena.power, arena.POWER_STEP)),
		"%s: the chip reads the charging power" % source)
	_check(chip.size.y >= DockArt.RULER_CHIP_FONT * 0.85, "%s: the chip is tall enough for its %d px text" % [source, DockArt.RULER_CHIP_FONT])


func _wait_aim() -> void:
	await _frames(2)
	for frame in 600:
		if arena.match_state != null and arena.match_state.phase == Rules.Phase.AIM \
				and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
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
		print("PASS: the ruler reads angle and % while charging, the two marks stay apart, the hint sits in the track (SD-02 2.3)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
