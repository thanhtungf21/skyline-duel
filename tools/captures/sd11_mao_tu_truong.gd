extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): Mào Tù Trưởng with the cut hair under its band and
## the rounded HUD portrait mask (approved 2026-12-10). Writes:
##   sd11-mao-toc.png             four hairstyles under the headdress, side and front
##   sd11-mao-hud-960.png / -640  the match HUD with P1 in the headdress and P2 in the NY cap
## Run with tools/capture-script.sh res://tools/captures/sd11_mao_tu_truong.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

const HAIRS := [["Ngắn", "hair_short"], ["Nâu cúp", "hair_bob"], ["Vuốt", "hair_swept"],
	["Rối", "hair_tousled"]]

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1920, 540), Color("#9fd3f0"))
		for cell in cells:
			if cell.front:
				cell.rig.draw(self, cell.feet, 1.0, 26.0, 3.6, {"front": true, "hide_shadow": true})
			else:
				draw_line(cell.feet + Vector2(-70, 0), cell.feet + Vector2(70, 0), Color("#3b5c74"), 1.0)
				cell.rig.draw(self, cell.feet, cell.facing, 45.0, 2.6, {})
			draw_string(ThemeDB.fallback_font, cell.feet + Vector2(-80, 40), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 160, 16, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	for column in range(HAIRS.size()):
		var gear := _gear(HAIRS[column][1], "hat_chieftain")
		var x := 120.0 + column * 470.0
		sheet.cells.append({"rig": BattleRig.new(gear, Color.WHITE), "feet": Vector2(x, 240), "front": false,
			"facing": 1.0, "label": HAIRS[column][0]})
		sheet.cells.append({"rig": BattleRig.new(gear, Color.WHITE), "feet": Vector2(x, 470), "front": false,
			"facing": -1.0, "label": ""})
		sheet.cells.append({"rig": Rig.new(gear, Color.WHITE), "feet": Vector2(x + 260, 470), "front": true,
			"facing": 1.0, "label": "chính diện"})
	await _shoot(Vector2i(1920, 540), Vector2i(1920, 540), "sd11-mao-toc.png")
	sheet.queue_free()

	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([_gear("hair_bob", "hat_chieftain"), _gear("hair_short", "hat_cloud_cap")])
	root.add_child(arena)
	await _shoot(Vector2i(960, 540), Vector2i(960, 540), "sd11-mao-hud-960.png")
	await _shoot(Vector2i(640, 360), Vector2i(960, 540), "sd11-mao-hud-640.png")
	quit()


func _gear(hair: String, hat: String) -> Dictionary:
	return {"shirt": "shirt_pilot", "pants": "piece_outfit_male_pilot_pants",
		"boots": "piece_outfit_male_pilot_boots", "hair": hair, "glasses": "glasses_round",
		"weapon": "weapon_cannon", "hat": hat}


func _shoot(window: Vector2i, canvas: Vector2i, name: String) -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = canvas
	root.size = window
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join(name)
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
