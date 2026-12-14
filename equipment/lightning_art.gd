extends RefCounted

## Sấm Sét v2 (SD-11, concept and gate B approved 2026-12-14, captures/2026-12-14/sam-set-pow-b/):
## a plasma head, a particle ribbon trail, an electric blast and a burnt, cracked crater. Normal shots are
## blue, Pow is gold. Every function draws twice: once on the arena (real colour) and once on its additive
## glow layer (`additive`, a third of the colour as light), like DDTank41's blendMode="add" particles.

const BLUE := {"glow": Color("#1f8fff"), "main": Color("#4fd2ff"), "core": Color("#f2fdff"), "soot": Color("#141c2a")}
const GOLD := {"glow": Color("#ff9a10"), "main": Color("#ffd84a"), "core": Color("#fffbe6"), "soot": Color("#21140a")}
const CRACK := Color("#05070b")
const EMBER := Color("#ff7a10")
const EMBER_CORE := Color("#ffb347")
const ADDITIVE_SHARE := 0.35
## Trail particles, after DDTank41 partical.xml emitter 6 (normal) and 16 (Pow): one every EMIT seconds,
## living LIFE seconds while the size runs from SIZE.x to SIZE.y.
const EMIT := 0.03
const LIFE := {false: 0.5, true: 0.3}
const SIZE := {false: Vector2(1.0, 0.4), true: Vector2(1.2, 0.8)}
const PARTICLE_PX := {false: 3.4, true: 4.2}
## The head's crackles change shape every 4 ticks at 60 Hz, like gunny-online's five-frame bullet9.
const CRACKLE_STEP := 4.0 / 60.0
const HEAD_RADIUS := 4.2
const POW_HEAD_SCALE := 1.4
## Camera shake per blast: [pixels, seconds].
const SHAKE := {false: [2.0, 0.12], true: [4.0, 0.2]}
## Burnt crater: soot lasts SOOT_TURNS later volleys (normal 1, Pow 2), Pow embers the same.
const SOOT_TURNS := {false: 1, true: 2}


static func palette(pow_shot: bool) -> Dictionary:
	return GOLD if pow_shot else BLUE


static func _c(color: Color, alpha: float, additive: bool) -> Color:
	return Color(color, alpha * (ADDITIVE_SHARE if additive else 1.0))


static func life(pow_shot: bool) -> float:
	return LIFE[pow_shot]


# ------------------------------------------------------------------ flight


## Plasma head. `tick` picks the crackle frame (pass 0 to hold it still).
static func head(canvas: CanvasItem, at: Vector2, pow_shot: bool, tick: int, additive: bool) -> void:
	var pal := palette(pow_shot)
	var r := HEAD_RADIUS * (POW_HEAD_SCALE if pow_shot else 1.0)
	canvas.draw_circle(at, r * 2.2, _c(pal.glow, 0.35, additive), true, -1.0, true)
	canvas.draw_circle(at, r * 1.3, _c(pal.main, 0.75, additive), true, -1.0, true)
	canvas.draw_circle(at, r * 0.65, _c(pal.core, 1.0, additive), true, -1.0, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = (tick % 5) * 13 + (21 if pow_shot else 17)
	var crackles := 5 if pow_shot else 4
	for j in crackles:
		var direction := Vector2.from_angle(TAU * j / crackles + rng.randf_range(-0.4, 0.4))
		var bolt := jag(at + direction * r * 0.6, at + direction * r * rng.randf_range(1.8, 2.4), j + 3 + tick % 5, 1.0, 3)
		_bolt(canvas, bolt, pal, 0.9, 0.95, additive)
	if pow_shot:
		# Charged ring: six dashes around the Pow head.
		for k in range(0, 12, 2):
			canvas.draw_arc(at, r * 2.0, TAU * k / 12.0, TAU * (k + 1) / 12.0, 4, _c(pal.core, 0.8, additive), 0.9, true)


## Particle ribbon. `particles` holds {pos, born, pow, dir, key} oldest first; `now` is the arena clock.
## Particles of one flight share `key`; an electric thread runs through the youngest ones of each flight.
static func trail(canvas: CanvasItem, particles: Array, now: float, additive: bool) -> void:
	var lanes := {}
	for p: Dictionary in particles:
		var f: float = (now - p.born) / life(p.pow)
		if f >= 1.0:
			continue
		var pal := palette(p.pow)
		var size: float = PARTICLE_PX[p.pow] * lerpf(SIZE[p.pow].x, SIZE[p.pow].y, f)
		var alpha := lerpf(0.7, 0.0, f)
		if not additive:
			canvas.draw_circle(p.pos, size * 1.3, Color(0.04, 0.08, 0.16, 0.14 * (1.0 - f)), true, -1.0, true)
		# Wide enough that neighbours overlap into one ribbon rather than loose beads.
		canvas.draw_circle(p.pos, size * 2.4, _c(pal.glow, alpha * 0.22, additive), true, -1.0, true)
		canvas.draw_circle(p.pos, size * 1.1, _c(pal.main, alpha * 0.7, additive), true, -1.0, true)
		lanes[p.key] = lanes.get(p.key, []) + [p]
	var tick := int(now / CRACKLE_STEP)
	for key in lanes:
		var group: Array = lanes[key]
		group.reverse()
		var pow_shot: bool = group[0].pow
		var pal := palette(pow_shot)
		for k in range(1, group.size()):
			var a: Dictionary = group[k - 1]
			var b: Dictionary = group[k]
			if a.pos.distance_to(b.pos) > 40.0:
				break
			var fade: float = 1.0 - (now - b.born) / life(pow_shot)
			var width: float = PARTICLE_PX[pow_shot] * lerpf(0.5, 1.6, fade)
			canvas.draw_line(a.pos, b.pos, _c(pal.main, 0.45 * fade, additive), width, true)
		var rng := RandomNumberGenerator.new()
		rng.seed = tick * 31 + hash(key)
		var reach := mini(group.size(), 10 if pow_shot else 9)
		var thread := PackedVector2Array()
		for k in reach:
			var p: Dictionary = group[k]
			if not thread.is_empty() and thread[-1].distance_to(p.pos) > 40.0:
				break
			thread.append(p.pos + p.dir.orthogonal() * rng.randf_range(-3.0, 3.0) * (0.3 + float(k) / reach))
		if thread.size() >= 2:
			canvas.draw_polyline(thread, _c(pal.main, 0.9, additive), 1.4, true)
			canvas.draw_polyline(thread, _c(pal.core, 0.9, additive), 0.6, true)


# ------------------------------------------------------------------ blast


## Flash, a ground ring and arcs crawling both ways along the surface, a few jumping up. Pow adds a bolt
## dropping from the sky onto the point. Pow bullets are a little smaller, like their craters.
static func blast(canvas: CanvasItem, hit: Vector2, progress: float, pow_shot: bool, additive: bool) -> void:
	var pal := palette(pow_shot)
	var seed := hash(hit)
	var grow := 0.85 if pow_shot else 1.0
	var radius := (6.0 + progress * 24.0) * grow
	var alpha := 1.0 - progress * 0.75
	if not additive and progress < 0.3:
		canvas.draw_circle(hit, radius * 1.6, Color(1, 1, 1, 0.10), true, -1.0, true)
	if pow_shot and progress < 0.7:
		_sky_strike(canvas, hit, progress, seed, additive)
	if progress < 0.25:
		canvas.draw_circle(hit, 6.0 * grow, _c(pal.core, 0.9, additive), true, -1.0, true)
		canvas.draw_circle(hit, 11.0 * grow, _c(pal.main, 0.4, additive), true, -1.0, true)
	canvas.draw_arc(hit, radius, PI, TAU, 40, _c(pal.main, alpha, additive), 2.2 * grow, true)
	canvas.draw_arc(hit, radius * 0.7, PI, TAU, 40, _c(pal.glow, alpha * 0.5, additive), 3.5 * grow, true)
	for side in [-1.0, 1.0]:
		var end := hit + Vector2(side * radius * 1.25, 0)
		_bolt(canvas, jag(hit, end, seed + int(side + 3), 2.2, 7), pal, 1.6 * grow, alpha, additive)
	var ups := 4 if pow_shot else 3
	for j in ups:
		var end := hit + Vector2.from_angle(PI + PI * (j + 1) / (ups + 1)) * (radius + 6.0 * grow)
		_bolt(canvas, jag(hit, end, seed + 30 + j, 2.6, 4), pal, 1.3 * grow, alpha, additive)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 40
	for s in (12 if pow_shot else 8):
		var spark := hit + Vector2.from_angle(PI + rng.randf_range(0.1, PI - 0.1)) * radius * rng.randf_range(0.7, 1.3)
		canvas.draw_circle(spark + Vector2(0, progress * progress * 10.0), 0.9 * grow, _c(pal.core, alpha, additive), true, -1.0, true)


static func _sky_strike(canvas: CanvasItem, hit: Vector2, progress: float, seed: int, additive: bool) -> void:
	var alpha := 1.0 - progress / 0.7
	var main := jag(hit + Vector2(-10.0, -70.0), hit, seed + 77, 5.0, 9)
	canvas.draw_polyline(main, _c(GOLD.glow, alpha * 0.45, additive), 6.0, true)
	canvas.draw_polyline(main, _c(GOLD.main, alpha, additive), 2.8, true)
	canvas.draw_polyline(main, _c(GOLD.core, alpha, additive), 1.1, true)
	for b in 2:
		var from := main[3 + b * 3]
		_bolt(canvas, jag(from, from + Vector2(-9.0 + b * 20.0, 10.0), seed + 80 + b, 2.0, 3), GOLD, 1.0, alpha * 0.8, additive)


## Shake offset of one lightning blast `age` seconds old.
static func shake(age: float, pow_shot: bool) -> Vector2:
	var spec: Array = SHAKE[pow_shot]
	if age >= spec[1]:
		return Vector2.ZERO
	var phase := age * 60.0
	return Vector2(sin(phase * 2.3), cos(phase * 1.7)) * spec[0] * (1.0 - age / spec[1])


# ------------------------------------------------------------------ crater


## Rim and cracks of a hole the rules cut at `center` with `radius` (a half ellipse `depth_ratio` deep).
## `solid` answers whether a field point is ground, so marks never float in the air. The arena keeps the
## result and asks again only when the terrain changes. Empty when no ground borders the hole.
static func crater_shape(center: Vector2, radius: float, depth_ratio: float, pow_shot: bool,
		solid: Callable) -> Dictionary:
	var seed := hash(center)
	var runs := _rim_runs(center, radius, depth_ratio, seed, solid)
	if runs.is_empty():
		return {}
	return {"runs": runs, "cracks": _cracks(center, radius, runs, pow_shot, seed, solid)}


## Burnt crater from `crater_shape`. `turns` counts volleys fired since the blast: soot and Pow embers fade,
## the rim line and cracks stay for the match.
static func crater(canvas: CanvasItem, center: Vector2, shape: Dictionary, pow_shot: bool, turns: int,
		additive: bool) -> void:
	if shape.is_empty():
		return
	var soot := 1.0 if turns == 0 else (0.5 if turns < SOOT_TURNS[pow_shot] else 0.0)
	if not additive:
		for run: PackedVector2Array in shape.runs:
			canvas.draw_polyline(run, Color(CRACK, 0.55), 1.4, true)
			for layer in (2 if soot > 0.0 else 0):
				var band := PackedVector2Array()
				for p in run:
					band.append(p + (p - center).normalized() * (layer + 1) * 1.6)
				canvas.draw_polyline(band, Color(palette(pow_shot).soot, (0.4 - layer * 0.15) * soot), 2.2, true)
		for crack: PackedVector2Array in shape.cracks:
			canvas.draw_polyline(crack, Color(CRACK, 0.9), 1.1, true)
	if pow_shot and turns < SOOT_TURNS[true]:
		var ember := 1.0 if turns == 0 else 0.45
		for run: PackedVector2Array in shape.runs:
			canvas.draw_polyline(run, _c(EMBER, 0.5 * ember, additive), 2.0, true)
		for crack: PackedVector2Array in shape.cracks:
			canvas.draw_polyline(crack.slice(0, 3), _c(EMBER_CORE, 0.7 * ember, additive), 0.35, true)


## The cut outline with a light wobble, kept only where it borders solid ground.
static func _rim_runs(center: Vector2, radius: float, depth_ratio: float, seed: int, solid: Callable) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var squash := Vector2(1.0, depth_ratio)
	var runs := []
	var run := PackedVector2Array()
	var steps := 64
	for i in range(steps + 1):
		var direction := Vector2.from_angle(TAU * i / steps) * squash
		var wobble := 1.0 + rng.randf_range(-0.022, 0.022) + (0.04 if i % 8 == 3 else 0.0)
		if solid.call(center + direction * (radius + 2.5)):
			run.append(center + direction * radius * wobble)
		elif not run.is_empty():
			if run.size() > 1:
				runs.append(run)
			run = PackedVector2Array()
	if run.size() > 1:
		runs.append(run)
	return runs


## Small branching black bolts from the rim into the ground, cut where they would leave it.
static func _cracks(center: Vector2, radius: float, runs: Array, pow_shot: bool, seed: int, solid: Callable) -> Array:
	var starts := PackedVector2Array()
	for run: PackedVector2Array in runs:
		starts.append_array(run)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 900
	var list := []
	var count := 9 if pow_shot else 7
	for k in count:
		var start := starts[int((k + rng.randf_range(0.2, 0.8)) / count * starts.size()) % starts.size()]
		var out := (start - center).normalized().rotated(rng.randf_range(-0.35, 0.35))
		var length := rng.randf_range(5.0, 10.0) * (1.2 if pow_shot else 1.0)
		var crack := _clip(jag(start, start + out * length, seed + 500 + k, 1.4, 4), solid)
		if crack.size() < 2:
			continue
		list.append(crack)
		if crack.size() >= 3 and rng.randf() < 0.6:
			var fork := out.rotated(rng.randf_range(0.5, 0.9) * (1.0 if rng.randf() < 0.5 else -1.0))
			var branch := _clip(jag(crack[2], crack[2] + fork * length * 0.5, seed + 700 + k, 0.8, 2), solid)
			if branch.size() >= 2:
				list.append(branch)
	return list


static func _clip(points: PackedVector2Array, solid: Callable) -> PackedVector2Array:
	var kept := PackedVector2Array()
	for p in points:
		if not kept.is_empty() and not solid.call(p + Vector2(0, 0.5)):
			break
		kept.append(p)
	return kept


# ------------------------------------------------------------------ helpers


static func jag(a: Vector2, b: Vector2, seed: int, amp: float, steps := 6) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var normal := (b - a).normalized().orthogonal()
	var points := PackedVector2Array([a])
	for i in range(1, steps):
		points.append(a.lerp(b, float(i) / steps) + normal * rng.randf_range(-amp, amp))
	points.append(b)
	return points


static func _bolt(canvas: CanvasItem, points: PackedVector2Array, pal: Dictionary, width: float, alpha: float,
		additive: bool) -> void:
	canvas.draw_polyline(points, _c(pal.glow, alpha * 0.4, additive), width * 2.6, true)
	canvas.draw_polyline(points, _c(pal.main, alpha, additive), width, true)
	canvas.draw_polyline(points, _c(pal.core, alpha, additive), width * 0.4, true)
