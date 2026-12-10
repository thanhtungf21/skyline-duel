extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the captain cap, option F (approved concept
## 2026-12-07), on the style B head. The cap is still hidden from players, so the rigs are given the
## loadout directly. Writes three images:
##   sd11-captain-hat-detail.png  large side frames (facing right/left, firing, hit) and front portraits
##   sd11-captain-hat-960.png     battle scale 1.0 on the 960×540 canvas, next to the Pilot and NY caps
##   sd11-captain-hat-640.png     the same canvas stretched to a 640×360 window
## Run with tools/capture-script.sh res://tools/captures/sd11_captain_hat.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

const HAIRS := [["Tóc ngắn", "hair_short"], ["Nâu cúp", "hair_bob"], ["Rối nâu", "hair_tousled"]]
# Label, facing, event ("", "fire", "heavy"), seconds since the event.
const STATES := [
	["Nhìn phải", 1.0, "", 0.0],
	["Nhìn trái", -1.0, "", 0.0],
	["Bắn · 50 ms", 1.0, "fire", 0.05],
	["Trúng nặng · 30 ms", 1.0, "heavy", 0.03],
	["Trúng nặng, trái · 30 ms", -1.0, "heavy", 0.03],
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

	# 1. Detail sheet, drawn in 1920×1080 pixels.
	sheet.size = Vector2(1920, 1080)
	sheet.cells.clear()
	for row in range(HAIRS.size()):
		var gear := _gear(HAIRS[row][1])
		for column in range(STATES.size()):
			var state: Array = STATES[column]
			sheet.cells.append(_side_cell(gear, state, Vector2(150 + column * 300, 300 + row * 345), 3.2,
				"%s · %s" % [HAIRS[row][0], state[0]], 13, 280))
		sheet.cells.append(_front_cell(gear, Vector2(1720, 320 + row * 345), 6.0,
			"%s · chính diện" % HAIRS[row][0], 13))
	await _shoot(Vector2i(1920, 1080), Vector2i(1920, 1080), sheet, "sd11-captain-hat-detail.png")

	# 2. Play size: the match draws rigs at scale 1.0 on the 960×540 canvas.
	sheet.size = Vector2(960, 540)
	sheet.cells.clear()
	var lineup := [
		["Thuyền trưởng · ngắn", _gear("hair_short")],
		["Thuyền trưởng · Nâu cúp", _gear("hair_bob")],
		["Thuyền trưởng · Rối nâu", _gear("hair_tousled")],
		["Thuyền trưởng · áo Phi công", _gear("hair_short", "shirt_pilot")],
		["Mũ NY (đã duyệt)", _gear("hair_short", "shirt_pilot", "hat_cloud_cap")],
		["Mũ Phi công (đã duyệt)", _gear("hair_short", "shirt_pilot", "hat_aviator")],
	]
	for index in range(lineup.size()):
		var x := 80.0 + index * 160.0
		for side in range(2):
			var facing := 1.0 if side == 0 else -1.0
			sheet.cells.append(_side_cell(lineup[index][1], ["", facing, "", 0.0],
				Vector2(x, 150 + side * 110), 1.0, lineup[index][0] if side == 0 else "", 9, 150))
		sheet.cells.append(_front_cell(lineup[index][1], Vector2(x, 470), 2.43, "", 9))
	await _shoot(Vector2i(960, 540), Vector2i(960, 540), sheet, "sd11-captain-hat-960.png")
	await _shoot(Vector2i(640, 360), Vector2i(960, 540), sheet, "sd11-captain-hat-640.png")
	quit()


# A Set covers the head (ProfileArt.SET_HEADS), so the cap is worn over a full kit instead: shirt,
# pants and boots of one outfit (ProfileArt.kit_index). Chỉ huy is the captain body, Phi công model B.
func _gear(hair: String, shirt := "shirt_commander", hat := "hat_captain") -> Dictionary:
	var outfit: String = {"shirt_commander": "outfit_male_captain", "shirt_pilot": "outfit_male_pilot"}[shirt]
	return {"shirt": shirt, "pants": "piece_%s_pants" % outfit, "boots": "piece_%s_boots" % outfit,
		"hat": hat, "hair": hair, "glasses": "glasses_round", "weapon": "weapon_cannon"}


func _side_cell(gear: Dictionary, state: Array, feet: Vector2, scale: float, label: String,
		font: int, width: float) -> Dictionary:
	var rig := BattleRig.new(gear, Color.WHITE)
	match state[2]:
		"fire": rig.play_fire(45.0)
		"heavy": rig.play_hit(true, -1.0, state[1])
	var elapsed: float = state[3]
	var steps := maxi(1, roundi(elapsed / 0.01))
	for step in range(steps):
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
