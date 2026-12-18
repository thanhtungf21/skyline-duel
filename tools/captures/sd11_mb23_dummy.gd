extends SceneTree
## MB-23 D2 R3 · Capture the Q10 kneeling poses and the MB-21 release in Arena.
const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")
const Maps = preload("res://battle/duel_map.gd")
const Arena = preload("res://battle/arena.tscn")
const UI = preload("res://ui/duel_ui.gd")
const INPUT := "res://captures/2026-12-18/mb23-tran/out/d1/nguon"
const DRAFT := "res://captures/2026-12-18/mb23-tran/out/d2-r3/skeleton-tran-v2.json"
const Rig = preload("res://equipment/battle_avatar.gd")
const Hands = preload("res://equipment/hand_layer.gd")
const BODY_SCALE := 0.72
const FIT_LIMIT := 0.5
const WEAPONS := ["weapon_lightning", "weapon_brick", "weapon_cannon", "weapon_boomerang"]
const POSES := ["nam_cho", "bo_a", "bo_b", "quy_ban", "quy_nem", "quy_nha"]
const LOW_POSES := ["quy_ban_thap", "quy_nem_thap", "quy_nha_thap"]
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var output_dir: String
var failed := false
var frames := {}
var measurements := {}
var slope_measurements := {}
var geometry := {}
var data: Dictionary
var draft: Dictionary
var heads: Array[Dictionary]
var release_overlay := false
var windup_trials := {}
var shot_checks := {}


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
	var with_weapon := false
	var pow_art := false
	var head_canvas: Node2D
	var head_transform: Transform2D
	var near_arm_over_head := false
	var normal_shift := 0.0


	func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, _angle := REST_ANGLE,
			scale_factor := 1.0, options := {}) -> void:
		var contact: Transform2D = options.get("ground_contact", Transform2D(0.0, feet))
		var actor := contact.translated_local(Vector2(0, normal_shift)).scaled_local(Vector2(facing, 1.0) * scale_factor)
		canvas.draw_set_transform_matrix(actor)
		for part: Dictionary in figure.parts:
			if not near_arm_over_head or part.label not in ["khuyu_g", "co_tay_g", "nam_g"]:
				_draw_part(canvas, part)
		head_transform = actor * Transform2D(figure.head_angle, figure.joints.goc_co)
		if with_weapon and _hand().action == "shot":
			draw_weapon(canvas, actor)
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


	func draw_head() -> void:
		head_canvas.draw_set_transform_matrix(head_transform.scaled_local(Vector2.ONE * HEAD_SCALE))
		head_canvas.draw_texture(head.texture, -head.pivot)

		var actor := head_transform * Transform2D(figure.head_angle, figure.joints.goc_co).affine_inverse()
		if near_arm_over_head:
			head_canvas.draw_set_transform_matrix(actor)
			for part: Dictionary in figure.parts:
				if part.label in ["khuyu_g", "co_tay_g", "nam_g"]:
					_draw_part(head_canvas, part)
		if with_weapon and _hand().action == "throw":
			draw_weapon(head_canvas, actor)
		head_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


	func _draw_part(canvas: CanvasItem, part: Dictionary) -> void:
		canvas.draw_colored_polygon(part.points, tint.darkened(0.35) if part.far else tint)
		canvas.draw_polyline(part.points + PackedVector2Array([part.points[0]]),
			tint.darkened(0.62), 0.7, true)

	func weapon_place(art: Dictionary) -> Transform2D:
		var degrees := float(_hand().angle) + float(art.get("turn", 0.0))
		return Transform2D(deg_to_rad(degrees), Vector2.ONE * art.scale, 0.0, figure.joints.nam_g)


	func draw_weapon(canvas: CanvasItem, actor: Transform2D) -> void:
		var art := Hands.held_art(_weapon_id(), _hand(), pow_art)
		canvas.draw_set_transform_matrix(actor * weapon_place(art))
		canvas.draw_texture(art.texture, -art.grip)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


	func muzzle_from_art() -> Vector2:
		var hand := _hand()
		var art := Hands.held_art(_weapon_id(), hand, false)
		# The catalog flash is in the live rig's hand space. Recover the
		# texture-space point using its original grip, angle and scale.
		var original := Transform2D(deg_to_rad(hand.angle), Vector2.ONE * art.scale, 0.0,
			fixed_pose().fist)
		var flash := Vector2(hand.flash_point[0], hand.flash_point[1])
		var flash_px: Vector2 = art.grip + original.affine_inverse() * flash
		return weapon_place(art) * (flash_px - art.grip)


	static func fk(lengths: Dictionary, angles: Dictionary) -> Dictionary:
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


	static func build(data: Dictionary, angles: Dictionary) -> Dictionary:
		var joints := fk(data.xuong, angles)
		var parts: Array[Dictionary] = []
		var bones: Array = TRUNK.duplicate()
		_limbs(parts, bones, joints, data, "x")
		_segments(parts, joints, data.be_day, TRUNK, false)
		_limbs(parts, bones, joints, data, "g")
		var bottom := -INF
		for part: Dictionary in parts:
			if part.label.begins_with("giay_") or part.label.begins_with("goi_") \
					or part.label.begins_with("co_chan_"):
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
			"floor_y": bottom, "head_angle": deg_to_rad(angles.dau)}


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
		var shoe_axis := ankle_point.direction_to(toe_point) * float(data.shoe_bone_T3r) * HEAD_H * 0.8
		parts.append({"points": _capsule(ankle_point, ankle_point + shoe_axis,
			shoe_width, shoe_width * 0.8), "far": far, "label": "giay_" + side})
		_segments(parts, joints, data.be_day, segments.slice(2), far)
		var fist_radius: float = data.nam_tay * HEAD_H * 0.5
		parts.append({"points": _oval(joints[fist], Vector2.ONE * fist_radius), "far": far, "label": fist})
		bones.append_array(segments)
		bones.append_array([["co", shoulder], [wrist, fist], [ankle, toe]])


	static func _segments(parts: Array[Dictionary], joints: Dictionary, widths: Dictionary,
			segments: Array, far: bool) -> void:
		for segment: Array in segments:
			var width: Array = widths[segment[2]]
			parts.append({"points": _capsule(joints[segment[0]], joints[segment[1]],
				width[0] * HEAD_H, width[1] * HEAD_H), "far": far, "label": segment[1]})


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
		DRAFT.get_base_dir().path_join("godot"))
	if DirAccess.make_dir_recursive_absolute(output_dir) != OK:
		push_error("Cannot create " + output_dir)
		quit(1)
		return
	heads = _load_heads()
	if heads.size() != 2:
		push_error("D2 needs both prepared C0a heads")
		quit(1)
		return
	draft = _read(DRAFT)
	if draft.is_empty():
		push_error("D2 R3 needs its draft skeleton at " + DRAFT)
		quit(1)
		return
	data = {"xuong": draft.lengths_H, "be_day": draft.be_day, "giay": draft.giay,
		"nam_tay": draft.nam_tay, "shoe_bone_T3r": draft.shoe_bone_T3r}
	for key: String in POSES + LOW_POSES:
		var records: Dictionary = draft.poses if key in POSES else draft.low_variant
		var angles: Dictionary = records[key].angles
		geometry[key] = Dummy.build(data, angles)
		records[key] = _pose_record(angles, geometry[key])
	_measure_flat_poses()
	await _capture_map(Maps.Id.WIND_TEMPLE, "den", [362.0, 505.0])
	await _capture_map(Maps.Id.SKYTRAIN, "tau", [273.0, 420.0])
	_write(output_dir.path_join("so-do-chup.json"),
		{"frames": frames, "weapon_fit": measurements, "slope": slope_measurements,
			"windup_trials": windup_trials, "shot_checks": shot_checks})
	var proposed := {}
	var release_proposed := {}
	for weapon: String in WEAPONS:
		var fit: Dictionary = draft.weapon_fit[weapon]
		fit.measurements = measurements[weapon]
		for row: Dictionary in fit.measurements:
			var frame: String = row.frame
			proposed[frame] = {"near_fist": row.proposed_near_fist,
				"near_fist_low": row.low_variant.proposed_near_fist, "pose": fit.pose}
			if row.has("release"):
				release_proposed[row.release.frame] = {
					"near_fist": row.release.proposed_near_fist,
					"near_fist_low": row.low_variant.release.proposed_near_fist}
	draft.proposed_near_fist = proposed
	draft.proposed_release_near_fist = release_proposed
	# The starter loadouts exercise the kneeling frame. Both throw aiming
	# frames should use the same proposed grip once Q10 is applied.
	if not proposed.has("nem_ngam") and proposed.has("nem_ngam_nua"):
		proposed.nem_ngam = proposed.nem_ngam_nua.duplicate()
	var lightning: Array = measurements.weapon_lightning
	draft.muzzle_check = {"weapon": "weapon_lightning", "limit_world": 2.0,
		"rows": lightning, "max_world": _max_delta(lightning, false),
		"max_low_world": _max_delta(lightning, true),
		"proposed_launch_point": _launch_proposal(lightning, false),
		"proposed_launch_point_low": _launch_proposal(lightning, true)}
	_write(ProjectSettings.globalize_path(DRAFT), draft)
	quit(1 if failed else 0)


func _max_delta(rows: Array, low: bool) -> float:
	var largest := 0.0
	for row: Dictionary in rows:
		var sample: Dictionary = row.low_variant if low else row
		largest = maxf(largest, sample.art_to_muzzle_world)
	return largest


func _pose_record(angles: Dictionary, figure: Dictionary) -> Dictionary:
	var joints_h := {}
	for name: String in figure.joints:
		joints_h[name] = _xy(figure.joints[name] / Dummy.HEAD_H)
	var bounds := {}
	var figure_bounds: Rect2 = figure.bounds
	for head: Dictionary in heads:
		var head_bounds := Dummy.head_bounds(figure, head)
		var combined := figure_bounds.merge(head_bounds)
		bounds[head.sex] = {"xywh_world": _rect(combined), "height_world": combined.size.y,
			"above_floor_world": -combined.position.y, "above_hitbox_world": maxf(0.0,
				Rules.HITBOX.position.y - combined.position.y), "head_bottom_world": head_bounds.end.y}
	var knee_bottom := -INF
	var trunk_points := PackedVector2Array()
	for part: Dictionary in figure.parts:
		if part.label in ["co", "goc_co"]:
			trunk_points.append_array(part.points)
	var trunk := Geometry2D.convex_hull(trunk_points)
	var arm_overlap_area := 0.0
	var arm_below_floor := 0.0
	var far_overlap_area := 0.0
	for part: Dictionary in figure.parts:
		if part.label.begins_with("goi_") or part.label.begins_with("co_chan_"):
			for point: Vector2 in part.points:
				knee_bottom = maxf(knee_bottom, point.y)
		if part.label in ["khuyu_g", "co_tay_g", "nam_g"]:
			for point: Vector2 in part.points:
				arm_below_floor = maxf(arm_below_floor, point.y)
	arm_overlap_area = _arm_overlap(trunk, figure, "g")
	far_overlap_area = _arm_overlap(trunk, figure, "x")
	return {"angles": angles, "joints_H": joints_h, "floor_y_from_hip_H": figure.floor_y / Dummy.HEAD_H,
		"body_xywh_H": _rect(Rect2(figure_bounds.position / Dummy.HEAD_H, figure_bounds.size / Dummy.HEAD_H)),
		"bounds": bounds, "knee_shin_bottom_world": knee_bottom,
		"near_forearm_fist_over_trunk_world2": arm_overlap_area,
		"far_forearm_fist_over_trunk_world2": far_overlap_area, "near_arm_below_floor_world": arm_below_floor}


func _part(figure: Dictionary, label: String) -> PackedVector2Array:
	for part: Dictionary in figure.parts:
		if part.label == label:
			return part.points
	return PackedVector2Array()


func _arm_overlap(trunk: PackedVector2Array, figure: Dictionary, side: String) -> float:
	var forearm := _part(figure, "co_tay_" + side)
	var fist := _part(figure, "nam_" + side)
	var area := 0.0
	for outline: PackedVector2Array in Geometry2D.merge_polygons(forearm, fist):
		for intersection: PackedVector2Array in Geometry2D.intersect_polygons(trunk, outline):
			area += _polygon_area(intersection)
	return area


func _measure_flat_poses() -> void:
	for key in ["quy_nem", "quy_nem_thap"]:
		var trial: Dictionary = draft.windup_trials[key]
		var raised_angles: Dictionary = (draft.poses if key == "quy_nem" else draft.low_variant)[key].angles.duplicate(true)
		raised_angles.tay_g = trial.raised_angles
		var raised := Dummy.build(data, raised_angles)
		var overlay_angles := raised_angles.duplicate(true)
		overlay_angles.tay_g = trial.overlay_angles
		var overlay := Dummy.build(data, overlay_angles)
		var rows := []
		for seat in 2:
			for facing in [1.0, -1.0]:
				var record := _windup_check(geometry[key], facing)
				record.merge({"seat": seat + 1, "facing": facing,
					"raised": _arm_visibility(raised, heads[seat]),
					"overlay_head_only": _arm_visibility(overlay, heads[seat]),
					"overlay_drawn_percent": 100.0,
					"selected_percent": 100.0 if _arm_over_head(key) else _arm_visibility(geometry[key], heads[seat])})
				rows.append(record)
		windup_trials[key] = rows
	for key in ["quy_ban", "quy_ban_thap"]:
		shot_checks[key] = []
		for seat in 2:
			var dummy := Dummy.new(Catalog.battle_look(_loadout("weapon_lightning", seat)))
			dummy.figure = geometry[key]
			dummy.head = heads[seat]
			shot_checks[key].append(_shot_check(dummy))


func _windup_check(figure: Dictionary, facing: float) -> Dictionary:
	var j: Dictionary = figure.joints
	var wrist_gap: Vector2 = j.nam_g - j.vai_g
	var elbow_gap: Vector2 = j.khuyu_g - j.vai_g
	return {"fist_x_facing_world": j.nam_g.x * facing, "shoulder_x_facing_world": j.vai_g.x * facing,
		"fist_y_local": j.nam_g.y, "shoulder_y_local": j.vai_g.y, "elbow_y_local": j.khuyu_g.y,
		"fist_dx_unmirrored": wrist_gap.x, "fist_dy": wrist_gap.y, "elbow_dy": elbow_gap.y,
		"passes_windup": wrist_gap.x < 0.0 and wrist_gap.y < 0.0 and elbow_gap.y < 0.0}


func _arm_visibility(figure: Dictionary, head: Dictionary) -> float:
	var forearm := _part(figure, "co_tay_g")
	var fist := _part(figure, "nam_g")
	var into_head := Transform2D(figure.head_angle, figure.joints.goc_co).affine_inverse()
	var alpha: Image = head.image
	var covered := 0.0
	var total := 0
	# Sample the union of the two opaque polygons at eight samples per world unit.
	for y in range(-448, 16):
		for x in range(-168, 168):
			var point := (Vector2(x, y) + Vector2(0.5, 0.5)) / 8.0
			if not (Geometry2D.is_point_in_polygon(point, forearm) or Geometry2D.is_point_in_polygon(point, fist)):
				continue
			total += 1
			var pixel := Vector2i((into_head * point / Dummy.HEAD_SCALE + Vector2(head.pivot)).floor())
			if Rect2i(Vector2i.ZERO, alpha.get_size()).has_point(pixel):
				covered += alpha.get_pixelv(pixel).a
	return 100.0 * (1.0 - covered / total)


func _shot_check(dummy: Dummy) -> Dictionary:
	var art := Hands.held_art("lightning", dummy._hand(), false)
	var placement := dummy.weapon_place(art)
	var inverse := placement.affine_inverse()
	var weapon_image: Image = art.texture.get_image()
	var j: Dictionary = dummy.figure.joints
	var axis: Vector2 = j.nam_g.direction_to(dummy.muzzle_from_art())
	var offset: Vector2 = j.nam_x - j.nam_g
	var support_pixel := Vector2i((inverse * j.nam_x + Vector2(art.grip)).floor())
	var head_image: Image = dummy.head.image
	var head_place := Transform2D(dummy.figure.head_angle, j.goc_co).scaled_local(Vector2.ONE * Dummy.HEAD_SCALE)
	var mouth_area := 0.0
	# Nose landmarks read on the prepared C0a PNGs. Use lower-head alpha at source pixel centers.
	for y in range(114 if dummy.head.sex == "nam" else 112, head_image.get_height()):
		for x in head_image.get_width():
			if head_image.get_pixel(x, y).a == 0.0:
				continue
			var world := head_place * (Vector2(x + 0.5, y + 0.5) - Vector2(dummy.head.pivot))
			var pixel := Vector2i((inverse * world + Vector2(art.grip)).floor())
			if Rect2i(Vector2i.ZERO, weapon_image.get_size()).has_point(pixel) and weapon_image.get_pixelv(pixel).a > 0.0:
				mouth_area += Dummy.HEAD_SCALE * Dummy.HEAD_SCALE
	return {"along_world": offset.dot(axis), "axis_distance_world": absf(offset.cross(axis)),
		"held_length_world": weapon_image.get_width() * art.scale, "mouth_overlap_world2": mouth_area,
		"support_on_alpha": Rect2i(Vector2i.ZERO, weapon_image.get_size()).has_point(support_pixel)
			and weapon_image.get_pixelv(support_pixel).a > 0.0,
		"near_forward_world": j.nam_g.x - j.vai_g.x, "near_y_local": j.nam_g.y,
		"chest_y_local": (j.co.y + j.hong.y) * 0.5, "chin_y_local": j.goc_co.y,
		"elbow_below_reach_world": [_under_reach(j.vai_g, j.nam_g, j.khuyu_g),
			_under_reach(j.vai_x, j.nam_x, j.khuyu_x)],
		"forearm_trunk_world2": _forearm_overlap(dummy.figure)}


func _under_reach(shoulder: Vector2, fist: Vector2, elbow: Vector2) -> float:
	return shoulder.direction_to(fist).cross(elbow - shoulder)


func _forearm_overlap(figure: Dictionary) -> Array[float]:
	var trunk := _part(figure, "co").duplicate()
	trunk.append_array(_part(figure, "goc_co"))
	trunk = Geometry2D.convex_hull(trunk)
	var areas: Array[float] = []
	for side in ["g", "x"]:
		var area := 0.0
		for intersection: PackedVector2Array in Geometry2D.intersect_polygons(trunk, _part(figure, "co_tay_" + side)):
			area += _polygon_area(intersection)
		areas.append(area)
	return areas


func _arm_over_head(key: String) -> bool:
	var overrides: Dictionary = draft.layers_back_to_front.get("pose_overrides", {})
	return overrides.has(key.trim_suffix("_thap"))


func _polygon_area(points: PackedVector2Array) -> float:
	var sum := 0.0
	for index in points.size():
		sum += points[index].cross(points[(index + 1) % points.size()])
	return absf(sum) * 0.5


func _loadout(weapon: String, seat: int) -> Dictionary:
	var loadout := Catalog.starter(seat)
	loadout.weapon = weapon
	return loadout


func _aim_frame(rig: Rig) -> String:
	if rig.kneeling_throw():
		return "nem_ngam_nua"
	return "nem_ngam" if rig._hand().action == "throw" else "ban_ngam"


func _hold_time(rig: Rig, frame: String) -> float:
	var body: int = rig._profile_look().body
	# At exactly 100% travel, the live strip has already entered the next frame.
	# Choose the last millisecond of the aiming frame for the comparison rig.
	var latest := 0.0
	for tick in range(1, 400):
		var time := tick / 1000.0
		var entry := Hands.frame(rig._hand().action, "draw", time, 0.1, false, body)
		if entry.id == frame:
			if is_equal_approx(entry.weapon_travel, 1.0):
				return time
			latest = time
		elif latest > 0.0:
			return latest
	if latest > 0.0:
		return latest
	_check(false, "No hand frame found: " + frame)
	return 0.0


func _load_heads() -> Array[Dictionary]:
	var raw := _read(INPUT.path_join("neo.json"))
	var result: Array[Dictionary] = []
	if raw.is_empty():
		return result
	for sex in ["nam", "nu"]:
		var image := Image.load_from_file(ProjectSettings.globalize_path(INPUT.path_join("dau-%s-4x.png" % sex)))
		if image == null or image.is_empty() or image.generate_mipmaps() != OK:
			return []
		var outline := PackedVector2Array()
		for point: Array in raw[sex].outline:
			outline.append(_point(point))
		result.append({"sex": sex, "texture": ImageTexture.create_from_image(image),
			"pivot": _point(raw[sex].pivot), "outline": outline, "source_anchor": raw[sex].anchor, "image": image})
	return result


func _head_record(head: Dictionary) -> Dictionary:
	return {"anchor_c0a_px": head.source_anchor, "pivot_4x_px": _xy(head.pivot),
		"image_size_4x": _xy(head.texture.get_size()), "sprite": "dau-%s-4x.png" % head.sex}


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return raw if raw is Dictionary else {}


func _write(path: String, value: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	_check(file != null, "Cannot write " + path)
	if file != null:
		file.store_line(JSON.stringify(value, "\t"))


func _point(values: Array) -> Vector2:
	return Vector2(values[0], values[1])


func _xy(value: Vector2) -> Array:
	return [value.x, value.y]


func _rect(value: Rect2) -> Array:
	return [value.position.x, value.position.y, value.size.x, value.size.y]


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)


func _capture_map(map_id: Maps.Id, name: String, spots: Array) -> void:
	for weapon: String in WEAPONS:
		await _capture_weapon(map_id, name, spots, weapon)


func _capture_weapon(map_id: Maps.Id, name: String, spots: Array, weapon: String) -> void:
	var arena := Arena.instantiate()
	arena.map_id = map_id
	var loadouts: Array[Dictionary] = [_loadout(weapon, 0), _loadout(weapon, 1)]
	arena.fighter_loadouts = loadouts
	root.add_child(arena)
	arena.process_mode = Node.PROCESS_MODE_DISABLED
	var state: Rules = arena.match_state
	state.active = 0
	state.wind = 0.0
	var originals: Array = arena.rigs.duplicate()
	var fit: Dictionary = draft.weapon_fit[weapon]
	var launch_before := []
	var fixed_before := []
	var dummies: Array[Dummy] = []
	var overlay := CanvasGroup.new()
	overlay.self_modulate.a = 0.5
	var overlay_canvas := Node2D.new()
	overlay.add_child(overlay_canvas)
	overlay.hide()
	var markers := Node2D.new()
	markers.hide()
	for seat in 2:
		var x: float = spots[seat]
		var y := state._ground_below(x, -INF)
		_check(is_finite(y) and y < Maps.HEIGHT, "Seat has no floor on " + name)
		state.feet[seat] = Vector2(x, y)
		var original: Rig = originals[seat]
		var pose := original.fixed_pose()
		_check(not pose.is_empty(), "Missing fixed pose: " + weapon)
		var aim_frame := _aim_frame(original)
		var aim_time := _hold_time(original, aim_frame)
		original.advance_weapon(aim_time, true)
		fixed_before.append(pose)
		launch_before.append([state.muzzle_at(seat, 1.0), state.muzzle_at(seat, -1.0)])
		var dummy := Dummy.new(original.loadout)
		dummy.hidden = original.hidden
		dummy.tint = UI.PLAYERS[seat]
		dummy.head = heads[seat]
		dummy.figure = geometry[fit.pose]
		dummy.head_canvas = Node2D.new()
		dummy.head_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		dummy.head_canvas.draw.connect(dummy.draw_head)
		arena.add_child(dummy.head_canvas)
		dummy.pow_art = original._hand().has("held_pow")
		var hold_entry := Hands.frame(original._hand().action, "draw", aim_time, 0.1, false,
			original._profile_look().body)
		_check(hold_entry.id == aim_frame and _point(hold_entry.grip) == pose.fist,
			"Visible grip differs from fixed_pose: " + weapon)
		dummies.append(dummy)
	arena.add_child(overlay)
	arena.add_child(markers)
	overlay_canvas.draw.connect(_draw_originals.bind(overlay_canvas, originals, state))
	markers.draw.connect(_draw_markers.bind(markers, dummies, originals, state))
	arena.rigs.assign(dummies)
	var temple := map_id == Maps.Id.WIND_TEMPLE
	var key: String = fit.pose
	var rows: Array = measurements.get_or_add(weapon, [])
	for size: Vector2i in SIZES:
		root.size = size
		await process_frame
		arena._snap_camera()
		for mirrored in 2:
			for seat in 2:
				state.facing[seat] = 1.0 if seat == mirrored else -1.0
			arena._refresh_hud()
			var suffix := "-quay-trai" if mirrored else ""
			overlay.hide()
			markers.hide()
			if weapon == "weapon_lightning":
				for pose_key: String in POSES + LOW_POSES:
					if pose_key == "quy_nem" or pose_key == "quy_nha" or pose_key.ends_with("_thap"):
						continue
					await _capture_pose(arena, name, pose_key, suffix, size, dummies, originals)
			if weapon == "weapon_brick":
				for pose_key in ["quy_nem", "quy_nha"]:
					await _capture_pose(arena, name, pose_key, suffix, size, dummies, originals)
			var pose_keys: Array = [key] if fit.action == "shot" else [key, "quy_nha"]
			for low in [false, true]:
				if low and weapon not in ["weapon_lightning", "weapon_brick"]:
					continue
				for pose_key: String in pose_keys:
					var geometry_key := pose_key + ("_thap" if low else "")
					for dummy: Dummy in dummies:
						_set_figure(dummy, state, dummies.find(dummy), geometry_key)
						dummy.guides = false
						dummy.with_weapon = true
					release_overlay = pose_key == "quy_nha"
					var stem := "%s-%02d-%s-%s%s" % [name, POSES.find(pose_key) + 1, geometry_key,
						weapon.trim_prefix("weapon_"), suffix]
					markers.show()
					await _save(arena, stem + "-vu-khi", size, dummies, originals)
					overlay.show()
					markers.show()
					await _save(arena, stem + "-chong", size, dummies, originals)
					overlay.hide()
					markers.hide()
					if temple and not release_overlay and weapon in ["weapon_lightning", "weapon_brick"]:
						await _capture_slope(arena, stem, size, geometry_key, dummies, originals)
				if low:
					for pose_key: String in pose_keys:
						await _capture_pose(arena, name, pose_key + "_thap", suffix, size, dummies, originals)
			for seat in 2:
				var dummy := dummies[seat]
				var old: Vector2 = launch_before[seat][0 if seat == mirrored else 1]
				_check(dummy.fixed_pose() == fixed_before[seat], "fixed_pose changed: " + weapon)
				_check(old == state.muzzle_at(seat, state.facing[seat]), "muzzle_at changed: " + weapon)
				if size.x == 960:
					_set_figure(dummy, state, seat, key)
					var row := _weapon_row(state, name, seat, dummy, originals[seat], old)
					_set_figure(dummy, state, seat, key + "_thap")
					row.low_variant = _weapon_row(state, name, seat, dummy, originals[seat], old, true)
					rows.append(row)
	arena.queue_free()
	await process_frame


func _capture_pose(arena: Node2D, map_name: String, key: String, suffix: String, size: Vector2i,
		dummies: Array[Dummy], originals: Array) -> void:
	var state: Rules = arena.match_state
	var index := POSES.find(key.trim_suffix("_thap")) + 1
	var stem := "%s-%02d-%s%s" % [map_name, index, key, suffix]
	for clean in [false, true]:
		for dummy: Dummy in dummies:
			_set_figure(dummy, state, dummies.find(dummy), key)
			dummy.with_weapon = false
			dummy.guides = not clean
		await _save(arena, stem + ("-sach" if clean else ""), size, dummies, originals)
	if map_name == "tau" and size.x == 960 and draft.windup_trials.has(key):
		var record: Dictionary = (draft.poses if key in POSES else draft.low_variant)[key]
		var angles: Dictionary = record.angles.duplicate(true)
		angles.tay_g = draft.windup_trials[key].raised_angles
		var raised := Dummy.build(data, angles)
		for dummy: Dummy in dummies:
			dummy.figure = raised
			dummy.near_arm_over_head = false
		await _save(arena, stem + "-thu-a-sach", size, dummies, originals)


func _capture_slope(arena: Node2D, stem: String, size: Vector2i, key: String,
		dummies: Array[Dummy], originals: Array) -> void:
	var state: Rules = arena.match_state
	for seat in 2:
		var dummy := dummies[seat]
		dummy.with_weapon = false
		dummy.guides = true
		if size.x == 960:
			var rows: Array = slope_measurements.get_or_add(key, [])
			rows.append({"seat": seat + 1, "facing": state.facing[seat],
				"slope_deg": rad_to_deg(state.ground_contact(seat).get_rotation()),
				"normal_shift": dummy.normal_shift,
				"feet_contacts": _support_depths(state, seat, dummy)})
	await _save(arena, stem + "-doc-a", size, dummies, originals)


func _set_figure(dummy: Dummy, state: Rules, seat: int, key: String) -> void:
	dummy.figure = geometry[key]
	dummy.normal_shift = 0.0
	dummy.near_arm_over_head = _arm_over_head(key)
	if absf(rad_to_deg(state.ground_contact(seat).get_rotation()) - 38.07) > 0.1:
		return
	var profile: Dictionary = draft.slope_variant.get(key, {})
	var variant: Dictionary = profile.get("right" if state.facing[seat] > 0 else "left", {})
	if not variant.is_empty():
		var angles: Dictionary = (draft.poses if key in POSES else draft.low_variant)[key].angles.duplicate(true)
		angles.chan_g = variant.chan_g
		angles.chan_x = variant.chan_x
		dummy.figure = Dummy.build(data, angles)
		dummy.normal_shift = variant.normal_shift_world


func _support_depths(state: Rules, seat: int, dummy: Dummy) -> Dictionary:
	var actor := _dummy_actor(state, seat, dummy)
	var result := {}
	var terrain: Array[Rect2] = []
	for rect: Rect2 in state.terrain:
		if rect.end.x > actor.origin.x - 45.0 and rect.position.x < actor.origin.x + 45.0:
			terrain.append(rect)
	for part: Dictionary in dummy.figure.parts:
		if part.label not in ["goi_x", "goi_g", "co_chan_x", "co_chan_g", "giay_x", "giay_g"]:
			continue
		var deepest := -INF
		var points: PackedVector2Array = part.points
		for i in points.size():
			var a := actor * points[i]
			var b := actor * points[(i + 1) % points.size()]
			var cuts: Array[float] = [0.0, 1.0]
			if not is_equal_approx(a.x, b.x):
				for rect in terrain:
					for x in [rect.position.x, rect.end.x]:
						var t := (float(x) - a.x) / (b.x - a.x)
						if t > 0.0 and t < 1.0:
							cuts.append(t)
			cuts.sort()
			for j in cuts.size() - 1:
				var start := cuts[j]
				var end := cuts[j + 1]
				var x := lerpf(a.x, b.x, (start + end) * 0.5)
				var surface := state._contact_surface(x, state.feet[seat].y - 48.0,
					state.feet[seat].y + 48.0, terrain)
				if is_finite(surface):
					deepest = maxf(deepest, maxf(lerpf(a.y, b.y, start), lerpf(a.y, b.y, end)) - surface)
		result[part.label] = {"terrain_depth_world": deepest if is_finite(deepest) else null}
	return result


func _weapon_row(state: Rules, map_name: String, seat: int, dummy: Dummy, original: Rig,
		muzzle_before: Vector2, low := false) -> Dictionary:
	var actor := _dummy_actor(state, seat, dummy)
	var visual := _visual_actor(state, seat)
	var fixed := original.fixed_pose()
	var local_fist: Vector2 = dummy.figure.joints.nam_g
	var fist := actor * local_fist
	var target := visual * Vector2(fixed.fist)
	var muzzle := state.muzzle_at(seat, state.facing[seat])
	var row := {"map": map_name, "seat": seat + 1, "facing": state.facing[seat],
		"frame": _aim_frame(original), "outfit": original.loadout,
		"fixed_fist": _xy(fixed.fist), "fixed_fist_world": _xy(target),
		"nam_g_from_feet": _xy(fist - state.feet[seat]), "nam_g_world": _xy(fist),
		"proposed_near_fist": _xy(local_fist - Vector2(0, Rig.GROUND_SINK)),
		"grip_delta_world": fist.distance_to(target), "muzzle_before": _xy(muzzle_before),
		"muzzle_after": _xy(muzzle), "fixed_pose_equal": dummy.fixed_pose() == fixed}
	if dummy._hand().action == "shot":
		var flash := actor * dummy.muzzle_from_art()
		row.flash_from_art_world = _xy(flash)
		row.flash_in_rules_launch_space = _xy((flash - state.feet[seat]).rotated(
			-state.ground_contact(seat).get_rotation()) * Vector2(state.facing[seat], 1.0))
		row.current_launch_point = _xy(state.muzzle_offset(seat))
		row.art_to_muzzle_world = flash.distance_to(muzzle)
	else:
		var art := Hands.held_art(dummy._weapon_id(), dummy._hand(), dummy.pow_art)
		var center: Vector2 = actor * (dummy.weapon_place(art)
			* (Vector2(art.texture.get_size()) * 0.5 - Vector2(art.grip)))
		row.held_art = "held_pow" if dummy.pow_art else "held"
		row.held_center_world = _xy(center)
		row.art_to_muzzle_world = center.distance_to(muzzle)
		var body: int = original._profile_look().body
		var frame := Hands.frame("throw", "fire", 0.0, 0.1, false, body)
		var release_fist: Vector2 = geometry.quy_nha_thap.joints.nam_g if low else geometry.quy_nha.joints.nam_g
		var dummy_release := _actor(state, seat) * release_fist
		var rig_release := visual * Hands.fist(frame.id)
		var throw_release := visual * Hands.throw_release(body)
		var gap := dummy_release.distance_to(rig_release)
		row.release = {"frame": frame.id, "dummy_fist_world": _xy(dummy_release),
			"rig_fist_world": _xy(rig_release), "throw_release_world": _xy(throw_release),
			"proposed_near_fist": _xy(release_fist - Vector2(0, Rig.GROUND_SINK)),
			"rig_release_fist_delta_world": gap, "release_delta_world": dummy_release.distance_to(throw_release),
			"passes": gap <= FIT_LIMIT}
	return row


func _launch_proposal(rows: Array, low: bool) -> Dictionary:
	var candidates: Array[Vector2] = []
	for entry: Dictionary in rows:
		var row: Dictionary = entry.low_variant if low else entry
		candidates.append(_point(row.flash_in_rules_launch_space))
	var bounds := Rect2(candidates[0], Vector2.ZERO)
	for point in candidates:
		bounds = bounds.expand(point)
	var proposal := bounds.get_center()
	var old := _point(rows[0].current_launch_point)
	var max_error := 0.0
	var errors := []
	for i in candidates.size():
		var row: Dictionary = rows[i].low_variant if low else rows[i]
		var error := candidates[i].distance_to(proposal)
		max_error = maxf(max_error, error)
		errors.append({"map": row.map, "seat": row.seat, "facing": row.facing, "world": error})
	return {"current": _xy(old), "proposed": _xy(proposal), "shift": _xy(proposal - old),
		"current_catalog": Catalog.item("weapon_lightning").hold.launch_point,
		"proposed_catalog": _xy(proposal - Vector2(0, Rig.GROUND_SINK)),
		"shift_length_world": proposal.distance_to(old), "max_error_world": max_error,
		"errors": errors, "before": _simulate_lightning(old), "after": _simulate_lightning(proposal)}


func _simulate_lightning(launch: Vector2) -> Dictionary:
	var state := Rules.new(42, Maps.Id.SKYTRAIN)
	for seat in 2:
		var x := 273.0 if seat == 0 else 420.0
		state.feet[seat] = Vector2(x, state._ground_below(x, -INF))
		state.weapons[seat] = Economy.weapon_config(_loadout("weapon_lightning", seat))
	state.weapons[0].launch_point = _xy(launch)
	state.active = 0
	state.facing[0] = 1.0
	state.wind = 0.0
	var origin := state.muzzle()
	state.fire(45.0, 0.5)
	for tick in 3600:
		if state.phase != Rules.Phase.FLIGHT or state.has_impact:
			break
		state.advance_shot()
	return {"origin": _xy(origin), "impact": _xy(state.impact) if state.has_impact else null,
		"has_impact": state.has_impact}


func _dummy_actor(state: Rules, seat: int, dummy: Dummy) -> Transform2D:
	return _actor(state, seat).translated_local(Vector2(0, dummy.normal_shift))


func _actor(state: Rules, seat: int) -> Transform2D:
	return state.ground_contact(seat).scaled_local(Vector2(state.facing[seat], 1))


func _visual_actor(state: Rules, seat: int) -> Transform2D:
	return _actor(state, seat).translated_local(Vector2(0, Rig.GROUND_SINK))


func _overlay_fist(rig: Rig) -> Vector2:
	if release_overlay:
		var entry := Hands.frame("throw", "fire", 0.0, 0.1, false, rig._profile_look().body)
		return Hands.fist(entry.id)
	return rig.fixed_pose().fist


func _draw_originals(canvas: Node2D, originals: Array, state: Rules) -> void:
	for seat in [1, 0]:
		var rig: Rig = originals[seat]
		if release_overlay:
			rig.play_fire()
		rig.draw(canvas, state.feet[seat], state.facing[seat], Rig.REST_ANGLE, 1.0,
			{"ground_contact": state.ground_contact(seat), "muzzle_world": state.muzzle_at(seat, state.facing[seat]),
				"charging": not release_overlay, "pow": rig._hand().has("held_pow"), "hide_shadow": true})


func _draw_markers(canvas: Node2D, dummies: Array[Dummy], originals: Array, state: Rules) -> void:
	for seat in 2:
		var actor := _dummy_actor(state, seat, dummies[seat])
		if dummies[seat]._hand().action == "shot":
			var support := actor * Vector2(dummies[seat].figure.joints.nam_x)
			canvas.draw_circle(support, 2.0, Color("#40ff65"), true, -1, true)
		if not canvas.get_parent().get_child(-2).visible:
			continue
		var rig := _visual_actor(state, seat) * _overlay_fist(originals[seat])
		var dummy := actor * Vector2(dummies[seat].figure.joints.nam_g)
		var muzzle := state.muzzle_at(seat, state.facing[seat])
		canvas.draw_arc(rig, 3.0, 0, TAU, 24, Color("#ffe04a"), 1.2, true)
		canvas.draw_circle(dummy, 1.55, Color("#4cdfff"), true, -1, true)
		canvas.draw_line(muzzle - Vector2(2, 0), muzzle + Vector2(2, 0), Color("#ff5050"), 1.4, true)
		canvas.draw_line(muzzle - Vector2(0, 2), muzzle + Vector2(0, 2), Color("#ff5050"), 1.4, true)


func _save(arena: Node2D, stem: String, size: Vector2i, dummies: Array[Dummy], originals: Array) -> void:
	var name := "%s-%d" % [stem, size.x]
	arena.queue_redraw()
	for dummy: Dummy in dummies:
		dummy.head_canvas.queue_redraw()
	var overlay: CanvasGroup = arena.get_child(-2)
	overlay.get_child(0).queue_redraw()
	arena.get_child(-1).queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.get_size() == size, "Unexpected viewport size: " + name)
	_check(image.save_png(output_dir.path_join(name + ".png")) == OK, "Cannot save " + name)
	var to_screen := arena.get_global_transform_with_canvas()
	var state: Rules = arena.match_state
	var seats := []
	for seat in 2:
		var dummy := dummies[seat]
		var actor := _dummy_actor(state, seat, dummy)
		var target := _overlay_fist(originals[seat]) if arena.get_child(-1).visible else Vector2.ZERO
		var head := Dummy.head_bounds(dummy.figure, dummy.head, to_screen * actor)
		seats.append({"ground": _xy(to_screen * actor.origin), "head_xywh": _rect(head),
			"nam_g": _xy(to_screen * (actor * dummy.figure.joints.nam_g)),
			"fixed_fist": _xy(to_screen * (_visual_actor(state, seat) * target)),
			"muzzle": _xy(to_screen * state.muzzle_at(seat, state.facing[seat]))})
	frames[name] = seats
