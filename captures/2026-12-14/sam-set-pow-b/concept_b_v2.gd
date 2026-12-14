extends SceneTree

## Cổng A · concept v2 Sấm Sét (phương án B), làm lại cả đầu đạn, vệt tia và nổ theo mẫu DDTank41 / gunny-online:
## - Vệt: chuỗi hạt sáng cộng màu nhả mỗi 0,03 s, sống 0,5 s, nhỏ dần 1 → 0,4, mờ 0,7 → 0 (DDTank emitter 6);
##   Pow sống 0,3 s, cỡ 1,2 → 0,8 (emitter 16). Thêm sợi điện chạy dọc chuỗi hạt.
## - Đầu đạn: quả cầu plasma nhấp nháy 5 khung (gunny-online bullet9, đổi khung mỗi 4 tick).
## - Nổ: chớp trắng, sóng vòng, tia điện bò dọc mặt đất. Pow: thêm sét giáng từ trên xuống điểm rơi.
## Bản vẽ thử, không dùng code game. Chạy:
##   tools/capture-script.sh res://captures/2026-12-14/sam-set-pow-b/concept_b_v2.gd captures/2026-12-14/sam-set-pow-b

const ZOOM := 3.0
const CELL := Vector2(110, 80)
const GROUND := 40.0
const HIT := Vector2(62, 40)
const SKY := Color("#4d7aa6")
const WALL := Color("#3f6472")
const RIM := Color("#ffc27a")
const CRATER := 24.0
const POW_CRATER := 1.2
const POW_RADIUS := 1.18
const BLAST_RADIUS := 82.0

const BLUE := {"glow": Color("#1f8fff"), "main": Color("#4fd2ff"), "core": Color("#f2fdff"), "soot": Color("#141c2a")}
const GOLD := {"glow": Color("#ff9a10"), "main": Color("#ffd84a"), "core": Color("#fffbe6"), "soot": Color("#21140a")}

## Frames shown per row: 0 bay, 1 chạm, 2 nổ giữa, 3 hố + vết cháy, 4 hố sau 1 lượt.
const TITLES := ["1 · Đang bay", "2 · Chạm (0,05 s)", "3 · Nổ giữa (0,18 s)", "4 · Hố nứt + cháy", "5 · Sau 1 lượt"]


## One drawing layer. The scene stacks a normal layer (sky, ground, soot, text) under an additive
## layer (glow, bolts), like DDTank's blendMode="add" particles.
class Layer extends Node2D:
	var additive := false
	var font: Font
	var _origin := Vector2.ZERO
	var _scale := ZOOM

	func cell_origin(row: int, col: int) -> Vector2:
		return Vector2(130 + col * 335, 128 + row * 268)

	func real_origin(row: int, col: int) -> Vector2:
		return Vector2(1100 + col * 120, 700 + row * 100)

	func _draw() -> void:
		if not additive:
			draw_rect(Rect2(Vector2.ZERO, Vector2(1800, 1010)), Color("#1d2633"))
			_header()
		for row in 2:
			for col in 5:
				_place(cell_origin(row, col), ZOOM)
				_cell(col, row == 1)
				_place(real_origin(row, col), 1.0)
				_cell(col, row == 1)
		draw_set_transform(Vector2.ZERO)
		if not additive:
			for row in 2:
				for col in 5:
					draw_rect(Rect2(cell_origin(row, col), CELL * ZOOM), Color("#0b1118"), false, 2.0)
					draw_rect(Rect2(real_origin(row, col), CELL), Color("#0b1118"), false, 1.0)
			_specs()

	func _place(origin: Vector2, scale: float) -> void:
		_origin = origin
		_scale = scale
		draw_set_transform(origin, 0.0, Vector2.ONE * scale)

	func _text(at: Vector2, text: String, size: int, color: Color) -> void:
		draw_set_transform(Vector2.ZERO)
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

	func _header() -> void:
		_text(Vector2(24, 40), "Sấm Sét · phương án B · concept v2 (vẽ lại đầu đạn, vệt tia, nổ) · phóng to ×3", 26, Color.WHITE)
		_text(Vector2(24, 72), "Mẫu: vệt hạt sáng cộng màu của DDTank41, đầu đạn plasma nhấp nháy của gunny-online. Thường xanh lam, Pow vàng + sét giáng.", 18, Color("#c9d6e6"))
		for c in TITLES.size():
			_text(Vector2(150 + c * 335, 112), TITLES[c], 18, Color("#ffe9b8"))
		_text(Vector2(24, 128 + 130), "Thường", 24, BLUE.main)
		_text(Vector2(24, 128 + 268 + 130), "Pow", 24, GOLD.main)

	# ---------------------------------------------------------------- cells

	func _cell(frame: int, pow: bool) -> void:
		var crater := CRATER * (POW_CRATER if pow else 1.0)
		if not additive:
			draw_rect(Rect2(Vector2.ZERO, CELL), SKY)
			_ground(crater if frame >= 3 else 0.0)
			if frame == 3:
				_scorch(crater, pow, 1.0)
			elif frame == 4:
				_scorch(crater, pow, 0.5 if pow else 0.0)
		match frame:
			0:
				_flight(Vector2(72, 26), Vector2(120, 40), pow, 0.0)
			1:
				_flight(HIT + Vector2(-3, -2), Vector2(110, 80), pow, 0.0, 0.45)
				_blast(0.08, pow)
			2:
				_blast(0.5, pow)
			3:
				if pow:
					_embers(crater, 1.0)
			4:
				if pow:
					_embers(crater, 0.45)

	func _ground(crater: float) -> void:
		var poly := PackedVector2Array([Vector2(0, GROUND)])
		if crater > 0.0:
			poly.append_array(_crater_rim(crater))
		poly.append(Vector2(CELL.x, GROUND))
		var rim := poly.duplicate()
		poly.append(CELL)
		poly.append(Vector2(0, CELL.y))
		draw_colored_polygon(poly, WALL)
		draw_polyline(rim, RIM, 1.6)

	## Spherical bowl (depth = radius, like the game's circular cut) with a lightly cracked edge:
	## the radius wobbles ±6% with small notches, fixed per crater.
	func _crater_rim(crater: float) -> PackedVector2Array:
		var rng := RandomNumberGenerator.new()
		rng.seed = int(crater * 10.0)
		var rim := PackedVector2Array()
		var steps := 40
		for i in range(0, steps + 1):
			var a := PI * i / steps
			var wobble := 1.0 if i == 0 or i == steps else 1.0 + rng.randf_range(-0.022, 0.022)
			if i % 8 == 3:
				wobble += 0.04
			rim.append(Vector2(HIT.x - cos(a) * crater * wobble, GROUND + sin(a) * crater * wobble))
		return rim

	# ---------------------------------------------------------------- flight

	## Particle ribbon behind the head: one glow particle every 0.03 s along the real arc.
	func _flight(head: Vector2, velocity: Vector2, pow: bool, phase: float, cut := 1.0) -> void:
		var pal: Dictionary = GOLD if pow else BLUE
		var life := 0.3 if pow else 0.5
		var size_from := 1.2 if pow else 1.0
		var size_to := 0.8 if pow else 0.4
		var gravity := Vector2(0, 160)
		var points := PackedVector2Array()
		var count := int(life / 0.03 * cut)
		for k in count:
			var tb := k * 0.03
			points.append(head - velocity * tb + gravity * 0.5 * tb * tb)
		if not additive:
			# Soft dark under-trail keeps the glow readable on bright skies.
			for k in range(1, points.size()):
				var f := float(k) / points.size()
				draw_line(points[k - 1], points[k], Color(0.04, 0.08, 0.16, 0.22 * (1.0 - f)), (5.5 if pow else 4.0) * (1.0 - f * 0.6), true)
		var base := 4.2 if pow else 3.4
		for k in range(points.size() - 1, 0, -1):
			var f := float(k) / points.size()
			var size := base * lerpf(size_from, size_to, f)
			var alpha := lerpf(0.7, 0.0, f)
			draw_circle(points[k], size * 1.6, _col(pal.glow, alpha * 0.35), true, -1.0, true)
			draw_circle(points[k], size * 0.8, _col(pal.main, alpha * 0.8), true, -1.0, true)
		# Electric thread through the first part of the ribbon, re-rolled every frame in game.
		var thread := PackedVector2Array()
		var rng := RandomNumberGenerator.new()
		rng.seed = 11 if pow else 5
		var reach := mini(points.size(), 10 if pow else 9)
		for k in reach:
			var n := (velocity.normalized()).orthogonal()
			thread.append(points[k] + n * rng.randf_range(-3.0, 3.0) * (0.3 + float(k) / reach))
		draw_polyline(thread, _col(pal.main, 0.9), 1.4, true)
		draw_polyline(thread, _col(pal.core, 0.9), 0.6, true)
		if pow:
			var twin := PackedVector2Array()
			for k in reach:
				var n := (velocity.normalized()).orthogonal()
				twin.append(points[k] + n * sin(k * 1.3) * 3.4)
			draw_polyline(twin, _col(pal.core, 0.75), 0.9, true)
		_orb(head, velocity, pow)

	## Plasma orb head with crackles; gunny-online cycles five crackle frames every 4 ticks.
	func _orb(at: Vector2, velocity: Vector2, pow: bool) -> void:
		var pal: Dictionary = GOLD if pow else BLUE
		var r := 4.2 * (1.4 if pow else 1.0)
		draw_circle(at, r * 2.2, _col(pal.glow, 0.35), true, -1.0, true)
		draw_circle(at, r * 1.3, _col(pal.main, 0.75), true, -1.0, true)
		draw_circle(at, r * 0.65, _col(pal.core, 1.0), true, -1.0, true)
		var rng := RandomNumberGenerator.new()
		rng.seed = 21 if pow else 17
		var crackles := 5 if pow else 4
		for j in crackles:
			var a := TAU * j / crackles + rng.randf_range(-0.4, 0.4)
			var d := Vector2.from_angle(a)
			_bolt(_jag(at + d * r * 0.6, at + d * r * rng.randf_range(1.8, 2.4), j + 3, 1.0, 3), pal, 0.9, 0.95)
		if pow:
			# Charged ring around the Pow head.
			for k in 12:
				if k % 2 == 0:
					draw_arc(at, r * 2.0, TAU * k / 12.0, TAU * (k + 1) / 12.0, 4, _col(pal.core, 0.8), 0.9, true)

	# ---------------------------------------------------------------- blast

	func _blast(progress: float, pow: bool) -> void:
		var pal: Dictionary = GOLD if pow else BLUE
		var grow := POW_RADIUS if pow else 1.0
		var radius := (6.0 + progress * 24.0) * grow
		var alpha := 1.0 - progress * 0.75
		if not additive:
			if progress < 0.3:
				draw_circle(HIT, radius * 1.6, Color(1, 1, 1, 0.10), true, -1.0, true)
		if pow and progress < 0.7:
			_sky_strike(progress)
		if progress < 0.25:
			draw_circle(HIT, 6.0 * grow, _col(pal.core, 0.9), true, -1.0, true)
			draw_circle(HIT, 11.0 * grow, _col(pal.main, 0.4), true, -1.0, true)
		draw_arc(HIT, radius, PI, TAU, 40, _col(pal.main, alpha), 2.2 * grow, true)
		draw_arc(HIT, radius * 0.7, PI, TAU, 40, _col(pal.glow, alpha * 0.5), 3.5 * grow, true)
		# Arcs crawl along the surface both ways, then a few jump up.
		for side in [-1.0, 1.0]:
			var end := HIT + Vector2(side * radius * 1.25, 0)
			_bolt(_jag(HIT, end, int(side + 3) + (7 if pow else 0), 2.2, 7), pal, 1.6 * grow, alpha)
		var ups := 4 if pow else 3
		for j in ups:
			var a := PI + PI * (j + 1) / (ups + 1)
			var end := HIT + Vector2.from_angle(a) * (radius + 6.0 * grow)
			_bolt(_jag(HIT, end, 30 + j + (9 if pow else 0), 2.6, 4), pal, 1.3 * grow, alpha)
		var rng := RandomNumberGenerator.new()
		rng.seed = 40 if pow else 41
		var sparks := 12 if pow else 8
		for s in sparks:
			var a := PI + rng.randf_range(0.1, PI - 0.1)
			var p := HIT + Vector2.from_angle(a) * radius * rng.randf_range(0.7, 1.3) + Vector2(0, progress * progress * 10.0)
			draw_circle(p, 0.9 * grow, _col(pal.core, alpha), true, -1.0, true)

	## Pow only: a bolt drops from the top of the frame onto the landing point.
	func _sky_strike(progress: float) -> void:
		var alpha := 1.0 - progress / 0.7
		var top := Vector2(HIT.x - 10.0, -4.0)
		var main := _jag(top, HIT, 77, 6.0, 9)
		draw_polyline(main, _col(GOLD.glow, alpha * 0.45), 7.0, true)
		draw_polyline(main, _col(GOLD.main, alpha), 3.2, true)
		draw_polyline(main, _col(GOLD.core, alpha), 1.3, true)
		for b in 2:
			var from := main[3 + b * 3]
			var branch := _jag(from, from + Vector2(-9.0 + b * 20.0, 10.0), 80 + b, 2.0, 3)
			_bolt(branch, GOLD, 1.1, alpha * 0.8)

	# ---------------------------------------------------------------- crater

	## Burn: a thin soot band hugging the bowl plus small black lightning cracks running into the wall.
	func _scorch(crater: float, pow: bool, strength: float) -> void:
		if additive:
			return
		var soot: Color = (GOLD if pow else BLUE).soot
		if strength <= 0.0:
			for crack in _cracks(crater, pow):
				draw_polyline(crack, Color("#05070b", 0.9), 1.1, true)
			return
		var rim := _crater_rim(crater)
		var center := Vector2(HIT.x, GROUND)
		for layer in 2:
			var band := PackedVector2Array()
			for p in rim:
				band.append(p + (p - center).normalized() * (layer + 1) * 1.6)
			draw_polyline(band, Color(soot, (0.4 - layer * 0.15) * strength), 2.2, true)
		for crack in _cracks(crater, pow):
			draw_polyline(crack, Color("#05070b", 0.9), 1.1, true)

	## Small branching black bolts from the rim outward into the wall (and along the surface at both lips).
	func _cracks(crater: float, pow: bool) -> Array:
		var rng := RandomNumberGenerator.new()
		rng.seed = 900 + int(crater)
		var rim := _crater_rim(crater)
		var center := Vector2(HIT.x, GROUND)
		var list := []
		var count := 9 if pow else 7
		for k in count:
			var i := int(lerpf(3.0, rim.size() - 4.0, (k + rng.randf_range(0.2, 0.8)) / count))
			var start := rim[i]
			var out := (start - center).normalized().rotated(rng.randf_range(-0.35, 0.35))
			var length := rng.randf_range(5.0, 10.0) * (1.2 if pow else 1.0)
			var crack := _jag(start, start + out * length, 500 + k, 1.4, 4)
			list.append(crack)
			if rng.randf() < 0.6:
				var from := crack[2]
				var fork := out.rotated(rng.randf_range(0.5, 0.9) * (1.0 if rng.randf() < 0.5 else -1.0))
				list.append(_jag(from, from + fork * length * 0.5, 700 + k, 0.8, 2))
		for side in [-1.0, 1.0]:
			var lip := Vector2(HIT.x + side * crater, GROUND)
			list.append(_jag(lip + Vector2(0, 1.5), lip + Vector2(side * rng.randf_range(5.0, 8.0), 2.5), 800 + int(side), 0.8, 3))
		return list

	## Pow: embers glow inside the cracks and along the bowl, fading over two turns.
	func _embers(crater: float, strength: float) -> void:
		var rim := _crater_rim(crater)
		draw_polyline(rim, _col(Color("#ff7a10"), 0.5 * strength), 2.0, true)
		for crack in _cracks(crater, true):
			draw_polyline(crack.slice(0, 3), _col(Color("#ffb347"), 0.7 * strength), 0.35, true)

	# ---------------------------------------------------------------- helpers

	## Real colour on the normal layer; the additive layer only adds a third of it as brightness.
	func _col(c: Color, a: float) -> Color:
		return Color(c, a * (0.35 if additive else 1.0))

	func _jag(a: Vector2, b: Vector2, seed: int, amp: float, steps := 6) -> PackedVector2Array:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed
		var n := (b - a).normalized().orthogonal()
		var pts := PackedVector2Array([a])
		for i in range(1, steps):
			pts.append(a.lerp(b, float(i) / steps) + n * rng.randf_range(-amp, amp))
		pts.append(b)
		return pts

	func _bolt(pts: PackedVector2Array, pal: Dictionary, width: float, alpha := 1.0) -> void:
		draw_polyline(pts, _col(pal.glow, alpha * 0.4), width * 2.6, true)
		draw_polyline(pts, _col(pal.main, alpha), width, true)
		draw_polyline(pts, _col(pal.core, alpha), width * 0.4, true)

	# ---------------------------------------------------------------- notes

	func _specs() -> void:
		var y := 680.0
		_text(Vector2(24, y), "Cơ chế và thông số (đề xuất, chốt ở SD-11 trước khi sửa luật)", 22, Color.WHITE)
		var rows := [
			["", "Thường", "Pow"],
			["Đầu đạn", "Cầu plasma xanh, 4 tia nhấp nháy", "Cầu vàng to 1,4×, 5 tia, vòng tích điện"],
			["Vệt tia", "Hạt sáng 0,03 s, sống 0,5 s, cỡ 1→0,4", "Sống 0,3 s, cỡ 1,2→0,8, sợi điện đôi"],
			["Nổ", "Chớp trắng, sóng vòng, tia bò mặt đất", "Thêm sét giáng từ trên xuống điểm rơi"],
			["Hố", "24 px", "29 px (pow_crater 1,2), mỗi viên"],
			["Bán kính sát thương", "82 px", "97 px (pow_radius 1,18)"],
			["Viền hố", "Cầu, viền gợn nhẹ, nứt đen hình tia sét (giữ lâu)", "Như thường, nứt dài hơn, than hồng mờ dần 2 lượt"],
			["Rung màn", "Nhẹ (2 px, 0,12 s)", "Vừa (4 px, 0,2 s)"],
		]
		for i in rows.size():
			var yy := y + 32 + i * 26
			var color := Color("#ffe9b8") if i == 0 else Color("#dfe7f1")
			_text(Vector2(24, yy), rows[i][0], 17, color)
			_text(Vector2(230, yy), rows[i][1], 17, BLUE.main if i == 0 else color)
			_text(Vector2(590, yy), rows[i][2], 17, GOLD.main if i == 0 else color)
		_text(Vector2(1100, 680), "Cỡ thật trong trận (×1)", 22, Color.WHITE)
		_text(Vector2(1100, 920), "Tham khảo: DDTank41 partical.xml emitter 6 (#33CCFF) và 16 (Pow #CC0099),", 15, Color("#c9d6e6"))
		_text(Vector2(1100, 942), "blendMode add, Shake khi nổ; gunny-online bullet9 32 px, 5 khung nhấp nháy,", 15, Color("#c9d6e6"))
		_text(Vector2(1100, 964), "Pow bán kính +5. Chỉ học cách làm, không chép hình.", 15, Color("#c9d6e6"))


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else "user://"
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1800, 1010)
	for additive in [false, true]:
		var layer := Layer.new()
		layer.additive = additive
		layer.font = ThemeDB.fallback_font
		if additive:
			var material := CanvasItemMaterial.new()
			material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			layer.material = material
		root.add_child(layer)
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir + "/concept-b-v2-1800.png")
	quit()
