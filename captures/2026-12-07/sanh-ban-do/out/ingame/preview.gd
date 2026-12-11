extends Control

const PLAYER_UI = preload("res://ui/player_ui.gd")
const BALOO = preload("res://art/fonts/Baloo2-Variable.ttf")
const SIZE := Vector2(960, 540)
const FRAME := Rect2(Vector2.ZERO, SIZE)
const NAVY := Color("#122a43")
const BRASS := Color("#dca85c")
const CREAM := Color("#fff4db")
const MUTED := Color("#e4dccb")
const INK := Color("#3b2414")
const GOLD := Color("#ffd75e")
const SHADOW := Color(0, 0, 0, 0.32)
const LABEL_SIZE := 18
const RIGHT_COLUMN := [
	["quest", "scroll", "Nhiệm vụ", "#4f8fd8"],
	["event", "gift", "Sự kiện", "#e0607a"],
	["ranking", "trophy", "Xếp hạng", "#9b6bd6"],
	["friends", "friends", "Bạn bè", "#4fae5c"],
]
const DOCK := [
	["character", "person", "Nhân vật", "#4f8fd8"],
	["bag", "bag", "Túi", "#e0913a"],
	["shop", "shop", "Cửa hàng", "#d9574a"],
	["forge", "anvil", "Xưởng", "#3fa39a"],
]
const UI_ZONES := [
	Rect2(0, 0, 960, 49),
	Rect2(0, 49, 288, 43),
	Rect2(864, 81, 96, 351),
	Rect2(0, 474, 960, 66),
]

var buildings: Array = []
var layers: Dictionary = {}
var face: Texture2D
var ink: Control
var hovered := ""
var tooltip := Rect2()
var card_text := ""
var FONT: FontVariation
var hud: Array = []  # [{id, rect, open, text}]


func _ready() -> void:
	FONT = FontVariation.new()
	FONT.base_font = BALOO
	FONT.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 800}
	build_hud()
	var folder: String = get_script().resource_path.get_base_dir()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("hotspots.json")))
	face = load_texture(folder.path_join("lobby_map.webp"))
	var shader := Shader.new()
	shader.code = FileAccess.get_file_as_string(folder.path_join("building_effect.gdshader"))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for building in data["buildings"]:
		var poly := PackedVector2Array()
		for point in building["polygon"]:
			poly.append(Vector2(point[0], point[1]))
		var bounds := Rect2(poly[0], Vector2.ZERO)
		for point in poly:
			bounds = bounds.expand(point)
		building["shape"] = poly
		building["bounds"] = bounds
		var anchor := Vector2(building["label_anchor"][0], building["label_anchor"][1])
		var width := text_width(building["label"], LABEL_SIZE) + (12 if building["open"] else 34)
		building["tag"] = Rect2(anchor - Vector2(width * 0.5, 12), Vector2(width, 24))
		buildings.append(building)
		var layer := TextureRect.new()
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.texture = load_texture(folder.path_join("buildings").path_join(building["id"] + ".png"))
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.size = SIZE
		layer.visible = not building["open"]
		var effect := ShaderMaterial.new()
		effect.shader = shader
		if not building["open"]:
			effect.set_shader_parameter("saturation", data["locked_saturation"])
			effect.set_shader_parameter("darken", data["locked_darken"])
		layer.material = effect
		add_child(layer)
		layers[building["id"]] = layer
	ink = Control.new()
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ink)
	ink.draw.connect(draw_overlay)


func load_texture(path: String) -> ImageTexture:
	# captures/ is ignored by the Godot importer, so load these draft assets directly.
	var img := Image.load_from_file(path)
	assert(not img.is_empty(), path)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _draw() -> void:
	if face:
		draw_texture_rect(face, FRAME, false)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var canvas_position: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		hover_at(canvas_position)


func hover_at(point: Vector2) -> void:
	var target := ""
	for item in hud:
		if item["rect"].has_point(point):
			target = item["id"]
	for building in buildings:
		if target != "":
			break
		if building["tag"].has_point(point) or Geometry2D.is_point_in_polygon(point, building["shape"]):
			target = building["id"]
			break
	if target == hovered:
		return
	hovered = target
	tooltip = Rect2()
	for building in buildings:
		var active: bool = hovered == building["id"]
		var layer: TextureRect = layers[building["id"]]
		layer.visible = active or not building["open"]
		layer.material.set_shader_parameter("outline", active and building["open"])
		if active:
			card_text = ("%s · Vào" if building["open"] else "Sắp có · %s") % building["subtitle"]
			tooltip = place_tooltip(building["bounds"], text_width(card_text, 14) + 18)
	for item in hud:
		if item["id"] == hovered and not item["open"]:
			card_text = "Sắp có · %s" % item["text"]
			var width := text_width(card_text, 14) + 18
			var r: Rect2 = item["rect"]
			tooltip = Rect2(Vector2(r.position.x - width - 6, r.get_center().y - 12).round(), Vector2(width, 24))
	ink.queue_redraw()


func rect_polygon(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)])


func place_tooltip(bounds: Rect2, width: float) -> Rect2:
	var reserved: Array[Rect2] = []
	reserved.assign(UI_ZONES)
	reserved.append(Rect2(394, 250, 158, 80))  # Keep the fountain clear.
	for building in buildings:
		reserved.append(building["tag"].grow(3))

	var best := Rect2()
	var best_score := -INF
	for gap: int in [3, 5, 7, 9, 12, 16, 20, 22, 26, 32, 38, 44, 50, -6, -16, -26]:
		for step in range(-30, 31):
			var slide := step * 0.02
			var x: float = bounds.get_center().x + slide * bounds.size.x - width / 2.0
			var y: float = bounds.get_center().y + slide * bounds.size.y - 12
			for origin in [
				Vector2(x, bounds.position.y - 24 - gap), Vector2(x, bounds.end.y + gap),
				Vector2(bounds.position.x - width - gap, y), Vector2(bounds.end.x + gap, y),
			]:
				var card := Rect2(origin.round(), Vector2(width, 24))
				if not FRAME.grow(-4).encloses(card):
					continue
				var clearance := 24.0
				for obstacle in reserved:
					if card.grow(2).intersects(obstacle):
						clearance = -INF
						break
					clearance = minf(clearance, rect_distance(card, obstacle))
				if clearance == -INF:
					continue
				var card_border := rect_polygon(card.grow(2))
				for building in buildings:
					var obstacle: Rect2 = building["bounds"]
					if not card.grow(2).intersects(obstacle):
						continue
					if not Geometry2D.intersect_polygons(card_border, building["shape"]).is_empty():
						clearance = -INF
						break
				var score: float = clearance - absf(gap) * 0.25 - absf(slide) * 5.0
				if score > best_score:
					best = card
					best_score = score
	return best


func rect_distance(a: Rect2, b: Rect2) -> float:
	return Vector2(
		maxf(b.position.x - a.end.x, a.position.x - b.end.x),
		maxf(b.position.y - a.end.y, a.position.y - b.end.y)
	).max(Vector2.ZERO).length()


func text_width(value: String, font_size: int) -> float:
	return ceilf(FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)


func baseline(center_y: float, font_size: int) -> float:
	# Baloo carries tall line metrics; centre on the cap height instead of ascent/descent.
	return roundf(center_y + font_size * 0.36)


func center_text(rect: Rect2, value: String, font_size: int, color: Color = Color.WHITE) -> void:
	var origin := Vector2(roundf(rect.get_center().x - text_width(value, font_size) / 2.0), baseline(rect.get_center().y, font_size))
	ink.draw_string(FONT, origin, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## Comic-style label: warm-brown outline plus a soft drop shadow, no plate behind.
func outlined_text(center: Vector2, value: String, font_size: int, fill: Color = CREAM, outline := 8) -> void:
	var origin := Vector2(roundf(center.x - text_width(value, font_size) / 2.0), baseline(center.y, font_size))
	ink.draw_string_outline(FONT, origin + Vector2(0, 2), value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline + 1, SHADOW)
	ink.draw_string_outline(FONT, origin, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline, INK)
	ink.draw_string(FONT, origin, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, fill)


func plate(rect: Rect2, fill: Color, stroke: Color, radius: int, shadow: bool = false, border := 1) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = stroke
	box.set_border_width_all(border)
	box.set_corner_radius_all(radius)
	box.anti_aliasing = true
	if shadow:
		box.shadow_color = Color(0, 0, 0, 0.30)
		box.shadow_size = 3
		box.shadow_offset = Vector2(0, 2)
	ink.draw_style_box(box, rect)


# ---------- glyphs: drawn in a local ±12 px box, then scaled ----------

func shape(points: Array, fill: Color, width := 1.6) -> void:
	var poly := PackedVector2Array(points)
	ink.draw_colored_polygon(poly, fill)
	poly.append(poly[0])
	ink.draw_polyline(poly, INK, width, true)


func disc(center: Vector2, radius: float, fill: Color, width := 1.6) -> void:
	ink.draw_circle(center, radius, fill, true, -1, true)
	ink.draw_arc(center, radius, 0, TAU, 32, INK, width, true)


func glyph(name: String, center: Vector2, scale := 1.0) -> void:
	ink.draw_set_transform(center, 0, Vector2.ONE * scale)
	match name:
		"person":
			shape([Vector2(-9, 10), Vector2(-7, 3), Vector2(-3, 1), Vector2(3, 1), Vector2(7, 3), Vector2(9, 10)], CREAM)
			disc(Vector2(0, -4), 5.2, Color("#ffd9b0"))
		"friends":
			shape([Vector2(-1, 10), Vector2(0, 4), Vector2(4, 2), Vector2(9, 2), Vector2(12, 4), Vector2(13, 10)], Color("#d8f1d0"))
			disc(Vector2(7, -3), 4.2, Color("#ffd9b0"))
			shape([Vector2(-12, 10), Vector2(-10, 4), Vector2(-6, 2), Vector2(-1, 2), Vector2(2, 4), Vector2(4, 10)], CREAM)
			disc(Vector2(-4, -3), 4.6, Color("#ffd9b0"))
		"bag":
			ink.draw_arc(Vector2(0, -4), 4.5, PI, TAU, 16, INK, 2.2, true)
			shape([Vector2(-9, -3), Vector2(9, -3), Vector2(10, 10), Vector2(-10, 10)], Color("#f5c27a"))
			shape([Vector2(-9, -3), Vector2(9, -3), Vector2(7, 3), Vector2(-7, 3)], Color("#d98e3f"))
			disc(Vector2(0, 3), 1.8, GOLD, 1.2)
		"shop":
			shape([Vector2(-9, 0), Vector2(9, 0), Vector2(9, 10), Vector2(-9, 10)], CREAM)
			shape([Vector2(-3, 3), Vector2(3, 3), Vector2(3, 10), Vector2(-3, 10)], Color("#a8673a"), 1.2)
			for k in 4:
				var x := -11.0 + k * 5.5
				shape([Vector2(x, -9), Vector2(x + 5.5, -9), Vector2(x + 5.5, -1), Vector2(x, -1)],
					Color("#e5484d") if k % 2 == 0 else CREAM, 1.2)
		"anvil":
			shape([Vector2(-11, -4), Vector2(10, -4), Vector2(10, 0), Vector2(4, 0), Vector2(3, 5), Vector2(7, 9),
				Vector2(-7, 9), Vector2(-3, 5), Vector2(-4, 0), Vector2(-8, 0)], Color("#8796a4"))
			ink.draw_line(Vector2(-3, -11), Vector2(6, -6), INK, 4.2, true)
			ink.draw_line(Vector2(-3, -11), Vector2(6, -6), Color("#c98a4b"), 2.2, true)
			shape([Vector2(4, -12), Vector2(9, -9), Vector2(7, -5), Vector2(2, -8)], Color("#c8d2da"), 1.2)
		"scroll":
			shape([Vector2(-7, -9), Vector2(8, -9), Vector2(8, 10), Vector2(-7, 10)], Color("#f6e2b2"))
			for y in [-4, 0, 4]:
				ink.draw_line(Vector2(-4, y), Vector2(5, y), Color("#a8673a"), 1.4, true)
			disc(Vector2(-8, -9), 2.4, Color("#d9a95f"), 1.2)
			disc(Vector2(8, 10), 2.4, Color("#d9a95f"), 1.2)
		"gift":
			shape([Vector2(-9, -2), Vector2(9, -2), Vector2(9, 10), Vector2(-9, 10)], Color("#ff6b6f"))
			shape([Vector2(-11, -7), Vector2(11, -7), Vector2(11, -2), Vector2(-11, -2)], Color("#ff8a8d"))
			shape([Vector2(-2, -7), Vector2(2, -7), Vector2(2, 10), Vector2(-2, 10)], GOLD, 1.2)
			disc(Vector2(-4, -10), 3, GOLD, 1.2)
			disc(Vector2(4, -10), 3, GOLD, 1.2)
		"trophy":
			ink.draw_arc(Vector2(-8, -4), 4, PI * 0.5, PI * 1.5, 12, INK, 2.2, true)
			ink.draw_arc(Vector2(8, -4), 4, -PI * 0.5, PI * 0.5, 12, INK, 2.2, true)
			shape([Vector2(-8, -10), Vector2(8, -10), Vector2(6, 0), Vector2(2, 3), Vector2(2, 6), Vector2(6, 10),
				Vector2(-6, 10), Vector2(-2, 6), Vector2(-2, 3), Vector2(-6, 0)], GOLD)
			ink.draw_line(Vector2(-4, -7), Vector2(-3, -2), Color(1, 1, 1, 0.7), 1.6, true)
		"gear":
			var points := []
			for k in 8:
				var a := k * TAU / 8.0
				for pair in [[7.4, -0.39], [10.6, -0.2], [10.6, 0.2], [7.4, 0.39]]:
					points.append(Vector2.from_angle(a + pair[1]) * pair[0])
			shape(points, Color("#dfe6ec"))
			disc(Vector2.ZERO, 3.4, Color("#5f6f7d"), 1.4)
		"swords":
			for side in [-1.0, 1.0]:
				var tip := Vector2(-10 * side, -10)
				var hilt := Vector2(7 * side, 7)
				ink.draw_line(tip, hilt, INK, 5.2, true)
				ink.draw_line(tip, hilt, Color("#e8eef2"), 3.0, true)
				ink.draw_line(hilt + Vector2(-3, 3) * side * Vector2(1, -1), hilt + Vector2(3, -3) * side * Vector2(1, -1), INK, 4.6, true)
				ink.draw_line(hilt + Vector2(-3, 3) * side * Vector2(1, -1), hilt + Vector2(3, -3) * side * Vector2(1, -1), GOLD, 2.6, true)
				disc(hilt + Vector2(3 * side, 3), 2, Color("#c98a4b"), 1.2)
		"lock":
			ink.draw_arc(Vector2(0, -2), 3.6, PI, TAU, 14, INK, 4.2, true)
			ink.draw_arc(Vector2(0, -2), 3.6, PI, TAU, 14, CREAM, 2.0, true)
			shape([Vector2(-5.5, -2), Vector2(5.5, -2), Vector2(5.5, 6), Vector2(-5.5, 6)], CREAM, 1.4)
			ink.draw_circle(Vector2(0, 1.5), 1.3, INK, true, -1, true)
	ink.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)


func lock_badge(center: Vector2, radius := 8.0) -> void:
	disc(center, radius, Color("#5b4a3c"), 1.6)
	glyph("lock", center + Vector2(0, -0.5), radius / 10.0)


# ---------- HUD layout (960×540 frame, inside the brief's reserved zones) ----------

func build_hud() -> void:
	hud.append({"id": "character", "rect": Rect2(10, 12, 64, 64), "open": true, "text": "Nhân vật"})
	hud.append({"id": "settings", "rect": Rect2(905, 6, 42, 42), "open": true, "text": "Cài đặt"})
	hud.append({"id": "duel", "rect": Rect2(14, 482, 172, 46), "open": true, "text": "Đấu ngay"})
	for index in RIGHT_COLUMN.size():
		var center := Vector2(918, 120 + 68 * index)
		hud.append({"id": RIGHT_COLUMN[index][0], "rect": Rect2(center - Vector2(24, 24), Vector2(48, 62)),
			"open": false, "text": RIGHT_COLUMN[index][2]})
	for index in DOCK.size():
		var tile := Rect2(660 + 74 * index, 474, 46, 46)
		hud.append({"id": DOCK[index][0], "rect": Rect2(tile.position - Vector2(12, 0), Vector2(70, 64)),
			"open": true, "text": DOCK[index][2]})


func is_hot(id: String) -> bool:
	return hovered == id


func draw_profile() -> void:
	var center := Vector2(40, 42)
	var ring := GOLD if is_hot("character") else BRASS
	ink.draw_circle(center + Vector2(0, 2), 29, SHADOW, true, -1, true)
	disc(center, 28, ring, 2.0)
	disc(center, 23, Color("#9fd7ef"), 1.6)
	glyph("person", center + Vector2(0, 3), 1.7)
	disc(Vector2(18, 66), 11, Color("#2f6fb5"), 2.0)
	outlined_text(Vector2(18, 66), "1", 14, CREAM, 5)
	outlined_text(Vector2(74 + text_width("Khách P1", 18) / 2.0, 29), "Khách P1", 18)
	var bar := Rect2(74, 46, 120, 10)
	plate(bar, Color(0.08, 0.13, 0.2, 0.75), INK, 5, false, 2)
	plate(Rect2(bar.position + Vector2(2, 2), Vector2(38, 6)), Color("#7ad46a"), Color("#7ad46a"), 3)


func draw_wallet() -> void:
	var balances := [["gold", "1.250", false], ["premium", "30", true], ["bound", "100", false]]
	for index in balances.size():
		var pill := Rect2(468 + 142 * index, 13, 128, 26)
		plate(pill, Color(0.08, 0.13, 0.2, 0.62), Color(1, 0.96, 0.86, 0.55), 13, true, 2)
		PLAYER_UI.coin(ink, pill.position + Vector2(6, 13), balances[index][0], 14.0)
		var right := pill.end.x - (30.0 if balances[index][2] else 10.0)
		var label: String = balances[index][1]
		outlined_text(Vector2(right - text_width(label, 16) / 2.0, pill.get_center().y), label, 16, CREAM, 6)
		if balances[index][2]:
			var plus := Vector2(pill.end.x - 14, pill.get_center().y)
			disc(plus, 10, Color("#5fc34f"), 1.8)
			ink.draw_line(plus - Vector2(5, 0), plus + Vector2(5, 0), CREAM, 2.6, true)
			ink.draw_line(plus - Vector2(0, 5), plus + Vector2(0, 5), CREAM, 2.6, true)
	var gear := Vector2(926, 27)
	disc(gear, 20, GOLD if is_hot("settings") else BRASS, 2.0)
	disc(gear, 16, Color("#35536b"), 1.4)
	glyph("gear", gear, 1.15)


func draw_right_column() -> void:
	for index in RIGHT_COLUMN.size():
		var item: Array = RIGHT_COLUMN[index]
		var center := Vector2(918, 120 + 68 * index)
		var hot := is_hot(item[0])
		ink.draw_circle(center + Vector2(0, 2), 23, SHADOW, true, -1, true)
		disc(center, 22, GOLD if hot else BRASS, 2.2)
		disc(center, 18, Color(item[3]).lightened(0.12 if hot else 0.0), 1.4)
		ink.draw_arc(center, 14.5, PI * 1.1, PI * 1.6, 12, Color(1, 1, 1, 0.45), 2.4, true)
		glyph(item[1], center, 1.05)
		lock_badge(center + Vector2(16, -15), 8.5)
		outlined_text(center + Vector2(0, 31), item[2], 14, MUTED, 6)


func draw_dock() -> void:
	plate(Rect2(646, 492, 308, 44), Color(0.08, 0.13, 0.2, 0.45), Color(1, 0.96, 0.86, 0.35), 14, false, 2)
	for index in DOCK.size():
		var item: Array = DOCK[index]
		var tile := Rect2(660 + 74 * index, 474, 46, 46)
		var hot := is_hot(item[0])
		if hot:
			tile.position.y -= 3
		plate(tile, Color(item[3]).lightened(0.12 if hot else 0.0), GOLD if hot else INK, 12, true, 3)
		ink.draw_arc(tile.get_center(), 17, PI * 1.1, PI * 1.6, 12, Color(1, 1, 1, 0.45), 2.6, true)
		glyph(item[1], tile.get_center() + Vector2(0, -3), 1.35)
		outlined_text(Vector2(tile.get_center().x, 527), item[2], 15, GOLD if hot else CREAM, 6)


func draw_duel_button() -> void:
	var button := Rect2(14, 482, 172, 46)
	var hot := is_hot("duel")
	if hot:
		button.position.y -= 2
	plate(button, Color("#ffd04d") if hot else Color("#ffc23a"), INK, 23, true, 3)
	plate(Rect2(button.position + Vector2(10, 5), Vector2(button.size.x - 20, 12)), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0), 6)
	glyph("swords", button.position + Vector2(30, 23), 1.1)
	outlined_text(button.position + Vector2(106, 23), "Đấu ngay", 22, Color.WHITE, 8)


func draw_overlay() -> void:
	for building in buildings:
		var tag: Rect2 = building["tag"]
		var active: bool = hovered == building["id"]
		var fill := GOLD if active else (CREAM if building["open"] else MUTED)
		var text_center := tag.get_center()
		if not building["open"]:
			lock_badge(Vector2(tag.position.x + 11, tag.get_center().y), 9.5)
			text_center.x += 11
		outlined_text(text_center, building["label"], LABEL_SIZE, fill)

	draw_profile()
	draw_wallet()
	draw_right_column()
	draw_dock()
	draw_duel_button()

	if tooltip.has_area():
		plate(tooltip, CREAM, INK, 8, true, 2)
		center_text(tooltip, card_text, 14, INK)
