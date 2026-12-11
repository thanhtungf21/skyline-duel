extends SceneTree

const FOLDER = "res://captures/2026-12-07/sanh-ban-do/out/ingame/"
const STATES := {
	"-thuong": Vector2(-1, -1),
	"": Vector2(477, 183),
	"-hover-ben-khi-cau": Vector2(787, 183),
	"-hover-tui": Vector2(757, 497),
	"-hover-nhiem-vu": Vector2(918, 120),
}


func _initialize() -> void:
	call_deferred("capture")


func capture() -> void:
	var scene: PackedScene = load(FOLDER + "preview.tscn")
	if scene == null:
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var preview := scene.instantiate()
	viewport.add_child(preview)
	if not "buildings" in preview or preview.buildings.size() != 9:
		push_error("Preview did not load nine buildings")
		quit(1)
		return
	var expected := {"-thuong": "", "": "arena", "-hover-ben-khi-cau": "airship_dock",
		"-hover-tui": "bag", "-hover-nhiem-vu": "quest"}
	for building in preview.buildings:
		preview.hover_at(building["tag"].get_center())
		if preview.hovered != building["id"] or not preview.tooltip.has_area():
			push_error("Missing hover card for %s (focus %s, %s, %s px)" % [building["id"], preview.hovered, preview.card_text, preview.text_width(preview.card_text, 14) + 18])
			quit(1)
			return
	for width: int in [960, 640]:
		# Same path as the game's canvas_items stretch: fonts rasterise at the final pixel size.
		viewport.size = Vector2i(width, width * 9 / 16)
		viewport.size_2d_override = Vector2i(960, 540)
		viewport.size_2d_override_stretch = true
		for state: String in STATES:
			preview.hover_at(STATES[state])
			await process_frame
			await RenderingServer.frame_post_draw
			print(width, state, " hovered=", preview.hovered, " tooltip=", preview.tooltip)
			if preview.hovered != expected[state] or (state in ["", "-hover-ben-khi-cau", "-hover-nhiem-vu"] and not preview.tooltip.has_area()):
				push_error("No tooltip in " + state)
				quit(1)
				return
			var image := viewport.get_texture().get_image()
			var error := image.save_png(FOLDER + "chup-%d%s.png" % [width, state])
			if error != OK:
				push_error("Could not save capture: " + error_string(error))
				quit(1)
				return
	quit()
