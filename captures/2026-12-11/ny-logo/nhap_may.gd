extends SceneTree

## Capture scenario (docs/workflow/screenshots.md), cổng B thay logo mũ NY bằng mây (hat_cloud_cap).
## 1920×1080 window (960×540 canvas doubled). Top: battle, side view (logo not visible there, as a
## check that nothing else moved). Middle: bag preview front view at 3.88 with three hairs. Bottom:
## item icon at 64 and 40 px. Writes nhap-may.png.
## Run with tools/capture-script.sh res://tools/captures/<copy of this>.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stage = preload("res://equipment/figure_stage.gd")

const HAIRS := ["hair_short", "hair_swept", "hair_bob"]
const BAG_SCALE := 3.88

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []
	var icon: Texture2D

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 540), Color("#9fd3f0"))
		for cell in cells:
			if cell.stage:
				Stage.draw(self, cell.rig, {"feet": cell.feet, "scale": BAG_SCALE}, 0, {"hide_shadow": true})
			else:
				cell.rig.draw(self, cell.feet, cell.facing, 45.0, 1.0, {})
		draw_rect(Rect2(780, 60, 72, 72), Color("#26324a"))
		_fit(icon, Rect2(784, 64, 64, 64))
		draw_rect(Rect2(866, 76, 48, 48), Color("#26324a"))
		_fit(icon, Rect2(870, 80, 40, 40))
		draw_string(ThemeDB.fallback_font, Vector2(780, 150), Catalog.item("hat_cloud_cap").get("name", ""),
			HORIZONTAL_ALIGNMENT_LEFT, 160, 11, Color("#122436"))

	func _fit(texture: Texture2D, box: Rect2) -> void:
		var size := texture.get_size() * minf(box.size.x / texture.get_width(), box.size.y / texture.get_height())
		draw_texture_rect(texture, Rect2(box.get_center() - size / 2, size), false)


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
	sheet.icon = Catalog.icon("hat_cloud_cap")
	for index in range(HAIRS.size()):
		var gear := {"shirt": "shirt_pilot", "pants": "piece_outfit_male_pilot_pants",
			"boots": "piece_outfit_male_pilot_boots", "hat": "hat_cloud_cap", "hair": HAIRS[index], "weapon": "weapon_cannon"}
		var x := 120.0 + index * 230.0
		for side in range(2):
			var rig := BattleRig.new(gear, Color.WHITE)
			rig.advance_ground(0.5, true, 0.0)
			sheet.cells.append({"stage": false, "rig": rig, "feet": Vector2(x - 40 + side * 80, 110),
				"facing": 1.0 - side * 2.0})
		sheet.cells.append({"stage": true, "rig": Rig.new(Catalog.fitting_look(gear), Color.WHITE),
			"feet": Vector2(x, 530)})
	sheet.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join("nhap-may.png")
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
	quit()
