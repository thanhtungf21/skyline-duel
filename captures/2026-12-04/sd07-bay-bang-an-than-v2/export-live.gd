extends "res://captures/2026-12-04/sd07-bay-bang-an-than/render-preview.gd"


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	for index in ITEMS.size():
		var texture := _load_preview(FILES[index])
		if texture == null:
			quit(1)
			return
		var image := texture.get_image()
		image.clear_mipmaps()
		var path := output.path_join(ITEMS[index] + "-live.png")
		if image.save_png(path) != OK:
			push_error("Cannot save " + path)
			quit(1)
			return
		print("Saved ", path)
	quit()
