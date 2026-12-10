extends SceneTree

## Capture scenario (docs/workflow/screenshots.md), SD-11 MB-13: the style B Pilot holding each demo
## weapon on the real battle rig, where held guns turn about the fist (R1) and the arm bends at the
## elbow at its drawn length. Sheet 1, at 960×540 and 640×360: Pháo, Lựu Đạn and Sấm Sét facing right
## and left at 0°, 15°, 45°, 65°, 78°, 90°, with the rules' launch point ringed. Sheet 2: Pháo at 2×,
## aim 15° → 78° every 3°, to show the hold moves without a jump.
## Run with tools/capture-script.sh res://tools/captures/sd11_tay_cam_goc.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")

const ANGLES := [0.0, 15.0, 45.0, 65.0, 78.0, 90.0]
const WEAPONS := ["weapon_cannon", "weapon_grenade", "weapon_lightning"]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			draw_line(feet + Vector2(-40, 0), feet + Vector2(40, 0), Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, cell.facing, cell.angle, cell.scale, {"charging": true, "hide_shadow": true})
			draw_circle(feet + cell.muzzle * Vector2(cell.facing, 1.0) * cell.scale, 1.5 * cell.scale,
				Color("#ffe14d"), false, 1.0)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-60, 10), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 120, 8, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	var row := 0
	for weapon: String in WEAPONS:
		for facing: float in [1.0, -1.0]:
			for column in range(ANGLES.size()):
				var x := 90 + column * 150 + (20 if facing < 0.0 else 0)
				sheet.cells.append(_cell(weapon, facing, ANGLES[column], Vector2(x, 80 + row * 80), 1.0,
					"%s %s · %d°" % [weapon.trim_prefix("weapon_"), "→" if facing > 0.0 else "←", int(ANGLES[column])]))
			row += 1
	for size in SIZES:
		await _save(sheet, size, "sd11-tay-cam-goc-%d.png" % size.x)
	sheet.cells.clear()
	var index := 0
	for angle in range(15, 79, 3):
		sheet.cells.append(_cell("weapon_cannon", 1.0, float(angle),
			Vector2(70 + (index % 8) * 115, 120 + (index / 8) * 160), 2.0, "%d°" % angle))
		index += 1
	await _save(sheet, SIZES[0], "sd11-tay-cam-goc-dai-ngam.png")
	quit()


func _save(sheet: Sheet, size: Vector2i, file: String) -> void:
	root.size = size
	sheet.queue_redraw()
	for frame in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s" % [out_dir, file]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _cell(weapon: String, facing: float, angle: float, feet: Vector2, scale: float, label: String) -> Dictionary:
	var rig := BattleRig.new({"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": weapon}, Color.WHITE)
	rig.time = 0.8
	for step in range(30):
		rig.advance_weapon(0.02, true)
	var hold: Dictionary = Catalog.item(weapon).get("hold", {})
	var vector: Array = hold.get("muzzle_from_grip", [])
	var muzzle := Rules.hold_muzzle(angle, Vector2(vector[0], vector[1])) if vector.size() == 2 else Rules.MUZZLE_OFFSET
	return {"rig": rig, "feet": feet, "facing": facing, "angle": angle, "scale": scale, "label": label,
		"muzzle": muzzle}
