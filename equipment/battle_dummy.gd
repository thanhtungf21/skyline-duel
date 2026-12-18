## SD-11 MB-23 D3: the chibi v2 battle dummy. It draws the skeleton v2 poses (D2 approved 2026-12-18,
## low hip Q12) as seat-tinted blocks (Q3) with the C0a side head, and holds the real weapon at its own
## fist (Q2). Arena builds it in place of the Model B rig only while FeatureGate "battle_dummy" is open
## (Q5), so the default match is unchanged. Rules, hitbox and launch point stay as they are: the dummy
## only changes what is drawn.
##
## Poses follow MB-23 Q10 (docs/design/vu-khi-gunny.md, "Dáng niệm lực"): rest and aim without charge
## use `nam_cho`; crawling alternates `bo_a` and `bo_b`; every weapon kneels while charging, a shot
## weapon (reference: Sấm Sét) in `quy_ban` with the weapon held in front, a thrown one (reference:
## Lu Gạch, also Pháo and Boomerang) in `quy_nem` with the arm raised back, then `quy_nha` on release.
## In `quy_nem` the near arm and the thrown weapon draw over the head (the weapon may cover the face).
## On a slope the whole body turns with `ground_contact` (Q9a) and kneels sink along the normal by the
## shift D2 measured. Hit, KO, freeze, fall and Bay reuse the transforms and tints of `AvatarRig.pose()`.
extends "res://equipment/battle_avatar.gd"

const SKELETON := "res://equipment/battle_dummy_skeleton.json"
const HEAD_DIR := "res://art/battle/dummy"
const REQUIRED := ["H_world", "lengths_H", "be_day", "giay", "nam_tay", "shoe_bone_T3r", "head", "poses"]
const IDLE_POSE := "nam_cho"
const CRAWL_POSES: Array[String] = ["bo_a", "bo_b"]
const AIM_POSES := {"shot": "quy_ban", "throw": "quy_nem"}
const RELEASE_POSE := "quy_nha"
const TRUNK := [["hong", "co", "than"], ["co", "goc_co", "co"]]
const OUTLINE_WIDTH := 0.7
## Labels of the near arm parts (upper arm ends at the elbow, forearm at the wrist, then the fist).
const NEAR_ARM := ["khuyu_g", "co_tay_g", "nam_g"]

static var _skeletons := {}

var skeleton: Dictionary
var _figures := {}
var _head: Dictionary
## The actor transform of the current `draw()`: the weapon and head stack their own placement on it.
var _actor := Transform2D.IDENTITY


func _init(outfit: Dictionary = {}, color := Color.WHITE, phase_offset := 0.0, path := SKELETON) -> void:
	super(outfit, color, phase_offset)
	skeleton = load_skeleton(path)
	if not skeleton.is_empty():
		_head = _load_head(skeleton.head, "nu" if loadout.get("frame", "") == "female" else "nam")


## The skeleton v2 data, or {} when the file is missing or lacks a required key. Cached per path.
static func load_skeleton(path := SKELETON) -> Dictionary:
	if _skeletons.has(path):
		return _skeletons[path]
	var data := {}
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary and REQUIRED.all(func(key: String) -> bool: return parsed.has(key)) \
				and (parsed.poses as Dictionary).has(IDLE_POSE):
			data = parsed
	_skeletons[path] = data
	return data


## Arena falls back to the Model B rig when this is false, so opening the gate before the data lands
## never draws an empty fighter.
static func available(path := SKELETON) -> bool:
	return not load_skeleton(path).is_empty()


## The skeleton pose for this frame. Options are the ones Arena passes to `draw()`.
func pose_name(options := {}) -> String:
	var timing := _timing(_weapon_id())
	var can_attack: bool = alive and not options.get("frozen", false) and not is_flying() \
		and not options.get("finished", false)
	var action: String = _hand().get("action", "throw")
	if can_attack and _fire < timing.y + timing.z:
		return _known(RELEASE_POSE if action == "throw" else AIM_POSES.shot)
	if can_attack and (options.get("charging", false) or _draw_time > 0.0):
		return _known(AIM_POSES.get(action, AIM_POSES.throw))
	if alive and _walk > 0.02 and not is_flying():
		return _known(CRAWL_POSES[0] if fposmod(_walk_phase, TAU) < PI else CRAWL_POSES[1])
	return IDLE_POSE


func _known(pose: String) -> String:
	return pose if (skeleton.poses as Dictionary).has(pose) else IDLE_POSE


## Joints, block parts and bounds of a pose in battle units, y down with 0 on the tì line (cached).
func figure(pose: String) -> Dictionary:
	if not _figures.has(pose):
		_figures[pose] = build(skeleton, skeleton.poses[pose].angles)
		_figures[pose].pose = pose
	return _figures[pose]


func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, angle := REST_ANGLE,
		scale_factor := 1.0, options := {}) -> void:
	if skeleton.is_empty():
		super(canvas, feet, facing, angle, scale_factor, options)
		return
	var p := pose(feet, facing, angle, scale_factor, _ground_options(options))
	var pose_key := pose_name(options)
	var contact: Transform2D = p.contact.translated_local(Vector2(0.0, normal_shift(pose_key, p.contact, facing)))
	var actor: Transform2D = contact.scaled_local(Vector2(facing, 1.0) * scale_factor) * p.root
	var shape := figure(pose_key)
	var tint: Color = accent * p.tint
	var arm_over_head := draws_above(pose_key, "near_arm", "head")
	var held_on_top: bool = arm_over_head and _hand().get("action", "") == "throw"
	_actor = actor
	canvas.draw_set_transform_matrix(actor)
	for part: Dictionary in shape.parts:
		if part.label == "khuyu_g" and not held_on_top:
			_draw_weapon(canvas, shape, options, p.tint)
		if not (arm_over_head and part.label in NEAR_ARM):
			_draw_part(canvas, part, tint)
	_draw_head(canvas, shape, p.tint)
	if arm_over_head:
		for part: Dictionary in shape.parts:
			if part.label in NEAR_ARM:
				_draw_part(canvas, part, tint)
	if held_on_top:
		_draw_weapon(canvas, shape, options, p.tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_part(canvas: CanvasItem, part: Dictionary, tint: Color) -> void:
	var fill := tint.darkened(0.35) if part.far else tint
	canvas.draw_colored_polygon(part.points, fill)
	canvas.draw_polyline(part.points + PackedVector2Array([part.points[0]]), tint.darkened(0.62),
		OUTLINE_WIDTH, true)


## True when the skeleton's `layers_back_to_front.pose_overrides` lifts `layer` above `over` in `pose`.
func draws_above(pose: String, layer: String, over: String) -> bool:
	var overrides: Dictionary = skeleton.get("layers_back_to_front", {}).get("pose_overrides", {})
	return overrides.get(pose, {}).get("draw_above", {}).get(layer, "") == over


## Q9a on a slope: the kneel sinks along the contact normal by the D2 shift for its facing, scaled by
## the slope angle against the 38.07° slope it was measured on. Flat ground and other poses get 0.
func normal_shift(pose: String, contact: Transform2D, facing: float) -> float:
	var table: Dictionary = skeleton.get("slope_normal_shift", {})
	var shifts: Dictionary = table.get("poses", {}).get(pose, {})
	if shifts.is_empty():
		return 0.0
	var reference: float = table.get("reference_deg", 38.07)
	var slope := clampf(absf(rad_to_deg(contact.get_rotation())) / reference, 0.0, 1.0)
	return float(shifts.get("right" if facing > 0.0 else "left", 0.0)) * slope


## Q2: the real weapon sits on the dummy's near fist, placed like `_hand_pose()` (held angle, art
## scale and grip), under the near arm. Only while kneeling and not after a throw has left the hand;
## the back carry is not drawn yet.
func _draw_weapon(canvas: CanvasItem, shape: Dictionary, options: Dictionary, tint: Color) -> void:
	var hand := _hand()
	if hand.is_empty() or not shape.get("pose", "").begins_with("quy_"):
		return
	# The thrown weapon has left the hand at release: the projectile carries it now.
	if shape.pose == RELEASE_POSE and hand.get("action", "") == "throw":
		return
	var art := HandLayer.held_art(_weapon_id(), hand, options.get("pow", false))
	var degrees := float(hand.angle) + float(art.get("turn", 0.0))
	var place := Transform2D(deg_to_rad(degrees), Vector2.ONE * art.scale, 0.0, shape.joints.nam_g)
	canvas.draw_set_transform_matrix(_actor * place)
	canvas.draw_texture(art.texture, -art.grip, tint)
	canvas.draw_set_transform_matrix(_actor)


func _draw_head(canvas: CanvasItem, shape: Dictionary, tint: Color) -> void:
	var neck: Vector2 = shape.joints.goc_co
	var height: float = skeleton.H_world
	if _head.is_empty():
		canvas.draw_circle(neck + Vector2(0, -height * 0.5), height * 0.5, accent.lightened(0.45) * tint)
		return
	var place := Transform2D(shape.head_angle, Vector2.ONE * float(skeleton.head.scale), 0.0, neck)
	canvas.draw_set_transform_matrix(_actor * place)
	canvas.draw_texture(_head.texture, -_head.pivot, tint)
	canvas.draw_set_transform_matrix(_actor)


static func _load_head(heads: Dictionary, sex: String) -> Dictionary:
	var entry: Dictionary = heads.get(sex, {})
	var path := HEAD_DIR.path_join(str(entry.get("sprite", "")))
	if entry.is_empty() or not ResourceLoader.exists(path):
		return {}
	var pivot: Array = entry.pivot_4x_px
	return {"texture": load(path), "pivot": Vector2(pivot[0], pivot[1])}


## Forward kinematics from the hip, then drop every point so the lowest knee, shin or shoe sits on the
## tì line (y = 0). Angles are degrees from +x, clockwise, facing right; lengths are in head heights.
static func build(data: Dictionary, angles: Dictionary) -> Dictionary:
	var unit: float = data.H_world
	var joints := fk(data.lengths_H, angles, unit)
	var parts: Array[Dictionary] = []
	_limbs(parts, joints, data, "x", unit)
	_segments(parts, joints, data.be_day, TRUNK, false, unit)
	_limbs(parts, joints, data, "g", unit)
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
	return {"parts": parts, "joints": joints, "bounds": bounds, "head_angle": deg_to_rad(angles.dau)}


static func fk(lengths: Dictionary, angles: Dictionary, unit: float) -> Dictionary:
	var joints := {"hong": Vector2.ZERO}
	joints.co = _step(lengths.than, angles.than, unit)
	joints.goc_co = joints.co + _step(lengths.co, angles.co, unit)
	for side in ["g", "x"]:
		var arm: Array = angles["tay_" + side]
		var leg: Array = angles["chan_" + side]
		var shoulder: Vector2 = joints.co + _step(lengths.vai, angles.than + 90, unit)
		var elbow := shoulder + _step(lengths.bap_tay, arm[0], unit)
		var wrist := elbow + _step(lengths.cang_tay, arm[1], unit)
		var knee := _step(lengths.dui, leg[0], unit)
		var ankle := knee + _step(lengths.cang_chan, leg[1], unit)
		joints["vai_" + side] = shoulder
		joints["khuyu_" + side] = elbow
		joints["co_tay_" + side] = wrist
		joints["nam_" + side] = wrist + _step(lengths.ban_tay * 0.5, arm[2], unit)
		joints["goi_" + side] = knee
		joints["co_chan_" + side] = ankle
		joints["mui_" + side] = ankle + _step(lengths.ban_chan, leg[2], unit)
	return joints


static func _step(length_h: float, angle_deg: float, unit: float) -> Vector2:
	return Vector2.from_angle(deg_to_rad(angle_deg)) * length_h * unit


static func _limbs(parts: Array[Dictionary], joints: Dictionary, data: Dictionary, side: String,
		unit: float) -> void:
	var far := side == "x"
	var knee := "goi_" + side
	var ankle := "co_chan_" + side
	var segments := [["hong", knee, "dui"], [knee, ankle, "cang_chan"],
		["vai_" + side, "khuyu_" + side, "bap_tay"], ["khuyu_" + side, "co_tay_" + side, "cang_tay"]]
	_segments(parts, joints, data.be_day, segments.slice(0, 2), far, unit)
	var shoe_width: float = data.giay[1] * unit
	var ankle_point: Vector2 = joints[ankle]
	var shoe_axis := ankle_point.direction_to(joints["mui_" + side]) * float(data.shoe_bone_T3r) * unit * 0.8
	parts.append({"points": _capsule(ankle_point, ankle_point + shoe_axis, shoe_width, shoe_width * 0.8),
		"far": far, "label": "giay_" + side})
	_segments(parts, joints, data.be_day, segments.slice(2), far, unit)
	var fist := "nam_" + side
	parts.append({"points": _oval(joints[fist], float(data.nam_tay) * unit * 0.5), "far": far, "label": fist})


static func _segments(parts: Array[Dictionary], joints: Dictionary, widths: Dictionary, segments: Array,
		far: bool, unit: float) -> void:
	for segment: Array in segments:
		var width: Array = widths[segment[2]]
		parts.append({"points": _capsule(joints[segment[0]], joints[segment[1]], width[0] * unit,
			width[1] * unit), "far": far, "label": segment[1]})


static func _oval(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in 32:
		points.append(center + Vector2.from_angle(TAU * index / 32.0) * radius)
	return points


static func _capsule(a: Vector2, b: Vector2, wa: float, wb: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var direction := (b - a).angle()
	for index in 13:
		points.append(b + Vector2.from_angle(direction - PI / 2.0 + PI * index / 12.0) * wb * 0.5)
	for index in 13:
		points.append(a + Vector2.from_angle(direction + PI / 2.0 + PI * index / 12.0) * wa * 0.5)
	return points
