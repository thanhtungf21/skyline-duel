extends SceneTree

## Cổng A · concept phương án B cho Sấm Sét: đạn thường xanh lam, Pow vàng, nổ cùng màu đạn,
## hố có vết cháy sém, Pow hố to hơn (pow_crater 1,2) và vùng sát thương rộng hơn (pow_radius 1,18).
## Bản vẽ thử, không dùng code game. Chạy:
##   tools/capture-script.sh res://captures/2026-12-14/sam-set-pow-b/concept_b.gd captures/2026-12-14/sam-set-pow-b

const ZOOM := 3.0
const CELL := Vector2(110, 80)
const SKY := Color("#4d7aa6")
const WALL := Color("#3f6472")
const RIM := Color("#ffc27a")
const BLAST_RADIUS := 82.0
const CRATER := 24.0
const POW_CRATER := 1.2
const POW_RADIUS := 1.18

const BLUE := {"edge": Color("#0f2d55"), "main": Color("#3fb8ff"), "core": Color("#eefcff"),
	"branch": Color("#9fe6ff"), "glow": Color("#3fb8ff")}
const GOLD := {"edge": Color("#6a3a06"), "main": Color("#ffd326"), "core": Color("#fffbe0"),
	"branch": Color("#ffffff"), "glow": Color("#ffb020")}


class Board extends Node2D:
	var head_blue: Texture2D
	var head_gold: Texture2D
	var font: Font

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(1800, 1010)), Color("#1d2633"))
		_text(Vector2(24, 40), "Sấm Sét · phương án B · cổng A concept (bản vẽ thử, phóng to ×3)", 26, Color.WHITE)
		_text(Vector2(24, 72), "Thường: xanh lam từ đầu đạn tới nổ. Pow: vàng, hố to hơn, vùng sát thương rộng hơn, vết cháy còn 2 lượt.", 18, Color("#c9d6e6"))
		var titles := ["1 · Đang bay", "2 · Chạm", "3 · Nổ giữa", "4 · Hố + vết cháy", "5 · Hố sau 1 lượt"]
		for c in titles.size():
			_text(Vector2(150 + c * 335, 112), titles[c], 18, Color("#ffe9b8"))
		_row(0, false)
		_row(1, true)
		_specs()
		_real_size()

	func _text(at: Vector2, text: String, size: int, color: Color) -> void:
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

	func _row(row: int, pow: bool) -> void:
		var top := 128.0 + row * 268.0
		_text(Vector2(24, top + 130), "Pow" if pow else "Thường", 24, GOLD.main if pow else BLUE.main)
		for c in 5:
			var origin := Vector2(130 + c * 335, top)
			_origin = origin
			_scale = ZOOM
			draw_set_transform(origin, 0.0, Vector2.ONE * ZOOM)
			_cell(c, pow)
			draw_set_transform(Vector2.ZERO)
			draw_rect(Rect2(origin, CELL * ZOOM), Color("#0b1118"), false, 2.0)

	## One frame of the sequence in world pixels, inside a CELL-sized window.
	func _cell(frame: int, pow: bool) -> void:
		var pal: Dictionary = GOLD if pow else BLUE
		draw_rect(Rect2(Vector2.ZERO, CELL), SKY)
		var ground := 52.0
		var hit := Vector2(62, ground)
		var crater := CRATER * (POW_CRATER if pow else 1.0)
		var dug := frame >= 3
		_ground(ground, hit, crater if dug else 0.0)
		match frame:
			0:
				var head := Vector2(70, 28)
				_tail(head, Vector2(1, 0.32).normalized(), pow, 3)
				_head(head, Vector2(1, 0.32), pow)
			1:
				var head := hit + Vector2(-4, -3)
				_tail(head, Vector2(1, 0.55).normalized(), pow, 5)
				_head(head, Vector2(1, 0.55), pow)
				_blast(hit, 0.12, pow)
			2:
				_blast(hit, 0.5, pow)
			3:
				_scorch(hit, crater, pow, 1.0)
			4:
				_scorch(hit, crater, pow, 0.5 if pow else 0.0)

	func _ground(top: float, hit: Vector2, crater: float) -> void:
		var poly := PackedVector2Array()
		poly.append(Vector2(0, top))
		if crater > 0.0:
			poly.append(Vector2(hit.x - crater, top))
			for i in range(1, 16):
				var a := PI * i / 16.0
				poly.append(Vector2(hit.x - cos(a) * crater, top + sin(a) * crater * 0.62))
			poly.append(Vector2(hit.x + crater, top))
		poly.append(Vector2(CELL.x, top))
		poly.append(CELL)
		poly.append(Vector2(0, CELL.y))
		draw_colored_polygon(poly, WALL)
		var rim := poly.slice(0, poly.size() - 2)
		draw_polyline(rim, RIM, 1.6)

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
		draw_polyline(pts, Color(pal.edge, alpha * 0.9), width * 1.55, true)
		draw_polyline(pts, Color(pal.main, alpha), width, true)
		draw_polyline(pts, Color(pal.core, alpha), width * 0.35, true)

	func _tail(head: Vector2, dir: Vector2, pow: bool, seed: int) -> void:
		var pal: Dictionary = GOLD if pow else BLUE
		var length := 62.0 if pow else 46.0
		var pts := _jag(head, head - dir * length, seed, 5.4 if pow else 4.0, 9)
		_bolt(pts, pal, 4.6 if pow else 3.7)
		var mid := pts[4]
		var branch := _jag(mid, mid + (-dir).rotated(0.7) * (18.0 if pow else 13.0), seed + 9, 2.0, 3)
		_bolt(branch, {"edge": pal.edge, "main": pal.branch, "core": pal.core}, 1.8)
		if pow:
			var branch2 := _jag(pts[6], pts[6] + (-dir).rotated(-0.8) * 12.0, seed + 4, 2.0, 3)
			_bolt(branch2, {"edge": pal.edge, "main": pal.branch, "core": pal.core}, 1.5)

	func _head(at: Vector2, dir: Vector2, pow: bool) -> void:
		var tex: Texture2D = head_gold if pow else head_blue
		var scale := 1.4 if pow else 1.0
		var size := Vector2(40, 40.0 * tex.get_height() / tex.get_width()) * scale
		if pow:
			draw_circle(at, 9.0, Color(GOLD.glow, 0.28), true, -1.0, true)
		draw_set_transform(_origin + at * _scale, dir.angle(), Vector2.ONE * _scale)
		draw_texture_rect(tex, Rect2(Vector2(-size.x * 0.665, -size.y * 0.503), size), false)
		draw_set_transform(_origin, 0.0, Vector2.ONE * _scale)

	var _origin := Vector2.ZERO
	var _scale := ZOOM

	func _blast(at: Vector2, progress: float, pow: bool) -> void:
		var pal: Dictionary = GOLD if pow else BLUE
		var grow := POW_RADIUS if pow else 1.0
		var alpha := 1.0 - progress * 0.6
		var radius := (6.0 + progress * 24.0) * grow
		draw_circle(at, radius * 0.75, Color(pal.glow, 0.22 * alpha), true, -1.0, true)
		draw_arc(at, radius, 0, TAU, 40, Color(pal.edge, alpha * 0.8), 2.6, true)
		draw_arc(at, radius, 0, TAU, 40, Color(pal.main, alpha), 1.4, true)
		var arcs := 8 if pow else 6
		for j in arcs:
			var d := Vector2.from_angle(TAU * j / arcs - PI * 0.5)
			_bolt(_jag(at, at + d * (radius + 10.0 * grow), j * 13 + (5 if pow else 0), 3.0, 4), pal, 2.2, alpha)
		if progress < 0.3:
			draw_circle(at, 4.0 * grow, Color(pal.core, 0.95), true, -1.0, true)

	func _scorch(at: Vector2, crater: float, pow: bool, strength: float) -> void:
		if strength <= 0.0:
			return
		var soot := Color("#141c2a") if not pow else Color("#21140a")
		var rim := PackedVector2Array()
		for i in range(0, 25):
			var a := PI * i / 24.0
			rim.append(Vector2(at.x - cos(a) * crater, at.y + sin(a) * crater * 0.62))
		var lip := 7.0 if pow else 5.0
		var left := [Vector2(at.x - crater - lip, at.y)]
		var right := [Vector2(at.x + crater + lip, at.y)]
		var path := PackedVector2Array(left + Array(rim) + right)
		# Soot band inside the wall: three layers, darkest next to the crater edge.
		for layer in 3:
			var depth := (layer + 1) * (2.2 if pow else 1.8)
			var band := PackedVector2Array()
			for i in path.size():
				var p := path[i]
				var out := Vector2(0, 1) if i == 0 or i == path.size() - 1 else (p - Vector2(at.x, at.y - crater * 0.1)).normalized()
				band.append(p + out * depth)
			draw_polyline(band, Color(soot, (0.42 - layer * 0.1) * strength), 2.6, true)
		if pow:
			draw_polyline(rim, Color("#ff8a1f", 0.55 * strength), 2.4, true)
			draw_polyline(rim, Color("#ffd27a", 0.9 * strength), 1.0, true)
		else:
			for k in 2:
				var p := rim[6 + k * 12]
				var out := (p - at).normalized()
				_bolt(_jag(p + out * 1.5, p + out * 8.0, k + 2, 1.4, 3), BLUE, 0.9, 0.75 * strength)

	func _specs() -> void:
		var y := 680.0
		_text(Vector2(24, y), "Cơ chế (đề xuất, chốt ở SD-11 trước khi sửa luật)", 22, Color.WHITE)
		var rows := [
			["", "Thường", "Pow"],
			["Màu đạn · vệt · nổ", "Xanh lam #3FB8FF, nhánh xanh nhạt", "Vàng #FFD326, nhánh trắng, quầng cam"],
			["Đầu đạn", "shots/lightning.png (giữ)", "shots/lightning_pow.png (mới, to 1,4×)"],
			["Vệt tia", "46 px, 1 nhánh", "62 px, 2 nhánh"],
			["Hố", "24 px", "29 px (pow_crater 1,2) × 3 viên"],
			["Bán kính sát thương", "82 px", "97 px (pow_radius 1,18), mép vẫn về 0"],
			["Sát thương", "220", "3 viên × 0,596, trúng đủ 1,79 (giữ)"],
			["Vết cháy", "Muội xanh đen, 2 vệt điện, tắt sau 1 lượt", "Muội nâu, than hồng, mờ dần 2 lượt"],
		]
		for i in rows.size():
			var yy := y + 32 + i * 26
			var color := Color("#ffe9b8") if i == 0 else Color("#dfe7f1")
			_text(Vector2(24, yy), rows[i][0], 17, color)
			_text(Vector2(260, yy), rows[i][1], 17, BLUE.main if i == 0 else color)
			_text(Vector2(640, yy), rows[i][2], 17, GOLD.main if i == 0 else color)

	func _real_size() -> void:
		_text(Vector2(1100, 680), "Cỡ thật trong trận (×1)", 22, Color.WHITE)
		for r in 2:
			for c in 5:
				var origin := Vector2(1100 + c * 120, 700 + r * 100)
				draw_set_transform(origin, 0.0, Vector2.ONE)
				_origin = origin
				_scale = 1.0
				_cell_real(c, r == 1)
				draw_set_transform(Vector2.ZERO)
		_text(Vector2(1100, 912), "Vòng nét đứt: vùng sát thương thật (82 / 97 px), cùng tỉ lệ", 16, Color("#c9d6e6"))
		for r in 2:
			var c := Vector2(1240 + r * 290, 965)
			var radius := BLAST_RADIUS * (POW_RADIUS if r == 1 else 1.0) * 0.4
			for k in 36:
				if k % 2 == 0:
					draw_arc(c, radius, TAU * k / 36, TAU * (k + 1) / 36, 4, GOLD.main if r == 1 else BLUE.main, 1.5, true)
			_text(c + Vector2(radius + 8, 6), "%d px (×0,4)" % roundi(BLAST_RADIUS * (POW_RADIUS if r == 1 else 1.0)), 15, Color("#dfe7f1"))

	func _cell_real(frame: int, pow: bool) -> void:
		_cell(frame, pow)
		draw_rect(Rect2(Vector2.ZERO, CELL), Color("#0b1118"), false, 1.0)


var out_dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var here := ProjectSettings.globalize_path("res://captures/2026-12-14/sam-set-pow-b/")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1800, 1010)
	var board := Board.new()
	board.head_blue = load("res://art/equipment/arsenal/shots/lightning.png")
	board.head_gold = ImageTexture.create_from_image(Image.load_from_file(here + "lightning_pow_thu.png"))
	board.font = ThemeDB.fallback_font
	root.add_child(board)
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir + "/concept-b-1800.png")
	quit()
