extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _save(path: String) -> void:
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var out := OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	var room = load("res://ui/hub.tscn").instantiate()
	root.add_child(room)
	await _save(out + "/phong-chon-san-960.png")
	room.queue_free()
	var arena = load("res://battle/rainbow.tscn").instantiate()
	root.add_child(arena)
	for i in 150:
		await process_frame
	for button: Button in arena.find_children("*", "Button", true, false):
		if button.text.begins_with("Admin"):
			button.hide()
	await _save(out + "/tran-cau-vong-960.png")
	quit()
