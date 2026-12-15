extends SceneTree

## SD-02 gate A (2026-12-15): top HUD after moving the seat tokens in, the previous-wind strip under the arrow
## and the shooter plate with seat colour. Turn 3 so the strip shows; both seats, both wind directions.


func _initialize() -> void:
	call_deferred("_run")


func _save(output: String, name: String, width: int) -> bool:
	root.size = Vector2i(width, width * 9 / 16)
	for frame in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [output, name, width]
	var result := root.get_texture().get_image().save_png(path)
	if result != OK:
		push_error("Could not save %s: %s" % [path, error_string(result)])
		return false
	print("Saved ", path)
	return true


func _settle(arena) -> void:
	for frame in 90:
		await physics_frame
	arena._refresh_hud()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _settle(arena)
	var state = arena.match_state
	state.wind = -0.7
	state.pass_turn()
	await _settle(arena)
	state.wind = 1.4
	state.pass_turn()
	await _settle(arena)
	state.wind = 0.8
	state.aim_ticks = 14 * 60
	arena._refresh_hud()
	var ok := true
	for width in [960, 640]:
		ok = await _save(output, "turn3-p%d" % (state.active + 1), width) and ok
	state.pass_turn()
	await _settle(arena)
	state.wind = -2.1
	state.aim_ticks = 4 * 60
	arena._refresh_hud()
	ok = await _save(output, "turn4-p%d-gap" % (state.active + 1), 960) and ok
	quit(0 if ok else 1)
