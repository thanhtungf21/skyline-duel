extends RefCounted
## Battle-only presentation. Sizes and attachment points are in the avatar's right-facing space.

const Catalog = preload("res://equipment/catalog.gd")
const LightningArt = preload("res://equipment/lightning_art.gd")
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
const SHOT_STYLES := ["cannon", "grenade"]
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
}
const SHOT_LENGTH := 40.0
## Pow reads from the first frame: bigger head with a halo, thicker and brighter trail.
const POW_SHOT_SCALE := 1.4
const POW_TRAIL_WIDTH := 1.7
const SHOT_SPARK := Color("#fff5cf")
const BOOST_RING := Color("#ffc15a")
const SHOT_INK := Color("#17284b")
## Sấm Sét arcs at the staff tip (charge and launch flash) follow the v2 shot palette: blue on a normal
## shot, gold only on a Pow (playtest 2026-12-14: the normal charge read as Pow).
const ELECTRIC := {"main": LightningArt.BLUE.main, "core": LightningArt.BLUE.core, "edge": Color("#123a6e")}
const ELECTRIC_POW := {"main": Color("#ffd326"), "core": Color("#fff5a3"), "edge": Color("#60441d")}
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
	if id == "lightning":
		# Sấm Sét v2: the arena also draws the glow layer and the particle trail (LightningArt).
		LightningArt.head(canvas, point, pow_shot, 0, false)
	elif id == "grenade":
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
	if id == "lightning":
		# Sấm Sét v2 trails are particles the arena emits over time (LightningArt.trail).
		return
	if SHOT_ART.has(id):
		if not reduced:
			beam_trail(canvas, id, previous, point, alpha, pow_shot, index % 3 == 0)
	elif id == "boomerang":
		var art: Dictionary = BOOMERANG_ART["pow" if pow_shot else "normal"]
		canvas.draw_line(previous, point, Color(art.trail, alpha * 0.85), art.trail_width, true)
	elif id in SHOT_STYLES:
		if index >= count - 3:
			flight_trail(canvas, id, previous, point, alpha, reduced, age, index, lane, index == count - 1, pow_shot)
	else:
		canvas.draw_line(previous, point, Color(payload_color(id, lane, power_shot), alpha * 0.70), 1.8, true)


## Impact of the weapon `id` with its Pow layer on top. `size` is the crater radius.
static func blast(canvas: CanvasItem, id: String, point: Vector2, progress: float, size: float,
		terrain_hit: bool, age: float, reduced: bool, pow_shot: bool) -> void:
	if id == "lightning":
		LightningArt.blast(canvas, point, progress, pow_shot, false)
		return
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
		opacity: float, age: float, reduced: bool, pow_shot := false) -> void:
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
			_arc(canvas, point, point + axis * 34.0, opacity, 5.0, phase, not reduced,
				ELECTRIC_POW if pow_shot else ELECTRIC)
			return
	for lane in range(-1, 2):
		var ray := axis + normal * lane * 0.48
		canvas.draw_line(point + ray * 1.5, point + ray * (9.0 - 2.0 * absf(lane)),
			Color(color, opacity), 2.1, true)
	canvas.draw_circle(point, 1.6, Color("#fff4c8", opacity), true, -1, true)


static func _electric_phase(age: float, reduced: bool, offset := 0) -> int:
	return 0 if reduced else floori(age * ELECTRIC_TICKS) + offset


static func _arc(canvas: CanvasItem, start: Vector2, end: Vector2, alpha: float,
		bend: float, phase: int, fork: bool, palette: Dictionary) -> void:
	var delta := end - start
	var normal := delta.normalized().orthogonal()
	bend = minf(bend, delta.length() * 0.24)
	var side := 1.0 if phase % 2 == 0 else -1.0
	var elbow := start.lerp(end, 0.49) - normal * bend * side * (0.6 + 0.2 * (phase % 4))
	var points := PackedVector2Array([start,
		start.lerp(end, 0.24) + normal * bend * side, elbow,
		start.lerp(end, 0.76) + normal * bend * side * 0.55, end])
	canvas.draw_polyline(points, Color(palette.edge, alpha * 0.9), 6.0, true)
	canvas.draw_polyline(points, Color(palette.main, alpha), 3.9, true)
	canvas.draw_polyline(points, Color(palette.core, alpha), 1.6, true)
	if fork:
		var branch := PackedVector2Array([elbow, elbow + delta * 0.15 - normal * bend * side,
			elbow + delta * 0.27 - normal * bend * side * 2.2])
		canvas.draw_polyline(branch, Color(palette.edge, alpha * 0.65), 3.5, true)
		canvas.draw_polyline(branch, Color(palette.main, alpha * 0.86), 1.9, true)


## Sấm Sét charge at the staff tip (playtest 2026-12-14): a lightning ball, a round glowing core in a
## soft halo with short crackling tendrils round it, blue on a normal shot and gold on a Pow (the staff
## then also gets a gold rim, battle_avatar.gd). It grows with the power; the tendrils jump every tick
## and the halo breathes unless motion is reduced.
const STAFF_GLOW := {"halo": Color("#4fb8ff"), "core": Color("#e9fbff"), "rim": Color("#7fd4ff"),
	"main": LightningArt.BLUE.main, "edge": Color("#123a6e")}
const STAFF_GLOW_POW := {"halo": Color("#ffc21f"), "core": Color("#fff6c4"), "rim": Color("#ffcf3a"),
	"main": Color("#ffd326"), "edge": Color("#60441d")}
## Size of the ball against its first draft (user, 2026-12-15: about 25% larger).
const STAFF_BALL_SCALE := 1.25
const STAFF_TENDRILS := 4
static var _halo: GradientTexture2D


static func staff_charge(canvas: CanvasItem, point: Vector2, _direction: Vector2,
		power: float, age: float, reduced: bool, pow_shot := false) -> void:
	var palette: Dictionary = STAFF_GLOW_POW if pow_shot else STAFF_GLOW
	var breathe := 0.0 if reduced else 0.5 + 0.5 * sin(age * TAU * 2.2)
	var halo := lerpf(7.0, 13.0, power) * STAFF_BALL_SCALE * (1.0 + 0.08 * breathe) * (1.25 if pow_shot else 1.0)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	canvas.draw_texture_rect(_halo_texture(), Rect2(point - Vector2.ONE * halo, Vector2.ONE * halo * 2.0), false,
		Color(palette.halo, lerpf(0.35, 0.6, power) * (0.85 + 0.15 * breathe)))
	var core := lerpf(1.8, 3.2, power) * STAFF_BALL_SCALE
	# Tendrils: short zigzags from the ball's rim, re-aimed every electric tick, shorter than the halo.
	var tick := _electric_phase(age, reduced)
	var reach := core + lerpf(2.5, 5.0, power) * STAFF_BALL_SCALE
	for index in STAFF_TENDRILS:
		var seed := tick * 7 + index * 13
		var turn := TAU * (index + 0.5 * fposmod(sin(seed * 12.9898) * 43758.5453, 1.0)) / STAFF_TENDRILS
		var heading := Vector2.from_angle(turn)
		var tip := point + heading * reach * (0.8 + 0.4 * fposmod(sin(seed * 78.233) * 12345.678, 1.0))
		var mid := point.lerp(tip, 0.55) + heading.orthogonal() * (1.4 if seed % 2 == 0 else -1.4)
		var bolt := PackedVector2Array([point + heading * core * 0.8, mid, tip])
		var alpha := lerpf(0.55, 0.9, power)
		canvas.draw_polyline(bolt, Color(palette.edge, alpha * 0.6), 2.2, true)
		canvas.draw_polyline(bolt, Color(palette.main, alpha), 1.3, true)
		canvas.draw_polyline(bolt, Color(palette.core, alpha), 0.6, true)
	canvas.draw_circle(point, core + 0.9, Color(palette.rim, 0.9), true, -1.0, true)
	canvas.draw_circle(point, core, palette.core, true, -1.0, true)


static func _halo_texture() -> GradientTexture2D:
	if _halo == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
		_halo = GradientTexture2D.new()
		_halo.gradient = gradient
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)
		_halo.width = 64
		_halo.height = 64
	return _halo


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
## red sparks. Reduced motion keeps a still ring and short rays.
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
	for lane in range(-2, 3):
		var offset := Vector2(spread * lane * 0.5, -sin(progress * PI * 0.82) * (12.0 - absf(lane) * 2.0) * strength)
		var chip := point + offset
		if terrain_hit and lane % 2 == 0:
			canvas.draw_rect(Rect2(chip - Vector2.ONE * 1.4, Vector2.ONE * 2.8), Color(IMPACT_DUST, alpha))
		if id == "tv":
			canvas.draw_rect(Rect2(chip - Vector2.ONE, Vector2.ONE * 2.5), Color(color, alpha))
		elif id == "dart" or id == "fruit" or id == "arsenal":
			canvas.draw_line(chip - Vector2(2, 0), chip + Vector2(2, 0), Color(color, alpha), 1.3, true)
			canvas.draw_line(chip - Vector2(0, 2), chip + Vector2(0, 2), Color(color, alpha), 1.3, true)
		else:
			canvas.draw_circle(chip, (2.0 + progress * 2.2) * strength, Color(color, alpha * 0.72), true, -1, true)
	if progress < 0.36:
		canvas.draw_circle(point, (3.0 + progress * 8.0) * strength, Color("#fff5c5", 1.0 - progress / 0.36),
			true, -1, true)
