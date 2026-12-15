extends SceneTree

const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	for page in ["person", "bag"]:
		lobby.player_menu.open(page)
		for size in SIZES:
			root.size = size
			for frame in 12:
				await process_frame
			await RenderingServer.frame_post_draw
			var path := "%s/trang-%s-%d.png" % [out_dir, page, size.x]
			root.get_texture().get_image().save_png(path)
			print("Saved ", path)
		lobby.player_menu.close_page()
	quit()
