extends SceneTree
## Bản nháp MB-19. Các PNG đo dùng cùng lớp vẽ và tọa độ với tờ xem.
const StyleB = preload("res://equipment/style_b_art.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const Rules = preload("res://battle/match_rules.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")
const BASE := Vector2i(960, 540)
const DEFAULT_DIR := "res://captures/2026-12-11/mb19-tay-de/out/b"
const OUTFITS := ["mannequin", "pilot", "ninja", "female"]
const NORMAL := ["lightning", "grenade", "cannon", "brick", "boomerang", "minotaur"]
const POW := ["lightning", "grenade", "cannon", "brick-pow", "boomerang-pow", "minotaur-pow"]
const VARIANTS := [
	"lightning", "grenade", "cannon", "brick", "boomerang", "minotaur",
	"brick-pow", "boomerang-pow", "minotaur-pow",
]
const AIMS := [15.0, 45.0, 78.0]
const POWER := {15.0: 0.59, 45.0: 0.26, 78.0: 0.26}
const SLEEVE_CODES := [210, 140, 70]
const SKIN_CODES := [224, 160, 96]

var output_dir := ""
var art := {}
var failed := false
var viewport: SubViewport
var surface: Node2D
var board: Board
var manifest := {"matrix": [], "launch": [], "proportion": [], "timeline": [], "detail": []}
var textures := {}


class Board extends Node2D:
	var data := {}
	var layer := "scene"
	var cells: Array[Dictionary] = []
	var captions: Array[Dictionary] = []

	func _draw() -> void:
		if layer == "scene":
			draw_rect(Rect2(Vector2.ZERO, Vector2(BASE)), Color("#1d3040"))
			for caption in captions:
				draw_string(FONT, caption.at, caption.text, HORIZONTAL_ALIGNMENT_LEFT,
					-1, caption.size, Color("#fff0da"))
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
					_effects(cell, mirror)
					if cell.has("path"):
						_path(cell)
				"actor":
					_avatar(cell, mirror)
				"head":
					_head(cell, mirror)
				"weapon":
					_held(cell, mirror)
				"palm":
					_frame(cell.pose.layers.fist_mask, mirror)
				"sleeve":
					_frame(cell.pose.layers.near_cloth, mirror)
				"gauge":
					_gauge(cell)
				"muzzle":
					draw_circle(mirror * point(cell.weapon.launch_point), 2, Color.WHITE, true, -1, true)
				"shoulder":
					draw_circle(mirror * point(cell.pose.shoulder), 3, Color.WHITE, true, -1, true)

	static func point(value: Array) -> Vector2:
		return Vector2(float(value[0]), float(value[1]))

	func _frame(frame: Dictionary, transform: Transform2D, texture: Texture2D = null) -> void:
		draw_set_transform_matrix(transform)
		draw_texture_rect(frame.texture if texture == null else texture, frame.bounds, false)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _arm(cell: Dictionary, name: String, mirror: Transform2D) -> void:
		if cell.pose.layers.has(name):
			var frame: Dictionary = cell.pose.layers[name]
			_frame(frame, mirror, frame.by_costume[cell.costume])

	func _avatar(cell: Dictionary, mirror: Transform2D) -> void:
		_frame(cell.outfit.body, mirror)
		_arm(cell, "far_cloth", mirror)
		_arm(cell, "far_skin", mirror)
		# The raised hand crosses the cheek for the two windup frames.
		var windup: bool = cell.pose.id.begins_with("lay-da")
		if windup:
			_head(cell, mirror)
		_held(cell, mirror)
		_arm(cell, "near_cloth", mirror)
		_arm(cell, "near_skin", mirror)
		_arm(cell, "fingers", mirror)
		if not windup:
			_head(cell, mirror)

	func _head(cell: Dictionary, mirror: Transform2D) -> void:
		if cell.outfit.head != null:
			_frame(cell.outfit.head, mirror)
		else:
			StyleB.draw_head(self, ProfileArt.battle_space(mirror),
				{"hair": int(cell.outfit.hair), "hat": 0, "glasses": -1, "female": cell.outfit.female},
				Color.WHITE, 0.0, "")

	func _held(cell: Dictionary, mirror: Transform2D) -> void:
		var travel: float = cell.pose.travel
		if travel < 0.0:
			return
		var phase: String = cell.pose.id
		var weapon: Dictionary = cell.weapon
		var sprite: Dictionary = weapon.main
		if weapon.has("folded") and phase in ["rut-1", "rut-2", "rut-3", "ngam", "thu"]:
			sprite = weapon.folded
		if travel < 0.5 and weapon.has("carry"):
			sprite = weapon.carry
		var swivel: float = cell.pose.swivel
		if phase.begins_with("lay-da") and weapon.has("windup"):
			swivel = weapon.windup[int(phase.right(1)) - 1]
		var turn := lerpf(-70.0, float(sprite.angle), travel) + swivel
		var hand := Vector2(-12, -14).lerp(point(cell.pose.grip), travel)
		_sprite(sprite, mirror, hand, turn, point(sprite.grip))

	func _sprite(sprite: Dictionary, mirror: Transform2D, anchor: Vector2,
			degrees: float, grip: Vector2) -> void:
		var transform := Transform2D(deg_to_rad(degrees), Vector2.ONE * float(sprite.scale), 0.0, anchor)
		draw_set_transform_matrix(mirror * transform)
		draw_texture(sprite.texture, -grip)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _effect(name: String, at: Vector2, mirror: Transform2D) -> void:
		_frame(data.effects[name], mirror * Transform2D(0.0, at))

	func _effects(cell: Dictionary, mirror: Transform2D) -> void:
		if cell.has("path"):
			return
		var phase: String = cell.pose.id
		var pow_mode: bool = cell.pow
		var origin := point(cell.weapon.launch_point)
		if phase.begins_with("ban-"):
			var prefix := "grenade" if cell.id == "grenade" else "flash"
			_effect(prefix + ("-pow" if pow_mode else "") + phase.right(2), origin, mirror)
		elif phase.begins_with("lay-da") and pow_mode:
			_effect("pow-halo", point(cell.pose.grip), mirror)
		elif phase.begins_with("nha-"):
			_effect("swing" + phase.right(2), origin, mirror)
			if cell.id.begins_with("minotaur"):
				_effect("minotaur-slash", origin, mirror)
			var second := phase.ends_with("2")
			var offset := Vector2(14, -13) if second else Vector2(9, -7)
			if cell.id == "cannon":
				var heading := Vector2(cell.facing, -0.28)
				WeaponArt.beam_shot(self, "cannon", mirror * (origin + offset), heading, pow_mode, false)
			else:
				var sprite: Dictionary = cell.weapon.projectile
				_sprite(sprite, mirror, origin + offset, 6.0 if second else -9.0, point(sprite.grip))

	func _gauge(cell: Dictionary) -> void:
		if not cell.get("guide", false):
			return
		var feet: Vector2 = cell.feet
		var facing: float = cell.facing
		var center := feet + Vector2(43 * facing, -14)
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
		draw_circle(center, 2, ink, true, -1, true)
		var caption := feet + Vector2(57 * facing, -47)
		draw_rect(Rect2(caption - Vector2(13, 8), Vector2(26, 16)), edge)
		draw_string(FONT, caption + Vector2(-13, 4), "%d°" % int(cell.angle),
			HORIZONTAL_ALIGNMENT_CENTER, 26, 11, ink)

	func _direction(angle: float, facing: float) -> Vector2:
		return Vector2.from_angle(-deg_to_rad(angle)) * Vector2(facing, 1)

	func _path(cell: Dictionary) -> void:
		var points: PackedVector2Array = cell.path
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
		push_error("MB-19 thiếu than-tay.json. Chạy dung-mb19.py b trước.")
		quit(1)
		return
	art = payload
	_load_assets()
	if failed:
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output_dir.path_join("godot/masks"))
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


func _texture(file: String) -> Texture2D:
	if not textures.has(file):
		var image := _image(file)
		if not failed:
			textures[file] = ImageTexture.create_from_image(image)
	return textures.get(file)


func _load_frame(frame: Dictionary) -> void:
	var box: Array = frame.rect
	frame.bounds = Rect2(box[0], box[1], box[2], box[3])
	frame.texture = _texture(frame.file)


func _load_assets() -> void:
	for outfit: Dictionary in art.bodies.values():
		_load_frame(outfit.body)
		if outfit.head != null:
			_load_frame(outfit.head)
	for weapon: Dictionary in art.weapons.values():
		for name in ["main", "folded", "carry", "projectile"]:
			if weapon.has(name):
				weapon[name].texture = _texture(weapon[name].file)
	for frame: Dictionary in art.effects.values():
		_load_frame(frame)
	for sequence: Array in art.frames.values():
		for pose: Dictionary in sequence:
			for name: String in pose.layers:
				var frame: Dictionary = pose.layers[name]
				_load_frame(frame)
				if name != "fist_mask" and not failed:
					_colorize(frame, name.ends_with("_cloth"))


func _colorize(frame: Dictionary, is_cloth: bool) -> void:
	var codes := SLEEVE_CODES if is_cloth else SKIN_CODES
	var image := _image(frame.file)
	frame.by_costume = {}
	if failed:
		return
	# Render PNG in Godot from its three indexed grays. Preserve source alpha.
	var variants := {}
	for costume: String in OUTFITS:
		var colors: Array = art.palettes[costume].cloth if is_cloth else art.palettes[costume].skin
		var key := str(colors)
		if not variants.has(key):
			var output := image.duplicate() as Image
			output.convert(Image.FORMAT_RGBA8)
			var table := {}
			for index in range(codes.size()):
				table[codes[index]] = Color(colors[index])
			for y in range(output.get_height()):
				for x in range(output.get_width()):
					var gray := image.get_pixel(x, y)
					if gray.a8 > 0:
						var paint: Color = table[gray.r8]
						paint.a = gray.a
						output.set_pixel(x, y, paint)
			variants[key] = ImageTexture.create_from_image(output)
		frame.by_costume[costume] = variants[key]


func _new_page(heading: String) -> void:
	board.cells.clear()
	board.captions.clear()
	_caption(Vector2(20, 28), heading, 21)


func _caption(at: Vector2, value: String, size: int) -> void:
	board.captions.append({"at": at, "text": value, "size": size})


func _cell(costume: String, id: String, phase: int, feet: Vector2, facing: float,
		pow_mode := false) -> Dictionary:
	var item: Dictionary = art.weapons[id]
	return {"costume": costume, "outfit": art.bodies[costume], "weapon": item, "id": id,
		"pose": art.frames[item.action][phase], "feet": feet, "facing": facing, "pow": pow_mode}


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


func _pair(point: Vector2) -> Array:
	return [point.x, point.y]


func _box(rect: Rect2, zoom: float) -> Array:
	var start := Vector2i((rect.position * zoom + Vector2(0.0001, 0.0001)).floor())
	var end := Vector2i((rect.end * zoom - Vector2(0.0001, 0.0001)).ceil())
	return [start.x, start.y, end.x, end.y]


func _matrix() -> void:
	for grid: int in [960, 640]:
		var zoom := float(grid) / BASE.x
		for id: String in VARIANTS:
			var weapon: Dictionary = art.weapons[id]
			_new_page("Ngắm · %s · %d×%d" % [weapon.name, grid, roundi(BASE.y * zoom)])
			var cases: Array = []
			for row in range(OUTFITS.size()):
				var costume: String = OUTFITS[row]
				var y := 132 + row * 108
				_caption(Vector2(18, y + 22), art.bodies[costume].name, 15)
				for facing: int in [-1, 1]:
					var start := 0 if facing == -1 else 3
					for col in range(AIMS.size()):
						var x := 108 + 144 * (start + col)
						var feet := Vector2(x, y)
						if row == 0:
							_caption(Vector2(x - 36, 53), "%s · %d°" %
								["Trái" if facing < 0 else "Phải", int(AIMS[col])], 13)
						var cell := _cell(costume, id, 3, feet, facing, id.ends_with("-pow"))
						cell.guide = true
						cell.angle = AIMS[col]
						board.cells.append(cell)
						cases.append({"grid": grid, "weapon": id, "costume": costume, "facing": facing,
							"angle": int(AIMS[col]), "rect": _box(Rect2(Vector2(240 if facing == -1 else 720, y)
								- Vector2(72, 69), Vector2(144, 78)), zoom)})
			var name := "ngam-%d-%s" % [grid, id]
			await _save(name + ".png", grid)
			var display_cells := board.cells.duplicate()
			# For the pixel diff, render every angle at the exact same coordinates.
			var passes := {}
			for angle: float in AIMS:
				board.cells.clear()
				for cell: Dictionary in display_cells:
					if cell.angle == angle:
						var measure_cell := cell.duplicate()
						var at: Vector2 = cell.feet
						at.x = 240 if cell.facing == -1 else 720
						measure_cell.feet = at
						board.cells.append(measure_cell)
				passes[str(int(angle))] = await _passes("%s-%d" % [name, int(angle)], grid,
					["actor", "weapon", "palm", "head", "gauge"])
			manifest.matrix.append({"file": name + ".png", "entries": cases, "angles": passes})


func _details() -> void:
	for grid: int in [960, 640]:
		for id: String in VARIANTS:
			_new_page("Chỗ cầm ×4 · %s · %d" % [art.weapons[id].name, grid])
			for row in range(2):
				for col in range(4):
					var costume: String = OUTFITS[col]
					var facing := 1 if row == 0 else -1
					var x := (100 if facing == 1 else 181) + col * 228
					var feet := Vector2(x, 244 + row * 250)
					_caption(feet + Vector2(-72, 29), "%s · %s" %
						[art.bodies[costume].name, "phải" if facing == 1 else "trái"], 15)
					var cell := _cell(costume, id, 3, feet, facing, id.ends_with("-pow"))
					cell.magnification = 4.0
					board.cells.append(cell)
			var name := "cho-cam-x4-%d-%s.png" % [grid, id]
			await _save(name, grid)
			manifest.detail.append(name)


func _timeline() -> void:
	for grid: int in [960, 640]:
		for facing: int in [-1, 1]:
			for costume: String in OUTFITS:
				for pow_mode: bool in [false, true]:
					_new_page("Dải khung · %s · %s · %s · %d" %
						[art.bodies[costume].name, "Trái" if facing < 0 else "Phải",
							"Pow" if pow_mode else "Thường", grid])
					var ids := POW if pow_mode else NORMAL
					for row in range(ids.size()):
						var id: String = ids[row]
						var y := 107.0 + row * 80.0
						_caption(Vector2(18, y), art.weapons[id].name, 13)
						var sequence: Array = art.frames[art.weapons[id].action]
						for index in range(sequence.size()):
							var feet := Vector2(172.0 + index * 80.0, y)
							var cell := _cell(costume, id, index, feet, facing, pow_mode)
							var duration := int(cell.pose.ms)
							var time := "%d ms" % duration if duration > 0 else "giữ"
							_caption(feet + Vector2(-27, 12), "%s · %s" % [cell.pose.id, time], 10)
							board.cells.append(cell)
					var side := "phai" if facing == 1 else "trai"
					var mode := "pow" if pow_mode else "thuong"
					var name := "nhip-%d-%s-%s-%s.png" % [grid, costume, side, mode]
					await _save(name, grid)
					manifest.timeline.append(name)


func _trajectory(origin: Vector2, facing: int, angle: float) -> PackedVector2Array:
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
			for angle: float in AIMS:
				for group in range(3):
					_new_page("20 bước · %d° · lực %d%% · gió 0 · %s" %
						[int(angle), roundi(POWER[angle] * 100), "Trái" if facing < 0 else "Phải"])
					var entries: Array = []
					for index in range(3):
						var id: String = VARIANTS[group * 3 + index]
						var weapon: Dictionary = art.weapons[id]
						var feet := Vector2(57, 145 + index * 168)
						if angle == 78.0:
							feet = Vector2(84 + index * 288, 298)
						if facing == -1:
							feet.x = BASE.x - feet.x
						var shot: bool = weapon.action == "shot"
						var cell := _cell("pilot", id, 4 if shot else 6, feet, facing, id.ends_with("-pow"))
						var origin := feet + Board.point(weapon.launch_point) * Vector2(facing, 1)
						cell.path = _trajectory(origin, facing, angle)
						board.cells.append(cell)
						_caption(feet + Vector2(-49 * (0 if facing == 1 else 1), 19), weapon.name, 13)
						var points: Array = []
						for sample: Vector2 in cell.path:
							points.append(_pair(sample * zoom))
						entries.append({"grid": grid, "facing": facing, "angle": int(angle), "weapon": id,
							"action": weapon.action, "power": POWER[angle], "feet": _pair(feet * zoom),
							"origin": _pair(origin * zoom), "path": points,
							"marker_rect": _box(Rect2(origin - Vector2(4, 4), Vector2(8, 8)), zoom),
							"held_rect": _box(Rect2(feet - Vector2(48, 45), Vector2(98, 54)), zoom)})
					var name := "bay-%d-%d-%s-%d" % [grid, int(angle), "phai" if facing == 1 else "trai", group+1]
					await _save(name + ".png", grid)
					var passes := await _passes(name, grid, ["weapon", "muzzle"])
					manifest.launch.append({"file": name + ".png", "passes": passes, "entries": entries})


func _proportions() -> void:
	_new_page("Đo lớp tay ở ×12")
	var entries: Array = []
	for index in range(3):
		var feet := Vector2(104 + index * 281, 370)
		var id := "lightning" if index == 0 else "cannon"
		var cell := _cell("pilot", id, 3 if index < 2 else 6, feet, 1)
		cell.magnification = 12.0
		board.cells.append(cell)
		entries.append({"phase": ["shot", "throw", "release"][index], "zoom": 12,
			"feet": _pair(feet), "rect": _box(Rect2(feet - Vector2(12, 168), Vector2(278, 204)), 1.0)})
	var passes := await _passes("do-tay-x12", 960, ["palm", "shoulder", "sleeve"])
	manifest.proportion.append({"passes": passes, "entries": entries})
