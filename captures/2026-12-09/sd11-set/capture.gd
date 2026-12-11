extends SceneTree

## Draft capture: three Sets over a base look that differs from every Set (NY cap, bob hair,
## purple glasses), front and prone. Args: output PNG path.
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 540), Color("#9fd3f0"))
		for cell in cells:
			cell.front.draw(self, cell.at, 1.0, 26.0, 4.2, {"front": true, "hide_shadow": true})
			cell.side.draw(self, cell.at + Vector2(0, 150), 1.0, 45.0, 2.4, {})
			draw_string(ThemeDB.fallback_font, cell.at + Vector2(-110, 200), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 220, 16, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	var sets := [["Không Set", ""], ["Set Phi công", "outfit_male_pilot"],
		["Set Thuyền trưởng", "outfit_male_captain"], ["Set Trinh sát", "outfit_male_scout"]]
	for index in range(sets.size()):
		var gear := Catalog.clothing_parts("shirt_pilot")
		gear.merge({"hat": "hat_cloud_cap", "hair": "hair_bob", "glasses": "glasses_purple",
			"weapon": "weapon_cannon"})
		if not sets[index][1].is_empty():
			gear.outfit = sets[index][1]
		var side := BattleRig.new(gear, Color.WHITE)
		side.advance_ground(0.01, true, 0.0)
		sheet.cells.append({"front": Rig.new(gear, Color.WHITE), "side": side,
			"at": Vector2(120 + index * 240, 270), "label": sets[index][0]})
	root.size = Vector2i(960, 540)
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
