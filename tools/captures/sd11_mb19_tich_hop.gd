extends SceneTree
## MB-19 tích hợp: dải khung tay vẽ bằng BattleRig thật (Búa Minotaur, Boomerang, Lu Gạch, Pháo, Sấm Sét, Lựu Đạn), Phi công nam, nữ
## và Nhẫn Giả Gió, Thường và Pow. Thêm một tờ cỡ thật 960 và 640.
## Chạy: tools/capture-script.sh res://tools/captures/sd11_mb19_tich_hop.gd captures/<ngày>/mb19-tich-hop
const Rig = preload("res://equipment/battle_avatar.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")

const SIZE := Vector2i(1920, 1080)
const ZOOM := 2.0
const WEAPONS := {"minotaur": "weapon_minotaur", "boomerang": "weapon_boomerang", "brick": "weapon_brick", "cannon": "weapon_cannon", "lightning": "weapon_lightning",
	"grenade": "weapon_grenade"}
const NAMES := {"minotaur": "Búa Minotaur", "boomerang": "Boomerang", "brick": "Lu Gạch", "cannon": "Pháo", "lightning": "Sấm Sét", "grenade": "Lựu Đạn"}
const OUTFITS := [[{"outfit": "outfit_male_pilot"}, "Phi công nam", 1.0],
	[{"outfit": "outfit_male_pilot", "frame": "female"}, "Phi công nữ", -1.0],
	[{"outfit": "outfit_male_wind_ninja"}, "Nhẫn Giả Gió", 1.0]]
## Khung chụp: pha (draw tính từ lúc bắt đầu tích lực, fire từ lúc thả), thời điểm, nhãn.
const STEPS := [["draw", 0.06, "Rút"], ["draw", 0.17, "Ngắm"], ["draw", 0.245, "Lấy đà 1"],
	["draw", 0.6, "Lấy đà 2 · giữ"], ["fire", 0.01, "Nhả 1"], ["fire", 0.05, "Nhả 2"],
	["fire", 0.10, "Theo đà"], ["fire", 0.20, "Thu 1"], ["fire", 0.30, "Thu 2"]]
const SHOT_STEPS := [["draw", 0.06, "Rút"], ["draw", 0.6, "Ngắm · giữ"], ["fire", 0.01, "Giật 1"],
	["fire", 0.03, "Giật 2"], ["fire", 0.06, "Giữ"], ["fire", 0.12, "Thu 1"], ["fire", 0.22, "Thu 2"]]

var stage: SubViewport
var board: Board
var out_dir := ""


class Board extends Node2D:
	var cells: Array[Dictionary] = []
	var captions: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE) / scale), Color("#1d3040"))
		for caption: Dictionary in captions:
			draw_set_transform(caption.at, 0.0, Vector2.ONE / scale.x)
			draw_string(FONT, Vector2.ZERO, caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, caption.size,
				Color("#fff4da"))
			draw_set_transform_matrix(Transform2D.IDENTITY)
		for cell: Dictionary in cells:
			draw_line(cell.feet + Vector2(-34, 0), cell.feet + Vector2(34, 0), Color("#48616b"), 0.5)
			var rig: Rig = cell.rig
			rig.draw(self, cell.feet, cell.facing, 45.0, 1.0, cell.options)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = ProjectSettings.globalize_path(args[0] if not args.is_empty() else "res://captures/mb19-tich-hop")
	DirAccess.make_dir_recursive_absolute(out_dir)
	stage = SubViewport.new()
	stage.size = SIZE
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	board = Board.new()
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stage.add_child(board)
	for id: String in WEAPONS:
		for pow_shot: bool in [false, true]:
			await _strip(id, pow_shot)
	await _actual_size()
	quit(0)


func _rig(outfit: Dictionary, weapon: String, step: Array, pow_shot: bool) -> Dictionary:
	var loadout := outfit.duplicate()
	loadout.weapon = WEAPONS[weapon]
	var rig := Rig.new(loadout, Color.WHITE)
	var timing: Vector3 = rig._timing(weapon)
	var charging: bool = step[0] == "draw"
	if charging:
		rig._charge_age = step[1]
		rig._draw_time = minf(step[1], timing.x)
		rig._fire = 99.0
	else:
		rig._pow_held = pow_shot
		rig._fire = step[1]
		rig._fire_angle = 45.0
	return {"rig": rig, "options": {"charging": charging, "charge": 0.5 if charging else 0.0, "pow": pow_shot}}


func _strip(id: String, pow_shot: bool) -> void:
	board.scale = Vector2.ONE * ZOOM
	board.cells.clear()
	board.captions.clear()
	var steps: Array = STEPS if id not in ["lightning", "grenade"] else SHOT_STEPS
	var title := "MB-19 tích hợp · %s · %s · BattleRig ×2" % [NAMES[id], "Pow" if pow_shot else "Thường"]
	_caption(Vector2(14, 22), title, 26)
	for column in steps.size():
		var step: Array = steps[column]
		_caption(Vector2(26 + column * 102, 50), step[2], 17)
		_caption(Vector2(26 + column * 102, 62), "%s %d ms" % ["tích" if step[0] == "draw" else "thả",
			roundi(step[1] * 1000)], 13)
	for row in OUTFITS.size():
		var outfit: Array = OUTFITS[row]
		_caption(Vector2(14, 92 + row * 150), outfit[1], 15)
		for column in steps.size():
			var cell := _rig(outfit[0], id, steps[column], pow_shot)
			cell.feet = Vector2(62 + column * 102, 205 + row * 150)
			cell.facing = outfit[2]
			board.cells.append(cell)
	await _save("nhip-%s-%s.png" % [id, "pow" if pow_shot else "thuong"])


func _actual_size() -> void:
	for grid: int in [960, 640]:
		board.scale = Vector2.ONE * grid / 960.0
		board.cells.clear()
		board.captions.clear()
		_caption(Vector2(14, 24), "Cỡ thật %d · Lu Gạch, Pháo, Sấm Sét · Phi công phải, nữ trái" % grid, 20)
		var row := 0
		for id: String in WEAPONS:
			var steps: Array = STEPS if id not in ["lightning", "grenade"] else SHOT_STEPS
			for column in steps.size():
				for side in 2:
					var cell := _rig(OUTFITS[side][0], id, steps[column], false)
					cell.feet = Vector2(50 + column * 100 + side * 50, 110 + row * 150)
					cell.facing = OUTFITS[side][2]
					board.cells.append(cell)
			row += 1
		stage.size = Vector2i(grid, roundi(grid * 9.0 / 16.0))
		await _save("co-that-%d.png" % grid)
		stage.size = SIZE


func _caption(at: Vector2, text: String, size: int) -> void:
	board.captions.append({"at": at, "text": text, "size": size})


func _save(name: String) -> void:
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := stage.get_texture().get_image()
	image.save_png(out_dir.path_join(name))
	print("Đã ghi ", name)
