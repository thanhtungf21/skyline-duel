extends SceneTree
## SD-02 2.2: the top seat cluster shows both seats' HP from the rules, so the opponent stays readable
## while the camera only shows the seat on turn; the seat on turn gets the gold frame, and the dock HP
## meter holds the current and max HP of that seat. Checks a Fair match, a Real-stats match, seats
## with different max HP, a hit, the turn passing and a restart.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_seats_hp.gd

const Rules = preload("res://battle/match_rules.gd")
const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")

var failed := false
var arena: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Seats/%s" % Profile.new_id())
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
	await _check_fair()
	await _check_real()
	await _check_layout()
	await _check_hit_and_pass()
	await _check_restart()
	await _check_different_max()
	_check_teams()
	_finish(1 if failed else 0)


func _check_fair() -> void:
	arena.fair_mode = true
	arena._restart()
	await _wait_aim()
	var state: Rules = arena.match_state
	for seat in 2:
		_check(state.max_hp[seat] == Rules.MAX_HP, "Fair P%d starts at the Fair max HP (%d)" % [seat + 1, state.max_hp[seat]])
	_check_cluster("Fair")


func _check_real() -> void:
	arena.fair_mode = false
	arena._restart()
	await _wait_aim()
	_check_cluster("Real stats")


func _check_layout() -> void:
	var hud: Hud = arena.hud
	var clock := hud.countdown_digits_rect()
	var view := Rect2(Vector2.ZERO, Vector2(960, 540))
	for seat in 2:
		var hp := hud.seat_hp_rect(seat)
		var bar := hud.seat_hp_bars[seat].get_global_rect()
		_check(view.encloses(hp) and view.encloses(bar), "P%d HP sits on screen" % (seat + 1))
		_check(not hp.intersects(clock) and not bar.intersects(clock), "P%d HP stays clear of the clock" % (seat + 1))
		_check(not bar.intersects(hud.seat_tokens[seat].get_global_rect()), "P%d HP bar sits under the portrait" % (seat + 1))
		_check(not hp.intersects(hud.map_panel.get_global_rect()), "P%d HP stays clear of the minimap" % (seat + 1))
		_check(hp.size.y >= Hud.SEAT_HP_FONT, "P%d HP text has room for %d px digits" % [seat + 1, Hud.SEAT_HP_FONT])


func _check_hit_and_pass() -> void:
	var state: Rules = arena.match_state
	var hud: Hud = arena.hud
	var shooter := state.active
	var target := 1 - shooter
	var shooter_hp := state.health[shooter]
	state._volley_shooter = shooter
	state._apply_blast(state.fighter(target).get_center(), 1.0, Rules.Ammo.NORMAL)
	state.take_events()
	await _frames(2)
	_check(state.health[target] < state.max_hp[target], "The blast lands on P%d" % (target + 1))
	_check(hud.seat_hp_labels[target].text == str(state.health[target]),
		"The hit P%d reads %d at the top, got %s" % [target + 1, state.health[target], hud.seat_hp_labels[target].text])
	_check(hud.seat_hp_labels[shooter].text == str(shooter_hp), "The shooter P%d keeps %d at the top" % [shooter + 1, shooter_hp])
	_check(is_equal_approx(hud.seat_hp_bars[target].value, state.health[target]), "The hit seat's top bar drops")
	_check(is_equal_approx(hud.dock_bars[0].value, state.health[shooter]), "The dock keeps the shooter's HP")
	_check(hud.seat_highlight == shooter, "The shooter keeps the frame while on turn")
	state.pass_turn()
	await _wait_aim()
	_check(state.active == target, "The turn passes to the hit seat")
	_check(hud.seat_highlight == target, "The frame moves to P%d" % (target + 1))
	_check(is_equal_approx(hud.dock_bars[0].value, state.health[target]) and is_equal_approx(hud.dock_bars[0].max_value, state.max_hp[target]),
		"The dock shows P%d's %d/%d" % [target + 1, state.health[target], state.max_hp[target]])
	_check("Đang đi" in hud.seat_tokens[target].tooltip_text and "Đang đi" not in hud.seat_tokens[shooter].tooltip_text,
		"Only the seat on turn is called out in the tooltip")
	_check_cluster("After the pass")


func _check_restart() -> void:
	arena._restart()
	await _wait_aim()
	var state: Rules = arena.match_state
	for seat in 2:
		_check(state.health[seat] == state.max_hp[seat], "Restart heals P%d" % (seat + 1))
	_check_cluster("After a restart")


## SD-12 GM-18: HP bars and seat tags take the team colour, like DDTank41's HP strip. Seats default to
## their own team; a "team" in the seat config moves them, and the HUD follows.
func _check_teams() -> void:
	var hud: Hud = arena.hud
	var UI = load("res://ui/duel_ui.gd")
	_check(arena.match_state.teams == PackedInt32Array([0, 1]), "Without a room team, P1 is Đội Xanh and P2 Đội Cam")
	_check_team_colours("Default teams", [0, 1])
	var configs: Array[Dictionary] = [{"team": 1}, {"team": 0}]
	var swapped := Rules.new(7, arena.match_state.map_id, false, true, 0, 0, configs)
	_check(swapped.teams == PackedInt32Array([1, 0]), "The rules take each seat's team from its config")
	hud._apply_teams(swapped.teams)
	_check_team_colours("Swapped teams", [1, 0])
	hud._apply_teams(arena.match_state.teams)
	_check(UI.TEAMS[0] != UI.TEAMS[1], "The two teams have different colours")


func _check_team_colours(label: String, teams: Array) -> void:
	var hud: Hud = arena.hud
	var UI = load("res://ui/duel_ui.gd")
	for seat in 2:
		var want: Color = UI.TEAMS[teams[seat]]
		var fill := hud.seat_hp_bars[seat].get_theme_stylebox("fill") as StyleBoxFlat
		_check(fill != null and fill.bg_color == want, "%s: P%d top HP bar uses team %d colour" % [label, seat + 1, teams[seat]])
		var card_fill := hud.hp_bars[seat].get_theme_stylebox("fill") as StyleBoxFlat
		_check(card_fill != null and card_fill.bg_color == want, "%s: P%d card HP bar uses team %d colour" % [label, seat + 1, teams[seat]])
		_check(hud.seat_tokens[seat].find_children("*", "Label", true, false).is_empty(),
				"%s: P%d centre token shows no name, only face and HP" % [label, seat + 1])


## Seats with different max HP, fed straight from MatchRules configs.
func _check_different_max() -> void:
	var hud: Hud = arena.hud
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	var configs: Array[Dictionary] = [{"max_hp": 620}, {"max_hp": 410}]
	var state := Rules.new(7, arena.match_state.map_id, false, true, 0, 0, configs)
	state.health[1] = 150
	hud.refresh(state, 45.0, 0.0, false, "")
	_check(state.max_hp[0] == 620 and state.max_hp[1] == 410, "The rules take each seat's max HP from its config")
	_check_cluster("Different max HP", state)
	arena.process_mode = Node.PROCESS_MODE_INHERIT


func _check_cluster(label: String, state: Rules = null) -> void:
	if state == null:
		state = arena.match_state
	var hud: Hud = arena.hud
	for seat in 2:
		var bar := hud.seat_hp_bars[seat]
		_check(bar.visible and hud.seat_hp_labels[seat].visible, "%s: P%d HP shows at the top" % [label, seat + 1])
		_check(is_equal_approx(bar.max_value, state.max_hp[seat]) and is_equal_approx(bar.value, state.health[seat]),
			"%s: P%d top bar holds %d/%d, got %d/%d" % [label, seat + 1, state.health[seat], state.max_hp[seat], bar.value, bar.max_value])
		_check(hud.seat_hp_labels[seat].text == str(state.health[seat]), "%s: P%d top HP reads %d" % [label, seat + 1, state.health[seat]])
		var tip := "Máu %d / %d" % [state.health[seat], state.max_hp[seat]]
		_check(tip in hud.seat_tokens[seat].tooltip_text, "%s: P%d tooltip names %s (%s)" % [label, seat + 1, tip, hud.seat_tokens[seat].tooltip_text])
	_check(hud.seat_highlight == state.active, "%s: the frame marks P%d" % [label, state.active + 1])
	_check(is_equal_approx(hud.dock_bars[0].max_value, state.max_hp[state.active]) and is_equal_approx(hud.dock_bars[0].value, state.health[state.active]),
		"%s: the dock holds the seat on turn's HP and max" % label)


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


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: HUD top seats show both HP from the rules, the frame follows the turn, the dock reads HP/max (SD-02 2.2)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
