extends SceneTree
## MB-19 v2. Tờ xem và mặt nạ đo dùng cùng lớp vẽ và phép biến đổi.
const Rules = preload("res://battle/match_rules.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")
const BASE := Vector2i(960, 540)
const DEFAULT_DIR := "res://captures/2026-12-11/mb19-tay-de/v2/b"
const WEAPONS := ["cannon", "lightning"]
const AIMS := [15, 45, 78]
const POWER := {15: 0.59, 45: 0.26, 78: 0.26}
const PHASE := {
	"chong_cam": "Chống cằm", "ban_rut": "Rút", "ban_ngam": "Ngắm",
	"ban_giat": "Giật", "ban_giu": "Giữ", "nem_rut": "Rút", "nem_ngam": "Ngắm",
	"nem_lay_da_1": "Lấy đà 1", "nem_lay_da_2": "Lấy đà 2",
	"nem_nha": "Nhả", "nem_theo_da": "Theo đà",
}

var output_dir := ""
var art := {}
var failed := false
var viewport: SubViewport
var surface: Node2D
var board: Board
var manifest := {"matrix": [], "launch": [], "proportion": [], "timeline": [], "detail": []}


class Board extends Node2D:
	var data := {}
	var layer := "scene"
	var cells: Array[Dictionary] = []
	var captions: Array[Dictionary] = []

	func _draw() -> void:
		if layer == "scene":
			draw_rect(Rect2(Vector2.ZERO, Vector2(BASE)), Color("#203344"))
			for caption in captions:
				draw_string(FONT, caption.at, caption.text, HORIZONTAL_ALIGNMENT_LEFT,
					-1, caption.size, Color("#ffefda"))
		for cell in cells:
			var feet: Vector2 = cell.feet
			var z: float = cell.get("magnification", 1.0)
			var mirror := Transform2D(Vector2(z * cell.facing, 0), Vector2(0, z), feet)
			match layer:
				"scene":
					if cell.has("path"):
						draw_line(Vector2(0, feet.y), Vector2(BASE.x, feet.y), Color("#48616b"))
					_avatar(cell, mirror)
					_gauge(cell)
					if cell.has("path"):
						_path(cell.path)
					else:
						_effects(cell, mirror)
				"actor":
					_avatar(cell, mirror)
				"head":
					_head(mirror)
				"weapon":
					_held(cell, mirror)
				"palm":
					_frame(cell.arm.layers.palm, mirror)
				"sleeve":
					_frame(cell.arm.layers["gan-vai"], mirror)
				"gauge":
					_gauge(cell)
				"muzzle":
					draw_circle(mirror * point(cell.weapon.launch_point), 2, Color.WHITE)
				"shoulder":
					draw_circle(mirror * point(data.shoulders.gan), 3, Color.WHITE)

	static func point(value: Array) -> Vector2:
		return Vector2(float(value[0]), float(value[1]))

	func _frame(frame: Dictionary, transform: Transform2D) -> void:
		draw_set_transform_matrix(transform)
		draw_texture_rect(frame.texture, frame.bounds, false)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _avatar(cell: Dictionary, mirror: Transform2D) -> void:
		_frame(cell.arm.layers.xa, mirror)
		_frame(data.body, mirror)
		_held(cell, mirror)
		_frame(cell.arm.layers.gan, mirror)
		if cell.pose.travel == 1 and cell.arm.layers.has("ngon"):
			_frame(cell.arm.layers.ngon, mirror)
		_head(mirror)

	func _head(mirror: Transform2D) -> void:
		for frame: Dictionary in data.head:
			_frame(frame, mirror)

	func _held(cell: Dictionary, mirror: Transform2D) -> void:
		var travel: float = cell.pose.travel
		if travel < 0.0:
			return
		var weapon: Dictionary = cell.weapon
		var sprite: Dictionary = weapon.main
		var turn := lerpf(float(weapon.back_angle), float(sprite.angle), travel) + float(cell.pose.swivel)
		var hand := point(weapon.back_mount).lerp(point(cell.pose.grip), travel)
		_sprite(sprite, mirror, hand, turn)

	func _sprite(sprite: Dictionary, mirror: Transform2D, anchor: Vector2, degrees: float) -> void:
		var transform := Transform2D(deg_to_rad(degrees), Vector2.ONE * float(sprite.scale), 0.0, anchor)
		draw_set_transform_matrix(mirror * transform)
		draw_texture(sprite.texture, -point(sprite.grip))
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _effect(name: String, at: Vector2, mirror: Transform2D) -> void:
		_frame(data.effects[name], mirror * Transform2D(0.0, at))

	func _effects(cell: Dictionary, mirror: Transform2D) -> void:
		var effect: String = cell.pose.effect
		var origin := point(cell.weapon.launch_point)
		if effect.begins_with("flash"):
			var id := effect.replace("flash", "flash-pow") if cell.pow else effect
			_effect(id, point(cell.weapon.flash_point), mirror)
		elif effect == "halo" and cell.pow:
			_effect("pow-halo", point(cell.pose.grip), mirror)
		elif effect.begins_with("swing"):
			_effect(effect, origin, mirror)
			var offset: float = cell.pose.effect_offset
			var projectile := origin + Vector2(8 * offset, -5 * offset)
			var lanes := [-2.8, 0.0, 2.8] if cell.pow and offset > 0.0 else [0.0]
			for lane: float in lanes:
				_sprite(cell.weapon.projectile, mirror, projectile + Vector2(0, lane), -12)

	func _gauge(cell: Dictionary) -> void:
		if not cell.has("angle"):
			return
		var feet: Vector2 = cell.feet
		var facing: float = cell.facing
		var center := feet + Vector2(44 * facing, -12)
		var ink := Color("#fdd184")
		var edge := Color("#14202c")
		var rim := Color("#b4d6df")
		var arc := PackedVector2Array()
		for index in range(25):
			arc.append(center + _direction(index * 90.0 / 24.0, facing) * 23)
		draw_polyline(arc, edge, 3, true)
		draw_polyline(arc, rim, 1, true)
		for angle in range(0, 91, 15):
			var direction := _direction(angle, facing)
			draw_line(center + direction * (17 if angle % 45 == 0 else 20),
				center + direction * 23, rim, 1, true)
		var end := center + _direction(cell.angle, facing) * 19
		draw_line(center, end, edge, 4, true)
		draw_line(center, end, ink, 2, true)
		draw_circle(center, 2, ink)

	func _direction(angle: float, facing: float) -> Vector2:
		return Vector2.from_angle(-deg_to_rad(angle)) * Vector2(facing, 1)

	func _path(points: PackedVector2Array) -> void:
		draw_polyline(points, Color("#83e0f1"), 1, true)
		for index in range(1, points.size()):
			draw_circle(points[index], 1.5, Color("#dcf7ff"), true, -1, true)
		draw_circle(points[0], 3.2, Color("#ffd27f"), false, 1.1, true)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output_dir = ProjectSettings.globalize_path(args[0] if not args.is_empty() else DEFAULT_DIR)
	var payload = JSON.parse_string(FileAccess.get_file_as_string(output_dir.path_join("than-tay.json")))
	if not payload is Dictionary:
		push_error("MB-19 thiếu than-tay.json. Chạy dung-v2.py b trước.")
		quit(1)
		return
	art = payload
	_load_assets()
	if failed:
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(output_dir.path_join("godot/masks")) != OK:
		push_error("MB-19 không tạo được thư mục godot/masks")
		quit(1)
		return
	viewport = SubViewport.new()
	viewport.size = BASE
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	surface = Node2D.new()
	viewport.add_child(surface)
	board = Board.new()
	board.data = art
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	surface.add_child(board)
	await _matrix()
	await _details()
	await _timeline()
	await _flight()
	await _proportions()
	var output := FileAccess.open(output_dir.path_join("godot/manifest.json"), FileAccess.WRITE)
	if output == null:
		push_error("MB-19 không ghi được manifest.json")
		quit(1)
		return
	output.store_string(JSON.stringify(manifest, "\t"))
	output.close()
	quit(1 if failed else 0)


func _image(file: String) -> Image:
	var image := Image.load_from_file(output_dir.path_join(file))
	if image == null or image.is_empty():
		push_error("MB-19 thiếu sprite " + file)
		failed = true
	return image


func _load_frame(frame: Dictionary) -> void:
	var image := _image(frame.file)
	if image == null or image.is_empty():
		return
	if frame.has("cloth_mask"):
		var mask := _image(frame.cloth_mask)
		if mask == null or mask.is_empty():
			return
		_colorize(image, mask, frame.alpha_bounds)
	frame.texture = ImageTexture.create_from_image(image)
	if frame.has("rect"):
		var box: Array = frame.rect
		frame.bounds = Rect2(box[0], box[1], box[2], box[3])


func _load_assets() -> void:
	_load_frame(art.body)
	for frame: Dictionary in art.head:
		_load_frame(frame)
	for weapon: Dictionary in art.weapons.values():
		_load_frame(weapon.main)
		_load_frame(weapon.projectile)
	for frame: Dictionary in art.effects.values():
		_load_frame(frame)
	for arm: Dictionary in art.arms.values():
		for frame: Dictionary in arm.layers.values():
			_load_frame(frame)


func _colorize(image: Image, mask: Image, bounds: Array) -> void:
	var base := Color(art.palette.cloth[0])
	var shade := Color(art.palette.cloth[1])
	var edge := Color(art.palette.cloth[2])
	for y in range(int(bounds[1]), int(bounds[3])):
		for x in range(int(bounds[0]), int(bounds[2])):
			var fiber := mask.get_pixel(x, y).a
			var gray := image.get_pixel(x, y)
			if gray.a <= 0.0 or fiber < gray.a * 0.7:
				continue
			var index := gray.r8
			var dyed := edge.lerp(shade, clampf((index - 56.0) / 84.0, 0.0, 1.0))
			if index >= 140:
				dyed = shade.lerp(base, clampf((index - 140.0) / 70.0, 0.0, 1.0))
			dyed.a = gray.a
			image.set_pixel(x, y, dyed)


func _new_page(heading: String) -> void:
	board.cells.clear()
	board.captions.clear()
	_caption(Vector2(20, 28), heading, 21)


func _caption(at: Vector2, value: String, size: int) -> void:
	board.captions.append({"at": at, "text": value, "size": size})


func _cell(id: String, phase: int, feet: Vector2, facing: int, pow_mode := false) -> Dictionary:
	var weapon: Dictionary = art.weapons[id]
	var pose: Dictionary = art.frames[weapon.action][phase]
	return {"weapon": weapon, "pose": pose, "arm": art.arms[pose.id],
		"feet": feet, "facing": facing, "pow": pow_mode}


func _save(name: String, grid: int, layer := "scene") -> void:
	var zoom := float(grid) / BASE.x
	surface.scale = Vector2.ONE * zoom
	viewport.size = Vector2i(grid, roundi(BASE.y * zoom))
	board.layer = layer
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image.save_png(output_dir.path_join("godot").path_join(name)) != OK:
		push_error("MB-19 không ghi được " + name)
		failed = true


func _passes(name: String, grid: int, layers: Array) -> Dictionary:
	var files := {}
	for layer: String in layers:
		var file := "masks/%s-%s.png" % [name, layer]
		await _save(file, grid, layer)
		files[layer] = file
	return files


func _pair(value: Vector2) -> Array:
	return [value.x, value.y]


func _box(rect: Rect2, zoom: float) -> Array:
	var start := Vector2i((rect.position * zoom + Vector2(0.0001, 0.0001)).floor())
	var end := Vector2i((rect.end * zoom - Vector2(0.0001, 0.0001)).ceil())
	return [start.x, start.y, end.x, end.y]


func _matrix() -> void:
	for grid: int in [960, 640]:
		var zoom := float(grid) / BASE.x
		for id: String in WEAPONS:
			_new_page("Ngắm · %s · %d×%d" % [art.weapons[id].name, grid, roundi(BASE.y * zoom)])
			var cases: Array = []
			for facing: int in [-1, 1]:
				var y := 181 if facing == -1 else 329
				_caption(Vector2(31, y - 42), "Trái" if facing == -1 else "Phải", 16)
				for col in range(AIMS.size()):
					var feet := Vector2(238 + 242 * col, y)
					_caption(feet + Vector2(-13, 29), "%d°" % AIMS[col], 15)
					var cell := _cell(id, 2, feet, facing)
					cell.angle = AIMS[col]
					board.cells.append(cell)
					var pivot := Vector2(480, y) + Board.point(cell.pose.grip) * Vector2(facing, 1)
					cases.append({"grid": grid, "weapon": id, "costume": "pilot", "facing": facing,
						"angle": AIMS[col], "rect": _box(Rect2(Vector2(480, y) - Vector2(78, 62),
							Vector2(156, 70)), zoom),
						"grip_rect": _box(Rect2(pivot - Vector2(3, 3), Vector2(6, 6)), zoom)})
			var name := "ngam-%d-%s" % [grid, id]
			await _save(name + ".png", grid)
			var display := board.cells.duplicate()
			var passes := {}
			for angle: int in AIMS:
				board.cells.clear()
				for original: Dictionary in display:
					if original.angle == angle:
						var cell := original.duplicate()
						cell.feet = Vector2(480, original.feet.y)
						board.cells.append(cell)
				passes[str(angle)] = await _passes("%s-%d" % [name, angle], grid,
					["actor", "weapon", "palm", "head", "gauge"])
			manifest.matrix.append({"file": name + ".png", "entries": cases, "angles": passes})


func _details() -> void:
	for grid: int in [960, 640]:
		for id: String in WEAPONS:
			_new_page("Chỗ cầm ×4 · %s · %d" % [art.weapons[id].name, grid])
			for facing: int in [1, -1]:
				var feet := Vector2(230 if facing == 1 else 730, 324)
				_caption(feet + Vector2(-22, 43), "Phải" if facing == 1 else "Trái", 16)
				var cell := _cell(id, 2, feet, facing)
				cell.magnification = 4.0
				board.cells.append(cell)
			var name := "cho-cam-x4-%d-%s.png" % [grid, id]
			await _save(name, grid)
			manifest.detail.append(name)


func _timeline() -> void:
	for grid: int in [960, 640]:
		for facing: int in [-1, 1]:
			for pow_mode: bool in [false, true]:
				_new_page("Dải khung · Phi công · %s · %s · %d" %
					["Trái" if facing == -1 else "Phải", "Pow" if pow_mode else "Thường", grid])
				for row in range(WEAPONS.size()):
					var id: String = WEAPONS[row]
					var y := 200.0 + row * 202.0
					_caption(Vector2(24, y - 68), art.weapons[id].name, 17)
					var sequence: Array = art.frames[art.weapons[id].action]
					var spacing := 880.0 / sequence.size()
					for index in range(sequence.size()):
						var feet := Vector2(40 + spacing * (index + 0.5), y)
						var cell := _cell(id, index, feet, facing, pow_mode)
						var duration: float = cell.pose.ms
						var time := "%s ms" % str(duration) if duration > 0 else "giữ"
						var name: String = PHASE[cell.pose.id]
						if index >= sequence.size() - 2:
							name = "Thu · " + name.to_lower()
						_caption(feet + Vector2(-30, 23), name, 13)
						_caption(feet + Vector2(-30, 41), time, 12)
						board.cells.append(cell)
				var side := "phai" if facing == 1 else "trai"
				var mode := "pow" if pow_mode else "thuong"
				var name := "nhip-%d-pilot-%s-%s.png" % [grid, side, mode]
				await _save(name, grid)
				manifest.timeline.append(name)


func _trajectory(origin: Vector2, facing: int, angle: int) -> PackedVector2Array:
	var velocity := Rules._launch_velocity(angle, Rules.launch_speed(POWER[angle]), facing)
	var position := origin
	var points := PackedVector2Array([position])
	for step in range(20):
		velocity = Rules._flight_velocity(velocity, Vector2(0, Rules.GRAVITY))
		position += velocity * Rules.FLIGHT_STEP
		points.append(position)
	return points


func _flight() -> void:
	for grid: int in [960, 640]:
		var zoom := float(grid) / BASE.x
		for facing: int in [-1, 1]:
			for angle: int in AIMS:
				_new_page("20 bước · %d° · lực %d%% · gió 0 · %s" %
					[angle, roundi(POWER[angle] * 100), "Trái" if facing == -1 else "Phải"])
				var entries: Array = []
				for index in range(WEAPONS.size()):
					var id: String = WEAPONS[index]
					var x := 60.0 if angle < 78 else 195.0
					var feet := Vector2(x, 242 + index * 218)
					if facing == -1:
						feet.x = BASE.x - feet.x
					var shot: bool = art.weapons[id].action == "shot"
					var cell := _cell(id, 3 if shot else 5, feet, facing)
					var origin := feet + Board.point(cell.weapon.launch_point) * Vector2(facing, 1)
					cell.path = _trajectory(origin, facing, angle)
					board.cells.append(cell)
					_caption(feet + Vector2(-38 if facing == -1 else 0, 27), cell.weapon.name, 15)
					var points: Array = []
					for sample: Vector2 in cell.path:
						points.append(_pair(sample * zoom))
					entries.append({"grid": grid, "facing": facing, "angle": angle, "weapon": id,
						"action": cell.weapon.action, "power": POWER[angle], "feet": _pair(feet * zoom),
						"origin": _pair(origin * zoom), "path": points,
						"marker_rect": _box(Rect2(origin - Vector2(4, 4), Vector2(8, 8)), zoom),
						"held_rect": _box(Rect2(feet - Vector2(42, 48), Vector2(84, 54)), zoom)})
				var name := "bay-%d-%d-%s" % [grid, angle, "phai" if facing == 1 else "trai"]
				await _save(name + ".png", grid)
				var passes := await _passes(name, grid, ["weapon", "muzzle"])
				manifest.launch.append({"file": name + ".png", "passes": passes, "entries": entries})


func _proportions() -> void:
	_new_page("Đo lớp tay ở ×12")
	var entries: Array = []
	for index in range(3):
		var feet := Vector2(54 + index * 310, 370)
		var id := "lightning" if index == 0 else "cannon"
		var cell := _cell(id, 2 if index < 2 else 5, feet, 1)
		cell.magnification = 12.0
		board.cells.append(cell)
		entries.append({"phase": ["shot", "throw", "release"][index], "zoom": 12,
			"feet": _pair(feet), "elbow": cell.arm.near_elbow, "grip": cell.arm.near_fist,
			"rect": _box(Rect2(feet - Vector2(15, 165), Vector2(292, 205)), 1.0)})
	var passes := await _passes("do-tay-x12", 960, ["palm", "shoulder", "sleeve"])
	manifest.proportion.append({"passes": passes, "entries": entries})
