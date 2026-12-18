extends SceneTree

## Capture scenario (docs/workflow/screenshots.md), SD-11 MB-20: sharpness of every in-world sprite.
## Six rigs that mix layers imported with and without mipmaps (ninja body, captain/chieftain/courier
## hats, MB-18 holding frames, weapons) and every illustrated item icon, at play size: the 960×540
## canvas stretched to a 1920×1080 window, as on a 1080p screen. Run once before and once after
## changing the import settings, to compare. Top row holds the weapon, bottom row waits prone. Writes sd11-mb20-do-net.png.
## Run with tools/capture-script.sh res://tools/captures/sd11_mb20_do_net.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")

const ICONS := ["angle_lock", "burn", "lifesteal", "seal", "weaken", "armor_pierce", "damage_10",
	"damage_30", "damage_50", "extra_one", "freeze", "group_heal", "guard", "guided", "heal", "nuclear",
	"rage", "stealth", "teleport", "triple", "wind"]
const ICON_SIZE := 19.0

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []
	var icons: Array[Texture2D] = []

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 540), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			draw_line(feet + Vector2(-30, 0), feet + Vector2(30, 0), Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, cell.facing, 45.0, 1.0, {})
			if cell.label != "":
				draw_string(ThemeDB.fallback_font, feet + Vector2(-70, 22), cell.label,
					HORIZONTAL_ALIGNMENT_CENTER, 140, 10, Color("#122436"))
		for index in range(icons.size()):
			var at := Vector2(40 + index * 42, 470)
			draw_rect(Rect2(at - Vector2(3, 3), Vector2.ONE * (ICON_SIZE + 6)), Color("#1d3040"))
			draw_texture_rect(icons[index], Rect2(at, Vector2.ONE * ICON_SIZE), false)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var lineup := [
		["Phi công · TV", {"outfit": "outfit_male_pilot", "weapon": "weapon_tv"}],
		["Nhẫn Giả Gió · Pháo", {"outfit": "outfit_male_wind_ninja", "weapon": "weapon_cannon"}],
		["Thuyền trưởng · Lựu Đạn", _kit("outfit_male_captain", "hat_captain", "weapon_grenade")],
		["Tù trưởng · Lu Gạch", _kit("outfit_male_pilot", "hat_chieftain", "weapon_brick")],
		["Đưa thư · Kho Đạn", {"outfit": "outfit_male_courier", "weapon": "weapon_arsenal"}],
		["Mũ NY · Sấm Sét", _kit("outfit_male_pilot", "hat_cloud_cap", "weapon_lightning")],
	]
	for index in range(lineup.size()):
		var x := 90.0 + index * 156.0
		for side in range(2):
			var rig := BattleRig.new(lineup[index][1], Color.WHITE)
			if side == 0:
				rig.time = 0.8
				for step in range(30):
					rig.advance_weapon(0.02, true)
			else:
				rig.advance_ground(0.5, true, 0.0)
			sheet.cells.append({"rig": rig, "feet": Vector2(x, 170 + side * 200), "facing": 1.0 - side * 2.0,
				"label": lineup[index][0] if side == 0 else ""})
	for icon in ICONS:
		sheet.icons.append(load("res://art/items/illustrated/%s.png" % icon))
	root.content_scale_size = Vector2i(960, 540)
	root.size = Vector2i(1920, 1080)
	sheet.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join("sd11-mb20-do-net.png")
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
	quit()


func _kit(outfit: String, hat: String, weapon: String) -> Dictionary:
	var shirt: String = {"outfit_male_captain": "shirt_commander", "outfit_male_pilot": "shirt_pilot"}[outfit]
	return {"shirt": shirt, "pants": "piece_%s_pants" % outfit, "boots": "piece_%s_boots" % outfit,
		"hat": hat, "hair": "hair_short", "glasses": "glasses_round", "weapon": weapon}
