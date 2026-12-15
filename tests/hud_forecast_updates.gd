extends SceneTree
## SD-02 3.2: the "Dự kiến tiếp" row follows the live match. Selecting or dropping an item moves the
## forecast by the stamina it costs; walking alone does not. A frozen opponent is skipped, the same seat
## can play twice, and a pass, a timeout and a restart all leave the row on the new state. When the
## state changes during a shot, the row takes the new result instead of the old forecast.
## Every case drives the real arena; the HUD refreshes itself each physics frame.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_forecast_updates.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")

var failed := false
var arena: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Forecast Updates/%s" % Profile.new_id())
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
	await _check_items()
	await _check_walk()
	await _check_frozen()
	await _check_same_seat()
	await _check_changed_in_flight()
	await _check_pass()
	await _check_timeout()
	await _check_restart()
	_finish(1 if failed else 0)


## Line the delays up so the item's stamina decides who goes next, then toggle it through the arena.
func _check_items() -> void:
	var state: Rules = arena.match_state
	var item := _costly_item(state)
	if item < 0:
		_check(false, "Some item with a stamina cost can be selected")
		return
	var other := 1 - state.active
	var plain := state.turn_delay(state.active, 0)
	var loaded := state.turn_delay(state.active, state.item_cost(item))
	_check(loaded > plain, "Item %d adds delay (%d → %d)" % [item, plain, loaded])
	state.delay[other] = state.delay[state.active] + plain + maxi(1, (loaded - plain) / 2)
	await _frames(1)
	var before := state.forecast(2)
	_check(before[0] == state.active, "Without the item P%d goes again (%s)" % [state.active + 1, before])
	_check_row("Before the item", state)

	arena._toggle_item(item)
	await _frames(1)
	_check(state.item_selected(item), "The arena selects item %d" % item)
	var after := state.forecast(2)
	_check(after[0] == other, "With the item P%d goes next (%s → %s)" % [other + 1, before, after])
	_check_row("Item selected", state)

	arena._toggle_item(item)
	await _frames(1)
	_check(not state.item_selected(item), "The arena drops item %d" % item)
	_check(state.forecast(2) == before, "Dropping the item restores %s (%s)" % [before, state.forecast(2)])
	_check_row("Item dropped", state)
	state.delay[other] = state.delay[state.active]
	await _frames(1)


## Walking spends stamina but not the delay the forecast uses.
func _check_walk() -> void:
	var state: Rules = arena.match_state
	var before := state.forecast(2)
	var stamina := state.stamina[state.active]
	for direction in [1, -1]:
		for step in 40:
			arena._walk(direction)
			await _frames(1)
		if state.walked > 0.0:
			break
	_check(state.walked > 0.0, "P%d walks (%.1f units)" % [state.active + 1, state.walked])
	_check(state.stamina[state.active] < stamina, "Walking spends stamina (%d → %d)" % [stamina, state.stamina[state.active]])
	_check(state.item_spent() == 0, "Walking is not item stamina (%d)" % state.item_spent())
	_check(state.forecast(2) == before, "Walking keeps the forecast %s (%s)" % [before, state.forecast(2)])
	_check_row("After walking", state)


## A frozen opponent: the row skips it, and the real shot hands the turn to the seat the row showed.
func _check_frozen() -> void:
	var state: Rules = arena.match_state
	var other := 1 - state.active
	var unfrozen := state.forecast(2)
	state.frozen[other] = 1
	await _frames(1)
	var frozen := state.forecast(2)
	_check(frozen != unfrozen and frozen[0] == state.active, "Freezing P%d skips it (%s → %s)" % [other + 1, unfrozen, frozen])
	_check_row("Opponent frozen", state)
	await _shoot()
	_check(state.active == frozen[0], "The frozen turn is skipped as shown (P%d aims, row said %s)" % [state.active + 1, frozen])
	_check_row("After the frozen skip", state)


## The other seat far behind: the same seat aims twice in a row, as the row said.
func _check_same_seat() -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	state.delay[1 - seat] = state.delay[seat] + 9000
	await _frames(1)
	_check(state.forecast(2) == [seat, seat], "The rules expect P%d twice (%s)" % [seat + 1, state.forecast(2)])
	_check_row("Same seat twice", state)
	await _shoot()
	_check(state.active == seat, "P%d aims again" % [seat + 1])
	_check_row("Second turn in a row", state)
	state.delay[1 - seat] = state.delay[seat]
	await _frames(1)


## The shot changes the state on its way (here: the next seat is frozen mid-flight). The row comes back
## with the new result, not the forecast it showed before the shot.
func _check_changed_in_flight() -> void:
	var state: Rules = arena.match_state
	var before := state.forecast(2)
	var expected := before[0]
	state.fire(45.0, 0.6)
	await _frames(2)
	if expected != state.active:
		state.frozen[expected] = 1
	else:
		state.delay[expected] += 9000
	await _wait_aim()
	_check(state.active != expected, "The turn differs from the old forecast (row said %s, P%d aims)" % [before, state.active + 1])
	_check_row("Changed in flight", state)


func _check_pass() -> void:
	var state: Rules = arena.match_state
	var turn := state.turn
	arena._pass_turn()
	await _wait_aim()
	_check(state.turn == turn + 1, "A pass moves to turn %d (%d)" % [turn + 1, state.turn])
	_check_row("After a pass", state)


## A timeout with an item selected: the item goes back, so the result can differ from the row that
## counted it. The row then follows the state after the timeout.
func _check_timeout() -> void:
	var state: Rules = arena.match_state
	var item := _costly_item(state)
	if item >= 0:
		arena._toggle_item(item)
	await _frames(1)
	_check_row("Item before the timeout", state)
	var turn := state.turn
	state.aim_ticks = 1
	await _frames(2)
	_check(arena.last_shot == "Hết thời gian ngắm.", "The aim clock ran out (%s)" % arena.last_shot)
	await _wait_aim()
	_check(state.turn == turn + 1, "A timeout moves to turn %d (%d)" % [turn + 1, state.turn])
	_check_row("After a timeout", state)


func _check_restart() -> void:
	var old: Rules = arena.match_state
	arena._restart()
	await _wait_aim()
	var state: Rules = arena.match_state
	_check(state != old, "The restart builds a new match")
	_check(state.turn == 1, "The restart begins at turn 1 (%d)" % state.turn)
	_check_row("After a restart", state)


## First item the active seat can select that costs stamina, or -1.
func _costly_item(state: Rules) -> int:
	for item in Rules.ITEM_COSTS.size():
		if not state.item_selected(item) and state.item_cost(item) > 0 and state.can_toggle_item(item):
			return item
	return -1


func _shoot() -> void:
	arena.match_state.fire(45.0, 0.6)
	await _frames(2)
	await _wait_aim()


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
	print("%s: turn %d, active P%d, delay %s, forecast(2) %s" % [label, state.turn, state.active + 1, state.delay, expected])


func _wait_aim() -> void:
	# The arena starts the turn intro on its next frame after the turn changes.
	await _frames(2)
	for frame in 900:
		if arena.match_state != null and arena.match_state.phase == Rules.Phase.AIM \
				and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			await _frames(1)
			return
		await physics_frame
	_check(false, "The match comes back to aiming")


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: the forecast row follows items, walking, freeze, passes, timeouts and restarts (SD-02 3.2)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
