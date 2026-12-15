extends SceneTree
## SD-02 phase 3: the HUD shows the turn count from MatchRules.turn under the "Đến lượt" plate and keeps
## the turn order hidden, like DDTank41 and Gunny. When the same seat aims twice in a row, the turn banner
## says so after the fact ("Được thêm một lượt"). Drives the real arena.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_turn_count.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")

var failed := false
var arena: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Turn Count/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _frames(2)
	if arena.match_state == null or arena.hud == null:
		_check(false, "The arena opens with a HUD")
		_finish(1)
		return
	await _check_opening_banner()
	_check_count("Live start")
	_check_layout()
	await _check_alternation()
	await _check_same_seat()
	await _check_frozen()
	await _check_pass()
	await _check_restart()
	_check_states()
	_finish(1 if failed else 0)


## The first banner of the match is a plain "Đến lượt", never an extra turn.
func _check_opening_banner() -> void:
	var hud: Hud = arena.hud
	await _frames(1)
	_check(hud.turn_intro.visible, "The match opens with the turn banner")
	_check(not hud.turn_intro_extra.visible, "The opening banner is not an extra turn")
	await _wait_aim()


func _check_layout() -> void:
	var hud: Hud = arena.hud
	var row := hud.turn_panel.get_global_rect()
	_check(Rect2(Vector2.ZERO, Vector2(960, 540)).encloses(row), "The count sits on screen")
	_check(not row.intersects(hud.active_plate.get_global_rect()), "The count sits under the plate, not on it")
	_check(not row.intersects(hud.seat_tokens[0].get_global_rect()), "The count clears the P1 seat")
	_check(not row.intersects(hud.countdown_digits_rect()), "The count clears the clock")
	_check(not row.intersects(hud.wind_vane.get_global_rect()), "The count clears the wind")
	_check(not row.intersects(hud.map_panel.get_global_rect()), "The count clears the minimap")
	_check(not row.intersects(hud.feedback_label.get_global_rect()), "The count clears the centre message")
	if hud.admin_aim_button != null:
		_check(not row.intersects(hud.admin_aim_button.get_global_rect()), "The admin button sits below the count")
	var banner := hud.turn_intro_extra.get_global_rect()
	_check(not banner.intersects(hud.turn_intro_label.get_global_rect().grow_side(SIDE_BOTTOM, -8)),
		"The extra-turn line sits under the banner text")
	var leftover := _hud_texts_with("Dự kiến")
	_check(leftover.is_empty(), "No forecast text is left in the HUD (%s)" % ", ".join(leftover))


## A plain shot alternates the seats: the count goes up and the banner is a plain "Đến lượt".
func _check_alternation() -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	var seat := state.active
	var turn := state.turn
	hud.refresh(state, 45.0, 0.5, true, "")
	_check(hud.turn_panel.visible, "The count stays while charging")
	state.fire(45.0, 0.6)
	await _frames(2)
	_check(not hud.turn_panel.visible, "The count hides while the shell flies")
	await _wait_banner()
	_check(state.active != seat, "A plain shot passes the turn (P%d → P%d)" % [seat + 1, state.active + 1])
	_check(not hud.turn_intro_extra.visible, "Alternating seats get no extra-turn line")
	await _wait_aim()
	_check(state.turn == turn + 1, "The turn advances after the shot (%d → %d)" % [turn, state.turn])
	_check_count("After a plain shot")


## The other seat is far behind on delay, so the seat that just shot aims again.
func _check_same_seat() -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	state.delay[1 - seat] += 9000
	state.fire(45.0, 0.6)
	await _wait_banner()
	_check(state.active == seat, "P%d aims again" % (seat + 1))
	_check_extra("Same seat twice", true)
	await _wait_aim()
	state.delay[1 - seat] -= 9000


## A frozen opponent loses its turn, so the seat that just shot aims again.
func _check_frozen() -> void:
	var state: Rules = arena.match_state
	await _wait_aim()
	var seat := state.active
	var turn := state.turn
	state.frozen[1 - seat] = 1
	state.fire(45.0, 0.6)
	await _wait_banner()
	_check(state.active == seat, "Freezing P%d gives P%d the next aim" % [2 - seat, seat + 1])
	_check(state.turn == turn + 2, "The frozen turn still counts (%d → %d)" % [turn, state.turn])
	_check_extra("Opponent frozen", true)
	await _wait_aim()
	_check_count("After the frozen skip")


## Passing hands the turn over when delays are even; whoever aims next, the banner matches.
func _check_pass() -> void:
	var state: Rules = arena.match_state
	await _wait_aim()
	var seat := state.active
	arena._pass_turn()
	await _wait_banner()
	_check_extra("After a pass", state.active == seat)
	await _wait_aim()


## Restarting forgets the last seat, so the first banner is plain again.
func _check_restart() -> void:
	arena._restart()
	await _frames(2)
	_check(arena.match_state.turn == 1, "Restart goes back to turn 1")
	_check_extra("After a restart", false)
	await _wait_aim()
	_check_count("After a restart")


## States built straight from MatchRules, with the arena paused so it does not refresh over them.
func _check_states() -> void:
	var hud: Hud = arena.hud
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	var state := Rules.new(11, arena.match_state.map_id)
	state.turn = Rules.MAX_TURNS
	hud.refresh(state, 45.0, 0.0, false, "")
	_check(hud.turn_count_label.text == "Lượt %d/%d" % [Rules.MAX_TURNS, Rules.MAX_TURNS], "The last turn reads %s" % hud.turn_count_label.text)

	state = Rules.new(11, arena.match_state.map_id)
	state.phase = Rules.Phase.FINISHED
	hud.refresh(state, 45.0, 0.0, false, "")
	_check(not hud.turn_panel.visible, "The count hides once the match ends")

	var loadouts: Array[Dictionary] = []
	hud.configure(true, true, loadouts)
	state = Rules.new(11, arena.match_state.map_id, true)
	hud.refresh(state, 45.0, 0.0, false, "")
	_check(not hud.turn_panel.visible, "The practice range shows no turn count")
	arena.process_mode = Node.PROCESS_MODE_INHERIT


func _check_count(label: String) -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	var expected := "Lượt %d/%d" % [state.turn, Rules.MAX_TURNS]
	_check(hud.turn_panel.visible, "%s: the count shows while aiming" % label)
	_check(hud.turn_count_label.text == expected, "%s: the count reads %s (%s)" % [label, expected, hud.turn_count_label.text])
	print("%s: turn %d, P%d aiming" % [label, state.turn, state.active + 1])


func _check_extra(label: String, expected: bool) -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	_check(hud.turn_intro.visible, "%s: the turn banner shows" % label)
	_check(hud.turn_intro_extra.visible == expected,
		"%s: extra-turn line %s" % [label, "shows" if expected else "stays hidden"])
	print("%s: turn %d, P%d aiming, extra turn %s" % [label, state.turn, state.active + 1, hud.turn_intro_extra.visible])


func _hud_texts_with(fragment: String) -> Array[String]:
	var found: Array[String] = []
	var stack: Array[Node] = [arena.hud]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())
		if node is Label and fragment in node.text:
			found.append(node.text)
		if node is Control and fragment in node.tooltip_text:
			found.append(node.tooltip_text)
	return found


## Waits for the banner of the next aim turn.
func _wait_banner() -> void:
	for frame in 900:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.turn_intro.visible:
			return
		await physics_frame
	_check(false, "The match comes back to a turn banner")


func _wait_aim() -> void:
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
		print("PASS: the HUD shows MatchRules.turn, keeps the order hidden and names extra turns after they happen (SD-02 3.3)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
