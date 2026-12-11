## SD-11 MB-19 hand layer: the holding arm is a layer drawn over an armless B torso, one set of frames
## per mechanism (throw, shot) shared by every outfit, after DDTank 4.1 GameCharacter
## SHOWTHROWS/THROWS and SHOWGUN/SHOT. Art and timings come from the gate B draft approved on
## 2026-12-11 (tools/export_hand_layer.py → art/equipment/body/chuan/hand/hand_layer.json).
##
## Every rectangle and point is in battle units, right-facing, feet at the origin, y down: draw with
## the fighter's profile_world transform. Draw order: far arm, torso, weapon, near arm, fingers, head.
##
## Release timing N1 (user decision 2026-12-11): the throw winds up (lấy đà 1, 2) at the end of the
## draw, while the power charges, so the round still leaves on release with no delay.
const Catalog = preload("res://equipment/catalog.gd")
const ROOT := "res://art/equipment/body/chuan/hand/"
const DATA = preload("res://art/equipment/body/chuan/hand/hand_layer.json")
## Index of the first frame of the release in each strip, and of the first frame of the return.
const RELEASE := {"throw": "nem_nha", "shot": "ban_giat"}
const WIND_UP := ["nem_lay_da_1", "nem_lay_da_2"]

static var _textures := {}


static func applies(body: int) -> bool:
	return DATA.data.bodies.has(str(body))


## The catalog "hand" of a weapon: action (throw or shot), held angle, back mount and angle, and
## for guns the launch and flash points. Empty when the weapon is not held by the hand layer.
static func weapon(definition: Dictionary) -> Dictionary:
	return definition.get("hold", {}).get("hand", {})


static func throw_release() -> Vector2:
	return _point(DATA.data.throw_release)


## The strip frame at `time` seconds into a phase. phase "draw" counts from the start of the charge,
## "fire" from the release. `hold` is the weapon's release time (MOTION.y): the last release frame
## holds until then, and the return frames follow. Returns the strip entry plus "weapon_travel",
## 0 on the back, 1 in the hand, -1 hidden (thrown).
static func frame(action: String, phase: String, time: float, hold: float, volley := false) -> Dictionary:
	var strip: Array = DATA.data.strips[action]
	var release := _index(strip, RELEASE[action])
	if phase == "draw":
		var draw_frames := strip.slice(1, release)
		var elapsed := 0.0
		var reach := 0.0
		for entry: Dictionary in draw_frames:
			if not entry.id in WIND_UP:
				reach += entry.ms / 1000.0
		for entry: Dictionary in draw_frames:
			elapsed += entry.ms / 1000.0
			if time < elapsed or entry == draw_frames.back():
				var result := entry.duplicate()
				result.weapon_travel = clampf(time / reach, 0.0, 1.0) if reach > 0.0 else 1.0
				return result
	var returning := strip.slice(strip.size() - 2)
	var releasing := strip.slice(release, strip.size() - 2)
	if volley or time < hold:
		var elapsed := 0.0
		for entry: Dictionary in releasing:
			elapsed += entry.ms / 1000.0
			if (time < elapsed and not volley) or entry == releasing.back():
				var result := entry.duplicate()
				result.weapon_travel = float(entry.travel)
				return result
	var after := time - hold
	var elapsed := 0.0
	for entry: Dictionary in returning:
		elapsed += entry.ms / 1000.0
		if after < elapsed or entry == returning.back():
			var result := entry.duplicate()
			result.weapon_travel = float(entry.travel)
			return result
	return {}


## Arm layer `layer` (gan, xa, ngon) of `frame_id` for `body`. Returns false when the frame has none.
static func draw_arm(canvas: CanvasItem, world: Transform2D, body: int, frame_id: String, layer: String,
		tint: Color) -> bool:
	var rects: Dictionary = DATA.data.frames[frame_id].layers
	if not rects.has(layer):
		return false
	var name: String = DATA.data.bodies[str(body)]
	canvas.draw_set_transform_matrix(world)
	canvas.draw_texture_rect(_texture("%s/%s-%s.png" % [name, frame_id, layer]), _rect(rects[layer]), false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	return true


static func draw_torso(canvas: CanvasItem, world: Transform2D, body: int, tint: Color) -> void:
	canvas.draw_set_transform_matrix(world)
	canvas.draw_texture_rect(_texture(DATA.data.bodies[str(body)] + "/torso.png"), _rect(DATA.data.torso_rect),
		false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Effect `key` (swing-1, flash-pow-2, pow-halo, …) with its origin at `at`.
static func draw_effect(canvas: CanvasItem, world: Transform2D, key: String, at: Vector2, tint := Color.WHITE) -> void:
	canvas.draw_set_transform_matrix(world * Transform2D(0.0, at))
	canvas.draw_texture_rect(_texture("fx/%s.png" % key), _rect(DATA.data.effects[key]), false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## The held item of a hand weapon: its texture, grip (texture pixels) and scale (battle units per
## pixel). Guns use their catalog art; a weapon can name another texture with "held" (Lu Gạch holds
## one brick, its Pow the whole jar).
static func held_art(id: String, hand: Dictionary, pow_shot: bool) -> Dictionary:
	var key := "held_pow" if pow_shot and hand.has("held_pow") else "held"
	if hand.has(key):
		var held: Dictionary = hand[key]
		return {"texture": _texture_at(held.texture), "grip": _point(held.grip), "scale": float(held.scale)}
	var art: Dictionary = Catalog.DATA.data.art["weapon_" + id]
	return {"texture": Catalog.texture("weapon_" + id), "grip": _point(art.grip) - Vector2(art.region[0], art.region[1]),
		"scale": float(art.scale)}


## Draws the held item: from the back mount (travel 0) onto the fist of the frame (travel 1), turning
## from the back angle to the held angle, plus the frame's swivel (wind-up turns it back).
static func draw_held(canvas: CanvasItem, world: Transform2D, art: Dictionary, hand: Dictionary,
		entry: Dictionary, travel: float, tint: Color) -> void:
	var degrees := lerpf(float(hand.back_angle), float(hand.angle), travel) + float(entry.swivel)
	var at := _point(hand.back_mount).lerp(_point(entry.grip), travel)
	var texture: Texture2D = art.texture
	canvas.draw_set_transform_matrix(world * Transform2D(deg_to_rad(degrees), Vector2.ONE * art.scale, 0.0, at))
	canvas.draw_texture(texture, -art.grip, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func fist(frame_id: String) -> Vector2:
	return _point(DATA.data.frames[frame_id].near_fist)


static func has_fingers(frame_id: String) -> bool:
	return DATA.data.frames[frame_id].fingers


static func _index(strip: Array, id: String) -> int:
	for index in strip.size():
		if strip[index].id == id:
			return index
	return -1


static func _texture(path: String) -> Texture2D:
	return _texture_at(ROOT + path)


static func _texture_at(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]


static func _point(value: Array) -> Vector2:
	return Vector2(float(value[0]), float(value[1]))


static func _rect(value: Array) -> Rect2:
	return Rect2(value[0], value[1], value[2], value[3])
