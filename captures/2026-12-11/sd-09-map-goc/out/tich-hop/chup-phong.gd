extends SceneTree
## SD-09 tích hợp: chụp Phòng chờ với hàng chọn sân hai hàng (3 + 2) ở Khiêu chiến và Phòng tập, 960 và 640.

const Maps = preload("res://battle/duel_map.gd")
var started := false


func _process(_delta: float) -> bool:
	if not started:
		started = true
		_run()
	return false


func _run() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(960, 540)
	root.min_size = Vector2i.ZERO
	var hub = load("res://ui/hub.tscn").instantiate()
	root.add_child(hub)
	for _frame in 3:
		await process_frame
	for shot in [[2, Maps.Id.SKYTRAIN, "khieu-chien-tau"], [1, Maps.Id.WIND_TEMPLE, "phong-tap-den"]]:
		hub._select_mode(shot[0])
		hub._select_map(shot[1])
		hub.map_buttons[shot[1]].grab_focus()
		for size: Vector2i in [Vector2i(960, 540), Vector2i(640, 360)]:
			root.size = size
			for _frame in 4:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out_dir.path_join("%s-%d.png" % [shot[2], size.x]))
	print("phòng: xong")
	quit()
