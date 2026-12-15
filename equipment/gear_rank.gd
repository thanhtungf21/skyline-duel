extends RefCounted

## Weapon rank by enhancement level (SD-11): three tiers, +4, +8 and +12. Appearance only, no stat or
## rule reads it. The bag draws a coloured border on the item's slot, and the figure that wears the
## weapon gets a Nimbus circle behind it (equipment/nimbus.gd, drawn by FigureStage). Weapons only for
## now: armour keeps its plain "+N" badge. The lightning below is kept for hat and armour rank (a later
## batch, user decision 2026-12-15); nothing draws it yet.
const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")
const LightningBolt = preload("res://equipment/lightning_bolt.gd")

const TIER_LEVELS := [4, 8, 12]
## Blue, green, red: the Nimbus colours. Border weight also grows per tier, so they differ by more than hue.
const COLORS := [Color("#0fa4ff"), Color("#0aaa2d"), Color("#d70a19")]
## +12 slot: soft fill and inner line.
const LIGHT_12 := Color("#ffb2aa")
## Lightning slots round the figure and how long one strike stays on screen.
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
		cell.draw_style_box(_box(Color(LIGHT_12, 0.22), 0, radius), rect.grow(-1))
	cell.draw_style_box(_box(Color.TRANSPARENT, 1 if tier == 1 else 2, radius, color), rect.grow(-0.5))
	if tier == 3:
		cell.draw_style_box(_box(Color.TRANSPARENT, 1, radius - 2, LIGHT_12), rect.grow(-3.5))


## Lightning that clings to the body, the former +12 weapon light. Call with front = false before the
## figure and front = true after it, so bolts pass behind and in front. `feet` is the ground point,
## `height` the figure height in pixels.
static func lightning(canvas: CanvasItem, feet: Vector2, height: float, time: float, front: bool) -> void:
	for i in STRIKES:
		_strike(canvas, feet, height, time, i, front)


## One slot of the lightning: short flashes spread round the figure. Slot `index` owns one slice of a ring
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
