extends "res://captures/2026-12-04/sd07-damage-hat-nhan-xuyen-giap-doi-gio/render-preview.gd"


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	for id: String in ASSET_IDS:
		var texture := _load_preview(id)
		if texture == null:
			quit(1)
			return
		var png := texture.get_image()
		png.clear_mipmaps()
		if png.save_png(output.path_join(id + "-live.png")) != OK:
			quit(1)
			return
		print("Saved ", id)
	quit()
