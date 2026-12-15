extends SceneTree
## SD-02 phase 4.2: while the player looks away from the seat on turn (V or the minimap), the HUD says so. The
## minimap hint turns to "V · quay về", the camera frame turns gold and a badge under the turn clock names the
## view. Back on the shooter, on charge, in flight or under the turn banner the badge goes. The minimap frame
## follows the camera, with Reduced Motion too. Runs the real arena, then a practice room.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_camera_look.gd

const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Camera Look/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	var reduced := Rig.reduced_motion
	for motion in [false, true]:
		Rig.reduced_motion = motion
		var arena := await _open(false)
		await _check_duel(arena, "Reduced Motion" if motion else "Motion")
		arena.queue_free()
		await _frames(2)
	Rig.reduced_motion = reduced
	var practice := await _open(true)
	practice._toggle_peek()
	await _frames(2)
	_check("bia" in practice.hud.look_label.text, "Practice: the badge names the target, not an opponent")
	practice.queue_free()
	await _frames(2)
	_finish(1 if failed else 0)


func _open(practice: bool) -> Node:
	var arena: Node = load("res://battle/wind_temple.tscn").instantiate()
	arena.practice = practice
	root.add_child(arena)
	await _frames(2)
	arena.intro_remaining = 0.0
	await _frames(2)
	return arena


func _check_duel(arena: Node, tag: String) -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	_check_seat_view(hud, tag + ", opening")

	arena._toggle_peek()
	await _frames(2)
	_check_away(hud, "đối thủ", tag + ", V")
	var steps := 2 if Rig.reduced_motion else 90
	await _frames(steps)
	_check(arena.view_rect().has_point(state.feet[1 - state.active]), "%s: V shows the opponent" % tag)
	_check(hud.view_rect == arena.view_rect(), "%s: the minimap frame follows the camera to the opponent" % tag)

	arena._toggle_peek()
	await _frames(2)
	_check_seat_view(hud, tag + ", V again")

	arena._look_at_point(Vector2(1200, 300))
	await _frames(2)
	_check_away(hud, "chỗ khác", tag + ", minimap click")
	arena._toggle_peek()
	await _frames(2)
	_check(not arena.camera_manual and not arena.camera_peek, "%s: V after a minimap look comes back to the shooter" % tag)
	_check_seat_view(hud, tag + ", V after the minimap")

	# The turn banner covers the middle of the field: the badge waits, the minimap hint still says how to return.
	arena._toggle_peek()
	arena.intro_remaining = 0.5
	await _frames(2)
	_check(not hud.look_badge.visible, "%s: the badge hides under the turn banner" % tag)
	_check(hud.map_hint_label.text == Hud.MAP_HINT_BACK, "%s: the minimap hint still says V returns under the banner" % tag)
	arena.intro_remaining = 0.0
	await _frames(2)
	_check(hud.look_badge.visible, "%s: the badge comes back after the banner" % tag)

	# Charging returns the camera; in flight the frame follows the shot and nothing says "looking away".
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	await _frames(2)
	_check_seat_view(hud, tag + ", charging")
	arena.power = 0.47
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _frames(30)
	_check(state.phase == Rules.Phase.FLIGHT, "%s: the shot is in flight" % tag)
	_check_seat_view(hud, tag + ", flight")
	_check(hud.view_rect == arena.view_rect(), "%s: the minimap frame follows the camera in flight" % tag)
	for i in 600:
		if state.phase == Rules.Phase.AIM and arena.intro_remaining <= 0.0 and arena.camera_hold <= 0.0:
			break
		await physics_frame
	await _frames(steps)
	_check(arena.view_rect().has_point(state.feet[state.active]), "%s: the camera reaches the next seat" % tag)
	_check(hud.view_rect == arena.view_rect(), "%s: the minimap frame follows the turn change" % tag)
	_check_seat_view(hud, tag + ", next turn")


func _check_away(hud: Hud, target: String, tag: String) -> void:
	_check(hud.map_hint_label.text == Hud.MAP_HINT_BACK, "%s: the minimap hint reads '%s', not '%s'" % [tag, Hud.MAP_HINT_BACK, hud.map_hint_label.text])
	_check(hud.map_hint_label.get_theme_color("font_color") == Hud.MAP_LOOK, "%s: the minimap hint turns gold" % tag)
	_check(hud.look_badge.visible, "%s: the badge shows" % tag)
	_check(("Đang xem " + target) in hud.look_label.text and "V quay về" in hud.look_label.text,
			"%s: the badge reads 'Đang xem %s · V quay về', not '%s'" % [tag, target, hud.look_label.text])
	_check(hud.look_label.get_theme_font_size("font_size") >= 15, "%s: the badge is at least font 15" % tag)
	var badge := hud.look_badge.get_global_rect()
	_check(Rect2(Vector2.ZERO, Vector2(960, 540)).encloses(badge), "%s: the badge stays on screen" % tag)
	var text_width := hud.look_label.get_theme_font("font").get_string_size(hud.look_label.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, hud.look_label.get_theme_font_size("font_size")).x
	_check(text_width + 16.0 <= badge.size.x and absf(badge.get_center().x - 480.0) < 1.0, "%s: the badge fits its text and sits on the screen centre" % tag)
	for other: Control in [hud.map_panel, hud.feedback_label, hud.countdown_caption]:
		if other.is_visible_in_tree():
			_check(not badge.intersects(other.get_global_rect()), "%s: the badge clears %s" % [tag, other.name])


func _check_seat_view(hud: Hud, tag: String) -> void:
	_check(hud.map_hint_label.text == Hud.MAP_HINT, "%s: the minimap hint reads '%s', not '%s'" % [tag, Hud.MAP_HINT, hud.map_hint_label.text])
	_check(not hud.look_badge.visible, "%s: no 'looking away' badge" % tag)


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: looking away shows 'V · quay về', a gold frame and a badge; the frame follows the camera (SD-02 4.2)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
