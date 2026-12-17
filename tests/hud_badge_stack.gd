extends SceneTree
## Overhead P1/P2 badges of two fighters standing close (SD-12 playtest 2026-12-15). The opponent walks
## past the shooter in 2 px steps, both facings, with level text on both badges: once settled the two
## badges never overlap, the seat on turn keeps its badge in place and the other one rises; far apart
## neither rises. The rise slides over a few frames, and swaps over when the turn passes.
## Runs the real arena on the Wind Temple roof.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_badge_stack.gd

const Profile = preload("res://equipment/profile.gd")
const Rules = preload("res://battle/match_rules.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Badge Stack/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	var arena: Node = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for frame in 4:
		await process_frame
	arena.intro_remaining = 0.0
	for frame in 4:
		await process_frame
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	arena.seat_levels = PackedInt32Array([12, 12])
	for facing in [1.0, -1.0]:
		_walk_past(arena, facing)
	_slide_and_swap(arena)
	arena.queue_free()
	await process_frame
	_finish(1 if failed else 0)


func _place(arena: Node, gap: float, facing: float) -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	var base_x := Rules.WIDTH * 0.5
	state.feet[seat] = Vector2(base_x, state._ground_below(base_x, -INF))
	state.facing[seat] = facing
	var ox := base_x + gap
	state.feet[1 - seat] = Vector2(ox, state._ground_below(ox, -INF))


func _settle(arena: Node) -> void:
	for frame in 60:
		arena._advance_badge_lifts()


func _walk_past(arena: Node, facing: float) -> void:
	var seat: int = arena.match_state.active
	var other := 1 - seat
	var tag := "facing %s" % ("right" if facing > 0 else "left")
	for step in range(0, 121):
		var gap := facing * (120.0 - step * 2.0)
		_place(arena, gap, facing)
		_settle(arena)
		var mine: Rect2 = arena._hud_badge_rect(seat)
		var theirs: Rect2 = arena._hud_badge_rect(other)
		_check(not mine.intersects(theirs), "%s, gap %d: badges clear of each other (%s, %s)" % [tag, gap, mine, theirs])
		_check(arena._hud_badge_center(seat).is_equal_approx(arena._hud_badge_base(seat)),
			"%s, gap %d: the seat on turn keeps its badge in place" % [tag, gap])
		if absf(gap) >= 100.0:
			_check(arena.badge_lift[other] == 0.0, "%s, gap %d: apart, no badge rises (%.1f)" % [tag, gap, arena.badge_lift[other]])
		if gap == 0.0:
			var rise: float = arena._hud_badge_center(seat).y - arena._hud_badge_center(other).y
			_check(rise >= arena.BADGE_ROW - 0.01, "%s, same spot: the other badge sits a full row higher (%.1f)" % [tag, rise])


func _slide_and_swap(arena: Node) -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	var other := 1 - seat
	_place(arena, 120.0, 1.0)
	_settle(arena)
	_place(arena, 0.0, 1.0)
	arena._advance_badge_lifts()
	var first: float = arena.badge_lift[other]
	_check(first > 0.0 and first < arena.BADGE_ROW * 0.5, "the rise slides in over several frames (%.1f after one)" % first)
	_settle(arena)
	state.active = other
	_settle(arena)
	_check(arena.badge_lift[other] == 0.0 and arena.badge_lift[seat] > 0.0
			and arena._hud_badge_center(other).y - arena._hud_badge_center(seat).y >= arena.BADGE_ROW - 0.01,
		"when the turn passes, the new seat on turn drops back and the other rises (%s)" % arena.badge_lift)
	state.active = seat


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: overhead badges of close fighters stack, the seat on turn stays in place (SD-12)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
