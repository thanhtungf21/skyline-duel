extends SceneTree
## Quầng sáng Pow (phương án 1, 2026-12-11) trên đầu bò cầm tay P1. Dựa trên b/chup-b.gd.
## Cổng B đầu bò cầm tay P1 (duyệt A 2026-12-11): dải ném Minotaur thường và Pow, cỡ thật 960 và 640,
## khung GIF ném. Ảnh b/dau_bo_cam.png nạp lúc chạy dưới đường dẫn art/ dự kiến, chưa sửa art/ hay catalog.
## Chạy trong worktree nhánh sd-11/minotaur-nem:
##   cp <tệp này> tools/captures/tmp_dau_bo_b.gd
##   tools/capture-script.sh res://tools/captures/tmp_dau_bo_b.gd <đường-dẫn-tuyệt-đối-thư-mục-b> ; xóa tệp tạm
const Rig = preload("res://equipment/battle_avatar.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const Catalog = preload("res://equipment/catalog.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")

const SIZE := Vector2i(1920, 1080)
const ZOOM := 2.0
const WEAPONS := {"minotaur": "weapon_minotaur"}
const NAMES := {"minotaur": "Búa Minotaur"}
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
	_inject()
	for id: String in WEAPONS:
		for pow_shot: bool in [false, true]:
			await _strip(id, pow_shot)
	await _actual_size()
	await _gif_frames()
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
	var steps: Array = STEPS if id != "lightning" else SHOT_STEPS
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
		_caption(Vector2(14, 24), "Cỡ thật %d · Búa Minotaur · trên Thường, dưới Pow · Phi công phải, nữ trái" % grid, 20)
		for row in 2:
			for column in STEPS.size():
				for side in 2:
					var cell := _rig(OUTFITS[side][0], "minotaur", STEPS[column], row == 1)
					cell.feet = Vector2(50 + column * 100 + side * 50, 110 + row * 150)
					cell.facing = OUTFITS[side][2]
					board.cells.append(cell)
		stage.size = Vector2i(grid, roundi(grid * 9.0 / 16.0))
		await _save("co-that-%d.png" % grid)
		stage.size = SIZE


## Nạp b/dau_bo_cam.png và mốc b/moc.json vào held_pow của Minotaur (chỉ trong bộ nhớ).
func _inject() -> void:
	var moc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out_dir.path_join("moc.json")))
	var image := Image.load_from_file(out_dir.path_join("dau_bo_cam.png"))
	image.generate_mipmaps()
	HandLayer._textures[moc.texture] = ImageTexture.create_from_image(image)
	for item: Dictionary in Catalog.DATA.data.slots.weapon:
		if item.item_id == "weapon_minotaur":
			item.hold.hand.held_pow = {"texture": moc.texture, "grip": moc.grip, "scale": moc.scale}


## Khung GIF 30 fps, cỡ 960×540 ×3: tích lực 1,6 s (lực 0 → 1), thả 0,6 s, nghỉ 0,4 s; trên Thường, dưới Pow.
func _gif_frames() -> void:
	var dir := out_dir.path_join("gif")
	DirAccess.make_dir_recursive_absolute(dir)
	board.scale = Vector2.ONE * 3.0
	stage.size = Vector2i(960, 540)
	var index := 0
	for phase: Array in [["draw", 1.6], ["fire", 0.6], ["idle", 0.4]]:
		var t := 0.0
		while t < phase[1]:
			board.cells.clear()
			board.captions.clear()
			var name: String = {"draw": "Tích lực", "fire": "Thả", "idle": "Nghỉ"}[phase[0]]
			_caption(Vector2(6, 12), "Búa Minotaur · trên Thường · dưới Pow · %s %d ms" % [name, int(t * 1000)], 22)
			for row in 2:
				for col in OUTFITS.size():
					var step := ["fire", 99.0, ""] if phase[0] == "idle" else [phase[0], t, ""]
					var cell := _rig(OUTFITS[col][0], "minotaur", step, row == 1)
					cell.feet = Vector2(55 + col * 100, 80 + row * 85)
					cell.facing = OUTFITS[col][2]
					if phase[0] == "draw":
						cell.options.charge = t / phase[1]
					board.cells.append(cell)
			board.queue_redraw()
			await RenderingServer.frame_post_draw
			stage.get_texture().get_image().save_png(dir.path_join("f%03d.png" % index))
			index += 1
			t += 1.0 / 30.0
	stage.size = SIZE
	print("Đã ghi %d khung GIF" % index)


func _caption(at: Vector2, text: String, size: int) -> void:
	board.captions.append({"at": at, "text": text, "size": size})


func _save(name: String) -> void:
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := stage.get_texture().get_image()
	image.save_png(out_dir.path_join(name))
	print("Đã ghi ", name)
