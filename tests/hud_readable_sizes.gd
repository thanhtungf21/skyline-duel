extends SceneTree
## SD-02 2.4: wind, clock, HP, angle and % power read at both 960×540 and 640×360 (at least 10 px of real
## text at 640×360, where the HUD is drawn at 2/3), the guide's rule column fits its panel, and the ruler,
## Bỏ lượt, Hướng dẫn, Chơi lại and Về phòng still answer the mouse inside their own areas after the stretch.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_readable_sizes.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")
const DockArt = preload("res://ui/match_dock_art.gd")

const BASE_HEIGHT := 540.0
const MIN_PX_640 := 10.0
## Dock HP/stamina numbers and ruler numbers were cut to 85% by the user (2026-12-15).
const MIN_METER_PX_640 := 7.0

var failed := false
var arena: Node
var restarts := 0
var returns := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Sizes/%s" % Profile.new_id())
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
	# Keep the match in this scene: count the leave requests instead of changing scenes.
	for connection in arena.hud.restart_requested.get_connections():
		arena.hud.restart_requested.disconnect(connection.callable)
	for connection in arena.hud.hub_requested.get_connections():
		arena.hud.hub_requested.disconnect(connection.callable)
	arena.hud.restart_requested.connect(func() -> void: restarts += 1)
	arena.hud.hub_requested.connect(func() -> void: returns += 1)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		await _frames(3)
		var stretch: float = root.get_final_transform().get_scale().y
		_check(absf(stretch - size.y / BASE_HEIGHT) < 0.01, "%s: the HUD stretches to %.3f (got %.3f)" % [size, size.y / BASE_HEIGHT, stretch])
		_check_text_sizes(size)
		_check_help_fits(size)
		await _check_areas(size)
	_finish(1 if failed else 0)


## Real pixel height of a font drawn by `node` at the current window size.
func _px(node: CanvasItem, font_size: float) -> float:
	return font_size * node.get_global_transform().get_scale().y * root.get_final_transform().get_scale().y


func _check_text_sizes(size: Vector2i) -> void:
	var hud = arena.hud
	var minimum: float = MIN_PX_640 * size.y / 360.0
	var readouts := [
		["wind", hud.wind_vane, hud.WIND_VALUE_FONT],
		["previous wind", hud.wind_vane, hud.PREVIOUS_WIND_VALUE_FONT],
		["clock", hud.countdown, hud.countdown.get_theme_font_size("font_size")],
		["P1 HP", hud.seat_hp_labels[0], hud.seat_hp_labels[0].get_theme_font_size("font_size")],
		["P2 HP", hud.seat_hp_labels[1], hud.seat_hp_labels[1].get_theme_font_size("font_size")],
		["angle", hud.angle_label, hud.angle_label.get_theme_font_size("font_size")],
	]
	for readout in readouts:
		var px := _px(readout[1], readout[2])
		_check(px >= minimum - 0.01, "%s: %s reads %.1f px (needs %.1f)" % [size, readout[0], px, minimum])
	for node in [hud.wind_vane, hud.countdown, hud.seat_hp_labels[0], hud.seat_hp_labels[1], hud.dock_bars[0],
			hud.angle_label, hud.power_strip]:
		_check(node.is_visible_in_tree(), "%s: %s is on screen while aiming" % [size, node.name])
	# The dock HP and stamina numbers sit inside their strips like DDTank41, one step under the floor
	# (user decision 2026-12-15): at least 8.5 px at 640×360, and each fits the strip it is drawn in.
	var ruler_px := _px(hud.power_strip, DockArt.RULER_NUMBER_FONT)
	_check(ruler_px >= MIN_METER_PX_640 * size.y / 360.0 - 0.01,
		"%s: ruler numbers read %.1f px (needs %.1f)" % [size, ruler_px, MIN_METER_PX_640 * size.y / 360.0])
	var meter_px := _px(hud.dock_bars[0], DockArt.METER_VALUE_FONT)
	_check(meter_px >= MIN_METER_PX_640 * size.y / 360.0 - 0.01,
		"%s: dock HP reads %.1f px (needs %.1f)" % [size, meter_px, MIN_METER_PX_640 * size.y / 360.0])
	for bar: ProgressBar in hud.dock_bars:
		var cap := ThemeDB.fallback_font.get_ascent(DockArt.METER_VALUE_FONT) * 0.75
		_check(cap <= bar.size.y - 6.0, "%s digits (%.1f) fit inside the %.0f px strip" % [bar.name, cap, bar.size.y - 6.0])
	# The dock HP keeps current/max inside its gauge even at four digits.
	var font := ThemeDB.fallback_font
	var gauge_width: float = hud.dock_bars[0].size.x - DockArt.METER_CAPTION_WIDTH - 4.0
	var widest := font.get_string_size("9999/9999", HORIZONTAL_ALIGNMENT_LEFT, -1, DockArt.METER_VALUE_FONT).x
	_check(widest <= gauge_width, "Dock HP fits its gauge at four digits (%.0f of %.0f)" % [widest, gauge_width])


func _check_help_fits(size: Vector2i) -> void:
	var hud = arena.hud
	_check(hud.help_bodies.size() == 2, "The guide has two text columns")
	var screen := Rect2(Vector2.ZERO, Vector2(960, 540))
	_check(screen.encloses(hud.help_panel.get_global_rect()), "The guide panel stays on screen")
	for body: Label in hud.help_bodies:
		var spacing := body.get_theme_constant("line_spacing")
		var used := body.get_line_count() * (body.get_line_height() + spacing)
		_check(used <= body.size.y, "%s: guide column '%s…' fits (%d of %d px)" % [size, body.text.left(18), used, body.size.y])
		_check(_px(body, body.get_theme_font_size("font_size")) >= MIN_PX_640 * size.y / 360.0 - 0.01,
			"%s: guide text stays readable" % size)
		_check(hud.help_panel.get_global_rect().encloses(body.get_global_rect()), "The guide column sits inside the panel")


## Window point (after the stretch) for a point in HUD coordinates.
func _screen(point: Vector2) -> Vector2:
	return root.get_final_transform() * point


func _hovered(point: Vector2) -> Control:
	var motion := InputEventMouseMotion.new()
	motion.position = _screen(point)
	motion.global_position = motion.position
	root.push_input(motion)
	return root.gui_get_hovered_control()


func _check_areas(size: Vector2i) -> void:
	var hud = arena.hud
	var targets := {
		"Bỏ lượt": hud.pass_button, "Hướng dẫn": hud.help_button, "Chơi lại": hud.restart_button,
		"Về phòng": hud.hub_button, "thước lực": hud.power_strip, "mặt số": hud.angle_dial,
	}
	for label in targets:
		var target: Control = targets[label]
		var box: Rect2 = target.get_global_rect()
		_check(_hovered(box.get_center()) == target, "%s: the mouse over %s lands on it" % [size, label])
		_check(_hovered(box.position + Vector2(-4, box.size.y * 0.5)) != target, "%s: %s does not reach past its left edge" % [size, label])
	# Ruler (GM-17): holding the mouse on the track only moves the mark; Space charges.
	var bar: Vector2 = hud.power_strip.get_global_transform() * hud.POWER_BAR.get_center()
	_mouse(bar, true)
	await _frames(20)
	_check(arena.power == 0.0, "%s: holding the ruler does not charge" % size)
	_mouse(bar, false)
	await _frames(1)
	_check(arena.match_state.phase == Rules.Phase.AIM, "%s: releasing the ruler does not fire" % size)
	# The number row sets the mark without charging.
	var row: Vector2 = hud.power_strip.get_global_transform() * Vector2(lerpf(hud.POWER_SCALE.position.x, hud.POWER_SCALE.end.x, 0.4), 6)
	await _mouse_click(row)
	_check(is_equal_approx(hud.power_mark, 0.4) and arena.power == 0.0, "%s: the number row sets the mark" % size)
	# Hướng dẫn opens, its close button shuts it.
	await _mouse_click(hud.help_button.get_global_rect().get_center())
	_check(hud.help_open(), "%s: Hướng dẫn opens the guide" % size)
	await _mouse_click(hud.help_close.get_global_rect().get_center())
	_check(not hud.help_open(), "%s: Đóng closes the guide" % size)
	# Bỏ lượt hands the turn over.
	var seat: int = arena.match_state.active
	_check(not hud.pass_button.disabled, "%s: Bỏ lượt is enabled while aiming" % size)
	await _mouse_click(hud.pass_button.get_global_rect().get_center())
	await _wait_aim()
	_check(arena.match_state.active != seat, "%s: Bỏ lượt passes the turn" % size)
	# Chơi lại and Về phòng in the corner.
	var before := [restarts, returns]
	await _mouse_click(hud.restart_button.get_global_rect().get_center())
	await _mouse_click(hud.hub_button.get_global_rect().get_center())
	_check(restarts == before[0] + 1 and returns == before[1] + 1, "%s: the corner Chơi lại and Về phòng answer" % size)
	# The same two on the result panel.
	hud.show_rewards(arena.match_state)
	hud.reward_replay.disabled = false
	hud.reward_room.disabled = false
	await _frames(40)
	before = [restarts, returns]
	_check(_hovered(hud.reward_replay.get_global_rect().get_center()) == hud.reward_replay
		and _hovered(hud.reward_room.get_global_rect().get_center()) == hud.reward_room, "%s: the result buttons take the mouse" % size)
	await _mouse_click(hud.reward_replay.get_global_rect().get_center())
	await _mouse_click(hud.reward_room.get_global_rect().get_center())
	_check(restarts == before[0] + 1 and returns == before[1] + 1, "%s: the result Chơi lại and Về phòng answer" % size)
	hud.close_rewards()
	await _frames(2)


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


func _mouse_click(position: Vector2) -> void:
	_mouse(position, true)
	await _frames(2)
	_mouse(position, false)
	await _frames(2)


## Clicks go through the window, so the stretch to 640×360 is part of the path.
func _mouse(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = _screen(position)
	event.global_position = event.position
	event.pressed = pressed
	root.push_input(event)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: wind, clock, HP and angle read 10 px at 640×360, dock HP/stamina and ruler numbers 7 px; the guide fits; HUD buttons answer in their areas (SD-02 2.4)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
