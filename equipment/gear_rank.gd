extends RefCounted

## Weapon rank by enhancement level (SD-11): three tiers, +4, +8 and +12. Appearance only, no stat or
## rule reads it. The bag draws a coloured border on the item's slot, and light rises from the ground
## under the figure that wears the weapon: +8 adds bubbles that rise and fade, +12 random lightning. Weapons only for now: armour keeps its plain "+N" badge.
const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")
const LightningBolt = preload("res://equipment/lightning_bolt.gd")

const TIER_LEVELS := [4, 8, 12]
## Soft yellow, purple, red. Border weight also grows per tier, so they differ by more than hue.
const COLORS := [Color("#e8c252"), Color("#9b5de5"), Color("#e0302b")]
const LIGHT := [Color("#fff2b0"), Color("#d9b8ff"), Color("#ff8a70")]
## Light column height as a share of the figure height: +4 low, +8 and +12 the same tall column.
const COLUMN := [0.5, 0.95, 0.95]
## +8 rising bubbles; +12 lightning slots and how long one strike stays on screen.
const BUBBLES := 9
const STRIKES := 10
## Flash kinds picked at random: life in seconds, half-width and length as a share of the figure height.
const BOLT_KINDS := [
	{"life": 0.22, "root": 0.024, "len0": 0.3, "len1": 0.44, "segs": 3},
	{"life": 0.28, "root": 0.028, "len0": 0.36, "len1": 0.5, "segs": 4},
]


## 0 = no rank, 1 = +4, 2 = +8, 3 = +12.
static func tier_for(level: int) -> int:
	var tier := 0
	for i in TIER_LEVELS.size():
		if level >= TIER_LEVELS[i]:
			tier = i + 1
	return tier


## Tier of the weapon in `loadout`, from its enhancement level in `profile`. 0 without a weapon.
static func tier_of(profile: Dictionary, loadout: Dictionary) -> int:
	var weapon: String = loadout.get("weapon", "")
	if weapon.is_empty():
		return 0
	return tier_for(Economy.weapon_level(profile, Catalog.item(weapon)))


## Border inside a bag or worn slot: thin at +4, firm at +8, firm with an inner line and glow at +12.
static func slot_border(cell: Control, tier: int, radius := 6) -> void:
	if tier == 0:
		return
	var color: Color = COLORS[tier - 1]
	var rect := Rect2(Vector2.ZERO, cell.size)
	if tier == 3:
		cell.draw_style_box(_box(Color(LIGHT[2], 0.22), 0, radius), rect.grow(-1))
	cell.draw_style_box(_box(Color.TRANSPARENT, 1 if tier == 1 else 2, radius, color), rect.grow(-0.5))
	if tier == 3:
		cell.draw_style_box(_box(Color.TRANSPARENT, 1, radius - 2, LIGHT[2]), rect.grow(-3.5))


## Ground light under the figure. Call with front = false before the figure (pool, column, far
## bubbles or bolts) and front = true after it (near ones), so they pass behind and in front.
## `feet` is the ground point, `height` the figure height in pixels.
static func figure_aura(canvas: CanvasItem, feet: Vector2, height: float, tier: int, time: float,
		front: bool) -> void:
	if tier == 0:
		return
	if not front:
		_ground_light(canvas, feet, height, tier, time)
	if tier == 2:
		for i in BUBBLES:
			_bubble(canvas, feet, height, tier, time, i, front)
	elif tier == 3:
		for i in STRIKES:
			_strike(canvas, feet, height, time, i, front)


static func _strength(tier: int, time: float) -> float:
	if tier == 1:
		# Faint, with a brighter swell now and then (about every 3.5 s).
		return 0.55 + 0.45 * pow(maxf(0.0, sin(time * TAU / 3.5)), 6.0)
	return 0.85 + 0.15 * sin(time * 2.6)


static func _ground_light(canvas: CanvasItem, feet: Vector2, height: float, tier: int, time: float) -> void:
	var color: Color = COLORS[tier - 1]
	var light: Color = LIGHT[tier - 1]
	var strength := _strength(tier, time)
	var half := height * 0.36
	var top: float = height * COLUMN[tier - 1]
	var base_alpha := (0.32 if tier == 1 else 0.5) * strength
	# Column: a soft trapezoid, bright at the ground and gone at the top.
	var column := PackedVector2Array([
		feet + Vector2(-half, 0), feet + Vector2(half, 0),
		feet + Vector2(half * 0.7, -top), feet + Vector2(-half * 0.7, -top)])
	var fade := PackedColorArray([Color(color, base_alpha), Color(color, base_alpha),
		Color(color, 0.0), Color(color, 0.0)])
	canvas.draw_polygon(column, fade)
	var core := PackedVector2Array([
		feet + Vector2(-half * 0.45, 0), feet + Vector2(half * 0.45, 0),
		feet + Vector2(half * 0.25, -top * 0.75), feet + Vector2(-half * 0.25, -top * 0.75)])
	canvas.draw_polygon(core, PackedColorArray([Color(light, base_alpha * 0.8), Color(light, base_alpha * 0.8),
		Color(light, 0.0), Color(light, 0.0)]))
	# Pool on the ground: flattened circles, widest and faintest outside.
	canvas.draw_set_transform(feet, 0.0, Vector2(1.0, 0.28))
	for i in 3:
		canvas.draw_circle(Vector2.ZERO, half * (1.25 - 0.3 * i), Color(color, base_alpha * (0.35 + 0.25 * i)),
			true, -1.0, true)
	canvas.draw_circle(Vector2.ZERO, half * 0.4, Color(light, base_alpha), true, -1.0, true)
	canvas.draw_arc(Vector2.ZERO, half * 1.25, 0.0, TAU, 48, Color(color, 0.6 * strength), 2.5, true)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## +8: one bubble rising from the ground beside the figure, fading out as it climbs. Each loops on
## its own period and phase; a slow sway decides whether it passes in front of or behind the figure.
static func _bubble(canvas: CanvasItem, feet: Vector2, height: float, tier: int, time: float, index: int,
		front: bool) -> void:
	var period := 2.4 + 0.41 * (index % 4)
	var life := fmod(time / period + index * 0.381, 1.0)
	var sway := index * 2.399 + time * 0.9
	if (cos(sway) > 0.0) != front:
		return
	var lane := (float(index % 5) / 4.0 - 0.5) * 2.0
	var x := lane * height * 0.42 + sin(sway) * height * 0.06
	var point := feet + Vector2(x, -height * (0.04 + 0.9 * life))
	# Quick fade in at the ground, then fades away as it rises.
	var alpha := minf(1.0, life / 0.08) * pow(1.0 - life, 1.4)
	var radius := (3.0 + 1.5 * (index % 3)) * (0.8 + 0.5 * life)
	var color: Color = COLORS[tier - 1]
	var light: Color = LIGHT[tier - 1]
	canvas.draw_circle(point, radius, Color(light, 0.4 * alpha), true, -1.0, true)
	canvas.draw_arc(point, radius, 0.0, TAU, 16, Color(color, alpha), 1.5, true)
	canvas.draw_circle(point + Vector2(-radius, -radius) * 0.35, radius * 0.28, Color(1, 1, 1, 0.85 * alpha),
		true, -1.0, true)


## +12: short flashes of lightning spread round the figure. Slot `index` owns one slice of a ring
## round the torso, so flashes stay evenly spread. Each cycle a slot picks (seeded) a kind (B medium,
## C long and thick), a random moment, and maybe skips; the flash pops in at full strength and fades.
## Flashes above the chest go behind the figure; the rest are split front/behind at random.
static func _strike(canvas: CanvasItem, feet: Vector2, height: float, time: float, index: int,
		front: bool) -> void:
	var period := 0.6 + 0.11 * (index % 3)
	var phase := time / period + index * 0.37
	var cycle := floori(phase)
	var age := (phase - cycle) * period
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(index, cycle))
	var kind: Dictionary = BOLT_KINDS[rng.randi() % BOLT_KINDS.size()]
	age -= rng.randf_range(0.0, maxf(0.0, period - kind.life))
	if age < 0.0 or age > kind.life or rng.randf() < 0.1:
		return
	var theta := (index + rng.randf_range(0.1, 0.9)) / float(STRIKES) * TAU
	var offset := Vector2(cos(theta) * 0.13 * height, sin(theta) * 0.27 * height)
	var anchor := feet + Vector2(0, -0.3 * height) + offset
	# Aim outward; never down past the feet.
	var aim := Vector2.from_angle(offset.angle() + rng.randf_range(-0.35, 0.35))
	aim.y = minf(aim.y, 0.3)
	var behind := anchor.y < feet.y - 0.45 * height
	if behind:
		if front:
			return
	elif (rng.randf() < 0.65) != front:
		return
	var length: float = rng.randf_range(kind.len0, kind.len1) * height
	var points := LightningBolt.path(anchor, aim.angle(), length, kind.segs, feet.y, rng)
	LightningBolt.draw(canvas, points, maxf(1.2, height * kind.root), pow(1.0 - age / kind.life, 1.4))


static func _box(fill: Color, width: int, radius: int, border := Color.TRANSPARENT) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(radius)
	box.anti_aliasing = true
	return box
