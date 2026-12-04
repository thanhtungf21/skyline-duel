extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the style B Pilot on the real battle and portrait
## rigs (equipment/style_b_art.gd): lying, crawling, aiming each demo weapon, hit, low health, blink,
## the front portrait, and a kit outside style B that keeps the authored atlas.
## Run with tools/capture-script.sh res://tools/captures/sd11_phi_cong_b.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const PortraitRig = preload("res://equipment/avatar_rig.gd")

const PILOT := {"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"}
const PILOT_CAP := {"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": "weapon_cannon"}
# Label, gear, state.
const CELLS := [
	["Nằm · mũ", PILOT_CAP, "idle"],
	["Nằm · không mũ", PILOT, "idle"],
	["Bò", PILOT_CAP, "crawl"],
	["Chớp mắt", PILOT_CAP, "blink"],
	["Trúng đòn", PILOT_CAP, "hit"],
	["Thấp máu", PILOT_CAP, "low"],
	["Ngắm · Pháo", PILOT_CAP, "aim"],
	["Ngắm · Lựu Đạn", {"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": "weapon_grenade"}, "aim"],
	["Ngắm · Sấm Sét", {"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": "weapon_lightning"}, "aim"],
	["Khởi đầu · kính tròn", {"outfit": "outfit_male_pilot", "hat": "piece_outfit_male_pilot_hat", "glasses": "glasses_round", "weapon": "weapon_cannon"}, "idle"],
	["Kính lam · không mũ", {"outfit": "outfit_male_pilot", "glasses": "glasses_lam", "weapon": "weapon_cannon"}, "idle"],
	["Tóc khác · atlas cũ", {"outfit": "outfit_male_pilot", "hair": "hair_swept", "weapon": "weapon_cannon"}, "idle"],
]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			if not cell.front:
				draw_line(feet + Vector2(-80, 0), feet + Vector2(80, 0), Color("#3b5c74"), 1.0)
			cell.rig.draw(self, feet, 1.0, cell.angle, cell.scale, cell.options)
			draw_string(ThemeDB.fallback_font, feet + Vector2(-80, 12), cell.label,
				HORIZONTAL_ALIGNMENT_CENTER, 160, 8, Color("#122436"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	# Row 1 at battle size; rows 2–3 at 2.2× for detail; front portraits at the bottom.
	for index in range(5):
		sheet.cells.append(_cell(CELLS[index * 2], Vector2(96 + index * 192, 70), 1.0))
	for index in range(CELLS.size()):
		sheet.cells.append(_cell(CELLS[index], Vector2(80 + (index % 6) * 160, 215 + (index / 6) * 140), 2.0))
	var fronts := [["mũ", PILOT_CAP], ["không mũ", PILOT], ["kính tròn", CELLS[9][1]]]
	for index in range(fronts.size()):
		sheet.cells.append({"rig": PortraitRig.new(fronts[index][1], Color.WHITE),
			"feet": Vector2(600 + index * 130, 525), "angle": 26.0, "scale": 1.4,
			"options": {"front": true, "hide_shadow": true}, "front": true,
			"label": "Chính diện · %s" % fronts[index][0]})
	for size in SIZES:
		root.size = size
		sheet.queue_redraw()
		for frame in range(4):
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/sd11-phi-cong-b-%d.png" % [out_dir, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	quit()


func _cell(spec: Array, feet: Vector2, scale: float) -> Dictionary:
	var rig := BattleRig.new(spec[1], Color.WHITE)
	var options := {}
	var angle := 45.0
	rig.time = 0.8
	match spec[2]:
		"crawl":
			for step in range(12):
				rig.advance_ground(0.03, true, 2.5)
		"blink":
			# Step time until the blink window opens.
			var t := 0.0
			while not rig.is_blinking(Color.WHITE) and t < 12.0:
				t += 0.01
				rig.time = t
		"hit":
			rig.play_hit(true, -1.0, 1.0)
			for step in range(3):
				rig.advance_ground(0.01, true, 0.0)
		"low":
			options.low_health = true
		"aim":
			for step in range(30):
				rig.advance_weapon(0.02, true)
			options.charging = true
			angle = 35.0
	return {"rig": rig, "feet": feet, "scale": scale, "options": options, "angle": angle,
		"label": spec[0], "front": false}
