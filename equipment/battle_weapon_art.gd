extends RefCounted
## Battle-only presentation. Sizes and attachment points are in the avatar's right-facing space.

const Catalog = preload("res://equipment/catalog.gd")
const OUTLINE := Color("#26263b")
const ITEMS := {
	"brick": {"style": "kit", "size": 23.76, "color": Color("#ee996b")},
	"minotaur": {"style": "kit", "size": 25.08, "color": Color("#9a63c9")},
	"boomerang": {"style": "kit", "size": 24.42, "color": Color("#f0609a")},
	# Cast-iron cannon slung on a strap; one near hand on the grip. Bomb on a normal shot, torpedo on Pow.
	"grenade": {"style": "barrel", "size": 28.0, "color": Color("#6b7079"), "pivot": Vector2(0.855, 0.419),
		"one_hand": true},
	# Firework tube across the back; drawn through a point in front of the chest, held like the gun.
	# Red-orange like the approved red tube and its shell, so impact chips no longer read blue.
	"cannon": {"style": "barrel", "size": 28.0, "color": Color("#f0603c")},
	"dart": {"style": "quiver", "size": 18.0, "color": Color("#cf9cf8")},
	"medicine": {"style": "kit", "size": 18.0, "color": Color("#ffc98e")},
	"arsenal": {"style": "kit", "size": 18.0, "color": Color("#e2b5fd")},
	# Short gun: slung muzzle-back and mirrored along its barrel (carry_flip in weapon_fit.json).
	"lightning": {"style": "staff", "size": 28.0, "color": Color("#ffe376")},
	"tv": {"style": "screen", "size": 20.0, "color": Color("#6deeda")},
	"fruit": {"style": "kit", "size": 19.0, "color": Color("#ffc581")},
}
## Lựu Đạn rounds are drawn 1.25 times larger than their first art (bomb and torpedo alike).
const GRENADE_SHOT_SCALE := 1.25
const SHOT_STYLES := ["cannon", "grenade", "lightning"]
## Lu Gạch (SD-11, approved 2026-12-11): a normal shot throws one hot brick, a Pow throws the whole jar as a
## single projectile. `length` is the long side in battle px, `spin` turns per second, `angle` offsets the
## sprite so the brick flies along its length. Hit frames hang off the bottom centre of the sprite.
const BRICK_ART := {
	"brick": {"texture": preload("res://art/equipment/arsenal/brick/gach.png"), "length": 15.0,
		"spin": 2.0, "angle": 20.0, "tail": 2.15},
	"jar": {"texture": preload("res://art/equipment/arsenal/brick/lu_pow.png"), "length": 25.41,
		"spin": 1.0, "angle": 0.0, "tail": 1.95},
}
const BRICK_TRAIL := preload("res://art/equipment/arsenal/brick/vet.png")
const BRICK_BLAST_TIMES := {"normal": [0.0, 0.08, 0.17, 0.31, 0.46], "pow": [0.0, 0.14, 0.25, 0.42, 0.60]}
const BRICK_BLAST_WIDTHS := {"normal": [34.0, 43.0, 53.0, 59.0], "pow": [52.0, 61.0, 66.0, 71.0]}
const BRICK_BLAST := {
	"normal": [preload("res://art/equipment/arsenal/brick/no_thuong_0.png"),
		preload("res://art/equipment/arsenal/brick/no_thuong_1.png"),
		preload("res://art/equipment/arsenal/brick/no_thuong_2.png"),
		preload("res://art/equipment/arsenal/brick/no_thuong_3.png")],
	"pow": [preload("res://art/equipment/arsenal/brick/no_pow_0.png"),
		preload("res://art/equipment/arsenal/brick/no_pow_1.png"),
		preload("res://art/equipment/arsenal/brick/no_pow_2.png"),
		preload("res://art/equipment/arsenal/brick/no_pow_3.png")],
}
## Búa Minotaur (SD-11, approved 2026-12-11): a normal shot throws the spinning hammer, a Pow throws one flame
## bull head that follows its heading. `length` is the long side in battle px, `spin` turns per second.
const MINOTAUR_ART := {
	"hammer": {"texture": preload("res://art/equipment/arsenal/minotaur/bua.png"), "length": 25.08,
		"spin": 2.0, "angle": 0.0, "tail": 1.65,
		"trail": preload("res://art/equipment/arsenal/minotaur/vet_thuong.png")},
	"bull": {"texture": preload("res://art/equipment/arsenal/minotaur/dau_bo.png"), "length": 26.4,
		"spin": 0.0, "angle": 0.0, "tail": 1.65,
		"trail": preload("res://art/equipment/arsenal/minotaur/vet_pow.png")},
}
const MINOTAUR_BLAST_TIMES := {"normal": [0.0, 0.08, 0.18, 0.32, 0.46], "pow": [0.0, 0.12, 0.20, 0.42, 0.58]}
const MINOTAUR_BLAST_WIDTHS := {"normal": [31.0, 49.0, 55.0, 59.0], "pow": [32.0, 46.0, 55.0, 59.0]}
const MINOTAUR_BLAST := {
	"normal": [preload("res://art/equipment/arsenal/minotaur/no_thuong_0.png"),
		preload("res://art/equipment/arsenal/minotaur/no_thuong_1.png"),
		preload("res://art/equipment/arsenal/minotaur/no_thuong_2.png"),
		preload("res://art/equipment/arsenal/minotaur/no_thuong_3.png")],
	"pow": [preload("res://art/equipment/arsenal/minotaur/no_pow_0.png"),
		preload("res://art/equipment/arsenal/minotaur/no_pow_1.png"),
		preload("res://art/equipment/arsenal/minotaur/no_pow_2.png"),
		preload("res://art/equipment/arsenal/minotaur/no_pow_3.png")],
}
## Boomerang (SD-11, approved 2026-12-11): a normal shot throws the three-wing Y (2 turns/s), a Pow throws the
## four-lobe star (4 turns/s) inside a pink halo that does not spin. Same crater for both. Hit frames hang 62% down.
const BOOMERANG_ART := {
	"normal": {"texture": preload("res://art/equipment/arsenal/boomerang/boomerang.png"), "length": 24.42,
		"spin": 2.0, "angle": 0.0, "trail": Color("#ff8ec0"), "trail_width": 1.4},
	"pow": {"texture": preload("res://art/equipment/arsenal/boomerang/boomerang_pow.png"), "length": 26.07,
		"spin": 4.0, "angle": 0.0, "trail": Color("#ffd65c"), "trail_width": 2.4},
}
const BOOMERANG_HALO := Color("#ff6fb0")
const BOOMERANG_HALO_RADIUS := 0.67
const BOOMERANG_BLAST_TIMES := {"normal": [0.0, 0.08, 0.18, 0.32, 0.46], "pow": [0.0, 0.12, 0.20, 0.42, 0.58]}
const BOOMERANG_BLAST_WIDTHS := {"normal": [51.0, 50.0, 50.0, 51.7], "pow": [62.8, 63.5, 61.6, 66.0]}
const BOOMERANG_BLAST := {
	"normal": [preload("res://art/equipment/arsenal/boomerang/no_thuong_0.png"),
		preload("res://art/equipment/arsenal/boomerang/no_thuong_1.png"),
		preload("res://art/equipment/arsenal/boomerang/no_thuong_2.png"),
		preload("res://art/equipment/arsenal/boomerang/no_thuong_3.png")],
	"pow": [preload("res://art/equipment/arsenal/boomerang/no_pow_0.png"),
		preload("res://art/equipment/arsenal/boomerang/no_pow_1.png"),
		preload("res://art/equipment/arsenal/boomerang/no_pow_2.png"),
		preload("res://art/equipment/arsenal/boomerang/no_pow_3.png")],
}
## Beam art drawn as the shot head (SD-11 shot effects): the glowing ball's place in the sprite
## (0–1, lands on the flight point) and the trail colour.
const SHOT_ART := {
	"cannon": {"texture": preload("res://art/equipment/arsenal/shots/cannon.png"),
		"ball": Vector2(0.683, 0.504), "trail": Color("#ff9d31")},
	"lightning": {"texture": preload("res://art/equipment/arsenal/shots/lightning.png"),
		"ball": Vector2(0.665, 0.503), "trail": Color("#59e9ff")},
}
const SHOT_LENGTH := 40.0
## Pow reads from the first frame: bigger head with a halo, thicker and brighter trail.
const POW_SHOT_SCALE := 1.4
const POW_TRAIL_WIDTH := 1.7
const SHOT_SPARK := Color("#fff5cf")
const BOOST_RING := Color("#ffc15a")
const SHOT_INK := Color("#17284b")
const ELECTRIC := Color("#ffd326")
const ELECTRIC_CORE := Color("#fff5a3")
const ELECTRIC_EDGE := Color("#60441d")
const ELECTRIC_TICKS := 12.0
const KIT_LIDS := {"medicine": Color("#879254"), "arsenal": Color("#424e98")}
const IMPACT_DUST := Color("#ddab79")
## Per-weapon placement tuned by dragging in tools/weapon_fit_editor.tscn, merged over ITEMS:
## size (when changed there); carry_flip; mount_turn, mount_shift (slung on the back);
## side_turn, side_shift (mid-draw, from the shoulder); hand, brace (barrel and staff: both palms
## in sprite units from the pivot).
const FIT_PATH := "res://equipment/weapon_fit.json"
const FIT_DATA = preload("res://equipment/weapon_fit.json")
const FIT_VECTORS := ["mount_shift", "side_shift", "hand", "brace"]
static var fit: Dictionary = _parse_fit(FIT_DATA.data)


## ITEMS entry with its tuned fit on top.
static func item(id: String) -> Dictionary:
	var merged: Dictionary = ITEMS.get(id, {}).duplicate()
	merged.merge(fit.get(id, {}), true)
	return merged


static func _parse_fit(data: Dictionary) -> Dictionary:
	var parsed := {}
	for id: String in data:
		var entry: Dictionary = data[id].duplicate()
		for key: String in FIT_VECTORS:
			if entry.has(key):
				entry[key] = Vector2(entry[key][0], entry[key][1])
		parsed[id] = entry
	return parsed


## Writes the current fit back to FIT_PATH, vectors as [x, y] rounded to 0.001.
static func save_fit() -> Error:
	var out := {}
	for id: String in fit:
		var entry := {}
		for key: String in fit[id]:
			var value = fit[id][key]
			if value is Vector2:
				value = [snappedf(value.x, 0.001), snappedf(value.y, 0.001)]
			elif value is float:
				value = snappedf(value, 0.001)
			entry[key] = value
		out[id] = entry
	var file := FileAccess.open(FIT_PATH, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(out, "  ", true) + "\n")
	return OK


static func art_size(id: String) -> Vector2:
	var size := Catalog.texture("weapon_" + id).get_size()
	return size * (item(id).size / maxf(size.x, size.y))


static func sprite(canvas: CanvasItem, id: String, transform: Transform2D,
		pivot: Vector2, tint := Color.WHITE) -> void:
	var size := art_size(id)
	canvas.draw_set_transform_matrix(transform)
	canvas.draw_texture_rect(Catalog.texture("weapon_" + id), Rect2(-size * pivot, size), false, tint)


static func opened_kit(canvas: CanvasItem, id: String, transform: Transform2D, tint: Color) -> void:
	var size := art_size(id)
	sprite(canvas, id, transform, Vector2(0.5, 1), tint)
	if KIT_LIDS.has(id):
		var hinge := Vector2(size.x * 0.37, -size.y * 0.82)
		var lid := PackedVector2Array([
			hinge, hinge + Vector2(-2, -4), hinge + Vector2(-size.x * 0.76, -3),
			hinge + Vector2(-size.x * 0.74, 1), hinge + Vector2(-1, 2), hinge])
		canvas.draw_colored_polygon(lid, KIT_LIDS[id] * tint)
		canvas.draw_polyline(lid, OUTLINE * tint, 1.1, true)


static func payload_color(id: String, lane := 0, power_shot := false) -> Color:
	if id == "fruit" and power_shot:
		return [Color("#f98d91"), Color("#c3a0fa"), Color("#ffba69")][lane + 1]
	return ITEMS.get(id, {}).get("color", Color("#e9bf83"))


## Flying shot of the weapon `id`, the one entry point the arena calls for every weapon.
## `pow_shot`: Rage armed; `power_shot`: the three-way Pow (lane colours); `boosted`: a damage item
## is on (+ST ring); `spin` already 0 in reduced motion.
static func shot(canvas: CanvasItem, id: String, point: Vector2, velocity: Vector2, lane: int,
		scale: float, pow_shot: bool, power_shot: bool, boosted: bool, spin: float, reduced: bool) -> void:
	if id == "grenade":
		if pow_shot:
			torpedo(canvas, point, velocity, scale * 1.25 * GRENADE_SHOT_SCALE)
		else:
			bomb(canvas, point, spin, scale * GRENADE_SHOT_SCALE, boosted)
	elif SHOT_ART.has(id):
		beam_shot(canvas, id, point, velocity, pow_shot, reduced, boosted)
	elif id == "brick":
		brick_shot(canvas, point, velocity, pow_shot, boosted, spin, reduced)
	elif id == "minotaur":
		minotaur_shot(canvas, point, velocity, pow_shot, boosted, spin, reduced)
	elif id == "boomerang":
		boomerang_shot(canvas, point, velocity, pow_shot, boosted, spin)
	else:
		projectile(canvas, id, point, velocity, lane, power_shot, 1.0, spin)


## One trail point of a normal-ammo flight. `previous` is null when the point before it is missing
## or off the field; `index` counts from the oldest of `count` trail points.
static func trail_point(canvas: CanvasItem, id: String, previous: Variant, point: Vector2, alpha: float,
		index: int, count: int, lane: int, pow_shot: bool, power_shot: bool, age: float, reduced: bool) -> void:
	if id == "tv":
		canvas.draw_rect(Rect2(point - Vector2.ONE, Vector2.ONE * 2.0), Color(payload_color(id), alpha * 0.70))
		return
	if previous == null:
		return
	if SHOT_ART.has(id):
		# Sấm Sét draws its tail from the whole path (lightning_tail), not per segment.
		if not reduced and id != "lightning":
			beam_trail(canvas, id, previous, point, alpha, pow_shot, index % 3 == 0)
	elif id == "boomerang":
		var art: Dictionary = BOOMERANG_ART["pow" if pow_shot else "normal"]
		canvas.draw_line(previous, point, Color(art.trail, alpha * 0.85), art.trail_width, true)
	elif id in SHOT_STYLES:
		if index >= count - (5 if id == "lightning" else 3):
			flight_trail(canvas, id, previous, point, alpha, reduced, age, index, lane, index == count - 1, pow_shot)
	else:
		canvas.draw_line(previous, point, Color(payload_color(id, lane, power_shot), alpha * 0.70), 1.8, true)


## Impact of the weapon `id` with its Pow layer on top. `size` is the crater radius.
static func blast(canvas: CanvasItem, id: String, point: Vector2, progress: float, size: float,
		terrain_hit: bool, age: float, reduced: bool, pow_shot: bool) -> void:
	if id == "brick":
		brick_blast(canvas, point, progress, pow_shot)
		return
	if id == "minotaur":
		minotaur_blast(canvas, point, progress, pow_shot)
		return
	if id == "boomerang":
		boomerang_blast(canvas, point, progress, pow_shot)
		return
	impact(canvas, id, point, progress, size, terrain_hit, age, reduced)
	if id == "grenade":
		if pow_shot:
			torpedo_blast(canvas, point, progress, reduced)
		else:
			bomb_blast(canvas, point, progress, reduced)
	elif pow_shot and SHOT_ART.has(id):
		pow_impact(canvas, id, point, progress, reduced, age)


## Normal Lựu Đạn blast: warm core, dirt clods and an orange ring.
static func bomb_blast(canvas: CanvasItem, point: Vector2, progress: float, reduced: bool) -> void:
	var alpha := 1.0 - progress
	var radius := 12.0 if reduced else 5.0 + progress * 17.0
	if not reduced:
		canvas.draw_circle(point, radius * 0.45, Color(1.0, 0.89, 0.4, alpha))
		for j in 6:
			var direction := Vector2.from_angle(TAU * j / 6.0)
			canvas.draw_circle(point + direction * (radius + 3), 2.0, Color(0.54, 0.36, 0.24, alpha))
	canvas.draw_arc(point, radius, 0, TAU, 24, Color(1.0, 0.55, 0.15, alpha), 2.5)


## Torpedo impact of a Pow Lựu Đạn: white flash, a three-layer fireball (pale yellow, orange, ember red),
## a fast shock ring, spark streaks that fall back, and smoke puffs that rise as the fire dies. Reduced
## motion keeps one still ring and short rays.
static func torpedo_blast(canvas: CanvasItem, point: Vector2, progress: float, reduced: bool) -> void:
	var alpha := 1.0 - progress
	if reduced:
		canvas.draw_circle(point, 20.0, Color("#ff8a2a", alpha * 0.30), true, -1.0, true)
		canvas.draw_arc(point, 20.0, 0.0, TAU, 32, Color("#ff5a1f", alpha), 3.0, true)
		for j in 5:
			var direction := Vector2.from_angle(TAU * j / 5.0 + 0.3)
			canvas.draw_line(point + direction * 11.0, point + direction * 26.0, Color("#ffd27a", alpha), 2.0, true)
		return
	var grow := 1.0 - pow(1.0 - progress, 2.2)
	# Opening flash: a pale disc plus a horizontal and a vertical glint in the first 18% of the burst.
	if progress < 0.18:
		var flash := 1.0 - progress / 0.18
		canvas.draw_circle(point, 14.0 + 10.0 * (1.0 - flash), Color("#fffbe6", flash), true, -1.0, true)
		canvas.draw_line(point - Vector2(26.0 * flash + 6.0, 0), point + Vector2(26.0 * flash + 6.0, 0),
			Color("#fff1b8", flash), 2.0, true)
		canvas.draw_line(point - Vector2(0, 20.0 * flash + 4.0), point + Vector2(0, 20.0 * flash + 4.0),
			Color("#fff1b8", flash), 2.0, true)
	# Fireball: three nested layers that cool from the edge in.
	var radius := 8.0 + grow * 30.0
	var fire := clampf(1.0 - progress * 1.15, 0.0, 1.0)
	canvas.draw_circle(point, radius, Color("#8a2412", fire * 0.55), true, -1.0, true)
	canvas.draw_circle(point, radius * 0.78, Color("#ff5a1f", fire * 0.85), true, -1.0, true)
	canvas.draw_circle(point, radius * 0.5, Color("#ffb13a", fire), true, -1.0, true)
	canvas.draw_circle(point, radius * 0.24, Color("#fff1b8", fire), true, -1.0, true)
	# Shock ring runs ahead of the fire and thins out.
	var ring := 10.0 + grow * 46.0
	canvas.draw_arc(point, ring, 0.0, TAU, 40, Color("#ffd9a0", alpha * 0.8), 3.2 * alpha + 0.6, true)
	# Spark streaks: fixed directions, thrown out fast, then pulled down by gravity.
	for j in 14:
		var angle := TAU * j / 14.0 + 0.3 + 0.17 * (j % 3)
		var speed := 30.0 + 18.0 * float(j % 4)
		var head := point + Vector2.from_angle(angle) * speed * grow + Vector2(0, 26.0 * progress * progress)
		var tail := point + Vector2.from_angle(angle) * speed * maxf(grow - 0.22, 0.0) \
			+ Vector2(0, 26.0 * maxf(progress - 0.2, 0.0) ** 2)
		canvas.draw_line(tail, head, Color("#ffd27a", alpha), 2.2 - progress, true)
		if j % 2 == 0:
			canvas.draw_circle(head, 1.5 * alpha + 0.4, Color("#fff1b8", alpha), true, -1.0, true)
	# Smoke: grey puffs lift off the centre once the fire fades.
	if progress > 0.3:
		var smoke := (progress - 0.3) / 0.7
		for j in 5:
			var offset := Vector2((j - 2) * 9.0, -smoke * (14.0 + 5.0 * j) - 4.0)
			canvas.draw_circle(point + offset, 7.0 + 8.0 * smoke, Color("#3a3f48", (1.0 - smoke) * 0.5), true, -1.0, true)
			canvas.draw_circle(point + offset + Vector2(-1.5, -1.5), 4.5 + 5.0 * smoke,
				Color("#7a808a", (1.0 - smoke) * 0.4), true, -1.0, true)


## Vector shot of the weapons without shot art (and the payload held in hand by kit and quiver weapons).
static func projectile(canvas: CanvasItem, id: String, point: Vector2, heading: Vector2,
		lane := 0, power_shot := false, size := 1.0, spin := 0.0) -> void:
	var direction := heading.normalized()
	var color := payload_color(id, lane, power_shot)
	if id == "grenade":
		bomb(canvas, point, spin, size)
	else:
		canvas.draw_set_transform(point, direction.angle(), Vector2.ONE * size)
		match id:
			"brick":
				_brick_sprite(canvas, point, direction.angle(), "brick", size, 0.0)
			"minotaur":
				_brick_sprite(canvas, point, direction.angle(), "hammer", size, 0.0, MINOTAUR_ART)
			"boomerang":
				_brick_sprite(canvas, point, direction.angle(), "normal", size, 0.0, BOOMERANG_ART)
			"dart":
				var dart := PackedVector2Array([Vector2(-8, -3), Vector2(-3, -1.5), Vector2(7, 0),
					Vector2(-3, 1.5), Vector2(-8, 3), Vector2(-6, 0), Vector2(-8, -3)])
				canvas.draw_colored_polygon(dart, color)
				canvas.draw_polyline(dart, OUTLINE, 1.0, true)
				canvas.draw_line(Vector2(0, 0), Vector2(6, 0), Color("#e3e9ff"), 1.1, true)
			"medicine":
				canvas.draw_line(Vector2(-3.5, 0), Vector2(3.5, 0), OUTLINE, 6.6, true)
				canvas.draw_line(Vector2(-3.5, 0), Vector2(3.5, 0), Color("#e57b4c"), 4.6, true)
				canvas.draw_line(Vector2(-3.5, 0), Vector2(0, 0), color, 4.6, true)
				canvas.draw_circle(Vector2(3.5, 0), 2.2, Color("#e57b4c"), true, -1, true)
			"tv":
				canvas.draw_rect(Rect2(-5, -5, 10, 10), OUTLINE)
				canvas.draw_rect(Rect2(-4, -4, 8, 8), color)
				canvas.draw_rect(Rect2(-2, -2, 4, 4), Color("#edffdc"))
			_:
				_draw_orb(canvas, id, lane, power_shot, color)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## One brick or jar sprite centred on `point`, its long side `length` battle px × `size`. `turn` is the spin in radians.
static func _brick_sprite(canvas: CanvasItem, point: Vector2, heading: float, key: String, size: float,
		turn: float, table := BRICK_ART) -> void:
	var art: Dictionary = table[key]
	var texture: Texture2D = art.texture
	var length: float = art.length * size
	var scale := length / maxf(texture.get_width(), texture.get_height())
	var extent := texture.get_size() * scale
	canvas.draw_set_transform(point, heading + deg_to_rad(art.angle) + turn, Vector2.ONE)
	canvas.draw_texture_rect(texture, Rect2(-extent * 0.5, extent), false)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Flying Lu Gạch: a brick (2 turns/s) or, on a Pow, the whole jar (1 turn/s) with a longer tail. `spin` is the
## arena's turn at 12 rad/s, 0 in reduced motion (the sprite then follows the heading). A damage item adds the +ST ring.
static func brick_shot(canvas: CanvasItem, point: Vector2, velocity: Vector2, pow_shot: bool, boosted: bool,
		spin: float, reduced: bool) -> void:
	var key := "jar" if pow_shot else "brick"
	var art: Dictionary = BRICK_ART[key]
	var heading := velocity.angle()
	var tail: float = art.length * art.tail * (0.55 if reduced else 1.0)
	canvas.draw_set_transform(point, heading, Vector2.ONE)
	canvas.draw_texture_rect(BRICK_TRAIL, Rect2(-tail, -maxf(1.3, art.length * 0.12) * 0.5, tail,
		maxf(1.3, art.length * 0.12)), false)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if boosted:
		canvas.draw_arc(point, art.length * 0.73, deg_to_rad(23.0), deg_to_rad(337.0), 32, BOOST_RING, 1.25, true)
	_brick_sprite(canvas, point, heading, key, 1.0, spin * art.spin / (12.0 / TAU))


## Flying Búa Minotaur: the hammer spins 2 turns/s, the Pow bull head does not spin and keeps its heading.
static func minotaur_shot(canvas: CanvasItem, point: Vector2, velocity: Vector2, pow_shot: bool, boosted: bool,
		spin: float, reduced: bool) -> void:
	var key := "bull" if pow_shot else "hammer"
	var art: Dictionary = MINOTAUR_ART[key]
	var heading := velocity.angle()
	var tail: float = art.length * art.tail * (0.55 if reduced else 1.0)
	var thick := maxf(1.3, art.length * 0.12)
	canvas.draw_set_transform(point, heading, Vector2.ONE)
	canvas.draw_texture_rect(art.trail, Rect2(-tail, -thick * 0.5, tail, thick), false)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if boosted:
		canvas.draw_arc(point, art.length * 0.66, deg_to_rad(28.0), deg_to_rad(334.0), 32, BOOST_RING, 1.25, true)
	_brick_sprite(canvas, point, heading, key, 1.0, spin * art.spin / (12.0 / TAU), MINOTAUR_ART)


## Búa Minotaur impact: four frames on the approved clock, thường 0.46 s and Pow 0.58 s, hung 90% down the sprite.
static func minotaur_blast(canvas: CanvasItem, point: Vector2, progress: float, pow_shot: bool) -> void:
	var kind := "pow" if pow_shot else "normal"
	var span: float = MINOTAUR_BLAST_TIMES[kind].back()
	var age := progress * span
	var frame := 0
	while frame < 3 and age >= float(MINOTAUR_BLAST_TIMES[kind][frame + 1]):
		frame += 1
	if age >= span:
		return
	var texture: Texture2D = MINOTAUR_BLAST[kind][frame]
	var width: float = MINOTAUR_BLAST_WIDTHS[kind][frame]
	var extent := texture.get_size() * (width / maxf(texture.get_width(), texture.get_height()))
	canvas.draw_texture_rect(texture, Rect2(point - Vector2(extent.x * 0.5, extent.y * 0.9), extent), false)


## Flying Boomerang: spins about its centre (2 turns/s, Pow 4); `spin` is 0 in reduced motion, then the sprite
## keeps its heading. The Pow halo stays still around the star. A damage item adds the +ST ring.
static func boomerang_shot(canvas: CanvasItem, point: Vector2, velocity: Vector2, pow_shot: bool, boosted: bool,
		spin: float) -> void:
	var key := "pow" if pow_shot else "normal"
	var art: Dictionary = BOOMERANG_ART[key]
	if pow_shot:
		var radius: float = art.length * BOOMERANG_HALO_RADIUS
		canvas.draw_circle(point, radius, Color(BOOMERANG_HALO, 0.1), true, -1.0, true)
		canvas.draw_arc(point, radius, 0.0, TAU, 48, Color(BOOMERANG_HALO, 0.9), 1.2, true)
	if boosted:
		canvas.draw_arc(point, art.length * 0.78, deg_to_rad(28.0), deg_to_rad(334.0), 32, BOOST_RING, 1.25, true)
	_brick_sprite(canvas, point, velocity.angle(), key, 1.0, spin * art.spin / (12.0 / TAU), BOOMERANG_ART)


## Boomerang impact: four firework frames, thường 0.46 s and Pow 0.58 s, hung 62% down; the last frame fades to 58%.
static func boomerang_blast(canvas: CanvasItem, point: Vector2, progress: float, pow_shot: bool) -> void:
	var kind := "pow" if pow_shot else "normal"
	var span: float = BOOMERANG_BLAST_TIMES[kind].back()
	var age := progress * span
	if age >= span:
		return
	var frame := 0
	while frame < 3 and age >= float(BOOMERANG_BLAST_TIMES[kind][frame + 1]):
		frame += 1
	var texture: Texture2D = BOOMERANG_BLAST[kind][frame]
	var width: float = BOOMERANG_BLAST_WIDTHS[kind][frame]
	var extent := texture.get_size() * (width / texture.get_width())
	canvas.draw_texture_rect(texture, Rect2(point - Vector2(extent.x * 0.5, extent.y * 0.62), extent), false,
		Color(1.0, 1.0, 1.0, 0.58 if frame == 3 else 1.0))


## Lu Gạch impact: four sprite frames on the clock of the approved draft, thường 0.46 s and Pow 0.60 s.
static func brick_blast(canvas: CanvasItem, point: Vector2, progress: float, pow_shot: bool) -> void:
	var kind := "pow" if pow_shot else "normal"
	var span: float = BRICK_BLAST_TIMES[kind].back()
	var age := progress * (0.60 if pow_shot else 0.46)
	var frame := 0
	while frame < 3 and age >= float(BRICK_BLAST_TIMES[kind][frame + 1]):
		frame += 1
	if age >= span:
		return
	var texture: Texture2D = BRICK_BLAST[kind][frame]
	var width: float = BRICK_BLAST_WIDTHS[kind][frame]
	var extent := texture.get_size() * (width / texture.get_width())
	canvas.draw_texture_rect(texture, Rect2(point - Vector2(extent.x * 0.5, extent.y), extent), false)


## Round iron bomb of a normal Lựu Đạn shot. `spin` turns it; reduced motion passes 0.
static func bomb(canvas: CanvasItem, point: Vector2, spin: float, size := 1.0, boosted := false) -> void:
	if boosted:
		# +ST: a warm gold ring that does not spin with the bomb, so it reads at 640 x 360.
		canvas.draw_set_transform(point, 0.0, Vector2.ONE * size)
		canvas.draw_arc(Vector2.ZERO, 8.6, 0.0, TAU, 24, Color("#12141a"), 3.4, true)
		canvas.draw_arc(Vector2.ZERO, 8.6, 0.0, TAU, 24, Color("#ffc15a"), 1.8, true)
	canvas.draw_set_transform(point, spin, Vector2.ONE * size)
	canvas.draw_circle(Vector2.ZERO, 6.2, Color("#12141a"), true, -1.0, true)
	canvas.draw_circle(Vector2.ZERO, 5.0, Color("#3e424a"), true, -1.0, true)
	canvas.draw_circle(Vector2(-1.6, -1.8), 1.8, Color("#81868e"), true, -1.0, true)
	canvas.draw_rect(Rect2(-1.5, -8.0, 3.0, 3.0), Color("#12141a"))
	canvas.draw_line(Vector2(0, -8.0), Vector2(2.0, -10.5), Color("#ffb766"), 1.4, true)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Torpedo of a Pow shot, nose along `heading` even in reduced motion.
static func torpedo(canvas: CanvasItem, point: Vector2, heading: Vector2, size := 1.0) -> void:
	canvas.draw_set_transform(point, heading.angle(), Vector2.ONE * size)
	var fins := PackedVector2Array([Vector2(-9, 0), Vector2(-12, -5), Vector2(-5, -3), Vector2(-5, 3), Vector2(-12, 5)])
	canvas.draw_colored_polygon(fins, Color("#81868e"))
	canvas.draw_polyline(PackedVector2Array([Vector2(-5, -3), Vector2(-12, -5), Vector2(-9, 0), Vector2(-12, 5), Vector2(-5, 3)]),
		Color("#12141a"), 1.3, true)
	var body := PackedVector2Array([Vector2(-7, -3.6), Vector2(3, -3.8), Vector2(8, -1.6), Vector2(8, 1.6),
		Vector2(3, 3.8), Vector2(-7, 3.6)])
	canvas.draw_colored_polygon(body, Color("#3e424a"))
	canvas.draw_polyline(body + PackedVector2Array([body[0]]), Color("#12141a"), 1.8, true)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(3, -3.8), Vector2(8, -1.6), Vector2(8, 1.6), Vector2(3, 3.8)]),
		Color("#a9aeb5"))
	canvas.draw_line(Vector2(-5, -1.6), Vector2(1, -1.6), Color("#81868e"), 1.2, true)
	canvas.draw_line(Vector2(-9, 0), Vector2(-12, 0), Color("#ffb766"), 2.0, true)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _draw_orb(canvas: CanvasItem, id: String, lane: int, power_shot: bool, color: Color) -> void:
	var core: Color = color
	match id:
		"arsenal": core = Color("#7642ae")
		"fruit":
			core = [Color("#e35559"), Color("#8e53ca"), Color("#ed9147")][lane + 1] if power_shot else Color("#e35559")
	canvas.draw_circle(Vector2.ZERO, 6.1, OUTLINE, true, -1, true)
	canvas.draw_circle(Vector2.ZERO, 5.1, core, true, -1, true)
	match id:
		"fruit":
			canvas.draw_line(Vector2(-1, -3), Vector2(2, -6), Color("#a5e270"), 2.1, true)
			if power_shot and lane == 0:
				canvas.draw_circle(Vector2(-2, 0), 1.8, color, true, -1, true)
				canvas.draw_circle(Vector2(1, -2), 1.6, color, true, -1, true)
		"arsenal":
			canvas.draw_line(Vector2(-3, 0), Vector2(3, 0), color, 1.4, true)
			canvas.draw_line(Vector2(0, -3), Vector2(0, 3), color, 1.4, true)
		_:
			canvas.draw_circle(Vector2(-1, -1), 2.7, Color("#fff0ba"), true, -1, true)


static func launch_flash(canvas: CanvasItem, id: String, point: Vector2, direction: Vector2,
		opacity: float, age: float, reduced: bool) -> void:
	var color := payload_color(id)
	var axis := direction.normalized()
	var normal := axis.orthogonal()
	match id:
		"cannon":
			var muzzle := PackedVector2Array([point - axis * 3.0, point + normal * 5.0,
				point + axis * 19.0, point - normal * 5.0])
			canvas.draw_colored_polygon(muzzle, Color("#ffae56", opacity))
			canvas.draw_line(point, point + axis * 10.0, Color("#fff3bb", opacity), 4.0, true)
			return
		"grenade":
			var cone := PackedVector2Array([point - axis * 3.0, point + normal * 6.0,
				point + axis * (12.0 if reduced else 21.0), point - normal * 6.0])
			canvas.draw_colored_polygon(cone, Color("#ffae56", opacity))
			canvas.draw_line(point, point + axis * 10.0, Color("#fff3bb", opacity), 4.0, true)
			return
		"lightning":
			var phase := _electric_phase(age, reduced)
			_arc(canvas, point, point + axis * 34.0, opacity, 5.0, phase, not reduced)
			return
	for lane in range(-1, 2):
		var ray := axis + normal * lane * 0.48
		canvas.draw_line(point + ray * 1.5, point + ray * (9.0 - 2.0 * absf(lane)),
			Color(color, opacity), 2.1, true)
	canvas.draw_circle(point, 1.6, Color("#fff4c8", opacity), true, -1, true)


static func _electric_phase(age: float, reduced: bool, offset := 0) -> int:
	return 0 if reduced else floori(age * ELECTRIC_TICKS) + offset


static func _arc(canvas: CanvasItem, start: Vector2, end: Vector2, alpha: float,
		bend: float, phase: int, fork := false) -> void:
	var delta := end - start
	var normal := delta.normalized().orthogonal()
	bend = minf(bend, delta.length() * 0.24)
	var side := 1.0 if phase % 2 == 0 else -1.0
	var elbow := start.lerp(end, 0.49) - normal * bend * side * (0.6 + 0.2 * (phase % 4))
	var points := PackedVector2Array([start,
		start.lerp(end, 0.24) + normal * bend * side, elbow,
		start.lerp(end, 0.76) + normal * bend * side * 0.55, end])
	canvas.draw_polyline(points, Color(ELECTRIC_EDGE, alpha * 0.9), 6.0, true)
	canvas.draw_polyline(points, Color(ELECTRIC, alpha), 3.9, true)
	canvas.draw_polyline(points, Color(ELECTRIC_CORE, alpha), 1.6, true)
	if fork:
		var branch := PackedVector2Array([elbow, elbow + delta * 0.15 - normal * bend * side,
			elbow + delta * 0.27 - normal * bend * side * 2.2])
		canvas.draw_polyline(branch, Color(ELECTRIC_EDGE, alpha * 0.65), 3.5, true)
		canvas.draw_polyline(branch, Color(ELECTRIC, alpha * 0.86), 1.9, true)


static func staff_charge(canvas: CanvasItem, point: Vector2, direction: Vector2,
		power: float, age: float, reduced: bool) -> void:
	var phase := _electric_phase(age, reduced)
	canvas.draw_circle(point, lerpf(2.2, 4.0, power), Color(ELECTRIC_CORE, 0.90), true, -1.0, true)
	if power >= 0.12:
		_arc(canvas, point, point + direction * lerpf(10.0, 17.0, power),
			lerpf(0.64, 0.86, power), 2.6, phase, not reduced)


static func flight_trail(canvas: CanvasItem, id: String, from: Vector2, to: Vector2,
		alpha: float, reduced: bool, age: float, segment: int, lane: int, is_tip: bool,
		pow_shot := false) -> void:
	match id:
		"cannon":
			canvas.draw_line(from, to, Color("#243648", alpha * 0.70), 3.0, true)
			if not reduced:
				for offset: float in [0.25, 0.66]:
					var puff := from.lerp(to, offset)
					var radius := lerpf(7.0, 3.8, alpha) + (1.0 - offset) * 1.8
					canvas.draw_circle(puff, radius, Color("#52677b", alpha * 0.58), true, -1.0, true)
					canvas.draw_circle(puff - Vector2(0, 1), radius * 0.72,
						Color("#e3e4d5", alpha * 0.78), true, -1.0, true)
		"grenade":
			if pow_shot:
				# Torpedo exhaust: hot orange streak with a pale core, embers when motion is on.
				canvas.draw_line(from, to, Color("#ff8a2a", alpha * 0.85), 3.6, true)
				canvas.draw_line(from.lerp(to, 0.4), to, Color("#ffe3a0", alpha * 0.9), 1.6, true)
				if not reduced and segment % 2 == 0:
					canvas.draw_circle(from + Vector2(0, -2.0 * alpha), 1.3 * alpha, Color("#ffd27a", alpha * 0.8), true, -1.0, true)
			else:
				canvas.draw_line(from.lerp(to, 0.65), to, Color("#8fe6d6", alpha * 0.82), 2.7, true)
		"lightning":
			var phase := _electric_phase(age, reduced, segment + (lane + 1) * 3)
			_arc(canvas, from, to, alpha, 2.1 if reduced else 5.8, phase, is_tip and not reduced)


## One trail segment of a beam shot; `sparkle` marks every third point with a spark.
static func beam_trail(canvas: CanvasItem, id: String, from: Vector2, to: Vector2, alpha: float,
		pow_shot: bool, sparkle: bool) -> void:
	var color: Color = SHOT_ART[id].trail
	var width := 2.2 * alpha * (POW_TRAIL_WIDTH if pow_shot else 1.0)
	if pow_shot:
		canvas.draw_line(from, to, Color(color.lightened(0.35), alpha * 0.32), width * 2.4, true)
	canvas.draw_line(from, to, Color(color, alpha * (0.85 if pow_shot else 0.60)), width, true)
	if sparkle:
		canvas.draw_circle(to, 1.4 * alpha * (1.5 if pow_shot else 1.0), Color(SHOT_SPARK, alpha * 0.8),
			true, -1.0, true)


## Jagged lightning tail of a Sấm Sét shot. `path` runs from the head backwards along the real flight
## path; the shape is re-rolled every 1/ELECTRIC_TICKS second (`tick`) while the head stays put.
## Main bolt cyan; side branches yellow like the muzzle and impact arcs.
const TAIL_LENGTH := 46.0
const TAIL_LENGTH_POW := 62.0
const TAIL_STEP := 4.0


static func lightning_tail(canvas: CanvasItem, path: PackedVector2Array, heading: Vector2,
		pow_shot: bool, tick: int, seed: int) -> void:
	var length := TAIL_LENGTH_POW if pow_shot else TAIL_LENGTH
	var line := _resample_back(path, heading, length)
	if line.size() < 3:
		return
	var rng := RandomNumberGenerator.new()
	var amp := 5.4 if pow_shot else 4.0
	var jagged := PackedVector2Array([line[0]])
	for i in range(1, line.size()):
		rng.seed = hash(Vector3i(seed, tick, i))
		var along := (line[mini(i + 1, line.size() - 1)] - line[i - 1]).normalized()
		var grow := minf(1.0, float(i) / (line.size() * 0.35))
		var fade := 1.0 - 0.35 * float(i) / line.size()
		jagged.append(line[i] + along.orthogonal() * rng.randf_range(-1.0, 1.0) * amp * grow * fade)
	var scale := 1.25 if pow_shot else 1.0
	var color: Color = SHOT_ART.lightning.trail
	var widths := [5.75, 3.75, 1.3]
	var tints := [SHOT_INK, color, Color.WHITE]
	for layer in 3:
		for i in range(jagged.size() - 1):
			var taper := 1.0 - 0.7 * float(i) / (jagged.size() - 1)
			canvas.draw_line(jagged[i], jagged[i + 1], tints[layer], widths[layer] * scale * taper, true)
	var forks := [[0.5, 1.0]]
	var fork_length := 18.0 if pow_shot else 13.0
	for index in forks.size():
		var at_fraction: float = forks[index][0]
		var side: float = forks[index][1]
		var at := clampi(int(jagged.size() * at_fraction), 1, jagged.size() - 2)
		var angle: float = (jagged[at + 1] - jagged[at - 1]).angle() + side * deg_to_rad(38.0)
		rng.seed = hash(Vector3i(seed + 77, tick, index))
		var branch := PackedVector2Array([jagged[at]])
		for step in 3:
			angle += rng.randf_range(-0.5, 0.5)
			branch.append(branch[-1] + Vector2.from_angle(angle) * fork_length / 3.0)
		canvas.draw_polyline(branch, ELECTRIC_EDGE, 3.0 * scale, true)
		canvas.draw_polyline(branch, ELECTRIC, 1.8 * scale, true)
		canvas.draw_polyline(branch, ELECTRIC_CORE, 0.8 * scale, true)
	for bead in (3 if pow_shot else 2):
		rng.seed = hash(Vector3i(seed + 9, tick, bead))
		canvas.draw_circle(jagged[mini(3 + bead * 3, jagged.size() - 1)], rng.randf_range(1.1, 1.9),
			ELECTRIC_CORE, true, -1.0, true)


## `path` (head first) resampled every TAIL_STEP up to `length`. A path shorter than that, such as
## right after launch, continues straight back along `heading`.
static func _resample_back(path: PackedVector2Array, heading: Vector2, length: float) -> PackedVector2Array:
	var points := path.duplicate()
	if points.is_empty():
		return points
	var total := 0.0
	for i in range(1, points.size()):
		total += points[i].distance_to(points[i - 1])
	if total < length:
		var back := -heading.normalized() if points.size() < 2 else (points[-1] - points[-2]).normalized()
		points.append(points[-1] + back * (length - total))
	var out := PackedVector2Array([points[0]])
	var travelled := 0.0
	var next := TAIL_STEP
	for i in range(1, points.size()):
		var segment := points[i].distance_to(points[i - 1])
		while segment > 0.0 and travelled + segment >= next and next <= length:
			out.append(points[i - 1].lerp(points[i], (next - travelled) / segment))
			next += TAIL_STEP
		travelled += segment
	return out


## Beam shot head along its heading. Reduced motion draws a still outlined dot instead.
static func beam_shot(canvas: CanvasItem, id: String, point: Vector2, heading: Vector2,
		pow_shot: bool, reduced: bool, boosted := false) -> void:
	var art: Dictionary = SHOT_ART[id]
	var scale := POW_SHOT_SCALE if pow_shot else 1.0
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if boosted:
		# +ST: the same gold ring as the Lựu Đạn bomb, around the glowing head.
		canvas.draw_arc(point, 8.6 * scale, 0.0, TAU, 24, SHOT_INK, 3.4, true)
		canvas.draw_arc(point, 8.6 * scale, 0.0, TAU, 24, BOOST_RING, 1.8, true)
	if reduced:
		canvas.draw_circle(point, 6.0 * scale, SHOT_INK, true, -1.0, true)
		canvas.draw_circle(point, 4.0 * scale, art.trail, true, -1.0, true)
		canvas.draw_circle(point, 2.0 * scale, Color.WHITE, true, -1.0, true)
		return
	var texture: Texture2D = art.texture
	var size := Vector2(SHOT_LENGTH, SHOT_LENGTH * texture.get_height() / texture.get_width()) * scale
	canvas.draw_set_transform(point, heading.angle(), Vector2.ONE)
	if pow_shot:
		canvas.draw_circle(Vector2.ZERO, size.y * 0.42, Color(art.trail, 0.30), true, -1.0, true)
	canvas.draw_texture_rect(texture, Rect2(-size * art.ball, size), false)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Extra blast of a Pow shot, drawn over the normal impact: Pháo throws a firework burst of gold and
## red sparks, Sấm Sét a starburst of long cyan arcs. Reduced motion keeps a still ring and short rays.
static func pow_impact(canvas: CanvasItem, id: String, point: Vector2, progress: float, reduced: bool,
		age: float) -> void:
	var alpha := 1.0 - progress
	var radius := 18.0 if reduced else 6.0 + progress * 24.0
	if id == "cannon":
		canvas.draw_circle(point, radius, Color("#ff8a2a", alpha * 0.26), true, -1.0, true)
		canvas.draw_arc(point, radius, 0.0, TAU, 32, Color("#ff5a1f", alpha), 2.6, true)
		var sparks := 6 if reduced else 12
		for j in sparks:
			var direction := Vector2.from_angle(TAU * j / sparks + 0.2)
			var tint := Color("#ffd27a", alpha) if j % 2 == 0 else Color("#ff6a4a", alpha)
			canvas.draw_line(point + direction * radius * 0.5, point + direction * (radius + 7.0 + progress * 8.0),
				tint, 2.0, true)
	elif id == "lightning":
		canvas.draw_arc(point, radius, 0.0, TAU, 32, Color(ELECTRIC_EDGE, alpha * 0.8), 3.0, true)
		canvas.draw_arc(point, radius, 0.0, TAU, 32, Color(ELECTRIC, alpha), 1.6, true)
		var arcs := 3 if reduced else 6
		for j in arcs:
			var direction := Vector2.from_angle(TAU * j / arcs - PI * 0.5)
			var phase := _electric_phase(age, reduced, j)
			_arc(canvas, point, point + direction * (radius + 10.0), alpha, 4.0, phase, false)


static func impact(canvas: CanvasItem, id: String, point: Vector2, progress: float, size: float,
		terrain_hit: bool, age: float, reduced: bool) -> void:
	var strength := clampf(size / 28.0, 0.45, 1.65)
	var alpha := 1.0 - progress
	var color := payload_color(id)
	var spread := (5.0 + 15.0 * progress) * strength
	match id:
		"cannon":
			canvas.draw_circle(point, 5.0 + progress * 14.0, Color("#ffad62", alpha * 0.33), true, -1.0, true)
		"grenade":
			if terrain_hit:
				canvas.draw_arc(point, maxf(3.0, spread), PI, TAU, 18, Color(IMPACT_DUST, alpha), 2.4, true)
		"lightning":
			for side in [-1.0, 1.0]:
				var phase := _electric_phase(age, reduced, 1 if side < 0 else 0)
				_arc(canvas, point, point + Vector2(side * spread * 1.5, -spread), alpha,
					4.4, phase, not reduced)
	for lane in range(-2, 3):
		var offset := Vector2(spread * lane * 0.5, -sin(progress * PI * 0.82) * (12.0 - absf(lane) * 2.0) * strength)
		var chip := point + offset
		if terrain_hit and lane % 2 == 0:
			canvas.draw_rect(Rect2(chip - Vector2.ONE * 1.4, Vector2.ONE * 2.8), Color(IMPACT_DUST, alpha))
		if id == "tv":
			canvas.draw_rect(Rect2(chip - Vector2.ONE, Vector2.ONE * 2.5), Color(color, alpha))
		elif id == "lightning" or id == "dart" or id == "fruit" or id == "arsenal":
			canvas.draw_line(chip - Vector2(2, 0), chip + Vector2(2, 0), Color(color, alpha), 1.3, true)
			canvas.draw_line(chip - Vector2(0, 2), chip + Vector2(0, 2), Color(color, alpha), 1.3, true)
		else:
			canvas.draw_circle(chip, (2.0 + progress * 2.2) * strength, Color(color, alpha * 0.72), true, -1, true)
	if progress < 0.36:
		canvas.draw_circle(point, (3.0 + progress * 8.0) * strength, Color("#fff5c5", 1.0 - progress / 0.36),
			true, -1, true)
