extends SceneTree
## SD-02 2.1: the top HUD reads the wind right, left, calm and fractional, shows the same seat's
## previous wind only once that seat has had a turn, and keeps that box at least 6 px from the clock
## digits at 960×540 (4 px at 640×360). The clock reads 20, 19 and 5 s, turns urgent at 5, pauses
## while charging, hides in flight and passes the turn on timeout.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_wind_clock.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")

const MIN_GAP := 6.0

var failed := false
var arena: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Wind/%s" % Profile.new_id())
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
	await _check_wind_words()
	await _check_first_turn()
	await _check_clock()
	await _check_previous_wind()
	await _check_charge_and_flight()
	await _check_timeout()
	_finish(1 if failed else 0)


func _check_wind_words() -> void:
	var state: Rules = arena.match_state
	var hud: Hud = arena.hud
	for case in [[2.1, "→  sang phải", "2.1"], [-1.3, "←  sang trái", "1.3"], [0.0, "", "0"], [0.4, "→  sang phải", "0.4"]]:
		state.wind = case[0]
		await _frames(2)
		_check(is_equal_approx(hud.vane_wind, case[0]), "The arrow draws wind %.1f" % case[0])
		_check(hud._wind_value(case[0]) == case[2], "Wind %.1f reads %s, got %s" % [case[0], case[2], hud._wind_value(case[0])])
		if case[1] != "":
			_check(case[1] in hud.wind_label.text, "Wind %.1f is described %s (%s)" % [case[0], case[1], hud.wind_label.text])
		else:
			_check("sang" not in hud.wind_label.text, "Calm wind names no direction (%s)" % hud.wind_label.text)


func _check_first_turn() -> void:
	var hud: Hud = arena.hud
	_check(not hud.vane_has_previous and hud.previous_wind_rect() == Rect2(),
		"Turn 1 hides the previous wind box")
	_check("Hiệp trước" not in hud.wind_vane.tooltip_text, "Turn 1 tooltip has no previous wind")


func _check_clock() -> void:
	var state: Rules = arena.match_state
	var hud: Hud = arena.hud
	state.aim_ticks = Rules.AIM_TICKS
	await _frames(1)
	_check(hud.countdown.visible, "The clock shows while aiming")
	_check(hud.countdown.text in ["20", "19"], "A fresh turn reads 20 s, got %s" % hud.countdown.text)
	state.aim_ticks = 19 * 60
	await _frames(1)
	_check(hud.countdown.text == "19", "19 s reads 19, got %s" % hud.countdown.text)
	_check(hud.countdown.get_theme_color("font_color") == Hud.COUNTDOWN_CALM, "19 s is calm gold")
	state.aim_ticks = 5 * 60
	await _frames(1)
	_check(hud.countdown.text == "5", "5 s reads 5, got %s" % hud.countdown.text)
	_check(hud.countdown.get_theme_color("font_color") == Hud.COUNTDOWN_ALARM
		and hud.countdown.get_theme_color("font_outline_color") != Color("#111824"),
		"5 s turns urgent: red digits and a gold outline, not colour alone")
	state.aim_ticks = 12 * 60


func _check_previous_wind() -> void:
	var state: Rules = arena.match_state
	var hud: Hud = arena.hud
	var opener := state.active
	state.wind = -0.7
	state.pass_turn()
	await _wait_aim()
	_check(state.active != opener and not hud.vane_has_previous,
		"The other seat's first turn hides the opener's wind")
	state.wind = 0.1
	state.pass_turn()
	await _wait_aim()
	_check(state.active == opener, "The opener gets turn 3")
	_check(hud.vane_has_previous and is_equal_approx(hud.vane_previous, -0.7),
		"Turn 3 shows the opener's own turn-1 wind (-0.7), got %.1f" % hud.vane_previous)
	_check("Hiệp trước của P%d" % (opener + 1) in hud.wind_vane.tooltip_text, "The tooltip names the seat")
	for seconds in [20, 19, 5]:
		for wind in [2.4, -2.4, 0.0]:
			state.wind = wind
			state.aim_ticks = seconds * 60
			await _frames(1)
			_check_gap(hud, "%d s, wind %.1f" % [seconds, wind])


func _check_gap(hud: Hud, title: String) -> void:
	var box := hud.previous_wind_rect()
	# The strip now sits right above the clock, so compare against the drawn ink of the digits (about 72% of the
	# font height), not the taller text box.
	var digits := hud.countdown_digits_rect()
	var ink_height := hud.COUNTDOWN_FONT * 0.72
	digits = Rect2(digits.position.x, digits.get_center().y - ink_height * 0.5, digits.size.x, ink_height)
	var vane := Rect2(hud.wind_vane.get_global_transform() * Vector2(126 - 47, 13 - 15), Vector2(94, 30))
	_check(box.size.x > 0.0, "%s: the previous wind box is shown" % title)
	_check(_gap(box, digits) >= MIN_GAP,
		"%s: previous wind box %s stays %.0f px from clock digits %s, got %.1f" % [title, box, MIN_GAP, digits, _gap(box, digits)])
	_check(_gap(box, vane) >= 4.0, "%s: the box clears the wind arrow (%.1f px)" % [title, _gap(box, vane)])
	_check(box.end.x <= hud.get_rect().size.x and box.position.y >= 0.0, "%s: the box stays on screen" % title)


func _gap(a: Rect2, b: Rect2) -> float:
	var dx := maxf(b.position.x - a.end.x, a.position.x - b.end.x)
	var dy := maxf(b.position.y - a.end.y, a.position.y - b.end.y)
	return maxf(dx, dy)


func _check_charge_and_flight() -> void:
	var state: Rules = arena.match_state
	var hud: Hud = arena.hud
	state.aim_ticks = 12 * 60
	_key(KEY_SPACE, true)
	await _frames(10)
	var paused_ticks := state.aim_ticks
	await _frames(10)
	_check(state.aim_ticks == paused_ticks and hud.countdown_caption.visible and hud.countdown_caption.text == "Tạm dừng",
		"Charging pauses the clock and says so")
	_check(hud.countdown.text == "12", "The paused clock still reads 12, got %s" % hud.countdown.text)
	_key(KEY_SPACE, false)
	await _frames(3)
	_check(state.phase == Rules.Phase.FLIGHT, "Releasing Space fires")
	_check(not hud.countdown.visible and not hud.pass_button.visible, "The clock and Bỏ lượt hide in flight")
	for frame in 300:
		if state.phase == Rules.Phase.AIM:
			break
		await physics_frame


func _check_timeout() -> void:
	var state: Rules = arena.match_state
	await _wait_aim()
	var turn := state.turn
	state.aim_ticks = 2
	await _frames(6)
	_check(state.turn == turn + 1, "Running out of time passes the turn")
	_check(arena.last_shot == "Hết thời gian ngắm.", "The timeout is reported (%s)" % arena.last_shot)


func _wait_aim() -> void:
	# The arena starts the turn intro on its next frame after the turn changes.
	await _frames(2)
	for frame in 300:
		if arena.match_state != null and arena.match_state.phase == Rules.Phase.AIM \
				and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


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
		print("PASS: HUD wind directions, previous wind of the same seat clear of the clock, clock urgency, pause, flight and timeout (SD-02 2.1)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
