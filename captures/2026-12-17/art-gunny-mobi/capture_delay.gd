extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		push_error("Expected a scene path and a PNG output path.")
		quit(2)
		return

	root.size = Vector2i(960, 540)
	var error := change_scene_to_file(args[0])
	if error != OK:
		push_error("Could not load %s: %s" % [args[0], error_string(error)])
		quit(1)
		return
	await scene_changed
	await create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Godot did not render a frame.")
		quit(1)
		return

	error = image.save_png(args[1])
	if error != OK:
		push_error("Could not save %s: %s" % [args[1], error_string(error)])
		quit(1)
		return
	print("Saved ", args[1])
	quit()
