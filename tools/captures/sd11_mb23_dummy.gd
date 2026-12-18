extends SceneTree
## MB-23 D1 · Capture the three body sizes and six poses in Arena.
const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Maps = preload("res://battle/duel_map.gd")
const Arena = preload("res://battle/arena.tscn")
const SOURCE := "res://captures/2026-12-17/chibi-v2/nv2/khung/so-do-T3r.json"
const UI = preload("res://ui/duel_ui.gd")
const INPUT := "res://captures/2026-12-18/mb23-tran/out/d1/nguon"
const SCALES := {"060": 0.60, "072": 0.72, "085": 0.85}
const POSES := ["nam_cho", "bo_a", "bo_b", "nam_cam", "nua", "quy"]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var output_dir: String
var failed := false
var frames := {}
var flat_measurements := {}
var fk_errors := {}


class Dummy extends "res://equipment/battle_avatar.gd":
	const HEAD_H := 33.0
	const HEAD_SCALE := 0.25
	const BOX := Color("#ff827b")
	const CONTACT := Color("#a6efa8")
	const SHOT := Color("#ffe26a")
	const BONE_NEAR := Color("#ffd6a1")
	const BONE_FAR := Color("#88bbff")
	const TRUNK := [["hong", "co", "than"], ["co", "goc_co", "co"]]

	var head: Dictionary
	var tint: Color
	var figure: Dictionary
	var guides := true


	func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, _angle := REST_ANGLE,
			scale_factor := 1.0, options := {}) -> void:
		var contact: Transform2D = options.get("ground_contact", Transform2D(0.0, feet))
		var actor := contact.scaled_local(Vector2(facing, 1.0) * scale_factor)
		canvas.draw_set_transform_matrix(actor)
		for part: Dictionary in figure.parts:
			canvas.draw_colored_polygon(part.points, tint.darkened(0.35) if part.far else tint)
			canvas.draw_polyline(part.points + PackedVector2Array([part.points[0]]),
				tint.darkened(0.62), 0.7, true)
		var head_transform := Transform2D(figure.head_angle, figure.joints.goc_co)
		canvas.draw_set_transform_matrix(actor * head_transform.scaled_local(Vector2.ONE * HEAD_SCALE))
		canvas.draw_texture(head.texture, -head.pivot)
		canvas.draw_set_transform_matrix(contact)
		if guides:
			canvas.draw_line(Vector2(-22, 0), Vector2(36, 0), CONTACT, -1.0, true)
			canvas.draw_rect(Rules.HITBOX, BOX, false, -1.0)
			canvas.draw_set_transform_matrix(actor)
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


	static func fk(data: Dictionary, pose_id: String, body_scale: float) -> Dictionary:
		var lengths: Dictionary = data.xuong.duplicate()
		# T3r's three leg lengths differ from the literal NV0d * 0.60 product.
		# Use the published T3r lengths for the reference case.
		if not is_equal_approx(body_scale, 0.60):
			for segment: String in data.xuong_nv0d:
				lengths[segment] = float(data.xuong_nv0d[segment]) * body_scale
		var angles: Dictionary = data.dang[pose_id]
		var joints := {"hong": Vector2.ZERO}
		joints.co = step(lengths.than, angles.than)
		joints.goc_co = joints.co + step(lengths.co, angles.co)
		for side in ["g", "x"]:
			var arm: Array = angles["tay_" + side]
			var leg: Array = angles["chan_" + side]
			var shoulder: Vector2 = joints.co + step(lengths.vai, angles.than + 90)
			var elbow := shoulder + step(lengths.bap_tay, arm[0])
			var wrist := elbow + step(lengths.cang_tay, arm[1])
			var knee := step(lengths.dui, leg[0])
			var ankle := knee + step(lengths.cang_chan, leg[1])
			joints["vai_" + side] = shoulder
			joints["khuyu_" + side] = elbow
			joints["co_tay_" + side] = wrist
			joints["nam_" + side] = wrist + step(lengths.ban_tay * 0.5, arm[2])
			joints["goi_" + side] = knee
			joints["co_chan_" + side] = ankle
			joints["mui_" + side] = ankle + step(lengths.ban_chan, leg[2])
		return joints


	static func step(length_h: float, angle_deg: float) -> Vector2:
		return Vector2.from_angle(deg_to_rad(angle_deg)) * length_h * HEAD_H


	static func build(data: Dictionary, pose_id: String, joints: Dictionary) -> Dictionary:
		joints = joints.duplicate()
		var parts: Array[Dictionary] = []
		var bones: Array = TRUNK.duplicate()
		_limbs(parts, bones, joints, data, "x")
		_segments(parts, joints, data.be_day, TRUNK, false)
		_limbs(parts, bones, joints, data, "g")
		var bottom := -INF
		for part: Dictionary in parts:
			for point: Vector2 in part.points:
				bottom = maxf(bottom, point.y)
		var bounds := Rect2(joints.hong - Vector2(0, bottom), Vector2.ZERO)
		for part: Dictionary in parts:
			var points: PackedVector2Array = part.points
			for index in points.size():
				points[index].y -= bottom
				bounds = bounds.expand(points[index])
			part.points = points
		for joint: String in joints:
			joints[joint].y -= bottom
		return {"parts": parts, "bones": bones, "joints": joints, "bounds": bounds.grow(0.35),
			"head_angle": deg_to_rad(data.dang[pose_id].dau)}


	static func head_bounds(figure_data: Dictionary, head_data: Dictionary,
			actor := Transform2D.IDENTITY) -> Rect2:
		var pivot: Vector2 = figure_data.joints.goc_co
		var angle: float = figure_data.head_angle
		var bounds := Rect2(actor * pivot, Vector2.ZERO)
		for point: Vector2 in head_data.outline:
			bounds = bounds.expand(actor * (pivot + point.rotated(angle)))
		return bounds


	static func _limbs(parts: Array[Dictionary], bones: Array, joints: Dictionary,
			data: Dictionary, side: String) -> void:
		var far := side == "x"
		var shoulder := "vai_" + side
		var elbow := "khuyu_" + side
		var wrist := "co_tay_" + side
		var fist := "nam_" + side
		var knee := "goi_" + side
		var ankle := "co_chan_" + side
		var toe := "mui_" + side
		var segments := [["hong", knee, "dui"], [knee, ankle, "cang_chan"],
			[shoulder, elbow, "bap_tay"], [elbow, wrist, "cang_tay"]]
		_segments(parts, joints, data.be_day, segments.slice(0, 2), far)
		var shoe_width: float = data.giay[1] * HEAD_H
		var ankle_point: Vector2 = joints[ankle]
		var toe_point: Vector2 = joints[toe]
		# Keep the NV2 shoe capsule's size as the foot bone changes length.
		var shoe_axis := ankle_point.direction_to(toe_point) * float(data.xuong.ban_chan) * HEAD_H * 0.8
		parts.append({"points": _capsule(ankle_point, ankle_point + shoe_axis,
			shoe_width, shoe_width * 0.8), "far": far})
		_segments(parts, joints, data.be_day, segments.slice(2), far)
		var fist_radius: float = data.nam_tay * HEAD_H * 0.5
		parts.append({"points": _oval(joints[fist], Vector2.ONE * fist_radius), "far": far})
		bones.append_array(segments)
		bones.append_array([["co", shoulder], [wrist, fist], [ankle, toe]])


	static func _segments(parts: Array[Dictionary], joints: Dictionary, widths: Dictionary,
			segments: Array, far: bool) -> void:
		for segment: Array in segments:
			var width: Array = widths[segment[2]]
			parts.append({"points": _capsule(joints[segment[0]], joints[segment[1]],
				width[0] * HEAD_H, width[1] * HEAD_H), "far": far})


	static func _oval(center: Vector2, radii: Vector2) -> PackedVector2Array:
		var points := PackedVector2Array()
		for index in 32:
			points.append(center + Vector2.from_angle(TAU * index / 32.0) * radii)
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
		"res://captures/2026-12-18/mb23-tran/out/d1/godot")
	if DirAccess.make_dir_recursive_absolute(output_dir) != OK:
		push_error("Cannot create " + output_dir)
		quit(1)
		return
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	var heads := _load_heads()
	if not source is Dictionary or heads.size() != 2:
		push_error("D1 needs T3r and both prepared C0a heads")
		quit(1)
		return
	var geometry := {}
	for level: String in SCALES:
		geometry[level] = {}
		for key: String in POSES:
			var joints := Dummy.fk(source, key, SCALES[level])
			if level == "060":
				_check_fk(key, joints, source.khop_H[key])
			geometry[level][key] = Dummy.build(source, key, joints)
	await _capture_map(Maps.Id.WIND_TEMPLE, "den", [362.0, 505.0], geometry, heads)
	await _capture_map(Maps.Id.SKYTRAIN, "tau", [273.0, 420.0], geometry, heads)
	var report := FileAccess.open(output_dir.path_join("so-do-chup.json"), FileAccess.WRITE)
	if report == null:
		_check(false, "Cannot write capture measurements")
	else:
		report.store_string(JSON.stringify({"fk": fk_errors, "flat": flat_measurements, "frames": frames}, "\t"))
	quit(1 if failed else 0)


func _load_heads() -> Array[Dictionary]:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(INPUT.path_join("neo.json")))
	var heads: Array[Dictionary] = []
	if not raw is Dictionary:
		return heads
	for sex in ["nam", "nu"]:
		var image := Image.load_from_file(ProjectSettings.globalize_path(INPUT.path_join("dau-%s-4x.png" % sex)))
		if image == null or image.is_empty():
			return []
		var outline := PackedVector2Array()
		for point: Array in raw[sex].outline:
			outline.append(Vector2(point[0], point[1]))
		var pivot := Vector2(float(raw[sex].pivot[0]), float(raw[sex].pivot[1]))
		heads.append({"texture": ImageTexture.create_from_image(image), "pivot": pivot, "outline": outline})
	return heads


func _check_fk(key: String, joints: Dictionary, reference: Dictionary) -> void:
	var hip := Vector2(reference.hong[0], reference.hong[1])
	var worst := 0.0
	var worst_joint := ""
	for joint: String in joints:
		var expected := Vector2(reference[joint][0], reference[joint][1]) - hip
		var error := expected.distance_to(joints[joint] / Dummy.HEAD_H)
		if error >= worst:
			worst = error
			worst_joint = joint
	fk_errors[key] = {"max_H": worst, "joint": worst_joint}
	print("FK %s · %.5f H (%s)" % [key, worst, worst_joint])
	_check(worst <= 0.01, key + " FK differs from T3r")


func _capture_map(map_id: Maps.Id, name: String, spots: Array, geometry: Dictionary,
		heads: Array[Dictionary]) -> void:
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
	var launch := []
	for seat in 2:
		var x: float = spots[seat]
		var y := state._ground_below(x, -INF)
		_check(is_finite(y) and y < Maps.HEIGHT, "Seat has no floor on " + name)
		state.feet[seat] = Vector2(x, y)
		state.facing[seat] = 1.0 if seat == 0 else -1.0
		launch.append([state.muzzle_at(seat, 1.0), state.muzzle_at(seat, -1.0)])
	var original_rigs: Array = arena.rigs.duplicate()
	var dummies: Array[Dummy] = []
	for seat in 2:
		var original = original_rigs[seat]
		var dummy := Dummy.new(original.loadout)
		dummy.hidden = original.hidden
		dummy.tint = UI.PLAYERS[seat]
		dummies.append(dummy)
	var slope := rad_to_deg(state.ground_contact(0).get_rotation())
	print("%s · ground angle P1 %.2f° P2 %.2f° · launch %s" % [name, slope,
		rad_to_deg(state.ground_contact(1).get_rotation()), launch])
	var temple := map_id == Maps.Id.WIND_TEMPLE
	_check(absf(slope) > 5.0 if temple else absf(slope) < 0.01, "Unexpected floor angle on " + name)
	arena._refresh_hud()
	for size: Vector2i in SIZES:
		root.size = size
		await process_frame
		arena._snap_camera()
		arena.rigs.assign(original_rigs)
		await _save(arena, "%s-hien-tai-%d" % [name, size.x])
		arena.rigs.assign(dummies)
		arena.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		for level: String in SCALES:
			flat_measurements.get_or_add(level, {})
			for index in POSES.size():
				var key: String = POSES[index]
				for seat in 2:
					dummies[seat].figure = geometry[level][key]
					_check(dummies[seat].fixed_pose() == original_rigs[seat].fixed_pose(),
						"Fixed hand/weapon pose changed: %s P%d" % [level, seat + 1])
				var stem := "%s-k%s-%02d-%s" % [name, level, index + 1, key]
				for swapped in (2 if level == "072" else 1):
					for seat in 2:
						dummies[seat].head = heads[(seat + swapped) % 2]
					if not temple and not swapped and size.x == 960:
						_measure_flat(arena, level, key, dummies)
					for mirrored in (2 if temple else 1):
						for seat in 2:
							var right := seat == mirrored
							state.facing[seat] = 1.0 if right else -1.0
							_check(state.muzzle_at(seat, state.facing[seat]) == launch[seat][0 if right else 1],
								"Launch point changed: %s P%d" % [level, seat + 1])
						for clean in 2:
							for dummy: Dummy in dummies:
								dummy.guides = not clean
							var variant := ("-doi-ghe" if swapped else "") + ("-quay-trai" if mirrored else "")
							variant += "-sach" if clean else ""
							await _save(arena, "%s%s-%d" % [stem, variant, size.x], dummies)
		for seat in 2:
			state.facing[seat] = 1.0 if seat == 0 else -1.0
	arena.queue_free()
	await process_frame


func _measure_flat(arena: Node2D, level: String, pose: String, dummies: Array[Dummy]) -> void:
	var values := []
	for seat in 2:
		var dummy := dummies[seat]
		var head := Dummy.head_bounds(dummy.figure, dummy.head)
		var bounds: Rect2 = dummy.figure.bounds.merge(head)
		var ground: Vector2 = arena.match_state.ground_contact(seat).origin
		var hp_bottom: float = arena._hud_badge_center(seat).y + 17.0 - ground.y
		values.append({"left": bounds.position.x, "right": bounds.end.x, "height": -bounds.position.y,
			"over": maxf(0, Rules.HITBOX.position.y - bounds.position.y),
			"hp_gap": head.position.y - hp_bottom, "head_bottom": head.end.y})
	flat_measurements[level][pose] = values


func _save(arena: Node2D, name: String, dummies: Array[Dummy] = []) -> void:
	arena.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.get_size() == root.size, "Unexpected viewport size: " + name)
	_check(image.save_png(output_dir.path_join(name + ".png")) == OK, "Cannot save " + name)
	var world_to_screen := arena.get_viewport_transform() * arena.get_global_transform_with_canvas()
	var seats := []
	for seat in 2:
		var contact: Transform2D = arena.match_state.ground_contact(seat)
		var ground := world_to_screen * contact.origin
		var badge: Vector2 = world_to_screen * arena._hud_badge_center(seat)
		var row := {"ground": [ground.x, ground.y], "badge": [badge.x, badge.y]}
		if not dummies.is_empty():
			var actor := contact.scaled_local(Vector2(arena.match_state.facing[seat], 1.0))
			var head := Dummy.head_bounds(dummies[seat].figure, dummies[seat].head, world_to_screen * actor)
			row["head"] = [head.position.x, head.position.y, head.end.x, head.end.y]
		seats.append(row)
	frames[name] = seats


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)
