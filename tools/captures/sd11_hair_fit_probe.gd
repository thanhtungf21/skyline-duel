extends SceneTree

## Temporary comparison of isolated concepts against the unchanged side mannequin.
const NAMES := ["bob-side-isolated.png", "swept-side-isolated.png"]
const DIR := "res://captures/2026-12-05/sd11-toc-mu-gioi-tinh/"


class Preview extends Node2D:
	var hairs: Array[Texture2D] = []
	var base: Texture2D

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1920, 1080), Color("#c8d9e6"))
		for index in range(hairs.size()):
			var at := Vector2(40 + index * 940, 90)
			draw_texture_rect(base, Rect2(at, Vector2(887.4, 878.4)), false)
			# Per-item trial placements in mannequin coordinates; not production anchors.
			var offset: Vector2 = [Vector2(75, 65), Vector2(115, 70)][index]
			var scale_factor: float = [1.08, 1.02][index]
			draw_texture_rect(hairs[index], Rect2(at + offset * 0.6,
				hairs[index].get_size() * scale_factor * 0.6), false)
			draw_string(ThemeDB.fallback_font, at + Vector2(0, -16), NAMES[index])


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var preview := Preview.new()
	var base_image := Image.new()
	if base_image.load(ProjectSettings.globalize_path("res://art/equipment/body/chuan/fit/head_side.png")) != OK:
		push_error("Unable to load mannequin")
		quit(1)
		return
	preview.base = ImageTexture.create_from_image(base_image)
	for filename: String in NAMES:
		var file := Image.new()
		var err := file.load(ProjectSettings.globalize_path(DIR + filename))
		if err != OK:
			push_error("Unable to load %s: %s" % [filename, err])
			quit(1)
			return
		preview.hairs.append(ImageTexture.create_from_image(file))
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	root.add_child(preview)
	await process_frame
	await RenderingServer.frame_post_draw
	var out_dir := OS.get_cmdline_user_args()[0]
	var path := out_dir.path_join("hair-fit-probe.png")
	var result := root.get_texture().get_image().save_png(path)
	print("Saved ", path)
	quit(result)
