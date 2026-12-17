extends SceneTree
## NV2 · Preview T3r on the real Arena without installing a new avatar in the game.
const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Maps = preload("res://battle/duel_map.gd")
const Arena = preload("res://battle/arena.tscn")
const SOURCE := "res://captures/2026-12-17/chibi-v2/nv2/khung/so-do-T3r.json"
const POSES := ["nam_cho", "bo_a", "bo_b", "nam_cam", "nua", "quy"]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var output_dir: String
var failed := false


class Dummy extends "res://equipment/battle_avatar.gd":
	# SK1 gives H = 33 battle units. The head here is a provisional volume on goc_co.
	const HEAD_H := 33.0
	const HEAD_CENTER := Vector2(3.3, -14.8)
	const HEAD_RADII := Vector2(15.0, HEAD_H / 2.0)
	const NEAR := Color("#1b1d21")
	const FAR := Color("#08090b")
	const EDGE := Color("#41454b")
	const BOX := Color("#ff827b")
	const CONTACT := Color("#a6efa8")
	const SHOT := Color("#ffe26a")
	const BONE_NEAR := Color("#ffd6a1")
	const BONE_FAR := Color("#88bbff")
	const TRUNK := [["hong", "co", "than"], ["co", "goc_co", "co"]]

	var geometry: Dictionary
	var key := "nam_cho"
	var guides := true


	func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, _angle := REST_ANGLE,
			scale_factor := 1.0, options := {}) -> void:
		var contact: Transform2D = options.get("ground_contact", Transform2D(0.0, feet))
		var actor := contact.scaled_local(Vector2(facing, 1.0) * scale_factor)
		var figure: Dictionary = geometry[key]
		canvas.draw_set_transform_matrix(actor)
		for part: Dictionary in figure.parts:
			canvas.draw_colored_polygon(part.points, part.color)
			canvas.draw_polyline(part.points + PackedVector2Array([part.points[0]]), EDGE, 0.7, true)
		if guides:
			canvas.draw_line(Vector2(-22, 0), Vector2(36, 0), CONTACT, -1.0, true)
			canvas.draw_rect(Rules.HITBOX, BOX, false, -1.0)
			for bone: Array in figure.bones:
				var tint := BONE_FAR if str(bone[1]).ends_with("_x") else BONE_NEAR
				canvas.draw_line(figure.joints[bone[0]], figure.joints[bone[1]], tint, -1.0, true)
			for joint: Vector2 in figure.joints.values():
				canvas.draw_circle(joint, 0.85, Color.WHITE, true, -1.0, true)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		if guides:
			var muzzle: Vector2 = options.muzzle_world
			canvas.draw_line(muzzle - Vector2(3, 0), muzzle + Vector2(3, 0), SHOT, 1.0, true)
			canvas.draw_line(muzzle - Vector2(0, 3), muzzle + Vector2(0, 3), SHOT, 1.0, true)


	static func build(data: Dictionary, pose_id: String) -> Dictionary:
		var raw: Dictionary = data.khung_ve.khop_px[pose_id]
		var factor := HEAD_H / float(data.khung_ve.H_px)
		var origin := Vector2(raw.hong[0], data.khung_ve.san_y)
		var joints := {}
		for joint: String in raw:
			joints[joint] = (Vector2(raw[joint][0], raw[joint][1]) - origin) * factor

		var parts: Array[Dictionary] = []
		var bones: Array = TRUNK.duplicate()
		_limbs(parts, bones, joints, data, "x", FAR)
		_segments(parts, joints, data.be_day, TRUNK, NEAR)
		var head_angle := deg_to_rad(float(data.dang[pose_id].dau))
		parts.append({"points": _oval(HEAD_CENTER, HEAD_RADII, head_angle, joints.goc_co), "color": NEAR})
		_limbs(parts, bones, joints, data, "g", NEAR)
		# The source estimates the shoe tip's contact from mui; use the actual capsule contour.
		var bottom := -INF
		for part: Dictionary in parts:
			for point: Vector2 in part.points:
				bottom = maxf(bottom, point.y)
		for part: Dictionary in parts:
			var points: PackedVector2Array = part.points
			for index in points.size():
				points[index] -= Vector2(0, bottom)
			part.points = points
		for joint: String in joints:
			joints[joint] -= Vector2(0, bottom)
		return {"parts": parts, "bones": bones, "joints": joints, "source_bottom": bottom}


	static func _limbs(parts: Array[Dictionary], bones: Array, joints: Dictionary,
			data: Dictionary, side: String, tint: Color) -> void:
		var shoulder := "vai_" + side
		var elbow := "khuyu_" + side
		var wrist := "co_tay_" + side
		var fist := "nam_" + side
		var knee := "goi_" + side
		var ankle := "co_chan_" + side
		var toe := "mui_" + side
		var segments := [["hong", knee, "dui"], [knee, ankle, "cang_chan"],
			[shoulder, elbow, "bap_tay"], [elbow, wrist, "cang_tay"]]
		_segments(parts, joints, data.be_day, segments.slice(0, 2), tint)
		var shoe_width: float = data.giay[1] * HEAD_H
		parts.append({"points": _capsule(joints[ankle], joints[ankle].lerp(joints[toe], 0.8),
			shoe_width, shoe_width * 0.8), "color": tint})
		_segments(parts, joints, data.be_day, segments.slice(2), tint)
		var fist_radius: float = data.nam_tay * HEAD_H * 0.5
		parts.append({"points": _oval(joints[fist], Vector2.ONE * fist_radius), "color": tint})
		bones.append_array(segments)
		bones.append_array([["co", shoulder], [wrist, fist], [ankle, toe]])


	static func _segments(parts: Array[Dictionary], joints: Dictionary, widths: Dictionary,
			segments: Array, tint: Color) -> void:
		for segment: Array in segments:
			var width: Array = widths[segment[2]]
			parts.append({"points": _capsule(joints[segment[0]], joints[segment[1]],
				width[0] * HEAD_H, width[1] * HEAD_H), "color": tint})


	static func _oval(center: Vector2, radii: Vector2, rotation := 0.0,
			pivot := Vector2.ZERO) -> PackedVector2Array:
		var points := PackedVector2Array()
		for index in 32:
			var radial := Vector2.from_angle(TAU * index / 32.0) * radii
			points.append(pivot + (center + radial).rotated(rotation))
		return points


	static func _capsule(a: Vector2, b: Vector2, wa: float, wb: float) -> PackedVector2Array:
		var points := PackedVector2Array()
		var direction := (b - a).angle()
		for index in 13:
			var theta := direction - PI / 2.0 + PI * index / 12.0
			points.append(b + Vector2.from_angle(theta) * wb * 0.5)
		for index in 13:
			var theta := direction + PI / 2.0 + PI * index / 12.0
			points.append(a + Vector2.from_angle(theta) * wa * 0.5)
		return points


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path(
		"res://captures/2026-12-17/chibi-v2/nv2/dummy")
	if DirAccess.make_dir_recursive_absolute(output_dir) != OK:
		push_error("Cannot create " + output_dir)
		quit(1)
		return
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	if not source is Dictionary:
		push_error("Missing or invalid T3r data at " + SOURCE)
		quit(1)
		return
	var geometry := {}
	for key: String in POSES:
		geometry[key] = Dummy.build(source, key)
		_check_bounds(key, geometry[key])
	await _capture_map(Maps.Id.WIND_TEMPLE, "den", [362.0, 505.0], geometry)
	await _capture_map(Maps.Id.SKYTRAIN, "tau", [273.0, 420.0], geometry)
	quit(1 if failed else 0)


func _capture_map(map_id: Maps.Id, name: String, spots: Array, geometry: Dictionary) -> void:
	var arena := Arena.instantiate()
	arena.map_id = map_id
	var loadouts: Array[Dictionary] = [Catalog.starter(), Catalog.starter(1)]
	arena.fighter_loadouts = loadouts
	arena.fighter_loadouts[0].weapon = "weapon_cannon"
	arena.fighter_loadouts[1].weapon = "weapon_brick"
	root.add_child(arena)
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	var state: Rules = arena.match_state
	state.active = 0
	state.wind = 0.0
	# Keep both seats in frame. P1 stands on the temple stairs or by the gap on Skytrain.
	for seat in 2:
		var x: float = spots[seat]
		var y := state._ground_below(x, -INF)
		_check(is_finite(y) and y < Maps.HEIGHT, "Seat has no floor on " + name)
		state.feet[seat] = Vector2(x, y)
		state.facing[seat] = 1.0 if seat == 0 else -1.0
	var original_rigs: Array = arena.rigs.duplicate()
	var launch := [state.muzzle_at(0, 1.0), state.muzzle_at(1, -1.0), state.muzzle_at(0, -1.0)]
	var dummies: Array[Dummy] = []
	for seat in 2:
		var original = original_rigs[seat]
		var dummy := Dummy.new(original.loadout)
		dummy.hidden = original.hidden
		dummy.geometry = geometry
		dummies.append(dummy)
		_check(dummy.fixed_pose() == original.fixed_pose(), "Fixed hand/weapon pose changed")
	var slope := rad_to_deg(state.ground_contact(0).get_rotation())
	print("%s · ground angle P1 %.2f° P2 %.2f° · launch %s" % [name, slope,
		rad_to_deg(state.ground_contact(1).get_rotation()), launch])
	if map_id == Maps.Id.WIND_TEMPLE:
		_check(absf(slope) > 5.0, "Temple stair fixture is flat")
	arena._refresh_hud()
	for size: Vector2i in SIZES:
		root.size = size
		await process_frame
		arena._snap_camera()
		arena.rigs.assign(original_rigs)
		await _save(arena, "%s-hien-tai-%d" % [name, size.x])
		arena.rigs.assign(dummies)
		for seat in 2:
			_check(state.muzzle_at(seat, state.facing[seat]) == launch[seat], "Launch point changed")
		for index in POSES.size():
			var key: String = POSES[index]
			for dummy: Dummy in dummies:
				dummy.key = key
				dummy.guides = true
			await _save(arena, "%s-%02d-%s-%d" % [name, index + 1, key, size.x])
			if map_id == Maps.Id.WIND_TEMPLE:
				state.facing[0] = -1.0
				_check(state.muzzle_at(0, -1.0) == launch[2], "Mirrored launch point changed")
				await _save(arena, "%s-%02d-%s-quay-trai-%d" % [name, index + 1, key, size.x])
				state.facing[0] = 1.0
			if key == "nam_cho":
				for dummy: Dummy in dummies:
					dummy.guides = false
				await _save(arena, "%s-dummy-%d" % [name, size.x])
	arena.queue_free()
	await process_frame


func _save(arena: Node2D, name: String) -> void:
	arena.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.save_png(output_dir.path_join(name + ".png")) == OK, "Cannot save " + name)


func _check_bounds(pose_id: String, figure: Dictionary) -> void:
	var bounds := Rect2(figure.joints.hong, Vector2.ZERO)
	for part: Dictionary in figure.parts:
		for point: Vector2 in part.points:
			bounds = bounds.expand(point)
	print("%s · x %.2f…%.2f · cao %.2f · vượt trần %.2f · đáy %.2f" % [
		pose_id, bounds.position.x, bounds.end.x, -bounds.position.y,
		maxf(0, Rules.HITBOX.position.y - bounds.position.y), bounds.end.y])
	_check(absf(bounds.end.y) <= 0.5, pose_id + " bottom misses the T3r ground line")
	_check(absf(figure.source_bottom) <= 0.7, pose_id + " needs more than 0.7 units of ground correction")


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)
