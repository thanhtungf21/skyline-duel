extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	for m in [2, 0]:
		root.size = Vector2i(960, 540)
		var hub: Control = load("res://ui/hub.tscn").instantiate()
		hub.mode = m
		root.add_child(hub)
		for f in 10:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/thu-%d.png" % m)
		hub.queue_free()
		await process_frame
	quit()
