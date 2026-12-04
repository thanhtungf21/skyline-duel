extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): breath while lying and the hit reaction on the
## battle rig, for the authored side atlas (Pilot) and the layered rig (Courier).
## Run with tools/capture-script.sh res://tools/captures/sd11_tho_va_trung_don.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")

const GEAR := [
	["Phi công · atlas", {"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"}],
	["Đưa thư · ghép lớp", {"outfit": "outfit_female_courier", "weapon": "weapon_fruit"}],
]
# Label, options, event, seconds since the event, breath time (seconds into the cycle).
const STATES := [
	["Hít vào", {}, "", 0.0, 0.8],
	["Thở ra", {}, "", 0.0, 2.4],
	["Thấp máu · hít vào", {"low_health": true}, "", 0.0, 0.4],
	["Trúng nhẹ · 30 ms", {}, "hit", 0.03, 0.0],
	["Trúng nặng · 30 ms", {}, "heavy", 0.03, 0.0],
	["Trúng nặng · 150 ms", {}, "heavy", 0.15, 0.0],
	["Bạo kích · 30 ms", {}, "crit", 0.03, 0.0],
	["Giảm chuyển động · nặng", {}, "heavy_reduced", 0.03, 0.0],
]
# Positions are in the project's 960×540 canvas; the window stretches it.
const CELL := Vector2(240, 132)
const SCALE := 1.25

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(1920, 1080)), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			draw_line(feet + Vector2(-60, 0), feet + Vector2(60, 0), Color("#3b5c74"), 1.0)
			# Reduced motion is shared by every rig, so each cell sets it while it draws.
			BattleRig.reduced_motion = cell.reduced
			cell.rig.draw(self, feet, 1.0, 45.0, cell.scale, cell.options)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-118, 16), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 236, 9, Color("#122436"))
		BattleRig.reduced_motion = false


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
			sheet.cells.append(_cell(GEAR[row][1], state, Vector2((column % 4 + 0.5) * CELL.x,
				(row * 2 + column / 4) * CELL.y + 92), SCALE, "%s · %s" % [GEAR[row][0], state[0]]))
	root.size = Vector2i(1920, 1080)
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/sd11-tho-va-trung-don.png" % out_dir
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
	quit()


func _cell(gear: Dictionary, state: Array, feet: Vector2, scale: float, label: String) -> Dictionary:
	var rig := BattleRig.new(gear, Color.WHITE)
	var event: String = state[2]
	match event:
		"hit": rig.play_hit(false, -1.0, 1.0)
		"heavy", "heavy_reduced": rig.play_hit(true, -1.0, 1.0)
		"crit": rig.play_hit(true, -1.0, 1.0, true)
	var elapsed: float = state[3]
	for step in range(maxi(1, roundi(elapsed / 0.01))):
		rig.advance_ground(elapsed / maxi(1, roundi(elapsed / 0.01)), true, 0.0)
	rig.time = state[4]
	return {"rig": rig, "feet": feet, "scale": scale, "options": state[1], "label": label,
		"reduced": event == "heavy_reduced"}
