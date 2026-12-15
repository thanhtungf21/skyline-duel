extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _shot(name: String) -> void:
	for f in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/" + name + ".png")
	print("Saved ", name)
func _run() -> void:
	root.size = Vector2i(3840, 2160)
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 2
	root.add_child(hub)
	await _shot("kc")
	hub.queue_free()
	await process_frame
	hub = load("res://ui/hub.tscn").instantiate()
	hub.mode = 2
	root.add_child(hub)
	await process_frame
	hub._select_map(1)
	await _shot("kc2")
	quit()
