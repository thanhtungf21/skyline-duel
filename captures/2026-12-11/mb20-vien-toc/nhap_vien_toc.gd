extends SceneTree

## Capture scenario (docs/workflow/screenshots.md), SD-11 MB-20 bước 2: the five model B hats at play
## size on a 1920×1080 window (960×540 canvas doubled). Top: battle, side view at scale 1.0, holding
## and prone. Bottom: the bag preview, front view at its largest scale (3.88). The Pilot hat was
## already cropped at scale 2 and serves as the reference. The Courier hat is the loose piece (piece_outfit_male_courier_hat): the Courier Set has no model B body yet, so the bag swaps it for the hatless Pilot kit. Writes sd11-mb20-mu.png.
## Run with tools/capture-script.sh res://tools/captures/sd11_mb20_mu.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stage = preload("res://equipment/figure_stage.gd")

const HATS := [["Tóc Vuốt", "", "hair_swept"], ["Tóc Ninja", "", "hair_ninja"], ["Bưu tá", "piece_outfit_male_courier_hat", "hair_swept"],
	["Thuyền trưởng", "hat_captain", "hair_short"], ["Tù trưởng", "hat_chieftain", "hair_short"], ["NY", "hat_cloud_cap", "hair_swept"]]
const BAG_SCALE := 3.88

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 540), Color("#9fd3f0"))
		for cell in cells:
			if cell.stage:
				Stage.draw(self, cell.rig, {"feet": cell.feet, "scale": BAG_SCALE}, 0, {"hide_shadow": true})
			else:
				cell.rig.draw(self, cell.feet, cell.facing, 45.0, 1.0, {})
			if cell.label != "":
				draw_string(ThemeDB.fallback_font, cell.feet + Vector2(-60, 16), cell.label,
					HORIZONTAL_ALIGNMENT_CENTER, 120, 9, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(960, 540)
	root.size = Vector2i(1920, 1080)
	for index in range(HATS.size()):
		var gear := {"shirt": "shirt_pilot", "pants": "piece_outfit_male_pilot_pants",
			"boots": "piece_outfit_male_pilot_boots", "hat": HATS[index][1], "hair": HATS[index][2], "weapon": "weapon_cannon"}
		var x := 80.0 + index * 160.0
		for side in range(2):
			var rig := BattleRig.new(gear, Color.WHITE)
			if side == 0:
				rig.time = 0.8
				for step in range(30):
					rig.advance_weapon(0.02, true)
			else:
				rig.advance_ground(0.5, true, 0.0)
			sheet.cells.append({"stage": false, "rig": rig, "feet": Vector2(x - 45 + side * 90, 90),
				"facing": 1.0 - side * 2.0, "label": HATS[index][0] if side == 0 else ""})
		sheet.cells.append({"stage": true, "rig": Rig.new(Catalog.fitting_look(gear), Color.WHITE),
			"feet": Vector2(x, 520), "label": ""})
	sheet.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join("nhap-vien-toc-mu.png")
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
	quit()
