extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Expected a PNG output path.")
		quit(2)
		return
	var sheet: Node2D = load("res://tools/avatar_sheet.gd").new()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(sheet.SIZE)
	root.add_child(sheet)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(args[0])
	if error != OK:
		push_error("Could not save %s: %s" % [args[0], error_string(error)])
		quit(1)
		return
	print("Saved ", args[0])
	quit()
