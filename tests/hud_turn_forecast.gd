extends SceneTree
## SD-02 3.1: the row under the "Đến lượt" plate shows the turn count from MatchRules.turn and the seats
## from forecast(2), in the same order and count, including the same seat twice and fewer than two
## near the turn limit. The row shows while aiming (also while charging) and hides in flight and
## once the match ends.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_turn_forecast.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")

var failed := false
var arena: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Forecast/%s" % Profile.new_id())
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
	_check_row("Live start", arena.match_state)
	_check_layout()
	await _check_flight()
	_check_states()
	_finish(1 if failed else 0)


## Fire a real shot: the row hides in flight and comes back with the new turn and forecast.
func _check_flight() -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	var turn := state.turn
	arena.hud.refresh(state, 45.0, 0.5, true, "")
	_check(hud.forecast_panel.visible, "The row stays while charging")
	state.fire(45.0, 0.6)
	await _frames(2)
	_check(state.phase != Rules.Phase.AIM, "The shot is in flight")
	_check(not hud.forecast_panel.visible, "The row hides while the shell flies")
	await _wait_aim()
	_check(state.turn == turn + 1, "The turn advances after the shot (%d → %d)" % [turn, state.turn])
	_check_row("After the shot", state)


## States built straight from MatchRules, with the arena paused so it does not refresh over them.
func _check_states() -> void:
	var hud: Hud = arena.hud
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	var state := Rules.new(11, arena.match_state.map_id)
	_refresh(state)
	_check_row("Fresh match", state)

	# The other seat is far behind on delay, so the seat aiming now plays the next two turns too.
	state = Rules.new(11, arena.match_state.map_id)
	var other := 1 - state.active
	state.delay[other] = 9000
	_refresh(state)
	_check(state.forecast(2) == [state.active, state.active], "The rules expect P%d twice (%s)" % [state.active + 1, state.forecast(2)])
	_check_row("Same seat twice", state)

	# A frozen opponent loses its next turn: the rules skip it and the row follows.
	state = Rules.new(11, arena.match_state.map_id)
	other = 1 - state.active
	var unfrozen := state.forecast(2)
	state.frozen[other] = 1
	_refresh(state)
	_check(unfrozen.has(other) and state.forecast(2) == [state.active, other],
		"Freezing P%d pushes it back (%s → %s)" % [other + 1, unfrozen, state.forecast(2)])
	_check_row("Opponent frozen", state)

	state = Rules.new(11, arena.match_state.map_id)
	state.turn = Rules.MAX_TURNS - 1
	_refresh(state)
	_check(state.forecast(2).size() == 1, "One turn left gives one seat")
	_check_row("One turn left", state)

	state = Rules.new(11, arena.match_state.map_id)
	state.turn = Rules.MAX_TURNS
	_refresh(state)
	_check(state.forecast(2).is_empty(), "The last turn has no forecast")
	_check_row("Last turn", state)
	_check(hud.forecast_caption.text == "Lượt cuối", "The last turn says so (%s)" % hud.forecast_caption.text)

	state = Rules.new(11, arena.match_state.map_id)
	state.phase = Rules.Phase.FINISHED
	_refresh(state)
	_check(not hud.forecast_panel.visible, "The row hides once the match ends")
	arena.process_mode = Node.PROCESS_MODE_INHERIT


func _check_layout() -> void:
	var hud: Hud = arena.hud
	var row := hud.forecast_panel.get_global_rect()
	_check(Rect2(Vector2.ZERO, Vector2(960, 540)).encloses(row), "The row sits on screen")
	_check(not row.intersects(hud.active_plate.get_global_rect()), "The row sits under the plate, not on it")
	_check(not row.intersects(hud.seat_tokens[0].get_global_rect()), "The row clears the P1 seat")
	_check(not row.intersects(hud.countdown_digits_rect()), "The row clears the clock")
	if hud.admin_aim_button != null:
		_check(not row.intersects(hud.admin_aim_button.get_global_rect()), "The admin button moved below the row")


func _check_row(label: String, state: Rules) -> void:
	var hud: Hud = arena.hud
	var expected := state.forecast(Hud.FORECAST_COUNT)
	_check(hud.forecast_panel.visible, "%s: the row shows while aiming" % label)
	_check(hud.turn_count_label.text == "Lượt %d/%d" % [state.turn, Rules.MAX_TURNS],
		"%s: the turn reads %d (%s)" % [label, state.turn, hud.turn_count_label.text])
	_check(hud.forecast_order == expected, "%s: the row holds %s, the rules say %s" % [label, hud.forecast_order, expected])
	for slot in hud.forecast_chips.size():
		var shown := slot < expected.size()
		_check(hud.forecast_chips[slot].visible == shown, "%s: chip %d %s" % [label, slot + 1, "shows" if shown else "hides"])
		if shown:
			var name := "P%d" % (expected[slot] + 1)
			_check(hud.forecast_chip_labels[slot].text == name, "%s: chip %d reads %s (%s)" % [label, slot + 1, name, hud.forecast_chip_labels[slot].text])
	print("%s: turn %d, active P%d, forecast(2) %s" % [label, state.turn, state.active + 1, expected])


func _refresh(state: Rules) -> void:
	arena.hud.refresh(state, 45.0, 0.0, false, "")


func _wait_aim() -> void:
	# The arena starts the turn intro on its next frame after the turn changes.
	await _frames(2)
	for frame in 600:
		if arena.match_state != null and arena.match_state.phase == Rules.Phase.AIM \
				and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: the HUD row shows MatchRules.turn and forecast(2) while aiming and hides in flight (SD-02 3.1)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
