extends SceneTree
## SD-12 playtest 2026-12-15: the field aim gauge when both fighters stand close. The opponent walks past
## the shooter in 2 px steps, both facings, camera on the shooter. The gauge must not hop: at most a few
## moves over the whole walk, and never one while the step it holds stays clear. At every step it stays
## off the opponent's body and HP badge (level text included) and off the clock column (Bỏ lượt, feedback
## line), and the reading matches the shot. Runs the real arena on the Wind Temple roof.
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
	arena.set("_aim_gauge_seat", -1)
	var tag := "facing %s" % ("right" if facing > 0 else "left")
	var moves := 0
	var last := Vector2.INF
	for step in range(0, 121):
		var gap := facing * (120.0 - step * 2.0)
		var ox := base_x + gap
		state.feet[other] = Vector2(ox, state._ground_below(ox, -INF))
		arena.camera_center = arena._clamp_center(arena._camera_target())
		var feet: Vector2 = arena.rigs[seat].visual_feet(arena._feet(seat))
		var view: Rect2 = arena.view_rect()
		var shift: Vector2 = arena._fit_aim_gauge(seat, feet, facing, view)
		if last != Vector2.INF and shift != last:
			moves += 1
		last = shift
		var group := _group(arena, feet, facing, shift)
		var at: Vector2 = arena.rigs[other].visual_feet(arena._feet(other))
		var body := Rect2(at + Vector2(-31, -51), Vector2(62, 54))
		var badge := Rect2(at + Vector2(-26, -76), Vector2(64, 30))
		for part: Rect2 in group:
			_check(not part.intersects(body), "%s, gap %d: gauge clear of the opponent's body" % [tag, gap])
			_check(not part.intersects(badge), "%s, gap %d: gauge clear of the opponent's badge" % [tag, gap])
			for pair in [[arena.hud.pass_button, "Bỏ lượt"], [arena.hud.feedback_label, "the feedback line"]]:
				var control: Control = pair[0]
				if control.is_visible_in_tree():
					var rect := Rect2(view.position + control.get_global_rect().position, control.get_global_rect().size)
					_check(not part.intersects(rect), "%s, gap %d: gauge clear of %s" % [tag, gap, pair[1]])
			_check(view.encloses(part), "%s, gap %d: gauge inside the view" % [tag, gap])
	# Before the fix the lowest clear step changed every 4–20 px (0, −48, −72, −64, −56, −48, −40).
	_check(moves <= 3, "%s: the gauge moves at most 3 times while the opponent walks past (%d)" % [tag, moves])
	_check(state.shot_angle(seat, 45.0, facing) == 45.0, "%s: flat roof reads the gun angle" % tag)


## Arc and label plate of the gauge, as `_draw_aim_gauge` places them.
func _group(arena: Node, feet: Vector2, facing: float, shift: Vector2) -> Array[Rect2]:
	var pivot: Vector2 = feet + Vector2(arena.AIM_GAUGE_PIVOT.x * facing, arena.AIM_GAUGE_PIVOT.y) + shift
	var label: Vector2 = feet + Vector2(arena.AIM_GAUGE_LABEL.x * facing, arena.AIM_GAUGE_LABEL.y) + shift
	return [Rect2(pivot - Vector2(4 if facing > 0 else 26, 26), Vector2(30, 30)),
		Rect2(label - Vector2(16, 10), Vector2(32, 20))]


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: the field aim gauge holds still and stays readable when the fighters stand close (SD-12)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
