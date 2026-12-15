extends SceneTree
## Rage dial motion like DDTank41 DanderBar: the arc runs to a new value in 0.3 s (ease-out) both ways, a fall
## leaves a pale arc that fades, filling flashes a ring once and a full dial glows in a beat. A seat change
## snaps. Runs the real arena with the HUD's own clock stopped, so each step is driven by hand.
## Run: godot --headless --path . --script res://tests/hud_rage_dial.gd

const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")
const Rules = preload("res://battle/match_rules.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Rage Dial/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	var arena: Node = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _frames(2)
	arena.intro_remaining = 0.0
	await _frames(2)
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	hud.set_process(false)
	arena.set_physics_process(false)
	var seat := state.active

	# Rising: the dial starts where it was and eases out to the new value in RAGE_TWEEN.
	state.rage[seat] = 40
	arena._refresh_hud()
	_check(is_zero_approx(hud.rage_shown), "rise: the dial does not jump (%.1f)" % hud.rage_shown)
	_check(hud.rage_button.text == "Nộ\n0%", "rise: the number runs with the arc, not ahead of it")
	hud._advance_rage(Hud.RAGE_TWEEN * 0.5)
	_check(hud.rage_shown > 25.0 and hud.rage_shown < 40.0, "rise: half the time covers most of the way (ease-out, %.1f)" % hud.rage_shown)
	hud._advance_rage(Hud.RAGE_TWEEN * 0.5 + 0.01)
	_check(is_equal_approx(hud.rage_shown, 40.0), "rise: the dial lands on 40 after %.1f s" % Hud.RAGE_TWEEN)
	_check(hud.rage_button.text == "Nộ\n40%", "rise: the number lands on 40%")
	_check(not hud._rage_motion().has("beat") and not hud._rage_motion().has("flash"), "rise: no full glow below 100")

	# Filling: one flash when the arc reaches 100, then a beat that keeps running while full.
	state.rage[seat] = Rules.MAX_RAGE
	arena._refresh_hud()
	hud._advance_rage(Hud.RAGE_TWEEN * 0.3)
	_check(not hud._rage_motion().has("flash"), "fill: no flash before the arc gets there")
	hud._advance_rage(Hud.RAGE_TWEEN)
	var motion := hud._rage_motion()
	_check(motion.has("flash"), "fill: the ring flashes as the arc reaches 100")
	_check(motion.has("beat"), "fill: the full beat starts")
	hud._advance_rage(Hud.RAGE_FLASH_SECONDS)
	_check(not hud._rage_motion().has("flash"), "fill: the flash ends after %.2f s" % Hud.RAGE_FLASH_SECONDS)
	var beats: Array[float] = []
	for step in 6:
		hud._advance_rage(Hud.RAGE_BEAT_SECONDS / 6.0)
		beats.append(float(hud._rage_motion().get("beat", -1.0)))
	_check(beats.min() >= 0.0 and beats.max() - beats.min() > 0.5, "full: the glow beats (%s)" % str(beats))

	# Spending Pow: the arc runs back to 0, the lost part stays pale and fades, the glow stops.
	_check(state.use_rage(), "spend: Pow can be used at 100")
	arena._refresh_hud()
	hud._advance_rage(Hud.RAGE_TWEEN * 0.5)
	motion = hud._rage_motion()
	_check(hud.rage_shown > 0.0 and hud.rage_shown < 50.0, "spend: the arc runs down (%.1f)" % hud.rage_shown)
	_check(is_equal_approx(float(motion.get("trail", 0.0)), 100.0), "spend: the pale arc keeps the lost 100")
	_check(not motion.has("beat"), "spend: the full glow stops once the arc leaves 100")
	hud._advance_rage(Hud.RAGE_TRAIL_SECONDS)
	_check(is_zero_approx(hud.rage_shown), "spend: the dial lands on 0")
	_check(hud._rage_motion().is_empty(), "spend: the pale arc has faded")

	# Seat change: the dial shows the new seat's Rage at once.
	state.rage[1 - seat] = 70
	hud.active_seat = 1 - seat
	hud._set_rage_target(float(state.rage[1 - seat]), true)
	_check(is_equal_approx(hud.rage_shown, 70.0) and hud._rage_motion().is_empty(), "seat change: the dial snaps to 70")

	# The real clock runs it too.
	hud.set_process(true)
	hud._set_rage_target(20.0, false)
	await _frames(30)
	_check(is_equal_approx(hud.rage_shown, 20.0), "clock: _process runs the dial to 20 (%.1f)" % hud.rage_shown)

	arena.queue_free()
	await _frames(2)
	_finish(1 if failed else 0)


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: the Rage dial runs to new values, flashes when full, beats while full and fades what Pow spends (DDTank41 DanderBar)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
