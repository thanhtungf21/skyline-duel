extends RefCounted

## In-match aura of a full Rage bar (Nộ, Pow): yellow light thrown up from the ground round the fighter,
## and white lightning with a deep-blue rim flashing at random round the body (same flashes as the +12
## rank, which itself shows only on the avatar, never in the match). Appearance only: the arena reads
## `MatchRules.rage[seat] == MAX_RAGE` and passes `strength` (0..1, eased in and out by the caller); the
## aura goes when the Pow shot spends the bar. No rule reads this file. Reference: tham-chieu/sd-11/11-*.png and 12-*.png; Gunny Java 7.9.22 `65a65c7`,
## `client/src/PhoneCanvas.java` (`hudPowAura` drawn behind the unit while rage is full).
## Call with front = false before the rig and front = true after it, like `GearRank.figure_aura`.
const LightningBolt = preload("res://equipment/lightning_bolt.gd")

const GOLD := Color("#ffc21f")
const GOLD_LIGHT := Color("#fff3a8")
const BOLT_BODY := Color("#ffffff")
const BOLT_RIM := Color("#1747c4")
const BOLT_CORE := Color("#ffffff")
const BOLT_GLOW := Color("#3d7bff")

## Sized for the match, where a fighter is about 50 px tall: everything is a share of that height.
## Light column height and its half-width at the ground.
const COLUMN := 1.55
const SPREAD := 0.62
## The light never gets more opaque than this, so shots, aim line and terrain stay readable.
const MAX_GLOW := 0.72
## Soft gold halo behind the body (radius, opacity).
const HALO := 0.62
const HALO_ALPHA := 0.3
## Twelve slots round the body, as in the +12 rank; each flash is one of two kinds picked at random.
## Bolts are longer and thicker than the +12 ones so they read at play size.
const SLOTS := 12
const RING := Vector2(0.3, 0.42)
const BOLT_KINDS := [
	{"life": 0.2, "root": 0.038, "len0": 0.45, "len1": 0.65, "segs": 4},
	{"life": 0.26, "root": 0.046, "len0": 0.6, "len1": 0.85, "segs": 5},
]
## Seconds the activation ring takes.
const BURST_TIME := 0.3


static func draw(canvas: CanvasItem, feet: Vector2, height: float, time: float, strength: float,
		front: bool) -> void:
	if strength <= 0.0:
		return
	if not front:
		_ground_light(canvas, feet, height, time, strength)
	for i in SLOTS:
		_strike(canvas, feet, height, time, strength, i, front)


## Expanding ring and flash when the Rage bar fills. `age` runs from 0; nothing is drawn after BURST_TIME.
static func burst(canvas: CanvasItem, feet: Vector2, height: float, age: float) -> void:
	if age < 0.0 or age > BURST_TIME:
		return
	var k := age / BURST_TIME
	var fade := pow(1.0 - k, 1.5)
	var center := feet + Vector2(0, -0.3 * height)
	var radius := height * (0.2 + 0.55 * (1.0 - pow(1.0 - k, 3.0)))
	canvas.draw_circle(center, radius * 0.8, Color(GOLD_LIGHT, 0.28 * fade), true, -1.0, true)
	canvas.draw_arc(center, radius, 0.0, TAU, 48, Color(BOLT_GLOW, 0.8 * fade), maxf(1.5, height * 0.03), true)
	canvas.draw_arc(center, radius * 0.9, 0.0, TAU, 48, Color(1, 1, 1, 0.9 * fade), maxf(1.0, height * 0.014), true)


## Yellow light thrown up from the ground: a pool under the feet and a column that is bright at the
## ground and gone at the top. Drawn behind the figure.
static func _ground_light(canvas: CanvasItem, feet: Vector2, height: float, time: float, strength: float) -> void:
	var alpha := MAX_GLOW * strength * (0.88 + 0.12 * sin(time * 6.0))
	var half := height * SPREAD
	var top := height * COLUMN * (0.94 + 0.06 * sin(time * 4.3))
	# Nested columns, so the sides fade instead of ending on a hard edge.
	for layer in 4:
		var w := half * (1.0 - 0.2 * layer)
		var a := alpha * 0.32
		var column := PackedVector2Array([
			feet + Vector2(-w, 0), feet + Vector2(w, 0),
			feet + Vector2(w * 0.7, -top), feet + Vector2(-w * 0.7, -top)])
		canvas.draw_polygon(column, PackedColorArray([Color(GOLD, a), Color(GOLD, a),
			Color(GOLD, 0.0), Color(GOLD, 0.0)]))
	canvas.draw_circle(feet + Vector2(0, -0.45 * height), height * HALO * 1.3, Color(GOLD, alpha * HALO_ALPHA * 0.5), true, -1.0, true)
	canvas.draw_circle(feet + Vector2(0, -0.45 * height), height * HALO, Color(GOLD_LIGHT, alpha * HALO_ALPHA), true, -1.0, true)
	var core := PackedVector2Array([
		feet + Vector2(-half * 0.45, 0), feet + Vector2(half * 0.45, 0),
		feet + Vector2(half * 0.25, -top * 0.75), feet + Vector2(-half * 0.25, -top * 0.75)])
	canvas.draw_polygon(core, PackedColorArray([Color(GOLD_LIGHT, alpha * 0.8), Color(GOLD_LIGHT, alpha * 0.8),
		Color(GOLD_LIGHT, 0.0), Color(GOLD_LIGHT, 0.0)]))
	canvas.draw_set_transform(feet, 0.0, Vector2(1.0, 0.28))
	for i in 3:
		canvas.draw_circle(Vector2.ZERO, half * (1.25 - 0.3 * i), Color(GOLD, alpha * (0.35 + 0.25 * i)), true, -1.0, true)
	canvas.draw_circle(Vector2.ZERO, half * 0.4, Color(GOLD_LIGHT, alpha), true, -1.0, true)
	canvas.draw_arc(Vector2.ZERO, half * 1.25, 0.0, TAU, 48, Color(GOLD, 0.6 * strength), 2.5, true)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Random flashes round the figure, built like the +12 rank's: slot `index` owns a slice of a ring
## round the torso; each cycle it picks (seeded) a kind, a random moment, and maybe skips; the flash
## pops in at full strength and fades. Flashes above the chest go behind the figure, the rest are
## split front and back at random.
static func _strike(canvas: CanvasItem, feet: Vector2, height: float, time: float, strength: float,
		index: int, front: bool) -> void:
	var period := 0.45 + 0.09 * (index % 3)
	var phase := time / period + index * 0.37
	var cycle := floori(phase)
	var age := (phase - cycle) * period
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(index + 100, cycle))
	var kind: Dictionary = BOLT_KINDS[rng.randi() % BOLT_KINDS.size()]
	age -= rng.randf_range(0.0, maxf(0.0, period - kind.life))
	if age < 0.0 or age > kind.life or rng.randf() < 0.08:
		return
	var theta := (index + rng.randf_range(0.1, 0.9)) / float(SLOTS) * TAU
	var offset := Vector2(cos(theta) * RING.x * height, sin(theta) * RING.y * height)
	var anchor := feet + Vector2(0, -0.45 * height) + offset
	var aim := Vector2.from_angle(offset.angle() + rng.randf_range(-0.35, 0.35))
	aim.y = minf(aim.y, 0.3)
	var behind := anchor.y < feet.y - 0.8 * height
	if behind:
		if front:
			return
	elif (rng.randf() < 0.65) != front:
		return
	var length: float = rng.randf_range(kind.len0, kind.len1) * height
	var points := LightningBolt.path(anchor, aim.angle(), length, kind.segs, feet.y, rng)
	var peak := maxf(1.8, height * kind.root)
	var alpha := pow(1.0 - age / kind.life, 1.4) * strength
	# A wide deep-blue outline first: at play size the bolt's own rim is under a pixel and the white
	# body melts into the pale sky.
	LightningBolt._ribbon(canvas, points, peak * 2.0, Color(BOLT_RIM, alpha))
	LightningBolt.draw(canvas, points, peak, alpha, BOLT_BODY, BOLT_RIM, BOLT_CORE, BOLT_GLOW)
