extends SceneTree
## Bản nháp cổng B Boomerang trên dải ném MB-19 (2026-12-11). Ảnh trong sprite/ (xuat-sprite.py) và
## mục catalog weapon_boomerang bơm lúc chạy, chưa sửa art/ hay catalog. Thông số cầm: moc-cam.json.
## Bay xoay, vệt, quầng Pow, nổ và hố vẽ ngay trong kịch bản này (chưa nối battle_weapon_art.gd).
## Chạy trong worktree nhánh sd-11/boomerang-nem:
##   cp <tệp này> tools/captures/tmp_boomerang.gd
##   tools/capture-script.sh res://tools/captures/tmp_boomerang.gd <đường-dẫn-tuyệt-đối-thư-mục-này> ; xóa tệp tạm
## Biến môi trường PHAN=to|gif|bay để chỉ chụp một phần (mặc định chụp hết).
const Rig = preload("res://equipment/battle_avatar.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const Catalog = preload("res://equipment/catalog.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")

const SIZE := Vector2i(1920, 1080)
const ZOOM := 2.0
const POW_PATH := "res://art/equipment/arsenal/boomerang/boomerang_pow.png"
const OUTFITS := [[{"outfit": "outfit_male_pilot"}, "Phi công nam", 1.0],
	[{"outfit": "outfit_male_pilot", "frame": "female"}, "Phi công nữ", -1.0],
	[{"outfit": "outfit_male_wind_ninja"}, "Nhẫn Giả Gió", 1.0]]
## Khung chụp: pha (draw tính từ lúc bắt đầu tích lực, fire từ lúc thả, rest = nghỉ), thời điểm, nhãn.
const STEPS := [["rest", 0.0, "Nghỉ"], ["draw", 0.06, "Rút"], ["draw", 0.17, "Ngắm"], ["draw", 0.245, "Lấy đà 1"],
	["draw", 0.30, "Bung"], ["draw", 0.38, "Bung"], ["draw", 0.6, "Lấy đà 2 · giữ"], ["fire", 0.01, "Nhả 1"],
	["fire", 0.10, "Theo đà"], ["fire", 0.30, "Thu 2"]]
const GRAVITY := 200.0
const SPEED := 228.0
const LAUNCH := Vector2(21.4, -8.6)

var stage: SubViewport
var board: Board
var out_dir := ""
var moc := {}
var cam := {}
var art := {}


class Board extends Node2D:
	var cells: Array[Dictionary] = []
	var captions: Array[Dictionary] = []
	var extras: Array[Callable] = []
	var ground := false

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE) / scale), Color("#1d3040"))
		for caption: Dictionary in captions:
			draw_set_transform(caption.at, 0.0, Vector2.ONE / scale.x)
			draw_string(FONT, Vector2.ZERO, caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, caption.size,
				Color("#fff4da"))
			draw_set_transform_matrix(Transform2D.IDENTITY)
		for extra in extras:
			extra.call(self, "back")
		for cell: Dictionary in cells:
			if not ground:
				draw_line(cell.feet + Vector2(-34, 0), cell.feet + Vector2(34, 0), Color("#48616b"), 0.5)
			var rig: Rig = cell.rig
			rig.draw(self, cell.feet, cell.facing, 45.0, 1.0, cell.options)
		for extra in extras:
			extra.call(self, "front")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = ProjectSettings.globalize_path(args[0])
	moc = JSON.parse_string(FileAccess.get_file_as_string(out_dir.path_join("sprite/moc.json")))
	cam = JSON.parse_string(FileAccess.get_file_as_string(out_dir.path_join("moc-cam.json")))
	stage = SubViewport.new()
	stage.size = SIZE
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	board = Board.new()
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	stage.add_child(board)
	_inject()
	var part := OS.get_environment("PHAN")
	if part in ["", "to"]:
		for pow_shot: bool in [false, true]:
			await _strip(pow_shot)
		await _actual_size()
	if part in ["", "gif"]:
		await _hand_gif()
	if part == "thu":
		await _try_angles()
	if part in ["", "bay"]:
		await _flight_sheet()
		await _flight_gif()
	quit(0)


func _texture(name: String) -> ImageTexture:
	var image := Image.load_from_file(out_dir.path_join("sprite/%s.png" % name))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


## Mục weapon_boomerang (số liệu theo brief A2) và ảnh nạp vào bộ đệm, chỉ trong bộ nhớ.
func _inject() -> void:
	for name in ["boomerang", "boomerang_pow", "vet_thuong", "vet_pow"]:
		art[name] = _texture(name)
	for state in ["thuong", "pow"]:
		art["no_" + state] = []
		for index in 4:
			art["no_" + state].append(_texture("no_%s_%d" % [state, index]))
	var normal: Dictionary = moc.boomerang
	var power: Dictionary = moc.boomerang_pow
	var sheet := AtlasTexture.new()
	sheet.atlas = art.boomerang
	sheet.region = Rect2(Vector2.ZERO, art.boomerang.get_size())
	sheet.filter_clip = true
	Catalog._textures["weapon_boomerang"] = sheet
	HandLayer._textures[POW_PATH] = art.boomerang_pow
	var art_table: Dictionary = Catalog.DATA.data.art
	art_table["weapon_boomerang"] = {"sheet": "boomerang", "region": [0, 0, normal.size[0], normal.size[1]],
		"scale": normal.scale, "anchor": normal.grip, "grip": normal.grip}
	var hand := {"action": "throw", "angle": cam.angle, "back_angle": cam.back_angle, "back_mount": cam.back_mount,
		"over_head": cam.over_head, "pow_morph": true, "pow_assemble": cam.pow_assemble,
		"held_pow": {"texture": POW_PATH, "grip": power.grip, "scale": power.held_scale, "turn": cam.pow_turn}}
	var weapons: Array = Catalog.DATA.data.slots.weapon
	weapons.append({"item_id": "weapon_boomerang", "name": "Boomerang", "kind": "weapon", "slot_type": "weapon",
		"appearance_id": "weapon_boomerang", "weapon_id": "boomerang", "description": "Bản nháp cổng B",
		"attributes": {"attack": 145, "defence": 25, "agility": 145, "luck": 145},
		"combat": {"id": "boomerang", "angles": [20, 65], "damage": 230, "crater": 24, "pow": 1.4, "shots": 1, "pierce": 0},
		"mount": "pack", "tilt": 0.1, "carry_size": normal.length, "special": true,
		"hold": {"launch": "fixed", "hand": hand, "launch_point": [LAUNCH.x, LAUNCH.y]}})
	Catalog._definitions.clear()


func _rig(outfit: Dictionary, step: Array, pow_shot: bool) -> Dictionary:
	var loadout := outfit.duplicate()
	loadout.weapon = "weapon_boomerang"
	var rig := Rig.new(loadout, Color.WHITE)
	var timing: Vector3 = rig._timing("boomerang")
	var charging: bool = step[0] == "draw"
	if charging:
		rig._charge_age = step[1]
		rig._draw_time = minf(step[1], timing.x)
		rig._fire = 99.0
		rig._pow_held = pow_shot
	elif step[0] == "fire":
		rig._pow_held = pow_shot
		rig._fire = step[1]
		rig._fire_angle = 45.0
	else:
		rig._fire = 99.0
	return {"rig": rig, "options": {"charging": charging, "charge": 0.5 if charging else 0.0, "pow": pow_shot}}


func _strip(pow_shot: bool) -> void:
	board.scale = Vector2.ONE * ZOOM
	_clear()
	_caption(Vector2(14, 22), "Boomerang · dải ném MB-19 · %s · BattleRig ×2" % ("Pow" if pow_shot else "Thường"), 26)
	for column in STEPS.size():
		var step: Array = STEPS[column]
		_caption(Vector2(22 + column * 92, 50), step[2], 17)
		if step[0] != "rest":
			_caption(Vector2(22 + column * 92, 62), "%s %d ms" % ["tích" if step[0] == "draw" else "thả",
				roundi(step[1] * 1000)], 13)
	for row in OUTFITS.size():
		var outfit: Array = OUTFITS[row]
		_caption(Vector2(14, 92 + row * 150), outfit[1], 15)
		for column in STEPS.size():
			var cell := _rig(outfit[0], STEPS[column], pow_shot)
			cell.feet = Vector2(56 + column * 92, 205 + row * 150)
			cell.facing = outfit[2]
			board.cells.append(cell)
	await _save("nhip-%s.png" % ("pow" if pow_shot else "thuong"))


func _actual_size() -> void:
	for grid: int in [960, 640]:
		board.scale = Vector2.ONE * grid / 960.0
		_clear()
		_caption(Vector2(14, 24), "Cỡ thật %d · Boomerang · trên Thường, dưới Pow · Phi công phải, nữ trái" % grid, 20)
		for row in 2:
			for column in STEPS.size():
				for side in 2:
					var cell := _rig(OUTFITS[side][0], STEPS[column], row == 1)
					cell.feet = Vector2(40 + column * 92 + side * 44, 110 + row * 150)
					cell.facing = OUTFITS[side][2]
					board.cells.append(cell)
		stage.size = Vector2i(grid, roundi(grid * 9.0 / 16.0))
		await _save("co-that-%d.png" % grid)
		stage.size = SIZE


## GIF cầm và ném 30 fps, 960×540 ×3: tích lực 1,6 s, thả 0,6 s, nghỉ 0,4 s; trên Thường, dưới Pow.
func _hand_gif() -> void:
	board.scale = Vector2.ONE * 3.0
	stage.size = Vector2i(960, 540)
	var frames: Array[Dictionary] = []
	for phase: Array in [["draw", 1.6], ["fire", 0.6], ["rest", 0.4]]:
		var t := 0.0
		while t < phase[1] - 0.001:
			frames.append({"phase": phase[0], "t": t, "span": phase[1]})
			t += 1.0 / 60.0
	var index := 0
	for frame: Dictionary in frames:
		_clear()
		var name: String = {"draw": "Tích lực", "fire": "Thả", "rest": "Nghỉ"}[frame.phase]
		_caption(Vector2(6, 12), "Boomerang · trên Thường · dưới Pow · %s %d ms" % [name, int(frame.t * 1000)], 22)
		for row in 2:
			for col in OUTFITS.size():
				var cell := _rig(OUTFITS[col][0], [frame.phase, frame.t, ""], row == 1)
				cell.feet = Vector2(55 + col * 100, 80 + row * 85)
				cell.facing = OUTFITS[col][2]
				if frame.phase == "draw":
					cell.options.charge = frame.t / frame.span
				board.cells.append(cell)
		await _frame("gif-tay", index)
		index += 1
	stage.size = SIZE
	print("Đã ghi %d khung GIF tay" % index)


## Đạn tại thời điểm t sau khi thả, từ điểm phóng, góc 45°, sang phải (facing 1) hoặc trái.
func _flight_point(feet: Vector2, facing: float, t: float) -> Vector2:
	var start := feet + Vector2(LAUNCH.x * facing, LAUNCH.y)
	var v := Vector2(SPEED * cos(PI / 4) * facing, -SPEED * sin(PI / 4))
	return start + v * t + Vector2(0, 0.5 * GRAVITY * t * t)


func _flight_time(feet: Vector2) -> float:
	var vy := SPEED * sin(PI / 4)
	# Chạm sàn (y = chân) khi đi xuống: LAUNCH.y + (-vy t + g t²/2) = 0.
	return (vy + sqrt(vy * vy + 2.0 * GRAVITY * -LAUNCH.y)) / GRAVITY


## Đạn bay, vệt, quầng Pow, nổ và hố của một phát, vẽ ở lớp "front" (đạn, nổ) và "back" (sàn, hố).
func _shot_drawer(feet: Vector2, facing: float, pow_shot: bool, t: float) -> Callable:
	var land := _flight_time(feet)
	var impact := _flight_point(feet, facing, land)
	impact.y = feet.y
	return func(canvas: CanvasItem, layer: String) -> void:
		if layer == "back":
			var top := feet.y
			canvas.draw_rect(Rect2(Vector2(feet.x - 60 if facing > 0 else impact.x - 60, top),
				Vector2(absf(impact.x - feet.x) + 120, 34)), Color("#2f4a59"))
			canvas.draw_line(Vector2(minf(feet.x, impact.x) - 60, top), Vector2(maxf(feet.x, impact.x) + 60, top),
				Color("#f3c98b"), 1.0)
			if t >= land:
				var crater := PackedVector2Array()
				for i in 25:
					var a := PI * i / 24.0
					crater.append(impact + Vector2(cos(a), sin(a)) * float(cam.crater))
				canvas.draw_colored_polygon(crater, Color("#1d3040"))
				canvas.draw_polyline(crater, Color("#f3c98b"), 1.0, true)
			return
		if t < land:
			_draw_projectile(canvas, feet, facing, pow_shot, t)
		else:
			_draw_blast(canvas, impact, pow_shot, t - land)


func _draw_projectile(canvas: CanvasItem, feet: Vector2, facing: float, pow_shot: bool, t: float) -> void:
	var at := _flight_point(feet, facing, t)
	var key := "boomerang_pow" if pow_shot else "boomerang"
	var info: Dictionary = moc[key]
	var texture: Texture2D = art[key]
	var length: float = info.length
	# Vệt: các điểm 0,12 s trước, mảnh dần về sau.
	var trail := PackedVector2Array()
	var colors := PackedColorArray()
	var tint := Color("#ffd65c") if pow_shot else Color("#ff8ec0")
	for i in 9:
		var back := t - 0.015 * (8 - i)
		if back >= 0.0:
			trail.append(_flight_point(feet, facing, back))
			colors.append(Color(tint, 0.85 * i / 8.0))
	if trail.size() > 1:
		canvas.draw_polyline_colors(trail, colors, 2.4 if pow_shot else 1.4, true)
	if pow_shot:
		var radius: float = length * float(cam.flight.halo_radius)
		canvas.draw_circle(at, radius, Color(cam.flight.halo, 0.1), true, -1.0, true)
		canvas.draw_arc(at, radius, 0.0, TAU, 48, Color(cam.flight.halo, 0.9), 1.2, true)
	var spin: float = float(cam.flight.pow_spin if pow_shot else cam.flight.spin)
	var angle := facing * TAU * spin * t
	var scale: float = length / maxf(texture.get_width(), texture.get_height())
	canvas.draw_set_transform(at, angle, Vector2.ONE * scale * Vector2(facing, 1.0))
	canvas.draw_texture(texture, -texture.get_size() * 0.5)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_blast(canvas: CanvasItem, impact: Vector2, pow_shot: bool, age: float) -> void:
	var state := "pow" if pow_shot else "thuong"
	var times: Array = cam.blast_times[state]
	var index := -1
	for i in 4:
		if age >= float(times[i]) and age < float(times[i + 1]):
			index = i
	if index < 0:
		return
	var texture: Texture2D = art["no_" + state][index]
	var width: float = moc.blast_widths["no_%s_%d" % [state, index]]
	var size := texture.get_size() * width / texture.get_width()
	var alpha := 0.58 if index == 3 else 1.0
	canvas.draw_texture_rect(texture, Rect2(impact - Vector2(size.x * 0.5, size.y * 0.62), size), false,
		Color(1, 1, 1, alpha))


## Tờ đường bay: 8 thời điểm, Thường trên, Pow dưới, nhân vật phải; mốc tâm phóng.
func _flight_sheet() -> void:
	board.scale = Vector2.ONE * 2.0
	board.ground = true
	_clear()
	_caption(Vector2(14, 22), "Boomerang · bay xoay, nổ, hố · trên Thường (2 vòng/s), dưới Pow (4 vòng/s, quầng đứng yên) · ×2", 22)
	var feet := [Vector2(40, 230), Vector2(40, 480)]
	var land := _flight_time(feet[0])
	for row in 2:
		var cell := _rig(OUTFITS[0][0], ["fire", 0.4, ""], row == 1)
		cell.feet = feet[row]
		cell.facing = 1.0
		board.cells.append(cell)
		board.extras.append(_shot_drawer(feet[row], 1.0, row == 1, land + 0.7))
		for t in [0.1, 0.35, 0.6, 0.85, 1.1, 1.35]:
			board.extras.append(_ghost(feet[row], row == 1, t))
		for age in [0.04, 0.15, 0.3, 0.5]:
			board.extras.append(_blast_sample(feet[row], row == 1, land + age, age))
	await _save("bay-no.png")
	board.ground = false


func _ghost(feet: Vector2, pow_shot: bool, t: float) -> Callable:
	return func(canvas: CanvasItem, layer: String) -> void:
		if layer == "front":
			_draw_projectile(canvas, feet, 1.0, pow_shot, t)
			canvas.draw_set_transform(_flight_point(feet, 1.0, t) + Vector2(-8, -20), 0.0, Vector2.ONE * 0.5)
			canvas.draw_string(FONT, Vector2.ZERO, "%d ms" % roundi(t * 1000), HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
				Color("#fff4da"))
			canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Mẫu nổ đặt cạnh nhau dưới sàn để so 4 pha.
func _blast_sample(feet: Vector2, pow_shot: bool, _t: float, age: float) -> Callable:
	var slot := [0.04, 0.15, 0.3, 0.5].find(age)
	var at := feet + Vector2(420 + slot * 110, 0)
	return func(canvas: CanvasItem, layer: String) -> void:
		if layer == "back":
			canvas.draw_rect(Rect2(at + Vector2(-55, 0), Vector2(110, 34)), Color("#2f4a59"))
			canvas.draw_line(at + Vector2(-55, 0), at + Vector2(55, 0), Color("#f3c98b"), 1.0)
		if layer == "front":
			_draw_blast(canvas, at, pow_shot, age)
			canvas.draw_set_transform(at + Vector2(-14, 16), 0.0, Vector2.ONE * 0.5)
			canvas.draw_string(FONT, Vector2.ZERO, "nổ %d ms" % roundi(age * 1000), HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
				Color("#fff4da"))
			canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## GIF trọn phát 30 fps, 960×540 ×2: tích 0,7 s → thả → bay → nổ, nghỉ; trên Thường, dưới Pow.
func _flight_gif() -> void:
	board.scale = Vector2.ONE * 2.0
	board.ground = true
	stage.size = Vector2i(960, 540)
	var feet := [Vector2(30, 118), Vector2(30, 250)]
	var land := _flight_time(feet[0])
	var frames: Array[Dictionary] = []
	var t := 0.0
	while t < 0.7:
		frames.append({"phase": "draw", "t": t})
		t += 1.0 / 30.0
	t = 0.0
	while t < land + 0.9:
		frames.append({"phase": "fire", "t": t})
		t += 1.0 / 30.0
	var index := 0
	for frame: Dictionary in frames:
		_clear()
		_caption(Vector2(6, 12), "Boomerang · trên Thường · dưới Pow · %s %d ms" % [
			"Tích lực" if frame.phase == "draw" else "Thả", int(frame.t * 1000)], 18)
		for row in 2:
			var cell := _rig(OUTFITS[0][0], [frame.phase, frame.t, ""], row == 1)
			cell.feet = feet[row]
			cell.facing = 1.0
			if frame.phase == "draw":
				cell.options.charge = frame.t / 0.7
			board.cells.append(cell)
			board.extras.append(_shot_drawer(feet[row], 1.0, row == 1, frame.t if frame.phase == "fire" else -1.0))
		await _frame("gif-bay", index)
		index += 1
	board.ground = false
	stage.size = SIZE
	print("Đã ghi %d khung GIF bay" % index)


## Thử góc cầm (PHAN=thu, GOC="a,b,c", POW=1): mỗi góc một hàng Ngắm, Lấy đà 2 ở ×4, ghi thu-goc.png.
func _try_angles() -> void:
	var angles := OS.get_environment("GOC").split(",")
	var pow_shot := OS.get_environment("POW") == "1"
	var hand: Dictionary = Catalog.weapon({"weapon": "weapon_boomerang"}).hold.hand
	var sheet := Image.create(1920, 240 * angles.size(), false, Image.FORMAT_RGBA8)
	board.scale = Vector2.ONE * 4.0
	for row in angles.size():
		if pow_shot:
			hand.held_pow.turn = float(angles[row]) - float(hand.angle)
		else:
			hand.angle = float(angles[row])
		_clear()
		_caption(Vector2(4, 10), "góc %s" % angles[row], 20)
		var steps := [["draw", 0.17, ""], ["draw", 0.6, ""], ["fire", 0.01, ""], ["draw", 0.06, ""]]
		for column in steps.size():
			var cell := _rig(OUTFITS[0][0], steps[column], pow_shot)
			cell.feet = Vector2(40 + column * 115, 52)
			cell.facing = 1.0
			board.cells.append(cell)
		board.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		sheet.blit_rect(stage.get_texture().get_image(), Rect2i(0, 0, 1920, 240), Vector2i(0, 240 * row))
	sheet.save_png(out_dir.path_join("thu-goc.png"))


func _clear() -> void:
	board.cells.clear()
	board.captions.clear()
	board.extras.clear()


func _caption(at: Vector2, text: String, size: int) -> void:
	board.captions.append({"at": at, "text": text, "size": size})


func _frame(folder: String, index: int) -> void:
	var dir := out_dir.path_join(folder)
	DirAccess.make_dir_recursive_absolute(dir)
	board.queue_redraw()
	await RenderingServer.frame_post_draw
	stage.get_texture().get_image().save_png(dir.path_join("f%03d.png" % index))


func _save(name: String) -> void:
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	stage.get_texture().get_image().save_png(out_dir.path_join(name))
	print("Đã ghi ", name)
