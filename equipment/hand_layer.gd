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

static var _poses: Dictionary = DATA.data.get("poses", {})
static var _textures := {}


static func applies(body: int) -> bool:
	return DATA.data.bodies.has(str(body))


## The catalog "hand" of a weapon: action (throw or shot), held angle, back mount and angle, and
## for guns the launch and flash points. Empty when the weapon is not held by the hand layer.
static func weapon(definition: Dictionary) -> Dictionary:
	return definition.get("hold", {}).get("hand", {})


static func can_kneel(body: int) -> bool:
	return _poses.has(str(body))


static func body_pose(body: int, name: String) -> Dictionary:
	return _poses.get(str(body), {}).get(name, {})


static func throw_release(body := 0) -> Vector2:
	return _point(_poses.get(str(body), {}).get("throw_release", DATA.data.throw_release))


static func is_wind_up(entry: Dictionary) -> bool:
	return entry.get("base_id", entry.id) in WIND_UP


static func _with_body_pose(entry: Dictionary) -> Dictionary:
	var result := entry.duplicate()
	var kneel: Dictionary = entry.get("kneel", {})
	result.base_id = entry.id
	result.pose = kneel.get("body", "nam")
	result.merge(kneel, true)
	return result


## The strip frame at `time` seconds into a phase. phase "draw" counts from the start of the charge,
## "fire" from the release. `hold` is the weapon's release time (MOTION.y): the last release frame
## holds until then, and the return frames follow. Returns the strip entry plus "weapon_travel",
## 0 on the back, 1 in the hand, -1 hidden (thrown).
static func frame(action: String, phase: String, time: float, hold: float, volley := false,
		body := -1) -> Dictionary:
	var strip: Array = DATA.data.strips[action]
	var release := _index(strip, RELEASE[action])
	var return_start := strip.size() - 2
	if action == "throw":
		# The extra half-body return frame has zero duration on the original strip.
		for index in range(release, strip.size()):
			if strip[index].get("return_start", false):
				return_start = index
				break
		if can_kneel(body):
			strip = strip.map(_with_body_pose)
	if phase == "draw":
		var draw_frames := strip.slice(1, release)
		var elapsed := 0.0
		var reach := 0.0
		for entry: Dictionary in draw_frames:
			if not is_wind_up(entry):
				reach += entry.ms / 1000.0
		for entry: Dictionary in draw_frames:
			elapsed += entry.ms / 1000.0
			if time < elapsed or entry == draw_frames.back():
				var result := entry.duplicate()
				result.weapon_travel = clampf(time / reach, 0.0, 1.0) if reach > 0.0 else 1.0
				return result
	var returning := strip.slice(return_start)
	var releasing := strip.slice(release, return_start)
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


static func draw_torso(canvas: CanvasItem, world: Transform2D, body: int, tint: Color,
		pose := "nam") -> void:
	var shape := body_pose(body, pose)
	var file: String = shape.get("torso", DATA.data.bodies[str(body)] + "/torso.png")
	canvas.draw_set_transform_matrix(world)
	canvas.draw_texture_rect(_texture(file), _rect(shape.get("rect", DATA.data.torso_rect)), false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Effect `key` (swing-1, flash-pow-2, pow-halo, …) with its origin at `at`.
static func draw_effect(canvas: CanvasItem, world: Transform2D, key: String, at: Vector2, tint := Color.WHITE) -> void:
	canvas.draw_set_transform_matrix(world * Transform2D(0.0, at))
	canvas.draw_texture_rect(_texture("fx/%s.png" % key), _rect(DATA.data.effects[key]), false, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## The held item of a hand weapon: its texture, grip (texture pixels) and scale (battle units per
## pixel). Guns use their catalog art; a weapon can name another texture with "held" (Lu Gạch holds
## one brick, its Pow the whole jar), with an optional "turn" in degrees added to the hand angle.
static func held_art(id: String, hand: Dictionary, pow_shot: bool) -> Dictionary:
	var key := "held_pow" if pow_shot and hand.has("held_pow") else "held"
	if hand.has(key):
		var held: Dictionary = hand[key]
		var texture = held.texture
		return {"texture": texture if texture is Texture2D else _texture_at(texture), "grip": _point(held.grip), "scale": float(held.scale),
			"turn": float(held.get("turn", 0.0))}
	var art: Dictionary = Catalog.DATA.data.art["weapon_" + id]
	return {"texture": Catalog.texture("weapon_" + id), "grip": _point(art.grip) - Vector2(art.region[0], art.region[1]),
		"scale": float(art.scale)}


## Draws the held item: from the back mount (travel 0) onto the fist of the frame (travel 1), turning
## from the back angle to the held angle, plus the frame's swivel (wind-up turns it back).
static func draw_held(canvas: CanvasItem, world: Transform2D, art: Dictionary, hand: Dictionary,
		entry: Dictionary, travel: float, tint: Color) -> void:
	var degrees := lerpf(float(hand.back_angle), float(hand.angle) + float(art.get("turn", 0.0)), travel) + float(entry.swivel)
	var at := _point(hand.back_mount).lerp(_point(entry.grip), travel)
	var texture: Texture2D = art.texture
	var base := world * Transform2D(deg_to_rad(degrees), Vector2.ONE * art.scale, 0.0, at)
	if float(art.get("assemble", 1.0)) < 1.0:
		_draw_assembling(canvas, base, art, float(art.assemble), tint)
		return
	canvas.draw_set_transform_matrix(base)
	if art.has("outline"):
		# Pow rim (Sấm Sét charge): the item's silhouette in one colour, nudged round it by `outline_width`
		# battle units, under the item.
		var rim: Color = art.outline
		var step := float(art.get("outline_width", 1.0)) / float(art.scale)
		var shape := silhouette(texture)
		for k in 8:
			canvas.draw_texture(shape, -art.grip + Vector2.from_angle(TAU * k / 8.0) * step, Color(rim, rim.a * tint.a))
	canvas.draw_texture(texture, -art.grip, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static var _silhouettes := {}


## White copy of `texture` keeping only its alpha, cached per texture: modulated, it draws a flat rim.
static func silhouette(texture: Texture2D) -> Texture2D:
	var key := texture.get_rid()
	if not _silhouettes.has(key):
		var image := texture.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		for y in image.get_height():
			for x in image.get_width():
				image.set_pixel(x, y, Color(1, 1, 1, image.get_pixel(x, y).a))
		_silhouettes[key] = ImageTexture.create_from_image(image)
	return _silhouettes[key]


## Pow lobes locking together (Boomerang): the texture splits into four quadrants round its centre that
## start pushed out and turned, then ease in (cubic out) and lock at `k` = 1.
static func _draw_assembling(canvas: CanvasItem, base: Transform2D, art: Dictionary, k: float, tint: Color) -> void:
	var texture: Texture2D = art.texture
	var size := texture.get_size()
	var centre := size * 0.5
	var settle := 1.0 - pow(1.0 - k, 3.0)
	var spread := maxf(size.x, size.y) * 0.55 * (1.0 - settle)
	var alpha := clampf(k * 4.0, 0.0, 1.0)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var region := Rect2(centre + Vector2(minf(corner.x, 0.0), minf(corner.y, 0.0)) * centre, centre)
		var turn := (1.0 - settle) * 0.8 * corner.x * corner.y
		canvas.draw_set_transform_matrix(base * Transform2D(turn, centre + corner.normalized() * spread - art.grip))
		canvas.draw_texture_rect_region(texture, Rect2(region.position - centre, region.size), region,
			Color(tint, tint.a * alpha))
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Centre of the held item as draw_held places it, in battle units (before the fighter's world transform).
static func held_center(art: Dictionary, hand: Dictionary, entry: Dictionary, travel: float) -> Vector2:
	var degrees := lerpf(float(hand.back_angle), float(hand.angle) + float(art.get("turn", 0.0)), travel) + float(entry.swivel)
	var at := _point(hand.back_mount).lerp(_point(entry.grip), travel)
	var texture: Texture2D = art.texture
	return at + ((texture.get_size() * 0.5 - art.grip) * art.scale).rotated(deg_to_rad(degrees))


## Seconds into the charge at which the held item reaches the fist (end of the draw, before the wind-up).
static func reach(action: String) -> float:
	var total := 0.0
	var strip: Array = DATA.data.strips[action]
	for entry: Dictionary in strip.slice(1, _index(strip, RELEASE[action])):
		if not entry.id in WIND_UP:
			total += entry.ms / 1000.0
	return total


## Pow charge glow behind a held item (Búa Minotaur, "pow_glow" in the catalog hand): a soft radial glow
## pulsing at 4 Hz that grows and brightens with the charge (0..1), and four embers rising from it.
static func draw_pow_glow(canvas: CanvasItem, world: Transform2D, center: Vector2, radius: float, color: Color,
		charge: float, age: float) -> void:
	var pulse := 0.5 + 0.5 * sin(age * TAU * 4.0)
	var size := radius * lerpf(0.85, 1.3, charge) * (1.0 + 0.1 * pulse)
	var alpha := lerpf(0.55, 0.95, charge) * (0.75 + 0.25 * pulse)
	canvas.draw_set_transform_matrix(world)
	canvas.draw_texture_rect(_glow_texture(), Rect2(center - Vector2.ONE * size, Vector2.ONE * size * 2.0), false,
		Color(color, alpha))
	var ember := color.lightened(0.45)
	for index in 4:
		var phase := fposmod(age * 1.1 + index * 0.25, 1.0)
		var x := center.x + (index - 1.5) * radius * 0.45 + sin(index * 2.3 + age * 5.0) * radius * 0.08
		var y := center.y - radius * 0.2 - phase * radius * 1.3
		canvas.draw_circle(Vector2(x, y), lerpf(1.2, 0.4, phase), Color(ember, (1.0 - phase) * alpha), true, -1.0, true)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Burst when the held item turns into its Pow art: a white-hot flash and a ring that widen over 0.12 s.
static func draw_pow_burst(canvas: CanvasItem, world: Transform2D, center: Vector2, radius: float, color: Color,
		age: float) -> void:
	if age < 0.0 or age >= 0.12:
		return
	var k := age / 0.12
	var size := radius * (0.6 + 1.0 * k)
	canvas.draw_set_transform_matrix(world)
	canvas.draw_texture_rect(_glow_texture(), Rect2(center - Vector2.ONE * size, Vector2.ONE * size * 2.0), false,
		Color(1.0, 0.95, 0.88, (1.0 - k) * 0.9))
	canvas.draw_arc(center, radius * (0.5 + 1.1 * k), 0.0, TAU, 40, Color(color.lightened(0.5), 1.0 - k),
		0.3 + 1.2 * (1.0 - k), true)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Pow release slash (Búa Minotaur): `slash` from the catalog places its texture centre at `at` (battle
## units, like the throw release), turned by `angle` degrees, at `scale` units per pixel. It fades out
## linearly over `fade` seconds from the release; `age` is the time since the release.
static func draw_pow_slash(canvas: CanvasItem, world: Transform2D, slash: Dictionary, age: float,
		tint: Color, offset := Vector2.ZERO) -> bool:
	var fade := float(slash.get("fade", 0.12))
	if age < 0.0 or age >= fade:
		return false
	var texture := _texture_at(slash.texture)
	canvas.draw_set_transform_matrix(world * Transform2D(deg_to_rad(float(slash.angle)),
		Vector2.ONE * float(slash.scale), 0.0, _point(slash.at) + offset))
	canvas.draw_texture(texture, -texture.get_size() * 0.5, Color(tint, tint.a * (1.0 - age / fade)))
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	return true


static var _glow: GradientTexture2D


static func _glow_texture() -> GradientTexture2D:
	if _glow == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
		_glow = GradientTexture2D.new()
		_glow.gradient = gradient
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 64
		_glow.height = 64
	return _glow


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
