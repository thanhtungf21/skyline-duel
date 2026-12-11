extends SceneTree

const S = preload("res://ui/player_ui.gd")
const Stones = preload("res://equipment/forge_stones.gd")


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(256, 64)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var sample := Node2D.new()
	sample.draw.connect(func() -> void:
		for index in range(4):
			S.stone(sample, Vector2(32 + 64 * index, 32), 28, Stones.COLORS[index + 1])
	)
	viewport.add_child(sample)
	await process_frame
	await RenderingServer.frame_post_draw
	var path := OS.get_cmdline_user_args()[0]
	var result := viewport.get_texture().get_image().save_png(path)
	quit(result)
