extends SceneTree

## Capture scenario (docs/workflow/screenshots.md, MB-10): every old shirt and male Set next to the
## Pilot model B body, in the four frames an outfit must cover: lying, crawling, holding a weapon
## and the front portrait. Sheet "tren-b" holds the items drawn through the model B path (atlas
## bodies scaled to B), sheet "ngoai-b" the ones that still fall back to the layered rig.
## Positions are in the project's 960×540 canvas; the window stretches it.
## Run: tools/capture-script.sh res://tools/captures/sd11_ra_trang_phuc_cu.gd [output-dir]
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")

const HEAD := {"hair": "hair_short", "weapon": "weapon_cannon"}
const SHEETS := {
	"tren-b": [
		["Phi công B (chuẩn)", "outfit", "outfit_male_pilot"],
		["Áo Chỉ huy", "shirt", "shirt_commander"],
		["Set Thuyền trưởng (ẩn)", "outfit", "outfit_male_captain"],
		["Áo Dã ngoại", "shirt", "shirt_utility"],
		["Set Trinh sát (ẩn)", "outfit", "outfit_male_scout"],
	],
	"ngoai-b": [
		["Phi công B (chuẩn)", "outfit", "outfit_male_pilot"],
		["Bưu tá Mây · Nam", "outfit", "outfit_male_courier"],
		["Thợ máy · Nam", "outfit", "outfit_male_mechanic"],
		["Áo Giáp vai", "shirt", "shirt_scout"],
		["Áo Chần xanh", "shirt", "shirt_quilt"],
	],
}
const COLUMNS := ["Nằm", "Bò", "Cầm (45°)", "Chính diện"]
const ROW_HEIGHT := 100.0
const SIDE_SCALE := 1.6
const FRONT_SCALE := 2.0

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []
	var labels: Array[Array] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
		for label in labels:
			draw_string(ThemeDB.fallback_font, label[0], label[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
				Color("#122436"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			if cell.side:
				draw_line(feet + Vector2(-75, 0), feet + Vector2(75, 0), Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, 1.0, cell.angle, cell.scale, cell.options)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	root.size = Vector2i(1920, 1080)
	for sheet_name: String in SHEETS:
		sheet.cells.clear()
		sheet.labels.clear()
		for column in range(COLUMNS.size()):
			sheet.labels.append([Vector2(165 + column * 200, 14), COLUMNS[column]])
		var rows: Array = SHEETS[sheet_name]
		for row in range(rows.size()):
			var loadout := _loadout(rows[row][1], rows[row][2])
			var y := 24.0 + (row + 0.8) * ROW_HEIGHT
			sheet.labels.append([Vector2(6, y - 30), rows[row][0]])
			sheet.labels.append([Vector2(6, y - 18), "đường B" if _is_b(loadout) else "rig ghép lớp"])
			for column in range(3):
				sheet.cells.append(_side(loadout, column, Vector2(190 + column * 200, y)))
			sheet.cells.append({"rig": Rig.new(loadout, Color.WHITE), "feet": Vector2(790, y + 2),
				"angle": 0.0, "scale": FRONT_SCALE, "side": false, "options": {}})
		sheet.queue_redraw()
		for frame in range(4):
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/sd11-ra-trang-phuc-cu-%s.png" % [out_dir, sheet_name]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	quit()


func _loadout(slot: String, id: String) -> Dictionary:
	var loadout := HEAD.duplicate()
	if slot == "outfit":
		loadout.outfit = id
	else:
		loadout.merge(Catalog.clothing_parts(id))
	return loadout


func _is_b(loadout: Dictionary) -> bool:
	return not ProfileArt.look(loadout).is_empty()


func _side(loadout: Dictionary, column: int, feet: Vector2) -> Dictionary:
	var rig := BattleRig.new(loadout, Color.WHITE)
	var options := {}
	match column:
		1:
			for step in range(12):
				rig.advance_ground(0.03, true, 2.0)
		2:
			options.charging = true
			for step in range(30):
				rig.advance_weapon(0.02, true)
	rig.time = 0.2
	return {"rig": rig, "feet": feet, "angle": 45.0, "scale": SIDE_SCALE, "side": true,
		"options": options}
