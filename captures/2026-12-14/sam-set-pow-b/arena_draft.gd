extends "res://battle/arena.gd"

## Gate B draft (capture only, not game code): the real arena with Sấm Sét drawn the concept v2 way.
## Rules are untouched, so craters and damage use today's values (normal 24 px, three-way Pow 0.70 × 24 each).
## Only the lightning weapon is redrawn; every other weapon and the launch flash keep the shipped art.

const D_BLUE := {"glow": Color("#1f8fff"), "main": Color("#4fd2ff"), "core": Color("#f2fdff"), "soot": Color("#141c2a")}
const D_GOLD := {"glow": Color("#ff9a10"), "main": Color("#ffd84a"), "core": Color("#fffbe6"), "soot": Color("#21140a")}
const D_CRACK := Color("#05070b")
const D_EMBER := Color("#ff7a10")
const D_EMIT := 0.03
const D_SHAKE := {false: [2.0, 0.12], true: [4.0, 0.2]}

var draft_time := 0.0
## Emitted trail particles: {pos, born, pow, dir}.
var draft_particles: Array[Dictionary] = []
var draft_last_emit := {}
## Crater decals: {point, radius, pow, volley}.
var draft_craters: Array[Dictionary] = []
var draft_volley := 0
## Draft of a shallower hole: depth = radius × ratio (1.0 is today's half circle).
var draft_depth_ratio := 1.0
var _glow_layer: Node2D


func _ready() -> void:
	super._ready()
	# Additive layer for glow, like DDTank's blendMode="add" particles; real colour stays on the arena itself.
	_glow_layer = Node2D.new()
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow_layer.material = material
	_glow_layer.draw.connect(func() -> void: _draft_draw(_glow_layer, true))
	add_child(_glow_layer)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	draft_time += MatchRules.STEP
	if _volley_weapon() == "lightning" and match_state.ammo == MatchRules.Ammo.NORMAL:
		for flight in match_state.flights:
			var key := Vector2i(flight.get("round", 0), flight.lane)
			if draft_time - float(draft_last_emit.get(key, -1.0)) >= D_EMIT - 0.001:
				draft_last_emit[key] = draft_time
				draft_particles.append({"pos": flight.position, "born": draft_time, "pow": match_state.rage_armed,
					"dir": flight.velocity.normalized(), "key": key})
	draft_particles = draft_particles.filter(func(p: Dictionary) -> bool: return draft_time - p.born < 0.5)
	_glow_layer.queue_redraw()


func _consume_events() -> void:
	var before := blasts.size()
	super._consume_events()
	for index in range(before, blasts.size()):
		var blast: Dictionary = blasts[index]
		if blast.get("id", "") == "lightning":
			blast["draft_age"] = 0.0
			if blast.get("terrain_hit", false) and float(blast.get("crater", 0.0)) > 0.0:
				draft_craters.append({"point": blast.point, "radius": blast.crater, "pow": blast.get("pow", false),
					"volley": draft_volley})


## Called by the capture script when a new turn starts, so soot and embers can fade per turn.
func draft_next_turn() -> void:
	draft_volley += 1
	draft_last_emit.clear()


func _draw_projectile() -> void:
	if _volley_weapon() != "lightning" or match_state.ammo != MatchRules.Ammo.NORMAL:
		super._draw_projectile()
		return
	# Trail and head are drawn by _draft_draw on both layers.


func _draw() -> void:
	var kept := blasts
	blasts = blasts.filter(func(b: Dictionary) -> bool: return b.get("id", "") != "lightning")
	super._draw()
	blasts = kept
	_draft_draw(self, false)


func _shake_offset() -> Vector2:
	var base := super._shake_offset()
	if Rig.reduced_motion:
		return base
	for blast in blasts:
		if blast.get("id", "") != "lightning":
			continue
		var spec: Array = D_SHAKE[blast.get("pow", false)]
		var age: float = IMPACT_DURATION - blast.time
		if age < spec[1]:
			var strength: float = spec[0] * (1.0 - age / spec[1])
			var phase := age * 60.0
			base += Vector2(sin(phase * 2.3), cos(phase * 1.7)) * strength
	return base


# ------------------------------------------------------------------ drawing


func _draft_draw(canvas: CanvasItem, additive: bool) -> void:
	for crater in draft_craters:
		_draft_crater(canvas, additive, crater)
	_draft_trail(canvas, additive)
	if _volley_weapon() == "lightning" and match_state.ammo == MatchRules.Ammo.NORMAL \
			and match_state.phase == MatchRules.Phase.FLIGHT:
		for flight in match_state.flights:
			if _field().has_point(flight.position):
				_draft_orb(canvas, additive, flight.position, match_state.rage_armed, int(draft_time / (4.0 / 60.0)))
	for blast in blasts:
		if blast.get("id", "") == "lightning":
			var progress: float = 1.0 - blast.time / IMPACT_DURATION
			_draft_blast(canvas, additive, blast.point, progress, blast.get("pow", false), hash(blast.point))


func _c(c: Color, a: float, additive: bool) -> Color:
	return Color(c, a * (0.35 if additive else 1.0))


func _draft_trail(canvas: CanvasItem, additive: bool) -> void:
	var by_pow := {false: [], true: []}
	for k in range(draft_particles.size() - 1, -1, -1):
		var p: Dictionary = draft_particles[k]
		var life := 0.3 if p.pow else 0.5
		var f: float = (draft_time - p.born) / life
		if f >= 1.0:
			continue
		var pal: Dictionary = D_GOLD if p.pow else D_BLUE
		var size: float = (4.2 if p.pow else 3.4) * lerpf(1.2 if p.pow else 1.0, 0.8 if p.pow else 0.4, f)
		var alpha := lerpf(0.7, 0.0, f)
		if not additive:
			canvas.draw_circle(p.pos, size * 1.3, Color(0.04, 0.08, 0.16, 0.14 * (1.0 - f)), true, -1.0, true)
		# Glow wide enough that neighbouring particles overlap into one ribbon, like DDTank's soft sprites.
		canvas.draw_circle(p.pos, size * 2.4, _c(pal.glow, alpha * 0.22, additive), true, -1.0, true)
		canvas.draw_circle(p.pos, size * 1.1, _c(pal.main, alpha * 0.7, additive), true, -1.0, true)
		by_pow[p.pow].append(p)
	# Electric thread through the youngest particles, re-rolled every 4 ticks.
	var tick := int(draft_time / (4.0 / 60.0))
	for pow in [false, true]:
		var list: Array = by_pow[pow]
		if list.size() < 2:
			continue
		var pal: Dictionary = D_GOLD if pow else D_BLUE
		var lanes := {}
		for p in list:
			lanes[p.key] = lanes.get(p.key, []) + [p]
		var rng := RandomNumberGenerator.new()
		rng.seed = tick * 31 + (7 if pow else 3)
		# Pow flies three bullets: thread each lane on its own.
		for group: Array in lanes.values():
			var reach := mini(group.size(), 10 if pow else 9)
			var thread := PackedVector2Array()
			# Soft band joining the particles of this lane so the trail never reads as loose beads.
			for k in range(1, group.size()):
				var a: Dictionary = group[k - 1]
				var b: Dictionary = group[k]
				if a.pos.distance_to(b.pos) > 40.0:
					break
				var fade: float = 1.0 - (draft_time - b.born) / (0.3 if pow else 0.5)
				var width: float = (4.2 if pow else 3.4) * lerpf(0.5, 1.6, fade)
				canvas.draw_line(a.pos, b.pos, _c(pal.main, 0.45 * fade, additive), width, true)
			for k in reach:
				var p: Dictionary = group[k]
				if not thread.is_empty() and thread[-1].distance_to(p.pos) > 40.0:
					break
				thread.append(p.pos + p.dir.orthogonal() * rng.randf_range(-3.0, 3.0) * (0.3 + float(k) / reach))
			if thread.size() >= 2:
				canvas.draw_polyline(thread, _c(pal.main, 0.9, additive), 1.4, true)
				canvas.draw_polyline(thread, _c(pal.core, 0.9, additive), 0.6, true)


func _draft_orb(canvas: CanvasItem, additive: bool, at: Vector2, pow: bool, tick: int) -> void:
	var pal: Dictionary = D_GOLD if pow else D_BLUE
	var r := 4.2 * (1.4 if pow else 1.0)
	canvas.draw_circle(at, r * 2.2, _c(pal.glow, 0.35, additive), true, -1.0, true)
	canvas.draw_circle(at, r * 1.3, _c(pal.main, 0.75, additive), true, -1.0, true)
	canvas.draw_circle(at, r * 0.65, _c(pal.core, 1.0, additive), true, -1.0, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = (tick % 5) * 13 + (21 if pow else 17)
	var crackles := 5 if pow else 4
	for j in crackles:
		var a := TAU * j / crackles + rng.randf_range(-0.4, 0.4)
		var d := Vector2.from_angle(a)
		_bolt(canvas, additive, _jag(at + d * r * 0.6, at + d * r * rng.randf_range(1.8, 2.4), j + 3 + tick % 5, 1.0, 3), pal, 0.9, 0.95)
	if pow:
		for k in 12:
			if k % 2 == 0:
				canvas.draw_arc(at, r * 2.0, TAU * k / 12.0, TAU * (k + 1) / 12.0, 4, _c(pal.core, 0.8, additive), 0.9, true)


func _draft_blast(canvas: CanvasItem, additive: bool, hit: Vector2, progress: float, pow: bool, seed: int) -> void:
	var pal: Dictionary = D_GOLD if pow else D_BLUE
	# Visual reach follows today's damage radius; Pow bullets of the three-way are smaller, like their craters.
	var grow := 0.85 if pow else 1.0
	var radius := (6.0 + progress * 24.0) * grow
	var alpha := 1.0 - progress * 0.75
	if not additive and progress < 0.3:
		canvas.draw_circle(hit, radius * 1.6, Color(1, 1, 1, 0.10), true, -1.0, true)
	if pow and progress < 0.7:
		_sky_strike(canvas, additive, hit, progress, seed)
	if progress < 0.25:
		canvas.draw_circle(hit, 6.0 * grow, _c(pal.core, 0.9, additive), true, -1.0, true)
		canvas.draw_circle(hit, 11.0 * grow, _c(pal.main, 0.4, additive), true, -1.0, true)
	canvas.draw_arc(hit, radius, PI, TAU, 40, _c(pal.main, alpha, additive), 2.2 * grow, true)
	canvas.draw_arc(hit, radius * 0.7, PI, TAU, 40, _c(pal.glow, alpha * 0.5, additive), 3.5 * grow, true)
	for side in [-1.0, 1.0]:
		var end := hit + Vector2(side * radius * 1.25, 0)
		_bolt(canvas, additive, _jag(hit, end, seed + int(side + 3), 2.2, 7), pal, 1.6 * grow, alpha)
	var ups := 4 if pow else 3
	for j in ups:
		var a := PI + PI * (j + 1) / (ups + 1)
		var end := hit + Vector2.from_angle(a) * (radius + 6.0 * grow)
		_bolt(canvas, additive, _jag(hit, end, seed + 30 + j, 2.6, 4), pal, 1.3 * grow, alpha)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 40
	for s in (12 if pow else 8):
		var a := PI + rng.randf_range(0.1, PI - 0.1)
		var p := hit + Vector2.from_angle(a) * radius * rng.randf_range(0.7, 1.3) + Vector2(0, progress * progress * 10.0)
		canvas.draw_circle(p, 0.9 * grow, _c(pal.core, alpha, additive), true, -1.0, true)


func _sky_strike(canvas: CanvasItem, additive: bool, hit: Vector2, progress: float, seed: int) -> void:
	var alpha := 1.0 - progress / 0.7
	var top := hit + Vector2(-10.0, -70.0)
	var main := _jag(top, hit, seed + 77, 5.0, 9)
	canvas.draw_polyline(main, _c(D_GOLD.glow, alpha * 0.45, additive), 6.0, true)
	canvas.draw_polyline(main, _c(D_GOLD.main, alpha, additive), 2.8, true)
	canvas.draw_polyline(main, _c(D_GOLD.core, alpha, additive), 1.1, true)
	for b in 2:
		var from := main[3 + b * 3]
		_bolt(canvas, additive, _jag(from, from + Vector2(-9.0 + b * 20.0, 10.0), seed + 80 + b, 2.0, 3), D_GOLD, 1.0, alpha * 0.8)


# ------------------------------------------------------------------ crater decal


func _solid(point: Vector2) -> bool:
	for shape in match_state.terrain:
		if shape is Rect2 and shape.has_point(point):
			return true
	return false


## The circle the rules cut, with a light wobble, kept only where it borders solid ground.
func _rim_runs(center: Vector2, radius: float, seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var runs := []
	var run := PackedVector2Array()
	var steps := 64
	for i in range(steps + 1):
		var a := TAU * i / steps
		var wobble := 1.0 + rng.randf_range(-0.022, 0.022) + (0.04 if i % 8 == 3 else 0.0)
		var squash := Vector2(1.0, draft_depth_ratio)
		var p := center + Vector2.from_angle(a) * radius * wobble * squash
		var outside := center + Vector2.from_angle(a) * (radius + 2.5) * squash
		if _solid(outside):
			run.append(p)
		elif run.size() > 0:
			if run.size() > 1:
				runs.append(run)
			run = PackedVector2Array()
	if run.size() > 1:
		runs.append(run)
	return runs


func _crack_list(center: Vector2, radius: float, pow: bool, seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 900
	var list := []
	var starts := []
	for run: PackedVector2Array in _rim_runs(center, radius, seed):
		for p in run:
			starts.append(p)
	if starts.is_empty():
		return list
	var count := 9 if pow else 7
	for k in count:
		var start: Vector2 = starts[int((k + rng.randf_range(0.2, 0.8)) / count * starts.size()) % starts.size()]
		var out := (start - center).normalized().rotated(rng.randf_range(-0.35, 0.35))
		var length := rng.randf_range(5.0, 10.0) * (1.2 if pow else 1.0)
		var crack := _clip(_jag(start, start + out * length, seed + 500 + k, 1.4, 4))
		if crack.size() >= 2:
			list.append(crack)
			if crack.size() >= 3 and rng.randf() < 0.6:
				var from: Vector2 = crack[2]
				var fork := out.rotated(rng.randf_range(0.5, 0.9) * (1.0 if rng.randf() < 0.5 else -1.0))
				var branch := _clip(_jag(from, from + fork * length * 0.5, seed + 700 + k, 0.8, 2))
				if branch.size() >= 2:
					list.append(branch)
	return list


## Cuts a crack at the first point that leaves solid ground, so no crack floats in the air.
func _clip(points: PackedVector2Array) -> PackedVector2Array:
	var kept := PackedVector2Array()
	for p in points:
		if not _solid(p + Vector2(0, 0.5)) and not kept.is_empty():
			break
		kept.append(p)
	return kept


func _draft_crater(canvas: CanvasItem, additive: bool, crater: Dictionary) -> void:
	var center: Vector2 = crater.point
	var radius: float = crater.radius
	var pow: bool = crater.pow
	var seed := hash(center)
	var turns := draft_volley - int(crater.volley)
	var cracks := _crack_list(center, radius, pow, seed)
	if not additive:
		# Lasting rim: a thin burnt line on the lightly wobbly edge, so the stepped cut never shows bare.
		for run: PackedVector2Array in _rim_runs(center, radius, seed):
			canvas.draw_polyline(run, Color(D_CRACK, 0.55), 1.4, true)
		var soot_strength := 1.0 if turns == 0 else (0.5 if pow and turns == 1 else 0.0)
		if soot_strength > 0.0:
			var soot: Color = (D_GOLD if pow else D_BLUE).soot
			for run: PackedVector2Array in _rim_runs(center, radius, seed):
				for layer in 2:
					var band := PackedVector2Array()
					for p in run:
						band.append(p + (p - center).normalized() * (layer + 1) * 1.6)
					canvas.draw_polyline(band, Color(soot, (0.4 - layer * 0.15) * soot_strength), 2.2, true)
		for crack in cracks:
			canvas.draw_polyline(crack, Color(D_CRACK, 0.9), 1.1, true)
	if pow and turns < 2:
		var strength := 1.0 if turns == 0 else 0.45
		for run: PackedVector2Array in _rim_runs(center, radius, seed):
			canvas.draw_polyline(run, _c(D_EMBER, 0.5 * strength, additive), 2.0, true)
		for crack in cracks:
			canvas.draw_polyline(crack.slice(0, 3), _c(Color("#ffb347"), 0.7 * strength, additive), 0.35, true)


# ------------------------------------------------------------------ helpers


func _jag(a: Vector2, b: Vector2, seed: int, amp: float, steps := 6) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var n := (b - a).normalized().orthogonal()
	var pts := PackedVector2Array([a])
	for i in range(1, steps):
		pts.append(a.lerp(b, float(i) / steps) + n * rng.randf_range(-amp, amp))
	pts.append(b)
	return pts


func _bolt(canvas: CanvasItem, additive: bool, pts: PackedVector2Array, pal: Dictionary, width: float, alpha := 1.0) -> void:
	canvas.draw_polyline(pts, _c(pal.glow, alpha * 0.4, additive), width * 2.6, true)
	canvas.draw_polyline(pts, _c(pal.main, alpha, additive), width, true)
	canvas.draw_polyline(pts, _c(pal.core, alpha, additive), width * 0.4, true)
