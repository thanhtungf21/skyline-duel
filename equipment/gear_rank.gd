extends RefCounted

## Weapon rank by enhancement level (SD-11): three tiers, +4, +8 and +12. Appearance only, no stat or
## rule reads it. The bag draws a coloured border on the item's slot, and light rises from the ground
## under the figure that wears the weapon: +8 adds bubbles that rise and fade, +12 random lightning. Weapons only for now: armour keeps its plain "+N" badge.
const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")

const TIER_LEVELS := [4, 8, 12]
## Soft yellow, purple, red. Border weight also grows per tier, so they differ by more than hue.
const COLORS := [Color("#e8c252"), Color("#9b5de5"), Color("#e0302b")]
const LIGHT := [Color("#fff2b0"), Color("#d9b8ff"), Color("#ff8a70")]
const BOLT_DARK := Color("#2a0608")
const BOLT_RED := Color("#ff3b2f")
## Light column height as a share of the figure height: +4 low, +8 and +12 the same tall column.
const COLUMN := [0.5, 0.95, 0.95]
## +8 rising bubbles; +12 lightning slots and how long one strike stays on screen.
const BUBBLES := 9
const STRIKES := 5
const STRIKE_TIME := 0.22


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


## +12: a lightning strike at a random spot beside the figure that flashes and is gone. Each slot
## waits a random gap, strikes for STRIKE_TIME, then picks a new spot. Front slots draw after the figure.
static func _strike(canvas: CanvasItem, feet: Vector2, height: float, time: float, index: int,
		front: bool) -> void:
	var period := 0.9 + 0.35 * (index % 3)
	var offset := index * 0.437
	var cycle := floori(time / period + offset)
	var age := (time / period + offset - cycle) * period
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(index, cycle))
	if age > STRIKE_TIME or rng.randf() < 0.2:
		return
	if (rng.randf() < 0.5) != front:
		return
	var alpha := 1.0 - age / STRIKE_TIME
	var side_x := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.26, 0.5) * height
	var start := feet + Vector2(side_x, -rng.randf_range(0.2, 0.9) * height)
	var angle := rng.randf_range(0.0, TAU)
	var dir := Vector2(cos(angle), sin(angle))
	var side := dir.orthogonal()
	var length := rng.randf_range(0.2, 0.32) * height
	var points := PackedVector2Array([start])
	for k in 4:
		points.append(start + dir * length * (k + 1) / 4.0 + side * rng.randf_range(-0.35, 0.35) * length * 0.5)
	canvas.draw_circle(start, length * 0.35, Color(BOLT_RED, 0.18 * alpha), true, -1.0, true)
	canvas.draw_polyline(points, Color(BOLT_DARK, 0.9 * alpha), 3.2, true)
	canvas.draw_polyline(points, Color(BOLT_RED, alpha), 1.5, true)
	# A short fork off the middle of the bolt.
	var fork := points[2]
	var fork_dir := dir.rotated(rng.randf_range(-1.0, 1.0))
	var branch := PackedVector2Array([fork, fork + fork_dir * length * 0.3 + side * length * 0.08,
		fork + fork_dir * length * 0.5])
	canvas.draw_polyline(branch, Color(BOLT_DARK, 0.8 * alpha), 2.4, true)
	canvas.draw_polyline(branch, Color(BOLT_RED, alpha), 1.1, true)


static func _box(fill: Color, width: int, radius: int, border := Color.TRANSPARENT) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(radius)
	box.anti_aliasing = true
	return box
