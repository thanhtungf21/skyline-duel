extends SceneTree

## Record the admin red aim path and the HUD motion (SD-14, SD-02, 2026-12-07) as a PNG frame sequence.
## Run with a fixed frame rate so tweens advance one frame per saved image, however slow the saving is:
##   xvfb-run -a godot --display-driver x11 --audio-driver Dummy --path . --fixed-fps 30 \
##     --script res://tools/captures/hud_motion_record.gd -- <out-dir>
##   ffmpeg -framerate 30 -i <out-dir>/frames/%04d.png -pix_fmt yuv420p <out-dir>/hud-motion.mp4
## Nothing is saved to the profile: the result screen is opened directly, as in sd05_end_match.gd.
const Rules = preload("res://battle/match_rules.gd")
const SIZE := Vector2i(960, 540)
const KEYBOARD := 1 # Arena.ChargeSource.KEYBOARD
var out_dir := ""
var frame_index := 0


func _record(frames: int) -> void:
	for frame in frames:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/frames/%04d.png" % [out_dir, frame_index])
		frame_index += 1


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures/hud-motion")
	DirAccess.make_dir_recursive_absolute(out_dir + "/frames")
	root.size = SIZE
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	arena.match_state.wind = 0.0
	# 1. Turn intro and the "Đến lượt" plate for P1.
	await _record(ceili(arena.intro_remaining * 30.0) + 10)

	# 2. Admin calculation: the red path appears, then follows the angle up and back.
	arena._set_angle(20.0)
	arena._admin_calculate_aim()
	await _record(30)
	var solved: float = arena.angle
	for step in 10:
		arena._set_angle(solved + step + 1.0)
		await _record(3)
	for step in 10:
		arena._set_angle(solved + 9.0 - step)
		await _record(3)
	await _record(15)

	# 3. Charge: the path follows the live power, then the shot lands on P2 and the HP trail holds and catches up.
	var mark: float = arena.hud.power_mark
	arena._start_charge(KEYBOARD)
	while arena.power < mark - 0.004 and arena.charge_source == KEYBOARD:
		await _record(1)
	arena._release_charge(KEYBOARD)
	while arena.match_state.phase != Rules.Phase.AIM:
		await _record(1)
	# 4. Turn change: coloured banner and plate slide for P2.
	await _record(ceili(arena.intro_remaining * 30.0) + 15)

	# 5. Buffs pop in one by one.
	for item in [Rules.Item.DAMAGE_30, Rules.Item.PLUS_ONE]:
		arena._toggle_item(item)
		await _record(12)
	arena._use_skill(Rules.Skill.GUARD)
	await _record(30)

	# 6. Result screen: dim, title, then the cards one after another.
	arena.set_physics_process(false)
	arena.match_state.turn = Rules.MAX_TURNS
	arena.match_state.pass_turn()
	arena._refresh_hud()
	arena.hud.show_rewards(arena.match_state, 0, 1)
	await _record(45)
	print("Saved %d frames in %s/frames" % [frame_index, out_dir])
	quit()


func _initialize() -> void:
	call_deferred("_run")
