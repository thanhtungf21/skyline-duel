extends SceneTree
## MB-18 cổng B2. Kịch bản chụp riêng, đọc sprite nháp qua Image.load().
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const StyleB = preload("res://equipment/style_b_art.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Maps = preload("res://battle/duel_map.gd")
const Backdrop = preload("res://battle/wind_temple_art.gd")
const MatchHUD = preload("res://ui/match_hud.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")

const BASE := Vector2i(960, 540)
const SCALE_FACTORS := [1.0, 2.0 / 3.0]
const AIMS := [15.0, 45.0, 78.0]
const LAUNCH_POWER := {15.0: 0.59, 45.0: 0.26, 78.0: 0.26}
const OUTFITS := {"pilot": "outfit_male_pilot", "ninja": "outfit_male_wind_ninja"}
const OUTFIT_NAMES := {"pilot": "Phi công", "ninja": "Nhẫn Giả Gió", "mannequin": "Ma-nơ-canh"}
const DEFAULT_DIR := "res://captures/2026-12-10/mb18-tay-ngan/out/b2"

var out_dir: String
var art: Dictionary
var stage: SubViewport
var surface: Node2D
var board: Board
var backdrop: Node2D
var hud
var manifest := {"matrix": [], "hud": [], "launch": [], "prone": []}
var capture_failed := false
var textures := {}


class Board extends Node2D:
	var cells: Array[Dictionary] = []
	var captions: Array[Dictionary] = []
	var layer := "scene"
	var sheet := true
	var shot := {}

	func _draw() -> void:
		if layer == "scene":
			if sheet:
				draw_rect(Rect2(0, 0, 960, 540), Color("#1d3040"))
			for caption in captions:
				draw_string(FONT, caption.at, caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, caption.size, Color("#fff4da"))
		for cell in cells:
			_draw_cell(cell)
		if layer == "scene" and not shot.is_empty():
			WeaponArt.projectile(self, shot.id, shot.position, shot.velocity)

	func _draw_cell(cell: Dictionary) -> void:
		var feet: Vector2 = cell.feet
		var facing: float = cell.facing
		var mirror := Transform2D(Vector2(facing, 0), Vector2(0, 1), feet)
		match layer:
			"head":
				_frame(cell.zone, mirror)
			"prone-head":
				_head(cell, mirror)
			"prone-body":
				_frame(cell.body, mirror)
			"near", "far":
				_frame(cell.body[layer].mask, mirror)
			"weapon":
				_weapon(cell, mirror)
			"palm":
				_frame(cell.body.palm, mirror)
			"actor":
				_actor(cell, mirror)
			"gauge":
				_gauge(cell)
			"hp":
				_badge(cell, true)
			"muzzle", "mouth", "feet":
				var point := feet
				if layer == "muzzle":
					point = mirror * cell.muzzle
				elif layer == "mouth":
					point = mirror * (_weapon_transform(cell) * (cell.tip - cell.grip))
				# Symmetric subpixel fiducials in separate Godot passes.
				draw_circle(point, 1.35, Color.WHITE, true, -1, true)
			"scene":
				if sheet:
					draw_line(feet + Vector2(-49, 0), feet + Vector2(49, 0), Color("#a5b8c5"), 1)
				if cell.get("current", false):
					if cell.get("rig") != null:
						cell.rig.draw(self, feet, facing, cell.angle, 1.0, {"charging": not cell.get("prone", false),
							"hide_shadow": true, "aiming": not cell.get("prone", false)})
				else:
					_actor(cell, mirror)
					_gauge(cell)
				if cell.get("badge", false):
					_badge(cell, false)
				if cell.has("path"):
					_path(cell)
				if cell.has("label"):
					draw_string(FONT, feet + Vector2(-45, 16), cell.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#fff4da"))

	func _frame(frame: Dictionary, transform: Transform2D) -> void:
		draw_set_transform_matrix(transform)
		draw_texture_rect(frame.texture, frame.bounds, false)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _weapon_transform(cell: Dictionary) -> Transform2D:
		return Transform2D(-deg_to_rad(float(cell.weapon.angle)), Vector2.ONE * float(cell.weapon.scale),
			0.0, cell.fist)

	func _weapon(cell: Dictionary, mirror: Transform2D) -> void:
		var weapon: Dictionary = cell.weapon
		if cell.get("prone", false):
			_frame(weapon.back.ninja if cell.costume == "ninja" else weapon.back.base, mirror)
			return
		draw_set_transform_matrix(mirror * _weapon_transform(cell))
		draw_texture(weapon.texture, -cell.grip)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _actor(cell: Dictionary, mirror: Transform2D) -> void:
		if cell.get("prone", false):
			_weapon(cell, mirror)
		_frame(cell.body, mirror)
		if not cell.get("prone", false):
			_weapon(cell, mirror)
			_frame(cell.body.fingers, mirror)
		_head(cell, mirror)

	func _head(cell: Dictionary, mirror: Transform2D) -> void:
		if cell.body.has("head"):
			_frame(cell.body.head, mirror)
		elif not cell.look.is_empty():
			StyleB.draw_head(self, ProfileArt.battle_space(mirror), cell.look, Color.WHITE, 0.0, "")

	func _badge(cell: Dictionary, white: bool) -> void:
		var at: Vector2 = cell.feet + Vector2(0, -64)
		draw_circle(at, 11, Color.WHITE if white else Color("#17263c"), true, -1, true)
		var rect := Rect2(at + Vector2(-25, 13), Vector2(50, 4))
		draw_rect(rect, Color.WHITE if white else Color("#17263c"))
		if not white:
			draw_rect(Rect2(rect.position, Vector2(42, 4)), Color("#f18492"))
			draw_string(FONT, at + Vector2(-7, 4), cell.get("player", "P1"),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#fff4da"))

	func _gauge(cell: Dictionary) -> void:
		if not cell.get("guide", false):
			return
		var pivot: Vector2 = cell.feet + Vector2(43 * cell.facing, -14) + cell.shift
		var label: Vector2 = cell.feet + Vector2(70 * cell.facing, -45) + cell.shift
		var muted := Color("#abcedc")
		var edge := Color("#152233")
		var ink := Color("#ffc87c") if cell.own else muted
		var arc := PackedVector2Array()
		for index in range(25):
			arc.append(pivot + _direction(index * 90.0 / 24.0, cell.facing) * 23.0)
		draw_polyline(arc, edge, 3.0, true)
		draw_polyline(arc, muted, 1.0, true)
		for degrees in range(0, 91, 15):
			var direction := _direction(degrees, cell.facing)
			draw_line(pivot + direction * (17.0 if degrees % 45 == 0 else 19.5), pivot + direction * 23,
				edge, 2.7, true)
			draw_line(pivot + direction * (17.0 if degrees % 45 == 0 else 19.5), pivot + direction * 23,
				muted, 1.0, true)
		var needle := _direction(cell.angle, cell.facing) * 19.0
		draw_line(pivot, pivot + needle, edge, 4.0, true)
		draw_line(pivot, pivot + needle, ink, 2.0, true)
		draw_circle(pivot, 3.0, edge, true, -1, true)
		draw_circle(pivot, 1.8, ink, true, -1, true)
		var box := StyleBoxFlat.new()
		box.bg_color = Color("#283b53")
		box.border_color = edge
		box.set_border_width_all(1)
		box.set_corner_radius_all(4)
		draw_style_box(box, Rect2(label - Vector2(16, 10), Vector2(32, 20)))
		draw_string(FONT, label + Vector2(-16, 5), "%d°" % roundi(cell.angle),
			HORIZONTAL_ALIGNMENT_CENTER, 32, 14, Color("#fff4da") if cell.own else muted)

	func _direction(angle: float, facing: float) -> Vector2:
		return Vector2.from_angle(-deg_to_rad(angle)) * Vector2(facing, 1)

	func _path(cell: Dictionary) -> void:
		var points := PackedVector2Array()
		for position: Vector2 in cell.path:
			points.append(cell.feet + position)
		var end := Vector2(points[-1].x + 5 * cell.facing, cell.feet.y)
		draw_line(cell.feet - Vector2(52 * cell.facing, 0), end, Color("#a5b8c5"), 1)
		draw_polyline(points, Color("#abcedc"), 1.25, true)
		for index in range(1, points.size()):
			draw_circle(points[index], 1.7 if index % 5 == 0 else 1.0, Color("#abcedc"), true, -1, true)
		draw_circle(points[0], 2.0, Color("#ffc87c"), true, -1, true)
		draw_circle(points[0], 4.0, Color("#152233"), false, 1.0, true)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = ProjectSettings.globalize_path(args[0] if not args.is_empty() else DEFAULT_DIR)
	var data = JSON.parse_string(FileAccess.get_file_as_string(out_dir.path_join("than-cam.json")))
	if not data is Dictionary:
		push_error("MB-18: chạy dung-nhap.py trước; thiếu than-cam.json")
		quit(1)
		return
	art = data
	_load_assets()
	if capture_failed:
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("godot/masks"))
	stage = SubViewport.new()
	stage.size = BASE
	stage.transparent_bg = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	surface = Node2D.new()
	stage.add_child(surface)
	board = Board.new()
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	surface.add_child(board)
	await _capture_matrix()
	await _capture_matrix_x4()
	await _capture_hold_details()
	await _capture_prone()
	await _capture_launch()
	await _capture_hud()
	var output := FileAccess.open(out_dir.path_join("godot/manifest.json"), FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string(JSON.stringify(manifest, "\t"))
	output.close()
	quit(1 if capture_failed else 0)


func _load_assets() -> void:
	_load_frame(art.head_zone)
	_load_frame(art.prone_zone)
	for costume: String in art.bodies:
		for frame: Dictionary in art.bodies[costume].values():
			_load_frame(frame)
			for layer in ["fingers", "palm", "head"]:
				if frame.has(layer):
					_load_frame(frame[layer])
			for key in ["near", "far"]:
				if frame.has(key):
					_load_frame(frame[key].mask)
	for id: String in _weapon_ids():
		var weapon: Dictionary = art.weapons[id]
		weapon.texture = _texture(weapon.file)
		for frame: Dictionary in weapon.back.values():
			_load_frame(frame)


func _load_frame(frame: Dictionary) -> void:
	frame.texture = _texture(frame.file)
	var rect: Array = frame.rect
	frame.bounds = Rect2(float(rect[0]), float(rect[1]), float(rect[2]), float(rect[3]))


func _texture(relative: String) -> ImageTexture:
	if not textures.has(relative):
		var image := Image.load_from_file(out_dir.path_join(relative))
		if image == null or image.is_empty():
			push_error("MB-18: thiếu ảnh " + relative)
			capture_failed = true
			return null
		textures[relative] = ImageTexture.create_from_image(image)
	return textures[relative]


func _vec(value: Array) -> Vector2:
	return Vector2(float(value[0]), float(value[1]))


func _pair(value: Vector2) -> Array:
	return [value.x, value.y]


func _weapon_ids() -> Array:
	var ids: Array = []
	for item_id: String in Catalog.DEMO_WEAPONS:
		ids.append(item_id.trim_prefix("weapon_"))
	return ids


func _cell(costume: String, id: String, feet: Vector2, facing: float, angle: float, guide := true) -> Dictionary:
	var weapon: Dictionary = art.weapons[id]
	var look := {}
	if OUTFITS.has(costume):
		look = _live_rig(costume, id)._profile_look()
		look.hat = 0
	return {"costume": costume, "id": id, "weapon": weapon, "feet": feet, "facing": facing, "angle": angle,
		"body": art.bodies[costume].gun if weapon.gun else art.bodies[costume].throw,
		"look": look, "zone": art.head_zone, "guide": guide, "shift": Vector2.ZERO, "own": true,
		"fist": _vec(weapon.fist), "grip": _vec(weapon.grip), "muzzle": _vec(weapon.muzzle),
		"tip": _vec(weapon.get("tip", [0, 0]))}


func _loadout(costume: String, id: String) -> Dictionary:
	return {"outfit": OUTFITS[costume], "weapon": "weapon_" + id}


func _live_rig(costume: String, id: String) -> Rig:
	var rig := Rig.new(_loadout(costume, id), Color.WHITE)
	rig.hidden = ["hat"]
	rig.time = 0.8
	for step in range(30):
		rig.advance_weapon(0.02, true)
	return rig


func _save(relative: String, zoom: float, layer := "scene", logical_size := BASE) -> Image:
	stage.size = Vector2i(Vector2(logical_size) * zoom + Vector2(0.5, 0.5))
	surface.scale = Vector2.ONE * zoom
	board.layer = layer
	board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if layer == "head" else CanvasItem.TEXTURE_FILTER_LINEAR
	if backdrop != null:
		backdrop.visible = layer == "scene"
	if hud != null:
		hud.visible = layer == "scene"
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := stage.get_texture().get_image()
	if image.save_png(out_dir.path_join("godot").path_join(relative)) != OK:
		push_error("MB-18: không ghi được " + relative)
		capture_failed = true
	return image


func _scaled_rect(rect: Rect2, zoom: float) -> Rect2i:
	var epsilon := Vector2(0.0001, 0.0001)
	var start := Vector2i((rect.position * zoom + epsilon).floor())
	var end := Vector2i((rect.end * zoom - epsilon).ceil())
	return Rect2i(start, end - start)


func _box(rect: Rect2i) -> Array:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]


func _caption(at: Vector2, value: String, size := 15) -> void:
	board.captions.append({"at": at, "text": value, "size": size})


func _capture_matrix() -> void:
	var ids := _weapon_ids()
	for zoom: float in SCALE_FACTORS:
		for costume: String in OUTFIT_NAMES:
			for facing: float in [1.0, -1.0]:
				var name := "cam-%d-%s-%s" % [roundi(960 * zoom), costume, _facing_name(facing)]
				await _matrix_page(name, ids, costume, facing, zoom)


func _facing_name(facing: float) -> String:
	return "phai" if facing > 0 else "trai"


func _matrix_page(name: String, ids: Array, costume: String, facing: float, zoom: float) -> void:
	board.cells.clear()
	board.captions.clear()
	_caption(Vector2(20, 25), OUTFIT_NAMES[costume] + (" · Quay phải" if facing > 0 else " · Quay trái"))
	var has_live := OUTFITS.has(costume)
	if has_live:
		_caption(Vector2(172, 47), "Hiện tại")
	_caption(Vector2(663, 47), "P2 · Cổng B2")
	var rows: Array = []
	for index in ids.size():
		var id: String = ids[index]
		var y := 144.0 + 126.0 * index
		var feet := Vector2(528, y)
		rows.append({"id": id, "feet": feet})
		_caption(Vector2(20, y - 61), art.weapons[id].name, 13)
		var live := _live_rig(costume, id) if has_live else null
		for column in AIMS.size():
			var angle: float = AIMS[column]
			var cell := _cell(costume, id, feet + Vector2(144 * column, 0), facing, angle)
			cell.shift = _fit_guide(cell)
			board.cells.append(cell)
			if has_live:
				board.cells.append({"feet": Vector2(105 + 144 * column, y), "facing": facing,
					"angle": angle, "current": true, "rig": live, "label": "%d°" % int(angle)})
	await _save(name + ".png", zoom)
	await _capture_pose_masks(name, rows, costume, facing, zoom, BASE)


func _capture_matrix_x4() -> void:
	for costume: String in OUTFIT_NAMES:
		for facing: float in [1.0, -1.0]:
			var rows: Array = []
			for id: String in _weapon_ids():
				rows.append({"id": id, "feet": Vector2(72 + 126 * rows.size(), 75)})
			var name := "x4-%s-%s" % [costume, _facing_name(facing)]
			await _capture_pose_masks(name, rows, costume, facing, 4.0, Vector2i(384, 88))


func _capture_pose_masks(name: String, samples: Array, costume: String, facing: float, zoom: float,
		logical_size: Vector2i) -> void:
	# Co-locate each repeat at the same subpixel origin. The guide is
	# rendered in its own pass with no actor, and never drawn in actor passes.
	var layers := ["actor", "head", "weapon", "palm"]
	var include_guide := zoom != 4.0
	if include_guide:
		layers.append("gauge")
	for angle: float in AIMS:
		board.cells.clear()
		var rows: Array = []
		for sample: Dictionary in samples:
			var feet: Vector2 = sample.feet
			var cell := _cell(costume, sample.id, feet, facing, angle, include_guide)
			if include_guide:
				cell.shift = _fit_guide(cell)
			board.cells.append(cell)
			var offset := -105.0 if facing < 0 else -48.0
			var rect := Rect2(feet + Vector2(offset, -84), Vector2(153, 93))
			if not include_guide:
				rect = Rect2(feet - Vector2(57, 68), Vector2(114, 77))
			rows.append({"costume": costume, "weapon": sample.id, "facing": facing, "grid": roundi(960 * zoom),
				"cells": [{"angle": angle, "rect": _box(_scaled_rect(rect, zoom))}]})
		var passes := {}
		for layer: String in layers:
			passes[layer] = "masks/%s-%d-%s.png" % [name, int(angle), layer]
			await _save(passes[layer], zoom, layer, logical_size)
		manifest.matrix.append({"rows": rows, "passes": passes})


func _capture_hold_details() -> void:
	var ids := _weapon_ids()
	for costume: String in OUTFIT_NAMES:
		for facing: float in [1.0, -1.0]:
			board.cells.clear()
			board.captions.clear()
			for index in ids.size():
				var feet := Vector2(64 + 127 * index, 71)
				var id: String = ids[index]
				var cell := _cell(costume, id, feet, facing, 45.0, false)
				cell.label = art.weapons[id].name
				board.cells.append(cell)
			var name := "tay-%s-%s" % [costume, "phai" if facing > 0 else "trai"]
			var image := await _save("masks/%s-nguon-x3.png" % name, 3.0, "scene", Vector2i(390, 94))
			for cell in board.cells:
				var crop := _scaled_rect(Rect2(cell.feet - Vector2(57, 57), Vector2(114, 77)), 3)
				if image.get_region(crop).save_png(out_dir.path_join("godot/%s-%s-x3.png" % [name, cell.id])) != OK:
					capture_failed = true


func _capture_prone() -> void:
	for costume: String in OUTFIT_NAMES:
		var has_live := OUTFITS.has(costume)
		board.cells.clear()
		board.captions.clear()
		_caption(Vector2(20, 28), "Dáng nằm chống cằm · " + OUTFIT_NAMES[costume])
		_caption(Vector2(259, 54), "Quay phải")
		_caption(Vector2(722, 54), "Quay trái")
		var current: Array[Dictionary] = []
		var index := 0
		for id: String in _weapon_ids():
			var y := 147.0 + 125.0 * index
			_caption(Vector2(20, y - 34), art.weapons[id].name, 13)
			for facing: float in [1.0, -1.0]:
				var feet := Vector2(337 if facing > 0 else 801, y)
				var cell := _cell(costume, id, feet, facing, 45.0, false)
				cell.body = art.bodies[costume].prone
				cell.zone = art.prone_zone
				cell.prone = true
				cell.label = "P2"
				board.cells.append(cell)
				if has_live:
					var rig := Rig.new(_loadout(costume, id), Color.WHITE)
					rig.hidden = ["hat"]
					current.append({"feet": feet - Vector2(110, 0), "facing": facing,
						"angle": 45.0, "current": true, "rig": rig, "prone": true, "label": "Hiện tại"})
			index += 1
		var draft := board.cells.duplicate()
		for zoom: float in SCALE_FACTORS:
			var name := "nam-%d-%s" % [roundi(960 * zoom), costume]
			board.cells.append_array(current)
			await _save(name + ".png", zoom)
			board.cells.assign(draft)
			var passes := {}
			for layer in ["head", "prone-head", "prone-body", "weapon", "near", "far"]:
				passes[layer] = "masks/%s-%s.png" % [name, layer]
				await _save(passes[layer], zoom, layer)
			var entries: Array = []
			for cell in board.cells:
				var rect := Rect2(cell.feet - Vector2(56, 65), Vector2(112, 76))
				entries.append({"costume": costume, "weapon": cell.id, "facing": cell.facing,
					"grid": roundi(960 * zoom), "rect": _box(_scaled_rect(rect, zoom))})
			manifest.prone.append({"entries": entries, "passes": passes})


func _trajectory(start: Vector2, facing: float, angle: float, power: float) -> PackedVector2Array:
	var position := start
	var velocity := Rules._launch_velocity(angle, Rules.launch_speed(power), facing)
	var points := PackedVector2Array([position])
	for step in range(20):
		velocity = Rules._flight_velocity(velocity, Vector2(0, Rules.GRAVITY))
		position += velocity * Rules.FLIGHT_STEP
		points.append(position)
	return points


func _capture_launch() -> void:
	for zoom: float in SCALE_FACTORS:
		for facing: float in [1.0, -1.0]:
			for angle: float in AIMS:
				await _launch_page(zoom, facing, angle)


func _launch_page(zoom: float, facing: float, angle: float) -> void:
	var power: float = LAUNCH_POWER[angle]
	var name := "nong-%d-%s-%d" % [roundi(960 * zoom), _facing_name(facing), int(angle)]
	board.cells.clear()
	board.captions.clear()
	_caption(Vector2(20, 25), "Điểm phóng · %d° · lực %d%% · gió 0 · 20 bước" % [int(angle), roundi(100 * power)])
	var entries: Array = []
	var index := 0
	for id: String in _weapon_ids():
		var feet := Vector2(60, 120 + index * 162)
		if angle == 78.0:
			feet = Vector2(90 + index * 300, 240)
		if facing < 0:
			feet.x = BASE.x - feet.x
		var cell := _cell("pilot" if index != 1 else "ninja", id, feet, facing, angle, false)
		cell.path = _trajectory(cell.muzzle * Vector2(facing, 1), facing, angle, power)
		cell.label = art.weapons[id].name
		board.cells.append(cell)
		var points: Array = []
		for point: Vector2 in cell.path:
			points.append(_pair((feet + point) * zoom))
		entries.append({"weapon": id, "costume": cell.costume, "facing": facing, "grid": roundi(960 * zoom),
			"angle": angle, "barrel_angle": cell.weapon.angle, "power": power, "feet": _pair(feet * zoom),
			"origin": _pair((feet + cell.muzzle * Vector2(facing, 1)) * zoom),
			"region": _box(_scaled_rect(Rect2(feet - Vector2(52, 53), Vector2(104, 63)), zoom)),
			"path": points})
		index += 1
	await _save(name + ".png", zoom)
	if zoom == 1:
		await _launch_details(name)
	var passes := {}
	for layer in ["weapon", "muzzle", "mouth", "feet"]:
		passes[layer] = "masks/%s-%s.png" % [name, layer]
		await _save(passes[layer], zoom, layer)
	manifest.launch.append({"entries": entries, "passes": passes})


func _launch_details(name: String) -> void:
	var original_cells := board.cells.duplicate()
	var original_captions := board.captions.duplicate()
	board.cells.clear()
	board.captions.clear()
	for index in original_cells.size():
		var original: Dictionary = original_cells[index]
		var cell := original.duplicate()
		cell.feet = Vector2(65 + index * 134, 68)
		var start: Vector2 = original.path[0]
		var next: Vector2 = original.path[1]
		cell.path = PackedVector2Array([start, start + (next - start).limit_length(9.0)])
		board.cells.append(cell)
	var image := await _save("masks/" + name + "-nguon-x3.png", 3.0, "scene", Vector2i(400, 94))
	for cell in board.cells:
		var crop := _scaled_rect(Rect2(cell.feet - Vector2(57, 57), Vector2(114, 79)), 3)
		if image.get_region(crop).save_png(out_dir.path_join("godot/%s-%s-x3.png" % [name, cell.id])) != OK:
			capture_failed = true
	board.cells.assign(original_cells)
	board.captions.assign(original_captions)


func _capture_hud() -> void:
	board.sheet = false
	backdrop = Backdrop.new()
	backdrop.z_index = -1
	backdrop.scale = Vector2.ONE / Maps.ART_SCALE
	surface.add_child(backdrop)
	var scenarios := ["luot-minh", "xem-doi-thu", "mep-phai", "mep-trai", "gan-hp",
		"tich-luc", "giua-plus-1", "giua-plus-2", "dan-bay", "het-tran", "ra-khoi-khung"]
	for scenario: String in scenarios:
		await _hud_case(scenario)


func _hud_case(scenario: String) -> void:
	var costume := "ninja" if scenario in ["xem-doi-thu", "mep-trai", "giua-plus-2"] else "pilot"
	var id := "grenade" if costume == "ninja" else "cannon"
	var angle := 30.0 if scenario == "tich-luc" else (78.0 if scenario in ["xem-doi-thu", "giua-plus-2"] else 45.0)
	var loadouts: Array[Dictionary] = [_loadout(costume, id), _loadout("ninja", "lightning")]
	if scenario == "xem-doi-thu":
		loadouts.reverse()
	var configs: Array[Dictionary] = []
	for loadout in loadouts:
		var weapon := Catalog.weapon(loadout)
		var config: Dictionary = weapon.get("combat", {}).duplicate(true)
		config.merge(weapon.get("hold", {}), true)
		configs.append(config)
	var state := Rules.new(18, Maps.DEFAULT_MAP, false, true, 0, 0, configs)
	var seat := 1 if scenario == "xem-doi-thu" else 0
	state.active = seat
	state.wind = 0
	var facing := -1.0 if scenario in ["xem-doi-thu", "mep-trai"] else 1.0
	var feet := Vector2(64 if facing > 0.0 else 885, Maps.spawn(Maps.DEFAULT_MAP, 0).y / Maps.ART_SCALE)
	match scenario:
		"mep-phai": feet.x = 928
		"mep-trai": feet.x = 32
		"ra-khoi-khung": feet.x = -60
	var other_feet := Vector2(658 if facing > 0 else 292, Maps.spawn(Maps.DEFAULT_MAP, 0).y / Maps.ART_SCALE)
	if scenario == "gan-hp":
		other_feet = feet + Vector2(69, 0)
	if seat == 0:
		state.feet = PackedVector2Array([feet, other_feet])
		state.facing = Vector2(facing, -facing)
	else:
		state.feet = PackedVector2Array([other_feet, feet])
		state.facing = Vector2(-facing, facing)
	if scenario in ["giua-plus-1", "giua-plus-2", "dan-bay"]:
		if scenario != "dan-bay":
			if not state.toggle_item(Rules.Item.PLUS_ONE if scenario == "giua-plus-1" else Rules.Item.PLUS_TWO):
				push_error("MB-18: bật loạt đạn thất bại ở " + scenario)
				capture_failed = true
		state.fire(angle, 0.44)
		if scenario != "dan-bay":
			# Snapshot the gap where the fired round has landed and the timer
			# still has rounds to release. Use the same pending state as the dock.
			state.flights.clear()
			state.aim_next_round(seat, angle)
			angle = state.next_round_angle()
	elif scenario == "het-tran":
		state.phase = Rules.Phase.FINISHED
		state.winner = 0
	if hud != null:
		surface.remove_child(hud)
		hud.queue_free()
	hud = MatchHUD.new()
	hud.size = Vector2(BASE)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.add_child(hud)
	hud.configure(false, true, loadouts)
	hud.view_rect = Rect2(Vector2.ZERO, Vector2(BASE))
	hud.refresh(state, angle, 0.44 if scenario == "tich-luc" else 0.0, scenario == "tich-luc", "")
	backdrop.match_state = state
	backdrop.queue_redraw()

	var show := (state.phase == Rules.Phase.AIM or (state.next_round_pending() and state.flights.is_empty())) 		and Rect2(Vector2.ZERO, Vector2(BASE)).has_point(feet)
	var cell := _cell(costume, id, feet, facing, angle, show)
	cell.own = seat == 0
	cell.badge = true
	cell.player = "P%d" % (seat + 1)
	var opponent := _cell("ninja", "lightning", other_feet, -facing, angle, false)
	opponent.badge = true
	opponent.player = "P%d" % (2 - seat)
	if show:
		cell.shift = _fit_guide(cell, opponent)
	board.cells.clear()
	board.cells.append(cell)
	board.cells.append(opponent)
	board.captions.clear()
	var titles := {"luot-minh": "Lượt mình", "xem-doi-thu": "Xem đối thủ", "mep-phai": "Mép phải",
		"mep-trai": "Mép trái", "gan-hp": "Gần nhãn HP", "tich-luc": "Đang tích lực",
		"giua-plus-1": "Khoảng nghỉ +1", "giua-plus-2": "Khoảng nghỉ +2", "dan-bay": "Đạn đang bay",
		"het-tran": "Kết thúc trận", "ra-khoi-khung": "Người ngắm ngoài khung"}
	_caption(Vector2(185, 115), titles[scenario])
	board.shot = {}
	if scenario == "dan-bay" and not state.flights.is_empty():
		var flight: Dictionary = state.flights[0]
		var points := _trajectory(cell.muzzle * Vector2(facing, 1), facing, angle, 0.44)
		board.shot = {"id": id, "position": feet + points[4], "velocity": flight.velocity}
	for zoom: float in SCALE_FACTORS:
		var name := "hud-%d-%s" % [roundi(960 * zoom), scenario]
		await _save(name + ".png", zoom)
		var passes := {}
		for layer in ["actor", "hp", "gauge"]:
			passes[layer] = "masks/%s-%s.png" % [name, layer]
			await _save(passes[layer], zoom, layer)
		manifest.hud.append({"scenario": scenario, "grid": roundi(960 * zoom), "passes": passes,
			"guide_expected": show, "owns_turn": cell.own, "dock_enabled": hud.dial_enabled,
			"rounds_left": state.rounds_left, "flights": state.flights.size(),
			"shift": _pair(cell.shift)})


func _blocked_guide_regions(cell: Dictionary) -> Array[Rect2]:
	var feet: Vector2 = cell.feet
	var facing: float = cell.facing
	var weapon: Array = cell.weapon.bounds
	var weapon_x := float(weapon[0]) if facing > 0 else -float(weapon[0]) - float(weapon[2])
	var boxes: Array[Rect2] = [
		Rect2(feet + Vector2(-31, -51), Vector2(62, 54)),
		Rect2(feet + Vector2(weapon_x, float(weapon[1])), Vector2(float(weapon[2]), float(weapon[3]))).grow(1),
	]
	if cell.get("badge", false):
		boxes.append(Rect2(feet + Vector2(-26, -76), Vector2(52, 30)))
	return boxes


func _fit_guide(cell: Dictionary, opponent := {}) -> Vector2:
	var feet: Vector2 = cell.feet
	var facing: float = cell.facing
	var pivot := feet + Vector2(43 * facing, -14)
	var label := feet + Vector2(70 * facing, -45)
	var arc := Rect2(pivot - Vector2(4 if facing > 0 else 26, 26), Vector2(30, 30))
	var plate := Rect2(label - Vector2(16, 10), Vector2(32, 20))
	var field := Rect2(8, 102, 944, 356) if not opponent.is_empty() else Rect2(0, 54, 960, 479)
	var blocked := _blocked_guide_regions(cell)
	if not opponent.is_empty():
		blocked.append_array(_blocked_guide_regions(opponent))
	var bounds := arc.merge(plate)
	var baseline := 0.0 if not opponent.is_empty() else facing * maxf(0, float(cell.weapon.bounds[0]) + float(cell.weapon.bounds[2]) - 37.0)
	var move_x := clampf(baseline, field.position.x - bounds.position.x, field.end.x - bounds.end.x)
	# Keep the approved offset when clear. When near the edge or either HP
	# badge, move the group up until the same arc, needle and label fit.
	for rise in [0, 8, 16, 24, 32, 40, 48, 56, 64, 72, 80, 88]:
		var shift := Vector2(move_x, -rise)
		var moved_arc := Rect2(arc.position + shift, arc.size)
		var moved_plate := Rect2(plate.position + shift, plate.size)
		var clear := field.encloses(moved_arc) and field.encloses(moved_plate)
		for rect in blocked:
			clear = clear and not moved_arc.intersects(rect) and not moved_plate.intersects(rect)
		if clear:
			return shift
	return Vector2(move_x, -88)
