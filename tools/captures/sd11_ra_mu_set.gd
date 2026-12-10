extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): review every hat and every Set as drawn in a match.
## Hidden hats are given to the rig directly, so the sheet shows them too. Writes:
##   sd11-ra-mu-chi-tiet.png  each hat on short hair: facing right, left, firing, heavy hit, front
##   sd11-ra-mu-toc.png       each hat on the four hairstyles, facing right
##   sd11-ra-set.png          each Set: facing right, left, firing, crawl, front
##   sd11-ra-mu-960.png / sd11-ra-mu-640.png  hats and Sets at play scale
## Run with tools/capture-script.sh res://tools/captures/sd11_ra_mu_set.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

const HATS := [
	["Không mũ", ""],
	["Phi công (lẻ)", "hat_aviator"],
	["Phi công (mảnh bộ)", "piece_outfit_male_pilot_hat"],
	["Bưu tá (mảnh bộ)", "piece_outfit_male_courier_hat"],
	["Thuyền trưởng · ẩn", "hat_captain"],
	["Mào Tù Trưởng", "hat_chieftain"],
	["NY", "hat_cloud_cap"],
]
const HAIRS := [["Ngắn", "hair_short"], ["Nâu cúp", "hair_bob"], ["Vuốt", "hair_swept"],
	["Rối", "hair_tousled"]]
const SETS := [
	["Set Phi công", "outfit_male_pilot"],
	["Set Thuyền trưởng", "outfit_male_captain"],
	["Set Trinh sát", "outfit_male_scout"],
	["Set Nhẫn Giả Gió", "outfit_male_wind_ninja"],
]
# Label, facing, event ("", "fire", "heavy", "crawl"), seconds since the event.
const STATES := [
	["Phải", 1.0, "", 0.0],
	["Trái", -1.0, "", 0.0],
	["Bắn 50 ms", 1.0, "fire", 0.05],
	["Trúng nặng", 1.0, "heavy", 0.03],
	["Bò", 1.0, "crawl", 0.35],
]

var out_dir := ""


class Sheet extends Node2D:
	var size := Vector2(1920, 1080)
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			if not cell.front:
				draw_line(feet + Vector2(-cell.ground, 0), feet + Vector2(cell.ground, 0), Color("#3b5c74"), 1.0)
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

	# 1. Hats, short hair, five states plus the front portrait.
	sheet.size = Vector2(1920, 1680)
	sheet.cells.clear()
	for row in range(HATS.size()):
		var gear := _gear("hair_short", HATS[row][1])
		var y := 190.0 + row * 225.0
		for column in range(4):
			var state: Array = STATES[column]
			sheet.cells.append(_side_cell(gear, state, Vector2(170 + column * 330, y), 2.6,
				"%s · %s" % [HATS[row][0], state[0]], 13, 300))
		sheet.cells.append(_front_cell(gear, Vector2(1560, y + 10), 4.2, "%s · chính diện" % HATS[row][0], 13))
	await _shoot(Vector2i(1920, 1680), Vector2i(1920, 1680), sheet, "sd11-ra-mu-chi-tiet.png")

	# 2. Hats on each hairstyle.
	sheet.size = Vector2(1920, 1680)
	sheet.cells.clear()
	for row in range(HATS.size()):
		var y := 190.0 + row * 225.0
		for column in range(HAIRS.size()):
			var gear := _gear(HAIRS[column][1], HATS[row][1])
			sheet.cells.append(_side_cell(gear, STATES[0], Vector2(150 + column * 300, y), 2.6,
				"%s · %s" % [HATS[row][0], HAIRS[column][0]], 13, 280))
		sheet.cells.append(_front_cell(_gear("hair_bob", HATS[row][1]), Vector2(1400, y + 10), 4.2,
			"Nâu cúp · chính diện", 13))
		sheet.cells.append(_front_cell(_gear("hair_tousled", HATS[row][1]), Vector2(1720, y + 10), 4.2,
			"Rối · chính diện", 13))
	await _shoot(Vector2i(1920, 1680), Vector2i(1920, 1680), sheet, "sd11-ra-mu-toc.png")

	# 3. Sets: Set over a base look that wears a hat and glasses, to check the Set covers the head.
	sheet.size = Vector2(1920, 1080)
	sheet.cells.clear()
	for row in range(SETS.size()):
		var gear := _gear("hair_tousled", "hat_cloud_cap", SETS[row][1])
		var y := 200.0 + row * 240.0
		for column in range(STATES.size()):
			sheet.cells.append(_side_cell(gear, STATES[column], Vector2(150 + column * 300, y), 2.6,
				"%s · %s" % [SETS[row][0], STATES[column][0]], 13, 290))
		sheet.cells.append(_front_cell(gear, Vector2(1760, y + 10), 4.2, "chính diện", 13))
	await _shoot(Vector2i(1920, 1080), Vector2i(1920, 1080), sheet, "sd11-ra-set.png")

	# 4. Play scale: rigs at 1.0 on the 960×540 canvas.
	sheet.size = Vector2(960, 540)
	sheet.cells.clear()
	var lineup: Array = []
	for hat: Array in HATS.slice(1):
		lineup.append([hat[0], _gear("hair_short", hat[1])])
	for set_entry: Array in SETS:
		lineup.append([set_entry[0], _gear("hair_short", "", set_entry[1])])
	for index in range(lineup.size()):
		var x := 50.0 + (index % 6) * 170.0
		var y := 120.0 + floorf(index / 6.0) * 250.0
		for side in range(2):
			var facing := 1.0 if side == 0 else -1.0
			sheet.cells.append(_side_cell(lineup[index][1], ["", facing, "", 0.0],
				Vector2(x + side * 60.0, y), 1.0, lineup[index][0] if side == 0 else "", 9, 150))
		sheet.cells.append(_front_cell(lineup[index][1], Vector2(x + 30.0, y + 110.0), 1.6, "", 9))
	await _shoot(Vector2i(960, 540), Vector2i(960, 540), sheet, "sd11-ra-mu-960.png")
	await _shoot(Vector2i(640, 360), Vector2i(960, 540), sheet, "sd11-ra-mu-640.png")
	quit()


func _gear(hair: String, hat := "", outfit := "") -> Dictionary:
	var gear := {"shirt": "shirt_pilot", "pants": "piece_outfit_male_pilot_pants",
		"boots": "piece_outfit_male_pilot_boots", "hair": hair, "glasses": "glasses_round",
		"weapon": "weapon_cannon"}
	if not hat.is_empty():
		gear.hat = hat
	if not outfit.is_empty():
		gear.outfit = outfit
	return gear


func _side_cell(gear: Dictionary, state: Array, feet: Vector2, scale: float, label: String,
		font: int, width: float) -> Dictionary:
	var rig := BattleRig.new(gear, Color.WHITE)
	var moving := false
	match state[2]:
		"fire": rig.play_fire(45.0)
		"heavy": rig.play_hit(true, -1.0, state[1])
		"crawl": moving = true
	var elapsed: float = state[3]
	var steps := maxi(1, roundi(elapsed / 0.01))
	for step in range(steps):
		if moving:
			rig.advance_ground(elapsed / steps, true, 30.0 * elapsed / steps)
		else:
			rig.advance_ground(elapsed / steps, true, 0.0)
	return {"rig": rig, "feet": feet, "facing": state[1], "angle": 45.0, "scale": scale, "options": {},
		"front": false, "ground": 30.0 * scale, "label": label, "label_y": 14.0 + scale * 4.0,
		"label_width": width, "font": font}


func _front_cell(gear: Dictionary, feet: Vector2, scale: float, label: String, font: int) -> Dictionary:
	return {"rig": Rig.new(gear, Color.WHITE), "feet": feet, "facing": 1.0, "angle": 26.0, "scale": scale,
		"options": {"front": true, "hide_shadow": true}, "front": true, "ground": 0.0, "label": label,
		"label_y": 16.0, "label_width": 240.0, "font": font}


func _shoot(window: Vector2i, canvas: Vector2i, sheet: Sheet, name: String) -> void:
	root.content_scale_size = canvas
	root.size = window
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join(name)
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
