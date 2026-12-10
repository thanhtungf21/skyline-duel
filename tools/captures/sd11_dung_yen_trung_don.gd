extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the battle idle loop (head shake, blinks) and the
## hit reaction (pain, crying) on the lying rig, for model B (Pilot) and the authored atlas (Courier).
## Times are written out so the same script also captures the version before MB-16.
## Run: tools/capture-script.sh res://tools/captures/sd11_dung_yen_trung_don.gd [output-dir]
const BattleRig = preload("res://equipment/battle_avatar.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

const GEAR := [
	["Phi công B", {"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"}],
	["Đưa thư", {"outfit": "outfit_female_courier", "weapon": "weapon_fruit"}],
]
# Label, options, event, seconds since the event, idle time (seconds into the loop).
const STATES := [
	["Đứng yên", {}, "", 0.0, 0.2],
	["Lắc đầu 0,76 s", {}, "", 0.0, 0.76],
	["Lắc đầu 1,08 s", {}, "", 0.0, 1.08],
	["Nháy mắt", {}, "", 0.0, 2.45],
	["Thấp máu", {"low_health": true}, "", 0.0, 0.4],
	["Trúng nặng 30 ms", {}, "heavy", 0.03, 0.0],
	["Bạo kích 30 ms", {}, "crit", 0.03, 0.0],
	["Khóc 0,8 s", {}, "heavy", 0.8, 0.0],
]
# Positions are in the project's 960×540 canvas; the window stretches it.
const CELL := Vector2(240, 128)
const SCALE := 2.2

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			draw_line(feet + Vector2(-90, 0), feet + Vector2(90, 0), Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, 1.0, 45.0, SCALE, cell.options)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-110, 14), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 220, 10, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	for row in range(GEAR.size()):
		for column in range(STATES.size()):
			var state: Array = STATES[column]
			var feet := Vector2((column % 4 + 0.5) * CELL.x, (row * 2 + column / 4) * CELL.y + 100)
			sheet.cells.append(_cell(GEAR[row][1], state, feet, "%s · %s" % [GEAR[row][0], state[0]]))
	for size in SIZES:
		root.size = size
		sheet.queue_redraw()
		for frame in range(4):
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/sd11-dung-yen-trung-don-%d.png" % [out_dir, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	quit()


func _cell(gear: Dictionary, state: Array, feet: Vector2, label: String) -> Dictionary:
	var rig := BattleRig.new(gear, Color.WHITE)
	match state[2]:
		"heavy": rig.play_hit(true, -1.0, 1.0)
		"crit": rig.play_hit(true, -1.0, 1.0, true)
	var elapsed: float = state[3]
	var steps := maxi(1, roundi(elapsed / 0.01))
	for step in range(steps):
		rig.advance_ground(elapsed / steps, true, 0.0)
	rig.time = state[4]
	return {"rig": rig, "feet": feet, "options": state[1], "label": label}
