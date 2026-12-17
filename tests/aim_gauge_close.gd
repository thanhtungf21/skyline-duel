extends SceneTree
## Field aim gauge stays on the shooter (playtest 2026-12-15 and 2026-12-17). The opponent walks past the
## shooter in 2 px steps, both facings, camera on the shooter: the arc never leaves its place in front of
## the shooter and never dodges, the label never covers the opponent's HP badge and changes place at most
## 3 times. On slopes the pivot turns with the body, so it stays the same distance in front of the feet,
## and slides level ahead only when a steep slope would put the arc over the shooter's HP badge and level text.
## Runs the real arena on the Wind Temple roof.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/aim_gauge_close.gd

const Profile = preload("res://equipment/profile.gd")
const Rules = preload("res://battle/match_rules.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Aim Gauge Close/%s" % Profile.new_id())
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
	for facing in [1.0, -1.0]:
		_walk_past(arena, facing)
	_slope(arena)
	arena.queue_free()
	await process_frame
	_finish(1 if failed else 0)


func _walk_past(arena: Node, facing: float) -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	var other := 1 - seat
	var base_x := Rules.WIDTH * 0.5
	state.feet[seat] = Vector2(base_x, state._ground_below(base_x, -INF))
	state.facing[seat] = facing
	var tag := "facing %s" % ("right" if facing > 0 else "left")
	var label_moves := 0
	var last_label := Vector2.INF
	var first_pivot := Vector2.INF
	for step in range(0, 121):
		var gap := facing * (120.0 - step * 2.0)
		var ox := base_x + gap
		state.feet[other] = Vector2(ox, state._ground_below(ox, -INF))
		arena.camera_center = arena._clamp_center(arena._camera_target())
		var feet: Vector2 = arena.rigs[seat].visual_feet(arena._feet(seat))
		var layout: Dictionary = arena._aim_gauge_layout(seat, feet, facing, arena.view_rect())
		var pivot: Vector2 = layout.pivot
		var label: Vector2 = layout.label
		if first_pivot == Vector2.INF:
			first_pivot = pivot
		_check(pivot.is_equal_approx(first_pivot), "%s, gap %d: the arc holds its place (%s, was %s)" % [tag, gap, pivot, first_pivot])
		_check((pivot.x - feet.x) * facing >= 40.0 and absf(pivot.y - feet.y) <= 20.0,
			"%s, gap %d: the arc sits in front of the shooter, close to the body (%s)" % [tag, gap, pivot - feet])
		if last_label != Vector2.INF and not label.is_equal_approx(last_label):
			label_moves += 1
		last_label = label
		var at: Vector2 = arena.rigs[other].visual_feet(arena._feet(other))
		var badge := Rect2(at + Vector2(-26, -76), Vector2(64, 30))
		_check(not arena._aim_gauge_plate(label).intersects(badge), "%s, gap %d: label clear of the opponent's badge" % [tag, gap])
	# On the stepped roof the label goes above the arc, then past the 0° tick, then back home once the badge
	# has passed under it: three moves, each 28–40 px of walk apart.
	_check(label_moves <= 3, "%s: the label changes place at most 3 times while the opponent walks past (%d)" % [tag, label_moves])
	_check(state.shot_angle(seat, 45.0, facing) == 45.0, "%s: flat roof reads the gun angle" % tag)


## On a slope the pivot offset turns with the body, so the arc keeps its distance and side from the feet;
## uphill, where the arc would cross the shooter's own badge, it slides level ahead until clear.
func _slope(arena: Node) -> void:
	var state: Rules = arena.match_state
	var seat := state.active
	var other := 1 - seat
	arena.seat_levels = PackedInt32Array([12, 12])
	var found := 0
	var moved := 0
	var x := 80.0
	while x < Rules.WIDTH - 80.0:
		var feet := Vector2(x, state._ground_below(x, -INF))
		x += 6.0
		if not is_finite(feet.y):
			continue
		state.feet[seat] = feet
		var tilt: float = state.ground_contact(seat).get_rotation()
		if absf(tilt) < 0.15:
			continue
		found += 1
		state.feet[other] = Vector2(clampf(x + 400.0, 0, Rules.WIDTH - 1) if x < Rules.WIDTH * 0.5 else x - 400.0, feet.y)
		for facing in [1.0, -1.0]:
			state.facing[seat] = facing
			arena.camera_center = feet
			var view := Rect2(feet - Vector2(480, 300), Vector2(960, 540))
			var at: Vector2 = arena.rigs[seat].visual_feet(arena._feet(seat))
			var layout: Dictionary = arena._aim_gauge_layout(seat, at, facing, view)
			var reach: Rect2 = arena.rigs[seat].fixed_pose().get("bounds", Rect2())
			var offset: Vector2 = (arena.AIM_GAUGE_PIVOT + Vector2(maxf(0.0, reach.end.x - 37.0), 0)) * Vector2(facing, 1)
			var expected: Vector2 = at + offset.rotated(tilt)
			var pivot: Vector2 = layout.pivot
			var ahead: float = (pivot.x - expected.x) * facing
			_check(is_equal_approx(pivot.y, expected.y) and ahead > -0.01 and ahead <= 48.0,
				"slope %.2f at x %d facing %d: pivot turns with the body (%s, expected %s or level ahead)" % [tilt, feet.x, facing, pivot, expected])
			var own_badge: Rect2 = arena._hud_badge_rect(seat)
			_check(not arena._aim_gauge_covers(pivot, facing, layout.tilt, own_badge),
				"slope %.2f at x %d facing %d: the arc clears the shooter's HP badge and level text" % [tilt, feet.x, facing])
			if ahead > 0.01:
				moved += 1
			_check(is_equal_approx(layout.tilt, tilt), "slope at x %d: the arc turns with the body" % feet.x)
	_check(found > 0, "the Wind Temple map has a slope to test on")
	print("slopes checked: %d, gauge moved off the badge: %d" % [found, moved])
	arena.seat_levels = PackedInt32Array([0, 0])


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: the field aim gauge stays in front of the shooter, close to the body, beside other fighters and on slopes (SD-12)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
