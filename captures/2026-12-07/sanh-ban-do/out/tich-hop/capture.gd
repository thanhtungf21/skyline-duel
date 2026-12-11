extends SceneTree
## Renders the integrated lobby (ui/lobby.tscn) at 960×540 and 640×360 through the same
## canvas_items stretch path as the game. States are reached with keyboard focus.

const OUT = "res://captures/2026-12-07/sanh-ban-do/out/tich-hop/"
const STATES := ["thuong", "san-dau", "ben-khi-cau", "tui", "nhiem-vu", "dau-ngay", "nhan-vat", "cua-hang", "xuong"]


func _initialize() -> void:
	call_deferred("capture")


func capture() -> void:
	var viewport := SubViewport.new()
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.size_2d_override = Vector2i(960, 540)
	viewport.size_2d_override_stretch = true
	viewport.size = Vector2i(960, 540)
	root.add_child(viewport)
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	viewport.add_child(lobby)
	# The SubViewport sits in the Xvfb window, so pin the scene to the game's 960×540 frame.
	lobby.set_anchors_preset(Control.PRESET_TOP_LEFT)
	lobby.position = Vector2.ZERO
	lobby.size = Vector2(960, 540)
	await process_frame
	print("lobby size ", lobby.size, " map ", lobby.MAP.get_size())
	for width: int in [960, 640]:
		viewport.size = Vector2i(width, width * 9 / 16)
		for state: String in STATES:
			var target: Control = null
			match state:
				"san-dau": target = lobby.area_buttons.duel
				"ben-khi-cau": target = lobby.area_buttons.airship_dock
				"tui": target = lobby.player_menu.toolbar.bag
				"nhiem-vu": target = lobby.player_menu.side_buttons.quest
				"dau-ngay": target = lobby.quick_duel
			lobby.player_menu.open({"nhan-vat": "person", "cua-hang": "shop", "xuong": "forge"}.get(state, "home"))
			var owner := viewport.gui_get_focus_owner()
			if owner:
				owner.release_focus()
			if target:
				target.grab_focus()
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			viewport.get_texture().get_image().save_png(OUT + "sanh-%d-%s.png" % [width, state])
	quit()
