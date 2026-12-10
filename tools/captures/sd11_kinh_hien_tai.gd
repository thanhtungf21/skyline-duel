extends SceneTree

## Capture scenario (docs/workflow/screenshots.md), SD-11 MB-14: the three wearable glasses as they are
## drawn today on the model B head (atlas crops laid from ear to eye, ProfileArt.GLASSES and
## FRONT_GLASSES). Reference for the MB-14 brief. Writes three images:
##   mb14-kinh-hien-tai-chi-tiet.png  large side frames (right, left, crying), under the Pilot cap,
##                                    on the female head, and the front portrait, one row per glasses
##   mb14-kinh-hien-tai-960.png       battle scale 1.0 on the 960×540 canvas
##   mb14-kinh-hien-tai-640.png       the same canvas stretched to a 640×360 window
## Run with tools/capture-script.sh res://tools/captures/sd11_kinh_hien_tai.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

const GLASSES := [["Kính Tròn", "glasses_round"], ["Kính Lam", "glasses_lam"], ["Kính Dạ Hội", "glasses_gala"]]
# Label, facing, event ("", "heavy"), seconds since the event, extra loadout keys.
const STATES := [
	["Nhìn phải", 1.0, "", 0.0, {}],
	["Nhìn trái", -1.0, "", 0.0, {}],
	["Khóc · 30 ms", 1.0, "heavy", 0.03, {}],
	["Mũ Phi công", 1.0, "", 0.0, {"hat": "hat_aviator"}],
	["Đầu nữ", 1.0, "", 0.0, {"frame": "female", "hair": ""}],
]

var out_dir := ""


class Sheet extends Node2D:
	var size := Vector2(1920, 1080)
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			cell.rig.draw(self, feet, cell.facing, cell.angle, cell.scale, cell.options)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-cell.label_width / 2.0, cell.label_y),
				cell.label, HORIZONTAL_ALIGNMENT_CENTER, cell.label_width, cell.font, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS

	sheet.size = Vector2(1920, 1080)
	for row in range(GLASSES.size()):
		for column in range(STATES.size()):
			var state: Array = STATES[column]
			sheet.cells.append(_side_cell(_gear(GLASSES[row][1], state[4]), state,
				Vector2(150 + column * 300, 310 + row * 345), 3.2,
				"%s · %s" % [GLASSES[row][0], state[0]], 13, 280))
		sheet.cells.append(_front_cell(_gear(GLASSES[row][1], {}), Vector2(1720, 330 + row * 345), 6.0,
			"%s · chính diện" % GLASSES[row][0], 13))
	await _shoot(Vector2i(1920, 1080), Vector2i(1920, 1080), sheet, "mb14-kinh-hien-tai-chi-tiet.png")

	sheet.size = Vector2(960, 540)
	sheet.cells.clear()
	var lineup := []
	for glasses: Array in GLASSES:
		lineup.append([glasses[0], _gear(glasses[1], {})])
		lineup.append([glasses[0] + " · nữ", _gear(glasses[1], {"frame": "female", "hair": ""})])
	for index in range(lineup.size()):
		var x := 80.0 + index * 160.0
		for side in range(2):
			var facing := 1.0 if side == 0 else -1.0
			sheet.cells.append(_side_cell(lineup[index][1], ["", facing, "", 0.0],
				Vector2(x, 150 + side * 110), 1.0, lineup[index][0] if side == 0 else "", 9, 150))
		sheet.cells.append(_front_cell(lineup[index][1], Vector2(x, 470), 2.43, "", 9))
	await _shoot(Vector2i(960, 540), Vector2i(960, 540), sheet, "mb14-kinh-hien-tai-960.png")
	await _shoot(Vector2i(640, 360), Vector2i(960, 540), sheet, "mb14-kinh-hien-tai-640.png")
	quit()


func _gear(glasses: String, extra: Dictionary) -> Dictionary:
	var gear := {"shirt": "shirt_pilot", "pants": "piece_outfit_male_pilot_pants",
		"boots": "piece_outfit_male_pilot_boots", "hat": "", "hair": "hair_short", "glasses": glasses,
		"weapon": "weapon_cannon"}
	gear.merge(extra, true)
	return gear


func _side_cell(gear: Dictionary, state: Array, feet: Vector2, scale: float, label: String,
		font: int, width: float) -> Dictionary:
	var rig := BattleRig.new(gear, Color.WHITE)
	if state[2] == "heavy":
		rig.play_hit(true, -1.0, state[1])
	var elapsed: float = state[3]
	var steps := maxi(1, roundi(elapsed / 0.01))
	for step in range(steps):
		rig.advance_ground(elapsed / steps, true, 0.0)
	return {"rig": rig, "feet": feet, "facing": state[1], "angle": 45.0, "scale": scale, "options": {},
		"label": label, "label_y": 14.0 + scale * 4.0, "label_width": width, "font": font}


func _front_cell(gear: Dictionary, feet: Vector2, scale: float, label: String, font: int) -> Dictionary:
	return {"rig": Rig.new(gear, Color.WHITE), "feet": feet, "facing": 1.0, "angle": 26.0, "scale": scale,
		"options": {"front": true, "hide_shadow": true}, "label": label, "label_y": 16.0,
		"label_width": 240.0, "font": font}


func _shoot(window: Vector2i, canvas: Vector2i, sheet: Sheet, name: String) -> void:
	root.content_scale_size = canvas
	root.size = window
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join(name)
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
