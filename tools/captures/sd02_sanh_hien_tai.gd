extends SceneTree

## Capture the current lobby (ui/lobby.tscn) at the two reference sizes.
## Run with tools/capture-script.sh res://tools/captures/sd02_sanh_hien_tai.gd [output-dir].
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	root.add_child(load("res://ui/lobby.tscn").instantiate())
	for size in SIZES:
		root.size = size
		for frame in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/sanh-hien-tai-%d.png" % [out_dir, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	quit()
