extends SceneTree

## Capture scenario: the atlas bodies (Thuyền trưởng, Trinh sát) and their hats on the style B
## head, side battle view and front portrait, to check the re-anchored placement.
## Run: godot --headless --path . --script res://tools/captures/sd11_model_b_outfits.gd -- <out-dir>
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

const COMBOS := [
	["Thuyền trưởng", {"outfit": "outfit_male_captain", "hat": "piece_outfit_male_captain_hat",
		"glasses": "glasses_round", "weapon": "weapon_cannon"}],
	["Trinh sát", {"outfit": "outfit_male_scout", "hat": "piece_outfit_male_courier_hat",
		"glasses": "glasses_lam", "weapon": "weapon_lightning"}],
	["Phi công (chuẩn)", {"outfit": "outfit_male_pilot", "hat": "hat_aviator",
		"weapon": "weapon_grenade"}],
]

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(1920, 1080)), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			if cell.side:
				draw_line(feet + Vector2(-140, 0), feet + Vector2(140, 0), Color("#3b5c74"), 2.0)
			cell.rig.draw(self, feet, 1.0, cell.angle, cell.scale, {})
			draw_string(ThemeDB.fallback_font, feet + Vector2(-200, 40.0 if cell.side else -260.0),
				cell.label, HORIZONTAL_ALIGNMENT_CENTER, 400, 16, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	for row in range(COMBOS.size()):
		var battle: BattleRig = BattleRig.new(COMBOS[row][1], Color.WHITE)
		sheet.cells.append({"rig": battle, "feet": Vector2(320, 300 + row * 330), "angle": 45.0,
			"scale": 2.0, "side": true, "label": "%s · trận" % COMBOS[row][0]})
		var portrait: Rig = Rig.new(COMBOS[row][1], Color.WHITE)
		sheet.cells.append({"rig": portrait, "feet": Vector2(1050, 900 - row * 300), "angle": 0.0,
			"scale": 26.0, "side": false, "label": "%s · chính diện" % COMBOS[row][0]})
	root.size = Vector2i(1920, 1080)
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/sd11-model-b-outfits.png" % out_dir
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
	quit()
