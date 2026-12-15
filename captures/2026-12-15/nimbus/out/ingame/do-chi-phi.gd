extends SceneTree
## Isolated canvas probe. Count submissions with only the Nimbus sprites visible.
const Nimbus = preload("./nimbus_nhap.gd")


func _initialize() -> void:
	_measure.call_deferred()


func _measure() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var nimbus := Nimbus.new(out.path_join("texture"))
	var view := SubViewport.new()
	view.size = Vector2i(960, 540)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var canvas := Node2D.new()
	view.add_child(canvas)
	var scenario := {"tier": 1, "count": 0, "scale": 2.0}
	canvas.draw.connect(func() -> void:
		for i in scenario.count:
			var feet := Vector2(115 + i % 4 * 220, 210 + i / 4 * 240)
			nimbus.figure_aura(canvas, feet, scenario.scale, scenario.tier, 0.32, false))
	var observations := []
	for row in [[0, 0, 2.0], [1, 1, 2.0], [2, 1, 2.0], [3, 1, 2.0],
			[1, 8, 2.0], [2, 8, 2.0], [3, 8, 2.0], [3, 1, 4.0]]:
		scenario.merge({"tier": row[0], "count": row[1], "scale": row[2]}, true)
		canvas.queue_redraw()
		for i in 3:
			await process_frame
			await RenderingServer.frame_post_draw
		var draws := view.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		observations.append({"tier": row[0], "avatars": row[1], "scale": row[2], "canvas_draw_calls": draws})
	print(observations)
	var file := FileAccess.open(out.path_join("chi-phi.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(observations, "  "))
	quit()
