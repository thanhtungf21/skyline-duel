extends SceneTree

const Rules = preload("res://battle/match_rules.gd")

## Capture scenario: third turn, so the opening seat has an earlier wind to compare.
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for i in 4:
		await process_frame
	var state: Rules = arena.match_state
	state.wind = -0.7
	state.pass_turn()
	state.wind = 0.1
	state.pass_turn()
	state.wind = 0.9
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		for i in 8:
			await physics_frame
		await RenderingServer.frame_post_draw
		var path := "%s/14-gio-luot-truoc-%d.png" % [out_dir, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	quit()


func _initialize() -> void:
	call_deferred("_run")
