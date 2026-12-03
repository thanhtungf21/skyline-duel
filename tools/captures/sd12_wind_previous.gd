extends SceneTree

## Capture scenario: second turn, so the wind block shows the previous wind. Run with tools/capture-script.sh.
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena = load("res://battle/skyport.tscn").instantiate()
	root.add_child(arena)
	for i in 4:
		await process_frame
	arena.match_state._pass_turn(1 - arena.match_state.active)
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
