extends SceneTree

## Capture scenario, gate A concept (docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau):
## three versions of the +12 lightning that clings to the body (SD-11 HK-3, references
## tham-chieu/sd-11/11-*.png and 12-*.png), against the current lightning. Concept only: the bolts are
## drawn here, nothing in equipment/gear_rank.gd changes until a version is approved.
## Writes sd11-set-dien-bag.png (70 frames at 25 ms, 1.75 s, bag size, one row per version, source for the GIFs)
## and sd11-set-dien-overview.png (eight of them (every 225 ms), plus play size on the 960×540 sky).
## Run with tools/capture-script.sh res://tools/captures/sd11_set_dien_cong12.gd [output-dir].
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const GearRank = preload("res://equipment/gear_rank.gd")
const LightningBolt = preload("res://equipment/lightning_bolt.gd")

const FRAMES := 70
const STEP := 0.025
const START := 1.0
const BAG_CELL := Vector2(150, 190)
const PLAY_CELL := Vector2(150, 104)
const BACKGROUND := Color(1, 0, 1)

# Name, then per-version settings (segs = kinks, forks = twigs). "old" draws the lightning kept in gear_rank.gd (GearRank.lightning).
const VERSIONS := [
	{"name": "Hiện tại", "old": true},
	{"name": "B · vừa", "count": 3, "period": 0.65, "skip": 0.15, "ax0": 0.06, "ax1": 0.12, "lean0": 0.0, "lean1": 0.6,
		"kinds": [{"life": 0.22, "root": 0.024, "len0": 0.3, "len1": 0.44, "segs": 3}]},
	{"name": "C · dài, to", "count": 3, "period": 0.55, "skip": 0.1, "ax0": 0.05, "ax1": 0.1, "lean0": 0.0, "lean1": 0.7,
		"kinds": [{"life": 0.28, "root": 0.028, "len0": 0.36, "len1": 0.5, "segs": 4}]},
	# D: each flash is randomly a B or a C, ten slots spread evenly round the figure.
	{"name": "D · B và C ngẫu nhiên, vòng quanh", "count": 10, "period": 0.6, "skip": 0.1, "ring": true,
		"kinds": [{"life": 0.22, "root": 0.024, "len0": 0.3, "len1": 0.44, "segs": 3}, {"life": 0.28, "root": 0.028, "len0": 0.36, "len1": 0.5, "segs": 4}]},
]

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		for cell in cells:
			var origin: Vector2 = cell.origin
			draw_rect(Rect2(origin, cell.size), cell.fill)
			var fit: Dictionary = Stage.layout(Rect2(Vector2.ZERO, cell.size), cell.max_scale)
			fit.feet += origin
			# Figure height the lightning is sized from (the former FigureStage.LIGHT_UNIT).
			var h: float = 50.0 * fit.scale
			var t: float = cell.time
			if cell.fill_disc:
				Stage.disc(self, fit, Color("#e8d9b0"), Color("#b09468"))
			var version: Dictionary = cell.version
			if version.get("old", false):
				GearRank.lightning(self, fit.feet, h, t, false)
				cell.rig.draw(self, fit.feet, 1.0, 26.0, fit.scale, {"hide_shadow": true})
				GearRank.lightning(self, fit.feet, h, t, true)
			else:
				arcs(self, fit.feet, h, t, false, version)
				cell.rig.draw(self, fit.feet, 1.0, 26.0, fit.scale, {"hide_shadow": true})
				arcs(self, fit.feet, h, t, true, version)

	## Short flashes of lightning: each slot picks a random moment, pops in at full strength, then
	## fades out within `life` seconds. One ribbon per flash, no branches: a zig-zag path whose width
	## swells in the middle and comes to a point at both ends.
	static func arcs(canvas: CanvasItem, feet: Vector2, h: float, time: float, front: bool, v: Dictionary) -> void:
		for i in int(v.count):
			var period: float = v.period + 0.11 * (i % 3)
			var phase := time / period + i * 0.37
			var cycle := floori(phase)
			var age := (phase - cycle) * period
			var rng := RandomNumberGenerator.new()
			rng.seed = hash(Vector2i(i, cycle))
			# Each flash is one of the listed kinds (a B or a C in version D).
			var kinds: Array = v.kinds
			var kind: Dictionary = kinds[rng.randi() % kinds.size()]
			# Random start inside the period, so flashes do not tick like a clock.
			var start: float = rng.randf_range(0.0, maxf(0.0, period - kind.life))
			age -= start
			if age < 0.0 or age > kind.life or rng.randf() < v.skip:
				continue
			var anchor: Vector2
			var heading: float
			var behind := false
			if v.get("ring", false):
				# Slot i owns the i-th slice of the ring round the body, so the flashes stay spread out.
				var theta := (i + rng.randf_range(0.1, 0.9)) / float(v.count) * TAU
				var center := feet + Vector2(0, -0.3 * h)
				var offset := Vector2(cos(theta) * 0.13 * h, sin(theta) * 0.27 * h)
				anchor = center + offset
				heading = offset.angle() + rng.randf_range(-0.35, 0.35)
				# Never aim down past the feet: the frame ends just under them.
				var aim := Vector2.from_angle(heading)
				aim.y = minf(aim.y, 0.3)
				heading = aim.angle()
				# Above the chest the head is in the way: those flashes go behind the figure.
				behind = anchor.y < feet.y - 0.45 * h
			else:
				var side := 1.0 if rng.randf() < 0.5 else -1.0
				anchor = feet + Vector2(side * rng.randf_range(v.ax0, v.ax1) * h, -rng.randf_range(0.06, 0.3) * h)
				var lift: float = rng.randf_range(v.lean0, v.lean1)
				heading = -lift if side > 0.0 else PI + lift
			if behind:
				if front:
					continue
			elif (rng.randf() < 0.65) != front:
				continue
			var length: float = rng.randf_range(kind.len0, kind.len1) * h
			# Full strength at once, then fade out.
			var alpha := pow(1.0 - age / kind.life, 1.4)
			var points := PackedVector2Array([anchor])
			var kinks := int(kind.segs)
			var turn := 1.0 if rng.randf() < 0.5 else -1.0
			for k in kinks:
				var angle := heading + turn * rng.randf_range(0.55, 1.05)
				turn = -turn
				var next: Vector2 = points[k] + Vector2(cos(angle), sin(angle)) * length / kinks * rng.randf_range(0.5, 1.5)
				# Kinks may turn back down: keep every point above the ground line.
				next.y = minf(next.y, feet.y)
				points.append(next)
			LightningBolt.draw(canvas, points, maxf(1.2, h * kind.root), alpha)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	RenderingServer.set_default_clear_color(BACKGROUND)
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var gear := {"shirt": "shirt_pilot", "hat": "hat_captain", "hair": "hair_short", "weapon": "weapon_cannon"}
	var rig := Rig.new(Catalog.fitting_look(gear), Color.WHITE)
	rig.advance(0.4)

	# 1. Bag size, all frames, one row per version.
	var size := Vector2i(int(FRAMES * BAG_CELL.x), int(VERSIONS.size() * BAG_CELL.y))
	for row in VERSIONS.size():
		for frame in FRAMES:
			sheet.cells.append(_cell(rig, VERSIONS[row], START + frame * STEP,
				Vector2(frame * BAG_CELL.x, row * BAG_CELL.y), BAG_CELL, Color("#fff6d8"), true, 2.475))
	await _shoot(size, sheet, "sd11-set-dien-bag.png")

	# 2. Overview: eight frames at bag size and at play size (scale 1.0 on the sky).
	var every := 9
	var columns := FRAMES / every
	var label_gap := 22.0
	var play_top := VERSIONS.size() * BAG_CELL.y + label_gap
	size = Vector2i(int(columns * BAG_CELL.x), int(play_top + VERSIONS.size() * PLAY_CELL.y))
	sheet.cells.clear()
	for row in VERSIONS.size():
		for column in columns:
			var time: float = START + column * every * STEP
			sheet.cells.append(_cell(rig, VERSIONS[row], time, Vector2(column * BAG_CELL.x, row * BAG_CELL.y),
				BAG_CELL, Color("#fff6d8"), true, 2.475))
			sheet.cells.append(_cell(rig, VERSIONS[row], time, Vector2(column * BAG_CELL.x, play_top + row * PLAY_CELL.y),
				PLAY_CELL, Color("#9fd3f0"), false, 1.0))
	await _shoot(size, sheet, "sd11-set-dien-overview.png")
	quit()


func _cell(rig: RefCounted, version: Dictionary, time: float, origin: Vector2, size: Vector2, fill: Color,
		disc: bool, max_scale: float) -> Dictionary:
	return {"rig": rig, "version": version, "time": time, "origin": origin, "size": size, "fill": fill,
		"fill_disc": disc, "max_scale": max_scale}


func _shoot(size: Vector2i, sheet: Sheet, name: String) -> void:
	root.content_scale_size = size
	root.size = size
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir.path_join(name))
	print("Saved ", out_dir.path_join(name))
